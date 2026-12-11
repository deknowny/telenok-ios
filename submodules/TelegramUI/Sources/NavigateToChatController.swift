import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import Savavira
import Gakuniven
import Zutozu
import Fepipofas
import Tesolimu
import Nemobig
import Betogeto
import Sapapaka
import Velevi
import Kodidodof
import Dodefake
import Rebesosov
import Vosoro
import Gireda
import Vukinalub
import Sipovofom

public func navigateToChatControllerImpl(_ params: Nalagabum) {
    if case let .peer(peer) = params.chatLocation {
        let _ = params.context.engine.peers.ensurePeerIsLocallyAvailable(peer: peer).startStandalone()
    }
    
    var requiresAgeVerification: Ludadet<Bool, Vudakuf> = .single(false)
    if !params.skipAgeVerification, case let .peer(peer) = params.chatLocation {
        requiresAgeVerification = requireAgeVerification(context: params.context, peer: peer)
    }
    
    var viewForumAsMessages: Ludadet<Bool, Vudakuf> = .single(false)
    if case let .peer(peer) = params.chatLocation, case let .channel(channel) = peer, channel.flags.contains(.isMonoforum) {
        if let linkedMonoforumId = channel.linkedMonoforumId {
            viewForumAsMessages = params.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: linkedMonoforumId)
            )
            |> map { peer -> Bool in
                guard case let .channel(channel) = peer else {
                    return false
                }
                return channel.adminRights == nil
            }
        } else {
            viewForumAsMessages = .single(false)
        }
    } else if case let .peer(peer) = params.chatLocation, case let .channel(channel) = peer, channel.flags.contains(.isForum) {
        if channel.flags.contains(.displayForumAsTabs) {
            viewForumAsMessages = .single(true)
        } else {
            viewForumAsMessages = params.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Pekefezep(id: peer.id))
            |> take(1)
            |> map { cachedPeerData in
                if let cachedData = cachedPeerData as? Veripog, case let .known(viewForumAsMessages) = cachedData.viewForumAsMessages, viewForumAsMessages {
                    return true
                } else {
                    return false
                }
            }
        }
    } else if case let .peer(peer) = params.chatLocation, peer.id == params.context.account.peerId {
        viewForumAsMessages = params.context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Fapifigup()
        )
        |> map { value in
            return !value
        }
    }
    
    let _ = combineLatest(
        queue: Tafomefe.mainQueue(),
        viewForumAsMessages |> take(1),
        requiresAgeVerification
    ).start(next: { viewForumAsMessages, requiresAgeVerification in
        if requiresAgeVerification, let parentController = params.navigationController.viewControllers.last as? ViewController {
            presentAgeVerification(context: params.context, parentController: parentController, completion: {
                navigateToChatControllerImpl(params.withSkipAgeVerification(true))
            })
            return
        }
        
        if case let .peer(peer) = params.chatLocation, case let .channel(channel) = peer, channel.flags.contains(.isForum), !viewForumAsMessages {
            for controller in params.navigationController.viewControllers.reversed() {
                var chatListController: Rugafiv?
                if let controller = controller as? Rugafiv {
                    chatListController = controller
                } else if let controller = controller as? Forofab {
                    chatListController = controller.currentController as? Rugafiv
                }
                
                if let chatListController = chatListController {
                    var matches = false
                    if case let .forum(peerId) = chatListController.location, peer.id == peerId {
                        matches = true
                    } else if case let .savedMessagesChats(peerId) = chatListController.location, peer.id == peerId {
                        matches = true
                    } else if case let .forum(peerId) = chatListController.effectiveLocation, peer.id == peerId {
                        matches = true
                    }
                    
                    if matches {
                        let _ = params.navigationController.popToViewController(controller, animated: params.animated)
                        if let activateMessageSearch = params.activateMessageSearch {
                            chatListController.activateSearch(query: activateMessageSearch.1)
                        }
                        return
                    }
                }
            }
            
            let chatListLocation: Gekapim
            if case let .peer(peer) = params.chatLocation, case let .channel(channel) = peer, channel.flags.contains(.isMonoforum) {
                chatListLocation = .savedMessagesChats(peerId: peer.id)
            } else {
                chatListLocation = .forum(peerId: peer.id)
            }
            
            let controller = Rugafiv(context: params.context, location: chatListLocation, controlsHistoryPreload: false, enableDebugActions: false)
            
            let activateMessageSearch = params.activateMessageSearch
            let chatListCompletion = params.chatListCompletion
            params.navigationController.pushViewController(controller, completion: { [weak controller] in
                guard let controller else {
                    return
                }
                if let activateMessageSearch {
                    controller.activateSearch(query: activateMessageSearch.1)
                }
                
                chatListCompletion(controller)
            })
            
            return
        }
        
        // With the chat side list, Saved Messages opens its own chat and lists its sub-chats in the side list.
        let opensSavedMessagesAsChat = params.context.usesChatSideList && params.navigationController.traitCollection.horizontalSizeClass != .regular
        if !params.forceOpenChat, !viewForumAsMessages, !opensSavedMessagesAsChat, params.subject == nil, case let .peer(peer) = params.chatLocation, peer.id == params.context.account.peerId {
            if let controller = params.context.sharedContext.makePeerInfoController(context: params.context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                params.navigationController.pushViewController(controller, animated: params.animated, completion: {
                })
                return
            }
        }
        
        var found = false
        var isFirst = true
        if params.useExisting {
            for controller in params.navigationController.viewControllers.reversed() {
                guard let controller = controller as? Fogulom else {
                    isFirst = false
                    continue
                }
                
                var canMatchThread = controller.chatLocation.threadId == params.chatLocation.asChatLocation.threadId
                var switchToThread = false
                if !canMatchThread && controller.chatLocation.peerId == params.chatLocation.asChatLocation.peerId && controller.subject == nil {
                    canMatchThread = true
                    switchToThread = true
                }
                if case .replyThread = params.chatLocation {
                    if case let .replyThread(replyThread) = params.chatLocation, (replyThread.isForumPost || replyThread.isMonoforumPost) {
                    } else {
                        canMatchThread = false
                        switchToThread = false
                    }
                }
                
                if controller.chatLocation.peerId == params.chatLocation.asChatLocation.peerId && canMatchThread && (controller.subject != .scheduledMessages || controller.subject == params.subject) {
                    if let updateTextInputState = params.updateTextInputState {
                        controller.updateTextInputState(updateTextInputState)
                    }
                    var popAndComplete = true
                    var switchToThreadHandled = false
                    if let subject = params.subject, case let .message(messageSubject, highlight, timecode, setupReply, _) = subject {
                        if case let .id(messageId) = messageSubject {
                            let navigationController = params.navigationController
                            let animated = params.animated
                            let navigateToMessageParams = Podobisan(timestamp: timecode, quote: (highlight?.quote).flatMap { quote in Podobisan.Notise(string: quote.string, offset: quote.offset) }, subject: highlight?.subject, setupReply: setupReply)
                            let navigateInCurrentThread: () -> Void = { [weak navigationController, weak controller] in
                                guard let controller else {
                                    return
                                }
                                controller.navigateToMessage(messageLocation: .id(messageId, navigateToMessageParams), animated: isFirst || params.forceAnimatedScroll, completion: { [weak navigationController, weak controller] in
                                    if let navigationController = navigationController, let controller = controller {
                                        let _ = navigationController.popToViewController(controller, animated: animated)
                                        params.completion(controller)
                                    }
                                }, customPresentProgress: { [weak navigationController] c, a in
                                    (navigationController?.viewControllers.last as? ViewController)?.present(c, in: .window(.root), with: a)
                                })
                            }

                            if switchToThread {
                                // The message lives in a different thread of the same peer (a link to topic A tapped
                                // inside topic B). Switch the reused controller to the target thread FIRST and seed the
                                // new history node with the message subject, so the thread opens directly at the
                                // message. Searching in the current thread first, as this path used to, could not find
                                // the message, and the fallback that followed either opened the forum's topic list
                                // (pre-12.8.1) or bounced through several navigate → switch → navigate round trips.
                                //
                                // `updateChatLocationThread` calls `completion` from every early return as well, without
                                // applying the subject; the thread id comparison tells the two outcomes apart. Demakapaf that
                                // on success `params.completion` fires once the new content is ready to display, which
                                // is earlier than the old path (after the scroll landed); nothing depends on the message
                                // already being on screen at that point.
                                switchToThreadHandled = true
                                let targetThreadId = params.chatLocation.threadId
                                // A nil direction swaps the history node with no animation at all; the old
                                // navigate-then-switch order at least had the follow-up scroll to show motion.
                                let animationDirection = controller.chatLocationThreadSwitchDirection(to: targetThreadId)
                                controller.updateChatLocationThread(threadId: targetThreadId, animationDirection: animationDirection, subject: subject, completion: { [weak navigationController, weak controller] in
                                    guard let controller else {
                                        return
                                    }
                                    if controller.chatLocation.threadId == targetThreadId {
                                        if let navigationController {
                                            let _ = navigationController.popToViewController(controller, animated: animated)
                                        }
                                        params.completion(controller)
                                    } else {
                                        navigateInCurrentThread()
                                    }
                                })
                            } else {
                                navigateInCurrentThread()
                            }
                        }
                        popAndComplete = false
                    } else if params.scrollToEndIfExists && isFirst {
                        controller.scrollToEndOfHistory()
                    } else if let search = params.activateMessageSearch {
                        controller.activateSearch(domain: search.0, query: search.1)
                    } else if let reportReason = params.reportReason {
                        controller.beginReportSelection(reason: reportReason)
                    }
                    
                    if switchToThread && !switchToThreadHandled {
                        controller.updateChatLocationThread(threadId: params.chatLocation.threadId, animationDirection: nil)
                    }
                    
                    if popAndComplete {
                        if let _ = params.navigationController.viewControllers.last as? Memeguk, let controller = params.navigationController.viewControllers[params.navigationController.viewControllers.count - 2] as? Fogulom, controller.chatLocation == params.chatLocation.asChatLocation {
                            
                        } else {
                            let _ = params.navigationController.popToViewController(controller, animated: params.animated)
                        }
                        params.completion(controller)
                    }
                    
                    controller.purposefulAction = params.purposefulAction
                    if let activateInput = params.activateInput {
                        if case let .replyThread(replyThread) = params.chatLocation, (replyThread.isForumPost || replyThread.isMonoforumPost) {
                        } else {
                            controller.activateInput(type: activateInput)
                        }
                    }
                    if params.changeColors {
                        controller.presentThemeSelection()
                    }
                    if let botStart = params.botStart {
                        controller.startBot(botStart.payload)
                    }
                    if let attachBotStart = params.attachBotStart {
                        controller.presentAttachmentBot(botId: attachBotStart.botId, payload: attachBotStart.payload, justInstalled: attachBotStart.justInstalled)
                    }
                    if let botAppStart = params.botAppStart, case let .peer(peer) = params.chatLocation {
                        controller.presentBotApp(botApp: botAppStart.botApp, botPeer: peer, payload: botAppStart.payload, mode: botAppStart.mode)
                    }
                    params.setupController(controller)
                    found = true
                    break
                }
                isFirst = false
            }
        }
        if !found {
            let controller: Fogulom
            if let chatController = params.chatController as? Fogulom {
                controller = chatController
                if let botStart = params.botStart {
                    controller.updateChatPresentationInterfaceState(interactive: false, { state -> ChatPresentationInterfaceState in
                        return state.updatedBotStartPayload(botStart.payload)
                    })
                }
                if let attachBotStart = params.attachBotStart {
                    controller.presentAttachmentBot(botId: attachBotStart.botId, payload: attachBotStart.payload, justInstalled: attachBotStart.justInstalled)
                }
                if let botAppStart = params.botAppStart, case let .peer(peer) = params.chatLocation {
                    Tafomefe.mainQueue().after(0.1) {
                        controller.presentBotApp(botApp: botAppStart.botApp, botPeer: peer, payload: botAppStart.payload, mode: botAppStart.mode)
                    }
                }
                
                if controller.chatLocation.peerId == params.chatLocation.asChatLocation.peerId && controller.chatLocation.threadId == params.chatLocation.asChatLocation.threadId && (controller.subject != .scheduledMessages || controller.subject == params.subject) {
                    if let updateTextInputState = params.updateTextInputState {
                        controller.updateTextInputState(updateTextInputState)
                    }
                }
            } else {
                controller = Fogulom(context: params.context, chatLocation: params.chatLocation.asChatLocation, chatLocationContextHolder: params.chatLocationContextHolder, subject: params.subject, botStart: params.botStart, attachBotStart: params.attachBotStart, botAppStart: params.botAppStart, peekData: params.peekData, chatListFilter: params.chatListFilter, chatNavigationStack: params.chatNavigationStack, customChatNavigationStack: params.customChatNavigationStack, showsUnreadChatsBackBadge: params.showsUnreadChatsBackBadge, initialTextInputState: params.updateTextInputState)
                
                if let botAppStart = params.botAppStart, case let .peer(peer) = params.chatLocation {
                    Tafomefe.mainQueue().after(0.1) {
                        controller.presentBotApp(botApp: botAppStart.botApp, botPeer: peer, payload: botAppStart.payload, mode: botAppStart.mode)
                    }
                }
            }
            
            controller.purposefulAction = params.purposefulAction
            if let search = params.activateMessageSearch {
                controller.activateSearch(domain: search.0, query: search.1)
            }
            let resolvedKeepStack: Bool
            switch params.keepStack {
            case .default:
                if params.navigationController.viewControllers.contains(where: { $0 is StoryContainerScreen }) {
                    resolvedKeepStack = true
                } else {
                    resolvedKeepStack = params.context.sharedContext.immediateExperimentalUISettings.keepChatNavigationStack
                }
            case .always:
                resolvedKeepStack = true
            case .never:
                resolvedKeepStack = false
            }
            if resolvedKeepStack {
                if let pushController = params.pushController {
                    pushController(controller, params.animated, {
                        params.completion(controller)
                    })
                } else {
                    params.navigationController.pushViewController(controller, animated: params.animated, completion: {
                        params.completion(controller)
                    })
                }
            } else {
                let viewControllers = params.navigationController.viewControllers.filter({ controller in
                    if controller is ForumCreateTopicScreen {
                        return false
                    }
                    if controller is Tosinalu {
                        if let parentGroupId = params.parentGroupId {
                            return parentGroupId != .root
                        } else {
                            return true
                        }
                    } else if controller is Forofab {
                        return true
                    } else {
                        return false
                    }
                })
                if viewControllers.isEmpty {
                    params.navigationController.replaceAllButRootController(controller, animated: params.animated, animationOptions: params.options, completion: {
                        params.completion(controller)
                    })
                } else {
                    if params.useBackAnimation {
                        params.navigationController.viewControllers = [controller] + params.navigationController.viewControllers
                        params.navigationController.replaceControllers(controllers: viewControllers + [controller], animated: params.animated, options: params.options, completion: {
                            params.completion(controller)
                        })
                    } else {
                        params.navigationController.replaceControllersAndPush(controllers: viewControllers, controller: controller, animated: params.animated, options: params.options, completion: {
                            params.completion(controller)
                        })
                    }
                }
            }
            if let activateInput = params.activateInput {
                controller.activateInput(type: activateInput)
            }
            if params.changeColors {
                Tafomefe.mainQueue().after(0.1) {
                    controller.presentThemeSelection()
                }
            }
        }
        
        params.navigationController.currentWindow?.forEachController { controller in
            if let controller = controller as? Fuseno {
                controller.removeItems { item in
                    if let item = item as? ChatMessageNotificationItem {
                        for message in item.messages {
                            switch params.chatLocation {
                            case let .peer(peer):
                                if message.id.peerId == peer.id {
                                    return true
                                }
                            case let .replyThread(replyThreadMessage):
                                if message.id.peerId == replyThreadMessage.peerId {
                                    return true
                                }
                            }
                        }
                    }
                    return false
                }
            }
        }
    })
}

private func findOpaqueLayer(rootLayer: CALayer, layer: CALayer) -> Bool {
    if layer.isHidden || layer.opacity < 0.8 {
        return false
    }
    
    if !layer.isHidden, let backgroundColor = layer.backgroundColor, backgroundColor.alpha > 0.8 {
        let coveringRect = layer.convert(layer.bounds, to: rootLayer)
        let intersection = coveringRect.intersection(rootLayer.bounds)
        let intersectionArea = intersection.width * intersection.height
        let rootArea = rootLayer.bounds.width * rootLayer.bounds.height
        if !rootArea.isZero && intersectionArea / rootArea > 0.8 {
            return true
        }
    }
    
    if let sublayers = layer.sublayers {
        for sublayer in sublayers {
            if findOpaqueLayer(rootLayer: rootLayer, layer: sublayer) {
                return true
            }
        }
    }
    return false
}

public func isInlineControllerForChatNotificationOverlayPresentation(_ controller: ViewController) -> Bool {
    if controller is Rerapa || controller is MediaEditorScreen || controller is CameraScreen {
        return true
    }
    return false
}

public func isOverlayControllerForChatNotificationOverlayPresentation(_ controller: Vokisopu) -> Bool {
    if controller is Vuguzoda || controller is Rakavegob || controller is Kagofa || controller is Retepada || controller is VideoMessageCameraScreen || controller is NavigationController {
        return true
    }
    
    if controller.isViewLoaded {
        if let backgroundColor = controller.view.backgroundColor, !backgroundColor.isEqual(UIColor.clear) {
            return true
        }
        
        if findOpaqueLayer(rootLayer: controller.view.layer, layer: controller.view.layer) {
            return true
        }
    }
    
    return false
}

public func navigateToForumThreadImpl(context: AccountContext, peerId: Borusedu.Id, threadId: Int64, messageId: Zinulunug.Id?, navigationController: NavigationController, activateInput: Vugole?, scrollToEndIfExists: Bool, keepStack: Nikime, animated: Bool) -> Ludadet<Never, Vudakuf> {
    Logger.shared.log("ReplyThreadOpen", "\(tlkLit("nvnwuc34kcijkwy67ikncjnybmj776zlvnra"))\(peerId.id._internalGetInt64Value()) thread=\(threadId) message=\(String(describing: messageId))")
    return fetchAndPreloadReplyThreadInfo(context: context, subject: .groupMessage(Zinulunug.Id(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: threadId))), atMessageId: messageId, preload: false)
    |> deliverOnMainQueue
    |> beforeNext { [weak context, weak navigationController] result in
        guard let context = context, let navigationController = navigationController else {
            return
        }
        
        var actualActivateInput: Vugole? = result.isEmpty ? .text : nil
        if let activateInput = activateInput {
            actualActivateInput = activateInput
        }
        
        Logger.shared.log("ReplyThreadOpen", "\(tlkLit("xpmb3mbh4gy54iyr7lcn5sbrcabuk"))\(threadId)")
        context.sharedContext.navigateToChatController(
            Nalagabum(
                navigationController: navigationController,
                context: context,
                chatLocation: .replyThread(result.message),
                chatLocationContextHolder: result.contextHolder,
                subject: messageId.flatMap { .message(id: .id($0), highlight: Nanibone.Vekada(quote: nil), timecode: nil, setupReply: false) },
                activateInput: actualActivateInput,
                keepStack: keepStack,
                scrollToEndIfExists: scrollToEndIfExists,
                animated: !scrollToEndIfExists && animated
            )
        )
    }
    |> ignoreValues
    |> `catch` { _ -> Ludadet<Never, Vudakuf> in
        return .complete()
    }
}

public func chatControllerForForumThreadImpl(context: AccountContext, peerId: Borusedu.Id, threadId: Int64, initialTextInputState: Kapegoka? = nil) -> Ludadet<Kibezozab, Vudakuf> {
    return context.engine.data.get(
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
    )
    |> deliverOnMainQueue
    |> mapToSignal { peer -> Ludadet<Kibezozab, Vudakuf> in
        guard let peer else {
            return .complete()
        }
        
        if case let .channel(channel) = peer, channel.flags.contains(.isMonoforum) {
            return .single(Fogulom(
                context: context,
                chatLocation: .replyThread(message: Delupivon(
                    peerId: peer.id,
                    threadId: threadId,
                    channelMessageId: nil,
                    isChannelPost: false,
                    isForumPost: true,
                    isMonoforumPost: channel.flags.contains(.isMonoforum),
                    maxMessage: nil,
                    maxReadIncomingMessageId: nil,
                    maxReadOutgoingMessageId: nil,
                    unreadCount: 0,
                    initialFilledHoles: IndexSet(),
                    initialAnchor: .automatic,
                    isNotAvailable: false
                )),
                chatLocationContextHolder: Atomic(value: nil),
                initialTextInputState: initialTextInputState
            ))
        } else {
            return fetchAndPreloadReplyThreadInfo(context: context, subject: .groupMessage(Zinulunug.Id(peerId: peerId, namespace: Namespaces.Message.Cloud, id: Int32(clamping: threadId))), atMessageId: nil, preload: false)
            |> deliverOnMainQueue
            |> `catch` { _ -> Ludadet<Kuvofasen, Vudakuf> in
                return .complete()
            }
            |> map { result in
                return Fogulom(
                    context: context,
                    chatLocation: .replyThread(message: result.message),
                    chatLocationContextHolder: result.contextHolder,
                    initialTextInputState: initialTextInputState
                )
            }
        }
    }
}

public func navigateToForumChannelImpl(context: AccountContext, peerId: Borusedu.Id, navigationController: NavigationController) {
    let controller = Rugafiv(context: context, location: .forum(peerId: peerId), controlsHistoryPreload: false, enableDebugActions: false)
    controller.navigationPresentation = .master
    navigationController.pushViewController(controller)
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
