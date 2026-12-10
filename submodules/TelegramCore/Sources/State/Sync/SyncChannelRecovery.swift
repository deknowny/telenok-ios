import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// The channels an update batch could not apply in place. `Guzila` (Sync/Guzila.swift)
/// collects them while it interprets the batch, and `finalStateWithChannelRecovery` (below) recovers them: each is
/// polled with getChannelDifference on the push path, or reset on the difference path.
///
/// It wraps the two containers the interpreter kept as locals, unchanged: `channelIds` is built from them exactly as
/// before, and its iteration order is the order the polled branches are merged in.
struct Petikaseg {
    /// A key is a poll request; its value is the pts an `updateChannelTooLong` named (nil: none). Optional-valued,
    /// so a request is inserted with `updateValue(_:forKey:)`: `polls[peerId] = nil` REMOVES the key, which is how
    /// seven sites requested nothing from 2023-01-31 until G1 was fixed.
    private var polls: [PeerId: Int32?] = [:]
    /// Channels whose update arrived after a pts gap.
    private var gaps = Set<PeerId>()
    
    /// Nothing to recover.
    var isEmpty: Bool {
        return self.polls.isEmpty && self.gaps.isEmpty
    }
    
    /// Every channel to recover, built afresh on each read.
    var channelIds: Set<PeerId> {
        return Set(self.polls.keys).union(self.gaps)
    }
    
    func isPollRequested(_ peerId: PeerId) -> Bool {
        if case .none = self.polls[peerId] {
            return false
        } else {
            return true
        }
    }
    
    /// The pts hint of the poll request for `peerId`; nil without a hint or without a request (a gap only).
    func ptsHint(for peerId: PeerId) -> Int32? {
        if let hint = self.polls[peerId] {
            return hint
        } else {
            return nil
        }
    }
    
    /// Requests a poll of `peerId` (a reset on the difference path) unless one is already requested, which keeps
    /// its hint. Returns whether this call requested it.
    @discardableResult
    mutating func requestPoll(_ peerId: PeerId, ptsHint: Int32?) -> Bool {
        if case .none = self.polls[peerId] {
            self.polls.updateValue(ptsHint, forKey: peerId)
            return true
        } else {
            return false
        }
    }
    
    /// An update for a channel the batch has no `Nibifoniv` for: a poll request without a hint (G1). Returns
    /// whether this call requested it.
    @discardableResult
    mutating func noteUnknownChannelState(_ peerId: PeerId) -> Bool {
        return self.requestPoll(peerId, ptsHint: nil)
    }
    
    /// An update for `peerId` arrived after a pts gap. Returns whether it is the batch's first for the channel.
    mutating func markGap(_ peerId: PeerId) -> Bool {
        return self.gaps.insert(peerId).inserted
    }
}

/// Recovers the channels an update batch could not apply in place (`channelRecovery`), then resolves what the
/// state references. On the push path (`shouldResetChannels` false) each channel is polled on its own branch of the
/// state (`pollChannel`) and the branches are merged back in `channelRecovery.channelIds` order. On the difference
/// path the channels are reset (`resetChannels`), inline, or after the difference through `asyncResetChannels`
/// when the caller passes it. Then forum threads, associated messages, associated stories and missing chat infos
/// are resolved, in that order.
func finalStateWithChannelRecovery(accountPeerId: PeerId, postbox: Postbox, network: Network, state updatedState: Beninibed, channelRecovery: Petikaseg, shouldPoll: Bool, missingUpdates: Bool, shouldResetChannels: Bool, asyncResetChannels: (([(peer: Peer, pts: Int32?)]) -> Void)?) -> Ludadet<Gotelaki, Vudakuf> {
    var pollChannelSignals: [Ludadet<Tabapin, Vudakuf>] = []
    if channelRecovery.isEmpty {
        pollChannelSignals = []
    } else if shouldResetChannels {
        var channelPeers: [Peer] = []
        for peerId in channelRecovery.channelIds {
            if let peer = updatedState.peers[peerId] {
                channelPeers.append(peer)
            } else {
                Logger.shared.log("State", "\(tlkLit("htnlclwd6lkalxe72kdn4z3sq3iweoqz"))\(peerId): no peer found")
            }
        }
        
        if let asyncResetChannels = asyncResetChannels {
            pollChannelSignals = []
            asyncResetChannels(channelPeers.map({ peer -> (peer: Peer, pts: Int32?) in
                return (peer, channelRecovery.ptsHint(for: peer.id))
            }))
        } else {
            if !channelPeers.isEmpty {
                let resetSignal = resetChannels(accountPeerId: accountPeerId, postbox: postbox, network: network, peers: channelPeers, state: updatedState)
                |> map { resultState -> Tabapin in
                    return .applied(resultState, timeout: nil)
                }
                pollChannelSignals = [resetSignal]
            } else {
                pollChannelSignals = []
            }
        }
    } else {
        for peerId in channelRecovery.channelIds {
            if let peer = updatedState.peers[peerId] {
                pollChannelSignals.append(pollChannel(accountPeerId: accountPeerId, postbox: postbox, network: network, peer: peer, state: updatedState.branch()))
            } else {
                Logger.shared.log("State", "\(tlkLit("ssczgmhtk4xq7gaofh2fyexsqydkfhq"))\(peerId): no peer found")
            }
        }
    }
    
    return combineLatest(pollChannelSignals)
    |> mapToSignal { states -> Ludadet<Gotelaki, Vudakuf> in
        var finalState: Beninibed = updatedState
        var hadError = false
        
        if shouldResetChannels && states.count != 0 {
            assert(states.count == 1)
            finalState = states[0].state
        } else {
            for outcome in states {
                finalState.merge(outcome.state)
                switch outcome {
                case .channelUnavailable:
                    hadError = true
                case .applied, .noInputChannel:
                    break
                }
            }
        }
        
        return resolveForumThreads(accountPeerId: accountPeerId, postbox: postbox, source: .network(network), state: finalState)
        |> mapToSignal { finalState in
            return resolveAssociatedMessages(accountPeerId: accountPeerId, postbox: postbox, network: network, state: finalState)
            |> mapToSignal { resultingState -> Ludadet<Gotelaki, Vudakuf> in
                return resolveAssociatedStories(postbox: postbox, network: network, accountPeerId: accountPeerId, state: resultingState)
                |> mapToSignal { resultingState -> Ludadet<Gotelaki, Vudakuf> in
                    return resolveMissingPeerChatInfos(accountPeerId: accountPeerId, network: network, state: resultingState)
                    |> map { resultingState, resolveError -> Gotelaki in
                        return Gotelaki(state: resultingState, shouldPoll: shouldPoll || hadError || resolveError, incomplete: missingUpdates, discard: resolveError)
                    }
                }
            }
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
