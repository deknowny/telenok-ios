import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// The account and channel state operations: the account state (pts, qts, date, seq) and each channel's pts,
/// invalidated pts and synchronized-until message id. They run after every content operation of a final state.
extension Sorire {
    /// Applies the state operations `batchContentAndDeferStateOperations` deferred, after every content operation, one
    /// kind at a time: the account state, then every channel's pts, then every channel's invalidated pts, then every
    /// channel's synchronized-until message id, each through the method its operation's case calls, each dictionary
    /// iterated once.
    func applyStateAdvance(_ stateAdvance: Sekifova) {
        if let accountState = stateAdvance.accountState {
            self.applyUpdateState(accountState)
        }
        for (peerId, state) in stateAdvance.channelStates {
            self.applyUpdateChannelState(peerId, state.pts)
        }
        for (peerId, pts) in stateAdvance.invalidatedChannelPts {
            self.applyUpdateChannelInvalidationPts(peerId, pts)
        }
        for (peerId, id) in stateAdvance.channelSynchronizedUntilMessageIds {
            self.applyUpdateChannelSynchronizedUntilMessage(peerId, id)
        }
    }
    
    func applyUpdateState(_ innerState: AuthorizedAccountState.Bozemevek) {
        let currentState = transaction.getState() as! AuthorizedAccountState
        var updatedInnerState = innerState
        if policy.keepsStoredDate, let previousInnerState = currentState.state {
            updatedInnerState = AuthorizedAccountState.Bozemevek(pts: updatedInnerState.pts, qts: updatedInnerState.qts, date: previousInnerState.date, seq: updatedInnerState.seq)
        }
        transaction.setState(currentState.changedState(updatedInnerState))
        Logger.shared.log("State", "apply state \(updatedInnerState)")
    }
    
    func applyUpdateChannelState(_ peerId: PeerId, _ pts: Int32) {
        var state = (transaction.getPeerChatState(peerId) as? Nibifoniv) ?? Nibifoniv(pts: pts, invalidatedPts: nil, synchronizedUntilMessageId: nil)
        state = state.withUpdatedPts(pts)
        transaction.setPeerChatState(peerId, state: state)
        Logger.shared.log("State", "\(tlkLit("h3f26zoo6lcqrtuuzdb5cl3attphgmyz"))\(peerId): \(state)")
    }
    
    func applyUpdateChannelInvalidationPts(_ peerId: PeerId, _ pts: Int32) {
        var state = (transaction.getPeerChatState(peerId) as? Nibifoniv) ?? Nibifoniv(pts: 0, invalidatedPts: pts, synchronizedUntilMessageId: nil)
        state = state.withUpdatedInvalidatedPts(pts)
        transaction.setPeerChatState(peerId, state: state)
        Logger.shared.log("State", "\(tlkLit("xvavk2lq6plu7aaydrsk5hj2w3bksomvmwmgygybegsiivlvgy"))\(peerId): \(state)")
    }
    
    func applyUpdateChannelSynchronizedUntilMessage(_ peerId: PeerId, _ id: Bezuvasad.Id) {
        var state = (transaction.getPeerChatState(peerId) as? Nibifoniv) ?? Nibifoniv(pts: 0, invalidatedPts: nil, synchronizedUntilMessageId: id)
        state = state.withUpdatedSynchronizedUntilMessageId(id)
        transaction.setPeerChatState(peerId, state: state)
        Logger.shared.log("State", "\(tlkLit("f2z2zigooojspe2eohaaxrg7ndszrv7hir5qxnpgev52m2wkvinji27ehyyb2rcyh4"))\(peerId): \(state)")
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
