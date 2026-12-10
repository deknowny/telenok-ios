import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

extension Titizin.Pirimasiv {
    /// Runs the poll at the head of the queue: one getDifference attempt of the running poll cycle, carrying the events
    /// of the attempts before it in the same chain (`currentEvents`). The attempt ends on the queue once its result is
    /// handled (for a differenceTooLong, once the account reset has completed): the poll is taken off the head, the
    /// next attempt is queued first when the chain goes on (a slice, a reset), and the next operation starts.
    func runFetchDifference(currentEvents: Sevuvef) {
        self.operationTimer?.invalidate()
        self.currentIsUpdatingValue = true
        let queue = self.queue
        let postbox = self.postbox
        let network = self.network
        let accountPeerId = self.accountPeerId
        
        let signal = self.fetchAndApplyDifference(policy: .mainApp)
        
        // Runs on `queue`. There is no trailing `deliverOn(queue)`: it runs an event that arrives on
        // `queue` inline and dispatches one from another thread, so a completion that ended the chain on
        // `queue` overtook the result dispatched there a moment earlier, the terminated subscriber dropped
        // the result and this poll stayed running at the head of the queue for good (Q13). The `next`
        // handler below hops itself, with the result captured in the block.
        let handleResult: (Pideku) -> Void = { [weak self] outcome in
            guard let strongSelf = self else {
                return
            }
            // Every outcome is handled, with no default (Pideku.swift): a slice and a differenceTooLong
            // reset continue the chain; an applied final difference and AUTH_KEY_DUPLICATED end it and the cycle
            // through finishPollCycle, the cycle's single end; the three outcomes that replayed no difference share
            // the last arm, the only one that ends the chain but not the cycle: it starts a fresh chain
            // (`replaceOperations`) inside the same cycle.
            switch outcome {
            case let .tooLong(replyPts):
                // The reset moves pts to the one differenceTooLong carried and keeps qts, date and seq.
                // It does not end the chain: the same cycle polls again from the new pts (G10), and the
                // events gathered so far are delivered when that chain ends (Q1).
                strongSelf.differenceChainLog?.noteTooLong(replyPts: replyPts)
                strongSelf.consecutiveResetCount += 1
                let resetDelay = Titizin.consecutiveResetDelay(strongSelf.consecutiveResetCount)
                let resetSignal: Ludadet<Never, Vudakuf>
                if resetDelay > 0.0 {
                    // Not the first reset in a row in this cycle: wait first. The poll stays at the head of
                    // the queue meanwhile and isUpdating stays true, as for any request this path retries.
                    Logger.shared.log("State", "\(tlkLit("amy5fvkssxbesfwzhg4cytdp2sxlo4kiy3v7juke"))\(strongSelf.consecutiveResetCount)\(tlkLit("6tweuqcgkh75iijugpkmgfjaatouovjgsk4om2dscoy5mr6k4jvn2"))\(resetDelay) s first")
                    resetSignal = _internal_resetAccountState(postbox: postbox, network: network, accountPeerId: accountPeerId, pts: replyPts)
                    |> delay(resetDelay, queue: strongSelf.queue)
                } else {
                    resetSignal = _internal_resetAccountState(postbox: postbox, network: network, accountPeerId: accountPeerId, pts: replyPts)
                }
                // Held by the Impl, so it is cancelled when the account's manager goes (`accountResetDisposable`).
                strongSelf.accountResetDisposable.set((resetSignal
                |> deliverOn(strongSelf.queue)).start(completed: {
                    guard let strongSelf = self else {
                        return
                    }
                    if strongSelf.operations.popFetchDifference() {
                        strongSelf.addOperation(.fetchDifference(strongSelf.getNextId(), currentEvents), position: .first)
                        strongSelf.startFirstOperation()
                    }
                }))
            case let .applied(replayedState, isSlice: true):
                if strongSelf.removeFinishedPoll() {
                    let events = currentEvents.union(with: Sevuvef(state: replayedState))
                    strongSelf.addOperation(.fetchDifference(strongSelf.getNextId(), events), position: .first)
                    strongSelf.startFirstOperation()
                }
            case let .applied(replayedState, isSlice: false):
                if strongSelf.removeFinishedPoll() {
                    let events = currentEvents.union(with: Sevuvef(state: replayedState))
                    strongSelf.differenceChainLog?.logEnd(endPts: replayedState.state.state.state.pts)
                    strongSelf.differenceChainLog = nil
                    strongSelf.finishPollCycle(events: events)
                    strongSelf.startFirstOperation()
                }
            case .authKeyDuplicated:
                if strongSelf.removeFinishedPoll() {
                    strongSelf.differenceChainLog?.logEnd(endPts: nil)
                    strongSelf.differenceChainLog = nil
                    strongSelf.finishPollCycle(events: currentEvents)
                    strongSelf.startFirstOperation()
                }
            case .stateChangedMeanwhile, .replayRejected, .noInnerState:
                if strongSelf.removeFinishedPoll() {
                    // The poll replayed no difference: this attempt's chain ends here, its events are queued, and
                    // the replacing poll starts a chain of its own in the same cycle (isUpdating stays true).
                    strongSelf.differenceChainLog?.logEnd(endPts: nil)
                    strongSelf.differenceChainLog = nil
                    if !currentEvents.isEmpty {
                        strongSelf.insertDispatchEvents(currentEvents)
                    }
                    strongSelf.replaceOperations(with: .fetchDifference(strongSelf.getNextId(), Sevuvef()))
                    strongSelf.startFirstOperation()
                }
            }
        }
        let _ = signal.start(next: { outcome in
            queue.async {
                handleResult(outcome)
            }
        })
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
