import Foundation
import TlkVault

/// Why `replayFinalState` refused a final state built from a snapshot of the stored state (`Golutetel.verified`,
/// `.verifiedKeepingStoredDate`): something the snapshot was taken over has moved since. A refused replay writes
/// nothing and `replayFinalState` returns nil for it; the reason is only logged, so each caller of
/// `Mafomafu.applyReplay` treats a rejection as it treats `replayFinalState` returning nil.
enum Fobigotal: Equatable {
    /// Fofogaf the snapshot was taken for (`initialState.peerIds`) that the final state's `peers` does not hold, in the
    /// set's iteration order. Checked first: when one is missing, no stored state is read.
    case missingPeers([PeerId])
    /// The replay moves the account state (an `.UpdateState`) and the stored account state is not the snapshot's, or
    /// there is none. Reported over `.channelStateChanged` when both hold; every channel is still checked and logged.
    case accountStateChanged
    /// Channels whose state the replay moves (an `.UpdateChannelState`) whose stored pts is not the snapshot's, or
    /// with a stored state the snapshot had not, or the reverse; in the order they were checked.
    case channelStateChanged([PeerId])

    /// The three checks, in this order and with these logs: the missing peers; then, when the replay moves the account
    /// state, the stored account state against the snapshot's; then each channel whose state the replay moves. nil:
    /// the replay may go ahead.
    static func verify(_ transaction: Transaction, finalState: Beninibed) -> Fobigotal? {
        let missingPeerIds = Fobigotal.missingPeerIds(finalState.initialState.peerIds, in: finalState.peers)
        if !missingPeerIds.isEmpty {
            Logger.shared.log("State", "missing peers \(missingPeerIds)")
            return .missingPeers(missingPeerIds)
        }

        let moved = Fobigotal.statesMoved(by: finalState.operations)

        var accountStateChanged = false
        if moved.accountState {
            let currentState = (transaction.getState() as? AuthorizedAccountState)?.state
            let previousState = finalState.initialState.state
            if !Fobigotal.accountStateMatches(stored: currentState, snapshot: previousState) {
                Logger.shared.log("State", "\(tlkLit("6xfjurul3txjq6fu4yu3k4nodyj7ct3gxvijsfo6brupo"))\(previousState)\(tlkLit("f7aioemw6yzrt5tpxkh3fcqz6keq265geddfnrptymxudfq"))\(String(describing: currentState))")
                accountStateChanged = true
            }
        }

        var changedChannelIds: [PeerId] = []
        for peerId in moved.channels {
            let currentState = transaction.getPeerChatState(peerId)
            let previousState = finalState.initialState.channelStates[peerId]
            if !Fobigotal.channelStateMatches(stored: currentState, snapshot: previousState) {
                Logger.shared.log("State", "\(tlkLit("lpx65t7f5sjp5qy7nofezmmevi22ch4kheq6chq"))\(peerId)\(tlkLit("yihj4w5crxwu3nhctbvacdfffusq"))\(String(describing: previousState))\(tlkLit("f7aioemw6yzrt5tpxkh3fcqz6keq265geddfnrptymxudfq"))\(String(describing: currentState))")
                changedChannelIds.append(peerId)
            }
        }

        if accountStateChanged {
            return .accountStateChanged
        } else if !changedChannelIds.isEmpty {
            return .channelStateChanged(changedChannelIds)
        } else {
            return nil
        }
    }

    /// The ids of `peerIds` that `peers` does not hold, in `peerIds`' iteration order.
    static func missingPeerIds(_ peerIds: Set<PeerId>, in peers: [PeerId: Peer]) -> [PeerId] {
        var missingPeerIds: [PeerId] = []
        for peerId in peerIds {
            if peers[peerId] == nil {
                missingPeerIds.append(peerId)
            }
        }
        return missingPeerIds
    }

    /// Whether `operations` move the account state (an `.UpdateState`), and the channels whose state they move (an
    /// `.UpdateChannelState`), inserted in operation order.
    static func statesMoved(by operations: [Divuba]) -> (accountState: Bool, channels: Set<PeerId>) {
        var hadUpdateState = false
        var channelsWithUpdatedStates = Set<PeerId>()
        for operation in operations {
            switch operation {
                case let .UpdateChannelState(peerId, _):
                    channelsWithUpdatedStates.insert(peerId)
                case .UpdateState:
                    hadUpdateState = true
                default:
                    break
            }
        }
        return (hadUpdateState, channelsWithUpdatedStates)
    }

    /// The stored account state is the snapshot's. No stored state never matches.
    static func accountStateMatches(stored: AuthorizedAccountState.Bozemevek?, snapshot: AuthorizedAccountState.Bozemevek) -> Bool {
        if let stored = stored {
            return snapshot == stored
        } else {
            return false
        }
    }

    /// The stored channel state has the snapshot's pts, or neither has a state. A stored state that is not a
    /// `Nibifoniv` never matches.
    static func channelStateMatches(stored: Libabavuf?, snapshot: Nisukogos?) -> Bool {
        if let stored = stored as? Nibifoniv, let snapshot = snapshot {
            return stored.pts == snapshot.pts
        } else if stored == nil && snapshot == nil {
            return true
        } else {
            return false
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
