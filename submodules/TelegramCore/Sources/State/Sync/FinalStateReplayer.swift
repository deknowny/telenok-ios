import Foundation
import TlkVault

/// What a replay of a final state needs besides the state, the transaction and the delivered-message ids (seam 5): the
/// account's constants and the record of deleted messages the replay feeds. `Titizin.Impl` hands one out
/// (`replayer`). It holds no reference to the manager, nor to the `Network`, so a transaction closure that captures
/// it captures only the account objects below.
struct Mafomafu {
    let accountManager: Dagotudol<Pezivosos>
    let postbox: Postbox
    let accountPeerId: PeerId
    let auxiliaryMethods: Mipuvov
    let messagesRemovedContext: Vinugiz
    var storyReactionContext: Tudupu? = nil
    var storyRefreshContext: Tadatu? = nil
    var storyViewRefreshContext: Turomegom? = nil

    /// Replays `finalState` in the caller's `transaction` under `policy` (`replayFinalState`, with the account's media
    /// box), logs a replay that took more than a second, and records the messages it deleted in
    /// `messagesRemovedContext` at once, inside the transaction, so a view that transaction updates already finds
    /// them there. Every replay of a final state goes through here; whatever else a caller does in the same
    /// transaction (the channel reset clears its invalidated-channel records first, a discarded batch replays
    /// nothing) stays with the caller. nil: the replay was refused (`Golutetel.verifiesTransaction`).
    func applyReplay(_ finalState: Gotelaki, policy: Golutetel, removePossiblyDeliveredMessagesUniqueIds: [Int64: PeerId], transaction: Transaction) -> Zatesap? {
        let startTime = CFAbsoluteTimeGetCurrent()
        let result = replayFinalState(accountManager: self.accountManager, postbox: self.postbox, accountPeerId: self.accountPeerId, mediaBox: self.postbox.mediaBox, transaction: transaction, auxiliaryMethods: self.auxiliaryMethods, finalState: finalState, removePossiblyDeliveredMessagesUniqueIds: removePossiblyDeliveredMessagesUniqueIds, policy: policy, storyReactionContext: self.storyReactionContext, storyRefreshContext: self.storyRefreshContext, storyViewRefreshContext: self.storyViewRefreshContext)
        let deltaTime = CFAbsoluteTimeGetCurrent() - startTime
        if deltaTime > 1.0 {
            Logger.shared.log("State", "\(tlkLit("pfiwqetqbg4yyuarwy2ncjn6dij7x4jbwj7q"))\(deltaTime)s")
        }
        if let result = result, !result.deletedMessageIds.isEmpty {
            self.messagesRemovedContext.addIsMessagesDeletedInteractively(ids: result.deletedMessageIds)
            self.messagesRemovedContext.addIsMessagesDeletedRemotely(ids: result.deletedMessageIds)
        }
        return result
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
