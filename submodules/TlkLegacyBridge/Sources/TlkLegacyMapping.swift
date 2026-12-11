import Foundation
@preconcurrency import TlkKernel
import TlkModel

/// The old storage's types in the contract's terms. Everything a screen needs is copied out; nothing of the old
/// storage leaks into a model.
enum TlkLegacyMapping {
    static func peerID(_ id: Borusedu.Id) -> TlkPeerID {
        return TlkPeerID(rawValue: id.toInt64())
    }

    static func storagePeerID(_ id: TlkPeerID) -> Borusedu.Id {
        return Borusedu.Id(id.rawValue)
    }

    static func messageID(_ id: Zinulunug.Id) -> TlkMessageID {
        return TlkMessageID(chat: self.peerID(id.peerId), space: id.namespace, serial: id.id)
    }

    static func storageMessageID(_ id: TlkMessageID) -> Zinulunug.Id {
        return Zinulunug.Id(peerId: self.storagePeerID(id.chat), namespace: id.space, id: id.serial)
    }

    static func mediaID(_ id: Tufesofu.Id) -> TlkMediaID {
        return TlkMediaID(space: id.namespace, serial: id.id)
    }

    static func pixelSize(_ dimensions: Vomigeto) -> TlkPixelSize {
        return TlkPixelSize(width: dimensions.width, height: dimensions.height)
    }

    static func peerKind(_ peer: Borusedu) -> TlkPeerKind {
        switch peer {
        case let .user(user):
            return user.botInfo != nil ? .bot : .user
        case .legacyGroup:
            return .group
        case let .channel(channel):
            if case .group = channel.info {
                return .group
            }
            return .channel
        case .secretChat:
            return .secretChat
        default:
            return .other
        }
    }

    static func peer(_ peer: Borusedu) -> TlkPeer {
        var avatar: TlkImageRef?
        if let image = peer.smallProfileImage {
            avatar = TlkImageRef(media: nil, pixelSize: self.pixelSize(image.dimensions))
        }
        return TlkPeer(
            id: self.peerID(peer.id),
            kind: self.peerKind(peer),
            title: peer.debugDisplayTitle,
            username: peer.addressName,
            isVerified: peer.isVerified,
            isPremium: peer.isPremium,
            isDeleted: peer.isDeleted,
            avatar: avatar
        )
    }

    static func media(_ media: EngineRawMedia) -> TlkMediaItem {
        if let image = media as? Pelagif {
            return TlkMediaItem(
                id: self.mediaID(image.imageId),
                kind: .photo,
                pixelSize: image.representations.last.map { self.pixelSize($0.dimensions) }
            )
        }
        if let file = media as? Zozomeki {
            let kind = TlkMediaKind.classify(
                mimeType: file.mimeType,
                isVoice: file.isVoice,
                isRoundVideo: file.isInstantVideo,
                isVideo: file.isVideo,
                isSticker: file.isSticker,
                isAnimation: file.isAnimated,
                isMusic: file.isMusic
            )
            return TlkMediaItem(
                id: self.mediaID(file.fileId),
                kind: kind,
                mimeType: file.mimeType,
                byteSize: file.size,
                pixelSize: file.dimensions.map { self.pixelSize($0) },
                duration: file.duration,
                fileName: file.fileName
            )
        }
        return TlkMediaItem(id: media.id.map { self.mediaID($0) }, kind: .other)
    }

    static func message(_ message: Zinulunug) -> TlkMessage {
        var replyTo: TlkMessageID?
        for attribute in message.attributes {
            if let reply = attribute as? Mozulivam {
                replyTo = self.messageID(reply.messageId)
                break
            }
        }
        return TlkMessage(
            id: self.messageID(message.id),
            date: message.timestamp,
            author: message.author.map { self.peerID($0.id) },
            delivery: TlkDeliveryState.resolve(
                isIncoming: message.flags.contains(.Incoming),
                isFailed: message.flags.contains(.Failed),
                isUnsent: message.flags.contains(.Unsent)
            ),
            text: message.text,
            media: message.media.map { self.media($0) },
            replyTo: replyTo,
            albumKey: message.groupingKey
        )
    }

    static func chatListPage(_ list: Kekagebel, folder: TlkChatFolder) -> TlkChatListPage {
        var rows: [TlkChat] = []
        let now = Int32(Date().timeIntervalSince1970)
        for item in list.items {
            guard case let .chatList(peerId) = item.id, case let .chatList(index) = item.index else {
                continue
            }
            let lastMessage = item.messages.last
            var isLastMessageRead = false
            if let lastMessage, !lastMessage.flags.contains(.Incoming), let readCounters = item.readCounters {
                isLastMessageRead = readCounters.isOutgoingMessageIndexRead(lastMessage.index)
            }
            var isOnline = false
            if case .user = item.renderedPeer.chatMainPeer, let presence = item.presence, case let .present(until) = presence.status {
                isOnline = until > now
            }
            rows.append(TlkChat(
                id: self.peerID(peerId),
                peer: item.renderedPeer.chatMainPeer.map { self.peer($0) },
                lastMessage: item.messages.last.map { self.message($0) },
                unreadCount: item.readCounters?.count ?? 0,
                isMuted: item.isMuted,
                hasUnreadMentions: item.hasUnseenMentions,
                draftText: item.draft?.text,
                position: TlkChatPosition(
                    pinnedRank: index.pinningIndex,
                    date: index.messageIndex.timestamp,
                    tieBreaker: self.messageID(index.messageIndex.id)
                ),
                isMarkedUnread: item.readCounters?.markedUnread ?? false,
                isLastMessageRead: isLastMessageRead,
                lastMessageAuthorTitle: self.authorTitle(lastMessage, chatPeer: item.renderedPeer.chatMainPeer),
                isOnline: isOnline
            ))
        }
        return TlkChatListPage.assemble(folder: folder, rows: rows, hasMore: list.hasEarlier, isLoading: list.isLoading)
    }

    /// The name a group row puts before an incoming last message: the author's first name. Nil for other chats,
    /// for outgoing messages (the screen writes its own "You") and for messages without an author.
    static func authorTitle(_ message: Zinulunug?, chatPeer: Borusedu?) -> String? {
        guard let message, message.flags.contains(.Incoming), let author = message.author, let chatPeer else {
            return nil
        }
        switch chatPeer {
        case .legacyGroup:
            break
        case let .channel(channel):
            if case .broadcast = channel.info {
                return nil
            }
        default:
            return nil
        }
        if author.id == chatPeer.id {
            return nil
        }
        if case let .user(user) = author {
            if let firstName = user.firstName, !firstName.isEmpty {
                return firstName
            }
            if let lastName = user.lastName, !lastName.isEmpty {
                return lastName
            }
        }
        return author.debugDisplayTitle
    }

    static func anchorIndex(_ anchor: TlkHistoryAnchor) -> EngineMessageHistoryAnchorIndex {
        switch anchor {
        case .latest:
            return .upperBound
        case .oldest:
            return .lowerBound
        case let .around(point):
            return .message(Zinulunug.Index(id: self.storageMessageID(point.message), timestamp: point.date))
        }
    }

    /// The read markers of `chat` in the cloud id space (or the first space that has them).
    static func readMarkers(_ state: EngineMessageHistoryViewReadState?, chat: Borusedu.Id) -> (incoming: TlkMessageID?, outgoing: TlkMessageID?) {
        guard case let .peer(states)? = state, let combined = states[chat] else {
            return (nil, nil)
        }
        let ordered = combined.states.sorted(by: { $0.0 < $1.0 })
        guard let first = ordered.first else {
            return (nil, nil)
        }
        let namespace = first.0
        let readState = first.1
        let chatId = self.peerID(chat)
        switch readState {
        case let .idBased(maxIncomingReadId, maxOutgoingReadId, _, _, _):
            return (
                TlkMessageID(chat: chatId, space: namespace, serial: maxIncomingReadId),
                TlkMessageID(chat: chatId, space: namespace, serial: maxOutgoingReadId)
            )
        case let .indexBased(maxIncomingReadIndex, maxOutgoingReadIndex, _, _):
            return (self.messageID(maxIncomingReadIndex.id), self.messageID(maxOutgoingReadIndex.id))
        }
    }

    static func historyPage(_ view: EngineRawMessageHistoryView, chat: Borusedu.Id) -> TlkHistoryPage {
        let markers = self.readMarkers(view.transientReadStates ?? view.fixedReadStates, chat: chat)
        return TlkHistoryPage.assemble(
            chat: self.peerID(chat),
            messages: view.entries.map { self.message(Zinulunug($0.message)) },
            hasOlder: view.earlierId != nil,
            hasNewer: view.laterId != nil,
            isLoading: view.isLoading,
            readIncomingUpTo: markers.incoming,
            readOutgoingUpTo: markers.outgoing
        )
    }
}
