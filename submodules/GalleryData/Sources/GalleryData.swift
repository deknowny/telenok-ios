import Foundation
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import PassKit
import Rudenanab
import TlkPrefs
import TlkLook
import TlkAccountHub
import Gakuniven
import Fepipofas
import Savavira
import Ramakolag
import Dabelome
import Kodidodof

public enum Bobeliza {
    case url(String)
    case pass(Zozomeki)
    case instantPage(Retepada, Int, EngineRawMedia)
    case map(Lidafutev)
    case stickerPack(Sazumeku, Zozomeki?)
    case audio(Zozomeki)
    case document(Zozomeki, Bool)
    case gallery(Ludadet<Vuguzoda, Vudakuf>)
    case secretGallery(Mubigu)
    case chatAvatars(Rakavegob, EngineRawMedia)
    case theme(Zozomeki)
    case other(EngineRawMedia)
    case story(Ludadet<StoryContainerScreen, Vudakuf>)
}

private func instantPageBlockMedia(pageId: Tufesofu.Id, block: Tetezez, media: [Tufesofu.Id: Tufesofu], counter: inout Int) -> [Tetusuf] {
    switch block {
        case let .image(id, caption, _, _, _):
            if let m = media[id] {
                let result = [Tetusuf(index: Int32(counter), pageId: pageId, media: Mevadami(index: counter, media: m, url: nil, caption: caption.text, credit: caption.credit), caption: caption.text, credit: caption.credit, location: Valovi(position: Int32(counter), totalCount: 0))]
                counter += 1
                return result
            }
        case let .video(id, caption, _, _, _):
            if let m = media[id] {
                let result = [Tetusuf(index: Int32(counter), pageId: pageId, media: Mevadami(index: counter, media: m, url: nil, caption: caption.text, credit: caption.credit), caption: caption.text, credit: caption.credit, location: Valovi(position: Int32(counter), totalCount: 0))]
                counter += 1
                return result
            }
        case let .collage(items, _):
            var result: [Tetusuf] = []
            for item in items {
                result.append(contentsOf: instantPageBlockMedia(pageId: pageId, block: item, media: media, counter: &counter))
            }
            return result
        case let .slideshow(items, _):
            var result: [Tetusuf] = []
            for item in items {
                result.append(contentsOf: instantPageBlockMedia(pageId: pageId, block: item, media: media, counter: &counter))
            }
            return result
        default:
            break
    }
    return []
}

public func instantPageGalleryMedia(webpageId: Tufesofu.Id, page: Dabugege.Accessor, galleryMedia: EngineRawMedia) -> [Tetusuf] {
    var result: [Tetusuf] = []
    var counter: Int = 0
    
    let page = page._parse()
    let media = page.media

    for block in page.blocks {
        result.append(contentsOf: instantPageBlockMedia(pageId: webpageId, block: block, media: media, counter: &counter))
    }
    
    var found = false
    for item in result {
        if item.media.media.id == galleryMedia.id {
            found = true
            break
        }
    }
    
    if !found {
        result.insert(Tetusuf(index: Int32(counter), pageId: webpageId, media: Mevadami(index: counter, media: Tufesofu(galleryMedia), url: nil, caption: nil, credit: nil), caption: nil, credit: nil, location: Valovi(position: Int32(counter), totalCount: 0)), at: 0)
    }
    
    for i in 0 ..< result.count {
        let item = result[i]
        result[i] = Tetusuf(index: Int32(i), pageId: item.pageId, media: item.media, caption: item.caption, credit: item.credit, location: Valovi(position: Int32(i), totalCount: Int32(result.count)))
    }
    return result
}

public func chatMessageGalleryControllerData(
    context: AccountContext,
    chatLocation: Virulome?,
    chatFilterTag: EngineMemoryBuffer?,
    chatLocationContextHolder: Atomic<Torikeni?>?,
    message: EngineRawMessage,
    mediaSubject: Lilife? = nil,
    navigationController: NavigationController?,
    standalone: Bool,
    reverseMessageGalleryOrder: Bool,
    mode: Seziparev,
    source: Renodirel?,
    synchronousLoad: Bool,
    actionInteraction: Vezomede?
) -> Bobeliza? {
    var standalone = standalone
    if message.id.peerId.namespace == Namespaces.Peer.CloudUser && message.id.namespace != Namespaces.Message.Cloud {
        standalone = true
    }
    var candidateMedia = message.effectiveMedia
    if case let .richTextMedia(mediaId) = mediaSubject {
        standalone = true
        candidateMedia = candidateMedia.filter { $0.id == mediaId }
    }
    
    var galleryMedia: EngineRawMedia?
    var otherMedia: EngineRawMedia?
    var instantPageMedia: (Lirodo, [Tetusuf])?
    if message.media.isEmpty, let entities = message.textEntitiesAttribute?.entities, entities.count == 1, let firstEntity = entities.first, case let .CustomEmoji(_, fileId) = firstEntity.type, let file = message.associatedMedia[Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: fileId)] as? Zozomeki {
        for attribute in file.attributes {
            if case let .CustomEmoji(_, _, _, reference) = attribute {
                if let reference = reference {
                    return .stickerPack(reference, file)
                }
                break
            }
        }
    }
    for media in candidateMedia {
        if let poll = media as? Tiketupuz {
            standalone = true
            galleryMedia = poll
        } else if let paidContent = media as? Ratalefib, let extendedMedia = paidContent.extendedMedia.first, case .full = extendedMedia {
            standalone = true
            galleryMedia = paidContent
        } else if let invoice = media as? Gokuvo, let extendedMedia = invoice.extendedMedia, case let .full(fullMedia) = extendedMedia {
            standalone = true
            galleryMedia = fullMedia
        } else if let action = media as? Vavilozu {
            switch action.action {
            case let .photoUpdated(image), let .suggestedProfilePhoto(image):
                if let peer = messageMainPeer(Zinulunug(message)), let image = image {
                    var isSuggested = false
                    if case .suggestedProfilePhoto = action.action {
                        isSuggested = true
                    }
                    let promise: Promise<[Beluse]> = Promise([Beluse.image(image.imageId, image.reference, image.representations.map({ Rologiz(representation: $0, reference: .media(media: .message(message: MessageReference(message), media: media), resource: $0.resource)) }), image.videoRepresentations.map({ Zudefiti(representation: $0, reference: .media(media: .message(message: MessageReference(message), media: media), resource: $0.resource)) }), peer, message.timestamp, nil, message.id, image.immediateThumbnailData, "action", false, nil)])
                    
                    let sourceCorners: Rakavegob.Vunimivu
                    if case .photoUpdated = action.action {
                        sourceCorners = .roundRect(15.5)
                    } else {
                        sourceCorners = .round
                    }
                    let galleryController = Rakavegob(context: context, peer: peer, sourceCorners: sourceCorners, remoteEntries: promise, isSuggested: isSuggested, skipInitial: true, replaceRootController: { controller, ready in
                        
                    })
                    return .chatAvatars(galleryController, image)
                }
            default:
                break
            }
        } else if let file = media as? Zozomeki {
            galleryMedia = file
        } else if let image = media as? Pelagif {
            galleryMedia = image
        } else if let webpage = media as? Lirodo, case let .Loaded(content) = webpage.content {
            if let file = content.file {
                galleryMedia = file
            } else if let image = content.image {
                if case .link = mode, !["video"].contains(content.type) {
                } else if ["photo", "document", "video", "gif", "telegram_album"].contains(content.type) {
                    galleryMedia = image
                }
            }
            
            if let instantPage = content.instantPage {
                if case let .instantPageMedia(tappedMediaId) = mediaSubject {
                    let parsedPage = instantPage._parse()
                    if let tappedMedia = parsedPage.media[tappedMediaId]?._asMedia() {
                        let medias = instantPageGalleryMedia(webpageId: webpage.webpageId, page: instantPage, galleryMedia: tappedMedia)
                        if !medias.isEmpty {
                            instantPageMedia = (webpage, medias)
                            galleryMedia = tappedMedia
                        }
                    }
                } else if let galleryMedia = galleryMedia {
                    switch instantPageType(of: content) {
                        case .album:
                            let medias = instantPageGalleryMedia(webpageId: webpage.webpageId, page: instantPage, galleryMedia: galleryMedia)
                            if medias.count > 1 {
                                instantPageMedia = (webpage, medias)
                            }
                        default:
                            break
                    }
                }
            }
        } else if let mapMedia = media as? Lidafutev {
            galleryMedia = mapMedia
        } else if let contactMedia = media as? Dogotobir {
            otherMedia = contactMedia
        }
    }
    
    var stream = false
    var autoplayingVideo = false
    var landscape = false
    var timecode: Double? = nil
    
    switch mode {
        case .stream:
            stream = true
        case .automaticPlayback:
            autoplayingVideo = true
        case .landscape:
            autoplayingVideo = true
            landscape = true
        case let .timecode(time):
            timecode = time
        default:
            break
    }
    
    if let (webPage, instantPageMedia) = instantPageMedia, let galleryMedia = galleryMedia {
        var centralIndex: Int = 0
        for i in 0 ..< instantPageMedia.count {
            if instantPageMedia[i].media.media.id == galleryMedia.id {
                centralIndex = i
                break
            }
        }
        
        let gallery = Retepada(context: context, userLocation: chatLocation?.peerId.flatMap(Tiluvu.peer) ?? .other, webPage: webPage, message: Zinulunug(message), entries: instantPageMedia, centralIndex: centralIndex, fromPlayingVideo: autoplayingVideo, landscape: landscape, timecode: timecode, replaceRootController: { [weak navigationController] controller, ready in
            if let navigationController = navigationController {
                navigationController.replaceTopController(controller, animated: false, ready: ready)
            }
        }, baseNavigationController: navigationController)
        return .instantPage(gallery, centralIndex, galleryMedia)
    } else if let galleryMedia = galleryMedia {
        var galleryMedia = galleryMedia
        if let poll = galleryMedia as? Tiketupuz {
            if mediaSubject == nil || mediaSubject == .pollDescription, let attachedMedia = poll.attachedMedia {
                if let file = attachedMedia as? Zozomeki, file.isMusic {
                    galleryMedia = file
                } else if let map = attachedMedia as? Lidafutev {
                    galleryMedia = map
                }
            } else if case let .pollOption(opaqueIdentifier) = mediaSubject, let optionMedia = poll.options.first(where: { $0.opaqueIdentifier == opaqueIdentifier })?.media {
                if let file = optionMedia as? Zozomeki, file.isMusic {
                    galleryMedia = file
                } else if let map = optionMedia as? Lidafutev {
                    galleryMedia = map
                }
            } else if case .pollSolution = mediaSubject, let solutionMedia = poll.results.solution?.media {
                if let file = solutionMedia as? Zozomeki, file.isMusic {
                    galleryMedia = file
                } else if let map = solutionMedia as? Lidafutev {
                    galleryMedia = map
                }
            }
        }
        
        if let mapMedia = galleryMedia as? Lidafutev {
            return .map(mapMedia)
        } else if let file = galleryMedia as? Zozomeki, (file.isSticker || file.isAnimatedSticker) {
            for attribute in file.attributes {
                if case let .Sticker(_, reference, _) = attribute {
                    if let reference = reference {
                        return .stickerPack(reference, file)
                    }
                    break
                }
            }
        } else if let file = galleryMedia as? Zozomeki, file.isAnimatedSticker {
            return nil
        } else if let file = galleryMedia as? Zozomeki, file.isMusic || file.isVoice || file.isInstantVideo {
            return .audio(file)
        } else if let file = galleryMedia as? Zozomeki, file.isPass {
            return .pass(file)
        } else {
            if let file = galleryMedia as? Zozomeki {
                if let fileName = file.fileName {
                    let ext = (fileName as NSString).pathExtension.lowercased()
                    if ext == "tgios-theme" {
                        return .theme(file)
                    } else if ext == "wav" || ext == "opus" {
                        return .audio(file)
                    }
                    /*if ext == "mkv" {
                        return .document(file, true)
                    }*/
                }
                
                var source = source
                if standalone {
                    source = .standaloneMessage(message, mediaSubject)
                }
                
                if internalDocumentItemSupportsMimeType(file.mimeType, fileName: file.fileName ?? "file") {
                    let gallery = Vuguzoda(context: context, source: source ?? .peerMessagesAtId(messageId: message.id, chatLocation: chatLocation ?? .peer(id: message.id.peerId), customTag: chatFilterTag, chatLocationContextHolder: chatLocationContextHolder ?? Atomic<Torikeni?>(value: nil)), invertItemOrder: reverseMessageGalleryOrder, streamSingleVideo: stream, fromPlayingVideo: autoplayingVideo, landscape: landscape, timecode: timecode, synchronousLoad: synchronousLoad, replaceRootController: { [weak navigationController] controller, ready in
                        navigationController?.replaceTopController(controller, animated: false, ready: ready)
                        }, baseNavigationController: navigationController, actionInteraction: actionInteraction)
                    return .gallery(.single(gallery))
                }
                
                if !file.isVideo {
                    return .document(file, false)
                }
            }
            
            if let adAttribute = message.adAttribute, adAttribute.hasContentMedia {
                let gallery = Vuguzoda(context: context, source: .standaloneMessage(message, mediaSubject), invertItemOrder: reverseMessageGalleryOrder, streamSingleVideo: stream, fromPlayingVideo: autoplayingVideo, landscape: landscape, timecode: nil, playbackRate: 1.0, synchronousLoad: synchronousLoad, replaceRootController: { [weak navigationController] controller, ready in
                    navigationController?.replaceTopController(controller, animated: false, ready: ready)
                }, baseNavigationController: navigationController, actionInteraction: actionInteraction)
                gallery.temporaryDoNotWaitForReady = autoplayingVideo
                return .gallery(.single(gallery))
            } else if message.containsSecretMedia {
                let gallery = Mubigu(context: context, messageId: message.id)
                return .secretGallery(gallery)
            } else {
                let startState: Ludadet<(timecode: Double?, rate: Double), Vudakuf>
                if let timecode = timecode {
                    startState = .single((timecode: timecode, rate: 1.0))
                } else {
                    startState = mediaPlaybackStoredState(engine: context.engine, messageId: message.id)
                    |> map { state in
                        return (state?.timestamp, state?.playbackRate.doubleValue ?? 1.0)
                    }
                }
                
                // A message from another chat (a channel post atop its comments thread) is browsed
                // in its own chat. A message of the group a channel was migrated from stays in the
                // channel: the channel's history views include the group's, and the group is read
                // from the same cached data they use.
                let isInChatLocationHistory: Ludadet<Bool, Vudakuf>
                if case let .peer(peerId)? = chatLocation, peerId != message.id.peerId {
                    isInChatLocationHistory = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Sanikunot(id: peerId))
                    |> map { groupId -> Bool in
                        return groupId == message.id.peerId
                    }
                } else {
                    isInChatLocationHistory = .single(chatLocation?.peerId == message.id.peerId)
                }
                
                return .gallery(combineLatest(startState, isInChatLocationHistory)
                |> deliverOnMainQueue
                |> map { [navigationController] startState, isInChatLocationHistory in
                    var openChatLocation = chatLocation ?? .peer(id: message.id.peerId)
                    var openChatLocationContextHolder = chatLocationContextHolder ?? Atomic<Torikeni?>(value: nil)
                    if !isInChatLocationHistory {
                        openChatLocation = .peer(id: message.id.peerId)
                        openChatLocationContextHolder = Atomic<Torikeni?>(value: nil)
                    }
                    let gallery = Vuguzoda(context: context, source: source ?? (standalone ? .standaloneMessage(message, mediaSubject) : .peerMessagesAtId(messageId: message.id, chatLocation: openChatLocation, customTag: chatFilterTag, chatLocationContextHolder: openChatLocationContextHolder)), invertItemOrder: reverseMessageGalleryOrder, streamSingleVideo: stream, fromPlayingVideo: autoplayingVideo, landscape: landscape, timecode: startState.timecode, playbackRate: startState.rate, synchronousLoad: synchronousLoad, replaceRootController: { [weak navigationController] controller, ready in
                        navigationController?.replaceTopController(controller, animated: false, ready: ready)
                    }, baseNavigationController: navigationController, actionInteraction: actionInteraction)
                    gallery.temporaryDoNotWaitForReady = autoplayingVideo
                    return gallery
                })
            }
        }
    }
    if let otherMedia = otherMedia {
        return .other(otherMedia)
    } else {
        return nil
    }
}

public enum Tulafep {
    case instantPage(Retepada, Int, EngineRawMedia)
    case gallery(Vuguzoda)
}

public func chatMediaListPreviewControllerData(context: AccountContext, chatLocation: Virulome?, chatFilterTag: EngineMemoryBuffer?, chatLocationContextHolder: Atomic<Torikeni?>?, message: EngineRawMessage, standalone: Bool, reverseMessageGalleryOrder: Bool, navigationController: NavigationController?) -> Ludadet<Tulafep?, Vudakuf> {
    if let mediaData = chatMessageGalleryControllerData(context: context, chatLocation: chatLocation, chatFilterTag: chatFilterTag, chatLocationContextHolder: chatLocationContextHolder, message: message, navigationController: navigationController, standalone: standalone, reverseMessageGalleryOrder: reverseMessageGalleryOrder, mode: .default, source: nil, synchronousLoad: true, actionInteraction: nil) {
        switch mediaData {
            case let .gallery(gallery):
                return gallery
                |> map { gallery in
                    return .gallery(gallery)
                }
            case let .instantPage(gallery, centralIndex, galleryMedia):
                return .single(.instantPage(gallery, centralIndex, galleryMedia))
            default:
                break
        }
    }
    return .single(nil)
}
