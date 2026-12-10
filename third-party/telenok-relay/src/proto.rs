//! The client ↔ relay wire format (docs/calls-relay.md §3). One WebSocket binary message = one frame:
//!
//! ```text
//! op(u8) ‖ chan(u16 BE) ‖ body
//! OPEN   0x01  client → relay   fam(u8: 4|6) ‖ ip(4|16) ‖ port(u16 BE)
//! OPENED 0x02  relay → client   (empty)
//! DATA   0x03  both             one UDP datagram, 1..=MAX_DATAGRAM bytes
//! CLOSE  0x04  both             code(u8)
//! ```
//!
//! A channel is one UDP flow to one destination (a Telegram reflector or TURN server of the call).
//! No dependencies: the iOS core can take this module alone (feature `proto`).

use std::net::{IpAddr, Ipv4Addr, Ipv6Addr, SocketAddr};

pub const OP_OPEN: u8 = 0x01;
pub const OP_OPENED: u8 = 0x02;
pub const OP_DATA: u8 = 0x03;
pub const OP_CLOSE: u8 = 0x04;

/// The largest datagram carried. Call packets (SRTP, TURN ChannelData, reflector) stay under the path
/// MTU (~1200–1400 bytes); anything above this is not a call packet.
pub const MAX_DATAGRAM: usize = 2048;
/// Frame header: op + chan.
pub const HEADER: usize = 3;
/// The largest frame on the wire.
pub const MAX_FRAME: usize = HEADER + MAX_DATAGRAM;

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[repr(u8)]
pub enum CloseCode {
    /// Closed by its owner (hang-up, call over).
    Normal = 0,
    /// The destination is not in the relay's allowlist.
    Forbidden = 1,
    /// More channels than the token allows.
    TooManyChannels = 2,
    /// The frame could not be parsed.
    BadFrame = 3,
    /// No datagram either way for the idle timeout.
    Idle = 4,
    /// The relay's socket failed.
    Io = 5,
    /// DATA or CLOSE for a channel that is not open.
    UnknownChannel = 6,
    /// OPEN for a channel number already in use.
    Duplicate = 7,
}

impl CloseCode {
    pub fn from_u8(v: u8) -> Self {
        match v {
            0 => Self::Normal,
            1 => Self::Forbidden,
            2 => Self::TooManyChannels,
            4 => Self::Idle,
            5 => Self::Io,
            6 => Self::UnknownChannel,
            7 => Self::Duplicate,
            _ => Self::BadFrame,
        }
    }
}

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum Frame<'a> {
    Open { chan: u16, dest: SocketAddr },
    Opened { chan: u16 },
    Data { chan: u16, payload: &'a [u8] },
    Close { chan: u16, code: CloseCode },
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ProtoError {
    Short,
    UnknownOp(u8),
    BadFamily(u8),
    TooLarge,
    Empty,
    Trailing,
}

impl std::fmt::Display for ProtoError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "{self:?}")
    }
}

impl std::error::Error for ProtoError {}

impl Frame<'_> {
    pub fn chan(&self) -> u16 {
        match *self {
            Frame::Open { chan, .. } | Frame::Opened { chan } | Frame::Data { chan, .. } | Frame::Close { chan, .. } => chan,
        }
    }

    pub fn encode(&self) -> Vec<u8> {
        let mut out = Vec::with_capacity(HEADER + 19);
        let (op, chan) = match *self {
            Frame::Open { chan, .. } => (OP_OPEN, chan),
            Frame::Opened { chan } => (OP_OPENED, chan),
            Frame::Data { chan, payload } => {
                out.reserve(payload.len());
                (OP_DATA, chan)
            }
            Frame::Close { chan, .. } => (OP_CLOSE, chan),
        };
        out.push(op);
        out.extend_from_slice(&chan.to_be_bytes());
        match *self {
            Frame::Open { dest, .. } => {
                match dest.ip() {
                    IpAddr::V4(ip) => {
                        out.push(4);
                        out.extend_from_slice(&ip.octets());
                    }
                    IpAddr::V6(ip) => {
                        out.push(6);
                        out.extend_from_slice(&ip.octets());
                    }
                }
                out.extend_from_slice(&dest.port().to_be_bytes());
            }
            Frame::Opened { .. } => {}
            Frame::Data { payload, .. } => out.extend_from_slice(payload),
            Frame::Close { code, .. } => out.push(code as u8),
        }
        out
    }
}

/// A DATA frame without building a `Frame` (the hot path).
pub fn encode_data(chan: u16, payload: &[u8]) -> Vec<u8> {
    let mut out = Vec::with_capacity(HEADER + payload.len());
    out.push(OP_DATA);
    out.extend_from_slice(&chan.to_be_bytes());
    out.extend_from_slice(payload);
    out
}

pub fn decode(buf: &[u8]) -> Result<Frame<'_>, ProtoError> {
    if buf.len() < HEADER {
        return Err(ProtoError::Short);
    }
    if buf.len() > MAX_FRAME {
        return Err(ProtoError::TooLarge);
    }
    let chan = u16::from_be_bytes([buf[1], buf[2]]);
    let body = &buf[HEADER..];
    match buf[0] {
        OP_OPEN => {
            let (&fam, rest) = body.split_first().ok_or(ProtoError::Short)?;
            let (ip, rest): (IpAddr, &[u8]) = match fam {
                4 if rest.len() >= 4 => {
                    let o: [u8; 4] = rest[..4].try_into().map_err(|_| ProtoError::Short)?;
                    (Ipv4Addr::from(o).into(), &rest[4..])
                }
                6 if rest.len() >= 16 => {
                    let o: [u8; 16] = rest[..16].try_into().map_err(|_| ProtoError::Short)?;
                    (Ipv6Addr::from(o).into(), &rest[16..])
                }
                4 | 6 => return Err(ProtoError::Short),
                other => return Err(ProtoError::BadFamily(other)),
            };
            match rest.len() {
                0 | 1 => Err(ProtoError::Short),
                2 => Ok(Frame::Open { chan, dest: SocketAddr::new(ip, u16::from_be_bytes([rest[0], rest[1]])) }),
                _ => Err(ProtoError::Trailing),
            }
        }
        OP_OPENED if body.is_empty() => Ok(Frame::Opened { chan }),
        OP_OPENED => Err(ProtoError::Trailing),
        OP_DATA if body.is_empty() => Err(ProtoError::Empty),
        OP_DATA => Ok(Frame::Data { chan, payload: body }),
        OP_CLOSE => match body {
            [code] => Ok(Frame::Close { chan, code: CloseCode::from_u8(*code) }),
            [] => Err(ProtoError::Short),
            _ => Err(ProtoError::Trailing),
        },
        other => Err(ProtoError::UnknownOp(other)),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn round_trip() {
        let v4: SocketAddr = "91.108.13.2:596".parse().unwrap();
        let v6: SocketAddr = "[2001:b28:f23d:f001::a]:1400".parse().unwrap();
        let frames = [
            Frame::Open { chan: 1, dest: v4 },
            Frame::Open { chan: 65535, dest: v6 },
            Frame::Opened { chan: 7 },
            Frame::Data { chan: 2, payload: b"srtp" },
            Frame::Close { chan: 3, code: CloseCode::Idle },
        ];
        for f in frames {
            assert_eq!(decode(&f.encode()).unwrap(), f);
        }
        assert_eq!(encode_data(2, b"srtp"), Frame::Data { chan: 2, payload: b"srtp" }.encode());
    }

    #[test]
    fn refuses_malformed() {
        assert_eq!(decode(&[OP_DATA, 0]), Err(ProtoError::Short));
        assert_eq!(decode(&[OP_DATA, 0, 1]), Err(ProtoError::Empty));
        assert_eq!(decode(&[9, 0, 1]), Err(ProtoError::UnknownOp(9)));
        assert_eq!(decode(&[OP_OPEN, 0, 1, 5, 1, 2, 3, 4, 0, 1]), Err(ProtoError::BadFamily(5)));
        assert_eq!(decode(&[OP_OPEN, 0, 1, 4, 1, 2, 3, 4, 0]), Err(ProtoError::Short));
        assert_eq!(decode(&[OP_OPEN, 0, 1, 4, 1, 2, 3, 4, 0, 1, 9]), Err(ProtoError::Trailing));
        assert_eq!(decode(&[OP_CLOSE, 0, 1]), Err(ProtoError::Short));
        let big = vec![OP_DATA; MAX_FRAME + 1];
        assert_eq!(decode(&big), Err(ProtoError::TooLarge));
    }
}
