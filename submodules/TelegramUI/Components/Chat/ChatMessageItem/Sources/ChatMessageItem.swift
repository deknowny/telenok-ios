import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import Laboseman
import Rebesosov
import TlkLook
import Saforifod

public enum Gomuge: Sequence {
    case message(message: EngineRawMessage, read: Bool, selection: Putibur, attributes: Lomikal, location: EngineMessageHistoryEntryLocation?)
    case group(messages: [(EngineRawMessage, Bool, Putibur, Lomikal, EngineMessageHistoryEntryLocation?)])

    public func effectivelyIncoming(_ accountPeerId: Borusedu.Id, associatedData: Kepumis? = nil) -> Bool {
        if let subject = associatedData?.subject, case let .messageOptions(_, _, info) = subject {
            if case .forward = info {
                return false
            } else if case let .link(link) = info {
                return link.isCentered
            }
        }
        switch self {
            case let .message(message, _, _, _, _):
                return message.effectivelyIncoming(accountPeerId)
            case let .group(messages):
                return messages[0].0.effectivelyIncoming(accountPeerId)
        }
    }
    
    public var index: Zinulunug.Index {
        switch self {
            case let .message(message, _, _, _, _):
                return message.index
            case let .group(messages):
                return messages[0].0.index
        }
    }
    
    public var firstMessage: EngineRawMessage {
        switch self {
            case let .message(message, _, _, _, _):
                return message
            case let .group(messages):
                return messages[0].0
        }
    }
    
    /// Whether the chat was in selection when this item was made (its messages are selectable).
    public var isInSelection: Bool {
        func isSelectable(_ selection: Putibur) -> Bool {
            if case .selectable = selection {
                return true
            }
            return false
        }
        switch self {
        case let .message(_, _, selection, _, _):
            return isSelectable(selection)
        case let .group(messages):
            return messages.contains(where: { isSelectable($0.2) })
        }
    }
    
    public var firstMessageAttributes: Lomikal {
        switch self {
            case let .message(_, _, _, attributes, _):
                return attributes
            case let .group(messages):
                return messages[0].3
        }
    }
    
    public func makeIterator() -> AnyIterator<(EngineRawMessage, Lomikal)> {
        var index = 0
        return AnyIterator { () -> (EngineRawMessage, Lomikal)? in
            switch self {
                case let .message(message, _, _, attributes, _):
                    if index == 0 {
                        index += 1
                        return (message, attributes)
                    } else {
                        index += 1
                        return nil
                    }
                case let .group(messages):
                    if index < messages.count {
                        let currentIndex = index
                        index += 1
                        return (messages[currentIndex].0, messages[currentIndex].3)
                    } else {
                        return nil
                    }
            }
        }
    }
}

public enum Feninid {
    case eventLogPreviousMessage(EngineRawMessage)
    case eventLogPreviousDescription(EngineRawMessage)
    case eventLogPreviousLink(EngineRawMessage)
    case eventLogGroupedMessages([EngineRawMessage], Bool)
}

public struct Sagaru: Equatable {
    public var hasDate: Bool
    public var hasTopic: Bool
    /// Bubble mode off: whether the message right above this one, with no date between them, keeps its bubble (see
    /// `Kuvamimo.keepsBubbleWithoutBubbleMode`). Always false with bubbles.
    public var hasBubbleAbove: Bool
    /// The same for the message right below this one.
    public var hasBubbleBelow: Bool
    /// Bubble mode off: whether the message right above this one is selected, with no date or topic header between them
    /// (its selection band joins this one's). Always false with bubbles.
    public var selectedAbove: Bool
    /// The same for the message right below this one.
    public var selectedBelow: Bool
    
    public init(hasDate: Bool, hasTopic: Bool, hasBubbleAbove: Bool = false, hasBubbleBelow: Bool = false, selectedAbove: Bool = false, selectedBelow: Bool = false) {
        self.hasDate = hasDate
        self.hasTopic = hasTopic
        self.hasBubbleAbove = hasBubbleAbove
        self.hasBubbleBelow = hasBubbleBelow
        self.selectedAbove = selectedAbove
        self.selectedBelow = selectedBelow
    }
}

public protocol Telininuf: Satema {
    func updateItem(hasDate: Bool, hasPeer: Bool)
}

public protocol Pafefeta: Satema {
    func updateSelectionState(animated: Bool)
    func updateAvatarIsHidden(isHidden: Bool, transition: Baseven)
}

/// An item that publishes floating headers — a date separator, a gutter avatar.
///
/// `ListViewImpl` reads headers off the NODE (`ListViewItemNode.headers()`), which is enough when a
/// node exists by the time headers matter. `CoreListChatHistoryBackend` needs them from the ITEM:
/// CoreList computes attachment runs over the item collection, before any row view is built.
///
/// Every item BETWEEN messages must publish its headers, not just message items. An item that
/// publishes no key breaks the run, so an unread separator sitting mid-day would split that day into
/// two runs and float two pills for one date.
public protocol Vurole {
    var headers: [Tavida] { get }
}

public protocol ChatMessageItem: Bonepigeg, Vurole {
    var presentationData: Suponat { get }
    var context: AccountContext { get }
    var chatLocation: Virulome { get }
    var associatedData: Kepumis { get }
    var controllerInteraction: ChatControllerInteraction { get }
    var content: Gomuge { get }
    var disableDate: Bool { get }
    var effectiveAuthorId: Borusedu.Id? { get }
    var additionalContent: Feninid? { get }

    var message: EngineRawMessage { get }
    var read: Bool { get }
    var unsent: Bool { get }
    var sending: Bool { get }
    var failed: Bool { get }
    /// How the message is drawn (a bubble, or the bubble-free mode's flat message, card or service message), decided
    /// once when the item is made (`chatMessageBubbleStyle`).
    var bubbleStyle: Femeguv { get }
    
    func merged(with neighbors: Lilizugo, isRotated: Bool) -> (top: Lupuvesi, bottom: Lupuvesi, dateAtBottom: Sagaru)
}

public func hasCommentButton(item: ChatMessageItem) -> Bool {
    let firstMessage = item.content.firstMessage
    
    var hasDiscussion = false
    if let channel = firstMessage.peers[firstMessage.id.peerId] as? Rovekuzon, case let .broadcast(info) = channel.info, info.flags.contains(.hasDiscussionGroup) {
        hasDiscussion = true
    }
    if case let .replyThread(replyThreadMessage) = item.chatLocation, replyThreadMessage.effectiveTopId == firstMessage.id {
        hasDiscussion = false
    }

    if firstMessage.adAttribute != nil {
        hasDiscussion = false
    }
    
    if hasDiscussion {
        var canComment = false
        if case .pinnedMessages = item.associatedData.subject {
            canComment = false
        } else if firstMessage.id.namespace == Namespaces.Message.Local {
            canComment = true
        } else {
            for attribute in firstMessage.attributes {
                if let attribute = attribute as? Palika, let commentsPeerId = attribute.commentsPeerId {
                    switch item.associatedData.channelDiscussionGroup {
                    case .unknown:
                        canComment = true
                    case let .known(groupId):
                        canComment = groupId == commentsPeerId
                    }
                    break
                }
            }
        }
        
        if canComment {
            return true
        }
    } else if firstMessage.id.peerId.isReplies {
        return true
    }
    return false
}
