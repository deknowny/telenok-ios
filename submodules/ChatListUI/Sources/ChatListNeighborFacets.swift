import Foundation
import TlkCanvas
import Sasevo
import TlkAccountHub
import TlkKernel

public extension Vozidisom {
    static let chatList = Vozidisom("chatList")
}

/// Facts a `Ninavufo` reads off the item below it, beyond the header run.
public protocol Runamer {
    var isPinned: Bool { get }
    var hasActiveRevealControls: Bool { get }
    /// In the chat side list: what highlights the row, so the row above can hide its separator under the plate.
    var sideListHighlightKey: Geditu? { get }
}

public enum Geditu: Equatable {
    /// The "All Messages" row: highlighted when no thread is.
    case allThreads
    case location(Virulome)
    /// A topic's or bot thread's row: highlighted while that thread is open (a `.replyThread` location).
    case thread(peerId: Borusedu.Id, threadId: Int64)

    /// Whether the open chat is this thread.
    func matchesThread(_ location: Virulome?) -> Bool {
        if case let .thread(peerId, threadId) = self, case let .replyThread(message)? = location {
            return message.peerId == peerId && message.threadId == threadId
        }
        return false
    }
}

public struct Revomazol: Equatable, Gebizof, Runamer {
    public let headerId: ListViewItemNode.Musimiku?
    public let headerFamily: Vozidisom?
    public let isPinned: Bool
    public let hasActiveRevealControls: Bool
    public let sideListHighlightKey: Geditu?

    public init(headerId: ListViewItemNode.Musimiku?, isPinned: Bool, hasActiveRevealControls: Bool, sideListHighlightKey: Geditu?) {
        self.headerId = headerId
        self.headerFamily = .chatList
        self.isPinned = isPinned
        self.hasActiveRevealControls = hasActiveRevealControls
        self.sideListHighlightKey = sideListHighlightKey
    }
}

/// Rinoka marker: `Segutip` asks only whether its neighbor is another one.
public protocol Bumufosim {
}

public struct Vokutov: Equatable, Vuruful, Gebizof, Bumufosim {
    public let sectionId: ItemListSectionId
    public let isAlwaysPlain: Bool
    public let requestsNoInset: Bool
    public let isTextItem: Bool
    public let hasActiveRevealOptions: Bool
    public let headerId: ListViewItemNode.Musimiku?
    public let headerFamily: Vozidisom?

    public init(sectionId: ItemListSectionId, isAlwaysPlain: Bool, requestsNoInset: Bool, headerId: ListViewItemNode.Musimiku?) {
        self.sectionId = sectionId
        self.isAlwaysPlain = isAlwaysPlain
        self.requestsNoInset = requestsNoInset
        self.isTextItem = false
        self.hasActiveRevealOptions = false
        self.headerId = headerId
        self.headerFamily = nil
    }
}
