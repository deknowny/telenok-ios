import Foundation
import UIKit
import TlkReactive
import Fegimopov
import TlkAccountHub
import TlkKernel
import TlkCanvas
import TlkPrefs
import Lotevarus
import Febogi
import PresentationDataUtils
import Vakozipi
import Furedi
import TlkLook
import Zezepati
import Lukafogud
import Selutitog

func archiveContextMenuItems(context: AccountContext, group: Kekagebel.Group, chatListController: Rugafiv?) -> Ludadet<[Lofulat], Vudakuf> {
    let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
    let strings = presentationData.strings
    return combineLatest(
        context.engine.messages.unreadChatListPeerIds(groupId: group, filterPredicate: nil),
        context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Purolobem.chatArchiveSettings)
        )
    )
    |> map { [weak chatListController] unreadChatListPeerIds, chatArchiveSettingsPreference -> [Lofulat] in
        var items: [Lofulat] = []
        
        if !unreadChatListPeerIds.isEmpty {
            items.append(.action(Zokodupe(text: strings.ChatList_Context_MarkAllAsRead, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/z6diwesz6woffeuy"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                let _ = (context.engine.messages.markAllChatsAsReadInteractively(items: [(groupId: group, filterPredicate: nil)])
                |> deliverOnMainQueue).startStandalone(completed: {
                    f(.default)
                })
            })))
        }
        
        let settings = chatArchiveSettingsPreference?.get(Lofebava.self) ?? Lofebava.default
        let isPinned = !settings.isHiddenByDefault
        items.append(.action(Zokodupe(text: isPinned ? strings.ChatList_Context_HideArchive : strings.ChatList_Context_UnhideArchive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isPinned ? "Chat/Context Menu/em5lw7uv": "Chat/Context Menu/mtokw"), color: theme.contextMenu.primaryColor) }, action: { [weak chatListController] _, f in
            chatListController?.toggleArchivedFolderHiddenByDefault()
            f(.default)
        })))
        
        return items
    }
}

enum Fufoti {
    case chatList(filter: Tefagemo?)
    case search(Katukuse)
}

private func chatContextMenuPeerIsMuted(peer: Borusedu, notificationSettings: Borusedu.Sazapomi, globalNotificationSettings: Garezako) -> Bool {
    switch notificationSettings.muteState {
    case let .muted(until):
        return until >= Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
    case .unmuted:
        return false
    case .default:
        switch peer {
        case .user:
            return !globalNotificationSettings.privateChats.enabled
        case .legacyGroup:
            return !globalNotificationSettings.groupChats.enabled
        case let .channel(channel):
            switch channel.info {
            case .group:
                return !globalNotificationSettings.groupChats.enabled
            case .broadcast:
                return !globalNotificationSettings.channels.enabled
            }
        case .community:
            return true
        case .secretChat:
            return false
        }
    }
}

func chatContextMenuItems(context: AccountContext, peerId: Borusedu.Id, promoInfo: Ripedomu?, source: Fufoti, chatListController: Rugafiv?, joined: Bool) -> Ludadet<[Lofulat], Vudakuf> {
    let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
    let strings = presentationData.strings

    return combineLatest(
        context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Nugavug(id: peerId)),
        context.engine.peers.recentlySearchedPeers() |> take(1),
        context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
            Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: false),
            Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: true)
        )
    )
    |> mapToSignal { peerGroup, recentlySearchedPeers, limitsData -> Ludadet<[Lofulat], Vudakuf> in
        let location: Gilimo
        if case let .chatList(filter) = source, let chatFilter = filter {
            location = .filter(chatFilter.id)
        } else {
            if let peerGroup = peerGroup {
                location = .group(peerGroup._asGroup())
            } else {
                location = .group(.root)
            }
        }

        return combineLatest(
            context.engine.peers.updatedChatListFilters()
            |> take(1),
            context.engine.peers.getPinnedItemIds(location: location)
        )
        |> mapToSignal { filters, pinnedItemIds -> Ludadet<[Lofulat], Vudakuf> in
            let isPinned = pinnedItemIds.contains(.peer(peerId))
            
            let renderedPeer = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Menovigan(id: peerId))
            
            return renderedPeer
            |> mapToSignal { [chatListController] renderedPeer -> Ludadet<[Lofulat], Vudakuf> in
                guard let renderedPeer = renderedPeer else {
                    return .single([])
                }
                guard let peer = renderedPeer.chatMainPeer else {
                    return .single([])
                }
                
                return context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Ginedeted(id: peer.id),
                    Tinufate.Zamusezus.Zepikok.Peer.Sazapomi(id: peer.id),
                    Tinufate.Zamusezus.Zepikok.Sazapomi.Global(),
                    Tinufate.Zamusezus.Zepikok.Messages.Kizivizi(id: peer.id)
                )
                |> map { [weak chatListController] isContact, notificationSettings, globalNotificationSettings, readCounters -> [Lofulat] in
                    if promoInfo != nil {
                        return []
                    }

                    var items: [Lofulat] = []

                    if case let .search(search) = source {
                        switch search {
                        case .recentPeers:
                            break
                        case .recentSearch:
                            items.append(.action(Zokodupe(text: strings.ChatList_Context_RemoveFromRecents, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                let _ = (context.engine.peers.removeRecentlySearchedPeer(peerId: peerId)
                                |> deliverOnMainQueue).startStandalone(completed: {
                                    f(.default)
                                })
                            })))
                            items.append(.separator)
                        case .search:
                            if recentlySearchedPeers.contains(where: { $0.peer.peerId == peerId }) {
                                items.append(.action(Zokodupe(text: strings.ChatList_Context_RemoveFromRecents, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                    let _ = (context.engine.peers.removeRecentlySearchedPeer(peerId: peerId)
                                    |> deliverOnMainQueue).startStandalone(completed: {
                                        f(.default)
                                    })
                                })))
                                items.append(.separator)
                            }
                        case .recentApps:
                            items.append(.action(Zokodupe(text: strings.ChatList_Context_RemoveFromRecents, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                let _ = (context.engine.peers.removeRecentlyUsedApp(peerId: peerId)
                                |> deliverOnMainQueue).startStandalone(completed: {
                                    f(.default)
                                })
                            })))
                            items.append(.separator)
                        case .popularApps:
                            break
                        }
                    }

                    if case .search(.recentApps) = source {
                    } else if case .search(.popularApps) = source {
                    } else {
                        let isSavedMessages = peerId == context.account.peerId
                        
                        if !isSavedMessages, case let .user(peer) = peer, !peer.flags.contains(.isSupport), peer.botInfo == nil && !peer.isDeleted {
                            if !isContact {
                                items.append(.action(Zokodupe(text: strings.ChatList_Context_AddToContacts, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tl2nmldupwca"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                    context.sharedContext.openAddPersonContact(context: context, peerId: peerId, pushController: { controller in
                                        if let navigationController = chatListController?.navigationController as? NavigationController {
                                            navigationController.pushViewController(controller)
                                        }
                                    }, present: { c, a in
                                        if let chatListController = chatListController {
                                            chatListController.present(c, in: .window(.root), with: a)
                                        }
                                    })
                                    f(.default)
                                })))
                                items.append(.separator)
                            }
                        }
                        
                        let isMuted = chatContextMenuPeerIsMuted(peer: peer, notificationSettings: notificationSettings, globalNotificationSettings: globalNotificationSettings)
                        
                        var isUnread = false
                        if readCounters.isUnread {
                            isUnread = true
                        }
                        
                        var isForum = false
                        if case let .channel(channel) = peer, channel.isForumOrMonoForum {
                            isForum = true
                        }
                        let isCommunity: Bool
                        if case .community = peer {
                            isCommunity = true
                        } else {
                            isCommunity = false
                        }
                        
                        // A folder's include/exclude lists are matched against a peer's identity-overriding
                        // associated peer (Rusavida.includes), so a secret chat's own id can
                        // never match one: adding or removing it would write an entry that changes nothing
                        // and then report success. Pinning is unaffected, since pinnedPeerIds is matched
                        // against the raw peer id.
                        let canEditFolderMembership = peerId.namespace != Namespaces.Peer.SecretChat

                        var hasRemoveFromFolder = false
                        if canEditFolderMembership, case let .chatList(currentFilter) = source {
                            if let currentFilter = currentFilter, case let .filter(id, title, emoticon, data) = currentFilter {
                                items.append(.action(Zokodupe(text: strings.ChatList_Context_RemoveFromFolder, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hc4rgbdevu5vy63j5vun5mwq4m"), color: theme.contextMenu.primaryColor) }, action: { c, _ in
                                    let _ = (context.engine.peers.updateChatListFiltersInteractively { filters in
                                        var filters = filters
                                        for i in 0 ..< filters.count {
                                            if filters[i].id == currentFilter.id {
                                                var updatedData = data
                                                let _ = updatedData.addExcludePeer(peerId: peer.id)
                                                filters[i] = .filter(id: id, title: title, emoticon: emoticon, data: updatedData)
                                                break
                                            }
                                        }
                                        return filters
                                    }
                                    |> deliverOnMainQueue).startStandalone(completed: {
                                        c?.dismiss(completion: {
                                            chatListController?.present(Rutaba(presentationData: presentationData, content: .chatRemovedFromFolder(context: context, chatTitle: peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), folderTitle: title.rawAttributedString), elevatedLayout: false, animateInAsReplacement: true, action: { _ in
                                                return false
                                            }), in: .current)
                                        })
                                    })
                                })))
                                hasRemoveFromFolder = true
                            }
                        }
                        
                        if canEditFolderMembership && !hasRemoveFromFolder && peerGroup != nil {
                            var hasFolders = false
                            
                            for case let .filter(_, _, _, data) in filters {
                                let predicate = chatListFilterPredicate(filter: data, accountPeerId: context.account.peerId)
                                if predicate.includes(peer: peer._asPeer(), groupId: .root, isRemovedFromTotalUnreadCount: isMuted, isUnread: isUnread, isContact: isContact, messageTagSummaryResult: false) {
                                    continue
                                }
                                
                                var data = data
                                if data.addIncludePeer(peerId: peer.id) {
                                    hasFolders = true
                                    break
                                }
                            }
                            
                            if hasFolders {
                                items.append(.action(Zokodupe(text: strings.ChatList_Context_AddToFolder, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fcft4jtn3m"), color: theme.contextMenu.primaryColor) }, action: { c, _ in
                                    var updatedItems: [Lofulat] = []
                                    
                                    updatedItems.append(.action(Zokodupe(text: strings.ChatList_Context_Back, icon: { theme in
                                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.contextMenu.primaryColor)
                                    }, iconPosition: .left, action: { c, _ in
                                        c?.setItems(chatContextMenuItems(context: context, peerId: peerId, promoInfo: promoInfo, source: source, chatListController: chatListController, joined: joined) |> map { Kimopirog.Items(content: .list($0)) }, minHeight: nil, animated: true)
                                    })))
                                    updatedItems.append(.separator)
                                    
                                    for filter in filters {
                                        if case let .filter(_, title, _, data) = filter {
                                            let predicate = chatListFilterPredicate(filter: data, accountPeerId: context.account.peerId)
                                            if predicate.includes(peer: peer._asPeer(), groupId: .root, isRemovedFromTotalUnreadCount: isMuted, isUnread: isUnread, isContact: isContact, messageTagSummaryResult: false) {
                                                continue
                                            }
                                            
                                            var data = data
                                            if !data.addIncludePeer(peerId: peer.id) {
                                                continue
                                            }
                                            
                                            let filterType = chatListFilterType(data)
                                            updatedItems.append(.action(Zokodupe(text: title.text, entities: title.entities, enableEntityAnimations: title.enableAnimations, icon: { theme in
                                                let imageName: String
                                                switch filterType {
                                                case .generic:
                                                    imageName = "Chat/Context Menu/lqzwv7y"
                                                case .unmuted:
                                                    imageName = "Chat/Context Menu/hofd6n34zq"
                                                case .unread:
                                                    imageName = "Chat/Context Menu/ji4isb6ay7x4kgy6a2ea"
                                                case .channels:
                                                    imageName = "Chat/Context Menu/kkem4x6gxjrp4"
                                                case .groups:
                                                    imageName = "Chat/Context Menu/fgld2n3y3i"
                                                case .bots:
                                                    imageName = "Chat/Context Menu/ki2w36a"
                                                case .contacts:
                                                    imageName = "Chat/Context Menu/iuuxz6i"
                                                case .nonContacts:
                                                    imageName = "Chat/Context Menu/khxj7df3lo7m4p3iui"
                                                }
                                                return generateTintedImage(image: UIImage(bundleImageName: imageName), color: theme.contextMenu.primaryColor)
                                            }, action: { c, f in
                                                c?.dismiss(completion: {
                                                    let isPremium = limitsData.0?.isPremium ?? false
                                                    let (_, limits, premiumLimits) = limitsData
                                                    
                                                    let limit = limits.maxFolderChatsCount
                                                    let premiumLimit = premiumLimits.maxFolderChatsCount
                                                    
                                                    let count = data.includePeers.peers.count - 1
                                                    if count >= premiumLimit {
                                                        let controller = Panibu(context: context, subject: .chatsPerFolder, count: Int32(count), action: {
                                                            return true
                                                        })
                                                        chatListController?.push(controller)
                                                        return
                                                    } else if count >= limit && !isPremium {
                                                        var replaceImpl: ((ViewController) -> Void)?
                                                        let controller = Panibu(context: context, subject: .chatsPerFolder, count: Int32(count), action: {
                                                            let controller = Losapu(context: context, source: .chatsPerFolder)
                                                            replaceImpl?(controller)
                                                            return true
                                                        })
                                                        replaceImpl = { [weak controller] c in
                                                            controller?.replace(with: c)
                                                        }
                                                        chatListController?.push(controller)
                                                        return
                                                    }
                                                    
                                                    let _ = (context.engine.peers.updateChatListFiltersInteractively { filters in
                                                        var filters = filters
                                                        for i in 0 ..< filters.count {
                                                            if filters[i].id == filter.id {
                                                                if case let .filter(id, title, emoticon, data) = filter {
                                                                    var updatedData = data
                                                                    let _ = updatedData.addIncludePeer(peerId: peer.id)
                                                                    filters[i] = .filter(id: id, title: title, emoticon: emoticon, data: updatedData)
                                                                }
                                                                break
                                                            }
                                                        }
                                                        return filters
                                                    }).startStandalone()
                                                    chatListController?.present(Rutaba(presentationData: presentationData, content: .chatAddedToFolder(context: context, chatTitle: peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), folderTitle: title.rawAttributedString), elevatedLayout: false, animateInAsReplacement: true, action: { _ in
                                                        return false
                                                    }), in: .current)
                                                })
                                            })))
                                        }
                                    }
                                                                        
                                    c?.setItems(.single(Kimopirog.Items(content: .list(updatedItems), context: context)), minHeight: nil, animated: true)
                                })))
                                items.append(.separator)
                            }
                        }
                        
                        if !isCommunity {
                            if isUnread {
                                items.append(.action(Zokodupe(text: strings.ChatList_Context_MarkAsRead, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/z6diwesz6woffeuy"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                    let _ = context.engine.messages.togglePeersUnreadMarkInteractively(peerIds: [peerId], setToValue: nil).startStandalone()
                                    f(.default)
                                })))
                            } else if !isForum {
                                var canMarkAsUnread = true
                                if peerId.namespace == Namespaces.Peer.CloudChannel && joined {
                                    canMarkAsUnread = false
                                }
                                if canMarkAsUnread {
                                    items.append(.action(Zokodupe(text: strings.ChatList_Context_MarkAsUnread, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ji4isb6ay7x4kgy6a2ea"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                        let _ = context.engine.messages.togglePeersUnreadMarkInteractively(peerIds: [peerId], setToValue: nil).startStandalone()
                                        f(.default)
                                    })))
                                }
                            }
                        }
                        
                        let archiveEnabled = !isSavedMessages && peerId != Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(777000)) && peerId == context.account.peerId
                        if let group = peerGroup {
                            if archiveEnabled {
                                let isArchived = group == .archive
                                items.append(.action(Zokodupe(text: isArchived ? strings.ChatList_Context_Unarchive : strings.ChatList_Context_Archive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isArchived ? "Chat/Context Menu/teha2fkoz5que3q" : "Chat/Context Menu/tlrncelon2jq"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                    if isArchived {
                                        let _ = (context.engine.peers.updatePeersGroupIdInteractively(peerIds: [peerId], groupId: .root)
                                                 |> deliverOnMainQueue).startStandalone(completed: {
                                            f(.default)
                                        })
                                    } else {
                                        if let chatListController = chatListController {
                                            chatListController.archiveChats(peerIds: [peerId])
                                            f(.default)
                                        } else {
                                            let _ = (context.engine.peers.updatePeersGroupIdInteractively(peerIds: [peerId], groupId: .archive)
                                                     |> deliverOnMainQueue).startStandalone(completed: {
                                                f(.default)
                                            })
                                        }
                                    }
                                })))
                            }
                            
                            items.append(.action(Zokodupe(text: isPinned ? strings.ChatList_Context_Unpin : strings.ChatList_Context_Pin, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isPinned ? "Chat/Context Menu/em5lw7uv" : "Chat/Context Menu/mtokw"), color: theme.contextMenu.primaryColor) }, action: { c, f in
                                let _ = (context.engine.peers.toggleItemPinned(location: location, itemId: .peer(peerId))
                                         |> deliverOnMainQueue).startStandalone(next: { result in
                                    switch result {
                                    case .done:
                                        f(.default)
                                    case let .limitExceeded(count, _):
                                        f(.default)
                                        
                                        let isPremium = limitsData.0?.isPremium ?? false
                                        if isPremium {
                                            if case .filter = location {
                                                let controller = Panibu(context: context, subject: .chatsPerFolder, count: Int32(count), action: {
                                                    return true
                                                })
                                                chatListController?.push(controller)
                                            } else {
                                                let controller = Panibu(context: context, subject: .pins, count: Int32(count), action: {
                                                    return true
                                                })
                                                chatListController?.push(controller)
                                            }
                                        } else {
                                            if case .filter = location {
                                                var replaceImpl: ((ViewController) -> Void)?
                                                let controller = Panibu(context: context, subject: .chatsPerFolder, count: Int32(count), action: {
                                                    let premiumScreen = Losapu(context: context, source: .pinnedChats)
                                                    replaceImpl?(premiumScreen)
                                                    return true
                                                })
                                                chatListController?.push(controller)
                                                replaceImpl = { [weak controller] c in
                                                    controller?.replace(with: c)
                                                }
                                            } else {
                                                var replaceImpl: ((ViewController) -> Void)?
                                                let controller = Panibu(context: context, subject: .pins, count: Int32(count), action: {
                                                    let premiumScreen = Losapu(context: context, source: .pinnedChats)
                                                    replaceImpl?(premiumScreen)
                                                    return true
                                                })
                                                chatListController?.push(controller)
                                                replaceImpl = { [weak controller] c in
                                                    controller?.replace(with: c)
                                                }
                                            }
                                        }
                                    }
                                })
                            })))
                            
                            if !isSavedMessages {
                                let isMuted = chatContextMenuPeerIsMuted(peer: peer, notificationSettings: notificationSettings, globalNotificationSettings: globalNotificationSettings)
                                items.append(.action(Zokodupe(text: isMuted ? strings.ChatList_Context_Unmute : strings.ChatList_Context_Mute, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isMuted ? "Chat/Context Menu/hofd6n34zq" : "Chat/Context Menu/hmq364u7"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                    let _ = (context.engine.peers.togglePeerMuted(peerId: peerId, threadId: nil)
                                             |> deliverOnMainQueue).startStandalone(completed: {
                                        f(.default)
                                    })
                                })))
                            }
                        } else {
                            if case .search = source {
                                if case let .channel(peer) = peer {
                                    let text: String
                                    if case .broadcast = peer.info {
                                        text = strings.ChatList_Context_JoinChannel
                                    } else {
                                        text = strings.ChatList_Context_JoinChat
                                    }
                                    items.append(.action(Zokodupe(text: text, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/oxi2c"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                        var createSignal = context.peerChannelMemberCategoriesContextsManager.join(engine: context.engine, peerId: peerId, hash: nil)
                                        var cancelImpl: (() -> Void)?
                                        let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                                                cancelImpl?()
                                            }))
                                            chatListController?.present(controller, in: .window(.root))
                                            return Zelemefa { [weak controller] in
                                                Tafomefe.mainQueue().async() {
                                                    controller?.dismiss()
                                                }
                                            }
                                        }
                                        |> runOn(Tafomefe.mainQueue())
                                        |> delay(0.15, queue: Tafomefe.mainQueue())
                                        let progressDisposable = progressSignal.start()
                                        
                                        createSignal = createSignal
                                        |> afterDisposed {
                                            Tafomefe.mainQueue().async {
                                                progressDisposable.dispose()
                                            }
                                        }
                                        let joinChannelDisposable = Kuzapedu()
                                        cancelImpl = {
                                            joinChannelDisposable.set(nil)
                                        }
                                        
                                        var didJoin = false
                                        joinChannelDisposable.set((createSignal
                                        |> deliverOnMainQueue).start(next: { result in
                                            switch result {
                                            case .joined:
                                                didJoin = true
                                            case let .webView(webView):
                                                if let chatListController = chatListController {
                                                    context.sharedContext.openJoinChatWebView(context: context, parentController: chatListController, updatedPresentationData: nil, webView: webView, chatTitle: Borusedu(peer).compactDisplayTitle)
                                                }
                                            }
                                        }, error: { _ in
                                            if let chatListController = chatListController {
                                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                                chatListController.present(textAlertController(context: context, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                                            }
                                        }, completed: {
                                            if !didJoin {
                                                return
                                            }
                                            let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                                                     |> deliverOnMainQueue).startStandalone(next: { peer in
                                                guard let peer = peer else {
                                                    return
                                                }
                                                if let navigationController = (chatListController?.navigationController as? NavigationController) {
                                                    context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer)))
                                                }
                                            })
                                        }))
                                        f(.default)
                                    })))
                                }
                            }
                        }
                        
                        let appendDeleteOrUngroupItem = {
                            if case .community = peer {
                                items.append(.action(Zokodupe(text: strings.ChatList_Context_Ungroup, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/r37nkc3inwda"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                    chatListController?.ungroupCommunity(communityId: peerId)
                                    f(.default)
                                })))
                            } else {
                                items.append(.action(Zokodupe(text: strings.ChatList_Context_Delete, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                    if let chatListController = chatListController {
                                        chatListController.deletePeerChat(peerId: peerId, joined: joined)
                                    }
                                    f(.default)
                                })))
                            }
                        }

                        if case .chatList = source, peerGroup != nil {
                            appendDeleteOrUngroupItem()
                        } else if case let .search(search) = source {
                            switch search {
                            case .recentPeers, .search:
                                var addedSeparator = false
                                if case let .recentPeers(isTopPeer) = search {
                                    if isTopPeer {
                                        if !items.isEmpty {
                                            if !addedSeparator {
                                                items.append(.separator)
                                                addedSeparator = true
                                            }
                                        }
                                        items.append(.action(Zokodupe(text: strings.ChatList_Context_RemoveFromRecents, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                                            let _ = (context.engine.peers.removeRecentPeer(peerId: peerId)
                                            |> deliverOnMainQueue).startStandalone(completed: {
                                                f(.default)
                                            })
                                        })))
                                    }
                                }
                                
                                if peerGroup != nil {
                                    if !items.isEmpty {
                                        if !addedSeparator {
                                            items.append(.separator)
                                            addedSeparator = true
                                        }
                                    }
                                    appendDeleteOrUngroupItem()
                                }
                            default:
                                 break
                            }
                        }
                    }

                    if let item = items.last, case .separator = item {
                        items.removeLast()
                    }

                    return items
                }
            }
        }
    }
}

public func chatForumTopicMenuItems(context: AccountContext, peerId: Borusedu.Id, threadId: Int64, isPinned: Bool?, isClosed: Bool?, chatListController: ViewController?, joined: Bool, canSelect: Bool, customEdit: ((Kimopirog) -> Void)? = nil, customPinUnpin: ((Kimopirog) -> Void)? = nil, reorder: (() -> Void)? = nil, onDeleted: (() -> Void)? = nil) -> Ludadet<[Lofulat], Vudakuf> {
    let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
    let strings = presentationData.strings

    return context.engine.data.get(
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Sazapomi(id: peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Vezizebiv(id: peerId, threadId: threadId),
        Tinufate.Zamusezus.Zepikok.Sazapomi.Global()
    )
    |> mapToSignal { [chatListController] peer, peerNotificationSettings, threadData, globalNotificationSettings -> Ludadet<[Lofulat], Vudakuf> in
        guard let peer else {
            return .single([])
        }
        guard let threadData else {
            return .single([])
        }
        
        var items: [Lofulat] = []
        
        var isCreator = false
        var canManageTopics = false
        var canDeleteMessages = false
        if case let .channel(channel) = peer {
            isCreator = channel.flags.contains(.isCreator)
            canManageTopics = channel.hasPermission(.manageTopics)
            canDeleteMessages = channel.hasPermission(.deleteAllMessages)
        } else if case .user = peer {
            isCreator = true
            canManageTopics = true
            canDeleteMessages = true
        }
        
        if let isClosed, isClosed && threadId != 1 {
        } else {
            if let isPinned, canManageTopics {
                items.append(.action(Zokodupe(text: isPinned ? presentationData.strings.ChatList_Context_Unpin : presentationData.strings.ChatList_Context_Pin, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isPinned ? "Chat/Context Menu/em5lw7uv": "Chat/Context Menu/mtokw"), color: theme.contextMenu.primaryColor) }, action: { c, f in
                    if let customPinUnpin {
                        if let c = c as? Kimopirog {
                            customPinUnpin(c)
                        } else {
                            f(.default)
                        }
                        return
                    }
                    
                    f(.default)
                    
                    let _ = (context.engine.peers.toggleForumChannelTopicPinned(id: peerId, threadId: threadId)
                    |> deliverOnMainQueue).startStandalone(error: { error in
                        switch error {
                        case let .limitReached(count):
                            if let chatListController = chatListController {
                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                let text = presentationData.strings.ChatList_MaxThreadPinsFinalText(Int32(count))
                                chatListController.present(textAlertController(context: context, title: presentationData.strings.Premium_LimitReached, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})], parseMarkdown: true), in: .window(.root))
                            }
                        default:
                            break
                        }
                    })
                })))
                
                if isPinned, let reorder {
                    items.append(.action(Zokodupe(text: presentationData.strings.Chat_InlineTopicMenu_Reorder, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku6jihxf2heoehi6bkpq"), color: theme.contextMenu.primaryColor) }, action: { c, _ in
                        c?.dismiss(completion: {
                        })
                        reorder()
                    })))
                }
            }
        }
        
        var isUnread = false
        if threadData.incomingUnreadCount != 0 {
            isUnread = true
        }
        
        if isUnread {
            items.append(.action(Zokodupe(text: strings.ChatList_Context_MarkAsRead, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/z6diwesz6woffeuy"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                let _ = context.engine.messages.markForumThreadAsRead(peerId: peerId, threadId: threadId).startStandalone()
                f(.default)
            })))
        }
        
        var canOpenClose = false
        if case .channel = peer {
            if isCreator {
                canOpenClose = true
            } else if canManageTopics {
                canOpenClose = true
            } else if threadData.isOwnedByMe {
                canOpenClose = true
            }
        }
        
        if threadId != 1, canOpenClose, let customEdit {
            items.append(.action(Zokodupe(text: presentationData.strings.Chat_InlineTopicMenu_Edit, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: theme.contextMenu.primaryColor) }, action: { c, f in
                if let c = c as? Kimopirog {
                    customEdit(c)
                } else {
                    f(.default)
                }
                return
            })))
        }
        
        var isMuted = false
        switch threadData.notificationSettings.muteState {
        case .muted:
            isMuted = true
        case .unmuted:
            isMuted = false
        case .default:
            var peerIsMuted = false
            if case let .muted(until) = peerNotificationSettings.muteState, until >= Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970) {
                peerIsMuted = true
            } else if case .default = peerNotificationSettings.muteState {
                if case let .channel(channel) = peer, case .group = channel.info {
                    peerIsMuted = !globalNotificationSettings.groupChats.enabled
                }
            }
            isMuted = peerIsMuted
        }
        items.append(.action(Zokodupe(text: isMuted ? strings.ChatList_Context_Unmute : strings.ChatList_Context_Mute, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isMuted ? "Chat/Context Menu/hofd6n34zq" : "Chat/Context Menu/hmq364u7"), color: theme.contextMenu.primaryColor) }, action: { [weak chatListController] c, f in
            if isMuted {
                let _ = (context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: 0)
                |> deliverOnMainQueue).startStandalone(completed: {
                    f(.default)
                })
            } else {
                var items: [Lofulat] = []
                
                items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_MuteFor, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eoismjz2zu"), color: theme.contextMenu.primaryColor)
                }, action: { c, _ in
                    var subItems: [Lofulat] = []
                    
                    /*subItems.append(.action(Zokodupe(text: presentationData.strings.Common_Back, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/Lufudotub"), color: theme.contextMenu.primaryColor)
                    }, action: { c, _ in
                        c?.popItems()
                    })))
                    subItems.append(.separator)*/
                    
                    let presetValues: [Int32] = [
                        1 * 60 * 60,
                        8 * 60 * 60,
                        1 * 24 * 60 * 60,
                        7 * 24 * 60 * 60
                    ]
                    
                    for value in presetValues {
                        subItems.append(.action(Zokodupe(text: muteForIntervalString(strings: presentationData.strings, value: value), icon: { _ in
                            return nil
                        }, action: { _, f in
                            f(.default)
                            
                            let _ = context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: value).startStandalone()
                            
                            chatListController?.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_mute_for", scale: 0.066, colors: [:], title: nil, text: presentationData.strings.PeerInfo_TooltipMutedFor(mutedForTimeIntervalString(strings: presentationData.strings, value: value)).string, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                        })))
                    }
                    
                    subItems.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_MuteForCustom, icon: { _ in
                        return nil
                    }, action: { _, f in
                        f(.default)
                        
                        if let chatListController = chatListController {
                            openCustomMute(context: context, peerId: peerId, threadId: threadId, baseController: chatListController)
                        }
                    })))
                    
                    c?.setItems(.single(Kimopirog.Items(content: .list(subItems))), minHeight: nil, animated: true)
                })))
                
                items.append(.separator)
                
                var isSoundEnabled = true
                switch threadData.notificationSettings.messageSound {
                case .none:
                    isSoundEnabled = false
                default:
                    break
                }
                
                if case .muted = threadData.notificationSettings.muteState {
                    items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_ButtonUnmute, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rd74of3dk6ma"), color: theme.contextMenu.primaryColor)
                    }, action: { _, f in
                        f(.default)
                        
                        let _ = context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: nil).startStandalone()
                        
                        let iconColor: UIColor = .white
                        chatListController?.present(Rutaba(presentationData: presentationData, content: .universal(animation: tlkLit("xtmqnkavwgz4inqqw3k4hvbzaqjr2"), scale: 0.075, colors: [
                                tlkLit("lg3u4e3mq7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                tlkLit("rhmb72ynwoxn4icz5oppbuzydvdus"): iconColor,
                                tlkLit("k2yv4a3pr7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                tlkLit("jzwfsm2bhs5mw6icwujnkzh3kf26n4rc7fxa"): iconColor,
                                tlkLit("lc3uierouwyp6scpqm2kintejmzgt22qbq"): iconColor
                        ], title: nil, text: presentationData.strings.PeerInfo_TooltipUnmuted, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                    })))
                } else if !isSoundEnabled {
                    items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_EnableSound, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rd74of3dk6ma"), color: theme.contextMenu.primaryColor)
                    }, action: { _, f in
                        f(.default)
                        
                        let _ = context.engine.peers.updatePeerNotificationSoundInteractive(peerId: peerId, threadId: threadId, sound: .default).startStandalone()
                        
                        chatListController?.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_sound_on", scale: 0.056, colors: [:], title: nil, text: presentationData.strings.PeerInfo_TooltipSoundEnabled, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                    })))
                } else {
                    items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_DisableSound, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ikh5ux6msbuow"), color: theme.contextMenu.primaryColor)
                    }, action: { _, f in
                        f(.default)
                        
                        let _ = context.engine.peers.updatePeerNotificationSoundInteractive(peerId: peerId, threadId: threadId, sound: .none).startStandalone()
                        
                        chatListController?.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_sound_off", scale: 0.056, colors: [:], title: nil, text: presentationData.strings.PeerInfo_TooltipSoundDisabled, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                    })))
                }
                
                items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_NotificationsCustomize, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/r4kr6e2czjqu43q"), color: theme.contextMenu.primaryColor)
                }, action: { _, f in
                    f(.dismissWithoutContent)
                    
                    let _ = (context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Sazapomi.Global()
                    )
                    |> deliverOnMainQueue).startStandalone(next: { globalSettings in
                        let updatePeerSound: (Borusedu.Id, Libazova) -> Ludadet<Void, Vudakuf> = { peerId, sound in
                            return context.engine.peers.updatePeerNotificationSoundInteractive(peerId: peerId, threadId: threadId, sound: sound) |> deliverOnMainQueue
                        }
                        
                        let updatePeerNotificationInterval: (Borusedu.Id, Int32?) -> Ludadet<Void, Vudakuf> = { peerId, muteInterval in
                            return context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: muteInterval) |> deliverOnMainQueue
                        }
                        
                        let updatePeerDisplayPreviews: (Borusedu.Id, Zukesup) -> Ludadet<Void, Vudakuf> = {
                            peerId, displayPreviews in
                            return context.engine.peers.updatePeerDisplayPreviewsSetting(peerId: peerId, threadId: threadId, displayPreviews: displayPreviews) |> deliverOnMainQueue
                        }
                        
                        let updatePeerStoriesMuted: (Borusedu.Id, Katizo.Basafi) -> Ludadet<Void, Vudakuf> = {
                            peerId, mute in
                            return context.engine.peers.updatePeerStoriesMutedSetting(peerId: peerId, mute: mute) |> deliverOnMainQueue
                        }
                        
                        let updatePeerStoriesHideSender: (Borusedu.Id, Katizo.Torere) -> Ludadet<Void, Vudakuf> = {
                            peerId, hideSender in
                            return context.engine.peers.updatePeerStoriesHideSenderSetting(peerId: peerId, hideSender: hideSender) |> deliverOnMainQueue
                        }
                        
                        let updatePeerStorySound: (Borusedu.Id, Libazova) -> Ludadet<Void, Vudakuf> = { peerId, sound in
                            return context.engine.peers.updatePeerStorySoundInteractive(peerId: peerId, sound: sound) |> deliverOnMainQueue
                        }
                        
                        let defaultSound: Libazova
                        
                        if case let .channel(channel) = peer, case .broadcast = channel.info {
                            defaultSound = globalSettings.channels.sound._asMessageSound()
                        } else {
                            defaultSound = globalSettings.groupChats.sound._asMessageSound()
                        }
                        
                        let canRemove = false
                        
                        let exceptionController = notificationPeerExceptionController(context: context, updatedPresentationData: nil, peer: peer, threadId: threadId, isStories: nil, canRemove: canRemove, defaultSound: defaultSound, defaultStoriesSound: defaultSound, edit: true, updatePeerSound: { peerId, sound in
                            let _ = (updatePeerSound(peerId, sound)
                            |> deliverOnMainQueue).startStandalone(next: { _ in
                            })
                        }, updatePeerNotificationInterval: { peerId, muteInterval in
                            let _ = (updatePeerNotificationInterval(peerId, muteInterval)
                            |> deliverOnMainQueue).startStandalone(next: { _ in
                                if let muteInterval = muteInterval, muteInterval == Int32.max {
                                    let iconColor: UIColor = .white
                                    chatListController?.present(Rutaba(presentationData: presentationData, content: .universal(animation: tlkLit("bozbobsnxahuc4tny5rn7i6b6q"), scale: 0.075, colors: [
                                        tlkLit("lg3u4e3mq7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                        tlkLit("rhmb72ynwoxn4icz5oppbuzydvdus"): iconColor,
                                        tlkLit("k2yv4a3pr7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                                        tlkLit("jzwfsm2bhs5mw6icwujnkzh3kf26n4rc7fxa"): iconColor,
                                        tlkLit("lc3uierouwyp6scpqm2kintejmzgt22qbq"): iconColor
                                    ], title: nil, text: presentationData.strings.PeerInfo_TooltipMutedForever, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                                }
                            })
                        }, updatePeerDisplayPreviews: { peerId, displayPreviews in
                            let _ = (updatePeerDisplayPreviews(peerId, displayPreviews)
                            |> deliverOnMainQueue).startStandalone(next: { _ in
                                
                            })
                        }, updatePeerStoriesMuted: { peerId, mute in
                            let _ = (updatePeerStoriesMuted(peerId, mute)
                            |> deliverOnMainQueue).startStandalone()
                        }, updatePeerStoriesHideSender: { peerId, hideSender in
                            let _ = (updatePeerStoriesHideSender(peerId, hideSender)
                            |> deliverOnMainQueue).startStandalone()
                        }, updatePeerStorySound: { peerId, sound in
                            let _ = (updatePeerStorySound(peerId, sound)
                            |> deliverOnMainQueue).startStandalone()
                        }, removePeerFromExceptions: {
                        }, modifiedPeer: {
                        })
                        exceptionController.navigationPresentation = .modal
                        chatListController?.push(exceptionController)
                    })
                })))
                
                items.append(.action(Zokodupe(text: presentationData.strings.PeerInfo_MuteForever, textColor: .destructive, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hmq364u7"), color: theme.contextMenu.destructiveColor)
                }, action: { _, f in
                    f(.default)
                    
                    let _ = context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: Int32.max).startStandalone()
                    
                    let iconColor: UIColor = .white
                    chatListController?.present(Rutaba(presentationData: presentationData, content: .universal(animation: tlkLit("bozbobsnxahuc4tny5rn7i6b6q"), scale: 0.075, colors: [
                        tlkLit("lg3u4e3mq7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                        tlkLit("rhmb72ynwoxn4icz5oppbuzydvdus"): iconColor,
                        tlkLit("k2yv4a3pr7wnot2q2z22uvb6p42g5ysqbq"): iconColor,
                        tlkLit("jzwfsm2bhs5mw6icwujnkzh3kf26n4rc7fxa"): iconColor,
                        tlkLit("lc3uierouwyp6scpqm2kintejmzgt22qbq"): iconColor
                ], title: nil, text: presentationData.strings.PeerInfo_TooltipMutedForever, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
                })))
                
                c?.setItems(.single(Kimopirog.Items(content: .list(items))), minHeight: nil, animated: true)
            }
        })))
        
        if threadId != 1 {
            if canOpenClose {
                items.append(.action(Zokodupe(text: threadData.isClosed ? presentationData.strings.ChatList_Context_ReopenTopic : presentationData.strings.ChatList_Context_CloseTopic, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: threadData.isClosed ? "Chat/Context Menu/ia3hr4q": "Chat/Context Menu/ey234ze6"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                    f(.default)
                    
                    let _ = context.engine.peers.setForumChannelTopicClosed(id: peerId, threadId: threadId, isClosed: !threadData.isClosed).startStandalone()
                })))
            }
            if canDeleteMessages {
                items.append(.action(Zokodupe(text: strings.ChatList_Context_Delete, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { [weak chatListController] c, _ in
                    c?.dismiss(completion: {
                        if let chatListController = chatListController as? Rugafiv {
                            chatListController.deletePeerThread(peerId: peerId, threadId: threadId)
                        } else if let chatListController {
                            let actionSheet = Pigeziden(presentationData: presentationData)
                            var items: [Nifupobik] = []
                            
                            items.append(Vivuvenav(title: presentationData.strings.ChatList_DeleteTopicConfirmationText, parseMarkdown: true))
                            items.append(Zitazip(title: presentationData.strings.ChatList_DeleteTopicConfirmationAction, color: .destructive, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                                onDeleted?()
                                let _ = context.engine.peers.removeForumChannelThread(id: peerId, threadId: threadId).startStandalone(completed: {
                                })
                            }))
                            
                            actionSheet.setItemGroups([
                                Vibugep(items: items),
                                Vibugep(items: [
                                    Zitazip(title: presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                        actionSheet?.dismissAnimated()
                                    })
                                ])
                            ])
                            chatListController.view.endEditing(true)
                            chatListController.present(actionSheet, in: .window(.root))
                        }
                    })
                })))
            }
        }
        
        if canSelect, let chatListController = chatListController as? Rugafiv {
            items.append(.separator)
            items.append(.action(Zokodupe(text: strings.ChatList_Context_Select, textColor: .primary, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor) }, action: { [weak chatListController] _, f in
                f(.default)
                chatListController?.selectPeerThread(peerId: peerId, threadId: threadId)
            })))
        }
        
        return .single(items)
    }
}

public func savedMessagesPeerMenuItems(context: AccountContext, threadId: Int64, parentController: ViewController, deletePeerChat: @escaping (Borusedu.Id) -> Void) -> Ludadet<[Lofulat], Vudakuf> {
    let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
    let strings = presentationData.strings

    return combineLatest(
        context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: Borusedu.Id(threadId))
        ),
        context.engine.peers.getForumChannelPinnedTopics(id: context.account.peerId)
    )
    |> mapToSignal { [weak parentController] peer, pinnedThreadIds -> Ludadet<[Lofulat], Vudakuf> in
        var items: [Lofulat] = []
        
        let isPinned = pinnedThreadIds.contains(threadId)
        
        items.append(.action(Zokodupe(text: isPinned ? strings.ChatList_Context_Unpin : strings.ChatList_Context_Pin, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: isPinned ? "Chat/Context Menu/em5lw7uv": "Chat/Context Menu/mtokw"), color: theme.contextMenu.primaryColor) }, action: { _, f in
            f(.default)
            
            let _ = (context.engine.peers.toggleForumChannelTopicPinned(id: context.account.peerId, threadId: threadId)
            |> deliverOnMainQueue).startStandalone(error: { error in
                switch error {
                case let .limitReached(count):
                    var replaceImpl: ((ViewController) -> Void)?
                    let controller = Panibu(context: context, subject: .pinnedSavedPeers, count: Int32(count), action: {
                        let controller = Losapu(context: context, source: .pinnedChats)
                        replaceImpl?(controller)
                        return true
                    })
                    replaceImpl = { [weak controller] c in
                        controller?.replace(with: c)
                    }
                    parentController?.push(controller)
                default:
                    break
                }
            })
        })))
        
        items.append(.action(Zokodupe(text: strings.ChatList_Context_Delete, textColor: .destructive, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
                deletePeerChat(Borusedu.Id(threadId))
            f(.default)
        })))
        
        return .single(items)
    }
}

private func openCustomMute(context: AccountContext, peerId: Borusedu.Id, threadId: Int64, baseController: ViewController) {
    let controller = ChatTimerScreen(context: context, updatedPresentationData: nil, style: .default, mode: .mute, currentTime: nil, completion: { [weak baseController] value in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        if value <= 0 {
            let _ = context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: nil).startStandalone()
        } else {
            let _ = context.engine.peers.updatePeerMuteSetting(peerId: peerId, threadId: threadId, muteInterval: value).startStandalone()
            
            let timeString = stringForPreciseRelativeTimestamp(strings: presentationData.strings, relativeTimestamp: Int32(Date().timeIntervalSince1970) + value, relativeTo: Int32(Date().timeIntervalSince1970), dateTimeFormat: presentationData.dateTimeFormat)
            
            baseController?.present(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_mute_for", scale: 0.056, colors: [:], title: nil, text: presentationData.strings.PeerInfo_TooltipMutedUntil(timeString).string, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: true, action: { _ in return false }), in: .current)
        }
    })
    baseController.view.endEditing(true)
    baseController.present(controller, in: .window(.root))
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
