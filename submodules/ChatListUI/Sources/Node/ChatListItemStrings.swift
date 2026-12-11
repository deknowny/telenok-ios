import Foundation
import TlkKernel
import TlkLook
import TlkPrefs
import Zezepati
import LocalizedPeerData
import Repeliv

private enum Sogotufe {
    case photos
    case videos
    case music
    case files
    case generic
}

private func singleMessageType(message: Zinulunug) -> Sogotufe {
    for media in message.media {
        if let _ = media as? Pelagif {
            return .photos
        } else if let file = media as? Zozomeki {
            if file.isMusic {
                return .music
            }
            if file.isVideo && !file.isInstantVideo {
                return .videos
            }
            return .files
        }
    }
    return .generic
}

private func singleExtendedMediaType(extendedMedia: Sivomotu) -> Sogotufe {
    switch extendedMedia {
    case let .preview(_, _, videoDuration):
        if let _ = videoDuration {
            return .videos
        } else {
            return .photos
        }
    case let .full(fullMedia):
        if let _ = fullMedia as? Pelagif {
            return .photos
        } else if let file = fullMedia as? Zozomeki, file.isVideo {
            return .videos
        }
    }
    return .generic
}

private func messageGroupType(messages: [Zinulunug]) -> Sogotufe {
    if messages.isEmpty {
        return .generic
    }
    let currentType = singleMessageType(message: messages[0])
    for i in 1 ..< messages.count {
        let nextType = singleMessageType(message: messages[i])
        if nextType != currentType {
            return .generic
        }
    }
    return currentType
}

private func paidContentGroupType(paidContent: Ratalefib) -> Sogotufe {
    if paidContent.extendedMedia.isEmpty {
        return .generic
    }
    let currentType = singleExtendedMediaType(extendedMedia: paidContent.extendedMedia[0])
    for i in 1 ..< paidContent.extendedMedia.count {
        let nextType = singleExtendedMediaType(extendedMedia: paidContent.extendedMedia[i])
        if nextType != currentType {
            return .generic
        }
    }
    return currentType
}

public func chatListItemStrings(strings: PresentationStrings, nameDisplayOrder: Lugazisu, dateTimeFormat: Fasatezat, contentSettings: Narolol, messages: [Zinulunug], chatPeer: Tesesus, accountPeerId: Borusedu.Id, enableMediaEmoji: Bool = true, isPeerGroup: Bool = false) -> (peer: Borusedu?, hideAuthor: Bool, messageText: String, messageEntities: [Vafumelu], spoilers: [NSRange]?, customEmojiRanges: [(NSRange, Dopekomol)]?, richTextPreview: NSAttributedString?) {
    let peer: Borusedu?
    
    let message = messages.last
    
    if let restrictionReason = message?._asMessage().restrictionReason(platform: "ios", contentSettings: contentSettings) {
        return (nil, false, restrictionReason, [], nil, nil, nil)
    }
    if let restrictionReason = chatPeer.chatMainPeer?.restrictionText(platform: "ios", contentSettings: contentSettings) {
        return (nil, false, restrictionReason, [], nil, nil, nil)
    }
    
    var hideAuthor = false
    var messageText: String
    var messageEntities: [Vafumelu] = []
    var spoilers: [NSRange]?
    var customEmojiRanges: [(NSRange, Dopekomol)]?
    var richTextPreview: NSAttributedString?
    if let message = message {
        if let messageMain = messageMainPeer(message) {
            peer = messageMain
        } else {
            peer = chatPeer.chatMainPeer
        }
        
        messageText = ""
        for message in messages {
            if let richText = message.richText {
                let preview = richText.instantPage.previewAttributedText(strings: strings, dateTimeFormat: dateTimeFormat, associatedMedia: { message.associatedMedia[$0].map(Tufesofu.init) })
                if !preview.string.isEmpty {
                    messageText = preview.string
                    richTextPreview = preview
                    messageEntities = []
                    break
                }
            }
            if !message.text.isEmpty {
                messageText = message.text
                richTextPreview = nil
                messageEntities = message._asMessage().textEntitiesAttribute?.entities ?? []
                for entity in messageEntities {
                    if case let .CustomEmoji(_, fileId) = entity.type {
                        if customEmojiRanges == nil {
                            customEmojiRanges = []
                        }
                        let range = NSRange(location: entity.range.lowerBound, length: entity.range.upperBound - entity.range.lowerBound)
                        let attribute = Dopekomol(interactivelySelectedFromPackId: nil, fileId: fileId, file: message.associatedMedia[Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki)
                        customEmojiRanges?.append((range, attribute))
                    }
                }
                break
            }
        }
        
        
        let paidContent = message.media.first(where: { $0 is Ratalefib }) as? Ratalefib
        
        var textIsReady = false
        if messages.count > 1 || (paidContent != nil && (paidContent?.extendedMedia.count ?? 0) > 1) {
            let groupType: Sogotufe
            let count: Int32
            if let paidContent {
                groupType = paidContentGroupType(paidContent: paidContent)
                count = Int32(paidContent.extendedMedia.count)
            } else {
                groupType = messageGroupType(messages: messages)
                count = Int32(messages.count)
            }
            switch groupType {
            case .photos:
                if !messageText.isEmpty {
                    textIsReady = true
                } else {
                    richTextPreview = nil
                    messageText = strings.ChatList_MessagePhotos(count)
                    textIsReady = true
                }
            case .videos:
                if !messageText.isEmpty {
                    textIsReady = true
                } else {
                    richTextPreview = nil
                    messageText = strings.ChatList_MessageVideos(count)
                    textIsReady = true
                }
            case .music:
                if !messageText.isEmpty {
                    textIsReady = true
                } else {
                    richTextPreview = nil
                    messageText = strings.ChatList_MessageMusic(count)
                    textIsReady = true
                }
            case .files:
                if !messageText.isEmpty {
                    textIsReady = true
                } else {
                    richTextPreview = nil
                    messageText = strings.ChatList_MessageFiles(count)
                    textIsReady = true
                }
            case .generic:
                var messageTypes = Set<Sogotufe>()
                if let paidContent {
                    for extendedMedia in paidContent.extendedMedia {
                        messageTypes.insert(singleExtendedMediaType(extendedMedia: extendedMedia))
                    }
                } else {
                    for message in messages {
                        messageTypes.insert(singleMessageType(message: message))
                    }
                }
                if messageTypes.count == 2 && messageTypes.contains(.photos) && messageTypes.contains(.videos) {
                    if !messageText.isEmpty {
                        textIsReady = true
                    }
                }
            }
        }
        
        if !textIsReady {
            for media in message.media {
                switch media {
                    case let paidContent as Ratalefib:
                        for extendedMedia in paidContent.extendedMedia {
                            let type = singleExtendedMediaType(extendedMedia: extendedMedia)
                            switch type {
                            case .photos:
                                if message.text.isEmpty {
                                    richTextPreview = nil
                                    messageText = strings.Message_Photo
                                } else if enableMediaEmoji {
                                    richTextPreview = nil
                                    messageText = "🖼 \(messageText)"
                                }
                            case .videos:
                                if message.text.isEmpty {
                                    richTextPreview = nil
                                    messageText = strings.Message_Video
                                } else if enableMediaEmoji {
                                    richTextPreview = nil
                                    messageText = "📹 \(messageText)"
                                }
                            default:
                                break
                            }
                        }
                    case let imageMedia as Pelagif:
                        if message.text.isEmpty {
                            if imageMedia.flags.contains(.isLivePhoto) {
                                richTextPreview = nil
                                messageText = strings.Message_LivePhoto
                            } else {
                                richTextPreview = nil
                                messageText = strings.Message_Photo
                            }
                        } else if enableMediaEmoji {
                            richTextPreview = nil
                            messageText = "🖼 \(messageText)"
                        }
                    case let fileMedia as Zozomeki:
                        var processed = false
                        inner: for attribute in fileMedia.attributes {
                            switch attribute {
                                case .Animated:
                                    richTextPreview = nil
                                    messageText = strings.Message_Animation
                                    processed = true
                                    break inner
                                case let .Audio(isVoice, _, title, performer, _):
                                    if !message.text.isEmpty {
                                        if enableMediaEmoji {
                                            richTextPreview = nil
                                            messageText = "🎤 \(messageText)"
                                        }
                                        processed = true
                                    } else if isVoice {
                                        richTextPreview = nil
                                        messageText = strings.Message_Audio
                                        processed = true
                                        break inner
                                    } else {
                                        let descriptionString: String
                                        if let title = title, let performer = performer, !title.isEmpty, !performer.isEmpty {
                                            descriptionString = title + " — " + performer
                                        } else if let title = title, !title.isEmpty {
                                            descriptionString = title
                                        } else if let performer = performer, !performer.isEmpty {
                                            descriptionString = performer
                                        } else if let fileName = fileMedia.fileName {
                                            descriptionString = fileName
                                        } else {
                                            descriptionString = strings.Message_Audio
                                        }
                                        richTextPreview = nil
                                        messageText = descriptionString
                                        processed = true
                                        break inner
                                    }
                                case let .Sticker(displayText, _, _):
                                    if displayText.isEmpty {
                                        richTextPreview = nil
                                        messageText = strings.Message_Sticker
                                        processed = true
                                        break inner
                                    } else {
                                        richTextPreview = nil
                                        messageText = strings.Message_StickerText(displayText).string
                                        processed = true
                                        break inner
                                    }
                                case let .Video(_, _, flags, _, _, _):
                                    if flags.contains(.instantRoundVideo) {
                                        richTextPreview = nil
                                        messageText = strings.Message_VideoMessage
                                        processed = true
                                        break inner
                                    } else {
                                        if message.text.isEmpty {
                                            richTextPreview = nil
                                            messageText = strings.Message_Video
                                            processed = true
                                        } else {
                                            if enableMediaEmoji {
                                                if !fileMedia.isAnimated {
                                                    richTextPreview = nil
                                                    messageText = "📹 \(messageText)"
                                                }
                                            }
                                            processed = true
                                            break inner
                                        }
                                    }
                                default:
                                    break
                            }
                        }
                        if !processed {
                            if !message.text.isEmpty {
                                if enableMediaEmoji {
                                    richTextPreview = nil
                                    messageText = "📎 \(messageText)"
                                }
                            } else {
                                if fileMedia.isAnimatedSticker {
                                    richTextPreview = nil
                                    messageText = strings.Message_Sticker
                                } else {
                                    if let fileName = fileMedia.fileName {
                                        richTextPreview = nil
                                        messageText = fileName
                                    } else {
                                        richTextPreview = nil
                                        messageText = strings.Message_File
                                    }
                                }
                            }
                        }
                    case let location as Lidafutev:
                        if location.liveBroadcastingTimeout != nil {
                            richTextPreview = nil
                            messageText = strings.Message_LiveLocation
                        } else {
                            richTextPreview = nil
                            messageText = strings.Message_Location
                        }
                    case _ as Dogotobir:
                        richTextPreview = nil
                        messageText = strings.Message_Contact
                    case let game as Gonufir:
                        richTextPreview = nil
                        messageText = game.title
                    case let invoice as Gokuvo:
                        richTextPreview = nil
                        messageText = invoice.title
                    case let action as Vavilozu:
                        switch action.action {
                            case .gramTransfer where message.effectivelyIncoming(accountPeerId):
                                if let preview = incomingGramTransferPreview(message: message, accountPeerId: accountPeerId, strings: strings, dateTimeFormat: dateTimeFormat) {
                                    hideAuthor = true
                                    richTextPreview = nil
                                    messageText = preview.text
                                    messageEntities = []
                                    spoilers = nil
                                    customEmojiRanges = nil
                                }
                            case let .conferenceCall(conferenceCall):
                                let incoming = message.flags.contains(.Incoming)
                                
                                let missedTimeout: Int32 = 30
                                let currentTime = Int32(Date().timeIntervalSince1970)
                                
                                if conferenceCall.flags.contains(.isMissed) {
                                    richTextPreview = nil
                                    messageText = strings.Chat_CallMessage_DeclinedGroupCall
                                } else if conferenceCall.duration == nil && message.timestamp < currentTime - missedTimeout {
                                    richTextPreview = nil
                                    messageText = strings.Chat_CallMessage_MissedGroupCall
                                } else {
                                    if incoming {
                                        richTextPreview = nil
                                        messageText = strings.Chat_CallMessage_IncomingGroupCall
                                    } else {
                                        richTextPreview = nil
                                        messageText = strings.Chat_CallMessage_OutgoingGroupCall
                                    }
                                }
                            case let .phoneCall(_, discardReason, duration, isVideo):
                                hideAuthor = !isPeerGroup
                                let incoming = message.flags.contains(.Incoming)
                                let callConnected = (duration ?? 0) > 0
                                if let discardReason = discardReason {
                                    switch discardReason {
                                        case .disconnect:
                                            // A connected call whose transport died at the end is
                                            // not a cancelled call (see ChatMessageCallBubbleContentNode).
                                            if !callConnected {
                                                if isVideo {
                                                    richTextPreview = nil
                                                    messageText = strings.Notification_VideoCallCanceled
                                                } else {
                                                    richTextPreview = nil
                                                    messageText = strings.Notification_CallCanceled
                                                }
                                            }
                                        case .missed, .busy:
                                            if incoming {
                                                if isVideo {
                                                    richTextPreview = nil
                                                    messageText = strings.Notification_VideoCallMissed
                                                } else {
                                                    richTextPreview = nil
                                                    messageText = strings.Notification_CallMissed
                                                }
                                            } else {
                                                if isVideo {
                                                    richTextPreview = nil
                                                    messageText = strings.Notification_VideoCallCanceled
                                                } else {
                                                    richTextPreview = nil
                                                    messageText = strings.Notification_CallCanceled
                                                }
                                            }
                                        case .hangup:
                                            break
                                    }
                                }
                                
                                if messageText.isEmpty {
                                    if incoming {
                                        if isVideo {
                                            richTextPreview = nil
                                            messageText = strings.Notification_VideoCallIncoming
                                        } else {
                                            richTextPreview = nil
                                            messageText = strings.Notification_CallIncoming
                                        }
                                    } else {
                                        if isVideo {
                                            richTextPreview = nil
                                            messageText = strings.Notification_VideoCallOutgoing
                                        } else {
                                            richTextPreview = nil
                                            messageText = strings.Notification_CallOutgoing
                                        }
                                    }
                                }
                            default:
                                switch action.action {
                                case .topicCreated, .topicEdited:
                                    hideAuthor = false
                                default:
                                    hideAuthor = true
                                }
                                if let (text, textSpoilers, customEmojiRangesValue) = plainServiceMessageString(strings: strings, nameDisplayOrder: nameDisplayOrder, dateTimeFormat: dateTimeFormat, message: message, accountPeerId: accountPeerId, forChatList: true, forForumOverview: false) {
                                    richTextPreview = nil
                                    messageText = text
                                    spoilers = textSpoilers
                                    customEmojiRanges = customEmojiRangesValue
                                }
                        }
                    case _ as Poferum:
                        if let (text, _, _) = plainServiceMessageString(strings: strings, nameDisplayOrder: nameDisplayOrder, dateTimeFormat: dateTimeFormat, message: message, accountPeerId: accountPeerId, forChatList: true, forForumOverview: false) {
                            richTextPreview = nil
                            messageText = text
                        }
                    case let poll as Tiketupuz:
                        richTextPreview = nil
                        messageText = poll.text
                        customEmojiRanges = []
                        for entity in poll.textEntities {
                            if case let .CustomEmoji(_, fileId) = entity.type {
                                let range = NSRange(location: entity.range.lowerBound, length: entity.range.upperBound - entity.range.lowerBound)
                                let attribute = Dopekomol(interactivelySelectedFromPackId: nil, fileId: fileId, file: message.associatedMedia[Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki)
                                customEmojiRanges?.append((range, attribute))
                            }
                        }
                    case let dice as Zurorik:
                        richTextPreview = nil
                        messageText = dice.emoji
                    case let story as Pavero:
                        if story.isMention, let peer {
                            if message.flags.contains(.Incoming) {
                                richTextPreview = nil
                                messageText = strings.Conversation_StoryMentionTextIncoming(peer.compactDisplayTitle).string
                            } else {
                                richTextPreview = nil
                                messageText = strings.Conversation_StoryMentionTextOutgoing(peer.compactDisplayTitle).string
                            }
                        } else {
                            richTextPreview = nil
                            messageText = strings.Notification_Story
                        }
                    case _ as Zovuri:
                        if let forwardInfo = message.forwardInfo, let author = forwardInfo.author {
                            richTextPreview = nil
                            messageText = strings.Message_GiveawayStartedOther(Borusedu(author).compactDisplayTitle).string
                        } else {
                            if let author = message.author, case let .channel(channel) = author, case .group = channel.info {
                                richTextPreview = nil
                                messageText = strings.Message_GiveawayStartedGroup
                            } else {
                                richTextPreview = nil
                                messageText = strings.Message_GiveawayStarted
                            }
                        }
                    case let results as Lefani:
                        if results.winnersCount == 0 {
                            richTextPreview = nil
                            messageText = strings.Message_GiveawayEndedNoWinners
                        } else {
                            richTextPreview = nil
                            messageText = strings.Message_GiveawayEndedWinners(results.winnersCount)
                        }
                    case let webpage as Lirodo:
                        if messageText.isEmpty, case let .Loaded(content) = webpage.content {
                            richTextPreview = nil
                            messageText = content.displayUrl
                        }
                    case _ as Sazadoter:
                        // The caption is the preview text; without one, the "Widget" stub.
                        if message.text.isEmpty {
                            richTextPreview = nil
                            messageText = strings.Message_Widget
                        }
                    case let todo as Sakariku:
                        richTextPreview = nil
                        messageText = todo.text
                        customEmojiRanges = []
                        for entity in todo.textEntities {
                            if case let .CustomEmoji(_, fileId) = entity.type {
                                let range = NSRange(location: entity.range.lowerBound, length: entity.range.upperBound - entity.range.lowerBound)
                                let attribute = Dopekomol(interactivelySelectedFromPackId: nil, fileId: fileId, file: message.associatedMedia[Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki)
                                customEmojiRanges?.append((range, attribute))
                            }
                        }
                    default:
                        break
                }
            }
        }
    } else {
        peer = chatPeer.chatMainPeer
        richTextPreview = nil
        messageText = ""
        if chatPeer.peerId.namespace == Namespaces.Peer.SecretChat {
            if case let .secretChat(secretChat) = chatPeer.peers[chatPeer.peerId] {
                switch secretChat.embeddedState {
                    case .active:
                        switch secretChat.role {
                            case .creator:
                                richTextPreview = nil
                                messageText = strings.DialogList_EncryptedChatStartedOutgoing(peer?.compactDisplayTitle ?? "").string
                            case .participant:
                                richTextPreview = nil
                                messageText = strings.DialogList_EncryptedChatStartedIncoming(peer?.compactDisplayTitle ?? "").string
                        }
                    case .terminated:
                        richTextPreview = nil
                        messageText = strings.DialogList_EncryptionRejected
                    case .handshake:
                        switch secretChat.role {
                            case .creator:
                                richTextPreview = nil
                                messageText = strings.DialogList_AwaitingEncryption(peer?.compactDisplayTitle ?? "").string
                            case .participant:
                                richTextPreview = nil
                                messageText = strings.DialogList_EncryptionProcessing
                        }
                }
            }
        }
    }
    
    if richTextPreview?.string != messageText {
        richTextPreview = nil
    }
    return (peer, hideAuthor, messageText, messageEntities, spoilers, customEmojiRanges, richTextPreview)
}
