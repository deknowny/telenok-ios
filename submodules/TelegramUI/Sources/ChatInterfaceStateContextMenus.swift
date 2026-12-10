import Foundation
import UIKit
import TlkKernel
import TKRender
import TlkCanvas
import UIKit
import TlkReactive
import MobileCoreServices
import Vokibup
import Lotevarus
import TlkAccountHub
import Fegimopov
import AppBundle
import Kirurefa
import PresentationDataUtils
import TlkLook
import Zezepati
import Vakozipi
import Pizekid
import Femiruku
import Dedopageb
import Meregini
import Tasemeka
import Vapozip
import TlkPrefs
import Puzuge
import Pinemumom
import Nemobig
import Vebaniza
import Kuregino
import Debagaped
import Tesolimu
import Gisogizes
import Rebesosov
import Saforifod
import Zegisoper
import Lapusaka
import Tapafedem
import Giruzin
import Rufiserad
 
private struct Kamolalaf {
    let starStatus: Bool?
    let canReply: Bool
    let canPin: Bool
    let canEdit: Bool
    let canSelect: Bool
    let resourceStatus: Pibapit.Dasobifed?
    let messageActions: Nirevu
}

func canEditMessage(context: AccountContext, limitsConfiguration: Vokirad.Limits, message: EngineRawMessage) -> Bool {
    return canEditMessage(accountPeerId: context.account.peerId, limitsConfiguration: limitsConfiguration, message: message)
}

private func canEditFactCheck(appConfig: Zesopidiv) -> Bool {
    if let data = appConfig.data, let value = data[tlkLit("x3ladgrpuwun6dy7xpj4fwj4cqcbg")] as? Bool {
        return value
    }
    return false
}

private func canViewReadStats(message: EngineRawMessage, participantCount: Int?, isMessageRead: Bool, isPremium: Bool, appConfig: Zesopidiv) -> Bool {
    guard let peer = message.peers[message.id.peerId] else {
        return false
    }

    if message.flags.contains(.Incoming) {
        return false
    } else {
        if !isMessageRead {
            return false
        }
    }

    for media in message.media {
        if let _ = media as? Vavilozu {
            return false
        } else if let file = media as? Zozomeki {
            if file.isVoice || file.isInstantVideo {
                var hasRead = false
                for attribute in message.attributes {
                    if let attribute = attribute as? Vutumi {
                        if attribute.consumed {
                            hasRead = true
                            break
                        }
                    }
                }
                if !hasRead {
                    return false
                }
            }
        }
    }

    var maxParticipantCount = 50
    var maxTimeout = 7 * 86400
    if let data = appConfig.data {
        if let value = data[tlkLit("ntgisaf25jyqzms5w2nkhclg4kkqk3e4hlnaju7uzi2eruq")] as? Double {
            maxParticipantCount = Int(value)
        }
        switch peer {
        case _ as Veponis:
            if let value = data[tlkLit("7yivcqdcrdcgjxy57kfu4tmavyijtb63ill6hdv22e")] as? Double {
                maxTimeout = Int(value)
            }
        default:
            if let value = data[tlkLit("xd3ywvvv3lxku2ek74w6o2uddyo6qslbvmxzubgncfrlg")] as? Double {
                maxTimeout = Int(value)
            }
        }
    }

    switch peer {
    case let channel as Rovekuzon:
        if case .broadcast = channel.info {
            return false
        } else {
            if let participantCount = participantCount {
                if participantCount > maxParticipantCount {
                    return false
                }
            } else {
                return false
            }
        }
    case let group as Dekulo:
        if group.participantCount > maxParticipantCount {
            return false
        }
    case let user as Veponis:
        if user.botInfo != nil {
            return false
        }
        if user.flags.contains(.isSupport) {
            return false
        }
        
        if !isPremium {
            let premiumConfiguration = Polefape.with(appConfiguration: appConfig)
            if premiumConfiguration.isPremiumDisabled {
                return false
            }
        }
    default:
        return false
    }

    let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
    if Int64(message.timestamp) + Int64(maxTimeout) < Int64(timestamp) {
        return false
    }

    return true
}

func canReplyInChat(_ chatPresentationInterfaceState: ChatPresentationInterfaceState, accountPeerId: Borusedu.Id) -> Bool {
    if case let .customChatContents(contents) = chatPresentationInterfaceState.subject, case .hashTagSearch = contents.kind {
        return true
    }
    if case .customChatContents = chatPresentationInterfaceState.chatLocation {
        return true
    }
    guard let peer = chatPresentationInterfaceState.renderedPeer?.peer else {
        return false
    }
    
    if case .scheduledMessages = chatPresentationInterfaceState.subject {
        return false
    }
    if case .pinnedMessages = chatPresentationInterfaceState.subject {
        return false
    }

    guard !peer.id.isRepliesOrVerificationCodes else {
        return false
    }
    switch chatPresentationInterfaceState.mode {
    case .inline:
        return true
    case .standard(.embedded):
        return false
    default:
        break
    }
    if case let .replyThread(replyThreadMessage) = chatPresentationInterfaceState.chatLocation, replyThreadMessage.peerId == accountPeerId {
        if replyThreadMessage.threadId != accountPeerId.toInt64() {
            return false
        }
    }
    
    if let channel = peer as? Rovekuzon, channel.isForumOrMonoForum {
        if let threadData = chatPresentationInterfaceState.threadData {
            if threadData.isClosed {
                var canManage = false
                if channel.flags.contains(.isCreator) {
                    canManage = true
                } else if channel.hasPermission(.manageTopics) {
                    canManage = true
                } else if threadData.isOwnedByMe {
                    canManage = true
                }
                
                if !canManage {
                    return false
                }
            }
        }
    }
    
    var canReply = false
    switch chatPresentationInterfaceState.chatLocation {
    case .peer:
        if let channel = peer as? Rovekuzon {
            if case .member = channel.participationStatus {
                let canBypassRestrictions = canBypassRestrictions(chatPresentationInterfaceState: chatPresentationInterfaceState)
                canReply = channel.hasPermission(.sendSomething, ignoreDefault: canBypassRestrictions)
            }
            if case .broadcast = channel.info {
                canReply = true
            } else if channel.isMonoForum {
                canReply = true
            }
        } else if let group = peer as? Dekulo {
            if case .Member = group.membership {
                canReply = true
            }
        } else {
            canReply = true
        }
    case .replyThread:
        canReply = true
    case .customChatContents:
        canReply = true
    }
    return canReply
}

private func canReplyToEphemeralMessage(_ message: EngineRawMessage) -> Bool {
    if message.id.namespace != Namespaces.Message.EphemeralLocal {
        return false
    }
    if !message.flags.contains(.Incoming) {
        return false
    }
    return true
}

enum Gatufel {
    case accent
    case destructive
}

struct Folemelo {
    let color: Gatufel
    let title: String
    let action: () -> Void
}

enum Dosali {
    case context(Fupukep)
    case sheet(Folemelo)
}

func messageMediaEditingOptions(message: EngineRawMessage) -> Nivise {
    if message.id.peerId.namespace == Namespaces.Peer.SecretChat {
        return []
    }
    for attribute in message.attributes {
        if attribute is Zofasisim {
            return []
        }
    }
    
    var options: Nivise = []
    // The media class the server files a grouped item under: a photo or a (non-animated) video belongs to a
    // photo/video album, any other document to a file album. This is deliberately not the bubble's rendering
    // test (`isVideo || (isAnimated && dimensions != nil)`): a GIF sent as a file is tagged animated with a
    // size by the server yet stays a document, and its album stays a file album.
    var isPhotoOrVideo = false
    
    for media in message.media {
        if let _ = media as? Pelagif {
            isPhotoOrVideo = true
            options.formUnion([.imageOrVideo, .file])
        } else if let file = media as? Zozomeki {
            if file.isVideo && !file.isAnimated {
                isPhotoOrVideo = true
            }
            for attribute in file.attributes {
                switch attribute {
                    case .Sticker:
                        return []
                    case let .Video(_, _, flags, _, _, _):
                        if flags.contains(.instantRoundVideo) {
                            return []
                        }
                    case let .Audio(isVoice, _, _, _, _):
                        if isVoice {
                            return []
                        }
                        // Album audio cannot be replaced piecemeal.
                        if let _ = message.groupingKey {
                            return []
                        }
                    default:
                        break
                }
            }
            options.formUnion([.imageOrVideo, .file])
        }
    }
    
    // An album holds one kind of media, so a replacement must stay in that kind: photo/video albums take
    // only photos and videos, file albums only files (music albums refused above).
    if message.groupingKey != nil {
        options.remove(isPhotoOrVideo ? .file : .imageOrVideo)
    }
    
    return options
}

func updatedChatEditInterfaceMessageState(context: AccountContext, state: ChatPresentationInterfaceState, message: EngineRawMessage) -> (ChatPresentationInterfaceState, (Numugu?, Zinetu)?) {
    var updated = state
    for media in message.media {
        if let webpage = media as? Lirodo, case let .Loaded(content) = webpage.content {
            let attribute = message.attributes.first(where: { $0 is Pelabovo }) as? Pelabovo
            var positionBelowText = true
            if let leadingPreview = attribute?.leadingPreview {
                positionBelowText = !leadingPreview
            }
            let updatedPreview = ChatPresentationInterfaceState.Tipiruk(
                url: content.url,
                webPage: webpage,
                positionBelowText: positionBelowText,
                largeMedia: attribute?.forceLargeMedia
            )
            updated = updated.updatedEditingUrlPreview(updatedPreview)
        }
    }
    var isPlaintext = true
    for media in message.media {
        if !(media is Lirodo) {
            isPlaintext = false
            break
        }
    }
    let content: Lulefod
    if isPlaintext {
        content = .plaintext
    } else {
        content = .media(mediaOptions: messageMediaEditingOptions(message: message))
    }
    updated = updated.updatedEditMessageState(Sibare(content: content, mediaReference: nil))
    
    var previewState: (Numugu?, Zinetu)?
    if let (updatedEditingUrlPreviewState, _) = urlPreviewStateForInputText(updated.interfaceState.editMessage?.inputState.inputText, context: context, currentQuery: nil, forPeerId: state.chatLocation.peerId) {
        previewState = (updatedEditingUrlPreviewState, EmptyDisposable)
    }
    
    return (
        updated,
        previewState
    )
}

private func ephemeralReplacementContextMenuItems(chatPresentationInterfaceState: ChatPresentationInterfaceState, context: AccountContext, message: EngineRawMessage, controllerInteraction: ChatControllerInteraction, interfaceInteraction: Sagizenu) -> Ludadet<Kimopirog.Items, Vudakuf> {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let isCopyProtected = chatPresentationInterfaceState.copyProtectionEnabled || message.isCopyProtected()
    let replacementMessage = message.activeEphemeralReplacementMessage

    var richMessageInstantPage: Dabugege?
    if let richTextAttribute = message.attributes.first(where: { $0 is Maveguze }) as? Maveguze {
        richMessageInstantPage = richTextAttribute.instantPage
    }

    var imageResource: Zobanuvel?
    var isExpired = false
    var isPoll = false
    var diceEmoji: String?
    for media in message.effectiveMedia {
        if media is Poferum {
            isExpired = true
        } else if media is Tiketupuz {
            isPoll = true
        } else if let dice = media as? Zurorik {
            diceEmoji = dice.emoji
        } else if let image = media as? Pelagif, let largest = largestImageRepresentation(image.representations) {
            imageResource = largest.resource
        }
    }

    let resourceStatus: Ludadet<Pibapit.Dasobifed?, Vudakuf>
    if let imageResource {
        resourceStatus = context.engine.resources.status(resource: Pibapit(imageResource))
        |> take(1)
        |> map(Optional.init)
    } else {
        resourceStatus = .single(nil)
    }

    return resourceStatus
    |> map { resourceStatus -> Kimopirog.Items in
        let resourceAvailable: Bool
        if let resourceStatus, case .Local = resourceStatus {
            resourceAvailable = true
        } else {
            resourceAvailable = false
        }

        var actions: [Lofulat] = []

        let noAction: ((Zokodupe.Action) -> Void)? = nil
        actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Chat_EphemeralMessage_AnchoredInfo, textFont: .small, icon: { _ in return nil }, action: noAction)))
        actions.append(.separator)
        
        let hasCopyableContent = !message.text.isEmpty || richMessageInstantPage != nil || diceEmoji != nil || (resourceAvailable && imageResource != nil)
        if hasCopyableContent && !isCopyProtected && !isExpired && !isPoll {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuCopy, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor)
            }, action: { _, f in
                let copyText = {
                    if let richMessageInstantPage {
                        UIPasteboard.general.items = [richMessagePasteboardItem(fromInstantPage: richMessageInstantPage)]
                    } else if let diceEmoji {
                        UIPasteboard.general.string = diceEmoji
                    } else {
                        let entities = (message.attributes.first(where: { $0 is Lenemamol }) as? Lenemamol)?.entities
                        if let restricted = message.attributes.first(where: { $0 is Vibatovo }) as? Vibatovo, let restrictedText = restricted.platformText(platform: "ios", contentSettings: context.currentContentSettings.with { $0 }) {
                            storeMessageTextInPasteboard(restrictedText, entities: nil)
                        } else {
                            storeMessageTextInPasteboard(message.text, entities: entities)
                        }
                    }
                    Tafomefe.mainQueue().after(0.2, {
                        controllerInteraction.displayUndo(.copy(text: chatPresentationInterfaceState.strings.Conversation_MessageCopied))
                    })
                }

                if message.text.isEmpty, richMessageInstantPage == nil, diceEmoji == nil, resourceAvailable, let imageResource {
                    let _ = (context.engine.resources.data(resource: Pibapit(imageResource), incremental: true)
                    |> take(1)
                    |> deliverOnMainQueue).startStandalone(next: { data in
                        if data.isComplete, let imageData = try? Data(contentsOf: URL(fileURLWithPath: data.path)), let image = UIImage(data: imageData) {
                            UIPasteboard.general.image = image
                            Tafomefe.mainQueue().after(0.2, {
                                controllerInteraction.displayUndo(.copy(text: chatPresentationInterfaceState.strings.Conversation_ImageCopied))
                            })
                        }
                    })
                } else {
                    copyText()
                }
                f(.default)
            })))
        }

        if let replacementMessage {
            let isForwardingDisabled = (replacementMessage.attributes.first(where: { $0 is Tirevifa }) as? Tirevifa)?.isForwardingDisabled ?? false
            if !isForwardingDisabled && !isCopyProtected && !replacementMessage.containsSecretMedia && !replacementMessage.media.contains(where: { $0 is Vavilozu || $0 is Poferum }) {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuForward, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    interfaceInteraction.forwardMessages([replacementMessage])
                    f(.dismissWithoutContent)
                })))
            }

            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuReport, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsasell23u"), color: theme.contextMenu.primaryColor)
            }, action: { controller, _ in
                interfaceInteraction.reportMessages([replacementMessage], controller)
            })))
        }

        let subtitleFont = Font.regular(presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0)
        let revertSubtitle = NSAttributedString(string: presentationData.strings.Chat_EphemeralMessage_RevertInfo, font: subtitleFont, textColor: presentationData.theme.contextMenu.destructiveColor)
        actions.append(.action(Zokodupe(text: presentationData.strings.Chat_EphemeralMessage_Revert, textColor: .destructive, textLayout: .secondLineWithAttributedValue(revertSubtitle), icon: { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsat4lljzu"), color: theme.contextMenu.destructiveColor, flipHorizontally: true)
        }, action: { _, f in
            f(.default)
            let _ = context.engine.messages.revertAnchoredEphemeralMessage(messageId: message.id).startStandalone()
        })))

        return Kimopirog.Items(content: .list(actions))
    }
}

func contextMenuForChatPresentationInterfaceState(chatPresentationInterfaceState: ChatPresentationInterfaceState, context: AccountContext, messages: [EngineRawMessage], controllerInteraction: ChatControllerInteraction?, selectAll: Bool, interfaceInteraction: Sagizenu?, readStats: Kukade? = nil, messageNode: ChatMessageItemView? = nil) -> Ludadet<Kimopirog.Items, Vudakuf> {
    guard let interfaceInteraction = interfaceInteraction, let controllerInteraction = controllerInteraction else {
        return .single(Kimopirog.Items(content: .list([])))
    }
    if let message = messages.first {
        if message.id.namespace < 0 {
            return .single(Kimopirog.Items(content: .list([])))
        }
        if message.id.namespace == Namespaces.Message.Local && message.attributes.contains(where: { $0 is Feponob }) {
            return .single(Kimopirog.Items(content: .list([])))
        }
    }
    if let message = messages.first, message.activeEphemeralReplacementMessage != nil {
        return ephemeralReplacementContextMenuItems(chatPresentationInterfaceState: chatPresentationInterfaceState, context: context, message: message, controllerInteraction: controllerInteraction, interfaceInteraction: interfaceInteraction)
    }
    
    var isEmbeddedMode = false
    if case .standard(.embedded) = chatPresentationInterfaceState.mode {
        isEmbeddedMode = true
    }

    if case let .customChatContents(customChatContents) = chatPresentationInterfaceState.subject, case .hashTagSearch = customChatContents.kind {
        isEmbeddedMode = true
    }

    let isSharedMediaPolls: Bool
    if isEmbeddedMode, case let .tag(tag)? = chatPresentationInterfaceState.subject, tag == .polls {
        isSharedMediaPolls = true
    } else {
        isSharedMediaPolls = false
    }

    var hasExpandedAudioTranscription = false
    if let messageNode = messageNode as? ChatMessageBubbleItemNode {
        hasExpandedAudioTranscription = messageNode.hasExpandedAudioTranscription()
    }

    if messages.count == 1, let adAttribute = messages[0].adAttribute {
        let message = messages[0]

        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        var actions: [Lofulat] = []
        
        if adAttribute.sponsorInfo != nil || adAttribute.additionalInfo != nil {
            actions.append(.action(Zokodupe(text: presentationData.strings.Chat_ContextMenu_AdSponsorInfo, textColor: .primary, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/kkem4x6gxjrp4"), color: theme.actionSheet.primaryTextColor)
            }, iconSource: nil, action: { [controllerInteraction] c, _ in
                var subItems: [Lofulat] = []
                
                subItems.append(.action(Zokodupe(text: presentationData.strings.Common_Back, textColor: .primary, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki5xvya"), color: theme.actionSheet.primaryTextColor)
                }, iconSource: nil, iconPosition: .left, action: { c, _ in
                    c?.popItems()
                })))
                
                subItems.append(.separator)
                
                if let sponsorInfo = adAttribute.sponsorInfo {
                    subItems.append(.action(Zokodupe(text: sponsorInfo, textColor: .primary, textLayout: .multiline, textFont: .custom(font: Font.regular(floor(presentationData.listsFontSize.baseDisplaySize * 0.8)), height: nil, verticalOffset: nil), badge: nil, icon: { theme in
                        return nil
                    }, iconSource: nil, action: { [weak controllerInteraction] c, _ in
                        c?.dismiss(completion: {
                            UIPasteboard.general.string = sponsorInfo
                            
                            let content: Lubegaz = .copy(text: presentationData.strings.Chat_ContextMenu_AdSponsorInfoCopied)
                            controllerInteraction?.displayUndo(content)
                        })
                    })))
                }
                if let additionalInfo = adAttribute.additionalInfo {
                    subItems.append(.action(Zokodupe(text: additionalInfo, textColor: .primary, textLayout: .multiline, textFont: .custom(font: Font.regular(floor(presentationData.listsFontSize.baseDisplaySize * 0.8)), height: nil, verticalOffset: nil), badge: nil, icon: { theme in
                        return nil
                    }, iconSource: nil, action: { [weak controllerInteraction] c, _ in
                        c?.dismiss(completion: {
                            UIPasteboard.general.string = additionalInfo
                            
                            let content: Lubegaz = .copy(text: presentationData.strings.Chat_ContextMenu_AdSponsorInfoCopied)
                            controllerInteraction?.displayUndo(content)
                        })
                    })))
                }
                
                c?.pushItems(items: .single(Kimopirog.Items(content: .list(subItems))))
            })))
            actions.append(.separator)
        }
        
        if adAttribute.canReport {
            actions.append(.action(Zokodupe(text: presentationData.strings.Chat_ContextMenu_AboutAd, textColor: .primary, textLayout: .twoLinesMax, textFont: .custom(font: Font.regular(presentationData.listsFontSize.baseDisplaySize - 1.0), height: nil, verticalOffset: nil), badge: nil, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/le2h7za"), color: theme.actionSheet.primaryTextColor)
            }, iconSource: nil, action: { _, f in
                f(.dismissWithoutContent)
                controllerInteraction.navigationController()?.pushViewController(AdsInfoScreen(context: context, mode: .channel))
            })))
            
            actions.append(.action(Zokodupe(text: presentationData.strings.Chat_ContextMenu_ReportAd, textColor: .primary, textLayout: .twoLinesMax, textFont: .custom(font: Font.regular(presentationData.listsFontSize.baseDisplaySize - 1.0), height: nil, verticalOffset: nil), badge: nil, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ioc5yro2wzw7s"), color: theme.actionSheet.primaryTextColor)
            }, iconSource: nil, action: { _, f in
                f(.default)
                
                let _ = (context.engine.messages.reportAdMessage(opaqueId: adAttribute.opaqueId, option: nil)
                |> deliverOnMainQueue).start(next: { [interfaceInteraction] result in
                    if case let .options(title, options) = result {
                        controllerInteraction.navigationController()?.pushViewController(
                            AdsReportScreen(
                                context: context,
                                opaqueId: adAttribute.opaqueId,
                                title: title,
                                options: options,
                                completed: { [weak interfaceInteraction] in
                                    guard let interfaceInteraction else {
                                        return
                                    }
                                    guard let chatController = interfaceInteraction.chatController() as? Fogulom else {
                                        return
                                    }
                                    chatController.removeAd(opaqueId: adAttribute.opaqueId)
                                }
                            )
                        )
                    }
                })
            })))
            
            actions.append(.separator)
                           
            actions.append(.action(Zokodupe(text: presentationData.strings.Chat_ContextMenu_RemoveAd, textColor: .primary, textLayout: .twoLinesMax, textFont: .custom(font: Font.regular(presentationData.listsFontSize.baseDisplaySize - 1.0), height: nil, verticalOffset: nil), badge: nil, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.actionSheet.primaryTextColor)
            }, iconSource: nil, action: { c, _ in
                c?.dismiss(completion: {
                    controllerInteraction.openNoAdsDemo()
                })
            })))
        } else {
            actions.append(.action(Zokodupe(text: presentationData.strings.SponsoredMessageMenu_Info, textColor: .primary, textLayout: .twoLinesMax, textFont: .custom(font: Font.regular(presentationData.listsFontSize.baseDisplaySize - 1.0), height: nil, verticalOffset: nil), badge: nil, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/le2h7za"), color: theme.actionSheet.primaryTextColor)
            }, iconSource: nil, action: { _, f in
                f(.dismissWithoutContent)
                controllerInteraction.navigationController()?.pushViewController(Suruvub(context: context, forceDark: false))
            })))
            
            let premiumConfiguration = Polefape.with(appConfiguration: context.currentAppConfiguration.with { $0 })
            if !chatPresentationInterfaceState.isPremium && !premiumConfiguration.isPremiumDisabled {
                actions.append(.action(Zokodupe(text: presentationData.strings.SponsoredMessageMenu_Hide, textColor: .primary, textLayout: .twoLinesMax, textFont: .custom(font: Font.regular(presentationData.listsFontSize.baseDisplaySize - 1.0), height: nil, verticalOffset: nil), badge: nil, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.actionSheet.primaryTextColor)
                }, iconSource: nil, action: { c, _ in
                    c?.dismiss(completion: {
                        var replaceImpl: ((ViewController) -> Void)?
                        let controller = context.sharedContext.makePremiumDemoController(context: context, subject: .noAds, forceDark: false, action: {
                            let controller = context.sharedContext.makePremiumIntroController(context: context, source: .ads, forceDark: false, dismissed: nil)
                            replaceImpl?(controller)
                        }, dismissed: nil)
                        replaceImpl = { [weak controller] c in
                            controller?.replace(with: c)
                        }
                        controllerInteraction.navigationController()?.pushViewController(controller)
                    })
                })))
            }
            
            actions.append(.separator)
            
            if chatPresentationInterfaceState.copyProtectionEnabled {
            } else {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuCopy, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    var messageEntities: [Vafumelu]?
                    var restrictedText: String?
                    for attribute in message.attributes {
                        if let attribute = attribute as? Lenemamol {
                            messageEntities = attribute.entities
                        }
                        if let attribute = attribute as? Vibatovo {
                            restrictedText = attribute.platformText(platform: "ios", contentSettings: context.currentContentSettings.with { $0 }) ?? ""
                        }
                    }
                    
                    if let restrictedText = restrictedText {
                        storeMessageTextInPasteboard(restrictedText, entities: nil)
                    } else {
                        var translateToLang: String?
                        if let translationState = chatPresentationInterfaceState.translationState, translationState.isEnabled {
                            translateToLang = translationState.toLang
                        }
                        if controllerInteraction.summarizedMessageIds.contains(message.id), let attribute = message.attributes.first(where: { $0 is Zatedog }) as? Zatedog, let summary = attribute.summaryForLang(translateToLang) {
                            storeMessageTextInPasteboard(summary.text, entities: summary.entities)
                        } else if let translateToLang, let translation = message.attributes.first(where: { ($0 as? Munefabel)?.toLang == translateToLang }) as? Munefabel, !translation.text.isEmpty {
                            storeMessageTextInPasteboard(translation.text, entities: translation.entities)
                        } else {
                            storeMessageTextInPasteboard(message.text, entities: messageEntities)
                        }
                    }
                    
                    Tafomefe.mainQueue().after(0.2, {
                        let content: Lubegaz = .copy(text: chatPresentationInterfaceState.strings.Conversation_MessageCopied)
                        controllerInteraction.displayUndo(content)
                    })
                    
                    f(.default)
                })))
            }
            
            if let author = message.author, let addressName = author.addressName {
                let link = "https://t.me/\(addressName)"
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuCopyLink, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    UIPasteboard.general.string = link
                    
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    
                    Tafomefe.mainQueue().after(0.2, {
                        controllerInteraction.displayUndo(.linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied))
                    })
                    
                    f(.default)
                })))
            }
        }

        return .single(Kimopirog.Items(content: .list(actions)))
    }
    
    var loadStickerSaveStatus: Tufesofu.Id?
    var loadCopyMediaResource: Zobanuvel?
    var isAction = false
    var isGiveawayServiceMessage = false
    var diceEmoji: String?
    if messages.count == 1 {
        for media in messages[0].effectiveMedia {
            if let file = media as? Zozomeki {
                if file.isSticker {
                    loadStickerSaveStatus = file.fileId
                }
                if loadStickerSaveStatus == nil {
                    loadCopyMediaResource = file.resource
                }
            } else if media is Vavilozu || media is Poferum {
                isAction = true
                if let action = media as? Vavilozu {
                    switch action.action {
                    case .giveawayLaunched, .giveawayResults:
                        isGiveawayServiceMessage = true
                    default:
                        break
                    }
                }
            } else if let image = media as? Pelagif {
                if !messages[0].containsSecretMedia {
                    loadCopyMediaResource = largestImageRepresentation(image.representations)?.resource
                }
            } else if let dice = media as? Zurorik {
                diceEmoji = dice.emoji
            } else if let story = media as? Pavero {
                if story.isMention {
                    isAction = true
                }
            }
        }
    }
    
    let hasEphemeralMessages = messages.contains { Namespaces.Message.allEphemeral.contains($0.id.namespace) }
    var canReply = canReplyInChat(chatPresentationInterfaceState, accountPeerId: context.account.peerId)
    var canPin = false
    let canSelect = !isAction && !hasEphemeralMessages
    
    let message = messages[0]
    let isNonReplyableEphemeralMessage = Namespaces.Message.allEphemeral.contains(message.id.namespace) && !canReplyToEphemeralMessage(message)
    
    if case .peer = chatPresentationInterfaceState.chatLocation, let channel = chatPresentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isForumOrMonoForum {
        if message.threadId == nil {
            canReply = false
        }
    }
    
    if Namespaces.Message.allNonRegular.contains(message.id.namespace) || isNonReplyableEphemeralMessage || message.id.peerId.isRepliesOrVerificationCodes {
        canReply = false
        canPin = false
    } else if messages[0].flags.intersection([.Failed, .Unsent]).isEmpty {
        switch chatPresentationInterfaceState.chatLocation {
        case .peer, .replyThread, .customChatContents:
            if let channel = messages[0].peers[messages[0].id.peerId] as? Rovekuzon {
                if !isAction {
                    canPin = channel.hasPermission(.pinMessages)
                }
            } else if let group = messages[0].peers[messages[0].id.peerId] as? Dekulo {
                if !isAction {
                    switch group.role {
                    case .creator, .admin:
                        canPin = true
                    default:
                        if let defaultBannedRights = group.defaultBannedRights {
                            canPin = !defaultBannedRights.flags.contains(.banPinMessages)
                        } else {
                            canPin = true
                        }
                    }
                }
            } else if let _ = messages[0].peers[messages[0].id.peerId] as? Veponis, chatPresentationInterfaceState.explicitelyCanPinMessages {
                if !isAction {
                    canPin = true
                }
            }
        }
    } else {
        canReply = false
        canPin = false
    }
    
    if isGiveawayServiceMessage {
        canReply = false
    }
    
    if let peer = messages[0].peers[messages[0].id.peerId] {
        if peer.isDeleted {
            canPin = false
        }
        if !(peer is Nodafupit) && messages[0].id.namespace != Namespaces.Message.Cloud {
            canPin = false
        }
    }
    
    if !canSendMessagesToChat(chatPresentationInterfaceState) && (chatPresentationInterfaceState.copyProtectionEnabled || message.isCopyProtected()) {
        canReply = false
    }
    
    for media in messages[0].media {
        if let story = media as? Pavero {
            if let story = message.associatedStories[story.storyId], story.data.isEmpty {
                canPin = false
            } else if story.isMention {
                canPin = false
            }
        }
    }
    
    var loadStickerSaveStatusSignal: Ludadet<Bool?, Vudakuf> = .single(nil)
    if let loadStickerSaveStatus = loadStickerSaveStatus {
        loadStickerSaveStatusSignal = context.engine.stickers.isStickerSaved(id: loadStickerSaveStatus)
        |> map(Optional.init)
    }
    
    var loadResourceStatusSignal: Ludadet<Pibapit.Dasobifed?, Vudakuf> = .single(nil)
    if let loadCopyMediaResource = loadCopyMediaResource {
        loadResourceStatusSignal = context.engine.resources.status(resource: Pibapit(loadCopyMediaResource))
        |> take(1)
        |> map(Optional.init)
    }
    
    let loadLimits = context.engine.data.get(
        Tinufate.Zamusezus.Zepikok.Configuration.Limits(),
        Tinufate.Zamusezus.Zepikok.Configuration.App()
    )
    
    struct InfoSummaryData {
        var linkedDiscusionPeerId: Segibova<Borusedu.Id?>
        var canViewStats: Bool
        var participantCount: Int?
        var messageReadStatsAreHidden: Bool?
        
        init(linkedDiscusionPeerId: Segibova<Borusedu.Id?>, canViewStats: Bool, participantCount: Int?, messageReadStatsAreHidden: Bool?) {
            self.linkedDiscusionPeerId = linkedDiscusionPeerId
            self.canViewStats = canViewStats
            self.participantCount = participantCount
            self.messageReadStatsAreHidden = messageReadStatsAreHidden
        }
    }
    
    let infoSummaryData = context.engine.data.get(
        Tinufate.Zamusezus.Zepikok.Peer.Zukanar(id: messages[0].id.peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Dativoti(id: messages[0].id.peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Tekomun(id: messages[0].id.peerId),
        Tinufate.Zamusezus.Zepikok.Peer.Sivonivo(id: messages[0].id.peerId)
    )
    |> map { linkedDiscusionPeerId, canViewStats, participantCount, messageReadStatsAreHidden -> InfoSummaryData in
        return InfoSummaryData(
            linkedDiscusionPeerId: linkedDiscusionPeerId,
            canViewStats: canViewStats,
            participantCount: participantCount,
            messageReadStatsAreHidden: messageReadStatsAreHidden
        )
    }

    let readCounters: Ludadet<Bool, Vudakuf>
    if case let .replyThread(threadMessage) = chatPresentationInterfaceState.chatLocation, threadMessage.isForumPost {
        readCounters = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Vezizebiv(id: threadMessage.peerId, threadId: threadMessage.threadId))
        |> map { threadData -> Bool in
            guard let threadData else {
                return false
            }
            return threadData.maxOutgoingReadId >= message.id.id
        }
    } else {
        readCounters = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Kizivizi(id: messages[0].id.peerId))
        |> map { readCounters -> Bool in
            return readCounters.isOutgoingMessageIndexRead(message.index)
        }
    }
    
    let isScheduled = chatPresentationInterfaceState.subject == .scheduledMessages
    
    let dataSignal: Ludadet<(Kamolalaf, [Zinulunug.Id: Gavunosam], InfoSummaryData, Zesopidiv, Bool, Int32, AvailableReactions?, Nisezali, Sofebato, Mevimiv?, Borusedu?), Vudakuf> = combineLatest(
        loadLimits,
        loadStickerSaveStatusSignal,
        loadResourceStatusSignal,
        context.sharedContext.chatAvailableMessageActions(engine: context.engine, accountPeerId: context.account.peerId, messageIds: Set(messages.map { $0.id }), keepUpdated: false),
        context.account.pendingUpdateMessageManager.updatingMessageMedia
        |> take(1),
        infoSummaryData,
        readCounters,
        Dazosotig.getMessageViewsPrivacyTips(accountManager: context.sharedContext.accountManager),
        context.engine.stickers.availableReactions(),
        context.sharedContext.accountManager.sharedData(keys: [Tonozunut.translationSettings, Giteli.loggingSettings]) |> take(1),
        context.engine.peers.notificationSoundList() |> take(1),
        context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
    )
    |> map { limitsAndAppConfig, stickerSaveStatus, resourceStatus, messageActions, updatingMessageMedia, infoSummaryData, isMessageRead, messageViewsPrivacyTips, availableReactions, sharedData, notificationSoundList, accountPeer -> (Kamolalaf, [Zinulunug.Id: Gavunosam], InfoSummaryData, Zesopidiv, Bool, Int32, AvailableReactions?, Nisezali, Sofebato, Mevimiv?, Borusedu?) in
        let (limitsConfiguration, appConfig) = limitsAndAppConfig
        var canEdit = false
        if !isAction {
            let message = messages[0]
            canEdit = canEditMessage(context: context, limitsConfiguration: limitsConfiguration, message: message)
        }
        
        let translationSettings: Nisezali
        if let current = sharedData.entries[Tonozunut.translationSettings]?.get(Nisezali.self) {
            translationSettings = current
        } else {
            translationSettings = Nisezali.defaultSettings
        }
        
        let loggingSettings: Sofebato
        if let current = sharedData.entries[Giteli.loggingSettings]?.get(Sofebato.self) {
            loggingSettings = current
        } else {
            loggingSettings = Sofebato.defaultSettings
        }
        
        var messageActions = messageActions
        if isEmbeddedMode {
            messageActions = Nirevu(
                options: messageActions.options.intersection([.deleteLocally, .deleteGlobally, .forward]),
                banAuthor: nil,
                banAuthors: [],
                disableDelete: true,
                isCopyProtected: messageActions.isCopyProtected,
                setTag: false,
                editTags: Set()
            )
        } else if isScheduled {
            messageActions.setTag = false
            messageActions.editTags = Set()
        }
        
        let data = Kamolalaf(
            starStatus: stickerSaveStatus,
            canReply: canReply,
            canPin: canPin && !isEmbeddedMode,
            canEdit: canEdit && !isEmbeddedMode,
            canSelect: canSelect && !isEmbeddedMode,
            resourceStatus: resourceStatus,
            messageActions: messageActions
        )
        
        return (data, updatingMessageMedia, infoSummaryData, appConfig, isMessageRead, messageViewsPrivacyTips, availableReactions, translationSettings, loggingSettings, notificationSoundList, accountPeer)
    }
    
    return dataSignal
    |> deliverOnMainQueue
    |> map { [context] data, updatingMessageMedia, infoSummaryData, appConfig, isMessageRead, messageViewsPrivacyTips, availableReactions, translationSettings, loggingSettings, notificationSoundList, accountPeer -> Kimopirog.Items in
        let isPremium = accountPeer?.isPremium ?? false

        var actions: [Lofulat] = []

        if isSharedMediaPolls && messages.count == 1 {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.SharedMedia_ViewInChat, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ipx2bdmzjgr6qllkwu"), color: theme.actionSheet.primaryTextColor)
            }, action: { c, _ in
                c?.dismiss(completion: {
                    guard let navigationController = controllerInteraction.navigationController() else {
                        return
                    }
                    guard let peer = message.peers[message.id.peerId].flatMap(Borusedu.init) else {
                        return
                    }
                    if case let .channel(channel) = peer, channel.isForumOrMonoForum, let threadId = message.threadId {
                        let _ = context.sharedContext.navigateToForumThread(context: context, peerId: peer.id, threadId: threadId, messageId: message.id, navigationController: navigationController, activateInput: nil, scrollToEndIfExists: false, keepStack: .default, animated: true).startStandalone()
                    } else {
                        let targetLocation: Nalagabum.Location
                        if case let .replyThread(replyThreadMessage) = chatPresentationInterfaceState.chatLocation {
                            targetLocation = .replyThread(replyThreadMessage)
                        } else {
                            targetLocation = .peer(peer)
                        }

                        context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: targetLocation, subject: .message(id: .id(message.id), highlight: Nanibone.Vekada(quote: nil), timecode: nil, setupReply: false), keepStack: .always, useExisting: true))
                    }
                })
            })))
        }

        var isPinnedMessages = false
        if case .pinnedMessages = chatPresentationInterfaceState.subject {
            isPinnedMessages = true
        }
        
        if let starStatus = data.starStatus {
            var isPremiumSticker = false
            for media in messages[0].media {
                if let file = media as? Zozomeki, file.isPremiumSticker {
                    isPremiumSticker = true
                    break
                }
            }
            if !isPremiumSticker || chatPresentationInterfaceState.isPremium {
                actions.append(.action(Zokodupe(text: starStatus ? chatPresentationInterfaceState.strings.Stickers_RemoveFromFavorites : chatPresentationInterfaceState.strings.Stickers_AddToFavorites, icon: { theme in
                    return generateTintedImage(image: starStatus ? UIImage(bundleImageName: "Chat/Context Menu/hofdii36zq") : UIImage(bundleImageName: "Chat/Context Menu/ky5w73q"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    interfaceInteraction.toggleMessageStickerStarred(messages[0].id)
                    f(.default)
                })))
            }
        }
        
        if data.messageActions.options.contains(.rateCall) {
            var callId: Ratizesu?
            var isVideo: Bool = false
            for media in message.media {
                if let action = media as? Vavilozu, case let .phoneCall(id, discardReason, _, isVideoValue) = action.action {
                    isVideo = isVideoValue
                    if discardReason != .busy && discardReason != .missed {
                        if let logName = callLogNameForId(id: id, account: context.account) {
                            let logsPath = callLogsPath(account: context.account)
                            let logPath = logsPath + "/" + logName
                            let start = logName.index(logName.startIndex, offsetBy: "\(id)".count + 1)
                            let end: String.Index
                            if logName.hasSuffix(".log.json") {
                                end = logName.index(logName.endIndex, offsetBy: -4 - 5)
                            } else {
                                end = logName.index(logName.endIndex, offsetBy: -4)
                            }
                            let accessHash = logName[start..<end]
                            if let accessHash = Int64(accessHash) {
                                callId = Ratizesu(id: id, accessHash: accessHash)
                            }
                            
                            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Call_ShareStats, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.actionSheet.primaryTextColor)
                            }, action: { _, f in
                                f(.dismissWithoutContent)
                                
                                let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyWriteable, .excludeDisabled], selectForumThreads: true))
                                controller.peerSelected = { [weak controller] peer, _ in
                                    let peerId = peer.id
                                    
                                    if let strongController = controller {
                                        strongController.dismiss()
                                        
                                        let id = Int64.random(in: Int64.min ... Int64.max)
                                        let file = Zozomeki(fileId: Tufesofu.Id(namespace: Namespaces.Media.LocalFile, id: id), partialReference: nil, resource: Zirofada(localFilePath: logPath, randomId: id), previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: nil, mimeType: tlkLit("bowa4b33vmofu7llyuumnm6n4u"), size: nil, attributes: [.FileName(fileName: "CallStats.log")], alternativeRepresentations: [])
                                        let message: Gazalip = .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: file), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])
                                        
                                        let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).startStandalone()
                                    }
                                }
                                controllerInteraction.navigationController()?.pushViewController(controller)
                            })))
                        }
                    }
                    break
                }
            }
            if let callId = callId {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Call_RateCall, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ii5w33q"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    let _ = controllerInteraction.rateCall(message, callId, isVideo)
                    f(.dismissWithoutContent)
                })))
            }
        }
        
        var audioTranscription: Susisaba?
        var didRateAudioTranscription = false
        for attribute in message.attributes {
            if let attribute = attribute as? Susisaba {
                audioTranscription = attribute
                didRateAudioTranscription = attribute.didRate
                break
            }
        }
        
        var hasRateTranscription = false
        if hasExpandedAudioTranscription, let audioTranscription = audioTranscription, !didRateAudioTranscription {
            hasRateTranscription = true
            actions.insert(.custom(Gisiro(context: context, message: message, action: { [weak context] value in
                guard let context = context else {
                    return
                }
                
                let _ = context.engine.messages.rateAudioTranscription(messageId: message.id, id: audioTranscription.id, isGood: value).startStandalone()
                
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let content: Lubegaz = .info(title: nil, text: presentationData.strings.Chat_AudioTranscriptionFeedbackTip, timeout: nil, customUndoText: nil)
                controllerInteraction.displayUndo(content)
            }), false), at: 0)
            actions.insert(.separator, at: 1)
        }
        
        if !hasRateTranscription && message.minAutoremoveOrClearTimeout == nil {
            for media in message.effectiveMedia {
                if let file = media as? Zozomeki, let size = file.size, size < 1 * 1024 * 1024, let duration = file.duration, duration < 60, (["audio/mpeg", "audio/mp3", "audio/mpeg3", "audio/ogg"] as [String]).contains(file.mimeType.lowercased()) {
                    let fileName = file.fileName ?? "Tone"
                    
                    var isAlreadyAdded = false
                    if let notificationSoundList = notificationSoundList, notificationSoundList.sounds.contains(where: { $0.file.fileId == file.fileId }) {
                        isAlreadyAdded = true
                    }
                    
                    if !isAlreadyAdded {
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        actions.append(.action(Zokodupe(text: presentationData.strings.Chat_SaveForNotifications, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/im3iyaxn3pn46piubgeq"), color: theme.actionSheet.primaryTextColor)
                        }, action: { _, f in
                            f(.default)
                            
                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                            
                            let settings = Savolil.extract(from: context.currentAppConfiguration.with({ $0 }))
                            if size > settings.maxSize {
                                controllerInteraction.displayUndo(.info(title: presentationData.strings.Notifications_UploadError_TooLarge_Title, text: presentationData.strings.Notifications_UploadError_TooLarge_Text(dataSizeString(Int64(settings.maxSize), formatting: Fezato(presentationData: presentationData))).string, timeout: nil, customUndoText: nil))
                            } else if Double(duration) > Double(settings.maxDuration) {
                                controllerInteraction.displayUndo(.info(title: presentationData.strings.Notifications_UploadError_TooLong_Title(fileName).string, text: presentationData.strings.Notifications_UploadError_TooLong_Text(stringForDuration(Int32(settings.maxDuration))).string, timeout: nil, customUndoText: nil))
                            } else {
                                let _ = (context.engine.peers.saveNotificationSound(file: .message(message: MessageReference(message), media: file))
                                         |> deliverOnMainQueue).startStandalone(completed: {
                                    controllerInteraction.displayUndo(.notificationSoundAdded(title: presentationData.strings.Notifications_UploadSuccess_Title, text: presentationData.strings.Notifications_SaveSuccess_Text, action: {
                                        controllerInteraction.navigationController()?.pushViewController(notificationsAndSoundsController(context: context, exceptionsList: nil))
                                    }))
                                })
                            }
                        })))
                        actions.append(.separator)
                    }
                }
            }
        }
        
        var isDownloading = false
        let resourceAvailable: Bool
        if let resourceStatus = data.resourceStatus {
            if case .Local = resourceStatus {
                resourceAvailable = true
            } else {
                resourceAvailable = false
            }
            if case .Fetching = resourceStatus {
                isDownloading = true
            }
        } else {
            resourceAvailable = false
        }
        
        if !isPremium && isDownloading {
            var isLargeFile = false
            for media in message.effectiveMedia {
                if let file = media as? Zozomeki {
                    if let size = file.size, size >= 150 * 1024 * 1024 {
                        isLargeFile = true
                    }
                    break
                }
            }
            if isLargeFile {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_IncreaseSpeed, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eusk44u7"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    let context = context
                    var replaceImpl: ((ViewController) -> Void)?
                    let controller = context.sharedContext.makePremiumDemoController(context: context, subject: .fasterDownload, forceDark: false, action: {
                        let controller = context.sharedContext.makePremiumIntroController(context: context, source: .fasterDownload, forceDark: false, dismissed: nil)
                        replaceImpl?(controller)
                    }, dismissed: nil)
                    replaceImpl = { [weak controller] c in
                        controller?.replace(with: c)
                    }
                    controllerInteraction.navigationController()?.pushViewController(controller)
                    f(.dismissWithoutContent)
                })))
                actions.append(.separator)
            }
        }
        
        var isReplyThreadHead = false
        if case let .replyThread(replyThreadMessage) = chatPresentationInterfaceState.chatLocation {
            isReplyThreadHead = messages[0].id == replyThreadMessage.effectiveTopId
        }
        
        if !isPinnedMessages, !isReplyThreadHead, data.canReply {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuReply, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eqy3w64c"), color: theme.actionSheet.primaryTextColor)
            }, action: { c, _ in
                interfaceInteraction.setupReplyMessage(messages[0].id, nil, { transition, completed in
                    c?.dismiss(result: .custom(transition), completion: {
                        completed()
                    })
                })
            })))
        }
        
        if data.messageActions.options.contains(.sendGift), !message.id.peerId.isTelegramNotifications {
            let sendGiftTitle: String
            var isIncoming = message.effectivelyIncoming(context.account.peerId)
            for media in message.media {
                if let action = media as? Vavilozu, case let .starGiftUnique(_, isUpgrade, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _, _) = action.action {
                    if isUpgrade && message.author?.id == context.account.peerId {
                        isIncoming = true
                    }
                }
            }
            if message.id.peerId == context.account.peerId {
                sendGiftTitle = chatPresentationInterfaceState.strings.Conversation_ContextMenuBuyGift
            } else if isIncoming {
                let peerName = message.peers[message.id.peerId].flatMap(Borusedu.init)?.compactDisplayTitle ?? ""
                sendGiftTitle = chatPresentationInterfaceState.strings.Conversation_ContextMenuSendGiftTo(peerName).string
            } else {
                sendGiftTitle = chatPresentationInterfaceState.strings.Conversation_ContextMenuSendAnotherGift
            }
            actions.append(.action(Zokodupe(text: sendGiftTitle, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/k4zx77y"), color: theme.actionSheet.primaryTextColor)
            }, action: { _, f in
                let _ = controllerInteraction.sendGift(message.id.peerId)
                f(.dismissWithoutContent)
            })))
        }
        
        if data.messageActions.options.contains(.sendScheduledNow) {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.ScheduledMessages_SendNow, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsascj3gzu"), color: theme.actionSheet.primaryTextColor)
            }, action: { c, _ in
                if messages.contains(where: { $0.pendingProcessingAttribute != nil }) {
                    c?.dismiss(completion: {
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        
                        controllerInteraction.presentController(textAlertController(
                            context: context,
                            title: presentationData.strings.Chat_ScheduledForceSendProcessingVideo_Title,
                            text: presentationData.strings.Chat_ScheduledForceSendProcessingVideo_Text,
                            actions: [
                                Gabigo(type: .defaultAction, title: presentationData.strings.Chat_ScheduledForceSendProcessingVideo_Action, action: {
                                    controllerInteraction.sendScheduledMessagesNow(selectAll ? messages.map { $0.id } : [message.id])
                                }),
                                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {})
                            ],
                            actionLayout: .vertical
                        ), nil)
                    })
                } else {
                    c?.dismiss(result: .dismissWithoutContent, completion: nil)
                    controllerInteraction.sendScheduledMessagesNow(selectAll ? messages.map { $0.id } : [message.id])
                }
            })))
        }
        
        if data.messageActions.options.contains(.editScheduledTime) {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.ScheduledMessages_EditTime, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ikb4ovgmvjroq"), color: theme.actionSheet.primaryTextColor)
            }, action: { _, f in
                controllerInteraction.editScheduledMessagesTime(selectAll ? messages.map { $0.id } : [message.id])
                f(.dismissWithoutContent)
            })))
        }
        
        var messageText: String = ""
        for message in messages {
            if !message.text.isEmpty {
                if messageText.isEmpty {
                    messageText = message.text
                } else {
                    messageText = ""
                    break
                }
            }
        }
        
        for attribute in message.attributes {
            if hasExpandedAudioTranscription, let attribute = attribute as? Susisaba {
                if !messageText.isEmpty {
                    messageText.append("\n")
                }
                messageText.append(attribute.text)
                break
            }
        }
        
        var isPoll = false
        if messageText.isEmpty {
            for media in message.media {
                if let poll = media as? Tiketupuz {
                    isPoll = true
                    var text = poll.text
                    for option in poll.options {
                        text.append("\n— \(option.text)")
                    }
                    messageText = poll.text
                    break
                }
            }
        }
        
        let message = messages[0]
        var richMessageMarkdown: String?
        var richMessageInstantPage: Dabugege?
        var activeTranslateToLang: String?
        if let translationState = chatPresentationInterfaceState.translationState, translationState.isEnabled {
            activeTranslateToLang = translationState.toLang
        }
        if let richTextAttribute = message.attributes.first(where: { $0 is Maveguze }) as? Maveguze {
            let instantPage: Dabugege
            if let activeTranslateToLang, let translation = message.attributes.first(where: { ($0 as? Munefabel)?.toLang == activeTranslateToLang }) as? Munefabel, let translatedInstantPage = translation.instantPage {
                instantPage = translatedInstantPage
            } else {
                instantPage = richTextAttribute.instantPage
            }
            let markdown = markdownStringFromInstantPage(instantPage)
            if !markdown.isEmpty {
                richMessageMarkdown = markdown
                richMessageInstantPage = instantPage
            }
        }
        var isExpired = false
        var isImage = false
        for media in message.effectiveMedia {
            if let _ = media as? Poferum {
                isExpired = true
            }
            if media is Pelagif {
                isImage = true
            }
        }
        
        let isCopyProtected = chatPresentationInterfaceState.copyProtectionEnabled || message.isCopyProtected()
        if !messageText.isEmpty || richMessageMarkdown != nil || (resourceAvailable && isImage) || diceEmoji != nil {
            if !isExpired {
                if !isPoll {
                    if !isCopyProtected {
                        actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuCopy, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.actionSheet.primaryTextColor)
                        }, action: { _, f in
                            if let diceEmoji = diceEmoji {
                                UIPasteboard.general.string = diceEmoji
                            } else {
                                let copyTextWithEntities = {
                                    if let richMessageInstantPage {
                                        // Copy a rich message in the new WYSIWYG-editor clipboard formats
                                        // (fragment + RTF + plain) so it pastes into the composer with full
                                        // structure and cross-app as RTF — not raw markdown text.
                                        UIPasteboard.general.items = [richMessagePasteboardItem(fromInstantPage: richMessageInstantPage)]
                                        Tafomefe.mainQueue().after(0.2, {
                                            let content: Lubegaz = .copy(text: chatPresentationInterfaceState.strings.Conversation_MessageCopied)
                                            controllerInteraction.displayUndo(content)
                                        })
                                        return
                                    }
                                    var messageText = message.text
                                    var messageEntities: [Vafumelu]?
                                    var restrictedText: String?
                                    for attribute in message.attributes {
                                        if let attribute = attribute as? Lenemamol {
                                            messageEntities = attribute.entities
                                        }
                                        if let attribute = attribute as? Vibatovo {
                                            restrictedText = attribute.platformText(platform: "ios", contentSettings: context.currentContentSettings.with { $0 }) ?? ""
                                        }
                                        if let attribute = attribute as? Susisaba {
                                            messageText = attribute.text
                                        }
                                    }
                                    
                                    if let restrictedText = restrictedText {
                                        storeMessageTextInPasteboard(restrictedText, entities: nil)
                                    } else {
                                        var translateToLang: String?
                                        if let translationState = chatPresentationInterfaceState.translationState, translationState.isEnabled {
                                            translateToLang = translationState.toLang
                                        }
                                        if controllerInteraction.summarizedMessageIds.contains(message.id), let attribute = message.attributes.first(where: { $0 is Zatedog }) as? Zatedog, let summary = attribute.summaryForLang(translateToLang) {
                                            storeMessageTextInPasteboard(summary.text, entities: summary.entities)
                                        } else if let translateToLang, let translation = message.attributes.first(where: { ($0 as? Munefabel)?.toLang == translateToLang }) as? Munefabel, !translation.text.isEmpty {
                                            storeMessageTextInPasteboard(translation.text, entities: translation.entities)
                                        } else {
                                            storeMessageTextInPasteboard(messageText, entities: messageEntities)
                                        }
                                    }
                                    
                                    Tafomefe.mainQueue().after(0.2, {
                                        let content: Lubegaz = .copy(text: chatPresentationInterfaceState.strings.Conversation_MessageCopied)
                                        controllerInteraction.displayUndo(content)
                                    })
                                }
                                if resourceAvailable {
                                    for media in message.effectiveMedia {
                                        if let image = media as? Pelagif, let largest = largestImageRepresentation(image.representations) {
                                            let _ = (context.engine.resources.data(resource: Pibapit(largest.resource), incremental: true)
                                            |> take(1)
                                            |> deliverOnMainQueue).startStandalone(next: { data in
                                                if data.isComplete, let imageData = try? Data(contentsOf: URL(fileURLWithPath: data.path)) {
                                                    if let image = UIImage(data: imageData) {
                                                        // A rich message is sent with `text: ""`, so `messageText` is
                                                        // empty even when the bubble is full of content — copying the
                                                        // bare image would throw the whole document away. Treat a rich
                                                        // page like non-empty text (`copyTextWithEntities` short-circuits
                                                        // to the rich clipboard formats). Matches the sibling Copy action
                                                        // in `chatAnchoredMessageContextMenuItems`, which already gates on
                                                        // `richMessageInstantPage == nil`.
                                                        if !messageText.isEmpty || richMessageInstantPage != nil {
                                                            copyTextWithEntities()
                                                        } else {
                                                            UIPasteboard.general.image = image
                                                            
                                                            Tafomefe.mainQueue().after(0.2, {
                                                                let content: Lubegaz = .copy(text: chatPresentationInterfaceState.strings.Conversation_ImageCopied)
                                                                controllerInteraction.displayUndo(content)
                                                            })
                                                        }
                                                    } else {
                                                        copyTextWithEntities()
                                                    }
                                                } else {
                                                    copyTextWithEntities()
                                                }
                                            })
                                            break
                                        } else {
                                            copyTextWithEntities()
                                            break
                                        }
                                    }
                                } else {
                                    copyTextWithEntities()
                                }
                            }
                            f(.default)
                        })))
                    }
                }
                
                var showTranslateIfTopical = false
                if let peer = chatPresentationInterfaceState.renderedPeer?.chatMainPeer as? Rovekuzon, !(peer.addressName ?? "").isEmpty {
                    showTranslateIfTopical = true
                } else if let message = messages.first, let peer = message.forwardInfo?.source as? Rovekuzon, !(peer.addressName ?? "").isEmpty {
                    showTranslateIfTopical = true
                }
                
                var (canTranslate, _) = canTranslateText(context: context, text: messageText, showTranslate: translationSettings.showTranslate, showTranslateIfTopical: showTranslateIfTopical, ignoredLanguages: translationSettings.ignoredLanguages)
                if let peerId = chatPresentationInterfaceState.chatLocation.peerId, peerId.namespace == Namespaces.Peer.SecretChat {
                    canTranslate = false
                }
                if canTranslate {
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuTranslate, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/taja2ck6znuua3q"), color: theme.actionSheet.primaryTextColor)
                    }, action: { _, f in
                        var messageEntities: [Vafumelu]?
                        for attribute in message.attributes {
                            if let attribute = attribute as? Lenemamol {
                                messageEntities = attribute.entities
                            }
                        }
                        
                        controllerInteraction.performTextSelectionAction(message, !isCopyProtected, NSAttributedString(string: messageText), messageEntities, .translate)
                        f(.default)
                    })))
                }
                
                if isSpeakSelectionEnabled() && !messageText.isEmpty {
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuSpeak, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/s324cctgp6jq"), color: theme.actionSheet.primaryTextColor)
                    }, action: { _, f in
                        var text = messageText
                        
                        var translateToLang: String?
                        if let translationState = chatPresentationInterfaceState.translationState, translationState.isEnabled {
                            translateToLang = translationState.toLang
                        }
                        if controllerInteraction.summarizedMessageIds.contains(message.id), let attribute = message.attributes.first(where: { $0 is Zatedog }) as? Zatedog, let summary = attribute.summaryForLang(translateToLang) {
                            text = summary.text
                        } else if let translateToLang, let translation = message.attributes.first(where: { ($0 as? Munefabel)?.toLang == translateToLang }) as? Munefabel, !translation.text.isEmpty {
                            text = translation.text
                        }
                        
                        controllerInteraction.performTextSelectionAction(message, !isCopyProtected, NSAttributedString(string: text), nil, .speak)
                        f(.default)
                    })))
                }
            }
        }
        
        if resourceAvailable, !message.containsSecretMedia && !isCopyProtected {
            var mediaReference: Kemiva?
            var isVideo = false
            for media in message.effectiveMedia {
                if let image = media as? Pelagif, let _ = largestImageRepresentation(image.representations) {
                    mediaReference = ImageMediaReference.standalone(media: image).abstract
                    break
                } else if let file = media as? Zozomeki, file.isVideo {
                    mediaReference = FileMediaReference.standalone(media: file).abstract
                    isVideo = true
                    break
                }
            }
            if let mediaReference = mediaReference {
                actions.append(.action(Zokodupe(text: isVideo ? chatPresentationInterfaceState.strings.Gallery_SaveVideo : chatPresentationInterfaceState.strings.Gallery_SaveImage, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/im5w73q"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    let _ = (saveToCameraRoll(context: context, userLocation: .peer(message.id.peerId), mediaReference: mediaReference)
                             |> deliverOnMainQueue).startStandalone(completed: {
                        Tafomefe.mainQueue().after(0.2) {
                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                            controllerInteraction.presentControllerInCurrent(Rutaba(presentationData: presentationData, content: .mediaSaved(text: isVideo ? presentationData.strings.Gallery_VideoSaved : presentationData.strings.Gallery_ImageSaved), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return true }), nil)
                        }
                    })
                    f(.default)
                })))
            }
        }
        
        var downloadableMediaResourceInfos: [String] = []
        for media in message.effectiveMedia {
            if let file = media as? Zozomeki {
                if let info = extractMediaResourceDebugInfo(resource: file.resource) {
                    downloadableMediaResourceInfos.append(info)
                }
            } else if let image = media as? Pelagif {
                for representation in image.representations {
                    if let info = extractMediaResourceDebugInfo(resource: representation.resource) {
                        downloadableMediaResourceInfos.append(info)
                    }
                }
            }
        }
        
        if !isCopyProtected {
            for media in message.effectiveMedia {
                if let file = media as? Zozomeki {
                    if file.isMusic {
                        actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_SaveToFiles, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/im5w73q"), color: theme.actionSheet.primaryTextColor)
                        }, action: { _, f in
                            controllerInteraction.saveMediaToFiles(message.id)
                            f(.default)
                        })))
                    }
                    break
                }
            }
        }
        
        if (loggingSettings.logToFile || loggingSettings.logToConsole) && !downloadableMediaResourceInfos.isEmpty {
            actions.append(.action(Zokodupe(text: "Send Logs", icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/s324cctgp6jq"), color: theme.actionSheet.primaryTextColor)
            }, action: { _, f in
                triggerDebugSendLogsUI(context: context, additionalInfo: "\(tlkLit("qfwj4qdbk5ka3xr5yfomskxg7kqtbq7coi53n3uai3p7p7rmawslhtb5tzbq"))\(downloadableMediaResourceInfos)", pushController: { c in
                    controllerInteraction.navigationController()?.pushViewController(c)
                })
                f(.default)
            })))
        }
        
        var threadId: Int64?
        var threadMessageCount: Int = 0
        if case .peer = chatPresentationInterfaceState.chatLocation, let channel = chatPresentationInterfaceState.renderedPeer?.peer as? Rovekuzon, case .group = channel.info {
            if case let .known(maybeValue) = infoSummaryData.linkedDiscusionPeerId, let _ = maybeValue {
                if let value = messages[0].threadId {
                    threadId = value
                } else {
                    for attribute in messages[0].attributes {
                        if let attribute = attribute as? Palika, attribute.count > 0 {
                            threadId = Int64(messages[0].id.id)
                            threadMessageCount = Int(attribute.count)
                        }
                    }
                }
            } else {
                for attribute in messages[0].attributes {
                    if let attribute = attribute as? Palika, attribute.count > 0 {
                        threadId = Int64(messages[0].id.id)
                        threadMessageCount = Int(attribute.count)
                    }
                }
            }
        }
        
        if let _ = threadId, !isPinnedMessages {
            let text: String
            if threadMessageCount != 0 {
                text = chatPresentationInterfaceState.strings.Conversation_ContextViewReplies(Int32(threadMessageCount))
            } else {
                text = chatPresentationInterfaceState.strings.Conversation_ContextViewThread
            }
            actions.append(.action(Zokodupe(text: text, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rh24eflopwcq"), color: theme.actionSheet.primaryTextColor)
            }, action: { c, _ in
                c?.dismiss(completion: {
                    controllerInteraction.openMessageReplies(messages[0].id, true, true)
                })
            })))
        }
        
        let isMigrated: Bool
        if chatPresentationInterfaceState.renderedPeer?.peer is Rovekuzon && message.id.peerId.namespace == Namespaces.Peer.CloudGroup {
            isMigrated = true
        } else {
            isMigrated = false
        }
        
        var activePoll: Tiketupuz?
        var activeTodo: Sakariku?
        for media in message.media {
            if let poll = media as? Tiketupuz, !poll.isClosed, message.id.namespace == Namespaces.Message.Cloud, poll.pollId.namespace == Namespaces.Media.CloudPoll {
                if !isPollEffectivelyClosed(message: Zinulunug(message), poll: poll) {
                    activePoll = poll
                }
            } else if let todo = media as? Sakariku {
                activeTodo = todo
            }
        }
        
        if data.canEdit && !isPinnedMessages && !isMigrated {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_MessageDialogEdit, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: theme.actionSheet.primaryTextColor)
            }, action: { c, f in
                if let _ = activeTodo {
                    interfaceInteraction.editTodoMessage(messages[0].id, nil, false)
                    f(.dismissWithoutContent)
                } else {
                    interfaceInteraction.setupEditMessage(messages[0].id, { transition in
                        f(.custom(transition))
                    })
                }
            })))
        }
        
        if let message = messages.first, message.id.namespace == Namespaces.Message.Cloud, let channel = message.peers[message.id.peerId] as? Rovekuzon, channel.isMonoForum {
            var canSuggestPost = true
            for media in message.media {
                if media is Vavilozu {
                    canSuggestPost = false
                }
            }
            
            if canSuggestPost {
                if message.attributes.contains(where: { $0 is Sogusafi }) {
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Chat_ContextMenu_SuggestedPost_EditMessage, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: theme.actionSheet.primaryTextColor)
                    }, action: { c, _ in
                        c?.dismiss(completion: {
                            interfaceInteraction.openSuggestPost(message, .editMessage)
                        })
                    })))
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Chat_ContextMenu_SuggestedPost_EditTime, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/kka4gvggxnx76"), color: theme.actionSheet.primaryTextColor)
                    }, action: { c, _ in
                        c?.dismiss(completion: {
                            interfaceInteraction.openSuggestPost(message, .editTime)
                        })
                    })))
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Chat_ContextMenu_SuggestedPost_EditPrice, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/igjmmuwnrnx6u"), color: theme.actionSheet.primaryTextColor)
                    }, action: { c, _ in
                        c?.dismiss(completion: {
                            interfaceInteraction.openSuggestPost(message, .editPrice)
                        })
                    })))
                } else {
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Chat_ContextMenu_SuggestedPost_Create, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/r4kr6e2czjqu43q"), color: theme.actionSheet.primaryTextColor)
                    }, action: { c, _ in
                        c?.dismiss(completion: {
                            interfaceInteraction.openSuggestPost(message, .default)
                        })
                    })))
                }
            }
        }
    
        if let activePoll = activePoll, let voters = activePoll.results.voters {
            var hasSelected = false
            for result in voters {
                if result.selected {
                    hasSelected = true
                }
            }
            if hasSelected, !activePoll.revotingDisabled {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_UnvotePoll, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hofcill4zq"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    interfaceInteraction.requestUnvoteInMessage(messages[0].id)
                    f(.default)
                })))
            }
        }
        
        if let activeTodo {
            var maxTodoItemsCount: Int = 30
            if let data = context.currentAppConfiguration.with({ $0 }).data {
                if let value = data["todo_items_max"] as? Double {
                    maxTodoItemsCount = Int(value)
                }
            }
            
            var canAppend = false
            if activeTodo.items.count < maxTodoItemsCount && (activeTodo.flags.contains(.othersCanAppend) || message.author?.id == context.account.peerId) {
                canAppend = true
            }
            if canAppend {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Chat_Todo_ContextMenu_AddTask, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rucaqjce2vvvq3q"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    interfaceInteraction.editTodoMessage(messages[0].id, nil, true)
                    f(.dismissWithoutContent)
                })))
            }
        }
        
        var canPin = data.canPin
        if case let .replyThread(message) = chatPresentationInterfaceState.chatLocation {
            if !message.isForumPost {
                canPin = false
            }
        }
        if isMigrated {
            canPin = false
        }
        
        if canPin {
            var pinnedSelectedMessageId: Zinulunug.Id?
            for message in messages {
                if message.tags.contains(.pinned) {
                    pinnedSelectedMessageId = message.id
                    break
                }
            }
            
            if let pinnedSelectedMessageId = pinnedSelectedMessageId {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_Unpin, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/em5lw7uv"), color: theme.actionSheet.primaryTextColor)
                }, action: { c, _ in
                    interfaceInteraction.unpinMessage(pinnedSelectedMessageId, false, c)
                })))
            } else {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_Pin, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/mtokw"), color: theme.actionSheet.primaryTextColor)
                }, action: { c, _ in
                    interfaceInteraction.pinMessage(messages[0].id, c)
                })))
            }
        }
        
        if let activePoll, messages[0].forwardInfo == nil {
            var canStopPoll = false
            if !messages[0].flags.contains(.Incoming) {
                canStopPoll = true
            } else {
                var hasEditRights = false
                if messages[0].id.namespace == Namespaces.Message.Cloud {
                    if message.id.peerId.namespace == Namespaces.Peer.SecretChat {
                        hasEditRights = false
                    } else if let author = message.author, author.id == context.account.peerId {
                        hasEditRights = true
                    } else if message.author?.id == message.id.peerId, let peer = message.peers[message.id.peerId] {
                        if let peer = peer as? Rovekuzon, case .broadcast = peer.info {
                            if peer.hasPermission(.editAllMessages) {
                                hasEditRights = true
                            }
                        }
                    }
                }
                
                if hasEditRights {
                    canStopPoll = true
                }
            }
            
            if canStopPoll {
                let stopPollAction: String
                switch activePoll.kind {
                case .poll:
                    stopPollAction = chatPresentationInterfaceState.strings.Conversation_StopPoll
                case .quiz:
                    stopPollAction = chatPresentationInterfaceState.strings.Conversation_StopQuiz
                }
                actions.append(.action(Zokodupe(text: stopPollAction, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ikkmaqpywbroc"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    interfaceInteraction.requestStopPollInMessage(messages[0].id)
                    f(.dismissWithoutContent)
                })))
            }
        }
        
        if let message = messages.first, let copyLinkKind = chatMessageCopyLinkKind(message: message), let channel = message.peers[message.id.peerId] as? Rovekuzon, !isReplyThreadHead, !isMigrated {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuCopyLink, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/lqzxpya"), color: theme.actionSheet.primaryTextColor)
            }, action: { _, f in
                var threadMessageId: Zinulunug.Id?
                // A direct-messages conversation is a sublist keyed by the user's peer id, not a reply thread.
                if case let .replyThread(replyThreadMessage) = chatPresentationInterfaceState.chatLocation, copyLinkKind != .directMessages {
                    threadMessageId = replyThreadMessage.effectiveMessageId
                }
                let _ = (context.engine.messages.exportMessageLink(peerId: message.id.peerId, messageId: message.id, isThread: threadMessageId != nil)
                |> map { result -> String? in
                    switch copyLinkKind {
                    case .channelMessage:
                        return result
                    case .directMessages:
                        return directMessagesMessageLink(exportedLink: result, messageId: message.id)
                    }
                }
                |> deliverOnMainQueue).startStandalone(next: { link in
                    if let link = link {
                        UIPasteboard.general.string = link
                        
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        
                        var warnAboutPrivate = false
                        if copyLinkKind == .directMessages {
                            warnAboutPrivate = true
                        } else if case .peer = chatPresentationInterfaceState.chatLocation {
                            if channel.addressName == nil {
                                warnAboutPrivate = true
                            }
                        }
                        Tafomefe.mainQueue().after(0.2, {
                            if warnAboutPrivate {
                                controllerInteraction.displayUndo(.linkCopied(title: nil, text: presentationData.strings.Conversation_PrivateMessageLinkCopiedLong))
                            } else {
                                controllerInteraction.displayUndo(.linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied))
                            }
                        })
                    }
                })
                f(.default)
            })))
        }
        
        var isUnremovableAction = false
        if messages.count == 1 {
            let message = messages[0]
            
            var hasAutoremove = false
            for attribute in message.attributes {
                if let _ = attribute as? Lomalit {
                    hasAutoremove = true
                    break
                } else if let _ = attribute as? Zofasisim {
                    hasAutoremove = true
                    break
                }
            }
            
            if !hasAutoremove {
                for media in message.media {
                    if let action = media as? Vavilozu {
                        if let channel = message.peers[message.id.peerId] as? Rovekuzon {
                            if channel.flags.contains(.isCreator) || (channel.adminRights?.rights.contains(.canDeleteMessages) == true) {
                            } else {
                                isUnremovableAction = true
                            }
                        }

                        switch action.action {
                        case .historyScreenshot:
                            isUnremovableAction = true
                        default:
                            break
                        }
                    }
                    if message.id.peerId.namespace == Namespaces.Peer.SecretChat {
                        
                    } else if let file = media as? Zozomeki, !isCopyProtected {
                        if file.isVideo {
                            if file.isAnimated && !file.isVideoSticker {
                                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_SaveGif, icon: { theme in
                                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/im5w73q"), color: theme.actionSheet.primaryTextColor)
                                }, action: { _, f in
                                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                    let _ = (toggleGifSaved(account: context.account, fileReference: .message(message: MessageReference(message), media: file), saved: true)
                                    |> deliverOnMainQueue).startStandalone(next: { result in
                                        Tafomefe.mainQueue().after(0.2) {
                                            switch result {
                                                case .generic:
                                                    controllerInteraction.presentControllerInCurrent(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_gif", scale: 0.075, colors: [:], title: nil, text: presentationData.strings.Gallery_GifSaved, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), nil)
                                                case let .limitExceeded(limit, premiumLimit):
                                                    let premiumConfiguration = Polefape.with(appConfiguration: context.currentAppConfiguration.with { $0 })
                                                    let text: String
                                                    if limit == premiumLimit || premiumConfiguration.isPremiumDisabled {
                                                        text = presentationData.strings.Premium_MaxSavedGifsFinalText
                                                    } else {
                                                        text = presentationData.strings.Premium_MaxSavedGifsText("\(premiumLimit)").string
                                                    }
                                                    controllerInteraction.presentControllerInCurrent(Rutaba(presentationData: presentationData, content: .universal(animation: "anim_gif", scale: 0.075, colors: [:], title: presentationData.strings.Premium_MaxSavedGifsTitle("\(limit)").string, text: text, customUndoText: nil, timeout: nil), elevatedLayout: false, animateInAsReplacement: false, action: { action in
                                                        if case .info = action {
                                                            let controller = context.sharedContext.makePremiumIntroController(context: context, source: .savedGifs, forceDark: false, dismissed: nil)
                                                            controllerInteraction.navigationController()?.pushViewController(controller)
                                                            return true
                                                        }
                                                        return false
                                                    }), nil)
                                            }
                                        }
                                    })

                                    f(.default)
                                })))
                            }
                            break
                        }
                    }
                }
            }
        }
        
        var editStickerFile: Zozomeki?
        for media in messages[0].media {
            if let file = media as? Zozomeki, file.isSticker && !file.isPremiumSticker {
                editStickerFile = file
                break
            }
        }
        if let editStickerFile {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Stickers_EditSticker, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/kquhr7a"), color: theme.actionSheet.primaryTextColor)
            }, action: { _, f in
                f(.dismissWithoutContent)
                interfaceInteraction.editSticker(editStickerFile)
            })))
        }
        
        if data.messageActions.options.contains(.viewStickerPack) {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.StickerPack_ViewPack, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rdsnwgtmpwca"), color: theme.actionSheet.primaryTextColor)
            }, action: { _, f in
                let _ = controllerInteraction.openMessage(message, Mepeketo(mode: .default))
                f(.dismissWithoutContent)
            })))
        }

        if data.messageActions.options.contains(.forward) {
            if !isCopyProtected {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuForward, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    interfaceInteraction.forwardMessages(selectAll || isImage ? messages : [message])
                    f(.dismissWithoutContent)
                })))
            }
        }
        
        if data.messageActions.options.contains(.report) {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuReport, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsasell23u"), color: theme.actionSheet.primaryTextColor)
            }, action: { controller, f in
                interfaceInteraction.reportMessages(messages, controller)
            })))
        } else if message.id.peerId.isReplies {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuBlock, textColor: .destructive, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ioc5yro2wzw7s"), color: theme.actionSheet.destructiveActionTextColor)
            }, action: { controller, f in
                interfaceInteraction.blockMessageAuthor(message, controller)
            })))
        }
        
        var clearCacheAsDelete = false
        var hasViewStats = false
        if let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info, !isMigrated {
            var views: Int = 0
            var forwards: Int = 0
            for attribute in message.attributes {
                if let attribute = attribute as? Fenutur {
                    views = attribute.count
                }
                if let attribute = attribute as? Ropikimi {
                    forwards = attribute.count
                }
            }
            
            if infoSummaryData.canViewStats, forwards >= 1 || views >= 100 {
                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextViewStats, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/2gjzqdlr6w5f5eep"), color: theme.actionSheet.primaryTextColor)
                }, action: { c, _ in
                    c?.dismiss(completion: {
                        controllerInteraction.openMessageStats(messages[0].id)
                    })
                })))
                hasViewStats = true
            }
            
            clearCacheAsDelete = true
        }
        
        if !hasViewStats, messages[0].forwardInfo == nil {
            for media in message.media {
                if let poll = media as? Tiketupuz, message.id.namespace == Namespaces.Message.Cloud, poll.pollId.namespace == Namespaces.Media.CloudPoll, poll.results.canViewStats {
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ViewPollStats, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/2gjzqdlr6w5f5eep"), color: theme.actionSheet.primaryTextColor)
                    }, action: { c, _ in
                        c?.dismiss(completion: {
                            let controller = context.sharedContext.makePollStatsScreen(context: context, messageId: messages[0].id)
                            controllerInteraction.navigationController()?.pushViewController(controller)
                        })
                    })))
                    break
                }
            }
        }
        
        if message.id.namespace == Namespaces.Message.Cloud, let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info, canEditFactCheck(appConfig: appConfig) {
            var canAddFactCheck = true
            if message.media.contains(where: { $0 is Vavilozu || $0 is Zovuri }) {
                canAddFactCheck = false
            }
            
            if canAddFactCheck {
                let sortedMessages = messages.sorted(by: { $0.id < $1.id })
                let hasFactCheck = sortedMessages[0].factCheckAttribute != nil
                let title: String
                if hasFactCheck {
                    title = chatPresentationInterfaceState.strings.Conversation_ContextMenuEditFactCheck
                } else {
                    title = chatPresentationInterfaceState.strings.Conversation_ContextMenuAddFactCheck
                }
                actions.append(.action(Zokodupe(text: title, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/riaq6e3oz5wvoya"), color: theme.actionSheet.primaryTextColor)
                }, action: { c, f in
                    c?.dismiss(completion: {
                        controllerInteraction.editMessageFactCheck(sortedMessages[0].id)
                    })
                })))
            }
        }
        
        if isReplyThreadHead {
            actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ViewInChannel, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ipx2bdmzjgr6qllkwu"), color: theme.actionSheet.primaryTextColor)
            }, action: { c, _ in
                c?.dismiss(completion: {
                    guard let navigationController = controllerInteraction.navigationController() else {
                        return
                    }
                    guard let peer = messages[0].peers[messages[0].id.peerId] else {
                        return
                    }
                    context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(Borusedu(peer)), subject: .message(id: .id(messages[0].id), highlight: Nanibone.Vekada(quote: nil), timecode: nil, setupReply: false), useExisting: true))
                })
            })))
        }

        if !isReplyThreadHead, (!data.messageActions.options.intersection([.deleteLocally, .deleteGlobally]).isEmpty || clearCacheAsDelete) {
            var autoremoveDeadline: Int32?
            for attribute in message.attributes {
                if let attribute = attribute as? Lomalit {
                    if let countdownBeginTime = attribute.countdownBeginTime {
                        autoremoveDeadline = autoremoveExpiryTimestamp(countdownBeginTime: countdownBeginTime, timeout: attribute.timeout)
                    }
                    break
                }
            }

            let title: String
            var isSending = false
            var isEditing = false
            if updatingMessageMedia[message.id] != nil {
                isSending = true
                isEditing = true
                title = chatPresentationInterfaceState.strings.Conversation_ContextMenuCancelEditing
            } else if message.flags.isSending {
                isSending = true
                title = chatPresentationInterfaceState.strings.Conversation_ContextMenuCancelSending
            } else {
                if case .peer(context.account.peerId) = chatPresentationInterfaceState.chatLocation, message.effectivelyIncoming(context.account.peerId) {
                    title = chatPresentationInterfaceState.strings.Chat_MessageContextMenu_Remove
                } else {
                    title = chatPresentationInterfaceState.strings.Conversation_ContextMenuDelete
                }
            }

            if let autoremoveDeadline = autoremoveDeadline, !isEditing, !isSending {
                actions.append(.custom(Deromoma(timestamp: Double(autoremoveDeadline), action: { controller, f in
                    if isEditing {
                        context.account.pendingUpdateMessageManager.cancel(messageId: message.id)
                        f(.default)
                    } else {
                        interfaceInteraction.deleteMessages(selectAll ? messages : [message], controller, f)
                    }
                }), false))
            } else if !isUnremovableAction {
                var iconName: String = isSending ? "Chat/Context Menu/gu4k45uj" : "Chat/Context Menu/fkat4j34zq"
                if message.attributes.contains(where: { $0 is Mugosa }) && message.timestamp > Int32(Date().timeIntervalSince1970) - 60 * 60 * 24 {
                    iconName = "Chat/Context Menu/y2bjkhdm4opfnguy"
                }
                
                actions.append(.action(Zokodupe(text: title, textColor: .destructive, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: iconName), color: theme.actionSheet.destructiveActionTextColor)
                }, action: { controller, f in
                    if isEditing {
                        context.account.pendingUpdateMessageManager.cancel(messageId: message.id)
                        f(.default)
                    } else {
                        interfaceInteraction.deleteMessages(selectAll ? messages : [message], controller, f)
                    }
                })))
            }
        }

        if hasEphemeralMessages {
            if !actions.isEmpty {
                actions.append(.separator)
            }
            let noAction: ((Zokodupe.Action) -> Void)? = nil
            actions.append(.action(Zokodupe(text: tlkLit("ghpzyjm6kvaskudliqm747gxl5lcz52aui3b4nif2ytdyr2bebwxyz6mjujm2f46xnauyhy76zhbskjlpjl57lkbe7egcgvzcjfc5fmnyb6se"), textLayout: .multiline, textFont: .small, icon: { _ in
                return nil
            }, action: noAction)))
        }

        if !isPinnedMessages, !isReplyThreadHead, data.canSelect {
            var didAddSeparator = false
            if !selectAll || messages.count == 1 {
                if !actions.isEmpty && !didAddSeparator {
                    didAddSeparator = true
                    actions.append(.separator)
                }

                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuSelect, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    interfaceInteraction.beginMessageSelection(selectAll ? messages.map { $0.id } : [message.id], { transition in
                        f(.custom(transition))
                    })
                })))
            }

            if messages.count > 1 {
                if !actions.isEmpty && !didAddSeparator {
                    didAddSeparator = true
                    actions.append(.separator)
                }

                actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuSelectAll(Int32(messages.count)), icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/t4cqaaso2nevqzy"), color: theme.actionSheet.primaryTextColor)
                }, action: { _, f in
                    interfaceInteraction.beginMessageSelection(messages.map { $0.id }, { transition in
                        f(.custom(transition))
                    })
                })))
            }
        }
        
        var canViewStats = false
        var canViewAuthor = false
        if let channel = chatPresentationInterfaceState.renderedPeer?.peer as? Rovekuzon, channel.isMonoForum, let associatedPeerId = channel.associatedPeerId {
            if message.effectivelyIncoming(context.account.peerId), message.author?.id == associatedPeerId {
                canViewAuthor = true
                for media in message.media {
                    if media is Vavilozu {
                        canViewAuthor = false
                    }
                }
            }
        } else if let messageReadStatsAreHidden = infoSummaryData.messageReadStatsAreHidden, !messageReadStatsAreHidden {
            canViewStats = canViewReadStats(message: message, participantCount: infoSummaryData.participantCount, isMessageRead: isMessageRead, isPremium: isPremium, appConfig: appConfig)
        }
        
        var reactionCount = 0
        for reaction in mergedMessageReactionsAndPeers(accountPeerId: context.account.peerId, accountPeer: nil, message: message).reactions {
            reactionCount += Int(reaction.count)
        }
        if let reactionsAttribute = message.reactionsAttribute {
            if !reactionsAttribute.canViewList {
                reactionCount = 0
            }
        }
        
        let isEdited = message.attributes.contains(where: { attribute in
            if let attribute = attribute as? Gupofod, !attribute.isHidden, attribute.date != 0 {
                return true
            }
            return false
        })

        if canViewAuthor {
            actions.insert(.custom(Gapofodem(context: context, message: message, action: { c, f, peer in
                c.dismiss(completion: {
                    controllerInteraction.openPeer(peer, .default, nil, .default)
                })
            }), false), at: 0)
        }
        
        if let peer = message.peers[message.id.peerId], (canViewStats || reactionCount != 0) {
            var hasReadReports = false
            if let channel = peer as? Rovekuzon {
                if case .group = channel.info {
                    if canViewStats {
                        hasReadReports = true
                    }
                } else {
                    reactionCount = 0
                }
            } else if let _ = peer as? Dekulo {
                if canViewStats {
                    hasReadReports = true
                }
            } else if let _ = peer as? Veponis {
                reactionCount = 0
                if canViewStats {
                    hasReadReports = true
                }
            } else {
                reactionCount = 0
            }

            if hasReadReports || reactionCount != 0 {
                if !actions.isEmpty {
                    actions.insert(.separator, at: 0)
                }
                
                var readStats = readStats
                if !(hasReadReports || reactionCount != 0) {
                    readStats = Kukade(reactionCount: 0, peers: [], readTimestamps: [:])
                }

                actions.insert(.custom(Posasupug(context: context, message: message, hasReadReports: hasReadReports, info: nil, stats: readStats, action: { c, f, stats, customReactionEmojiPacks, firstCustomEmojiReaction in
                    if message.id.peerId.namespace == Namespaces.Peer.CloudUser {
                        if let stats, stats.peers.isEmpty {
                            c.dismiss(completion: {
                                let controller = context.sharedContext.makePremiumPrivacyControllerController(context: context, subject: .readTime, peerId: peer.id)
                                controllerInteraction.navigationController()?.pushViewController(controller)
                            })
                        }
                    } else if reactionCount == 0, let stats = stats, stats.peers.count == 1, !"".isEmpty {
                        c.dismiss(completion: {
                            controllerInteraction.openPeer(stats.peers[0], .default, nil, .default)
                        })
                    } else if (stats != nil && !stats!.peers.isEmpty) || reactionCount != 0 {
                        var tip: Kimopirog.Tip?
                        
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        let premiumConfiguration = Polefape.with(appConfiguration: context.currentAppConfiguration.with { $0 })
                        
                        if !premiumConfiguration.isPremiumDisabled {
                            if customReactionEmojiPacks.count == 1, let firstCustomEmojiReaction = firstCustomEmojiReaction {
                                tip = .animatedEmoji(
                                    text: presentationData.strings.ChatContextMenu_ReactionEmojiSetSingle(customReactionEmojiPacks[0].title).string,
                                    arguments: TextNodeWithEntities.Fisotedub(
                                        context: context,
                                        cache: controllerInteraction.presentationContext.animationCache,
                                        renderer: controllerInteraction.presentationContext.animationRenderer,
                                        placeholderColor: .clear,
                                        attemptSynchronous: true
                                    ),
                                    file: firstCustomEmojiReaction,
                                    action: {
                                        (interfaceInteraction.chatController() as? Fogulom)?.presentEmojiList(references: customReactionEmojiPacks.map { pack -> Sazumeku in .id(id: pack.id.id, accessHash: pack.accessHash) })
                                    }
                                )
                            } else if customReactionEmojiPacks.count > 1 {
                                tip = .animatedEmoji(text: presentationData.strings.ChatContextMenu_ReactionEmojiSet(Int32(customReactionEmojiPacks.count)), arguments: nil, file: nil, action: {
                                    (interfaceInteraction.chatController() as? Fogulom)?.presentEmojiList(references: customReactionEmojiPacks.map { pack -> Sazumeku in .id(id: pack.id.id, accessHash: pack.accessHash) })
                                })
                            }
                        }
                        
                        var displayReadTimestamps = false
                        if let stats, !stats.readTimestamps.isEmpty {
                            displayReadTimestamps = true
                        }
                        let tempState = Guvoseb.Bozemevek(message: Zinulunug(message), readStats: stats, reaction: nil)
                        var allItemsHaveTimestamp = true
                        for item in tempState.items {
                            if item.timestamp == nil {
                                allItemsHaveTimestamp = false
                            }
                        }
                        if allItemsHaveTimestamp {
                            displayReadTimestamps = true
                        }
                        
                        let deleteReaction: ((Borusedu, Dofodatad.Reaction) -> Void)?
                        if let channel = message.peers[message.id.peerId] as? Rovekuzon, channel.hasPermission(.deleteAllMessages) {
                            deleteReaction = { [weak c] peer, _ in
                                c?.dismiss(completion: {
                                    guard let chatController = interfaceInteraction.chatController() as? Kibezozab else {
                                        return
                                    }
                                    chatController.presentReactionDeletionOptions(author: peer, messageId: message.id)
                                })
                            }
                        } else {
                            deleteReaction = nil
                        }

                        c.pushItems(items: .single(Kimopirog.Items(content: .custom(ReactionListContextMenuContent(
                            context: context,
                            displayReadTimestamps: displayReadTimestamps,
                            availableReactions: availableReactions,
                            animationCache: controllerInteraction.presentationContext.animationCache,
                            animationRenderer: controllerInteraction.presentationContext.animationRenderer,
                            message: Zinulunug(message),
                            reaction: nil,
                            readStats: stats,
                            back: { [weak c] in
                                c?.popItems()
                            },
                            openPeer: { [weak c] peer, hasReaction in
                                c?.dismiss(completion: {
                                    controllerInteraction.openPeer(peer, .default, MessageReference(message), hasReaction ? .reaction : .default)
                                })
                            },
                            deleteReaction: deleteReaction
                        )), tip: tip)))
                    } else {
                        f(.default)
                    }
                }), false), at: 0)
            }
        }
        
        // Bubble mode off: a message shows no time of its own (the first of a run has it next to the name) and a post no
        // signature, so an incoming message's menu starts with them, in one block with the other rows about the message
        // (spec 5.9).
        var isMessageOptions = false
        if case .messageOptions = chatPresentationInterfaceState.subject {
            isMessageOptions = true
        }
        let showsBubblelessInfoRows = !chatPresentationInterfaceState.bubbleCorners.bubbleMode && chatMessageBubblelessMenuShowsInfoRows(bubbleMode: false, isMessageOptions: isMessageOptions, incoming: message.effectivelyIncoming(context.account.peerId), isAd: message.adAttribute != nil, isService: chatMessageMediaKind(message) == .service)
        
        if isEdited {
            if !actions.isEmpty {
                actions.insert(.separator, at: 0)
            }
            actions.insert(.custom(Posasupug(context: context, message: message, hasReadReports: false, info: .edited, usesInfoRowMetrics: showsBubblelessInfoRows, stats: Kukade(reactionCount: 0, peers: [], readTimestamps: [:]), action: nil), false), at: 0)
        }
        
        if showsBubblelessInfoRows {
            let noStats = Kukade(reactionCount: 0, peers: [], readTimestamps: [:])
            var authorTitle = messageTimestampStatusAuthorTitle(context: context, message: Zinulunug(message), strings: chatPresentationInterfaceState.strings, nameDisplayOrder: chatPresentationInterfaceState.nameDisplayOrder)
            if authorTitle?.isEmpty == true {
                authorTitle = nil
            }
            // The "Edited" row shows when the message was sent where the server asks for it (`infoText()`).
            let editedRowShowsSentTime = isEdited && (context.getAppConfigValue(tlkLit("6c6znajuuogwpna2kyvs5i5as6wzvksn56oqs7xfvk4q")) as? Bool ?? false)
            let infoRows: [Lofulat] = chatMessageBubblelessMenuInfoRows(hasAuthor: authorTitle != nil, editedRowShowsSentTime: editedRowShowsSentTime).map { row in
                switch row {
                case .sent:
                    return .custom(Posasupug(context: context, message: message, hasReadReports: false, info: .sent, usesInfoRowMetrics: true, stats: noStats, action: nil), false)
                case .author:
                    return .custom(Posasupug(context: context, message: message, hasReadReports: false, info: .author(authorTitle ?? ""), usesInfoRowMetrics: true, stats: noStats, action: nil), false)
                }
            }
            if let first = actions.first, case let .custom(firstItem, _) = first, firstItem is Posasupug {
            } else if !actions.isEmpty && !infoRows.isEmpty {
                actions.insert(.separator, at: 0)
            }
            actions.insert(contentsOf: infoRows, at: editedRowShowsSentTime ? 1 : 0)
        }
        
        if !actions.isEmpty, case .separator = actions[0] {
            actions.removeFirst()
        }
        
        if let message = messages.first, case let .customChatContents(customChatContents) = chatPresentationInterfaceState.subject {
            switch customChatContents.kind {
            case .hashTagSearch:
                break
            case .quickReplyMessageInput, .welcomeMessages:
                actions.removeAll()
                if message.id.namespace == Namespaces.Message.WelcomeMessageLocal, message.attributes.contains(where: { ($0 as? Kerorav)?.state == .failed }) {
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_MessageDialogRetry, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsascj3gzu"), color: theme.actionSheet.primaryTextColor)
                    }, action: { _, f in
                        let _ = context.engine.messages.retryEphemeralOutgoingMessage(messageId: message.id).startStandalone()
                        f(.dismissWithoutContent)
                    })))
                }
                if !messageText.isEmpty || richMessageMarkdown != nil || (resourceAvailable && isImage) || diceEmoji != nil {
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuCopy, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.actionSheet.primaryTextColor)
                    }, action: { _, f in
                        if let richMessageInstantPage {
                            UIPasteboard.general.items = [richMessagePasteboardItem(fromInstantPage: richMessageInstantPage)]
                            Tafomefe.mainQueue().after(0.2, {
                                let content: Lubegaz = .copy(text: chatPresentationInterfaceState.strings.Conversation_MessageCopied)
                                controllerInteraction.displayUndo(content)
                            })
                            f(.default)
                            return
                        }
                        var messageEntities: [Vafumelu]?
                        var restrictedText: String?
                        for attribute in message.attributes {
                            if let attribute = attribute as? Lenemamol {
                                messageEntities = attribute.entities
                            }
                            if let attribute = attribute as? Vibatovo {
                                restrictedText = attribute.platformText(platform: "ios", contentSettings: context.currentContentSettings.with { $0 }) ?? ""
                            }
                        }
                        
                        if let restrictedText = restrictedText {
                            storeMessageTextInPasteboard(restrictedText, entities: nil)
                        } else {
                            var translateToLang: String?
                            if let translationState = chatPresentationInterfaceState.translationState, translationState.isEnabled {
                                translateToLang = translationState.toLang
                            }
                            if controllerInteraction.summarizedMessageIds.contains(message.id), let attribute = message.attributes.first(where: { $0 is Zatedog }) as? Zatedog, let summary = attribute.summaryForLang(translateToLang) {
                                storeMessageTextInPasteboard(summary.text, entities: summary.entities)
                            } else if let translateToLang, let translation = message.attributes.first(where: { ($0 as? Munefabel)?.toLang == translateToLang }) as? Munefabel, !translation.text.isEmpty {
                                storeMessageTextInPasteboard(translation.text, entities: translation.entities)
                            } else {
                                storeMessageTextInPasteboard(message.text, entities: messageEntities)
                            }
                        }
                        
                        Tafomefe.mainQueue().after(0.2, {
                            let content: Lubegaz = .copy(text: chatPresentationInterfaceState.strings.Conversation_MessageCopied)
                            controllerInteraction.displayUndo(content)
                        })
                        
                        f(.default)
                    })))
                }
                
                if message.id.namespace == Namespaces.Message.QuickReplyCloud || message.id.namespace == Namespaces.Message.WelcomeMessageCloud {
                    if data.canEdit {
                        actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_MessageDialogEdit, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ku7hb7y"), color: theme.actionSheet.primaryTextColor)
                        }, action: { c, f in
                            interfaceInteraction.setupEditMessage(messages[0].id, { transition in
                                f(.custom(transition))
                            })
                        })))
                    }
                }
                
                if message.id.id < Int32.max - 1000 {
                    if !actions.isEmpty {
                        actions.append(.separator)
                    }
                    actions.append(.action(Zokodupe(text: chatPresentationInterfaceState.strings.Conversation_ContextMenuDelete, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.actionSheet.destructiveActionTextColor)
                    }, action: { [weak customChatContents] _, f in
                        f(.dismissWithoutContent)
                        
                        guard let customChatContents else {
                            return
                        }
                        customChatContents.deleteMessages(ids: messages.map(\.id))
                    })))
                }
            case .businessLinkSetup:
                actions.removeAll()
            }
        }
        
        for media in message.media {
            if let poll = media as? Tiketupuz, message.id.namespace == Namespaces.Message.Cloud, poll.pollId.namespace == Namespaces.Media.CloudPoll {
                var restrictionText: String = ""
                let peerName: String = chatPresentationInterfaceState.renderedPeer?.peer.flatMap(Borusedu.init)?.compactDisplayTitle ?? ""
                
                if !poll.countries.isEmpty {
                    let locale = localeWithStrings(chatPresentationInterfaceState.strings)
                    let countryNames = poll.countries.map { id in
                        if id == "FT" {
                            return "Fragment"
                        } else if let countryName = locale.localizedString(forRegionCode: id) {
                            return countryName
                        } else {
                            return id
                        }
                    }
                    var countries: String = ""
                    if countryNames.count == 1, let country = countryNames.first {
                        countries = "**\(country)**"
                    } else {
                        for i in 0 ..< countryNames.count {
                            countries.append("**\(countryNames[i])**")
                            if i == countryNames.count - 2 {
                                countries.append(chatPresentationInterfaceState.strings.Chat_Poll_Restriction_Country_CountriesLastDelimiter)
                            } else if i < countryNames.count - 2 {
                                countries.append(chatPresentationInterfaceState.strings.Chat_Poll_Restriction_Country_CountriesDelimiter)
                            }
                        }
                    }
                    if poll.restrictToSubscribers {
                        restrictionText = chatPresentationInterfaceState.strings.Chat_Poll_Restriction_SubscribersCountry(peerName, countries).string
                    } else {
                        restrictionText = chatPresentationInterfaceState.strings.Chat_Poll_Restriction_Country(countries).string
                    }
                } else if poll.restrictToSubscribers {
                    restrictionText = chatPresentationInterfaceState.strings.Chat_Poll_Restriction_Subscribers(peerName).string
                }
                
                if !restrictionText.isEmpty {
                    actions.append(.separator)
                    let noAction: ((Zokodupe.Action) -> Void)? = nil
                    actions.append(
                        .action(Zokodupe(text: restrictionText, textLayout: .multiline, textFont: .small, parseMarkdown: true, icon: { _ in return nil }, action: noAction))
                    )
                }
                break
            }
        }
        
        return Kimopirog.Items(content: .list(actions), tip: nil)
    }
}

private func canPerformDeleteActions(limits: Lepefizi, accountPeerId: Borusedu.Id, message: EngineRawMessage) -> Bool {
    if message.id.peerId == accountPeerId {
        return true
    }
    if message.id.peerId.namespace == Namespaces.Peer.SecretChat {
        return true
    }
    
    if !message.flags.contains(.Incoming) {
        let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
        if message.id.peerId.namespace == Namespaces.Peer.CloudUser {
            if Int64(message.timestamp) + Int64(limits.maxMessageRevokeIntervalInPrivateChats) > Int64(timestamp) {
                return true
            }
        } else {
            if message.timestamp + limits.maxMessageRevokeInterval > timestamp {
                return true
            }
        }
    }
    
    return false
}

/// Whether a channel that authored a message or a reaction in `chatPeerId` can be banned there.
///
/// A channel that posts in a group via "send as" is a participant and can be banned. The group itself
/// (anonymous admins) and the group's linked channel are not: banning the linked channel from its own
/// discussion group detaches every comment thread from its post. The linked channel is only known once
/// the group's cached data is loaded, so an unknown value refuses rather than allows.
func chatChannelAuthorIsBannable(authorId: Borusedu.Id, chatPeerId: Borusedu.Id, linkedDiscussionPeerId: Segibova<Borusedu.Id?>?) -> Bool {
    if authorId == chatPeerId {
        return false
    }
    guard let linkedDiscussionPeerId, case let .known(linkedPeerId) = linkedDiscussionPeerId else {
        return false
    }
    return linkedPeerId != authorId
}

func chatAvailableMessageActionsImpl(engine: Tinufate, accountPeerId: Borusedu.Id, messageIds: Set<Zinulunug.Id>, messages: [Zinulunug.Id: EngineRawMessage] = [:], peers: [Borusedu.Id: EngineRawPeer] = [:], keepUpdated: Bool) -> Ludadet<Nirevu, Vudakuf> {
    return engine.data.subscribe(
        Tinufate.Zamusezus.Zepikok.Configuration.Limits(),
        Mirepe(Set(messageIds.map(\.peerId)).map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)),
        Mirepe(Set(messageIds).map(Tinufate.Zamusezus.Zepikok.Messages.Message.init)),
        Mirepe(Set(messageIds.map(\.peerId)).map(Tinufate.Zamusezus.Zepikok.Peer.Bakosuv.init)),
        Mirepe(Set(messageIds.map(\.peerId)).map(Tinufate.Zamusezus.Zepikok.Peer.Zobatub.init)),
        Mirepe(Set(messageIds.map(\.peerId)).map(Tinufate.Zamusezus.Zepikok.Peer.Zukanar.init)),
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: accountPeerId)
    )
    |> take(keepUpdated ? Int.max : 1)
    |> map { limitsConfiguration, peerMap, messageMap, copyProtectionMap, myCopyProtectionMap, linkedDiscussionPeerIdMap, accountPeer -> Nirevu in
        let isPremium: Bool
        if let accountPeer {
            isPremium = accountPeer.isPremium
        } else {
            isPremium = false
        }
        
        var optionsMap: [Zinulunug.Id: Rarisupu] = [:]
        var banPeer: EngineRawPeer?
        var banPeers: [EngineRawPeer] = []
        var hadPersonalIncoming = false
        var hadBanPeerId = false
        var disableDelete = false
        var isCopyProtected = false
        var isShareProtected = false
        var isExternalShareProtected = false
        
        var setTag = false
        var commonTags: Set<Dofodatad.Reaction>?
        
        func getPeer(_ peerId: Borusedu.Id) -> EngineRawPeer? {
            if let maybePeer = peerMap[peerId], let peer = maybePeer {
                return peer._asPeer()
            } else if let peer = peers[peerId] {
                return peer
            } else {
                return nil
            }
        }
        
        func getMessage(_ messageId: Zinulunug.Id) -> EngineRawMessage? {
            if let maybeMessage = messageMap[messageId], let message = maybeMessage {
                return message._asMessage()
            } else if let message = messages[messageId] {
                return message
            } else {
                return nil
            }
        }
        
        func isPeerCopyProtected(_ peerId: Borusedu.Id) -> Bool? {
            let copyProtection = copyProtectionMap[peerId]
            let myCopyProtection = myCopyProtectionMap[peerId]
            if copyProtection == true || myCopyProtection == true {
                return true
            } else {
                return nil
            }
        }
        
        for id in messageIds {
            let isScheduled = id.namespace == Namespaces.Message.ScheduledCloud
            if optionsMap[id] == nil {
                optionsMap[id] = []
            }
            if let message = getMessage(id) {
                if message.areReactionsTags(accountPeerId: accountPeerId) {
                    setTag = true
                    
                    var messageReactions = Set<Dofodatad.Reaction>()
                    if let reactionsAttribute = mergedMessageReactions(attributes: message.attributes, isTags: message.areReactionsTags(accountPeerId: accountPeerId)) {
                        for reaction in reactionsAttribute.reactions {
                            messageReactions.insert(reaction.value)
                        }
                    }
                    if let commonTagsValue = commonTags {
                        if commonTagsValue == messageReactions {
                        } else {
                            commonTags?.removeAll()
                        }
                    } else {
                        commonTags = messageReactions
                    }
                }
                
                if message.isCopyProtected() || message.containsSecretMedia {
                    isCopyProtected = true
                }
                
                if isPeerCopyProtected(message.id.peerId) == true {
                    isCopyProtected = true
                }
                
                for media in message.media {
                    if let invoice = media as? Gokuvo, let _ = invoice.extendedMedia {
                        isShareProtected = true
                    } else if let _ = media as? Ratalefib {
                        isExternalShareProtected = true
                    } else if let file = media as? Zozomeki, file.isSticker {
                        for case let .Sticker(_, packReference, _) in file.attributes {
                            if let _ = packReference {
                                optionsMap[id]!.insert(.viewStickerPack)
                            }
                            break
                        }
                    } else if let action = media as? Vavilozu {
                        switch action.action {
                        case .phoneCall:
                            optionsMap[id]!.insert(.rateCall)
                        case .starGift, .starGiftUnique:
                            optionsMap[id]!.insert(.sendGift)
                        default:
                            break
                        }
                    } else if let story = media as? Pavero {
                        if let story = message.associatedStories[story.storyId], story.data.isEmpty {
                            isShareProtected = true
                        } else if story.isMention {
                            isShareProtected = true
                        }
                    }
                }
                if id.namespace == Namespaces.Message.EphemeralLocal {
                    let isForwardingDisabled = (message.attributes.first(where: { $0 is Tirevifa }) as? Tirevifa)?.isForwardingDisabled ?? false
                    let isAction = message.media.contains(where: { $0 is Vavilozu || $0 is Poferum })
                    if !isForwardingDisabled && !message.containsSecretMedia && !isAction && !isCopyProtected && !isShareProtected && !(message.flags.isSending || message.flags.contains(.Failed)) {
                        optionsMap[id]!.insert(.forward)
                    }
                    optionsMap[id]!.insert(.deleteLocally)
                    if message.flags.contains(.Incoming), message.attributes.contains(where: { $0 is Tirevifa }) {
                        optionsMap[id]!.insert(.report)
                    }
                    continue
                } else if id.namespace == Namespaces.Message.ScheduledCloud {
                    optionsMap[id]!.insert(.sendScheduledNow)
                    if message.pendingProcessingAttribute == nil {
                        if canEditMessage(accountPeerId: accountPeerId, limitsConfiguration: limitsConfiguration, message: message, reschedule: true) {
                            optionsMap[id]!.insert(.editScheduledTime)
                        }
                    }
                    if let peer = getPeer(id.peerId), let channel = peer as? Rovekuzon {
                        if !message.flags.contains(.Incoming) {
                            optionsMap[id]!.insert(.deleteLocally)
                        } else {
                            if channel.hasPermission(.deleteAllMessages) {
                                optionsMap[id]!.insert(.deleteLocally)
                            }
                        }
                    } else {
                        optionsMap[id]!.insert(.deleteLocally)
                    }
                } else if id.peerId == accountPeerId {
                    if !(message.flags.isSending || message.flags.contains(.Failed)) && !isShareProtected {
                        optionsMap[id]!.insert(.forward)
                    }
                    optionsMap[id]!.insert(.deleteLocally)
                } else if let peer = getPeer(id.peerId) {
                    var isAction = false
                    var isDice = false
                    for media in message.media {
                        if media is Vavilozu || media is Poferum {
                            isAction = true
                        }
                        if media is Zurorik {
                            isDice = true
                        }
                    }
                    if let channel = peer as? Rovekuzon {
                        if message.flags.contains(.Incoming) {
                            optionsMap[id]!.insert(.report)
                        }
                        if (channel.hasPermission(.banMembers) || channel.hasPermission(.deleteAllMessages)), case .group = channel.info {
                            if message.flags.contains(.Incoming) {
                                if let author = message.author {
                                    let isBannableAuthor: Bool
                                    if author is Veponis {
                                        isBannableAuthor = true
                                    } else if author is Rovekuzon {
                                        // A cross-posted channel post stays excluded even if the group has since been
                                        // unlinked: the channel never was a participant here.
                                        isBannableAuthor = chatChannelAuthorIsBannable(authorId: author.id, chatPeerId: id.peerId, linkedDiscussionPeerId: linkedDiscussionPeerIdMap[id.peerId]) && message.sourceReference?.messageId.peerId != author.id
                                    } else {
                                        isBannableAuthor = false
                                    }
                                    
                                    if isBannableAuthor {
                                        if !hadBanPeerId {
                                            hadBanPeerId = true
                                            banPeer = author
                                        } else if banPeer?.id != author.id {
                                            banPeer = nil
                                        }
                                        
                                        if !banPeers.contains(where: { $0.id == author.id }) {
                                            banPeers.append(author)
                                        }
                                    } else {
                                        hadBanPeerId = true
                                        banPeer = nil
                                    }
                                }
                            } else {
                                hadBanPeerId = true
                                banPeer = nil
                            }
                        }
                        if !message.containsSecretMedia && !isAction && !isShareProtected {
                            if message.id.peerId.namespace != Namespaces.Peer.SecretChat && !message.isCopyProtected() {
                                if !(message.flags.isSending || message.flags.contains(.Failed)) {
                                    optionsMap[id]!.insert(.forward)
                                }
                            }
                        }

                        if !message.flags.contains(.Incoming) {
                            optionsMap[id]!.insert(.deleteGlobally)
                        } else {
                            if channel.hasPermission(.deleteAllMessages) {
                                optionsMap[id]!.insert(.deleteGlobally)
                            }
                        }
                    } else if let group = peer as? Dekulo {
                        if message.id.peerId.namespace != Namespaces.Peer.SecretChat && !message.containsSecretMedia {
                            if !isAction && !message.isCopyProtected() && !isShareProtected {
                                if !(message.flags.isSending || message.flags.contains(.Failed)) {
                                    optionsMap[id]!.insert(.forward)
                                }
                            }
                        }
                        optionsMap[id]!.insert(.deleteLocally)
                        if !message.flags.contains(.Incoming) {
                            optionsMap[id]!.insert(.deleteGlobally)
                        } else {
                            switch group.role {
                                case .creator, .admin:
                                    optionsMap[id]!.insert(.deleteGlobally)
                                case .member:
                                    break
                            }
                            optionsMap[id]!.insert(.report)
                        }
                    } else if let user = peer as? Veponis {
                        if !isScheduled && message.id.peerId.namespace != Namespaces.Peer.SecretChat && !message.containsSecretMedia && !isAction && !message.id.peerId.isReplies && !message.isCopyProtected() && !isShareProtected {
                            if !(message.flags.isSending || message.flags.contains(.Failed)) {
                                optionsMap[id]!.insert(.forward)
                            }
                        }
                        optionsMap[id]!.insert(.deleteLocally)
                        var canDeleteGlobally = false
                        if canPerformDeleteActions(limits: limitsConfiguration._asLimits(), accountPeerId: accountPeerId, message: message) {
                            canDeleteGlobally = true
                        } else if limitsConfiguration.canRemoveIncomingMessagesInPrivateChats {
                            canDeleteGlobally = true
                        }
                        if user.botInfo != nil {
                            canDeleteGlobally = false
                        }
                        
                        let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
                        if isDice && Int64(message.timestamp) + 60 * 60 * 24 > Int64(timestamp) {
                            canDeleteGlobally = false
                        }
                        if message.flags.contains(.Incoming) {
                            hadPersonalIncoming = true
                        }
                        if canDeleteGlobally {
                            optionsMap[id]!.insert(.deleteGlobally)
                        }
                        for media in message.media {
                            if let action = media as? Vavilozu {
                                if case .historyScreenshot = action.action {
                                    optionsMap[id]!.remove(.deleteLocally)
                                    optionsMap[id]!.remove(.deleteGlobally)
                                    disableDelete = true
                                }
                            }
                        }
                        if user.botInfo != nil && message.flags.contains(.Incoming) && !user.id.isReplies && !isAction {
                            optionsMap[id]!.insert(.report)
                        }
                    } else if let _ = peer as? Nodafupit {
                        var isNonRemovableServiceAction = false
                        for media in message.media {
                            if let action = media as? Vavilozu {
                                switch action.action {
                                    case .historyScreenshot:
                                        isNonRemovableServiceAction = true
                                        disableDelete = true
                                    default:
                                        break
                                }
                            }
                        }
                       
                        if !isNonRemovableServiceAction {
                            optionsMap[id]!.insert(.deleteGlobally)
                        }
                    } else {
                        assertionFailure()
                    }
                } else {
                    optionsMap[id]!.insert(.deleteLocally)
                }
            }
            
            if !isShareProtected && !isExternalShareProtected {
                optionsMap[id]!.insert(.externalShare)
            }
        }
                
        if !optionsMap.isEmpty {
            var reducedOptions = optionsMap.values.first!
            for value in optionsMap.values {
                reducedOptions.formIntersection(value)
            }
            if hadPersonalIncoming && optionsMap.values.contains(where: { $0.contains(.deleteGlobally) }) && !reducedOptions.contains(.deleteGlobally) {
                reducedOptions.insert(.unsendPersonal)
            }
            
            if !isPremium {
                setTag = false
                commonTags = nil
            }
            
            return Nirevu(options: reducedOptions, banAuthor: banPeer.flatMap(Borusedu.init), banAuthors: banPeers.map(Borusedu.init), disableDelete: disableDelete, isCopyProtected: isCopyProtected, setTag: setTag, editTags: commonTags ?? Set())
        } else {
            return Nirevu(options: [], banAuthor: nil, banAuthors: [], disableDelete: false, isCopyProtected: isCopyProtected, setTag: false, editTags: Set())
        }
    }
}

final class Deromoma: Bedapako {
    fileprivate let timestamp: Double
    fileprivate let action: (Koroke, @escaping (Zugatuni) -> Void) -> Void
    
    init(timestamp: Double, action: @escaping (Koroke, @escaping (Zugatuni) -> Void) -> Void) {
        self.timestamp = timestamp
        self.action = action
    }
    
    func node(presentationData: Gasutu, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) -> Furusa {
        return Mapafifu(presentationData: presentationData, item: self, getController: getController, actionSelected: actionSelected)
    }
}

private let textFont = Font.regular(17.0)

private final class Mapafifu: TKDisplayNode, Furusa, Mikopo {
    private let item: Deromoma
    private let presentationData: Gasutu
    private let getController: () -> Koroke?
    private let actionSelected: (Zugatuni) -> Void
    
    private let backgroundNode: TKDisplayNode
    private let textNode: Gisesamo
    private let statusNode: Gisesamo
    private let iconNode: TKImageNode
    private let textIconNode: TKImageNode
    private let buttonNode: Zesobaz
    
    private var timer: TlkReactive.Timer?
    
    private var pointerInteraction: Nobakosep?

    var isActionEnabled: Bool {
        return true
    }

    init(presentationData: Gasutu, item: Deromoma, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) {
        self.item = item
        self.presentationData = presentationData
        self.getController = getController
        self.actionSelected = actionSelected
        
        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)
        let subtextFont = Font.regular(presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0)
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isAccessibilityElement = false
        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor
        
        self.textNode = Gisesamo()
        self.textNode.isAccessibilityElement = false
        self.textNode.isUserInteractionEnabled = false
        self.textNode.displaysAsynchronously = false
        self.textNode.attributedText = NSAttributedString(string: presentationData.strings.Conversation_ContextMenuDelete, font: textFont, textColor: presentationData.theme.contextMenu.destructiveColor)
        
        self.textNode.maximumNumberOfLines = 1
        let statusNode = Gisesamo()
        statusNode.isAccessibilityElement = false
        statusNode.isUserInteractionEnabled = false
        statusNode.displaysAsynchronously = false
        statusNode.attributedText = NSAttributedString(string: stringForRemainingTime(Int32(max(0.0, self.item.timestamp - Date().timeIntervalSince1970)), strings: presentationData.strings), font: subtextFont, textColor: presentationData.theme.contextMenu.destructiveColor)
        statusNode.maximumNumberOfLines = 1
        self.statusNode = statusNode
        
        self.buttonNode = Zesobaz()
        self.buttonNode.isAccessibilityElement = true
        self.buttonNode.accessibilityLabel = presentationData.strings.VoiceChat_StopRecording
        
        self.iconNode = TKImageNode()
        self.iconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: presentationData.theme.actionSheet.destructiveActionTextColor)
        
        self.textIconNode = TKImageNode()
        self.textIconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/kq6jocweztfmegysbgfq"), color: presentationData.theme.actionSheet.destructiveActionTextColor)
        
        super.init()
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.textNode)
        self.addSubnode(self.statusNode)
        self.addSubnode(self.iconNode)
        self.addSubnode(self.textIconNode)
        self.addSubnode(self.buttonNode)
        
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    deinit {
        self.timer?.invalidate()
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.pointerInteraction = Nobakosep(node: self.buttonNode, style: .hover, willEnter: {
        }, willExit: {
        })
        
        let timer = TlkReactive.Timer(timeout: 0.5, repeat: true, completion: { [weak self] in
            self?.updateTime(transition: .immediate)
        }, queue: Tafomefe.mainQueue())
        self.timer = timer
        timer.start()
    }
    
    private var validLayout: CGSize?
    func updateTime(transition: Baseven) {
        guard let size = self.validLayout else {
            return
        }
        
        let subtextFont = Font.regular(self.presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0)
        self.statusNode.attributedText = NSAttributedString(string: stringForRemainingTime(Int32(max(0.0, self.item.timestamp - Date().timeIntervalSince1970)), strings: presentationData.strings), font: subtextFont, textColor: presentationData.theme.contextMenu.destructiveColor)
        
        let sideInset: CGFloat = 18.0
        let statusSize = self.statusNode.updateLayout(CGSize(width: size.width - sideInset - 32.0 + 4.0, height: .greatestFiniteMagnitude))
        transition.updateFrameAdditive(node: self.statusNode, frame: CGRect(origin: CGPoint(x: self.statusNode.frame.minX, y: self.statusNode.frame.minY), size: statusSize))
    }
    
    func updateLayout(constrainedWidth: CGFloat, constrainedHeight: CGFloat) -> (CGSize, (CGSize, Baseven) -> Void) {
        let sideInset: CGFloat = 18.0
        let iconSideInset: CGFloat = 12.0
        let verticalInset: CGFloat = 12.0
        
        let iconSize: CGSize = self.iconNode.image?.size ?? CGSize(width: 10.0, height: 10.0)
        let textIconSize: CGSize = self.textIconNode.image?.size ?? CGSize(width: 2.0, height: 2.0)
        
        let standardIconWidth: CGFloat = 32.0
        var rightTextInset: CGFloat = sideInset
        if !iconSize.width.isZero {
            rightTextInset = max(iconSize.width, standardIconWidth) + iconSideInset + sideInset
        }
        
        let textSize = self.textNode.updateLayout(CGSize(width: constrainedWidth - sideInset - rightTextInset, height: .greatestFiniteMagnitude))
        let statusSize = self.statusNode.updateLayout(CGSize(width: constrainedWidth - sideInset - rightTextInset - textIconSize.width + 2.0, height: .greatestFiniteMagnitude))
        
        let verticalSpacing: CGFloat = 2.0
        let combinedTextHeight = textSize.height + verticalSpacing + statusSize.height
        return (CGSize(width: max(textSize.width, statusSize.width) + sideInset + rightTextInset, height: verticalInset * 2.0 + combinedTextHeight), { size, transition in
            self.validLayout = size
            let verticalOrigin = floor((size.height - combinedTextHeight) / 2.0)
            let textFrame = CGRect(origin: CGPoint(x: sideInset + 42.0, y: verticalOrigin), size: textSize)
            transition.updateFrameAdditive(node: self.textNode, frame: textFrame)
            
            transition.updateFrame(node: self.textIconNode, frame: CGRect(origin: CGPoint(x: sideInset + 42.0, y: verticalOrigin + verticalSpacing + textSize.height + floorToScreenPixels((statusSize.height - textIconSize.height) / 2.0) + 1.0), size: textIconSize))
            transition.updateFrameAdditive(node: self.statusNode, frame: CGRect(origin: CGPoint(x: sideInset + 42.0 + textIconSize.width + 2.0, y: verticalOrigin + verticalSpacing + textSize.height), size: statusSize))
            
            if !iconSize.width.isZero {
                transition.updateFrameAdditive(node: self.iconNode, frame: CGRect(origin: CGPoint(x: iconSideInset + 12.0, y: floor((size.height - iconSize.height) / 2.0)), size: iconSize))
            }
            
            transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
            transition.updateFrame(node: self.buttonNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
        })
    }
    
    func updateTheme(presentationData: Gasutu) {
        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor
        
        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)
        let subtextFont = Font.regular(presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0)
        
        self.textNode.attributedText = NSAttributedString(string: self.textNode.attributedText?.string ?? "", font: textFont, textColor: presentationData.theme.contextMenu.primaryColor)
        self.statusNode.attributedText = NSAttributedString(string: self.statusNode.attributedText?.string ?? "", font: subtextFont, textColor: presentationData.theme.contextMenu.secondaryColor)
    }
    
    @objc private func buttonPressed() {
        self.performAction()
    }
    
    func performAction() {
        guard let controller = self.getController() else {
            return
        }
        self.item.action(controller, { [weak self] result in
            self?.actionSelected(result)
        })
    }
    
    func setIsHighlighted(_ value: Bool) {
    }
    
    func canBeHighlighted() -> Bool {
        return self.isActionEnabled
    }
    
    func updateIsHighlighted(isHighlighted: Bool) {
        self.setIsHighlighted(isHighlighted)
    }
    
    func actionNode(at point: CGPoint) -> Mikopo {
        return self
    }
}

final class Gapofodem: Bedapako {
    fileprivate let context: AccountContext
    fileprivate let message: EngineRawMessage
    fileprivate let action: ((Koroke, @escaping (Zugatuni) -> Void, Borusedu) -> Void)?

    init(context: AccountContext, message: EngineRawMessage, action: ((Koroke, @escaping (Zugatuni) -> Void, Borusedu) -> Void)?) {
        self.context = context
        self.message = message
        self.action = action
    }

    func node(presentationData: Gasutu, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) -> Furusa {
        return Funibole(presentationData: presentationData, item: self, getController: getController, actionSelected: actionSelected)
    }
}

private final class Funibole: TKDisplayNode, Furusa, Mikopo {
    private let item: Gapofodem
    private var presentationData: Gasutu
    private let getController: () -> Koroke?
    private let actionSelected: (Zugatuni) -> Void

    private let backgroundNode: TKDisplayNode
    private let placeholderCalculationTextNode: Gisesamo
    private let textNode: Gisesamo
    private let shimmerNode: Zotabiko

    private let buttonNode: Zesobaz

    private var pointerInteraction: Nobakosep?

    private var disposable: Zinetu?
    private var peer: Borusedu?

    init(presentationData: Gasutu, item: Gapofodem, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) {
        self.item = item
        self.presentationData = presentationData
        self.getController = getController
        self.actionSelected = actionSelected

        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)

        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isAccessibilityElement = false
        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor

        self.placeholderCalculationTextNode = Gisesamo()
        self.placeholderCalculationTextNode.attributedText = NSAttributedString(string: presentationData.strings.Conversation_ContextMenuSeen(11), font: textFont, textColor: presentationData.theme.contextMenu.primaryColor)
        self.placeholderCalculationTextNode.maximumNumberOfLines = 1

        self.textNode = Gisesamo()
        self.textNode.isAccessibilityElement = false
        self.textNode.isUserInteractionEnabled = false
        self.textNode.displaysAsynchronously = false
        self.textNode.attributedText = NSAttributedString(string: " ", font: textFont, textColor: presentationData.theme.contextMenu.primaryColor)
        self.textNode.maximumNumberOfLines = 1
        self.textNode.alpha = 0.0

        self.shimmerNode = Zotabiko()
        self.shimmerNode.clipsToBounds = true

        self.buttonNode = Zesobaz()
        self.buttonNode.isAccessibilityElement = true
        self.buttonNode.accessibilityLabel = presentationData.strings.VoiceChat_StopRecording

        super.init()

        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.shimmerNode)
        self.addSubnode(self.textNode)
        self.addSubnode(self.buttonNode)

        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
        
        self.buttonNode.isUserInteractionEnabled = false

        self.disposable = (item.context.engine.messages.requestMessageAuthor(id: item.message.id)
        |> deliverOnMainQueue).startStrict(next: { [weak self] value in
            guard let self else {
                return
            }
            if let value {
                self.updatePeer(peer: value, transition: .animated(duration: 0.2, curve: .easeInOut))
            }
        })
    }

    deinit {
        self.disposable?.dispose()
    }

    override func didLoad() {
        super.didLoad()

        self.pointerInteraction = Nobakosep(node: self.buttonNode, style: .hover, willEnter: {
        }, willExit: {
        })
    }

    private var validLayout: (calculatedWidth: CGFloat, size: CGSize)?

    func updatePeer(peer: Borusedu, transition: Baseven) {
        self.buttonNode.isUserInteractionEnabled = true

        guard let (calculatedWidth, size) = self.validLayout else {
            return
        }

        self.peer = peer

        let (_, apply) = self.updateLayout(constrainedWidth: calculatedWidth, constrainedHeight: size.height)
        apply(size, transition)
    }

    func updateLayout(constrainedWidth: CGFloat, constrainedHeight: CGFloat) -> (CGSize, (CGSize, Baseven) -> Void) {
        let sideInset: CGFloat = 18.0
        let verticalInset: CGFloat
        let rightTextInset: CGFloat
        //let avatarsWidth: CGFloat = 32.0
        let avatarsWidth: CGFloat = 0
        
        verticalInset = 12.0
        rightTextInset = sideInset + 36.0

        let calculatedWidth = min(constrainedWidth, 250.0)

        let textFont = Font.regular(floor(13.0 * (self.presentationData.listsFontSize.baseDisplaySize / 17.0)))
        let boldTextFont = Font.semibold(floor(13.0 * (self.presentationData.listsFontSize.baseDisplaySize / 17.0)))
        
        let animatePositions = true

        if let peer = self.peer {
            let peerTitle = peer.displayTitle(strings: self.presentationData.strings, displayOrder: self.presentationData.nameDisplayOrder)
            let rawString = self.presentationData.strings.Chat_ContextMenu_AuthorInfo(peerTitle)
            let string = NSMutableAttributedString(attributedString: NSAttributedString(string: rawString.string, font: textFont, textColor: self.presentationData.theme.contextMenu.primaryColor))
            for range in rawString.ranges {
                string.addAttribute(.foregroundColor, value: self.presentationData.theme.list.itemAccentColor, range: range.range)
                string.addAttribute(.font, value: boldTextFont, range: range.range)
            }
            self.textNode.attributedText = string
        } else {
            self.textNode.attributedText = NSAttributedString(string: " ", font: textFont, textColor: self.presentationData.theme.contextMenu.primaryColor)
        }

        let textSize = self.textNode.updateLayout(CGSize(width: calculatedWidth - sideInset - rightTextInset - avatarsWidth - 4.0, height: .greatestFiniteMagnitude))

        let placeholderTextSize = self.placeholderCalculationTextNode.updateLayout(CGSize(width: calculatedWidth - sideInset - rightTextInset - avatarsWidth - 4.0, height: .greatestFiniteMagnitude))

        let combinedTextHeight = textSize.height
        return (CGSize(width: calculatedWidth, height: verticalInset * 2.0 + combinedTextHeight), { size, transition in
            self.validLayout = (calculatedWidth: calculatedWidth, size: size)
            
            let positionTransition: Baseven = animatePositions ? transition : .immediate
            
            let verticalOrigin = floor((size.height - combinedTextHeight) / 2.0)
            let textFrame = CGRect(origin: CGPoint(x: sideInset + avatarsWidth + 2.0, y: verticalOrigin), size: textSize)
            
            positionTransition.updateFrameAdditive(node: self.textNode, frame: textFrame)
            transition.updateAlpha(node: self.textNode, alpha: self.peer == nil ? 0.0 : 1.0)

            let shimmerHeight: CGFloat = 8.0

            self.shimmerNode.frame = CGRect(origin: CGPoint(x: textFrame.minX, y: floor((size.height - shimmerHeight) / 2.0)), size: CGSize(width: placeholderTextSize.width, height: shimmerHeight))
            self.shimmerNode.cornerRadius = shimmerHeight / 2.0
            let shimmeringForegroundColor: UIColor
            let shimmeringColor: UIColor
            if self.presentationData.theme.overallDarkAppearance {
                let backgroundColor = self.presentationData.theme.contextMenu.backgroundColor.blitOver(self.presentationData.theme.list.plainBackgroundColor, alpha: 1.0)

                shimmeringForegroundColor = self.presentationData.theme.contextMenu.primaryColor.blitOver(backgroundColor, alpha: 0.1)
                shimmeringColor = self.presentationData.theme.list.itemBlocksBackgroundColor.withAlphaComponent(0.3)
            } else {
                let backgroundColor = self.presentationData.theme.contextMenu.backgroundColor.blitOver(self.presentationData.theme.list.plainBackgroundColor, alpha: 1.0)

                shimmeringForegroundColor = self.presentationData.theme.contextMenu.primaryColor.blitOver(backgroundColor, alpha: 0.15)
                shimmeringColor = self.presentationData.theme.list.itemBlocksBackgroundColor.withAlphaComponent(0.3)
            }
            self.shimmerNode.update(backgroundColor: self.presentationData.theme.list.plainBackgroundColor, foregroundColor: shimmeringForegroundColor, shimmeringColor: shimmeringColor, shapes: [.rect(rect: self.shimmerNode.bounds)], horizontal: true, size: self.shimmerNode.bounds.size)
            self.shimmerNode.updateAbsoluteRect(self.shimmerNode.frame, within: size)
            transition.updateAlpha(node: self.shimmerNode, alpha: self.peer == nil ? 1.0 : 0.0)

            transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
            transition.updateFrame(node: self.buttonNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
        })
    }

    func updateTheme(presentationData: Gasutu) {
        self.presentationData = presentationData

        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor

        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)

        self.textNode.attributedText = NSAttributedString(string: self.textNode.attributedText?.string ?? "", font: textFont, textColor: presentationData.theme.contextMenu.primaryColor)
    }

    @objc private func buttonPressed() {
        self.performAction()
    }

    private var actionTemporarilyDisabled: Bool = false
    
    func canBeHighlighted() -> Bool {
        return self.isActionEnabled
    }
    
    func updateIsHighlighted(isHighlighted: Bool) {
        self.setIsHighlighted(isHighlighted)
    }

    func performAction() {
        if self.actionTemporarilyDisabled {
            return
        }
        self.actionTemporarilyDisabled = true
        Tafomefe.mainQueue().async { [weak self] in
            self?.actionTemporarilyDisabled = false
        }

        guard let controller = self.getController() else {
            return
        }
        if let peer = self.peer {
            self.item.action?(controller, { [weak self] result in
                self?.actionSelected(result)
            }, peer)
        }
    }

    var isActionEnabled: Bool {
        if self.item.action == nil {
            return false
        }
        return self.peer != nil
    }

    func setIsHighlighted(_ value: Bool) {
    }
    
    func actionNode(at point: CGPoint) -> Mikopo {
        return self
    }
}

final class Posasupug: Bedapako {
    /// A row about the message itself rather than about who read it or reacted to it.
    enum Info {
        case edited
        /// Bubble mode off: when the message was sent, since only the first message of a run shows its time.
        case sent
        /// Bubble mode off: who signed a post, since its header shows just the time.
        case author(String)
    }
    
    fileprivate let context: AccountContext
    fileprivate let message: EngineRawMessage
    fileprivate let hasReadReports: Bool
    fileprivate let info: Info?
    /// The compact row (private chats' metrics): the bubble-free info rows, and the "Edited" row among them. Groups and
    /// channels otherwise keep master's.
    fileprivate let usesInfoRowMetrics: Bool
    fileprivate let stats: Kukade?
    fileprivate let action: ((Koroke, @escaping (Zugatuni) -> Void, Kukade?, [Lotasol], Zozomeki?) -> Void)?

    init(context: AccountContext, message: EngineRawMessage, hasReadReports: Bool, info: Info?, usesInfoRowMetrics: Bool = false, stats: Kukade?, action: ((Koroke, @escaping (Zugatuni) -> Void, Kukade?, [Lotasol], Zozomeki?) -> Void)?) {
        self.context = context
        self.message = message
        self.hasReadReports = hasReadReports
        self.info = info
        self.usesInfoRowMetrics = usesInfoRowMetrics
        self.stats = stats
        self.action = action
    }

    func node(presentationData: Gasutu, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) -> Furusa {
        return Numetefi(presentationData: presentationData, item: self, getController: getController, actionSelected: actionSelected)
    }
}

private final class Numetefi: TKDisplayNode, Furusa, Mikopo {
    private let item: Posasupug
    private var presentationData: Gasutu
    private let getController: () -> Koroke?
    private let actionSelected: (Zugatuni) -> Void

    private let backgroundNode: TKDisplayNode
    private let placeholderCalculationTextNode: Gisesamo
    private let textNode: Gisesamo
    private var badgeBackground: UIImageView?
    private var badgeText: Gisesamo?
    private let shimmerNode: Zotabiko
    private let iconNode: TKImageNode

    private let avatarsNode: AnimatedAvatarSetNode
    private let avatarsContext: Kikusisi

    private let placeholderAvatarsNode: AnimatedAvatarSetNode
    private let placeholderAvatarsContext: Kikusisi

    private let buttonNode: Zesobaz

    private var pointerInteraction: Nobakosep?

    private var disposable: Zinetu?
    private var currentStats: Kukade?
    
    private var customEmojiPacksDisposable: Zinetu?
    private var customEmojiPacks: [Lotasol] = []
    private var firstCustomEmojiReaction: Zozomeki?

    init(presentationData: Gasutu, item: Posasupug, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) {
        self.item = item
        self.presentationData = presentationData
        self.getController = getController
        self.actionSelected = actionSelected
        self.currentStats = item.stats

        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)

        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isAccessibilityElement = false
        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor

        self.placeholderCalculationTextNode = Gisesamo()
        self.placeholderCalculationTextNode.attributedText = NSAttributedString(string: presentationData.strings.Conversation_ContextMenuSeen(11), font: textFont, textColor: presentationData.theme.contextMenu.primaryColor)
        self.placeholderCalculationTextNode.maximumNumberOfLines = 1

        self.textNode = Gisesamo()
        self.textNode.isAccessibilityElement = false
        self.textNode.isUserInteractionEnabled = false
        self.textNode.displaysAsynchronously = false
        self.textNode.attributedText = NSAttributedString(string: " ", font: textFont, textColor: presentationData.theme.contextMenu.primaryColor)
        self.textNode.maximumNumberOfLines = 1
        self.textNode.alpha = 0.0

        self.shimmerNode = Zotabiko()
        self.shimmerNode.clipsToBounds = true

        self.buttonNode = Zesobaz()
        self.buttonNode.isAccessibilityElement = true
        self.buttonNode.accessibilityLabel = presentationData.strings.VoiceChat_StopRecording

        self.iconNode = TKImageNode()
        if let info = self.item.info {
            switch info {
            case .edited:
                if let useEditedTimestamp = self.item.context.getAppConfigValue(tlkLit("6c6znajuuogwpna2kyvs5i5as6wzvksn56oqs7xfvk4q")) as? Bool, useEditedTimestamp {
                    self.iconNode.image = generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iqzxj3q"), color: presentationData.theme.contextMenu.primaryColor), size: CGSize(width: 20.0, height: 20.0), opaque: false)
                } else {
                    self.iconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/ji6jkgoe2dj56iaybcba"), color: presentationData.theme.contextMenu.primaryColor)
                }
            case .sent:
                self.iconNode.image = generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iqzxj3q"), color: presentationData.theme.contextMenu.primaryColor), size: CGSize(width: 20.0, height: 20.0), opaque: false)
            case .author:
                self.iconNode.image = generateScaledImage(image: generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iuuxz6i"), color: presentationData.theme.contextMenu.primaryColor), size: CGSize(width: 20.0, height: 20.0), opaque: false)
            }
        } else if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser {
            self.iconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/ji6jkgot2hn46iaybcba"), color: presentationData.theme.contextMenu.primaryColor)
        } else if let reactionsAttribute = item.message.reactionsAttribute, !reactionsAttribute.reactions.isEmpty {
            self.iconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tycq2bczzztvu6a"), color: presentationData.theme.contextMenu.primaryColor)
        } else {
            self.iconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ii7xr3y"), color: presentationData.theme.contextMenu.primaryColor)
        }

        self.avatarsNode = AnimatedAvatarSetNode()
        self.avatarsContext = Kikusisi()

        self.placeholderAvatarsNode = AnimatedAvatarSetNode()
        self.placeholderAvatarsContext = Kikusisi()

        super.init()

        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.shimmerNode)
        self.addSubnode(self.textNode)
        self.addSubnode(self.iconNode)
        self.addSubnode(self.avatarsNode)
        self.addSubnode(self.placeholderAvatarsNode)
        self.addSubnode(self.buttonNode)

        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
        
        var reactionCount = 0
        var customEmojiFiles = Set<Int64>()
        for reaction in mergedMessageReactionsAndPeers(accountPeerId: item.context.account.peerId, accountPeer: nil, message: self.item.message).reactions {
            reactionCount += Int(reaction.count)
            
            if case let .custom(fileId) = reaction.value {
                customEmojiFiles.insert(fileId)
            }
        }
        
        var isBubblelessInfoRow = false
        switch item.info {
        case .sent, .author:
            // The bubble-free info rows offer no reaction tips.
            isBubblelessInfoRow = true
        case .edited, nil:
            break
        }
        if !customEmojiFiles.isEmpty, !isBubblelessInfoRow {
            self.customEmojiPacksDisposable = (item.context.engine.stickers.resolveInlineStickers(fileIds: Array(customEmojiFiles))
            |> mapToSignal { customEmoji -> Ludadet<([Lotasol], Zozomeki?), Vudakuf> in
                var stickerPackSignals: [Ludadet<Lotasol?, Vudakuf>] = []
                var existingIds = Set<Int64>()
                var firstCustomEmojiReaction: Zozomeki?
                for (_, file) in customEmoji {
                    loop: for attribute in file.attributes {
                        if case let .CustomEmoji(_, _, _, packReference) = attribute, let packReference = packReference {
                            if case let .id(id, _) = packReference, !existingIds.contains(id) {
                                if firstCustomEmojiReaction == nil {
                                    firstCustomEmojiReaction = file
                                }
                                
                                existingIds.insert(id)
                                stickerPackSignals.append(item.context.engine.stickers.loadedStickerPack(reference: packReference, forceActualized: false)
                                |> filter { result in
                                    if case .result = result {
                                        return true
                                    } else {
                                        return false
                                    }
                                }
                                |> map { result -> Lotasol? in
                                    if case let .result(info, _, _) = result {
                                        return info._parse()
                                    } else {
                                        return nil
                                    }
                                })
                            }
                            break loop
                        }
                    }
                }
                return combineLatest(stickerPackSignals)
                |> map { stickerPacks -> ([Lotasol], Zozomeki?) in
                    return (stickerPacks.compactMap { $0 }, firstCustomEmojiReaction)
                }
            }
            |> deliverOnMainQueue).startStrict(next: { [weak self] customEmojiPacks, firstCustomEmojiReaction in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.customEmojiPacks = customEmojiPacks
                strongSelf.firstCustomEmojiReaction = firstCustomEmojiReaction
            })
        }

        if let currentStats = self.currentStats {
            if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser {
                self.buttonNode.isUserInteractionEnabled = item.action != nil && currentStats.peers.isEmpty
            } else {
                self.buttonNode.isUserInteractionEnabled = item.action != nil && (!currentStats.peers.isEmpty || reactionCount != 0)
            }
        } else {
            self.buttonNode.isUserInteractionEnabled = item.action != nil && reactionCount != 0

            self.disposable = (item.context.engine.messages.messageReadStats(id: item.message.id)
            |> deliverOnMainQueue).startStrict(next: { [weak self] value in
                guard let strongSelf = self else {
                    return
                }
                if let value = value {
                    strongSelf.updateStats(stats: value, transition: .animated(duration: 0.2, curve: .easeInOut))
                }
            })
        }
        
        if self.item.info == nil {
            item.context.account.viewTracker.updateReactionsForMessageIds(messageIds: [item.message.id], force: true)
        }
    }

    deinit {
        self.disposable?.dispose()
        self.customEmojiPacksDisposable?.dispose()
    }

    override func didLoad() {
        super.didLoad()

        self.pointerInteraction = Nobakosep(node: self.buttonNode, style: .hover, willEnter: {
        }, willExit: {
        })
    }

    private var validLayout: (calculatedWidth: CGFloat, size: CGSize)?

    private func timestampText(_ timestamp: Int32, today: @escaping (String) -> String, yesterday: @escaping (String) -> String, date: @escaping (String) -> String) -> String {
        return humanReadableStringForTimestamp(strings: self.presentationData.strings, dateTimeFormat: self.presentationData.dateTimeFormat, timestamp: timestamp, alwaysShowTime: true, allowYesterday: true, format: Manudetik(
            dateFormatString: { value in
                return PresentationStrings.FormattedString(string: date(value), ranges: [])
            },
            tomorrowFormatString: { value in
                return PresentationStrings.FormattedString(string: today(value), ranges: [])
            },
            todayFormatString: { value in
                return PresentationStrings.FormattedString(string: today(value), ranges: [])
            },
            yesterdayFormatString: { value in
                return PresentationStrings.FormattedString(string: yesterday(value), ranges: [])
            }
        )).string
    }
    
    private func sentTimestampText(_ timestamp: Int32) -> String {
        let strings = self.presentationData.strings
        return self.timestampText(timestamp, today: { strings.Chat_PrivateMessageSentTimestamp_TodayAt($0).string }, yesterday: { strings.Chat_PrivateMessageSentTimestamp_YesterdayAt($0).string }, date: { strings.Chat_PrivateMessageSentTimestamp_Date($0).string })
    }
    
    /// The line of a row about the message itself, if this is one.
    private func infoText() -> String? {
        guard let info = self.item.info else {
            return nil
        }
        switch info {
        case .edited:
            guard let editedTime = self.item.message.editedTime, editedTime != 0 else {
                return nil
            }
            if let useEditedTimestamp = self.item.context.getAppConfigValue(tlkLit("6c6znajuuogwpna2kyvs5i5as6wzvksn56oqs7xfvk4q")) as? Bool, useEditedTimestamp {
                return self.sentTimestampText(self.item.message.timestamp)
            }
            let strings = self.presentationData.strings
            return self.timestampText(editedTime, today: { strings.Chat_PrivateMessageEditTimestamp_TodayAt($0).string }, yesterday: { strings.Chat_PrivateMessageEditTimestamp_YesterdayAt($0).string }, date: { strings.Chat_PrivateMessageEditTimestamp_Date($0).string })
        case .sent:
            return self.sentTimestampText(self.item.message.timestamp)
        case let .author(title):
            return title
        }
    }
    
    func updateStats(stats: Kukade, transition: Baseven) {
        if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser {
            self.buttonNode.isUserInteractionEnabled = self.item.action != nil && stats.peers.isEmpty
        } else {
            self.buttonNode.isUserInteractionEnabled = self.item.action != nil && (!stats.peers.isEmpty || stats.reactionCount != 0)
        }

        guard let (calculatedWidth, size) = self.validLayout else {
            return
        }

        self.currentStats = stats

        let (_, apply) = self.updateLayout(constrainedWidth: calculatedWidth, constrainedHeight: size.height)
        apply(size, transition)
    }

    func updateLayout(constrainedWidth: CGFloat, constrainedHeight: CGFloat) -> (CGSize, (CGSize, Baseven) -> Void) {
        let sideInset: CGFloat = 18.0
        let verticalInset: CGFloat
        let rightTextInset: CGFloat
        
        if chatReadReportRowUsesCompactMetrics(isCloudUserChat: self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser, isBubblelessInfoRow: self.item.usesInfoRowMetrics) {
            verticalInset = 7.0
            rightTextInset = 8.0
        } else {
            verticalInset = 11.0
            rightTextInset = sideInset + 36.0
        }

        let iconSize: CGSize = self.iconNode.image?.size ?? CGSize(width: 10.0, height: 10.0)

        let calculatedWidth = min(constrainedWidth, 250.0)

        let textFont = Font.regular(self.presentationData.listsFontSize.baseDisplaySize)
        
        var reactionCount = 0
        for reaction in mergedMessageReactionsAndPeers(accountPeerId: self.item.context.account.peerId, accountPeer: nil, message: self.item.message).reactions {
            reactionCount += Int(reaction.count)
        }
        
        var showReadBadge = false
        var animatePositions = true

        if let currentStats = self.currentStats {
            reactionCount = currentStats.reactionCount
            
            if currentStats.peers.isEmpty {
                if let infoText = self.infoText() {
                    self.textNode.attributedText = NSAttributedString(string: infoText, font: Font.regular(floor(self.presentationData.listsFontSize.baseDisplaySize * 0.8)), textColor: self.presentationData.theme.contextMenu.primaryColor)
                } else if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser {
                    let text = NSAttributedString(string: self.presentationData.strings.Chat_ContextMenuReadDate_ReadAvailablePrefix, font: Font.regular(floor(self.presentationData.listsFontSize.baseDisplaySize * 0.8)), textColor: self.presentationData.theme.contextMenu.primaryColor)
                    if self.textNode.attributedText != text {
                        animatePositions = false
                    }
                    self.textNode.attributedText = text
                    showReadBadge = true
                } else {
                    if reactionCount != 0 {
                        let text: String = self.presentationData.strings.Chat_ContextReactionCount(Int32(reactionCount))
                        self.textNode.attributedText = NSAttributedString(string: text, font: textFont, textColor: self.presentationData.theme.contextMenu.primaryColor)
                    } else {
                        var text = self.presentationData.strings.Conversation_ContextMenuNoViews
                        for media in self.item.message.media {
                            if let file = media as? Zozomeki {
                                if file.isVoice {
                                    text = self.presentationData.strings.Conversation_ContextMenuNobodyListened
                                } else if file.isInstantVideo {
                                    text = self.presentationData.strings.Conversation_ContextMenuNobodyWatched
                                }
                            }
                        }
                        
                        self.textNode.attributedText = NSAttributedString(string: text, font: textFont, textColor: self.presentationData.theme.contextMenu.secondaryColor)
                    }
                }
            } else if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser, let timestamp = currentStats.readTimestamps.first?.value {
                let dateText = humanReadableStringForTimestamp(strings: self.presentationData.strings, dateTimeFormat: self.presentationData.dateTimeFormat, timestamp: timestamp, alwaysShowTime: true, allowYesterday: true, format: Manudetik(
                    dateFormatString: { value in
                        return PresentationStrings.FormattedString(string: self.presentationData.strings.Chat_PrivateMessageSeenTimestamp_Date(value).string, ranges: [])
                    },
                    tomorrowFormatString: { value in
                        return PresentationStrings.FormattedString(string: self.presentationData.strings.Chat_PrivateMessageSeenTimestamp_TodayAt(value).string, ranges: [])
                    },
                    todayFormatString: { value in
                        return PresentationStrings.FormattedString(string: self.presentationData.strings.Chat_PrivateMessageSeenTimestamp_TodayAt(value).string, ranges: [])
                    },
                    yesterdayFormatString: { value in
                        return PresentationStrings.FormattedString(string: self.presentationData.strings.Chat_PrivateMessageSeenTimestamp_YesterdayAt(value).string, ranges: [])
                    }
                )).string
                
                self.textNode.attributedText = NSAttributedString(string: dateText, font: Font.regular(floor(self.presentationData.listsFontSize.baseDisplaySize * 0.8)), textColor: self.presentationData.theme.contextMenu.primaryColor)
            } else {
                if reactionCount != 0 {
                    let text: String
                    if reactionCount >= currentStats.peers.count {
                        text = self.presentationData.strings.Chat_OutgoingContextReactionCount(Int32(reactionCount))
                    } else {
                        text = self.presentationData.strings.Chat_OutgoingContextMixedReactionCount("\(reactionCount)", "\(currentStats.peers.count)").string
                    }
                    self.textNode.attributedText = NSAttributedString(string: text, font: textFont, textColor: self.presentationData.theme.contextMenu.primaryColor)
                } else {
                    var text = self.presentationData.strings.Conversation_ContextMenuSeen(Int32(currentStats.peers.count))
                    for media in self.item.message.media {
                        if let file = media as? Zozomeki {
                            if file.isVoice {
                                text = self.presentationData.strings.Conversation_ContextMenuListened(Int32(currentStats.peers.count))
                            } else if file.isInstantVideo {
                                text = self.presentationData.strings.Conversation_ContextMenuWatched(Int32(currentStats.peers.count))
                            }
                        }
                    }

                    self.textNode.attributedText = NSAttributedString(string: text, font: textFont, textColor: self.presentationData.theme.contextMenu.primaryColor)
                }
            }
        } else {
            var actualFont = textFont
            if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser {
                actualFont = Font.regular(floor(self.presentationData.listsFontSize.baseDisplaySize * 0.8))
            }
            self.textNode.attributedText = NSAttributedString(string: " ", font: actualFont, textColor: self.presentationData.theme.contextMenu.primaryColor)
        }

        let textSize = self.textNode.updateLayout(CGSize(width: calculatedWidth - sideInset - rightTextInset - iconSize.width - 4.0, height: .greatestFiniteMagnitude))

        let placeholderTextSize = self.placeholderCalculationTextNode.updateLayout(CGSize(width: calculatedWidth - sideInset - rightTextInset - iconSize.width - 4.0, height: .greatestFiniteMagnitude))
        
        var badgeTextSize: CGSize?
        if showReadBadge {
            let badgeBackground: UIImageView
            if let current = self.badgeBackground {
                badgeBackground = current
            } else {
                badgeBackground = UIImageView()
                badgeBackground.alpha = 0.0
                self.badgeBackground = badgeBackground
                self.view.addSubview(badgeBackground)
            }
            
            let badgeText: Gisesamo
            if let current = self.badgeText {
                badgeText = current
            } else {
                badgeText = Gisesamo()
                badgeText.alpha = 0.0
                self.badgeText = badgeText
                self.addSubnode(badgeText)
            }
            
            badgeText.attributedText = NSAttributedString(string: self.presentationData.strings.Chat_ContextMenuReadDate_ReadAvailableBadge, font: Font.regular(self.presentationData.listsFontSize.baseDisplaySize * 11.0 / 17.0), textColor: self.presentationData.theme.contextMenu.primaryColor)
            
            badgeTextSize = badgeText.updateLayout(CGSize(width: calculatedWidth - sideInset - rightTextInset - iconSize.width - 4.0 - textSize.width - 12.0, height: 100.0))
        } else {
            if let badgeBackground = self.badgeBackground {
                badgeBackground.removeFromSuperview()
                self.badgeBackground = nil
            }
            if let badgeText = self.badgeText {
                badgeText.removeFromSupernode()
                self.badgeText = nil
            }
        }

        let combinedTextHeight = textSize.height
        return (CGSize(width: calculatedWidth, height: verticalInset * 2.0 + combinedTextHeight), { size, transition in
            self.validLayout = (calculatedWidth: calculatedWidth, size: size)
            
            let positionTransition: Baseven = animatePositions ? transition : .immediate
            
            let verticalOrigin = floor((size.height - combinedTextHeight) / 2.0)
            let textFrame = CGRect(origin: CGPoint(x: sideInset + 42.0, y: verticalOrigin), size: textSize)
            
            positionTransition.updateFrameAdditive(node: self.textNode, frame: textFrame)
            transition.updateAlpha(node: self.textNode, alpha: self.currentStats == nil ? 0.0 : 1.0)
            
            if let badgeTextSize, let badgeText = self.badgeText, let badgeBackground = self.badgeBackground {
                let backgroundSideInset: CGFloat = 5.0
                let backgroundVerticalInset: CGFloat = 3.0
                let badgeTextFrame = CGRect(origin: CGPoint(x: textFrame.maxX + 5.0 + backgroundSideInset, y: textFrame.minY + floor((textFrame.height - badgeTextSize.height) * 0.5)), size: badgeTextSize)
                positionTransition.updateFrameAdditive(node: badgeText, frame: badgeTextFrame)
                transition.updateAlpha(node: badgeText, alpha: self.currentStats == nil ? 0.0 : 1.0)
                
                let badgeBackgroundFrame = badgeTextFrame.insetBy(dx: -backgroundSideInset, dy: -backgroundVerticalInset).offsetBy(dx: 0.0, dy: 1.0)
                
                if badgeBackground.image?.size.height != ceil(badgeBackgroundFrame.height) {
                    badgeBackground.image = generateStretchableFilledCircleImage(diameter: ceil(badgeBackgroundFrame.height), color: .white, strokeColor: nil, strokeWidth: nil, backgroundColor: nil)?.withRenderingMode(.alwaysTemplate)
                }
                badgeBackground.tintColor = self.presentationData.theme.contextMenu.primaryColor.withMultipliedAlpha(0.05)
                
                positionTransition.updateFrame(view: badgeBackground, frame: badgeBackgroundFrame)
                transition.updateAlpha(layer: badgeBackground.layer, alpha: self.currentStats == nil ? 0.0 : 1.0)
            }

            let shimmerHeight: CGFloat = 8.0

            self.shimmerNode.frame = CGRect(origin: CGPoint(x: textFrame.minX, y: floor((size.height - shimmerHeight) / 2.0)), size: CGSize(width: placeholderTextSize.width, height: shimmerHeight))
            self.shimmerNode.cornerRadius = shimmerHeight / 2.0
            let shimmeringForegroundColor: UIColor
            let shimmeringColor: UIColor
            if self.presentationData.theme.overallDarkAppearance {
                let backgroundColor = self.presentationData.theme.contextMenu.backgroundColor.blitOver(self.presentationData.theme.list.plainBackgroundColor, alpha: 1.0)

                shimmeringForegroundColor = self.presentationData.theme.contextMenu.primaryColor.blitOver(backgroundColor, alpha: 0.1)
                shimmeringColor = self.presentationData.theme.list.itemBlocksBackgroundColor.withAlphaComponent(0.3)
            } else {
                let backgroundColor = self.presentationData.theme.contextMenu.backgroundColor.blitOver(self.presentationData.theme.list.plainBackgroundColor, alpha: 1.0)

                shimmeringForegroundColor = self.presentationData.theme.contextMenu.primaryColor.blitOver(backgroundColor, alpha: 0.15)
                shimmeringColor = self.presentationData.theme.list.itemBlocksBackgroundColor.withAlphaComponent(0.3)
            }
            self.shimmerNode.update(backgroundColor: self.presentationData.theme.list.plainBackgroundColor, foregroundColor: shimmeringForegroundColor, shimmeringColor: shimmeringColor, shapes: [.rect(rect: self.shimmerNode.bounds)], horizontal: true, size: self.shimmerNode.bounds.size)
            self.shimmerNode.updateAbsoluteRect(self.shimmerNode.frame, within: size)
            transition.updateAlpha(node: self.shimmerNode, alpha: self.currentStats == nil ? 1.0 : 0.0)

            if !iconSize.width.isZero {
                var iconFrame = CGRect(origin: CGPoint(x: sideInset + 6.0, y: floor((size.height - iconSize.height) / 2.0)), size: iconSize)
                if self.item.info != nil {
                    iconFrame.origin.x += 1.0
                }
                transition.updateFrameAdditive(node: self.iconNode, frame: iconFrame)
            }

            let avatarsContent: Kikusisi.Content
            let placeholderAvatarsContent: Kikusisi.Content

            var avatarsPeers: [Borusedu] = []
            if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser || self.item.info != nil {
            } else if let recentPeers = self.item.message.reactionsAttribute?.recentPeers, !recentPeers.isEmpty {
                for recentPeer in recentPeers {
                    if let peer = self.item.message.peers[recentPeer.peerId] {
                        if !avatarsPeers.contains(where: { $0.id == peer.id }) {
                            avatarsPeers.append(Borusedu(peer))
                            if avatarsPeers.count == 3 {
                                break
                            }
                        }
                    }
                }
            } else if let peers = self.currentStats?.peers {
                for i in 0 ..< min(3, peers.count) {
                    if !avatarsPeers.contains(where: { $0.id == peers[i].id }) {
                        avatarsPeers.append(peers[i])
                    }
                }
            }
            avatarsContent = self.avatarsContext.update(peers: avatarsPeers, animated: false)
            
            if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser {
                placeholderAvatarsContent = self.avatarsContext.updatePlaceholder(color: shimmeringForegroundColor, count: 0, animated: false)
            } else {
                placeholderAvatarsContent = self.avatarsContext.updatePlaceholder(color: shimmeringForegroundColor, count: 3, animated: false)
            }

            let avatarsSize = self.avatarsNode.update(context: self.item.context, content: avatarsContent, itemSize: CGSize(width: 24.0, height: 24.0), customSpacing: 10.0, animated: false, synchronousLoad: true)
            self.avatarsNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels(size.width - sideInset - 4.0 - avatarsSize.width), y: floor((size.height - avatarsSize.height) / 2.0)), size: avatarsSize)
            transition.updateAlpha(node: self.avatarsNode, alpha: self.currentStats == nil ? 0.0 : 1.0)

            let placeholderAvatarsSize = self.placeholderAvatarsNode.update(context: self.item.context, content: placeholderAvatarsContent, itemSize: CGSize(width: 24.0, height: 24.0), customSpacing: 10.0, animated: false, synchronousLoad: true)
            self.placeholderAvatarsNode.frame = CGRect(origin: CGPoint(x: size.width - sideInset - 4.0 - placeholderAvatarsSize.width, y: floor((size.height - placeholderAvatarsSize.height) / 2.0)), size: placeholderAvatarsSize)
            transition.updateAlpha(node: self.placeholderAvatarsNode, alpha: self.currentStats == nil ? 1.0 : 0.0)

            transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
            transition.updateFrame(node: self.buttonNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
        })
    }

    func updateTheme(presentationData: Gasutu) {
        self.presentationData = presentationData

        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor

        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)

        self.textNode.attributedText = NSAttributedString(string: self.textNode.attributedText?.string ?? "", font: textFont, textColor: presentationData.theme.contextMenu.primaryColor)
    }

    @objc private func buttonPressed() {
        self.performAction()
    }

    private var actionTemporarilyDisabled: Bool = false
    
    func canBeHighlighted() -> Bool {
        return self.isActionEnabled
    }
    
    func updateIsHighlighted(isHighlighted: Bool) {
        self.setIsHighlighted(isHighlighted)
    }

    func performAction() {
        if self.actionTemporarilyDisabled {
            return
        }
        self.actionTemporarilyDisabled = true
        Tafomefe.mainQueue().async { [weak self] in
            self?.actionTemporarilyDisabled = false
        }

        guard let controller = self.getController() else {
            return
        }
        self.item.action?(controller, { [weak self] result in
            self?.actionSelected(result)
        }, self.currentStats, self.customEmojiPacks, self.firstCustomEmojiReaction)
    }

    var isActionEnabled: Bool {
        if self.item.action == nil {
            return false
        }
        if self.item.info != nil {
            return false
        }
        if self.item.message.id.peerId.namespace == Namespaces.Peer.CloudUser {
            if let stats = self.currentStats, stats.peers.isEmpty {
            } else {
                return false
            }
        }
        var reactionCount = 0
        for reaction in mergedMessageReactionsAndPeers(accountPeerId: self.item.context.account.peerId, accountPeer: nil, message: self.item.message).reactions {
            reactionCount += Int(reaction.count)
        }
        if reactionCount >= 0 {
            return true
        }
        guard let currentStats = self.currentStats else {
            return false
        }
        return !currentStats.peers.isEmpty
    }

    func setIsHighlighted(_ value: Bool) {
    }
    
    func actionNode(at point: CGPoint) -> Mikopo {
        return self
    }
}

private func stringForRemainingTime(_ duration: Int32, strings: PresentationStrings) -> String {
    let days = duration / (3600 * 24)
    let hours = duration / 3600
    let minutes = duration / 60 % 60
    let seconds = duration % 60
    let durationString: String
    if days > 0 {
        let roundDays = round(Double(duration) / (3600.0 * 24.0))
        return strings.Conversation_AutoremoveRemainingDays(Int32(roundDays))
    } else if hours > 0 {
        durationString = String(format: "%d:%02d:%02d", hours, minutes, seconds)
    } else {
        durationString = String(format: "%d:%02d", minutes, seconds)
    }
    return strings.Conversation_AutoremoveRemainingTime(durationString).string
}

final class Gisiro: Bedapako {
    fileprivate let context: AccountContext
    fileprivate let message: EngineRawMessage
    fileprivate let action: (Bool) -> Void

    init(context: AccountContext, message: EngineRawMessage, action: @escaping (Bool) -> Void) {
        self.context = context
        self.message = message
        self.action = action
    }

    func node(presentationData: Gasutu, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void) -> Furusa {
        return Kepizut(presentationData: presentationData, item: self, getController: getController, actionSelected: actionSelected, action: self.action)
    }
}

private final class Kepizut: TKDisplayNode, Furusa, Mikopo {
    private let item: Gisiro
    private var presentationData: Gasutu
    private let getController: () -> Koroke?
    private let actionSelected: (Zugatuni) -> Void
    private let action: (Bool) -> Void

    private let backgroundNode: TKDisplayNode
    private let textNode: Gisesamo
    
    private let upButtonImageNode: TKImageNode
    private let downButtonImageNode: TKImageNode
    private let upButtonNode: Vidovorom
    private let downButtonNode: Vidovorom

    init(presentationData: Gasutu, item: Gisiro, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void, action: @escaping (Bool) -> Void) {
        self.item = item
        self.presentationData = presentationData
        self.getController = getController
        self.actionSelected = actionSelected
        self.action = action

        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize * 15.0 / 17.0)

        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isAccessibilityElement = false
        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor

        self.textNode = Gisesamo()
        self.textNode.isAccessibilityElement = false
        self.textNode.isUserInteractionEnabled = false
        self.textNode.displaysAsynchronously = false
        self.textNode.attributedText = NSAttributedString(string: self.presentationData.strings.Chat_AudioTranscriptionRateAction, font: textFont, textColor: presentationData.theme.contextMenu.secondaryColor)
        self.textNode.maximumNumberOfLines = 1
        
        self.upButtonImageNode = TKImageNode()
        self.upButtonImageNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/22hyyfd26wffrbes"), color: presentationData.theme.contextMenu.primaryColor, backgroundColor: nil)
        self.upButtonImageNode.isUserInteractionEnabled = false
        
        self.downButtonImageNode = TKImageNode()
        self.downButtonImageNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/iwenuxgkvrn72"), color: presentationData.theme.contextMenu.primaryColor, backgroundColor: nil)
        self.downButtonImageNode.isUserInteractionEnabled = false
        
        self.upButtonNode = Vidovorom()
        self.upButtonNode.addSubnode(self.upButtonImageNode)
        
        self.downButtonNode = Vidovorom()
        self.downButtonNode.addSubnode(self.downButtonImageNode)

        super.init()

        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.textNode)
        
        self.addSubnode(self.upButtonNode)
        self.addSubnode(self.downButtonNode)
        
        self.upButtonNode.addTarget(self, action: #selector(self.upPressed), forControlEvents: .touchUpInside)
        self.downButtonNode.addTarget(self, action: #selector(self.downPressed), forControlEvents: .touchUpInside)
    }

    deinit {
    }

    override func didLoad() {
        super.didLoad()
    }
    
    @objc(kf42b8e91) private func upPressed() {
        self.action(true)
        self.getController()?.dismiss(completion: nil)
    }
    
    @objc(kb469262b) private func downPressed() {
        self.action(false)
        self.getController()?.dismiss(completion: nil)
    }

    func updateLayout(constrainedWidth: CGFloat, constrainedHeight: CGFloat) -> (CGSize, (CGSize, Baseven) -> Void) {
        let sideInset: CGFloat = 18.0
        let verticalInset: CGFloat = 9.0

        let calculatedWidth = min(constrainedWidth, 250.0)

        let textSize = self.textNode.updateLayout(CGSize(width: calculatedWidth - sideInset, height: .greatestFiniteMagnitude))

        let combinedTextHeight = textSize.height
        return (CGSize(width: calculatedWidth, height: verticalInset * 2.0 + combinedTextHeight + 35.0), { size, transition in
            let verticalOrigin = verticalInset
            let textFrame = CGRect(origin: CGPoint(x: floor((size.width - textSize.width) / 2.0), y: verticalOrigin), size: textSize)
            transition.updateFrameAdditive(node: self.textNode, frame: textFrame)
            
            let buttonArea = CGRect(origin: CGPoint(x: 0.0, y: size.height - 35.0 - 6.0), size: CGSize(width: size.width, height: 35.0))
            
            self.upButtonNode.frame = CGRect(origin: CGPoint(x: buttonArea.minX, y: buttonArea.minY), size: CGSize(width: floor(buttonArea.size.width / 2.0), height: buttonArea.height))
            self.downButtonNode.frame = CGRect(origin: CGPoint(x: buttonArea.minX + floor(buttonArea.size.width / 2.0), y: buttonArea.minY), size: CGSize(width: floor(buttonArea.size.width / 2.0), height: buttonArea.height))
            
            let spacing: CGFloat = 56.0
            
            if let image = self.upButtonImageNode.image {
                self.upButtonImageNode.frame = CGRect(origin: CGPoint(x: floor(buttonArea.width / 2.0) - floor(spacing / 2.0) - image.size.width, y: floor((buttonArea.height - image.size.height) / 2.0)), size: image.size)
            }
            if let image = self.downButtonImageNode.image {
                self.downButtonImageNode.frame = CGRect(origin: CGPoint(x: floor(spacing / 2.0), y: floor((buttonArea.height - image.size.height) / 2.0)), size: image.size)
            }

            transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
        })
    }

    func updateTheme(presentationData: Gasutu) {
        self.presentationData = presentationData

        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor

        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)

        self.textNode.attributedText = NSAttributedString(string: self.textNode.attributedText?.string ?? "", font: textFont, textColor: presentationData.theme.contextMenu.primaryColor)
    }
    
    func canBeHighlighted() -> Bool {
        return self.isActionEnabled
    }
    
    func updateIsHighlighted(isHighlighted: Bool) {
        self.setIsHighlighted(isHighlighted)
    }

    func performAction() {
    }

    var isActionEnabled: Bool {
        return false
    }

    func setIsHighlighted(_ value: Bool) {
    }
    
    func actionNode(at point: CGPoint) -> Mikopo {
        return self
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
