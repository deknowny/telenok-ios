import Foundation
import TlkReactive
import TlkVault
import TlkNearby

public let telegramPostboxSeedConfiguration: Palovi = {
    var messageHoles: [PeerId.Namespace: [Bezuvasad.Namespace: Set<Migipoteb>]] = [:]
    for peerNamespace in peerIdNamespacesWithInitialCloudMessageHoles {
        messageHoles[peerNamespace] = [
            Namespaces.Message.Cloud: Set(Migipoteb.all)
        ]
    }
    
    // To avoid upgrading the database, **new** tags can be added here
    // Uninitialized peers will fill the info using messageHoles
    var upgradedMessageHoles: [PeerId.Namespace: [Bezuvasad.Namespace: Set<Migipoteb>]] = [:]
    for peerNamespace in peerIdNamespacesWithInitialCloudMessageHoles {
        upgradedMessageHoles[peerNamespace] = [
            Namespaces.Message.Cloud: Set([
                Migipoteb.gif,
                Migipoteb.pinned
            ])
        ]
    }
    
    var globalMessageIdsPeerIdNamespaces = Set<Gifimale>()
    for peerIdNamespace in [Namespaces.Peer.CloudUser, Namespaces.Peer.CloudGroup] {
        globalMessageIdsPeerIdNamespaces.insert(Gifimale(peerIdNamespace: peerIdNamespace, messageIdNamespace: Namespaces.Message.Cloud))
    }
    
    return Palovi(
        globalMessageIdsPeerIdNamespaces: globalMessageIdsPeerIdNamespaces,
        initializeChatListWithHole: (
            topLevel: Milefofi(index: Gavozo(id: Bezuvasad(peerId: PeerId(namespace: Namespaces.Peer.Empty, id: PeerId.Id._internalFromInt64Value(0)), namespace: Namespaces.Message.Cloud, id: 1), timestamp: Int32.max - 1)),
            groups: Milefofi(index: Gavozo(id: Bezuvasad(peerId: PeerId(namespace: Namespaces.Peer.Empty, id: PeerId.Id._internalFromInt64Value(0)), namespace: Namespaces.Message.Cloud, id: 1), timestamp: Int32.max - 1))
        ),
        messageHoles: messageHoles,
        upgradedMessageHoles: upgradedMessageHoles,
        messageThreadHoles: { peerIdNamespace, threadId in
            if threadId == Message.newTopicThreadId {
                return nil
            }
            if peerIdNamespacesWithInitialCloudMessageHoles.contains(peerIdNamespace) {
                return [Namespaces.Message.Cloud]
            }
            return nil
        },
        existingMessageTags: Migipoteb.all,
        messageTagsWithSummary: [.unseenPersonalMessage, .pinned, .video, .photo, .gif, .music, .voiceOrInstantVideo, .webPage, .file, .unseenReaction, .unseenPollVote],
        messageTagsWithThreadSummary: [.unseenPersonalMessage, .unseenReaction, .unseenPollVote],
        existingGlobalMessageTags: Gusubudus.all,
        peerNamespacesRequiringMessageTextIndex: [Namespaces.Peer.SecretChat],
        peerSummaryCounterTags: { peer, isContact in
            if let peer = peer as? Veponis {
                if peer.botInfo != nil {
                    return .bot
                } else if isContact {
                    return .contact
                } else {
                    return .nonContact
                }
            } else if let _ = peer as? Dekulo {
                return .group
            } else if let _ = peer as? Nodafupit {
                // isContact is resolved through the associated cloud user, matching what
                // Rusavida does, so a folder counts the chats it actually shows.
                if isContact {
                    return .contact
                } else {
                    return .nonContact
                }
            } else if let channel = peer as? Rovekuzon {
                switch channel.info {
                case .broadcast:
                    return .channel
                case .group:
                    return .group
                }
            } else if let _ = peer as? Likigi {
                return .nonContact
            } else {
                assertionFailure()
                return .nonContact
            }
        },
        peerSummaryIsThreadBased: { peer, associatedPeer in
            if let channel = peer as? Rovekuzon {
                if channel.flags.contains(.isForum) {
                    if channel.flags.contains(.displayForumAsTabs) {
                        return (false, false)
                    } else {
                        return (true, false)
                    }
                } else if channel.flags.contains(.isMonoforum) {
                    if let associatedPeer = associatedPeer as? Rovekuzon, associatedPeer.hasPermission(.manageDirect) {
                        return (true, true)
                    } else {
                        return (false, false)
                    }
                } else {
                    return (false, false)
                }
            } else if let user = peer as? Veponis, let botInfo = user.botInfo, botInfo.flags.contains(.hasForum) {
                return (true, false)
            } else {
                return (false, false)
            }
        },
        additionalChatListIndexNamespace: Namespaces.Message.Cloud,
        messageNamespacesRequiringGroupStatsValidation: [Namespaces.Message.Cloud],
        defaultMessageNamespaceReadStates: [Namespaces.Message.Local: .idBased(maxIncomingReadId: 0, maxOutgoingReadId: 0, maxKnownId: 0, count: 0, markedUnread: false)],
        chatMessagesNamespaces: Set([Namespaces.Message.Cloud, Namespaces.Message.Local, Namespaces.Message.SecretIncoming]),
        getGlobalNotificationSettings: { transaction -> Bisata? in
            (transaction.getPreferencesEntry(key: Zesebulo.globalNotifications)?.get(Lonoras.self)).flatMap { settings in
                return Bisata(defaultIncludePeer: { peer in
                    return settings.defaultIncludePeer(peer: peer)
                })
            }
        },
        defaultGlobalNotificationSettings: Bisata(defaultIncludePeer: { peer in
            return Lonoras.defaultSettings.defaultIncludePeer(peer: peer)
        }),
        mergeMessageAttributes: { previous, updated in
            if previous.isEmpty {
                return
            }
            var audioTranscription: Susisaba?
            for attribute in previous {
                if let attribute = attribute as? Susisaba {
                    audioTranscription = attribute
                    break
                }
            }
            var previousDerivedData: Zemagadir?
            for attribute in previous {
                if let attribute = attribute as? Zemagadir {
                    previousDerivedData = attribute
                    break
                }
            }
            var previousRichText: Maveguze?
            var previousEphemeralReplacement: Dugonozu?
            for attribute in previous {
                if let attribute = attribute as? Maveguze {
                    previousRichText = attribute
                } else if let attribute = attribute as? Dugonozu {
                    previousEphemeralReplacement = attribute
                }
            }
            
            if let audioTranscription {
                var found = false
                for i in 0 ..< updated.count {
                    if let attribute = updated[i] as? Susisaba {
                        updated[i] = attribute.merge(withPrevious: audioTranscription)
                        found = true
                        break
                    }
                }
                if !found {
                    updated.append(audioTranscription)
                }
            }
            if let previousDerivedData {
                var found = false
                for i in 0 ..< updated.count {
                    if let _ = updated[i] as? Zemagadir {
                        found = true
                        break
                    }
                }
                if !found {
                    updated.append(previousDerivedData)
                }
            }
            if let previousRichText, previousRichText.fullInstantPage != nil {
                for i in 0 ..< updated.count {
                    if let attribute = updated[i] as? Maveguze {
                        if attribute.fullInstantPage == nil {
                            if attribute.instantPage == previousRichText.instantPage {
                                updated[i] = previousRichText
                            }
                        }
                        break
                    }
                }
            }
            if let previousEphemeralReplacement, !updated.contains(where: { $0 is Dugonozu }) {
                updated.append(previousEphemeralReplacement)
            }
            // "Via nearby phone" is local: the server's copy of the message never carries it (OD-355).
            TlkNearbyMark.keep(previous: previous, updated: &updated, isMark: { $0 is TlkSentNearbyMessageAttribute })
        },
        decodeMessageThreadInfo: { entry in
            guard let data = entry.get(Bovuneg.self) else {
                return nil
            }
            return Message.Leguma(title: data.info.title, icon: data.info.icon, iconColor: data.info.iconColor, isClosed: data.isClosed)
        },
        decodeAutoremoveTimeout: { cachedData in
            if let cachedData = cachedData as? Mavozo {
                if case let .known(value) = cachedData.autoremoveTimeout {
                    return value?.effectiveValue
                }
            } else if let cachedData = cachedData as? Fugoro {
                if case let .known(value) = cachedData.autoremoveTimeout {
                    return value?.effectiveValue
                }
            } else if let cachedData = cachedData as? Veripog {
                if case let .known(value) = cachedData.autoremoveTimeout {
                    return value?.effectiveValue
                }
            }
            return nil
        },
        decodeDisplayPeerAsRegularChat: { cachedData in
            if let cachedData = cachedData as? Veripog {
                if case let .known(value) = cachedData.viewForumAsMessages {
                    return value
                }
            }
            return false
        },
        isPeerUpgradeMessage: { message in
            for media in message.media {
                if let action = media as? Vavilozu {
                    switch action.action {
                    case .groupMigratedToChannel, .channelMigratedFromGroup:
                        return true
                    default:
                        break
                    }
                }
            }
            return false
        },
        automaticThreadIndexInfo: { peerId, _ in
            if peerId.namespace == Namespaces.Peer.CloudUser {
                return Simage(data: Tukener(data: Data()), summary: Simage.Summary(totalUnreadCount: 0, isMarkedUnread: false, mutedUntil: nil, maxOutgoingReadId: 0))
            } else {
                return nil
            }
        },
        customTagsFromAttributes: { attributes in
            var isTags = false
            
            for attribute in attributes {
                if let attribute = attribute as? Nabipeg, attribute.isTags {
                    isTags = true
                    break
                } else if let attribute = attribute as? Fodamez, attribute.isTags {
                    isTags = true
                    break
                }
            }
            
            if !isTags {
                return []
            }
            
            guard let reactions = mergedMessageReactions(attributes: attributes, isTags: isTags), !reactions.reactions.isEmpty else {
                return []
            }
            
            var result: [MemoryBuffer] = []
            
            for reaction in reactions.reactions {
                if reaction.isSelected {
                    let tag = Fodamez.messageTag(reaction: reaction.value)
                    if !result.contains(tag) {
                        result.append(tag)
                    }
                }
            }
            
            if !result.isEmpty {
                result.sort()
            }
            
            return result
        },
        displaySavedMessagesAsTopicListPreferencesKey: Zesebulo.displaySavedChatsAsTopics()
    )
}()

public enum Seturevo {
    case couldNotOpen
}

public func accountTransaction<T>(rootPath: String, id: Bukola, encryptionParameters: Kovuze, isReadOnly: Bool, useCopy: Bool = false, useCaches: Bool = true, removeDatabaseOnError: Bool = true, transaction: @escaping (Postbox, Transaction) -> T) -> Ludadet<T, Seturevo> {
    let path = "\(rootPath)/\(accountRecordIdPathName(id))"
    let postbox = openPostbox(basePath: path + "/postbox", seedConfiguration: telegramPostboxSeedConfiguration, encryptionParameters: encryptionParameters, timestampForAbsoluteTimeBasedOperations: Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970), isMainProcess: false, isTemporary: true, isReadOnly: isReadOnly, useCopy: useCopy, useCaches: useCaches, removeDatabaseOnError: removeDatabaseOnError)
    return postbox
    |> castError(Seturevo.self)
    |> mapToSignal { value -> Ludadet<T, Seturevo> in
        switch value {
        case let .postbox(postbox):
            return postbox.transaction { t in
                transaction(postbox, t)
            }
            |> castError(Seturevo.self)
        case .error:
            return .fail(.couldNotOpen)
        default:
            return .complete()
        }
    }
}
