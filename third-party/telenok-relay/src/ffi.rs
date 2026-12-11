//! The local TURN endpoint for the app, behind a C ABI (feature `ffi`, header `include/telenok_relay.h`).
//!
//! Std only, no async runtime: the fork vendors this file with `proto.rs` and `channels.rs` and builds it
//! with rules_rust (`third-party/telenok-relay` there).
//!
//! Split of work (docs/calls-relay.md §6):
//! - here: one loopback UDP port per Telegram TURN server (what the call engine gets as its TURN
//!   server), the channel per WebRTC socket, the frames, and the UDP reachability probe for mode Auto;
//! - the app: the WebSocket to the relay over TLS. It is `URLSessionWebSocketTask`, so the TLS
//!   handshake is iOS's own (OD-279). Frames for the relay come out through the send callback; frames
//!   from the relay go in through `telenok_relay_endpoint_receive`.
//!
//! The endpoint never parses the datagrams it carries: the TURN protocol ends at Telegram's server.

use std::ffi::{CStr, c_char, c_void};
use std::hash::{BuildHasher, Hasher};
use std::io;
use std::net::{Ipv4Addr, SocketAddr, UdpSocket};
use std::sync::atomic::{AtomicBool, AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::thread::JoinHandle;
use std::time::{Duration, Instant};

use crate::channels::Channels;
use crate::proto::{self, Frame};

/// How often a port's thread wakes to see whether the endpoint is stopping.
const POLL: Duration = Duration::from_millis(200);

/// Where frames for the relay go: `(frame, droppable)`. OPEN is not droppable (its DATA would be lost
/// for good), DATA is: the transport drops it when its queue is full, as the relay does.
pub type Sink = Box<dyn Fn(&[u8], bool) + Send + Sync>;

struct Inner {
    sockets: Vec<UdpSocket>,
    dests: Vec<SocketAddr>,
    channels: Mutex<Channels>,
    stop: AtomicBool,
    sink: Sink,
    up: AtomicU64,
    down: AtomicU64,
}

impl Inner {
    fn channels(&self) -> std::sync::MutexGuard<'_, Channels> {
        self.channels.lock().unwrap_or_else(|p| p.into_inner())
    }
}

/// A running local endpoint. `stop` (or drop) ends its threads; the sink is not called afterwards.
pub struct Endpoint {
    inner: Arc<Inner>,
    ports: Vec<SocketAddr>,
    threads: Vec<JoinHandle<()>>,
}

impl Endpoint {
    /// Binds one loopback UDP port per destination and starts reading them.
    pub fn start(dests: &[SocketAddr], sink: Sink) -> io::Result<Endpoint> {
        let mut sockets = Vec::with_capacity(dests.len());
        let mut ports = Vec::with_capacity(dests.len());
        for _ in dests {
            let socket = UdpSocket::bind((Ipv4Addr::LOCALHOST, 0))?;
            socket.set_read_timeout(Some(POLL))?;
            ports.push(socket.local_addr()?);
            sockets.push(socket);
        }
        let inner = Arc::new(Inner {
            sockets,
            dests: dests.to_vec(),
            channels: Mutex::new(Channels::default()),
            stop: AtomicBool::new(false),
            sink,
            up: AtomicU64::new(0),
            down: AtomicU64::new(0),
        });
        let mut threads = Vec::with_capacity(dests.len());
        for index in 0..dests.len() {
            let inner = inner.clone();
            threads.push(
                std::thread::Builder::new().name(format!("telenok-relay-{index}")).spawn(move || read_port(&inner, index))?,
            );
        }
        Ok(Endpoint { inner, ports, threads })
    }

    /// The loopback addresses, in the order of the destinations.
    pub fn ports(&self) -> &[SocketAddr] {
        &self.ports
    }

    /// A frame from the relay (one WebSocket binary message).
    pub fn receive(&self, frame: &[u8]) {
        match proto::decode(frame) {
            Ok(Frame::Data { chan, payload }) => {
                let source = self.inner.channels().source(chan);
                if let Some((index, to)) = source
                    && self.inner.sockets[index].send_to(payload, to).is_ok()
                {
                    self.inner.down.fetch_add(1, Ordering::Relaxed);
                }
            }
            Ok(Frame::Close { chan, .. }) => self.inner.channels().close(chan),
            _ => {}
        }
    }

    /// The WebSocket was replaced: channels open again on their next datagram.
    pub fn reset(&self) {
        self.inner.channels().clear();
    }

    /// Datagrams carried (engine → relay, relay → engine).
    pub fn stats(&self) -> (u64, u64) {
        (self.inner.up.load(Ordering::Relaxed), self.inner.down.load(Ordering::Relaxed))
    }

    /// Stops the port threads and waits for them (at most one poll interval).
    pub fn stop(mut self) {
        self.join();
    }

    fn join(&mut self) {
        self.inner.stop.store(true, Ordering::SeqCst);
        for thread in self.threads.drain(..) {
            let _ = thread.join();
        }
    }
}

impl Drop for Endpoint {
    fn drop(&mut self) {
        self.join();
    }
}

fn read_port(inner: &Inner, index: usize) {
    let socket = &inner.sockets[index];
    let dest = inner.dests[index];
    let mut buf = vec![0u8; proto::MAX_DATAGRAM + 1];
    while !inner.stop.load(Ordering::SeqCst) {
        let (n, from) = match socket.recv_from(&mut buf) {
            Ok(received) => received,
            Err(e) if matches!(e.kind(), io::ErrorKind::WouldBlock | io::ErrorKind::TimedOut | io::ErrorKind::Interrupted) => continue,
            // ICMP port unreachable reported on the socket and the like: keep serving.
            Err(_) => continue,
        };
        if n == 0 || n > proto::MAX_DATAGRAM {
            continue;
        }
        let (chan, new) = inner.channels().get_or_open((index, from));
        if new {
            // OPEN, then DATA right away: the relay handles a session's frames in order.
            (inner.sink)(&Frame::Open { chan, dest }.encode(), false);
        }
        (inner.sink)(&proto::encode_data(chan, &buf[..n]), true);
        inner.up.fetch_add(1, Ordering::Relaxed);
    }
}

// MARK: the UDP probe (mode Auto)

const STUN_BINDING_REQUEST: u16 = 0x0001;
const STUN_MAGIC_COOKIE: u32 = 0x2112_A442;

fn random_transaction_id() -> [u8; 12] {
    // std's RandomState is seeded from the OS; the id only has to be unguessable enough to tell our
    // answer from a stray datagram.
    let mut id = [0u8; 12];
    for chunk in id.chunks_mut(8) {
        // Every RandomState has fresh keys, so an empty hash is a fresh random value.
        let v = std::collections::hash_map::RandomState::new().build_hasher().finish().to_be_bytes();
        chunk.copy_from_slice(&v[..chunk.len()]);
    }
    id
}

/// A STUN Binding request (RFC 8489 §5), no attributes.
pub fn stun_binding_request(id: &[u8; 12]) -> [u8; 20] {
    let mut out = [0u8; 20];
    out[0..2].copy_from_slice(&STUN_BINDING_REQUEST.to_be_bytes());
    out[4..8].copy_from_slice(&STUN_MAGIC_COOKIE.to_be_bytes());
    out[8..20].copy_from_slice(id);
    out
}

/// Whether `msg` is a STUN response (success or error: either proves the path) to transaction `id`.
pub fn is_stun_response(msg: &[u8], id: &[u8; 12]) -> bool {
    msg.len() >= 20
        && msg[0] & 0xC0 == 0
        && msg[0] & 0x01 != 0 // class bit C1 (0x0100 of the type): success 0x01xx or error 0x011x response
        && msg[4..8] == STUN_MAGIC_COOKIE.to_be_bytes()
        && &msg[8..20] == id
}

/// Mode Auto's question «does UDP reach Telegram's TURN servers from here?»: one STUN Binding request
/// to each destination (they are STUN servers as well), resent twice, and `true` as soon as any of them
/// answers. `false` after `timeout` without an answer: the call goes through the relay.
pub fn probe(dests: &[SocketAddr], timeout: Duration) -> bool {
    let v4: Vec<SocketAddr> = dests.iter().copied().filter(SocketAddr::is_ipv4).collect();
    if v4.is_empty() {
        return false;
    }
    let Ok(socket) = UdpSocket::bind((Ipv4Addr::UNSPECIFIED, 0)) else { return false };
    let id = random_transaction_id();
    let request = stun_binding_request(&id);
    let start = Instant::now();
    let resend = [Duration::ZERO, timeout / 4, timeout / 2];
    let mut sent = 0;
    let mut buf = [0u8; 1500];
    while start.elapsed() < timeout {
        if sent < resend.len() && start.elapsed() >= resend[sent] {
            for dest in &v4 {
                let _ = socket.send_to(&request, dest);
            }
            sent += 1;
        }
        let next_resend = resend.get(sent).copied().unwrap_or(timeout);
        let wait = next_resend.min(timeout).saturating_sub(start.elapsed()).max(Duration::from_millis(5));
        let _ = socket.set_read_timeout(Some(wait));
        if let Ok((n, from)) = socket.recv_from(&mut buf)
            && v4.contains(&from)
            && is_stun_response(&buf[..n], &id)
        {
            return true;
        }
    }
    false
}

// MARK: C ABI

/// `void (*)(void *ctx, const uint8_t *frame, size_t len, bool droppable)`
pub type SendCallback = unsafe extern "C" fn(ctx: *mut c_void, frame: *const u8, len: usize, droppable: bool);

struct Ctx(*mut c_void);
// The app guarantees the context is usable from any thread until `telenok_relay_endpoint_stop` returns.
unsafe impl Send for Ctx {}
unsafe impl Sync for Ctx {}

/// `"ip:port,ip:port"` → addresses; `None` if any is malformed or the list is empty.
fn parse_dests(dests: *const c_char) -> Option<Vec<SocketAddr>> {
    if dests.is_null() {
        return None;
    }
    let text = unsafe { CStr::from_ptr(dests) }.to_str().ok()?;
    let list: Vec<SocketAddr> =
        text.split(',').map(str::trim).filter(|s| !s.is_empty()).map(str::parse).collect::<Result<_, _>>().ok()?;
    (!list.is_empty()).then_some(list)
}

/// Starts the endpoint for `dests` (`"ip:port,ip:port"`). NULL on a malformed list or a failed bind.
/// `send` is called from the endpoint's threads until `telenok_relay_endpoint_stop` returns.
///
/// # Safety
/// `dests` is a NUL-terminated string; `ctx` stays valid for `send` until the endpoint is stopped.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn telenok_relay_endpoint_start(dests: *const c_char, send: SendCallback, ctx: *mut c_void) -> *mut Endpoint {
    let Some(dests) = parse_dests(dests) else { return std::ptr::null_mut() };
    let ctx = Ctx(ctx);
    let sink: Sink = Box::new(move |frame, droppable| {
        let ctx = &ctx;
        unsafe { send(ctx.0, frame.as_ptr(), frame.len(), droppable) }
    });
    match Endpoint::start(&dests, sink) {
        Ok(endpoint) => Box::into_raw(Box::new(endpoint)),
        Err(_) => std::ptr::null_mut(),
    }
}

/// The number of local ports (= destinations).
///
/// # Safety
/// `endpoint` comes from `telenok_relay_endpoint_start` and is not stopped.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn telenok_relay_endpoint_count(endpoint: *const Endpoint) -> usize {
    unsafe { endpoint.as_ref() }.map_or(0, |e| e.ports.len())
}

/// The loopback UDP port standing for destination `index` (0 if out of range).
///
/// # Safety
/// As `telenok_relay_endpoint_count`.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn telenok_relay_endpoint_local_port(endpoint: *const Endpoint, index: usize) -> u16 {
    unsafe { endpoint.as_ref() }.and_then(|e| e.ports.get(index)).map_or(0, SocketAddr::port)
}

/// One WebSocket binary message from the relay.
///
/// # Safety
/// As `telenok_relay_endpoint_count`; `frame` points to `len` bytes. Not concurrently with `stop`.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn telenok_relay_endpoint_receive(endpoint: *const Endpoint, frame: *const u8, len: usize) {
    let Some(endpoint) = (unsafe { endpoint.as_ref() }) else { return };
    if frame.is_null() || len == 0 {
        return;
    }
    endpoint.receive(unsafe { std::slice::from_raw_parts(frame, len) });
}

/// A new WebSocket replaced the old one: every channel opens again on its next datagram.
///
/// # Safety
/// As `telenok_relay_endpoint_count`.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn telenok_relay_endpoint_reset(endpoint: *const Endpoint) {
    if let Some(endpoint) = unsafe { endpoint.as_ref() } {
        endpoint.reset();
    }
}

/// Datagrams carried so far, engine → relay (`up`) and relay → engine (`down`).
///
/// # Safety
/// As `telenok_relay_endpoint_count`; `up` and `down` may be NULL.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn telenok_relay_endpoint_stats(endpoint: *const Endpoint, up: *mut u64, down: *mut u64) {
    let (u, d) = unsafe { endpoint.as_ref() }.map_or((0, 0), Endpoint::stats);
    unsafe {
        if let Some(up) = up.as_mut() {
            *up = u;
        }
        if let Some(down) = down.as_mut() {
            *down = d;
        }
    }
}

/// Stops and frees the endpoint. Blocks up to ~200 ms (the port threads' poll); `send` is never
/// called after it returns.
///
/// # Safety
/// `endpoint` comes from `telenok_relay_endpoint_start`; it is not used afterwards.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn telenok_relay_endpoint_stop(endpoint: *mut Endpoint) {
    if !endpoint.is_null() {
        unsafe { Box::from_raw(endpoint) }.stop();
    }
}

/// Mode Auto: `true` if any of `dests` (`"ip:port,..."`) answers a STUN Binding request over UDP within
/// `timeout_ms`. Blocks; call it off the main thread.
///
/// # Safety
/// `dests` is a NUL-terminated string.
#[unsafe(no_mangle)]
pub unsafe extern "C" fn telenok_relay_probe(dests: *const c_char, timeout_ms: u32) -> bool {
    parse_dests(dests).is_some_and(|dests| probe(&dests, Duration::from_millis(timeout_ms.into())))
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ffi::CString;
    use std::sync::mpsc;

    fn collecting() -> (Sink, mpsc::Receiver<(Vec<u8>, bool)>) {
        let (tx, rx) = mpsc::channel();
        let tx = Mutex::new(tx);
        (Box::new(move |frame: &[u8], droppable| tx.lock().unwrap().send((frame.to_vec(), droppable)).unwrap()), rx)
    }

    const WAIT: Duration = Duration::from_secs(2);

    #[test]
    fn engine_datagrams_become_frames_and_back() {
        let dest: SocketAddr = "91.108.13.1:3478".parse().unwrap();
        let (sink, frames) = collecting();
        let endpoint = Endpoint::start(&[dest], sink).unwrap();
        let local = endpoint.ports()[0];
        assert!(local.ip().is_loopback());

        let engine = UdpSocket::bind("127.0.0.1:0").unwrap();
        engine.set_read_timeout(Some(WAIT)).unwrap();
        engine.send_to(b"allocate", local).unwrap();

        let (open, droppable) = frames.recv_timeout(WAIT).unwrap();
        assert_eq!(proto::decode(&open).unwrap(), Frame::Open { chan: 1, dest });
        assert!(!droppable);
        let (data, droppable) = frames.recv_timeout(WAIT).unwrap();
        assert_eq!(proto::decode(&data).unwrap(), Frame::Data { chan: 1, payload: b"allocate" });
        assert!(droppable);

        // The same socket again: no second OPEN.
        engine.send_to(b"refresh", local).unwrap();
        let (data, _) = frames.recv_timeout(WAIT).unwrap();
        assert_eq!(proto::decode(&data).unwrap(), Frame::Data { chan: 1, payload: b"refresh" });

        // The relay's answer reaches the engine's socket from the local port.
        endpoint.receive(&proto::encode_data(1, b"401 unauthorized"));
        let mut buf = [0u8; 64];
        let (n, from) = engine.recv_from(&mut buf).unwrap();
        assert_eq!(&buf[..n], b"401 unauthorized");
        assert_eq!(from, local);
        assert_eq!(endpoint.stats(), (2, 1));

        // Unknown channel: nothing is sent; a CLOSE then reopens on the next datagram.
        endpoint.receive(&proto::encode_data(9, b"stray"));
        endpoint.receive(&Frame::Close { chan: 1, code: proto::CloseCode::Idle }.encode());
        engine.send_to(b"again", local).unwrap();
        let (open, _) = frames.recv_timeout(WAIT).unwrap();
        assert_eq!(proto::decode(&open).unwrap(), Frame::Open { chan: 2, dest });
        let _ = frames.recv_timeout(WAIT).unwrap();

        // A new WebSocket: reset reopens too.
        endpoint.reset();
        engine.send_to(b"after reset", local).unwrap();
        let (open, _) = frames.recv_timeout(WAIT).unwrap();
        assert_eq!(proto::decode(&open).unwrap(), Frame::Open { chan: 3, dest });

        let started = Instant::now();
        endpoint.stop();
        assert!(started.elapsed() < Duration::from_secs(1));
    }

    #[test]
    fn two_destinations_and_two_sources() {
        let d1: SocketAddr = "91.108.13.1:3478".parse().unwrap();
        let d2: SocketAddr = "91.108.13.2:3478".parse().unwrap();
        let (sink, frames) = collecting();
        let endpoint = Endpoint::start(&[d1, d2], sink).unwrap();
        let a = UdpSocket::bind("127.0.0.1:0").unwrap();
        let b = UdpSocket::bind("127.0.0.1:0").unwrap();
        a.send_to(b"a", endpoint.ports()[0]).unwrap();
        let mut opens = Vec::new();
        for _ in 0..2 {
            opens.push(frames.recv_timeout(WAIT).unwrap().0);
        }
        b.send_to(b"b", endpoint.ports()[1]).unwrap();
        for _ in 0..2 {
            opens.push(frames.recv_timeout(WAIT).unwrap().0);
        }
        assert_eq!(proto::decode(&opens[0]).unwrap(), Frame::Open { chan: 1, dest: d1 });
        assert_eq!(proto::decode(&opens[2]).unwrap(), Frame::Open { chan: 2, dest: d2 });
        b.set_read_timeout(Some(WAIT)).unwrap();
        endpoint.receive(&proto::encode_data(2, b"to b"));
        let mut buf = [0u8; 16];
        let (n, from) = b.recv_from(&mut buf).unwrap();
        assert_eq!((&buf[..n], from), (&b"to b"[..], endpoint.ports()[1]));
    }

    #[test]
    fn stun_request_and_response_shape() {
        let id = random_transaction_id();
        let req = stun_binding_request(&id);
        assert_eq!(&req[0..4], &[0, 1, 0, 0]);
        assert!(!is_stun_response(&req, &id));
        let mut ok = req;
        ok[0..2].copy_from_slice(&0x0101u16.to_be_bytes());
        assert!(is_stun_response(&ok, &id));
        let mut err = req;
        err[0..2].copy_from_slice(&0x0111u16.to_be_bytes());
        assert!(is_stun_response(&err, &id));
        assert!(!is_stun_response(&ok, &random_transaction_id()));
        assert_ne!(random_transaction_id(), random_transaction_id());
    }

    /// A STUN server stand-in: answers Binding requests with a success response of the same id.
    fn stun_server() -> SocketAddr {
        let socket = UdpSocket::bind("127.0.0.1:0").unwrap();
        let addr = socket.local_addr().unwrap();
        std::thread::spawn(move || {
            let mut buf = [0u8; 1500];
            while let Ok((n, from)) = socket.recv_from(&mut buf) {
                if n >= 20 {
                    let mut out = buf[..20].to_vec();
                    out[0..2].copy_from_slice(&0x0101u16.to_be_bytes());
                    let _ = socket.send_to(&out, from);
                }
            }
        });
        addr
    }

    #[test]
    fn probe_answers_reachable_and_silent() {
        let server = stun_server();
        let silent = UdpSocket::bind("127.0.0.1:0").unwrap();
        let silent_addr = silent.local_addr().unwrap();
        let started = Instant::now();
        assert!(probe(&[silent_addr, server], Duration::from_millis(1500)));
        assert!(started.elapsed() < Duration::from_millis(500));
        let started = Instant::now();
        assert!(!probe(&[silent_addr], Duration::from_millis(300)));
        assert!(started.elapsed() >= Duration::from_millis(300));
        assert!(!probe(&[], Duration::from_millis(300)));
    }

    unsafe extern "C" fn count_frames(ctx: *mut c_void, _frame: *const u8, len: usize, _droppable: bool) {
        let counter = unsafe { &*(ctx as *const AtomicU64) };
        counter.fetch_add(len as u64, Ordering::SeqCst);
    }

    #[test]
    fn c_abi_round_trip() {
        let counter = Box::new(AtomicU64::new(0));
        let ctx = &*counter as *const AtomicU64 as *mut c_void;
        let dests = CString::new("91.108.13.1:3478, 91.108.13.2:3478").unwrap();
        unsafe {
            assert!(telenok_relay_endpoint_start(CString::new("nonsense").unwrap().as_ptr(), count_frames, ctx).is_null());
            let ep = telenok_relay_endpoint_start(dests.as_ptr(), count_frames, ctx);
            assert!(!ep.is_null());
            assert_eq!(telenok_relay_endpoint_count(ep), 2);
            let port = telenok_relay_endpoint_local_port(ep, 0);
            assert_ne!(port, 0);
            assert_eq!(telenok_relay_endpoint_local_port(ep, 2), 0);
            let engine = UdpSocket::bind("127.0.0.1:0").unwrap();
            engine.send_to(b"x", ("127.0.0.1", port)).unwrap();
            let deadline = Instant::now() + WAIT;
            // OPEN (3 + 1 + 4 + 2) + DATA (3 + 1)
            while counter.load(Ordering::SeqCst) < 14 && Instant::now() < deadline {
                std::thread::sleep(Duration::from_millis(5));
            }
            assert_eq!(counter.load(Ordering::SeqCst), 14);
            let (mut up, mut down) = (0u64, 0u64);
            telenok_relay_endpoint_stats(ep, &mut up, &mut down);
            assert_eq!((up, down), (1, 0));
            telenok_relay_endpoint_receive(ep, std::ptr::null(), 0);
            telenok_relay_endpoint_stop(ep);
            assert!(!telenok_relay_probe(std::ptr::null(), 10));
        }
    }
}
