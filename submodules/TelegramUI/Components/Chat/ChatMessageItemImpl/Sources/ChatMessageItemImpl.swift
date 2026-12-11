import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import Tumidela
import TlkFeedMedia
import PersistentStringHash
import Rebesosov
import Laboseman
import Negedezut
import Saforifod
import Lapusaka
import Vimasa
import Nepolaf
import Tapafedem

public final class ChatMessageItemImpl: ChatMessageItem, CustomStringConvertible {
    public let presentationData: Suponat
    public let context: AccountContext
    public let chatLocation: Virulome
    public let associatedData: Kepumis
    public let controllerInteraction: ChatControllerInteraction
    public let content: Gomuge
    public let disableDate: Bool
    public let effectiveAuthorId: Borusedu.Id?
    public let additionalContent: Feninid?
    public let bubbleStyle: Femeguv
    
    let dateHeader: Tezekobe
    let topicHeader: Tezekobe?
    let avatarHeader: Tudodir?

    public let headers: [Tavida]

    /// Computed, not stored: evaluated only when an adjacent item is laid out or diffed, and it
    /// costs the same media/attribute walk the merge computation already did per layout. Items are
    /// created for every entry in the filtered view, most of which never reach layout, so storing
    /// it would pay that cost for all of them.
    public var neighborDescriptor: Telala {
        return Telala(Dokufebi.message(
            dateHeaderId: self.dateHeader.id,
            topicHeaderId: self.topicHeader?.id,
            merge: Kuvamimo(message: self.message,
                                               accountPeerId: self.context.account.peerId,
                                               bubbleless: !self.presentationData.chatBubbleCorners.bubbleMode),
            isSelected: self.presentationData.chatBubbleCorners.bubbleMode ? nil : chatMessageBubblelessNeighborSelection(bubbleMode: false, selected: self.selectedStates, drawsBand: self.drawsBubblelessSelectionBand)
        ))
    }

    public var message: EngineRawMessage {
        switch self.content {
            case let .message(message, _, _, _, _):
                return message
            case let .group(messages):
                return messages[0].0
        }
    }
    
    public var read: Bool {
        switch self.content {
            case let .message(_, read, _, _, _):
                return read
            case let .group(messages):
                return messages[0].1
        }
    }
    
    public var unsent: Bool {
        switch self.content {
            case let .message(message, _, _, _, _):
                return message.flags.contains(.Unsent)
            case let .group(messages):
                return messages[0].0.flags.contains(.Unsent)
        }
    }
    
    public var sending: Bool {
        switch self.content {
            case let .message(message, _, _, _, _):
                return message.flags.contains(.Sending)
            case let .group(messages):
                return messages[0].0.flags.contains(.Sending)
        }
    }
    
    public var failed: Bool {
        switch self.content {
        case let .message(message, _, _, _, _):
            return message.flags.contains(.Failed)
        case let .group(messages):
            return messages[0].0.flags.contains(.Failed)
        }
    }
    
    public var pinToEdgeWithInset: Bool {
        switch self.content {
        case let .message(_, _, _, attributes, _):
            return attributes.pinToTop
        case let .group(messages):
            return messages[0].3.pinToTop
        }
    }
    
    public init(presentationData: Suponat, context: AccountContext, chatLocation: Virulome, associatedData: Kepumis, controllerInteraction: ChatControllerInteraction, content: Gomuge, disableDate: Bool = false, additionalContent: Feninid? = nil) {
        self.presentationData = presentationData
        self.context = context
        self.chatLocation = chatLocation
        self.associatedData = associatedData
        self.controllerInteraction = controllerInteraction
        self.content = content
        self.disableDate = disableDate || !controllerInteraction.chatIsRotated
        self.additionalContent = additionalContent
        
        var isMessageOptions = false
        if case .messageOptions = associatedData.subject {
            isMessageOptions = true
        }
        let bubbleStyle = chatMessageBubbleStyle(bubbleMode: presentationData.chatBubbleCorners.bubbleMode, isMessageOptions: isMessageOptions, incoming: content.effectivelyIncoming(context.account.peerId, associatedData: associatedData), message: content.firstMessage)
        self.bubbleStyle = bubbleStyle
        
        var avatarHeader: Tudodir?
        let incoming = content.effectivelyIncoming(self.context.account.peerId)
        let isEphemeralMessage = Namespaces.Message.allEphemeral.contains(content.firstMessage.id.namespace) || Namespaces.Message.allWelcomeMessages.contains(content.firstMessage.id.namespace)
        let isEphemeralBroadcastMessage: Bool
        if isEphemeralMessage, let channel = content.firstMessage.peers[content.firstMessage.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
            isEphemeralBroadcastMessage = true
        } else {
            isEphemeralBroadcastMessage = false
        }
        
        var effectiveAuthor: EngineRawPeer?
        var displayAuthorInfo: Bool
        
        let messagePeerId: Borusedu.Id = chatLocation.peerId ?? content.firstMessage.id.peerId
        var headerSeparableThreadId: Int64?
        var headerDisplayPeer: Tezekobe.Zosufo?
        
        do {
            let peerId = messagePeerId
            if peerId.isRepliesOrSavedMessages(accountPeerId: context.account.peerId) {
                if let forwardInfo = content.firstMessage.forwardInfo {
                    effectiveAuthor = forwardInfo.author
                    if effectiveAuthor == nil, let authorSignature = forwardInfo.authorSignature  {
                        effectiveAuthor = Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.Empty, id: Borusedu.Id.Id._internalFromInt64Value(Int64(authorSignature.persistentHashValue % 32))), accessHash: nil, firstName: authorSignature, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
                    }
                }
                if let sourceAuthorInfo = content.firstMessage.sourceAuthorInfo {
                    if let originalAuthor = sourceAuthorInfo.originalAuthor, let peer = content.firstMessage.peers[originalAuthor] {
                        effectiveAuthor = peer
                    } else if let authorSignature = sourceAuthorInfo.originalAuthorName {
                        effectiveAuthor = Veponis(id: Borusedu.Id(namespace: Namespaces.Peer.Empty, id: Borusedu.Id.Id._internalFromInt64Value(Int64(authorSignature.persistentHashValue % 32))), accessHash: nil, firstName: authorSignature, lastName: nil, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
                    }
                }
                if peerId.isVerificationCodes && effectiveAuthor == nil {
                    effectiveAuthor = content.firstMessage.author
                }
                displayAuthorInfo = incoming && effectiveAuthor != nil
            } else {
                effectiveAuthor = content.firstMessage.author
                for attribute in content.firstMessage.attributes {
                    if let attribute = attribute as? Gipuki {
                        effectiveAuthor = content.firstMessage.peers[attribute.messageId.peerId]
                        break
                    }
                }
                displayAuthorInfo = incoming && peerId.isGroupOrChannel && effectiveAuthor != nil
                
                if let _ = content.firstMessage.guestChatAttribute {
                    displayAuthorInfo = true
                }
                
                // Without bubbles, in a chat with a person their avatar and name head their runs, as in a group, so their
                // side reads apart from yours; the item nodes keep the avatar column clear from the same answer.
                if bubbleStyle.isBubbleless, chatMessageBubblelessPrivateChatHasAvatar(style: bubbleStyle, isPreview: presentationData.isPreview, chatPeer: content.firstMessage.peers[peerId].flatMap({ Borusedu($0) })) {
                    displayAuthorInfo = effectiveAuthor != nil
                }
                
                if let chatPeer = content.firstMessage.peers[content.firstMessage.id.peerId], chatPeer.isForumOrMonoForum {
                    if case .replyThread = chatLocation {
                        if chatPeer.isMonoForum && chatLocation.threadId != context.account.peerId.toInt64() {
                            displayAuthorInfo = false
                        }
                    } else {
                        if chatPeer.isMonoForum {
                            if let chatPeer = chatPeer as? Rovekuzon, let linkedMonoforumId = chatPeer.linkedMonoforumId, let mainChannel = content.firstMessage.peers[linkedMonoforumId] as? Rovekuzon, mainChannel.hasPermission(.manageDirect) {
                                headerSeparableThreadId = content.firstMessage.threadId
                                
                                if let threadId = content.firstMessage.threadId, let peer = content.firstMessage.peers[Borusedu.Id(threadId)] {
                                    headerDisplayPeer = Tezekobe.Zosufo(contents: .peer(Borusedu(peer)))
                                }
                            }
                        } else if let threadId = content.firstMessage.threadId {
                            if let threadInfo = content.firstMessage.associatedThreadInfo {
                                headerSeparableThreadId = content.firstMessage.threadId
                                headerDisplayPeer = Tezekobe.Zosufo(contents: .thread(id: threadId, info: threadInfo))
                            } else if content.firstMessage.threadId == Zinulunug.newTopicThreadId {
                                headerSeparableThreadId = content.firstMessage.threadId
                                headerDisplayPeer = Tezekobe.Zosufo(contents: .thread(id: threadId, info: EngineRawMessage.Leguma(
                                    title: presentationData.strings.Chat_MessageHeaderBotNewThread,
                                    icon: nil,
                                    iconColor: 0,
                                    isClosed: false
                                )))
                            }
                        }
                    }
                }
            }
        }
        
        self.effectiveAuthorId = effectiveAuthor?.id
        
        var isScheduledMessages = false
        if case .scheduledMessages = associatedData.subject {
            isScheduledMessages = true
        }
        
        self.dateHeader = Tezekobe(timestamp: content.index.timestamp, separableThreadId: nil, scheduled: isScheduledMessages, displayHeader: nil, presentationData: presentationData, controllerInteraction: controllerInteraction, context: context, action: { timestamp, alreadyThere in
            var calendar = NSCalendar.current
            calendar.timeZone = TimeZone(abbreviation: "UTC")!
            let date = Date(timeIntervalSince1970: TimeInterval(timestamp))
            let components = calendar.dateComponents([.year, .month, .day], from: date)

            if let date = calendar.date(from: components) {
                controllerInteraction.navigateToFirstDateMessage(Int32(date.timeIntervalSince1970), alreadyThere)
            }
        })
        
        if let headerSeparableThreadId, let headerDisplayPeer, !(associatedData.subject?.isService ?? false) {
            self.topicHeader = Tezekobe(timestamp: content.index.timestamp, separableThreadId: headerSeparableThreadId, scheduled: false, displayHeader: headerDisplayPeer, presentationData: presentationData, controllerInteraction: controllerInteraction, context: context, action: { _, _ in
                controllerInteraction.updateChatLocationThread(headerSeparableThreadId, nil)
            })
        } else {
            self.topicHeader = nil
        }
        
        if displayAuthorInfo {
            let message = content.firstMessage
            // Without bubbles a service message, expired media included, has no avatar beside it.
            var hasActionMedia = bubbleStyle == .bubblelessService
            for media in message.media {
                if media is Vavilozu {
                    // Bubble mode off: a call is a card from the person, avatar included.
                    if bubbleStyle == .bubblelessCard {
                        continue
                    }
                    hasActionMedia = true
                    break
                }
            }
            var isBroadcastChannel = false
            if case .peer = chatLocation {
                if let peer = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = peer.info {
                    isBroadcastChannel = true
                }
            } else if case let .replyThread(replyThreadMessage) = chatLocation, replyThreadMessage.isChannelPost, replyThreadMessage.effectiveTopId == message.id {
                isBroadcastChannel = true
            }
            
            var hasAvatar = false
            if !hasActionMedia && !isEphemeralBroadcastMessage {
                if !isBroadcastChannel {
                    if let channel = message.peers[message.id.peerId] as? Rovekuzon, channel.isMonoForum, chatLocation.threadId != nil {
                    } else {
                        hasAvatar = true
                    }
                } else if let channel = message.peers[message.id.peerId] as? Rovekuzon, case let .broadcast(info) = channel.info {
                    if info.flags.contains(.messagesShouldHaveProfiles) {
                        hasAvatar = true
                        effectiveAuthor = message.author
                    }
                }
            }
            
            if hasAvatar {
                if let effectiveAuthor = effectiveAuthor {
                    var storyStats: EnginePeerStoryStats?
                    if case .peer(id: context.account.peerId) = chatLocation {
                    } else {
                        switch content {
                        case let .message(_, _, _, attributes, _):
                            storyStats = attributes.authorStoryStats
                        case let .group(messages):
                            storyStats = messages.first?.3.authorStoryStats
                        }
                    }
                    
                    avatarHeader = Tudodir(timestamp: content.index.timestamp, peerId: effectiveAuthor.id, peer: Borusedu(effectiveAuthor), messageReference: MessageReference(message), message: Zinulunug(message), presentationData: presentationData, context: context, controllerInteraction: controllerInteraction, storyStats: storyStats)
                }
            }
        }
        self.avatarHeader = avatarHeader
        
        var headers: [Tavida] = []
        if !self.disableDate {
            headers.append(self.dateHeader)
            if let topicHeader = self.topicHeader {
                headers.append(topicHeader)
            }
        }
        if case .messageOptions = associatedData.subject {
            headers = []
        }
        if !controllerInteraction.chatIsRotated {
            headers = []
        }
        if let avatarHeader = self.avatarHeader {
            headers.append(avatarHeader)
        }
        self.headers = headers
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        var viewClassName: AnyClass = ChatMessageBubbleItemNode.self
        
        loop: for media in self.message.media {
            if let networkMediaFile = media as? Zozomeki {
                if networkMediaFile.isVideoSticker {
                    viewClassName = ChatMessageAnimatedStickerItemNode.self
                    break loop
                }
                if networkMediaFile.isAnimatedSticker, let size = networkMediaFile.size, size > 0 && size <= 128 * 1024 {
                    if self.message.id.peerId.namespace == Namespaces.Peer.SecretChat {
                        if networkMediaFile.fileId.namespace == Namespaces.Media.CloudFile {
                            var isValidated = false
                            for attribute in networkMediaFile.attributes {
                                if case .hintIsValidated = attribute {
                                    isValidated = true
                                    break
                                }
                            }
                            
                            inner: for attribute in networkMediaFile.attributes {
                                if case let .Sticker(_, packReference, _) = attribute {
                                    if case .name = packReference {
                                        viewClassName = ChatMessageAnimatedStickerItemNode.self
                                    } else if isValidated {
                                        viewClassName = ChatMessageAnimatedStickerItemNode.self
                                    }
                                    break inner
                                }
                            }
                        }
                    } else {
                        viewClassName = ChatMessageAnimatedStickerItemNode.self
                    }
                    break loop
                }
                for attribute in networkMediaFile.attributes {
                    switch attribute {
                        case .Sticker:
                            if let size = networkMediaFile.size, size > 0 && size <= 512 * 1024 {
                                viewClassName = ChatMessageStickerItemNode.self
                            }
                            break loop
                        case let .Video(_, _, flags, _, _, _):
                            if flags.contains(.instantRoundVideo) {
                                viewClassName = ChatMessageBubbleItemNode.self
                                break loop
                            }
                        default:
                            break
                    }
                }
            } else if media is Vavilozu {
                viewClassName = ChatMessageBubbleItemNode.self
            } else if media is Poferum {
                viewClassName = ChatMessageBubbleItemNode.self
            } else if media is Zurorik {
                viewClassName = ChatMessageAnimatedStickerItemNode.self
            }
        }
        
        // The chat feed's own photo bubble (task t-telenok-ui-s2a-messages, behind its internal switch, off by default):
        // one photo without a caption; every other message keeps the chat's own bubble in the same feed.
        if viewClassName == ChatMessageBubbleItemNode.self && TlkFeedMediaSwitch.isEnabled && TlkFeedMediaSwitch.canDraw(self) {
            viewClassName = TlkPhotoBubbleNode.self
        }
        
        if viewClassName == ChatMessageBubbleItemNode.self && self.presentationData.largeEmoji && self.message.media.isEmpty && !self.message.attributes.contains(where: { $0 is Feponob }) {
            if case let .message(_, _, _, attributes, _) = self.content {
                switch attributes.contentTypeHint {
                    case .largeEmoji:
                        viewClassName = ChatMessageStickerItemNode.self
                    case .animatedEmoji:
                        viewClassName = ChatMessageAnimatedStickerItemNode.self
                    default:
                        break
                }
            }
        }
        
        let configure = {
            let node = (viewClassName as! ChatMessageItemView.Type).init(rotated: self.controllerInteraction.chatIsRotated)
            node.setupItem(self, synchronousLoad: synchronousLoads)
            
            let nodeLayout = node.asyncLayout()
            let (top, bottom, dateAtBottom) = self.merged(with: Lilizugo(neighbors), isRotated: self.controllerInteraction.chatIsRotated)
            
            var disableDate = self.disableDate
            if let subject = self.associatedData.subject, case let .messageOptions(_, _, info) = subject {
                switch info {
                case .reply, .link:
                    disableDate = true
                default:
                    break
                }
            }
            
            let (layout, apply) = nodeLayout(self, params, top, bottom, disableDate ? Sagaru(hasDate: false, hasTopic: false, hasBubbleAbove: dateAtBottom.hasBubbleAbove, hasBubbleBelow: dateAtBottom.hasBubbleBelow) : dateAtBottom)
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            node.safeInsets = UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset)
            
            node.updateSelectionState(animated: false)
            node.updateHighlightedState(animated: false)
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { info in
                        apply(.None, info, synchronousLoads)
                    })
                })
            }
        }
        if Thread.isMainThread {
            async {
                configure()
            }
        } else {
            configure()
        }
    }
    
    public func merged(with neighbors: Lilizugo, isRotated: Bool) -> (top: Lupuvesi, bottom: Lupuvesi, dateAtBottom: Sagaru) {
        var top = neighbors.previous
        var bottom = neighbors.next
        if !isRotated {
            let previousTop = top
            top = bottom
            bottom = previousTop
        }

        let bubbleless = !self.presentationData.chatBubbleCorners.bubbleMode
        let selfFingerprint = Kuvamimo(message: self.message,
                                                          accountPeerId: self.context.account.peerId,
                                                          bubbleless: bubbleless)
        let isWelcomeMessage = Namespaces.Message.allWelcomeMessages.contains(self.message.id.namespace)

        var mergedTop: Lupuvesi = .none
        var mergedBottom: Lupuvesi = .none
        var dateAtBottom = Sagaru(hasDate: false, hasTopic: false)

        if case let .message(topDateHeaderId, _, topMerge, _) = top {
            if topDateHeaderId != self.dateHeader.id && !isWelcomeMessage {
                mergedBottom = .none
            } else if bubbleless {
                // Bubble mode off: runs merge by author and time, whatever their media (`chatMessageBubblelessMerge`).
                mergedBottom = chatMessageBubblelessMerge(upper: selfFingerprint, lower: topMerge)
                dateAtBottom.hasBubbleBelow = topMerge.keepsBubbleWithoutBubbleMode
            } else {
                mergedBottom = chatMessageMerge(upper: selfFingerprint, lower: topMerge)
            }
        }

        switch bottom {
        case let .message(bottomDateHeaderId, bottomTopicHeaderId, bottomMerge, _):
            if bottomDateHeaderId != self.dateHeader.id && !isWelcomeMessage {
                mergedTop = .none
                dateAtBottom.hasDate = true
            }
            if let topicHeader = self.topicHeader, bottomTopicHeaderId != topicHeader.id {
                mergedTop = .none
                dateAtBottom.hasTopic = true
            }

            if !(dateAtBottom.hasDate || dateAtBottom.hasTopic) {
                if bubbleless {
                    mergedTop = chatMessageBubblelessMerge(upper: bottomMerge, lower: selfFingerprint)
                    dateAtBottom.hasBubbleAbove = bottomMerge.keepsBubbleWithoutBubbleMode
                } else {
                    mergedTop = chatMessageMerge(upper: bottomMerge, lower: selfFingerprint)
                }
            }
        case let .unread(bottomDateHeaderId), let .replyCount(bottomDateHeaderId):
            if bottomDateHeaderId != self.dateHeader.id {
                dateAtBottom.hasDate = true
            }
            if self.topicHeader != nil {
                dateAtBottom.hasTopic = true
            }
        case nil:
            dateAtBottom.hasDate = true
            if self.topicHeader != nil {
                dateAtBottom.hasTopic = true
            }
        }

        if bubbleless {
            // `bottom` is the row above this one and `top` the row below (see the swap for unrotated lists above).
            let selectedNeighbors = chatMessageBubblelessSelectedNeighbors(above: bottom, below: top, dateHeaderId: self.dateHeader.id, topicHeaderId: self.topicHeader?.id)
            dateAtBottom.selectedAbove = selectedNeighbors.above
            dateAtBottom.selectedBelow = selectedNeighbors.below
        }

        return (mergedTop, mergedBottom, dateAtBottom)
    }
    
    /// Whether this item draws a selection band without bubbles, as the item nodes decide.
    private var drawsBubblelessSelectionBand: Bool {
        var isRoundVideo = false
        var isUnsupportedMessage = false
        for (message, _) in self.content {
            for media in message.media {
                if let file = media as? Zozomeki, file.isInstantVideo {
                    isRoundVideo = true
                } else if media is Pomeneka {
                    isUnsupportedMessage = true
                }
            }
        }
        return chatMessageBubblelessItemDrawsSelectionBand(style: self.bubbleStyle, isRoundVideo: isRoundVideo, isUnsupportedMessage: isUnsupportedMessage)
    }
    
    /// Whether each message of this item is selected, for the bubble-free neighbour descriptor.
    private var selectedStates: [Bool] {
        func isSelected(_ selection: Putibur) -> Bool {
            if case let .selectable(selected, _) = selection {
                return selected
            }
            return false
        }
        switch self.content {
        case let .message(_, _, selection, _, _):
            return [isSelected(selection)]
        case let .group(messages):
            return messages.map { isSelected($0.2) }
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? ChatMessageItemView {
                nodeValue.setupItem(self, synchronousLoad: false)
                
                let nodeLayout = nodeValue.asyncLayout()
                
                let isRotated = self.controllerInteraction.chatIsRotated
                
                async {
                    let (top, bottom, dateAtBottom) = self.merged(with: Lilizugo(neighbors), isRotated: isRotated)
                    
                    var disableDate = self.disableDate
                    if let subject = self.associatedData.subject, case let .messageOptions(_, _, info) = subject {
                        switch info {
                        case .reply, .link:
                            disableDate = true
                        default:
                            break
                        }
                    }
                    
                    let (layout, apply) = nodeLayout(self, params, top, bottom, disableDate ? Sagaru(hasDate: false, hasTopic: false, hasBubbleAbove: dateAtBottom.hasBubbleAbove, hasBubbleBelow: dateAtBottom.hasBubbleBelow) : dateAtBottom)
                    Tafomefe.mainQueue().async {
                        completion(layout, { info in
                            apply(animation, info, false)
                            if let nodeValue = node() as? ChatMessageItemView {
                                nodeValue.safeInsets = UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset)
                                nodeValue.updateSelectionState(animated: false)
                                nodeValue.updateHighlightedState(animated: false)
                            }
                        })
                    }
                }
            }
        }
    }
    
    public var description: String {
        return "\(tlkLit("hsoueftuv6t6gts6yrqmgelvkr6wx2skdu"))\(self.message.id), text: \"\(self.message.text)\")"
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
