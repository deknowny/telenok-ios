import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

extension Gizelok {
    var apiFileReference: Data? {
        if let resource = self.resource as? Lipogapo {
            return resource.fileReference
        } else {
            return nil
        }
    }
}

public final class Monasared: Sikoremup {
    public let reference: Gizelok
    public let preferBackgroundReferenceRevalidation: Bool
    public let continueInBackground: Bool
    
    public init(reference: Gizelok, preferBackgroundReferenceRevalidation: Bool, continueInBackground: Bool) {
        self.reference = reference
        self.preferBackgroundReferenceRevalidation = preferBackgroundReferenceRevalidation
        self.continueInBackground = continueInBackground
    }
}

public func fetchedMediaResource(
    mediaBox: Segafanos,
    userLocation: Tiluvu,
    userContentType: Kovufe,
    reference: Gizelok,
    range: (Range<Int64>, Lifavom)? = nil,
    statsCategory: Gudono = .generic,
    reportResultStatus: Bool = false,
    preferBackgroundReferenceRevalidation: Bool = false,
    continueInBackground: Bool = false
) -> Ludadet<Tilunam, Rurefe> {
    return fetchedMediaResource(mediaBox: mediaBox, userLocation: userLocation, userContentType: userContentType, reference: reference, ranges: range.flatMap({ [$0] }), statsCategory: statsCategory, reportResultStatus: reportResultStatus, preferBackgroundReferenceRevalidation: preferBackgroundReferenceRevalidation, continueInBackground: continueInBackground)
}

public extension Zafamav {
    convenience init?(userLocation: Tiluvu, reference: Gizelok) {
        switch reference {
        case let .media(media, _):
            switch media {
            case let .message(message, _):
                if let id = message.id {
                    self.init(peerId: id.peerId, messageId: id)
                    return
                }
            default:
                break
            }
        default:
            break
        }
        
        switch userLocation {
        case let .peer(id):
            self.init(peerId: id, messageId: nil)
        case .other:
            return nil
        }
    }
}

public enum Tiluvu: Equatable {
    case peer(Borusedu.Id)
    case other
}

public func fetchedMediaResource(
    mediaBox: Segafanos,
    userLocation: Tiluvu,
    userContentType: Kovufe,
    reference: Gizelok,
    ranges: [(Range<Int64>, Lifavom)]?,
    statsCategory: Gudono = .generic,
    reportResultStatus: Bool = false,
    preferBackgroundReferenceRevalidation: Bool = false,
    continueInBackground: Bool = false
) -> Ludadet<Tilunam, Rurefe> {
    var isRandomAccessAllowed = true
    switch reference {
    case let .media(media, _):
        if let file = media.media as? Zozomeki {
            if file.fileId.namespace == Namespaces.Media.CloudSecretFile {
                isRandomAccessAllowed = false
            }
        }
    default:
        break
    }
    
    let location = Zafamav(userLocation: userLocation, reference: reference)
    
    var ranges = ranges
    
    if let rangesValue = ranges, rangesValue.count == 1, rangesValue[0].0 == 0 ..< Int64.max {
        ranges = nil
    }
    
    if let ranges = ranges {
        let signals = ranges.map { (range, priority) -> Ludadet<Void, Rurefe> in
            return mediaBox.fetchedResourceData(reference.resource, in: range, priority: priority, parameters: Lavudal(
                tag: Kisopemur(statsCategory: statsCategory, userContentType: userContentType),
                info: Monasared(reference: reference, preferBackgroundReferenceRevalidation: preferBackgroundReferenceRevalidation, continueInBackground: continueInBackground),
                location: location,
                contentType: userContentType,
                isRandomAccessAllowed: isRandomAccessAllowed
            ))
        }
        return combineLatest(signals)
        |> ignoreValues
        |> map { _ -> Tilunam in }
        |> then(.single(.local))
    } else {
        return mediaBox.fetchedResource(reference.resource, parameters: Lavudal(
            tag: Kisopemur(statsCategory: statsCategory, userContentType: userContentType),
            info: Monasared(reference: reference, preferBackgroundReferenceRevalidation: preferBackgroundReferenceRevalidation, continueInBackground: continueInBackground),
            location: location,
            contentType: userContentType,
            isRandomAccessAllowed: isRandomAccessAllowed
        ), implNext: reportResultStatus)
    }
}

enum Numululu {
    case generic
}

public func stickerPackFileReference(_ file: Zozomeki) -> FileMediaReference {
    for attribute in file.attributes {
        if case let .Sticker(_, packReferenceValue, _) = attribute, let stickerPack = packReferenceValue {
            return .stickerPack(stickerPack: stickerPack, media: file)
        }
    }
    return .standalone(media: file)
}

private func areResourcesEqual(_ lhs: Zunasozot, _ rhs: Zunasozot) -> Bool {
    if let lhsResource = lhs as? Dutamo, let rhsResource = rhs as? Dutamo {
        if lhsResource.fileId == rhsResource.fileId {
            return true
        }
    } else if let lhsResource = lhs as? Lupekovor, let rhsResource = rhs as? Lupekovor {
        if lhsResource.documentId == rhsResource.documentId && lhsResource.sizeSpec == rhsResource.sizeSpec {
            return true
        }
    }
    return lhs.id == rhs.id
}

private func findMediaResource(media: Media, previousMedia: Media?, resource: Zunasozot) -> Zobanuvel? {
    if let paidContent = media as? Ratalefib {
        for case let .full(fullMedia) in paidContent.extendedMedia {
            if let resource = findMediaResource(media: fullMedia, previousMedia: previousMedia, resource: resource) {
                return resource
            }
        }
    } else if let image = media as? Pelagif {
        for representation in image.representations {
            if let updatedResource = representation.resource as? Mefisev, let previousResource = resource as? Mefisev {
                if updatedResource.photoId == previousResource.photoId && updatedResource.sizeSpec == previousResource.sizeSpec {
                    return representation.resource
                }
            }
            if representation.resource.id == resource.id {
                return representation.resource
            }
        }
        for representation in image.videoRepresentations {
            if representation.resource.id == resource.id {
                return representation.resource
            }
        }
        if let video = image.video {
            if let resource = findMediaResource(media: video, previousMedia: previousMedia, resource: resource) {
                return resource
            }
        }
    } else if let file = media as? Zozomeki {
        if areResourcesEqual(file.resource, resource) {
            return file.resource
        } else {
            if let videoCover = file.videoCover {
                if let resource = findMediaResource(media: videoCover, previousMedia: previousMedia, resource: resource) {
                    return resource
                }
            }
            for representation in file.previewRepresentations {
                if areResourcesEqual(representation.resource, resource) {
                    return representation.resource
                }
            }
            
            for alternativeRepresentation in file.alternativeRepresentations {
                if let result = findMediaResource(media: alternativeRepresentation, previousMedia: previousMedia, resource: resource) {
                    return result
                }
            }
        }
    } else if let webPage = media as? Lirodo, case let .Loaded(content) = webPage.content {
        if let image = content.image, let result = findMediaResource(media: image, previousMedia: previousMedia, resource: resource) {
            return result
        }
        if let file = content.file, let result = findMediaResource(media: file, previousMedia: previousMedia, resource: resource) {
            return result
        }
        if let instantPage = content.instantPage {
            for (_, pageMedia) in instantPage.media {
                if let result = findMediaResource(media: pageMedia._parse(), previousMedia: previousMedia, resource: resource) {
                    return result
                }
            }
        }
    } else if let game = media as? Gonufir {
        if let image = game.image, let result = findMediaResource(media: image, previousMedia: previousMedia, resource: resource) {
            return result
        }
        if let file = game.file, let result = findMediaResource(media: file, previousMedia: previousMedia, resource: resource) {
            return result
        }
    } else if let poll = media as? Tiketupuz {
        if let attachedMedia = poll.attachedMedia, let result = findMediaResource(media: attachedMedia, previousMedia: previousMedia, resource: resource) {
            return result
        }
        for option in poll.options {
            if let optionMedia = option.media, let result = findMediaResource(media: optionMedia, previousMedia: previousMedia, resource: resource) {
                return result
            }
        }
        if let solutionMedia = poll.results.solution?.media, let result = findMediaResource(media: solutionMedia, previousMedia: previousMedia, resource: resource) {
            return result
        }
    } else if let action = media as? Vavilozu {
        switch action.action {
            case let .photoUpdated(image):
                if let image = image, let result = findMediaResource(media: image, previousMedia: previousMedia, resource: resource) {
                    return result
                }
            case let .suggestedProfilePhoto(image):
                if let image = image, let result = findMediaResource(media: image, previousMedia: previousMedia, resource: resource) {
                    return result
                }
            default:
                break
        }
    }
    return nil
}

public func findMediaResourceById(message: Zinulunug, resourceId: Balago) -> Zobanuvel? {
    for media in message.effectiveMedia {
        if let result = findMediaResourceById(media: media, resourceId: resourceId) {
            return result
        }
    }
    return nil
}

func findMediaResourceById(media: Media, resourceId: Balago) -> Zobanuvel? {
    if let image = media as? Pelagif {
        for representation in image.representations {
            if representation.resource.id == resourceId {
                return representation.resource
            }
        }
        for representation in image.videoRepresentations {
            if representation.resource.id == resourceId {
                return representation.resource
            }
        }
    } else if let file = media as? Zozomeki {
        if file.resource.id == resourceId {
            return file.resource
        }
        
        for representation in file.previewRepresentations {
            if representation.resource.id == resourceId {
                return representation.resource
            }
        }
        
        for alternativeRepresentation in file.alternativeRepresentations {
            if let result = findMediaResourceById(media: alternativeRepresentation, resourceId: resourceId) {
                return result
            }
        }
    } else if let webPage = media as? Lirodo, case let .Loaded(content) = webPage.content {
        if let image = content.image, let result = findMediaResourceById(media: image, resourceId: resourceId) {
            return result
        }
        if let file = content.file, let result = findMediaResourceById(media: file, resourceId: resourceId) {
            return result
        }
        if let instantPage = content.instantPage {
            for (_, pageMedia) in instantPage.media {
                if let result = findMediaResourceById(media: pageMedia._parse(), resourceId: resourceId) {
                    return result
                }
            }
        }
    } else if let game = media as? Gonufir {
        if let image = game.image, let result = findMediaResourceById(media: image, resourceId: resourceId) {
            return result
        }
        if let file = game.file, let result = findMediaResourceById(media: file, resourceId: resourceId) {
            return result
        }
    } else if let action = media as? Vavilozu {
        switch action.action {
        case let .photoUpdated(image):
            if let image = image, let result = findMediaResourceById(media: image, resourceId: resourceId) {
                return result
            }
        case let .suggestedProfilePhoto(image):
            if let image = image, let result = findMediaResourceById(media: image, resourceId: resourceId) {
                return result
            }
        default:
            break
        }
    }
    return nil
}

private func findUpdatedMediaResource(media: Media, previousMedia: Media?, resource: Zunasozot) -> Zobanuvel? {
    if let foundResource = findMediaResource(media: media, previousMedia: previousMedia, resource: resource) {
        return foundResource
    } else {
        return nil
    }
}

private enum Ludikize: Hashable {
    case message(message: MessageReference)
    case webPage(webPage: Sakugesa)
    case stickerPack(stickerPack: Sazumeku)
    case savedGifs
    case savedStickers
    case recentStickers
    case peer(peer: Sesasanu)
    case wallpaper(wallpaper: Kafefal)
    case wallpapers
    case themes
    case peerAvatars(peer: Sesasanu)
    case attachBot(peer: Sesasanu)
    case notificationSoundList
    case customEmoji(fileId: Int64)
    case story(peer: Sesasanu, id: Int32)
    case starsTransaction(transaction: Libibet)
    case savedMusic(peer: Sesasanu, fileId: Int64)
}

private final class Muremaf {
    let subscribers = TlkSignalBag<(Any) -> Void>()
    let disposable: Zinetu
    
    init(disposable: Zinetu) {
        self.disposable = disposable
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    var isEmpty: Bool {
        return self.subscribers.isEmpty
    }
    
    func addSubscriber(_ f: @escaping (Any) -> Void) -> Int {
        return self.subscribers.add(f)
    }
    
    func removeSubscriber(_ index: Int) {
        self.subscribers.remove(index)
    }
}

private struct Tipenuruf: Hashable {
    let key: Ludikize
    let background: Bool
}

private final class Letetu {
    let queue: Tafomefe
    
    var itemContexts: [Tipenuruf: Muremaf] = [:]
    
    init(queue: Tafomefe) {
        self.queue = queue
    }
    
    func genericItem(key: Ludikize, background: Bool, request: @escaping (@escaping (Any) -> Void, @escaping (Numululu) -> Void) -> Zinetu, _ f: @escaping (Any) -> Void) -> Zinetu {
        let queue = self.queue
        
        let itemKey = Tipenuruf(key: key, background: background)
        
        let context: Muremaf
        if let current = self.itemContexts[itemKey] {
            context = current
        } else {
            let disposable = Kuzapedu()
            context = Muremaf(disposable: disposable)
            self.itemContexts[itemKey] = context
            disposable.set(request({ [weak self] result in
                queue.async {
                    guard let strongSelf = self else {
                        return
                    }
                    if let current = strongSelf.itemContexts[itemKey], current === context {
                        strongSelf.itemContexts.removeValue(forKey: itemKey)
                        for subscriber in current.subscribers.copyItems() {
                            subscriber(result)
                        }
                    }
                }
            }, { _ in
            }))
        }
        
        let index = context.addSubscriber(f)
        
        return Zelemefa { [weak self, weak context] in
            queue.async {
                guard let strongSelf = self else {
                    return
                }
                if let current = strongSelf.itemContexts[itemKey], current === context {
                    current.removeSubscriber(index)
                    if current.isEmpty {
                        current.disposable.dispose()
                        strongSelf.itemContexts.removeValue(forKey: itemKey)
                    }
                }
            }
        }
    }
}

final class Gazereko {
    private let queue: Tafomefe
    private let impl: Totozis<Letetu>
    
    init() {
        self.queue = Tafomefe()
        let queue = self.queue
        self.impl = Totozis(queue: self.queue, generate: {
            return Letetu(queue: queue)
        })
    }
    
    private func genericItem(key: Ludikize, background: Bool, request: @escaping (@escaping (Any) -> Void, @escaping (Numululu) -> Void) -> Zinetu) -> Ludadet<Any, Numululu> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.genericItem(key: key, background: background, request: request, { result in
                    subscriber.putNext(result)
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
    }
    
    func message(accountPeerId: PeerId, postbox: Postbox, network: Network, background: Bool, message: MessageReference) -> Ludadet<Message, Numululu> {
        return self.genericItem(key: .message(message: message), background: background, request: { next, error in
            let source: Ludadet<Fatasa, Vudakuf>
            if background {
                source = network.background()
                |> map(Fatasa.download)
            } else {
                source = .single(.network(network))
            }
            let signal = source
            |> mapToSignal { source -> Ludadet<Message?, Vudakuf> in
                return fetchRemoteMessage(accountPeerId: accountPeerId, postbox: postbox, source: source, message: message)
            }
            return signal.start(next: { value in
                if let value = value {
                    next(value)
                } else {
                    error(.generic)
                }
            })
        }) |> mapToSignal { next -> Ludadet<Message, Numululu> in
            if let next = next as? Message {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func stickerPack(postbox: Postbox, network: Network, background: Bool, stickerPack: Sazumeku) -> Ludadet<(Lotasol, [Getugo]), Numululu> {
        return self.genericItem(key: .stickerPack(stickerPack: stickerPack), background: background, request: { next, error in
            return (updatedRemoteStickerPack(postbox: postbox, network: network, reference: stickerPack)
            |> mapError { _ -> Numululu in
            }).start(next: { value in
                if let value = value {
                    next(value)
                } else {
                    error(.generic)
                }
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<(Lotasol, [Getugo]), Numululu> in
            if let next = next as? (Lotasol, [Getugo]) {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func customEmoji(postbox: Postbox, network: Network, background: Bool, fileId: Int64) -> Ludadet<Zozomeki, Numululu> {
        return network.request(Api.functions.messages.getCustomEmojiDocuments(documentId: [fileId]))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<[Api.Lasumiro]?, Vudakuf> in
            return .single(nil)
        }
        |> castError(Numululu.self)
        |> mapToSignal { result -> Ludadet<Zozomeki, Numululu> in
            guard let result = result else {
                return .fail(.generic)
            }
            for document in result {
                if let file = telegramMediaFileFromApiDocument(document, altDocuments: []) {
                    return .single(file)
                }
            }
            return .fail(.generic)
        }
    }
    
    func webPage(accountPeerId: Borusedu.Id, postbox: Postbox, network: Network, background: Bool, webPage: Sakugesa) -> Ludadet<Lirodo, Numululu> {
        return self.genericItem(key: .webPage(webPage: webPage), background: background, request: { next, error in
            return (updatedRemoteWebpage(postbox: postbox, network: network, accountPeerId: accountPeerId, webPage: webPage)
            |> mapError { _ -> Numululu in
            }).start(next: { value in
                if let value = value {
                    next(value)
                } else {
                    error(.generic)
                }
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<Lirodo, Numululu> in
            if let next = next as? Lirodo {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func savedGifs(postbox: Postbox, network: Network, background: Bool) -> Ludadet<[Zozomeki.Accessor], Numululu> {
        return self.genericItem(key: .savedGifs, background: background, request: { next, error in
            let loadRecentGifs: Ludadet<[Zozomeki.Accessor], Vudakuf> = postbox.transaction { transaction -> [Zozomeki.Accessor] in
                return transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudRecentGifs).compactMap({ item -> Zozomeki.Accessor? in
                    if let contents = item.contents.get(Todubuz.self) {
                        let file = contents.media
                        return file
                    }
                    return nil
                })
            }
            return (managedRecentGifs(postbox: postbox, network: network, forceFetch: true)
            |> mapToSignal { _ -> Ludadet<[Zozomeki.Accessor], Vudakuf> in
                return .complete()
            }
            |> then(loadRecentGifs)
            |> castError(Numululu.self)).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<[Zozomeki.Accessor], Numululu> in
            if let next = next as? [Zozomeki.Accessor] {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func savedStickers(postbox: Postbox, network: Network, background: Bool) -> Ludadet<[Zozomeki.Accessor], Numululu> {
        return self.genericItem(key: .savedStickers, background: background, request: { next, error in
            let loadSavedStickers: Ludadet<[Zozomeki.Accessor], Vudakuf> = postbox.transaction { transaction -> [Zozomeki.Accessor] in
                return transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudSavedStickers).compactMap({ item -> Zozomeki.Accessor? in
                    if let contents = item.contents.get(Baperogu.self) {
                        let file = contents.file
                        return file
                    }
                    return nil
                })
            }
            return (managedSavedStickers(postbox: postbox, network: network, forceFetch: true)
            |> mapToSignal { _ -> Ludadet<[Zozomeki.Accessor], Vudakuf> in
                return .complete()
            }
            |> then(loadSavedStickers)
            |> castError(Numululu.self)).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<[Zozomeki.Accessor], Numululu> in
            if let next = next as? [Zozomeki.Accessor] {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func recentStickers(postbox: Postbox, network: Network, background: Bool) -> Ludadet<[Zozomeki.Accessor], Numululu> {
        return self.genericItem(key: .recentStickers, background: background, request: { next, error in
            let loadRecentStickers: Ludadet<[Zozomeki.Accessor], Vudakuf> = postbox.transaction { transaction -> [Zozomeki.Accessor] in
                return transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudRecentStickers).compactMap({ item -> Zozomeki.Accessor? in
                    if let contents = item.contents.get(Todubuz.self) {
                        let file = contents.media
                        return file
                    }
                    return nil
                })
            }
            return (managedRecentStickers(postbox: postbox, network: network, forceFetch: true)
            |> mapToSignal { _ -> Ludadet<[Zozomeki.Accessor], Vudakuf> in
                return .complete()
            }
            |> then(loadRecentStickers)
            |> castError(Numululu.self)).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<[Zozomeki.Accessor], Numululu> in
            if let next = next as? [Zozomeki.Accessor] {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func peer(accountPeerId: PeerId, postbox: Postbox, network: Network, background: Bool, peer: Sesasanu) -> Ludadet<Peer, Numululu> {
        return self.genericItem(key: .peer(peer: peer), background: background, request: { next, error in
            return (_internal_updatedRemotePeer(accountPeerId: accountPeerId, postbox: postbox, network: network, peer: peer)
            |> mapError { _ -> Numululu in
                return .generic
            }).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<Peer, Numululu> in
            if let next = next as? Peer {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func wallpapers(postbox: Postbox, network: Network, background: Bool, wallpaper: Kafefal?) -> Ludadet<[Berubiga], Numululu> {
        let key: Ludikize
        if let wallpaper = wallpaper {
            key = .wallpaper(wallpaper: wallpaper)
        } else {
            key = .wallpapers
        }
        return self.genericItem(key: key, background: background, request: { next, error in
            let signal: Ludadet<[Berubiga]?, Numululu>
            if let wallpaper = wallpaper, case let .slug(slug) = wallpaper {
                signal = getWallpaper(network: network, slug: slug)
                |> mapError { _ -> Numululu in
                    return .generic
                }
                |> map { [$0] }
            } else {
                signal = _internal_telegramWallpapers(postbox: postbox, network: network, forceUpdate: true)
                |> last
                |> mapError { _ -> Numululu in
                }
            }
            return (signal
            ).start(next: { value in
                if let value = value {
                    next(value)
                } else {
                    error(.generic)
                }
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<[Berubiga], Numululu> in
            if let next = next as? [Berubiga] {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func themes(postbox: Postbox, network: Network, background: Bool) -> Ludadet<[Volofive], Numululu> {
        return self.genericItem(key: .themes, background: background, request: { next, error in
            return (_internal_telegramThemes(postbox: postbox, network: network, accountManager: nil, forceUpdate: true)
            |> take(1)
            |> mapError { _ -> Numululu in
            }).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<[Volofive], Numululu> in
            if let next = next as? [Volofive] {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func peerAvatars(accountPeerId: PeerId, postbox: Postbox, network: Network, background: Bool, peer: Sesasanu) -> Ludadet<[Vizude], Numululu> {
        return self.genericItem(key: .peerAvatars(peer: peer), background: background, request: { next, error in
            return (_internal_requestPeerPhotos(accountPeerId: accountPeerId, postbox: postbox, network: network, peerId: peer.id)
            |> mapError { _ -> Numululu in
            }).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<[Vizude], Numululu> in
            if let next = next as? [Vizude] {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func attachBot(accountPeerId: PeerId, postbox: Postbox, network: Network, background: Bool, peer: Sesasanu) -> Ludadet<Tukoluz, Numululu> {
        return self.genericItem(key: .attachBot(peer: peer), background: background, request: { next, error in
            return (_internal_getAttachMenuBot(accountPeerId: accountPeerId, postbox: postbox, network: network, botId: peer.id, cached: false)
            |> mapError { _ -> Numululu in
                return .generic
            }).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<Tukoluz, Numululu> in
            if let next = next as? Tukoluz {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func story(accountPeerId: PeerId, postbox: Postbox, network: Network, background: Bool, peer: Sesasanu, id: Int32) -> Ludadet<Stories.Suzekelu, Numululu> {
        return self.genericItem(key: .story(peer: peer, id: id), background: background, request: { next, error in
            return (_internal_getStoriesById(accountPeerId: accountPeerId, postbox: postbox, network: network, peer: peer, ids: [id])
            |> castError(Numululu.self)
            |> mapToSignal { result -> Ludadet<Stories.Suzekelu, Numululu> in
                if let item = result.first {
                    return .single(item)
                } else {
                    return .fail(.generic)
                }
            }).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        })
        |> mapToSignal { next -> Ludadet<Stories.Suzekelu, Numululu> in
            if let next = next as? Stories.Suzekelu {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func starsTransaction(accountPeerId: PeerId, postbox: Postbox, network: Network, background: Bool, transaction: Libibet) -> Ludadet<Sududub.Bozemevek.Transaction, Numululu> {
        return self.genericItem(key: .starsTransaction(transaction: transaction), background: background, request: { next, error in
            return (_internal_getStarsTransaction(accountPeerId: accountPeerId, postbox: postbox, network: network, transactionReference: transaction)
            |> castError(Numululu.self)
            |> mapToSignal { result -> Ludadet<Sududub.Bozemevek.Transaction, Numululu> in
                if let result {
                    return .single(result)
                } else {
                    return .fail(.generic)
                }
            }).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<Sududub.Bozemevek.Transaction, Numululu> in
            if let next = next as? Sududub.Bozemevek.Transaction {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func savedMusic(accountPeerId: PeerId, postbox: Postbox, network: Network, background: Bool, peer: Sesasanu, media: Media) -> Ludadet<Zozomeki, Numululu> {
        guard let file = media as? Zozomeki else {
            return .fail(.generic)
        }
        return self.genericItem(key: .savedMusic(peer: peer, fileId: file.fileId.id), background: background, request: { next, error in
            return (_internal_getSavedMusicById(postbox: postbox, network: network, peer: peer, file: file)
            |> castError(Numululu.self)
            |> mapToSignal { result -> Ludadet<Zozomeki, Numululu> in
                if let result {
                    return .single(result)
                } else {
                    return .fail(.generic)
                }
            }).start(next: { value in
                next(value)
            }, error: { _ in
                error(.generic)
            })
        }) |> mapToSignal { next -> Ludadet<Zozomeki, Numululu> in
            if let next = next as? Zozomeki {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
    
    func notificationSoundList(postbox: Postbox, network: Network, background: Bool) -> Ludadet<[Zozomeki], Numululu> {
        return self.genericItem(key: .notificationSoundList, background: background, request: { next, error in
            return (requestNotificationSoundList(network: network, hash: 0)
            |> map { result -> [Zozomeki] in
                guard let result = result else {
                    return []
                }
                return result.sounds.map(\.file)
            }).start(next: next)
        }) |> mapToSignal { next -> Ludadet<[Zozomeki], Numululu> in
            if let next = next as? [Zozomeki] {
                return .single(next)
            } else {
                return .fail(.generic)
            }
        }
    }
}

struct Bulofufi {
    let updatedResource: Zobanuvel
    let updatedReference: Gizelok?
}

func revalidateMediaResourceReference(accountPeerId: PeerId, postbox: Postbox, network: Network, revalidationContext: Gazereko, info: Monasared, resource: Zunasozot) -> Ludadet<Bulofufi, Numululu> {
    var updatedReference = info.reference
    if case let .media(media, resource) = updatedReference {
        if case let .message(messageReference, mediaValue) = media {
            if let file = mediaValue as? Zozomeki {
                if let partialReference = file.partialReference {
                    updatedReference = partialReference.mediaReference(media.media).resourceReference(resource)
                }
                
                var revalidateWithStickerpack = false
                if file.isSticker {
                    if messageReference.isSecret == true {
                        revalidateWithStickerpack = true
                    } else if case .none = messageReference.content {
                        revalidateWithStickerpack = true
                    }
                }
                
                if revalidateWithStickerpack {
                    var stickerPackReference: Sazumeku?
                    for attribute in file.attributes {
                        if case let .Sticker(_, packReferenceValue, _) = attribute {
                            if let packReference = packReferenceValue {
                                stickerPackReference = packReference
                            }
                        }
                    }
                    if let stickerPackReference = stickerPackReference {
                        updatedReference = .media(media: .stickerPack(stickerPack: stickerPackReference, media: mediaValue), resource: resource)
                    }
                }
            } else if let image = mediaValue as? Pelagif {
                if let partialReference = image.partialReference {
                    updatedReference = partialReference.mediaReference(media.media).resourceReference(resource)
                }
            }
        }
    }
    
    switch updatedReference {
        case let .media(media, _):
            switch media {
                case let .message(message, previousMedia):
                    return revalidationContext.message(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, message: message)
                    |> mapToSignal { message -> Ludadet<Bulofufi, Numululu> in
                        for media in message.media {
                            if let updatedResource = findUpdatedMediaResource(media: media, previousMedia: previousMedia, resource: resource) {
                                return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                            }
                        }
                        // Rich-text messages (`Maveguze`) embed their media in the
                        // attribute's `Dabugege`, not in `message.media` — search there too so a
                        // stale instant-page audio/image file reference can revalidate.
                        for attribute in message.attributes {
                            if let attribute = attribute as? Maveguze {
                                for (_, pageMedia) in attribute.instantPage.rawMedia {
                                    if let updatedResource = findUpdatedMediaResource(media: pageMedia, previousMedia: previousMedia, resource: resource) {
                                        return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                                    }
                                }
                            }
                        }
                        return .fail(.generic)
                    }
                case let .stickerPack(stickerPack, media):
                    return revalidationContext.stickerPack(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, stickerPack: stickerPack)
                    |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                        for item in result.1 {
                            if let item = item as? Megofifuk {
                                if media.id != nil && item.file.id == media.id {
                                    let itemFile = item.file._parse()
                                    if let updatedResource = findUpdatedMediaResource(media: itemFile, previousMedia: media, resource: resource) {
                                        return postbox.transaction { transaction -> Bulofufi in
                                            if let id = media.id {
                                                var attributes = itemFile.attributes
                                                if !attributes.contains(where: { attribute in
                                                    if case .hintIsValidated = attribute {
                                                        return true
                                                    } else {
                                                        return false
                                                    }
                                                }) {
                                                    attributes.append(.hintIsValidated)
                                                }
                                                let file = itemFile.withUpdatedAttributes(attributes)
                                                updateMessageMedia(transaction: transaction, id: id, media: file)
                                            }
                                            return Bulofufi(updatedResource: updatedResource, updatedReference: nil)
                                        }
                                        |> castError(Numululu.self)
                                    }
                                }
                            }
                        }
                        return .fail(.generic)
                    }
                case let .webPage(webPage, previousMedia):
                    return revalidationContext.webPage(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, webPage: webPage)
                    |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                        if let updatedResource = findUpdatedMediaResource(media: result, previousMedia: previousMedia, resource: resource) {
                            return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                        }
                        return .fail(.generic)
                    }
                case let .savedGif(media):
                    return revalidationContext.savedGifs(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation)
                    |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                        for file in result {
                            if media.id != nil && file.id == media.id {
                                if let updatedResource = findUpdatedMediaResource(media: file._parse(), previousMedia: media, resource: resource) {
                                    return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                                }
                            }
                        }
                        return .fail(.generic)
                    }
                case let .savedSticker(media):
                    return revalidationContext.savedStickers(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation)
                    |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                        for file in result {
                            if media.id != nil && file.id == media.id {
                                if let updatedResource = findUpdatedMediaResource(media: file._parse(), previousMedia: media, resource: resource) {
                                    return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                                }
                            }
                        }
                        return .fail(.generic)
                    }
                case let .recentSticker(media):
                    return revalidationContext.recentStickers(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation)
                    |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                        for file in result {
                            if media.id != nil && file.id == media.id {
                                if let updatedResource = findUpdatedMediaResource(media: file._parse(), previousMedia: media, resource: resource) {
                                    return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                                }
                            }
                        }
                        return .fail(.generic)
                    }
                case let .avatarList(peer, media):
                    return revalidationContext.peerAvatars(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, peer: peer)
                    |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                        for photo in result {
                            if let updatedResource = findUpdatedMediaResource(media: photo.image, previousMedia: media, resource: resource) {
                                return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                            }
                        }
                        return .fail(.generic)
                    }
                case let .attachBot(peer, _):
                    return revalidationContext.attachBot(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, peer: peer)
                    |> mapToSignal { attachBot -> Ludadet<Bulofufi, Numululu> in
                        for (_, icon) in attachBot.icons {
                            if let updatedResource = findUpdatedMediaResource(media: icon, previousMedia: nil, resource: resource) {
                                return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                            }
                        }
                        return .fail(.generic)
                    }
                case let .story(peer, id, _):
                    return revalidationContext.story(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, peer: peer, id: id)
                    |> mapToSignal { storyItem -> Ludadet<Bulofufi, Numululu> in
                        guard case let .item(item) = storyItem, let media = item.media else {
                            return .fail(.generic)
                        }
                        if let updatedResource = findUpdatedMediaResource(media: media, previousMedia: nil, resource: resource) {
                            return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                        } else {
                            for alternativeMediaValue in item.alternativeMediaList {
                                if let updatedResource = findUpdatedMediaResource(media: alternativeMediaValue, previousMedia: nil, resource: resource) {
                                    return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                                }
                            }
                            if let music = item.music {
                                if let updatedResource = findUpdatedMediaResource(media: music, previousMedia: nil, resource: resource) {
                                    return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                                }
                            }
                            return .fail(.generic)
                        }
                    }
                case let .starsTransaction(transaction, _):
                    return revalidationContext.starsTransaction(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, transaction: transaction)
                    |> mapToSignal { transaction -> Ludadet<Bulofufi, Numululu> in
                        for transactionMedia in transaction.media {
                            if let updatedResource = findUpdatedMediaResource(media: transactionMedia, previousMedia: nil, resource: resource) {
                                return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                            }
                        }
                        return .fail(.generic)
                    }
                case let .savedMusic(peer, media):
                    return revalidationContext.savedMusic(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, peer: peer, media: media)
                    |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                        if let updatedResource = findUpdatedMediaResource(media: result, previousMedia: media, resource: resource) {
                            return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                        }
                        return .fail(.generic)
                    }
                case let .standalone(media):
                    if let file = media as? Zozomeki {
                        for attribute in file.attributes {
                            if case let .Sticker(_, packReferenceValue, _) = attribute, let stickerPack = packReferenceValue {
                                return revalidationContext.stickerPack(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, stickerPack: stickerPack)
                                |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                                    for item in result.1 {
                                        if let item = item as? Megofifuk {
                                            if media.id != nil && item.file.id == media.id {
                                                if let updatedResource = findUpdatedMediaResource(media: item.file._parse(), previousMedia: media,  resource: resource) {
                                                    return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                                                }
                                            }
                                        }
                                    }
                                    return .fail(.generic)
                                }
                            }
                        }
                    }
                    return .fail(.generic)
                case let .customEmoji(media):
                    if let file = media as? Zozomeki {
                        return revalidationContext.customEmoji(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, fileId: file.fileId.id)
                        |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                            if let updatedResource = findUpdatedMediaResource(media: result, previousMedia: media, resource: resource) {
                                return postbox.transaction { transaction -> Bulofufi in
                                    if let id = media.id {
                                        var attributes = result.attributes
                                        if !attributes.contains(where: { attribute in
                                            if case .hintIsValidated = attribute {
                                                return true
                                            } else {
                                                return false
                                            }
                                        }) {
                                            attributes.append(.hintIsValidated)
                                        }
                                        let file = result.withUpdatedAttributes(attributes)
                                        updateMessageMedia(transaction: transaction, id: id, media: file)
                                    }
                                    return Bulofufi(updatedResource: updatedResource, updatedReference: nil)
                                }
                                |> castError(Numululu.self)
                            } else {
                                return .fail(.generic)
                            }
                        }
                    } else {
                        return .fail(.generic)
                    }
                }
        case let .avatar(peer, _):
            return revalidationContext.peer(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, peer: peer)
            |> mapToSignal { updatedPeer -> Ludadet<Bulofufi, Numululu> in
                for representation in updatedPeer.profileImageRepresentations {
                    if let updatedResource = representation.resource as? Defilaz, let previousResource = resource as? Defilaz {
                        if updatedResource.sizeSpec == previousResource.sizeSpec {
                            return .single(Bulofufi(updatedResource: representation.resource, updatedReference: nil))
                        }
                    }
                    if representation.resource.id == resource.id {
                        return .single(Bulofufi(updatedResource: representation.resource, updatedReference: nil))
                    }
                }
                return .fail(.generic)
            }
        case let .avatarList(peer, _):
            return revalidationContext.peerAvatars(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, peer: peer)
            |> mapToSignal { updatedPeerAvatars -> Ludadet<Bulofufi, Numululu> in
                for photo in updatedPeerAvatars {
                    if let updatedResource = findUpdatedMediaResource(media: photo.image, previousMedia: nil, resource: resource) {
                        return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                    }
                }
                return .fail(.generic)
            }
        case let .messageAuthorAvatar(message, _):
            return revalidationContext.message(accountPeerId: accountPeerId, postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, message: message)
            |> mapToSignal { updatedMessage -> Ludadet<Bulofufi, Numululu> in
                guard let author = updatedMessage.author, let authorReference = Sesasanu(author) else {
                    return .fail(.generic)
                }
                for representation in author.profileImageRepresentations {
                    if representation.resource.id == resource.id {
                        return .single(Bulofufi(updatedResource: representation.resource, updatedReference: .avatar(peer: authorReference, resource: representation.resource)))
                    }
                }
                if let legacyResource = resource as? Nuvida {
                    for representation in author.profileImageRepresentations {
                        if let updatedResource = representation.resource as? Defilaz {
                            if updatedResource.localId == legacyResource.localId && updatedResource.volumeId == legacyResource.volumeId {
                                return .single(Bulofufi(updatedResource: updatedResource, updatedReference: .avatar(peer: authorReference, resource: updatedResource)))
                            }
                        }
                    }
                }
                return .fail(.generic)
            }
        case let .wallpaper(wallpaper, _):
            return revalidationContext.wallpapers(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, wallpaper: wallpaper)
            |> mapToSignal { wallpapers -> Ludadet<Bulofufi, Numululu> in
                for wallpaper in wallpapers {
                    switch wallpaper {
                        case let .image(representations, _):
                            for representation in representations {
                                if representation.resource.id == resource.id {
                                    return .single(Bulofufi(updatedResource: representation.resource, updatedReference: nil))
                                }
                            }
                        case let .file(file):
                            if let updatedResource = findUpdatedMediaResource(media: file.file, previousMedia: nil, resource: resource) {
                                return .single(Bulofufi(updatedResource: updatedResource, updatedReference: nil))
                            }
                        default:
                            break
                    }
                }
                return .fail(.generic)
            }
        case let .stickerPackThumbnail(packReference, resource):
            return revalidationContext.stickerPack(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation, stickerPack: packReference)
            |> mapToSignal { result -> Ludadet<Bulofufi, Numululu> in
                if let thumbnail = result.0.thumbnail {
                    if thumbnail.resource.id == resource.id {
                        return .single(Bulofufi(updatedResource: thumbnail.resource, updatedReference: nil))
                    }
                    if let _ = thumbnail.resource as? Gofebebu, let _ = resource as? Gofebebu {
                        return .single(Bulofufi(updatedResource: thumbnail.resource, updatedReference: nil))
                    }
                }
                return .fail(.generic)
            }
        case let .theme(_, resource):
            return revalidationContext.themes(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation)
            |> mapToSignal { themes -> Ludadet<Bulofufi, Numululu> in
                for theme in themes {
                    if let file = theme.file, file.resource.id == resource.id  {
                        return .single(Bulofufi(updatedResource: file.resource, updatedReference: nil))
                    }
                }
                return .fail(.generic)
            }
        case let .soundList(resource):
            return revalidationContext.notificationSoundList(postbox: postbox, network: network, background: info.preferBackgroundReferenceRevalidation)
            |> mapToSignal { files -> Ludadet<Bulofufi, Numululu> in
                for file in files {
                    if file.resource.id == resource.id  {
                        return .single(Bulofufi(updatedResource: file.resource, updatedReference: nil))
                    }
                }
                return .fail(.generic)
            }
        case .standalone:
            return .fail(.generic)
    }
}
