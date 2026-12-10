import Foundation
import UIKit
import TlkKernel
import TelenokFeedProtocol

/// A file's type as the card tells them apart (TelenokFeedCardMediaType).
func telenokFeedCardMediaType(_ file: Zozomeki) -> TelenokFeedCardMediaType {
    return TelenokFeedCardMediaType.file(isVideo: file.isVideo, isAnimated: file.isAnimated, isRoundVideo: file.isInstantVideo, isSticker: file.isSticker || file.isAnimatedSticker || file.isVideoSticker)
}

/// One card of the feed: a channel post (an album is one post), read from Telegram's own messages.
public struct TelenokFeedPost: Equatable {
    public enum Picture: Equatable {
        case photo(Pelagif, message: Zinulunug.Id)
        case video(Zozomeki, message: Zinulunug.Id)

        public static func ==(lhs: Picture, rhs: Picture) -> Bool {
            switch (lhs, rhs) {
            case let (.photo(l, lm), .photo(r, rm)):
                return l.imageId == r.imageId && lm == rm
            case let (.video(l, lm), .video(r, rm)):
                return l.fileId == r.fileId && lm == rm
            default:
                return false
            }
        }

        var messageId: Zinulunug.Id {
            switch self {
            case let .photo(_, id), let .video(_, id):
                return id
            }
        }

        /// How the card draws it (hub 14830: an animation as a photo, playing, nothing over it).
        var drawing: TelenokFeedCardMediaDrawing {
            switch self {
            case .photo:
                return TelenokFeedCardMediaDrawing.of(.photo)
            case let .video(file, _):
                return TelenokFeedCardMediaDrawing.of(telenokFeedCardMediaType(file))
            }
        }

        /// Width / height of the picture (1 when unknown).
        var aspect: CGFloat {
            switch self {
            case let .photo(image, _):
                if let size = largestImageRepresentation(image.representations)?.dimensions.cgSize, size.height > 0.0 {
                    return size.width / size.height
                }
            case let .video(file, _):
                if let size = file.dimensions?.cgSize, size.height > 0.0 {
                    return size.width / size.height
                }
            }
            return 1.0
        }
    }

    public struct Link: Equatable {
        public var site: String
        public var title: String
        public var text: String
        public var url: String
        public var image: Pelagif?

        public static func ==(lhs: Link, rhs: Link) -> Bool {
            return lhs.site == rhs.site && lhs.title == rhs.title && lhs.text == rhs.text && lhs.url == rhs.url && lhs.image?.imageId == rhs.image?.imageId
        }
    }

    public let id: Zinulunug.Id
    public let messages: [Zinulunug]
    public let peer: Borusedu
    public let text: String
    public let entities: [Vafumelu]
    public let pictures: [Picture]
    public let link: Link?
    /// What Telegram's own bubble draws in the card (TelenokFeedBubbleSlot): the post's messages with everything the
    /// card does not lay out itself (GIFs, round videos, voice, music, files, stickers, polls, places, contacts,
    /// games, invoices) and, when it has spoilers or custom emoji, its text. Empty: the card draws it all.
    public let bubbleMessages: [Zinulunug]
    /// The text is drawn by the bubble (`bubbleMessages`), not by the card.
    public let textInBubble: Bool
    /// Something in the post needs the chat to act on (a purchase, a game, a story, paid media, a type this app does not
    /// know): the card offers «Открыть в Telegram».
    public let needsChat: Bool
    /// The post's inline buttons (a channel post's reply_markup) and the message that carries them: the card draws
    /// them in rows of their own under the reactions, as Telegram does under a channel post (TelenokFeedPostButtons).
    public let inlineButtons: (message: Zinulunug, markup: Bazaze)?
    /// «Переслано из …»: where a forwarded post comes from.
    public let forwardedFrom: String?
    public let date: Int32
    public let isVerified: Bool
    public let isJoined: Bool
    /// The post's first hashtag as a topic («#путешествия» → «Путешествия»).
    public let topic: String?
    public let likes: Int
    public let isLiked: Bool
    public let comments: Int
    public let commenters: [Borusedu]
    public let shares: Int
    public let views: Int
    public let hasComments: Bool
    /// Whether the card shows the comments row (TelenokFeedCommentsRow): a channel post with a discussion group
    /// shows it with no comments too, «Прокомментировать», as Telegram's chat does.
    public let showsCommentsRow: Bool
    /// The message whose comments the post shows (an album's one with the thread), as the chat opens them.
    public let commentsMessageId: Zinulunug.Id

    public static func ==(lhs: TelenokFeedPost, rhs: TelenokFeedPost) -> Bool {
        if lhs.id != rhs.id || lhs.messages.count != rhs.messages.count {
            return false
        }
        for i in 0 ..< lhs.messages.count {
            if lhs.messages[i] != rhs.messages[i] {
                return false
            }
        }
        return lhs.isJoined == rhs.isJoined && lhs.peer == rhs.peer && lhs.commenters.map(\.id) == rhs.commenters.map(\.id)
    }

    /// The message whose reactions the post shows and sets: the one of an album that carries them, else its first.
    public var reactionMessage: Zinulunug {
        return self.messages.first(where: { message in message.attributes.contains(where: { $0 is Fodamez }) }) ?? self.messages[0]
    }

    /// The media shape the adaptive layout reads.
    public var mediaShape: TelenokFeedPostShape.Media? {
        if self.pictures.count > 1 {
            return .album(count: self.pictures.count)
        }
        if let picture = self.pictures.first {
            switch picture {
            case .photo:
                return .photo
            case .video:
                if picture.drawing.laidOutAsPhoto {
                    return .photo
                }
                return .video(aspect: picture.aspect)
            }
        }
        if let link = self.link {
            return .link(hasImage: link.image != nil)
        }
        return nil
    }

    public var shape: TelenokFeedPostShape {
        if self.pictures.count == 1, let picture = self.pictures.first, picture.drawing.alwaysWide {
            // An animation spans the card above the text whatever the text's length (hub 14830), not a thumbnail.
            return .photoLead
        }
        // Text the bubble draws is not the card's to place beside a picture.
        return TelenokFeedPostShape.of(text: self.textInBubble ? "" : self.text, media: self.mediaShape)
    }

    /// nil for a message that is not a channel post the feed can show.
    public init?(messages: [Zinulunug], accountPeerId: Borusedu.Id, commenterPeers: [Borusedu.Id: Borusedu]) {
        let sorted = messages.sorted(by: { $0.id < $1.id })
        guard let first = sorted.first, let peer = first.peers[first.id.peerId] else {
            return nil
        }
        self.id = first.id
        self.messages = sorted
        self.peer = Borusedu(peer)

        let textMessage = sorted.first(where: { !$0.text.isEmpty }) ?? first
        self.text = textMessage.text
        var entities: [Vafumelu] = []
        for attribute in textMessage.attributes {
            if let attribute = attribute as? Lenemamol {
                entities = attribute.entities
            }
        }
        self.entities = entities

        let textInBubble = telenokFeedTextNeedsBubble(entities)
        self.textInBubble = textInBubble
        var pictures: [Picture] = []
        var link: Link?
        var bubbleMessages: [Zinulunug] = []
        var needsChat = false
        var inlineButtons: (message: Zinulunug, markup: Bazaze)?
        for message in sorted {
            var kept: [Tufesofu] = []
            for media in message.engineMedia {
                switch TelenokFeedMediaKind.of(media) {
                case .picture:
                    if let image = media._asMedia() as? Pelagif {
                        pictures.append(.photo(image, message: message.id))
                    } else if let file = media._asMedia() as? Zozomeki {
                        pictures.append(.video(file, message: message.id))
                    }
                case .link:
                    if textInBubble && message.id == textMessage.id {
                        // The link preview goes with its text into the bubble.
                        kept.append(media)
                    } else if let webpage = media._asMedia() as? Lirodo, case let .Loaded(content) = webpage.content {
                        link = Link(site: content.websiteName ?? URL(string: content.url)?.host ?? content.displayUrl, title: content.title ?? "", text: content.text ?? "", url: content.url, image: content.image)
                    }
                case .bubble:
                    kept.append(media)
                case .bubbleNeedsChat:
                    kept.append(media)
                    needsChat = true
                }
            }
            if inlineButtons == nil, let markup = message.attributes.first(where: { $0 is Bazaze }) as? Bazaze, markup.flags.contains(.inline), !markup.rows.isEmpty {
                inlineButtons = (message, markup)
            }
            let withText = textInBubble && message.id == textMessage.id && !message.text.isEmpty
            if !kept.isEmpty || withText {
                bubbleMessages.append(telenokFeedBubbleMessage(message, media: kept, keepText: withText, keepReply: false))
            }
        }
        self.pictures = pictures
        self.link = pictures.isEmpty ? link : nil
        self.bubbleMessages = bubbleMessages
        if !textInBubble && self.text.isEmpty && pictures.isEmpty && link == nil && bubbleMessages.isEmpty {
            // Nothing the feed can draw: at least the way to it.
            needsChat = true
        }
        self.needsChat = needsChat
        self.inlineButtons = inlineButtons
        var forwardedFrom: String?
        if let info = first.forwardInfo {
            forwardedFrom = (info.source ?? info.author).flatMap { Borusedu($0).compactDisplayTitle } ?? info.authorSignature
        }
        self.forwardedFrom = forwardedFrom
        self.date = first.timestamp

        if case let .channel(channel) = self.peer {
            self.isVerified = channel.flags.contains(.isVerified)
            self.isJoined = channel.participationStatus == .member
        } else {
            self.isVerified = false
            self.isJoined = true
        }

        var topic: String?
        for entity in entities {
            if case .Hashtag = entity.type {
                let utf16 = self.text.utf16
                let lower = utf16.index(utf16.startIndex, offsetBy: min(entity.range.lowerBound, utf16.count))
                let upper = utf16.index(utf16.startIndex, offsetBy: min(entity.range.upperBound, utf16.count))
                if let tag = String(utf16[lower ..< upper]) {
                    topic = telenokFeedTopicTitle(hashtag: tag)
                }
                break
            }
        }
        if topic == nil, let tag = telenokFeedFirstHashtag(self.text) {
            topic = telenokFeedTopicTitle(hashtag: tag)
        }
        self.topic = topic

        var likes = 0
        var isLiked = false
        var comments = 0
        var commenters: [Borusedu] = []
        var hasComments = false
        var hasDiscussionGroup = false
        var commentsMessageId = first.id
        var shares = 0
        var views = 0
        for message in sorted {
            if let reactions = mergedMessageReactions(attributes: message.attributes, isTags: false) {
                for reaction in reactions.reactions {
                    likes += Int(reaction.count)
                    if reaction.isSelected {
                        isLiked = true
                    }
                }
            }
            for attribute in message.attributes {
                if let attribute = attribute as? Palika {
                    if !hasComments {
                        commentsMessageId = message.id
                    }
                    hasComments = true
                    if attribute.commentsPeerId != nil {
                        hasDiscussionGroup = true
                    }
                    comments = max(comments, Int(attribute.count))
                    for peerId in attribute.latestUsers {
                        if let peer = commenterPeers[peerId] ?? message.peers[peerId].flatMap(Borusedu.init), !commenters.contains(where: { $0.id == peer.id }) {
                            commenters.append(peer)
                        }
                    }
                } else if let attribute = attribute as? Fenutur {
                    views = max(views, attribute.count)
                } else if let attribute = attribute as? Ropikimi {
                    shares = max(shares, attribute.count)
                }
            }
        }
        self.likes = likes
        self.isLiked = isLiked
        self.comments = comments
        self.commenters = Array(commenters.prefix(3))
        self.hasComments = hasComments
        var channelHasDiscussion: Bool?
        if case let .channel(channel) = self.peer, case let .broadcast(info) = channel.info {
            channelHasDiscussion = info.flags.contains(.hasDiscussionGroup)
        }
        self.showsCommentsRow = TelenokFeedCommentsRow.shows(
            channelHasDiscussion: channelHasDiscussion,
            replies: hasComments ? TelenokFeedCommentsRow.Replies(count: comments, hasDiscussionGroup: hasDiscussionGroup) : nil
        )
        self.commentsMessageId = commentsMessageId
        self.shares = shares
        self.views = views
    }
}

/// The first hashtag of a text without entities, as Telegram finds one: «#» at the start of a word, after a space or
/// a punctuation mark, never inside a word or a link («https://example.com/login#signin» has none; owner 26.11: such
/// a fragment became the topic chip «Signin»).
func telenokFeedFirstHashtag(_ text: String) -> String? {
    let pattern = "(?<![\\p{L}\\p{N}_/#&=?.:%-])#[\\p{L}\\p{N}_]*\\p{L}[\\p{L}\\p{N}_]*"
    var searchRange = text.startIndex ..< text.endIndex
    while let range = text.range(of: pattern, options: .regularExpression, range: searchRange) {
        // The word the «#» stands in: a link reaches it without spaces.
        let wordStart = text[..<range.lowerBound].lastIndex(where: { $0.isWhitespace }).map { text.index(after: $0) } ?? text.startIndex
        let word = text[wordStart ..< range.lowerBound]
        if !word.contains("://") && !word.lowercased().hasPrefix("www.") {
            return String(text[range])
        }
        searchRange = range.upperBound ..< text.endIndex
    }
    return nil
}

/// «#побережье» → «Побережье».
func telenokFeedTopicTitle(hashtag: String) -> String {
    let word = hashtag.trimmingCharacters(in: CharacterSet(charactersIn: "#")).replacingOccurrences(of: "_", with: " ")
    return word.prefix(1).uppercased() + word.dropFirst()
}
