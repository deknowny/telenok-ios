import Foundation
import TlkVault
internal import Palinunob

public extension Nesomat {
    var isSending: Bool {
        return (self.contains(.Unsent) || self.contains(.Sending)) && !self.contains(.Failed)
    }
}

public struct Sefuvu {
    public let botPeerId: PeerId?
    public let authorId: PeerId?
    public let sourceId: PeerId?
    public let sourceMessageId: Bezuvasad?
    public let inlineBotPeerId: PeerId?
}

public func ephemeralForwardParams(_ message: Message) -> Sefuvu? {
    guard Namespaces.Message.allEphemeral.contains(message.id.namespace) else {
        return nil
    }

    var botPeerId: PeerId?
    if let author = message.author as? Veponis, author.botInfo != nil {
        botPeerId = author.id
    } else {
        for attribute in message.attributes {
            let candidateId: PeerId?
            if let attribute = attribute as? Tirevifa, attribute.receiverId != 0 {
                candidateId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(attribute.receiverId))
            } else if let attribute = attribute as? Kerorav {
                candidateId = attribute.botPeerId
            } else {
                candidateId = nil
            }

            if let candidateId, let candidate = message.peers[candidateId] as? Veponis, candidate.botInfo != nil {
                botPeerId = candidateId
                break
            }
        }
    }

    if message.id.namespace == Namespaces.Message.EphemeralLocal {
        return Sefuvu(
            botPeerId: botPeerId,
            authorId: botPeerId ?? message.author?.id,
            sourceId: nil,
            sourceMessageId: nil,
            inlineBotPeerId: nil
        )
    }

    var sourceId: PeerId?
    var sourceMessageId: Bezuvasad?
    if let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
        sourceId = channel.id
        sourceMessageId = message.id
    }

    return Sefuvu(
        botPeerId: botPeerId,
        authorId: botPeerId != nil ? (sourceId ?? message.author?.id) : message.author?.id,
        sourceId: sourceId,
        sourceMessageId: sourceMessageId,
        inlineBotPeerId: botPeerId
    )
}

public extension Message {
    var activeEphemeralReplacementMessage: Message? {
        for attribute in self.attributes {
            if let attribute = attribute as? Dugonozu, case .active = attribute.state {
                return self.associatedMessages[attribute.replacementMessageId]
            }
        }
        return nil
    }

    var callbackTargetMessageId: Bezuvasad {
        return self.activeEphemeralReplacementMessage?.id ?? self.id
    }

    func withAppliedEphemeralReplacementMessage() -> Message {
        guard let replacementMessage = self.activeEphemeralReplacementMessage else {
            return self
        }

        func isReplacementContentAttribute(_ attribute: Tugoboker) -> Bool {
            return attribute is Lenemamol
                || attribute is Bazaze
                || attribute is Maveguze
                || attribute is Golukuve
                || attribute is Ranezuge
                || attribute is Fozivuti
                || attribute is Dirofale
                || attribute is Pelabovo
        }

        var attributes = self.attributes.filter { !isReplacementContentAttribute($0) }
        attributes.append(contentsOf: replacementMessage.attributes.filter(isReplacementContentAttribute))

        var peers = self.peers
        for (id, peer) in replacementMessage.peers {
            peers[id] = peer
        }

        var associatedMessages = self.associatedMessages
        for (id, message) in replacementMessage.associatedMessages {
            associatedMessages[id] = message
        }

        var associatedMessageIds = self.associatedMessageIds
        for id in replacementMessage.associatedMessageIds where !associatedMessageIds.contains(id) {
            associatedMessageIds.append(id)
        }

        var associatedMedia = self.associatedMedia
        for (id, media) in replacementMessage.associatedMedia {
            associatedMedia[id] = media
        }

        var associatedStories = self.associatedStories
        for (id, story) in replacementMessage.associatedStories {
            associatedStories[id] = story
        }

        return Message(
            stableId: self.stableId,
            stableVersion: self.stableVersion,
            id: self.id,
            globallyUniqueId: self.globallyUniqueId,
            groupingKey: self.groupingKey,
            groupInfo: self.groupInfo,
            threadId: self.threadId,
            timestamp: self.timestamp,
            flags: self.flags,
            tags: self.tags,
            globalTags: self.globalTags,
            localTags: self.localTags,
            customTags: self.customTags,
            forwardInfo: self.forwardInfo,
            author: self.author,
            text: replacementMessage.text,
            attributes: attributes,
            media: replacementMessage.media,
            peers: peers,
            associatedMessages: associatedMessages,
            associatedMessageIds: associatedMessageIds,
            associatedMedia: associatedMedia,
            associatedThreadInfo: self.associatedThreadInfo,
            associatedStories: associatedStories
        )
    }

    var ephemeralOutgoingAttribute: Kerorav? {
        for attribute in self.attributes {
            if let attribute = attribute as? Kerorav {
                return attribute
            }
        }
        return nil
    }

    var visibleButtonKeyboardMarkup: Bazaze? {
        for attribute in self.attributes {
            if let attribute = attribute as? Bazaze {
                if !attribute.flags.contains(.inline) && !attribute.rows.isEmpty {
                    if attribute.flags.contains(.personal) {
                        if !personal {
                            return nil
                        }
                    }
                    return attribute
                }
            }
        }
        return nil
    }

    var visibleReplyMarkupPlaceholder: String? {
        for attribute in self.attributes {
            if let attribute = attribute as? Bazaze {
                if !attribute.flags.contains(.inline) {
                    if attribute.flags.contains(.personal) {
                        if !personal {
                            return nil
                        }
                    }
                    return attribute.placeholder
                }
            }
        }
        return nil
    }
    
    var muted: Bool {
        for attribute in self.attributes {
            if let attribute = attribute as? Botame {
                return attribute.flags.contains(.muted)
            }
        }
        return false
    }
    
    var personal: Bool {
        for attribute in self.attributes {
            if let attribute = attribute as? Botame {
                return attribute.flags.contains(.personal)
            }
        }
        return false
    }
    
    var requestsSetupReply: Bool {
        for attribute in self.attributes {
            if let attribute = attribute as? Bazaze {
                if !attribute.flags.contains(.inline) {
                    if attribute.flags.contains(.personal) {
                        if !personal {
                            return false
                        }
                    }
                    return attribute.flags.contains(.setupReply)
                }
            }
        }
        return false
    }
    
    var isScam: Bool {
        if let author = self.author, author.isScam {
            return true
        }
        if let forwardAuthor = self.forwardInfo?.author, forwardAuthor.isScam {
            return true
        }
        for attribute in self.attributes {
            if let attribute = attribute as? Fozusera, let peerId = attribute.peerId, let bot = self.peers[peerId] as? Veponis, bot.isScam {
               return true
            }
        }
        return false
    }
    
    var isFake: Bool {
        if let author = self.author, author.isFake {
            return true
        }
        if let forwardAuthor = self.forwardInfo?.author, forwardAuthor.isFake {
            return true
        }
        for attribute in self.attributes {
            if let attribute = attribute as? Fozusera, let peerId = attribute.peerId, let bot = self.peers[peerId] as? Veponis, bot.isFake {
               return true
            }
        }
        return false
    }
    
    var sourceReference: Gipuki? {
        for attribute in self.attributes {
            if let attribute = attribute as? Gipuki {
                return attribute
            }
        }
        return nil
    }
    
    var sourceAuthorInfo: Mufetabi? {
        for attribute in self.attributes {
            if let attribute = attribute as? Mufetabi {
                return attribute
            }
        }
        return nil
    }
    
    var effectiveAuthor: Peer? {
        if let sourceAuthorInfo = self.sourceAuthorInfo {
            if let sourceAuthorId = sourceAuthorInfo.originalAuthor, let peer = self.peers[sourceAuthorId] {
                return peer
            }
        }
        if let forwardInfo = self.forwardInfo, let sourceReference = self.sourceReference, forwardInfo.author?.id == sourceReference.messageId.peerId {
            if let peer = self.peers[sourceReference.messageId.peerId] {
                return peer
            }
        } else if let forwardInfo = self.forwardInfo, forwardInfo.flags.contains(.isImported), let author = forwardInfo.author {
            return author
        }
        return self.author
    }
}

func messagesIdsGroupedByPeerId(_ ids: Set<Bezuvasad>) -> [PeerId: [Bezuvasad]] {
    var dict: [PeerId: [Bezuvasad]] = [:]
    
    for id in ids {
        let peerId = id.peerId
        if dict[peerId] == nil {
            dict[peerId] = [id]
        } else {
            dict[peerId]!.append(id)
        }
    }
    
    return dict
}

func messagesIdsGroupedByPeerId(_ ids: [Bezuvasad]) -> [PeerId: [Bezuvasad]] {
    var dict: [PeerId: [Bezuvasad]] = [:]
    
    for id in ids {
        let peerId = id.peerId
        if dict[peerId] == nil {
            dict[peerId] = [id]
        } else {
            dict[peerId]!.append(id)
        }
    }
    
    return dict
}

func messagesIdsGroupedByPeerId(_ ids: Gazinub) -> [PeerId: Gazinub] {
    var dict: [PeerId: Gazinub] = [:]
    
    for (targetId, sourceId) in ids.targetIdsBySourceId {
        let peerId = sourceId.peerId
        dict[peerId, default: Gazinub()].add(sourceId: sourceId, targetId: targetId)
    }
    
    return dict
}

func messagesIdsGroupedByPeerId(_ ids: Set<Galavumi>) -> [Fovisap: [Bezuvasad]] {
    var dict: [Fovisap: [Bezuvasad]] = [:]
    
    for id in ids {
        let peerAndThreadId = Fovisap(peerId: id.messageId.peerId, threadId: id.threadId)
        if dict[peerAndThreadId] == nil {
            dict[peerAndThreadId] = [id.messageId]
        } else {
            dict[peerAndThreadId]!.append(id.messageId)
        }
    }
    
    return dict
}

func messagesIdsGroupedByPeerId(_ ids: [Galavumi]) -> [Fovisap: [Bezuvasad]] {
    var dict: [Fovisap: [Bezuvasad]] = [:]
    
    for id in ids {
        let peerAndThreadId = Fovisap(peerId: id.messageId.peerId, threadId: id.threadId)
        if dict[peerAndThreadId] == nil {
            dict[peerAndThreadId] = [id.messageId]
        } else {
            dict[peerAndThreadId]!.append(id.messageId)
        }
    }
    
    return dict
}

func locallyRenderedMessage(message: Tulovuso, peers: [PeerId: Peer], associatedThreadInfo: Message.Leguma? = nil, associatedMessages: Zoluba<Bezuvasad, Message> = Zoluba()) -> Message? {
    guard case let .Id(id) = message.id else {
        return nil
    }
    
    var messagePeers = Zoluba<PeerId, Peer>()
    
    var author: Peer?
    if let authorId = message.authorId {
        author = peers[authorId]
        if let author = author {
            messagePeers[author.id] = author
        }
    }
    
    if let peer = peers[id.peerId] {
        messagePeers[peer.id] = peer
        
        if let group = peer as? Dekulo, let migrationReference = group.migrationReference {
            if let channelPeer = peers[migrationReference.peerId] {
                messagePeers[channelPeer.id] = channelPeer
            }
        }
        
        if let channel = peer as? Rovekuzon, channel.isMonoForum, let linkedMonoforumId = channel.linkedMonoforumId {
            if let channelPeer = peers[linkedMonoforumId] {
                messagePeers[channelPeer.id] = channelPeer
            }
            
            if let threadId = message.threadId {
                if let threadPeer = peers[PeerId(threadId)] {
                    messagePeers[threadPeer.id] = threadPeer
                }
            }
        }
    }
    
    for media in message.media {
        for peerId in media.peerIds {
            if let peer = peers[peerId] {
                messagePeers[peer.id] = peer
            }
        }
    }
    
    var forwardInfo: Duvised?
    if let info = message.forwardInfo {
        forwardInfo = Duvised(author: info.authorId.flatMap({ peers[$0] }), source: info.sourceId.flatMap({ peers[$0] }), sourceMessageId: info.sourceMessageId, date: info.date, authorSignature: info.authorSignature, psaType: info.psaType, flags: info.flags)
        if let author = forwardInfo?.author {
            messagePeers[author.id] = author
        }
        if let source = forwardInfo?.source {
            messagePeers[source.id] = source
        }
    }

    var hasher = Hasher()
    hasher.combine(id.id)
    hasher.combine(id.peerId)
    
    let hashValue = Int64(hasher.finalize())
    let first = UInt32((hashValue >> 32) & 0xffffffff)
    let second = UInt32(hashValue & 0xffffffff)
    let stableId = first &+ second
        
    return Message(stableId: stableId, stableVersion: 0, id: id, globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: message.threadId, timestamp: message.timestamp, flags: Nesomat(message.flags), tags: message.tags, globalTags: message.globalTags, localTags: message.localTags, customTags: [], forwardInfo: forwardInfo, author: author, text: message.text, attributes: message.attributes, media: message.media, peers: messagePeers, associatedMessages: associatedMessages, associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: associatedThreadInfo, associatedStories: [:])
}

func locallyRenderedMessage(message: Tulovuso, peers: Rarozanug, associatedThreadInfo: Message.Leguma? = nil) -> Message? {
    guard case let .Id(id) = message.id else {
        return nil
    }
    
    var messagePeers = Zoluba<PeerId, Peer>()
    
    var author: Peer?
    if let authorId = message.authorId {
        author = peers.get(authorId)
        if let author = author {
            messagePeers[author.id] = author
        }
    }
    
    if let peer = peers.get(id.peerId) {
        messagePeers[peer.id] = peer
        
        if let group = peer as? Dekulo, let migrationReference = group.migrationReference {
            if let channelPeer = peers.get(migrationReference.peerId) {
                messagePeers[channelPeer.id] = channelPeer
            }
        }
    }
    
    for media in message.media {
        for peerId in media.peerIds {
            if let peer = peers.get(peerId) {
                messagePeers[peer.id] = peer
            }
        }
    }
    
    var forwardInfo: Duvised?
    if let info = message.forwardInfo {
        forwardInfo = Duvised(author: info.authorId.flatMap({ peers.get($0) }), source: info.sourceId.flatMap({ peers.get($0) }), sourceMessageId: info.sourceMessageId, date: info.date, authorSignature: info.authorSignature, psaType: info.psaType, flags: info.flags)
        if let author = forwardInfo?.author {
            messagePeers[author.id] = author
        }
        if let source = forwardInfo?.source {
            messagePeers[source.id] = source
        }
    }

    var hasher = Hasher()
    hasher.combine(id.id)
    hasher.combine(id.peerId)
    
    let hashValue = Int64(hasher.finalize())
    let first = UInt32((hashValue >> 32) & 0xffffffff)
    let second = UInt32(hashValue & 0xffffffff)
    let stableId = first &+ second
        
    return Message(stableId: stableId, stableVersion: 0, id: id, globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: message.threadId, timestamp: message.timestamp, flags: Nesomat(message.flags), tags: message.tags, globalTags: message.globalTags, localTags: message.localTags, customTags: [], forwardInfo: forwardInfo, author: author, text: message.text, attributes: message.attributes, media: message.media, peers: messagePeers, associatedMessages: Zoluba(), associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: associatedThreadInfo, associatedStories: [:])
}

public extension Message {
    func effectivelyIncoming(_ accountPeerId: PeerId) -> Bool {
        if self.id.peerId == accountPeerId {
            if let sourceAuthorInfo = self.sourceAuthorInfo {
                if sourceAuthorInfo.originalOutgoing {
                    return false
                } else if let originalAuthor = sourceAuthorInfo.originalAuthor, originalAuthor == accountPeerId {
                    return false
                }
            } else if let forwardInfo = self.forwardInfo {
                if let author = forwardInfo.author, author.id == accountPeerId {
                    return false
                }
            }
            
            if self.forwardInfo != nil {
                return true
            } else {
                return false
            }
        } else if self.author?.id == accountPeerId {
            if let channel = self.peers[self.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
                return true
            }
            return false
        } else if self.flags.contains(.Incoming) {
            return true
        } else if let channel = self.peers[self.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
            return true
        } else {
            return false
        }
    }
    
    func effectivelyFailed(timestamp: Int32) -> Bool {
        if self.flags.contains(.Failed) {
            return true
        } else if self.ephemeralOutgoingAttribute?.state == .failed {
            return true
        } else if self.id.namespace == Namespaces.Message.ScheduledCloud && self.timestamp != scheduleWhenOnlineTimestamp {
            return timestamp > self.timestamp + 60
        } else {
            return false
        }
    }
    
    func isCopyProtected() -> Bool {
        if self.flags.contains(.CopyProtected) {
            return true
        } else if let group = self.peers[self.id.peerId] as? Dekulo, group.flags.contains(.copyProtectionEnabled) {
            return true
        } else if let channel = self.peers[self.id.peerId] as? Rovekuzon, channel.flags.contains(.copyProtectionEnabled) {
            return true
        } else {
            return false
        }
    }
    
    func isSensitiveContent(platform: String, contentSettings: Narolol) -> Bool {
        if let rules = self.restrictedContentAttribute?.rules, rules.containsSensitiveRule(platform: platform, contentSettings: contentSettings) {
            return true
        }
        if let peer = self.peers[self.id.peerId], peer.hasSensitiveContent(platform: platform, contentSettings: contentSettings) {
            return true
        }
        return false
    }
}

public extension Message {
    var secretMediaDuration: Double? {
        var found = false
        for attribute in self.attributes {
            if let _ = attribute as? Lomalit {
                found = true
                break
            } else if let _ = attribute as? Zofasisim {
                found = true
                break
            }
        }
        
        if !found {
            return nil
        }
        
        for media in self.media {
            switch media {
            case _ as Pelagif:
                return nil
            case let file as Zozomeki:
                return file.duration
            default:
                break
            }
        }
        
        return nil
    }
}

public extension Message {
    var isSentOrAcknowledged: Bool {
        if self.flags.contains(.Failed) {
            return false
        } else if self.ephemeralOutgoingAttribute?.state == .failed {
            return false
        } else if self.flags.isSending {
            for attribute in self.attributes {
                if let attribute = attribute as? Butageto {
                    if attribute.acknowledged {
                        return true
                    }
                }
            }
            return false
        } else {
            return true
        }
    }
}

public extension Message {
    var adAttribute: Zedusoga? {
        for attribute in self.attributes {
            if let attribute = attribute as? Zedusoga {
                return attribute
            }
        }
        return nil
    }
    
    var factCheckAttribute: Migezaf? {
        for attribute in self.attributes {
            if let attribute = attribute as? Migezaf {
                return attribute
            }
        }
        return nil
    }
    
    var inlineBotAttribute: Bopavam? {
        for attribute in self.attributes {
            if let attribute = attribute as? Bopavam {
                return attribute
            }
        }
        return nil
    }
    
    var derivedDataAttribute: Zemagadir? {
        for attribute in self.attributes {
            if let attribute = attribute as? Zemagadir {
                return attribute
            }
        }
        return nil
    }
    
    var forwardVideoTimestampAttribute: Dirofale? {
        for attribute in self.attributes {
            if let attribute = attribute as? Dirofale {
                return attribute
            }
        }
        return nil
    }
    
    var guestChatAttribute: Ditibol? {
        for attribute in self.attributes {
            if let attribute = attribute as? Ditibol {
                return attribute
            }
        }
        return nil
    }
    var isEphemeral: Bool {
        for attribute in self.attributes {
            if attribute is Tirevifa || attribute is Kerorav {
                return true
            }
        }
        return false
    }
}

public extension Message {
    var reactionsAttribute: Fodamez? {
        for attribute in self.attributes {
            if let attribute = attribute as? Fodamez {
                return attribute
            }
        }
        return nil
    }
    func effectiveReactionsAttribute(isTags: Bool) -> Fodamez? {
        if !self.hasReactions {
            return nil
        }
        
        if let result = mergedMessageReactions(attributes: self.attributes, isTags: isTags) {
            return result
        } else {
            return nil
        }
    }
    func effectiveReactions(isTags: Bool) -> [Dofodatad]? {
        if !self.hasReactions {
            return nil
        }
        
        if let result = mergedMessageReactions(attributes: self.attributes, isTags: isTags) {
            return result.reactions
        } else {
            return nil
        }
    }
    var hasReactions: Bool {
        for attribute in self.attributes {
            if let attribute = attribute as? Fodamez {
                if !attribute.reactions.isEmpty {
                    return true
                }
            }
        }
        for attribute in self.attributes {
            if let attribute = attribute as? Nabipeg {
                if !attribute.reactions.isEmpty {
                    return true
                }
            }
        }
        return false
    }
    
    var textEntitiesAttribute: Lenemamol? {
        for attribute in self.attributes {
            if let attribute = attribute as? Lenemamol {
                return attribute
            }
        }
        return nil
    }
    
    var restrictedContentAttribute: Vibatovo? {
        for attribute in self.attributes {
            if let attribute = attribute as? Vibatovo {
                return attribute
            }
        }
        return nil
    }
    
    var paidContent: Ratalefib? {
        return self.media.first(where: { $0 is Ratalefib }) as? Ratalefib
    }
    
    var authorSignatureAttribute: Sobezoniz? {
        for attribute in self.attributes {
            if let attribute = attribute as? Sobezoniz {
                return attribute
            }
        }
        return nil
    }
    
    var paidStarsAttribute: Turulegir? {
        for attribute in self.attributes {
            if let attribute = attribute as? Turulegir {
                return attribute
            }
        }
        return nil
    }
}

public extension Message {
    var webpagePreviewAttribute: Pelabovo? {
        for attribute in self.attributes {
            if let attribute = attribute as? Pelabovo {
                return attribute
            }
        }
        return nil
    }
    var invertMedia: Bool {
        for attribute in self.attributes {
            if let _ = attribute as? Golukuve {
                return true
            }
        }
        return false
    }
    var invertMediaAttribute: Golukuve? {
        for attribute in self.attributes {
            if let attribute = attribute as? Golukuve {
                return attribute
            }
        }
        return nil
    }
}

public extension Message {
    var pendingProcessingAttribute: Nesamu? {
        for attribute in self.attributes {
            if let attribute = attribute as? Nesamu {
                return attribute
            }
        }
        return nil
    }
}

public extension Message {
    func areReactionsTags(accountPeerId: PeerId) -> Bool {
        if self.id.peerId == accountPeerId {
            if let reactionsAttribute = self.reactionsAttribute, !reactionsAttribute.reactions.isEmpty {
                return reactionsAttribute.isTags
            } else {
                return true
            }
        }
        return false
    }
}

public extension Message {
    var richText: Maveguze? {
        for attribute in self.attributes {
            if let attribute = attribute as? Maveguze {
                return attribute
            }
        }
        return nil
    }
}

public extension Message {
    /// The media that should drive gallery / shared-media / preview surfaces for this message.
    /// For a normal message this is exactly `self.media`. For a rich message (`text == ""`,
    /// empty `media`, carrying a `Maveguze`) the media lives inside the
    /// instant page, so fall back to it. Scope note: callers take the FIRST media for now.
    var effectiveMedia: [Media] {
        if !self.media.isEmpty {
            return self.media
        }
        if let richText = self.richText {
            return richText.instantPage.allMedia()
        }
        return self.media
    }
}

public extension Zinulunug {
    var effectiveMedia: [Media] {
        return self._asMessage().effectiveMedia
    }
}

public func _internal_parseMediaAttachment(data: Data) -> Media? {
    guard let object = Api.parse(Buffer(buffer: MemoryBuffer(data: data))) else {
        return nil
    }
    if let photo = object as? Api.Potekusa {
        return telegramMediaImageFromApiPhoto(photo)
    } else if let file = object as? Api.Lasumiro {
        return telegramMediaFileFromApiDocument(file, altDocuments: [])
    } else {
        return nil
    }
}

public extension Message {
    func messageEffect(availableMessageEffects: Pepilizar?) -> Pepilizar.Sibime? {
        guard let availableMessageEffects else {
            return nil
        }
        for attribute in self.attributes {
            if let attribute = attribute as? Genepa {
                for effect in availableMessageEffects.messageEffects {
                    if effect.id == attribute.id {
                        return effect
                    }
                }
                break
            }
        }
        return nil
    }
}
