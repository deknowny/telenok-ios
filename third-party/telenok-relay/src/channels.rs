//! The local endpoint's channel table, shared by the async client (`client`) and the app's C ABI
//! (`ffi`). No dependencies: the fork vendors this file with `proto.rs` and `ffi.rs`.

use std::collections::HashMap;
use std::net::SocketAddr;

/// (local port index, WebRTC socket address) ↔ relay channel.
#[derive(Default)]
pub(crate) struct Channels {
    next: u16,
    by_source: HashMap<(usize, SocketAddr), u16>,
    by_chan: HashMap<u16, (usize, SocketAddr)>,
}

impl Channels {
    /// The channel for a source, and whether it is new (an OPEN must go first).
    pub(crate) fn get_or_open(&mut self, key: (usize, SocketAddr)) -> (u16, bool) {
        if let Some(chan) = self.by_source.get(&key) {
            return (*chan, false);
        }
        // Channel numbers are never reused within a session: a late frame of a closed channel cannot
        // land on a new one.
        self.next = self.next.wrapping_add(1).max(1);
        let chan = self.next;
        self.by_source.insert(key, chan);
        self.by_chan.insert(chan, key);
        (chan, true)
    }

    pub(crate) fn source(&self, chan: u16) -> Option<(usize, SocketAddr)> {
        self.by_chan.get(&chan).copied()
    }

    pub(crate) fn close(&mut self, chan: u16) {
        if let Some(key) = self.by_chan.remove(&chan) {
            self.by_source.remove(&key);
        }
    }

    /// Forgets every channel (a new WebSocket session): the next datagram of each source opens again.
    /// Numbers keep counting up, so a frame of the old session cannot match a new channel.
    pub(crate) fn clear(&mut self) {
        self.by_source.clear();
        self.by_chan.clear();
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn channels_are_per_source_and_never_reused() {
        let mut c = Channels::default();
        let a: SocketAddr = "192.168.1.5:50000".parse().unwrap();
        let b: SocketAddr = "10.0.0.7:50001".parse().unwrap();
        assert_eq!(c.get_or_open((0, a)), (1, true));
        assert_eq!(c.get_or_open((0, a)), (1, false));
        assert_eq!(c.get_or_open((0, b)), (2, true));
        assert_eq!(c.get_or_open((1, a)), (3, true));
        c.close(1);
        assert_eq!(c.source(1), None);
        assert_eq!(c.get_or_open((0, a)), (4, true));
        c.clear();
        assert_eq!(c.source(4), None);
        assert_eq!(c.get_or_open((0, a)), (5, true));
    }
}
