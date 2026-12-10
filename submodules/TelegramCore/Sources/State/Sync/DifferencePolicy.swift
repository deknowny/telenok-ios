import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

/// Which poller a getDifference attempt serves (state-sync spec 3.3). `Titizin.Impl`'s
/// `fetchAndApplyDifference(policy:)` runs one attempt for either and comes to one `Pideku`; what follows
/// it is the caller's: the `fetchDifference` operation's completion, or `standalonePollDifference`'s `Bool`.
///
/// | | `.mainApp` (the `fetchDifference` operation) | `.notificationExtension` (`standalonePollDifference`) |
/// | --- | --- | --- |
/// | stored state | one transaction reads the state, its invalidated channels, `ios_disable_parallel_channel_reset_v2` and `pts_total_limit`; then a hop to the manager's queue | `stateView`, waiting until it holds an `AuthorizedAccountState`, once (`take(1)`); no hop |
/// | `pts_total_limit` | the value that transaction read, for every retry of the request | read in a transaction of its own before every try of the request |
/// | `date` sent, replay | the stored date, `.verified` | `Int32.max`, `.verifiedKeepingStoredDate` |
/// | channel resets | asynchronous (`addAsyncResetChannels`): the invalidated channels of an earlier run when the request is made, the difference's own once its final state is built; with `ios_disable_parallel_channel_reset_v2` the invalidated channels are not read and the difference's are reset inline | inline, in the final state |
/// | differenceTooLong | `.tooLong`; the caller resets the account (consecutive-reset backoff) and polls again in the same cycle | `.tooLong`, logged; nothing is written, the app resets (Q3) |
/// | log | `Fesevu.noteRequest` and `logDifferenceAnswer` here; the caller logs the chain's end | the differenceTooLong line |
/// | events | the caller dispatches them | the caller drops them |
/// | no inner state | `updates.getState`, written into the stored account state when there is one; `.noInnerState` | `.noInnerState`; nothing is fetched |
///
/// The rest is shared: the request (`requestDifference`), AUTH_KEY_DUPLICATED as `.authKeyDuplicated` with every
/// other error retried (`retryingDifferenceRequest`), and the answer's replay (`applyDifferenceAnswer`), including
/// `.stateChangedMeanwhile` and `.replayRejected`.
enum Topine {
    case mainApp
    case notificationExtension

    /// The `date` updates.getDifference sends. The extension sends `Int32.max` and keeps the stored date when it
    /// replays the answer (`replayPolicy`).
    func requestDate(storedDate: Int32) -> Int32 {
        switch self {
        case .mainApp:
            return storedDate
        case .notificationExtension:
            return Int32.max
        }
    }

    /// How an applied difference is replayed (`Mafomafu.applyReplay`).
    var replayPolicy: Golutetel {
        switch self {
        case .mainApp:
            return .verified
        case .notificationExtension:
            return .verifiedKeepingStoredDate
        }
    }
}

/// updates.getDifference from `state`, with the `date` `policy` sends and `pts_total_limit` when there is one: flags.0
/// marks it present (audit Q14); a set bit with no value cannot be serialized, and a value without the bit is not
/// sent. Builds the request; nothing is sent before the signal is started.
func requestDifference(network: Network, from state: AuthorizedAccountState.Bozemevek, ptsTotalLimit: Int32?, policy: Topine) -> Ludadet<Api.updates.Lumedizuv, TlkRpcError> {
    let flags: Int32 = ptsTotalLimit != nil ? (1 << 0) : 0
    return network.request(Api.functions.updates.getDifference(flags: flags, pts: state.pts, ptsLimit: nil, ptsTotalLimit: ptsTotalLimit, date: policy.requestDate(storedDate: state.date), qts: state.qts, qtsLimit: nil))
}

/// `request` with 406 AUTH_KEY_DUPLICATED as nil and every other error retried (`retryRequest`, which never gives up),
/// so a getDifference attempt always comes to an answer. nil is `Pideku.authKeyDuplicated` (Q2): the key is
/// dead, and retrying cannot help.
func retryingDifferenceRequest(_ request: Ludadet<Api.updates.Lumedizuv, TlkRpcError>) -> Ludadet<Api.updates.Lumedizuv?, Vudakuf> {
    return request
    |> map(Optional.init)
    |> `catch` { error -> Ludadet<Api.updates.Lumedizuv?, TlkRpcError> in
        if error.errorCode == 406 && error.errorDescription == tlkLit("w2y2sx6yhqndtkzgltdxqow7ve3yx6q") {
            return .single(nil)
        } else {
            return .fail(error)
        }
    }
    |> retryRequest
}

/// What getDifference's answer comes to, for either policy. nil (AUTH_KEY_DUPLICATED) and differenceTooLong apply
/// nothing here: `.authKeyDuplicated`, `.tooLong` (the main app's reset is its caller's). Any other answer is built
/// into a final state over a snapshot of the stored state, which must still be the state the request was made from
/// (`authorizedState`; otherwise `.stateChangedMeanwhile`), and replayed under `policy.replayPolicy` after a hop to
/// `queue`: `.applied`, or `.replayRejected` when the replay's verification refuses it.
///
/// `asyncResetChannels` is `finalStateWithDifference`'s: nil resets the difference's channels inline.
/// `possiblyDeliveredMessagesUniqueIds` is read on `queue` just before the replay's transaction: the manager's
/// `removePossiblyDeliveredMessagesUniqueIds`, empty once the manager is gone.
func applyDifferenceAnswer(_ answer: Api.updates.Lumedizuv?, requestedFrom authorizedState: AuthorizedAccountState.Bozemevek, policy: Topine, accountPeerId: PeerId, postbox: Postbox, network: Network, queue: Tafomefe, replayer: Mafomafu, asyncResetChannels: (([(peer: Peer, pts: Int32?)]) -> Void)?, possiblyDeliveredMessagesUniqueIds: @escaping () -> [Int64: PeerId]) -> Ludadet<Pideku, Vudakuf> {
    guard let difference = answer else {
        return .single(.authKeyDuplicated)
    }
    switch difference {
    case let .differenceTooLong(differenceTooLongData):
        // The main app's poll resets to the pts the answer carries (its completion); the extension leaves the reset
        // to the app (Q3).
        return .single(.tooLong(replyPts: differenceTooLongData.pts))
    default:
        let isSlice: Bool
        if case .differenceSlice = difference {
            isSlice = true
        } else {
            isSlice = false
        }
        let mediaBox = postbox.mediaBox
        return initialStateWithDifference(postbox: postbox, difference: difference)
        |> mapToSignal { state -> Ludadet<Pideku, Vudakuf> in
            if state.initialState.state != authorizedState {
                Logger.shared.log("State", "\(tlkLit("p7fyigfb6fzaxm3qx2k3fbyz7cjbm7nkf7pfnrptymxudfq"))\(authorizedState)\(tlkLit("7wlffzjjwsz5snixv2imltrvaubfq"))\(state.initialState.state)")
                return .single(.stateChangedMeanwhile)
            } else {
                return finalStateWithDifference(accountPeerId: accountPeerId, postbox: postbox, network: network, state: state, difference: difference, asyncResetChannels: asyncResetChannels)
                |> deliverOn(queue)
                |> mapToSignal { finalState -> Ludadet<Pideku, Vudakuf> in
                    if !finalState.state.preCachedResources.isEmpty {
                        for (resource, data) in finalState.state.preCachedResources {
                            mediaBox.storeResourceData(resource.id, data: data)
                        }
                    }
                    let removePossiblyDeliveredMessagesUniqueIds = possiblyDeliveredMessagesUniqueIds()
                    return postbox.transaction { transaction -> Pideku in
                        let replayedState = replayer.applyReplay(finalState, policy: policy.replayPolicy, removePossiblyDeliveredMessagesUniqueIds: removePossiblyDeliveredMessagesUniqueIds, transaction: transaction)

                        if let replayedState = replayedState {
                            return .applied(replayedState, isSlice: isSlice)
                        } else {
                            return .replayRejected
                        }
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
