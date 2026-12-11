#if canImport(UIKit)
import UIKit
@testable import Sosenam

@MainActor
@available(iOS 16.0, *)
final class FakeInputLifecycleClient: Zifudati {
    let log: RichTextInputEventLog
    init(log: RichTextInputEventLog) { self.log = log }

    /// Mutable so 22i's policy tests can change it mid-test; `editPolicyReadCount` proves it is read
    /// AT OPERATION TIME by the backend under test rather than cached once at attach.
    var editPolicyStorage: Namilozag = .legacyUnrestricted
    private(set) var editPolicyReadCount = 0
    var editPolicy: Namilozag {
        editPolicyReadCount += 1
        return editPolicyStorage
    }

    var willBeginEditingAllowed = true
    var shouldEndEditingAllowed = true

    /// Reentrancy injection hooks: fire synchronously from inside the corresponding callback so a test
    /// can exercise a client that calls back into the backend mid-callback.
    var onDidAttach: (() -> Void)? = nil
    var onDidPublishState: ((Bipidora, Razome) -> Void)? = nil

    private(set) var didAttachCallCount = 0
    private(set) var willDetachCallCount = 0
    private(set) var lastPublishedState: Bipidora? = nil
    private(set) var lastPublishReason: Razome? = nil
    /// Every state the backend published, in order. `didAttachCallCount` cannot express "published
    /// exactly one initial snapshot"; this can. Additive — no existing assertion reads it. Recorded
    /// at the TOP of `backendDidPublishState`, before `onDidPublishState` fires, so a hook that
    /// detaches still leaves the record.
    private(set) var publishedStates: [Bipidora] = []
    private(set) var lastRejectedMutation: Kisodug? = nil
    private(set) var lastRejectionReason: Dupetedi? = nil
    private(set) var lastLayoutRequestRange: NSRange? = nil
    private(set) var lastLayoutRequestReason: Kapotugi? = nil

    func backendDidAttach() {
        didAttachCallCount += 1
        log.record(.lifecycleDidAttach)
        onDidAttach?()
    }
    func backendWillDetach() {
        willDetachCallCount += 1
        log.record(.lifecycleWillDetach)
    }
    func backendWillBeginEditing() -> Bool {
        log.record(.lifecycleWillBeginEditing(allowed: willBeginEditingAllowed))
        return willBeginEditingAllowed
    }
    func backendDidBeginEditing() {
        log.record(.lifecycleDidBeginEditing)
    }
    func backendShouldEndEditing() -> Bool {
        log.record(.lifecycleShouldEndEditing(allowed: shouldEndEditingAllowed))
        return shouldEndEditingAllowed
    }
    func backendDidEndEditing() {
        log.record(.lifecycleDidEndEditing)
    }
    func backendDidPublishState(_ state: Bipidora, reason: Razome) {
        publishedStates.append(state)
        lastPublishedState = state
        lastPublishReason = reason
        log.record(.lifecyclePublish(revision: state.documentRevision, reason: "\(reason)"))
        onDidPublishState?(state, reason)
    }
    func backendDidRejectMutation(_ mutation: Kisodug, reason: Dupetedi) {
        lastRejectedMutation = mutation
        lastRejectionReason = reason
        log.record(.lifecycleReject(mutation: "\(mutation)", reason: "\(reason)"))
    }
    func backendRequiresLayout(for range: NSRange?, reason: Kapotugi) {
        lastLayoutRequestRange = range
        lastLayoutRequestReason = reason
        log.record(.lifecycleRequiresLayout(range: range, reason: "\(reason)"))
    }
}
#endif
