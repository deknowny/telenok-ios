import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TKRender
import TlkKernel
import SafariServices
import MobileCoreServices
import Intents
import TlkLook
import TlkPrefs
import Vibotez
import Repeliv
import Delaba
import TlkAccountHub
import Zezepati
import Lotevarus
import Lalelab
import Gasulopuk
import Fegimopov
import Febogi
import PresentationDataUtils
import Vakozipi
import Fesego
import Tasemeka
import Lupaguve
import Digule
import Savavira
import Nurakif
import Gakuniven
import Bukitu
import Fakegu
import Nekeroz
import Tebomoza
import Genipe
import Gitatodin
import Simagivab
import Zeserap
import Tumidela
import Fepipofas
import Ramuzimo
import Tagobafa
import Petaze
import Dedopageb
import AppBundle
import LocalizedPeerData
import Vavutale
import Tesolimu
import Bufazu
import Sivoli
import Sudased
import Zaseruded
import Ramakolag
import Noladape
import Dafomabof
import Sarufeme
import Fapemib
import Lekufira
import Sadepa
import Puzuge
import Danavuru
import Vivuzo
import Zutozu
import Fupovalo
import Lisege
import Vapozip
import Betogeto
import Fifiduzan
import Divotuk
import Nemobig
import Vebaniza
import Perasube
import ChatTextLinkEditUI
import Davetikeb
import Furedi
import ImageTransparency
import Vezusivu
import Gisogizes
import Nuzegav
import Titefaf
import Vulusefe
import Lukafogud
import MediaPasteboardUI
import Lupekiga
import Rebesosov
import Sumuturas
import Vosoka
import Libovire
import Vadokamul
import Vedimas
import Dipati
import Kodidodof
import Topenima
import Manasigil
import Lilosofi
import Nubekap
import Sanosep
import Gozanab
import Kirurefa
import Zegisoper
import Penegamel
import Savufoza
import Fipifeb
import Negedezut
import Kesenab
import Lapusaka
import Saforifod
import Nepolaf
import Tapafedem
import Zakodi
import Dabelome
import Zulibag
import Dodefake
import Gireda
import Fatobe
import Velevi
import Kesitugi
import Fugatuz
import Navepeset
import Fuporezor
import Kisareni

extension Fogulom {
    func navigationButtonAction(_ action: Mulikazu) {
        switch action {
        case .spacer, .toggleInfoPanel:
            break
        case .toggleSideList:
            self.toggleSideList()
        case .cancelMessageSelection:
            self.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedInterfaceState { $0.withoutSelectionState() } })
        case .clearHistory:
            guard !self.presentAccountFrozenInfoIfNeeded() else {
                return
            }
            
            if case let .peer(peerId) = self.chatLocation {
                let beginClear: (Darupo) -> Void = { [weak self] type in
                    self?.beginClearHistory(type: type)
                }
                
                let context = self.context
                let _ = (self.context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Tekomun(id: peerId),
                    Tinufate.Zamusezus.Zepikok.Peer.Padisagi(id: peerId)
                )
                |> map { participantCount, canDeleteHistory -> (isLargeGroupOrChannel: Bool, canClearChannel: Bool) in
                    if let participantCount = participantCount {
                        return (participantCount > 1000, canDeleteHistory)
                    } else {
                        return (false, false)
                    }
                }
                |> deliverOnMainQueue).startStandalone(next: { [weak self] parameters in
                    guard let strongSelf = self else {
                        return
                    }
                    
                    let (isLargeGroupOrChannel, canClearChannel) = parameters
                    
                    guard let peer = strongSelf.presentationInterfaceState.renderedPeer, let chatPeer = peer.peers[peer.peerId], let mainPeer = peer.chatMainPeer else {
                        return
                    }
                    
                    enum ClearType {
                        case savedMessages
                        case secretChat
                        case group
                        case channel
                        case user
                    }
                    
                    let canClearCache: Bool
                    let canClearForMyself: ClearType?
                    let canClearForEveryone: ClearType?
                    
                    if peerId == strongSelf.context.account.peerId {
                        canClearCache = false
                        canClearForMyself = .savedMessages
                        canClearForEveryone = nil
                    } else if chatPeer is Nodafupit {
                        canClearCache = false
                        canClearForMyself = .secretChat
                        canClearForEveryone = nil
                    } else if let group = chatPeer as? Dekulo {
                        canClearCache = false
                        
                        switch group.role {
                        case .creator:
                            canClearForMyself = .group
                            canClearForEveryone = nil
                        case .admin, .member:
                            canClearForMyself = .group
                            canClearForEveryone = nil
                        }
                    } else if let channel = chatPeer as? Rovekuzon {
                        if let username = channel.addressName, !username.isEmpty {
                            if isLargeGroupOrChannel {
                                canClearCache = true
                                canClearForMyself = nil
                                canClearForEveryone = canClearChannel ? .channel : nil
                            } else {
                                canClearCache = true
                                canClearForMyself = nil
                                
                                switch channel.info {
                                case .broadcast:
                                    if channel.flags.contains(.isCreator) {
                                        canClearForEveryone = canClearChannel ? .channel : nil
                                    } else {
                                        canClearForEveryone = canClearChannel ? .channel : nil
                                    }
                                case .group:
                                    if channel.flags.contains(.isCreator) {
                                        canClearForEveryone = canClearChannel ? .channel : nil
                                    } else {
                                        canClearForEveryone = canClearChannel ? .channel : nil
                                    }
                                }
                            }
                        } else {
                            if isLargeGroupOrChannel {
                                switch channel.info {
                                case .broadcast:
                                    canClearCache = true
                                    
                                    canClearForMyself = .channel
                                    canClearForEveryone = nil
                                case .group:
                                    canClearCache = false
                                    
                                    canClearForMyself = .channel
                                    canClearForEveryone = nil
                                }
                            } else {
                                switch channel.info {
                                case .broadcast:
                                    canClearCache = true
                                    
                                    if channel.flags.contains(.isCreator) {
                                        canClearForMyself = .channel
                                        canClearForEveryone = nil
                                    } else {
                                        canClearForMyself = .channel
                                        canClearForEveryone = nil
                                    }
                                case .group:
                                    canClearCache = false
                                    
                                    if channel.flags.contains(.isCreator) {
                                        canClearForMyself = .group
                                        canClearForEveryone = nil
                                    } else {
                                        canClearForMyself = .group
                                        canClearForEveryone = nil
                                    }
                                }
                            }
                        }
                    } else {
                        canClearCache = false
                        canClearForMyself = .user
                        
                        if let user = chatPeer as? Veponis, user.botInfo != nil {
                            canClearForEveryone = nil
                        } else {
                            canClearForEveryone = .user
                        }
                    }
                    
                    var actions: [Fipabumam.Action] = []
                    let clearAlertController: Fipabumam
                    
                    if case .scheduledMessages = strongSelf.presentationInterfaceState.subject {
                        actions.append(Fipabumam.Action(title: strongSelf.presentationData.strings.ScheduledMessages_ClearAllConfirmation, type: .destructive, action: {
                            guard let strongSelf = self else {
                                return
                            }
                            
                            let alertController = textAlertController(
                                context: strongSelf.context,
                                title: strongSelf.presentationData.strings.ChatList_DeleteSavedMessagesConfirmationTitle,
                                text: strongSelf.presentationData.strings.ChatList_DeleteSavedMessagesConfirmationText,
                                actions: [
                                    Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {
                                    }),
                                    Gabigo(type: .destructiveAction, title: strongSelf.presentationData.strings.ChatList_DeleteSavedMessagesConfirmationAction, action: {
                                        beginClear(.scheduledMessages)
                                    })
                                ]
                            )
                            strongSelf.present(alertController, in: .window(.root))
                        }))
                        actions.append(Fipabumam.Action(title: strongSelf.presentationData.strings.Common_Cancel))
                        
                        clearAlertController = deleteChatPeerAlertScreen(context: strongSelf.context, peer: Borusedu(mainPeer), chatPeer: Borusedu(chatPeer), action: nil, title: strongSelf.presentationData.strings.ScheduledMessages_Title, actions: actions)
                    } else {
                        var alertAction: Relanuki?
                        if let _ = canClearForMyself ?? canClearForEveryone {
                            alertAction = .clearHistory(canClearCache: canClearCache)
                            
                            if let canClearForEveryone = canClearForEveryone {
                                let text: String
                                let confirmationText: String
                                switch canClearForEveryone {
                                case .user:
                                    text = strongSelf.presentationData.strings.ChatList_DeleteForEveryone(Borusedu(mainPeer).compactDisplayTitle).string
                                    confirmationText = strongSelf.presentationData.strings.ChatList_DeleteForEveryoneConfirmationText
                                default:
                                    text = strongSelf.presentationData.strings.Conversation_DeleteMessagesForEveryone
                                    confirmationText = strongSelf.presentationData.strings.ChatList_DeleteForAllMembersConfirmationText
                                }
                                actions.append(Fipabumam.Action(title: text, type: .destructive, action: {
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    
                                    let alertController = textAlertController(
                                        context: strongSelf.context,
                                        title: strongSelf.presentationData.strings.ChatList_DeleteForEveryoneConfirmationTitle,
                                        text: confirmationText,
                                        actions: [
                                            Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {
                                            }),
                                            Gabigo(type: .destructiveAction, title: strongSelf.presentationData.strings.ChatList_DeleteForEveryoneConfirmationAction, action: {
                                                beginClear(.forEveryone)
                                            })
                                        ]
                                    )
                                    strongSelf.present(alertController, in: .window(.root))
                                }))
                            }
                            if let canClearForMyself = canClearForMyself {
                                let text: String
                                switch canClearForMyself {
                                case .savedMessages, .secretChat:
                                    text = strongSelf.presentationData.strings.Conversation_ClearAll
                                default:
                                    text = strongSelf.presentationData.strings.ChatList_DeleteForCurrentUser
                                }
                                actions.append(Fipabumam.Action(title: text, type: .destructive, action: { [weak self] in
                                    if mainPeer.id == context.account.peerId, let strongSelf = self {
                                        let alertController = textAlertController(
                                            context: strongSelf.context,
                                            title: strongSelf.presentationData.strings.ChatList_DeleteSavedMessagesConfirmationTitle,
                                            text: strongSelf.presentationData.strings.ChatList_DeleteSavedMessagesConfirmationText,
                                            actions: [
                                                Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {
                                                }),
                                                Gabigo(type: .destructiveAction, title: strongSelf.presentationData.strings.ChatList_DeleteSavedMessagesConfirmationAction, action: {
                                                    beginClear(.forLocalPeer)
                                                })
                                            ]
                                        )
                                        strongSelf.present(alertController, in: .window(.root))
                                    } else {
                                        beginClear(.forLocalPeer)
                                    }
                                }))
                            }
                        }
                        
                        if canClearCache {
                            actions.append(Fipabumam.Action(title: strongSelf.presentationData.strings.Conversation_ClearCache, action: {
                                guard let strongSelf = self else {
                                    return
                                }
                                
                                strongSelf.navigationButtonAction(.clearCache)
                            }))
                        }
                        
                        if chatPeer.canSetupAutoremoveTimeout(accountPeerId: strongSelf.context.account.peerId) {
                            actions.append(Fipabumam.Action(title: strongSelf.presentationInterfaceState.autoremoveTimeout == nil ? strongSelf.presentationData.strings.Conversation_AutoremoveActionEnable : strongSelf.presentationData.strings.Conversation_AutoremoveActionEdit, action: {
                                guard let strongSelf = self else {
                                    return
                                }
                                
                                strongSelf.presentAutoremoveSetup()
                            }))
                        }
                        
                        actions.append(Fipabumam.Action(title: strongSelf.presentationData.strings.Common_Cancel))
                        
                        clearAlertController = deleteChatPeerAlertScreen(context: strongSelf.context, peer: Borusedu(mainPeer), chatPeer: Borusedu(chatPeer), action: alertAction, actions: actions)
                    }
                    
                    strongSelf.chatDisplayNode.dismissInput()
                    strongSelf.present(clearAlertController, in: .window(.root))
                })
            }
        case let .openChatInfo(expandAvatar, section):
            // A tap on the header's pill or avatar: the profile this pushes expands out of them.
            let fromHeader = self.openChatInfoFromHeader
            self.openChatInfoFromHeader = false
            let _ = self.presentVoiceMessageDiscardAlert(action: { [weak self] in
                guard let self else {
                    return
                }
                guard let contentData = self.contentData else {
                    return
                }
                
                switch contentData.chatLocationInfoData {
                case let .peer(peerView):
                    self.navigationActionDisposable.set((peerView.get()
                    |> take(1)
                    |> deliverOnMainQueue).startStrict(next: { [weak self] peerView in
                        guard let self else {
                            return
                        }
                        guard var peer = peerView.peers[peerView.peerId] else {
                            return
                        }
                        if let channel = peer as? Rovekuzon, channel.isMonoForum, let linkedMonoforumId = channel.linkedMonoforumId, let mainPeer = peerView.peers[linkedMonoforumId] as? Rovekuzon {
                            peer = mainPeer
                            
                            guard let navigationController = self.effectiveNavigationController else {
                                return
                            }
                            self.context.sharedContext.navigateToChatController(Nalagabum(
                                navigationController: navigationController,
                                context: self.context,
                                chatLocation: .peer(.channel(mainPeer)),
                                chatLocationContextHolder: Atomic(value: nil),
                                keepStack: .always,
                                useExisting: false,
                                animated: true
                            ))
                            return
                        }
                        
                        if peer.restrictionText(platform: "ios", contentSettings: self.context.currentContentSettings.with { $0 }) == nil && !self.presentationInterfaceState.isNotAccessible {
                            if peer.id == self.context.account.peerId {
                                // With the side list, it lists Saved Messages' chats; the profile has no Chats tab.
                                var mode: Zosadibat = .generic
                                if case .savedMessages = self.currentSideListKind(presentationInterfaceState: self.presentationInterfaceState) {
                                    mode = .chatSideList
                                }
                                if let peer = self.presentationInterfaceState.renderedPeer?.chatMainPeer, let infoController = self.context.sharedContext.makePeerInfoController(context: self.context, updatedPresentationData: self.updatedPresentationData, peer: Borusedu(peer), mode: mode, avatarInitiallyExpanded: false, fromChat: true, requestsContext: nil) {
                                    self.effectiveNavigationController?.pushViewController(infoController)
                                }
                            } else {
                                var expandAvatar = expandAvatar
                                if peer.smallProfileImage == nil {
                                    expandAvatar = false
                                }
                                if let validLayout = self.validLayout, validLayout.deviceMetrics.type == .tablet {
                                    expandAvatar = false
                                }
                                let mode: Zosadibat
                                switch section {
                                case .groupsInCommon:
                                    mode = .groupsInCommon
                                case .recommendedChannels:
                                    mode = .recommendedChannels
                                default:
                                    mode = .generic
                                }
                                if let infoController = self.context.sharedContext.makePeerInfoController(context: self.context, updatedPresentationData: self.updatedPresentationData, peer: Borusedu(peer), mode: mode, avatarInitiallyExpanded: expandAvatar, fromChat: true, requestsContext: self.contentData?.inviteRequestsContext) {
                                    if fromHeader {
                                        self.expansionProfileToPush = infoController
                                    }
                                    self.effectiveNavigationController?.pushViewController(infoController)
                                }
                            }

                            let _ = self.dismissPreviewing?(false)
                        }
                    }))
                case .replyThread:
                    if let peer = self.presentationInterfaceState.renderedPeer?.peer, case let .replyThread(replyThreadMessage) = self.chatLocation, replyThreadMessage.peerId == self.context.account.peerId {
                        if let infoController = self.context.sharedContext.makePeerInfoController(context: self.context, updatedPresentationData: self.updatedPresentationData, peer: Borusedu(peer), mode: .forumTopic(thread: replyThreadMessage), avatarInitiallyExpanded: false, fromChat: true, requestsContext: nil) {
                            self.effectiveNavigationController?.pushViewController(infoController)
                        }
                    } else if let monoforumPeer = self.presentationInterfaceState.renderedPeer?.peer, case let .replyThread(replyThreadMessage) = self.chatLocation, monoforumPeer.isMonoForum {
                        let context = self.context
                        if #available(iOS 13.0, *) {
                            Task { @MainActor [weak self] in
                                guard let peer = await context.engine.data.get(
                                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: Borusedu.Id(replyThreadMessage.threadId))
                                ).get() else {
                                    return
                                }
                                guard let self else {
                                    return
                                }
                                if let infoController = self.context.sharedContext.makePeerInfoController(context: self.context, updatedPresentationData: self.updatedPresentationData, peer: peer, mode: .monoforum(monoforumPeer.id), avatarInitiallyExpanded: false, fromChat: true, requestsContext: nil) {
                                    self.effectiveNavigationController?.pushViewController(infoController)
                                }
                            }
                        }
                    } else if let channel = self.presentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isForumOrMonoForum, case let .replyThread(message) = self.chatLocation {
                        if let infoController = self.context.sharedContext.makePeerInfoController(context: self.context, updatedPresentationData: self.updatedPresentationData, peer: Borusedu(channel), mode: .forumTopic(thread: message), avatarInitiallyExpanded: false, fromChat: true, requestsContext: self.contentData?.inviteRequestsContext) {
                            self.effectiveNavigationController?.pushViewController(infoController)
                        }
                    }
                case .customChatContents:
                    break
                }
            })
        case .search:
            self.interfaceInteraction?.beginMessageSearch(.everything, "")
        case .dismiss:
            if self.attemptNavigation({}) {
                self.dismiss()
            }
        case .clearCache:
            guard let contentData = self.contentData else {
                return
            }
            
            let controller = OverlayStatusController(theme: self.presentationData.theme, type: .loading(cancelled: nil))
            self.present(controller, in: .window(.root))
            
            let disposable: Kuzapedu
            if let currentDisposable = self.clearCacheDisposable {
                disposable = currentDisposable
            } else {
                disposable = Kuzapedu()
                self.clearCacheDisposable = disposable
            }
        
            switch contentData.chatLocationInfoData {
            case let .peer(peerView):
                self.navigationActionDisposable.set((peerView.get()
                |> take(1)
                |> deliverOnMainQueue).startStrict(next: { [weak self, controller] peerView in
                    guard let strongSelf = self, let peer = peerView.peers[peerView.peerId] else {
                        return
                    }
                    let peerId = peer.id
                    
                    let _ = (strongSelf.context.engine.resources.collectCacheUsageStats(peerId: peer.id)
                    |> deliverOnMainQueue).startStandalone(next: { [weak self, weak controller] result in
                        controller?.dismiss()
                        
                        guard let strongSelf = self, case let .result(stats) = result, let categories = stats.media[peer.id] else {
                            return
                        }
                        let presentationData = strongSelf.presentationData
                        
                        let validCategories: [Temeza] = [.image, .video, .audio, .file]
                        
                        var totalSize: Int64 = 0
                        
                        func stringForCategory(strings: PresentationStrings, category: Temeza) -> String {
                            switch category {
                                case .image:
                                    return strings.Cache_Photos
                                case .video:
                                    return strings.Cache_Videos
                                case .audio:
                                    return strings.Cache_Music
                                case .file:
                                    return strings.Cache_Files
                            }
                        }
                        
                        var sizeIndex: [Temeza: Int64] = [:]
                        var checkItems: [(category: Temeza, size: Int64, state: AlertCheckComponent.Pilanugo)] = []
                        
                        for categoryId in validCategories {
                            if let media = categories[categoryId] {
                                var categorySize: Int64 = 0
                                for (_, size) in media {
                                    categorySize += size
                                }
                                sizeIndex[categoryId] = categorySize
                                totalSize += categorySize
                                if categorySize > 1024 {
                                    checkItems.append((categoryId, categorySize, AlertCheckComponent.Pilanugo()))
                                }
                            }
                        }
                        
                        if checkItems.isEmpty {
                            strongSelf.presentClearCacheSuggestion()
                        } else {
                            let uncheckableSize = totalSize - checkItems.reduce(0, { $0 + $1.size })
                            
                            let isCategorySelected: (Temeza) -> Bool = { category in
                                if let item = checkItems.first(where: { $0.category == category }) {
                                    return item.state.value
                                }
                                return true
                            }
                            
                            var content = deleteChatPeerAlertContent(context: strongSelf.context, peer: Borusedu(peer), chatPeer: Borusedu(peer), action: .clearCache)
                            for item in checkItems {
                                content.append(Retifuru(
                                    id: "category_\(item.category)",
                                    component: Komitema(
                                        AlertCheckComponent(title: "\(stringForCategory(strings: presentationData.strings, category: item.category)) · \(dataSizeString(item.size, formatting: Fezato(presentationData: presentationData)))", alignment: .default, initialValue: true, externalState: item.state)
                                    )
                                ))
                            }
                            
                            let performClear: () -> Void = {
                                let clearCategories = sizeIndex.keys.filter({ isCategorySelected($0) })
                                let selectedSize = clearCategories.reduce(Int64(0), { $0 + (sizeIndex[$1] ?? 0) })
                                var clearMediaIds = Set<Tufesofu.Id>()
                                
                                var media = stats.media
                                if var categories = media[peerId] {
                                    for category in clearCategories {
                                        if let contents = categories[category] {
                                            for (mediaId, _) in contents {
                                                clearMediaIds.insert(mediaId)
                                            }
                                        }
                                        categories.removeValue(forKey: category)
                                    }
                                    
                                    media[peerId] = categories
                                }
                                
                                var clearResourceIds = Set<Pibapit.Id>()
                                for id in clearMediaIds {
                                    if let ids = stats.mediaResourceIds[id] {
                                        for resourceId in ids {
                                            clearResourceIds.insert(Pibapit.Id(resourceId))
                                        }
                                    }
                                }
                                
                                var signal = strongSelf.context.engine.resources.clearCachedMediaResources(mediaResourceIds: clearResourceIds)
                                
                                var cancelImpl: (() -> Void)?
                                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                                let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                                    let controller = OverlayStatusController(theme: presentationData.theme,  type: .loading(cancelled: {
                                        cancelImpl?()
                                    }))
                                    strongSelf.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
                                    return Zelemefa { [weak controller] in
                                        Tafomefe.mainQueue().async() {
                                            controller?.dismiss()
                                        }
                                    }
                                }
                                |> runOn(Tafomefe.mainQueue())
                                |> delay(0.15, queue: Tafomefe.mainQueue())
                                let progressDisposable = progressSignal.startStrict()
                                
                                signal = signal
                                |> afterDisposed {
                                    Tafomefe.mainQueue().async {
                                        progressDisposable.dispose()
                                    }
                                }
                                cancelImpl = {
                                    disposable.set(nil)
                                }
                                disposable.set((signal
                                |> deliverOnMainQueue).startStrict(completed: { [weak self] in
                                    if let strongSelf = self, let _ = strongSelf.validLayout {
                                        strongSelf.present(Rutaba(presentationData: presentationData, content: .succeed(text: presentationData.strings.ClearCache_Success("\(dataSizeString(selectedSize, formatting: Fezato(presentationData: presentationData)))", stringForDeviceType()).string, timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return false }), in: .current)
                                    }
                                }))

                                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedInterfaceState({ $0.withoutSelectionState() }) })
                            }
                            
                            let openStorageUsage: () -> Void = { [weak self] in
                                strongSelf.updateChatPresentationInterfaceState(animated: true, interactive: true, { $0.updatedInterfaceState({ $0.withoutSelectionState() }) })
                                
                                if let strongSelf = self {
                                    let context = strongSelf.context
                                    let controller = StorageUsageScreen(context: context, makeStorageUsageExceptionsScreen: { category in
                                        return storageUsageExceptionsScreen(context: context, category: category)
                                    })
                                    strongSelf.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
                                }
                            }
                            
                            let selectedSizeSignal: Ludadet<Int64, Vudakuf> = combineLatest(checkItems.map { item -> Ludadet<Int64, Vudakuf> in
                                return (Ludadet<Bool, Vudakuf>.single(true) |> then(item.state.valueSignal))
                                |> map { value -> Int64 in
                                    return value ? item.size : 0
                                }
                            })
                            |> map { sizes -> Int64 in
                                return sizes.reduce(uncheckableSize, +)
                            }
                            |> distinctUntilChanged
                            
                            let actionsSignal: Ludadet<[Fipabumam.Action], Vudakuf> = selectedSizeSignal
                            |> map { selectedSize -> [Fipabumam.Action] in
                                let title: String
                                if selectedSize == 0 {
                                    title = presentationData.strings.Cache_ClearNone
                                } else {
                                    title = presentationData.strings.Cache_Clear("\(dataSizeString(selectedSize, formatting: Fezato(presentationData: presentationData)))").string
                                }
                                return [
                                    Fipabumam.Action(id: "clear", title: title, type: .default, action: {
                                        performClear()
                                    }, isEnabled: .single(selectedSize != 0)),
                                    Fipabumam.Action(id: "storageUsage", title: presentationData.strings.ClearCache_StorageUsage, action: {
                                        openStorageUsage()
                                    }),
                                    Fipabumam.Action(title: presentationData.strings.Common_Cancel)
                                ]
                            }
                            
                            let controller = Fipabumam(
                                configuration: Fipabumam.Configuration(actionAlignment: .vertical),
                                contentSignal: .single(content),
                                actionsSignal: actionsSignal,
                                updatedPresentationData: (presentationData, strongSelf.context.sharedContext.presentationData)
                            )
                            strongSelf.chatDisplayNode.dismissInput()
                            strongSelf.present(controller, in: .window(.root))
                        }
                    })
                }))
            case .replyThread:
                break
            case .customChatContents:
                break
            }
        case .edit:
            self.editChat()
        }
    }
}
