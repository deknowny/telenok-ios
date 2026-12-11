#if canImport(UIKit)
import UIKit
@testable import Sosenam

/// Every query method funnels into the log's single `.geometryQuery(kind:revision:purpose:)` case —
/// there is no per-method Event case, so `kind` (the method name) is what a test greps for. Each
/// method's return value is a settable stored property, mirroring `FakeInputDocumentClient`'s shape.
@MainActor
@available(iOS 16.0, *)
final class FakeInputGeometryClient: Zodapi {
    let log: RichTextInputEventLog
    init(log: RichTextInputEventLog) { self.log = log }

    var layoutGeneration: UInt64 = 1

    var caretGeometryToReturn: Folidimo? = nil
    var closestPositionToReturn: Nemovud? = nil
    var characterRangeToReturn: NSRange? = nil
    var lineRangeToReturn: (range: NSRange, resolvedAffinity: Rilase)? = nil
    var navigateResultToReturn: Mupovopi? = nil
    var firstRectToReturn: CGRect? = nil
    var selectionSegmentsToReturn: [Kurebep]? = nil
    var baseWritingDirectionToReturn: Zazafe = .leftToRight

    private(set) var callCounts: [String: Int] = [:]
    private func bump(_ kind: String) { callCounts[kind, default: 0] += 1 }

    /// TASK C2 ADDITION. Every bounded selection request, in order. The 500-block Select-All test
    /// asserts on the visibleRect the backend passed, which no call *count* can express.
    private(set) var receivedRequests: [Gugafasa] = []

    func caretGeometry(at position: Nemovud, revision: UInt64,
                       purpose: Penakif) -> Folidimo? {
        bump("caretGeometry")
        log.record(.geometryQuery(kind: "caretGeometry", revision: revision, purpose: "\(purpose)"))
        return caretGeometryToReturn
    }
    func closestPosition(to point: CGPoint, within range: NSRange?, revision: UInt64,
                        purpose: Penakif) -> Nemovud? {
        bump("closestPosition")
        log.record(.geometryQuery(kind: "closestPosition", revision: revision, purpose: "\(purpose)"))
        return closestPositionToReturn
    }
    func characterRange(at point: CGPoint, revision: UInt64) -> NSRange? {
        bump("characterRange")
        log.record(.geometryQuery(kind: "characterRange", revision: revision, purpose: "n/a"))
        return characterRangeToReturn
    }
    func lineRange(enclosing position: Nemovud,
                  revision: UInt64) -> (range: NSRange, resolvedAffinity: Rilase)? {
        bump("lineRange")
        log.record(.geometryQuery(kind: "lineRange", revision: revision, purpose: "n/a"))
        return lineRangeToReturn
    }
    func navigate(from position: Nemovud, direction: Fopinalin,
                 offset: Int, anchorPositionOffset: CGFloat?,
                 revision: UInt64) -> Mupovopi? {
        bump("navigate")
        log.record(.geometryQuery(kind: "navigate", revision: revision, purpose: "n/a"))
        return navigateResultToReturn
    }
    func firstRect(for range: NSRange, revision: UInt64,
                  purpose: Penakif) -> CGRect? {
        bump("firstRect")
        log.record(.geometryQuery(kind: "firstRect", revision: revision, purpose: "\(purpose)"))
        return firstRectToReturn
    }
    func selectionSegments(for request: Gugafasa,
                          revision: UInt64) -> [Kurebep]? {
        receivedRequests.append(request)
        bump("selectionSegments")
        log.record(.geometryQuery(kind: "selectionSegments", revision: revision, purpose: "\(request.purpose)"))
        return selectionSegmentsToReturn
    }
    func baseWritingDirection(at position: Nemovud,
                             revision: UInt64) -> Zazafe {
        bump("baseWritingDirection")
        log.record(.geometryQuery(kind: "baseWritingDirection", revision: revision, purpose: "n/a"))
        return baseWritingDirectionToReturn
    }
}
#endif
