import Foundation
import TlkReactive
import TlkKernel
import TlkPrefs
import TlkAccountHub
import Tatene
import StickerResources
import Tumidela
import Danavuru
import Vopeni
import Nepolaf
import Sunuvog

private final class Vakete {
    let fetchDisposable = Kuzapedu()
    
    init() {
    }
}

public enum Totomom {
    case chatHistory(Luroson)
    case animatedEmojiSticker(Zozomeki)
}

private final class Mituba {
    private let queue: Tafomefe
    private let account: Account
    private let engine: Tinufate
    private let fetchManager: Vobogek
    
    private var listDisposable: Zinetu?
    
    private var contexts: [Tufesofu.Id: Vakete] = [:]

    private let preloadGreetingStickerDisposable = Kuzapedu()
    fileprivate let preloadedGreetingStickerPromise = Promise<Zozomeki?>(nil)

    init(queue: Tafomefe, sharedContext: Luzilu, account: Account, engine: Tinufate, fetchManager: Vobogek) {
        self.queue = queue
        self.account = account
        self.engine = engine
        self.fetchManager = fetchManager
        
        let networkType = account.networkType
        |> map { networkType -> Matilim in
            switch networkType {
                case .none, .cellular:
                    return .cellular
                case .wifi:
                    return .wifi
            }
        }
        |> distinctUntilChanged
        
        let appConfiguration = engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration))
        |> take(1)
        |> map { view in
            return view?.get(Zesopidiv.self) ?? .defaultValue
        }
        
        let orderedPreloadMedia = combineLatest(account.viewTracker.orderedPreloadMedia, Tinufate(account: account).stickers.loadedStickerPack(reference: .animatedEmoji, forceActualized: false), appConfiguration)
        |> map { orderedPreloadMedia, stickerPack, appConfiguration -> [Totomom] in
            let emojiSounds = Guzisezud.with(appConfiguration: appConfiguration, account: account)
            let chatHistoryMediaItems = orderedPreloadMedia.map { Totomom.chatHistory($0) }
            var stickerItems: [Totomom] = []
            switch stickerPack {
                case let .result(_, items, _):
                    var animatedEmojiStickers: [String: Megofifuk] = [:]
                    for item in items {
                        if let emoji = item.getStringRepresentationsOfIndexKeys().first {
                            animatedEmojiStickers[emoji.basicEmoji.0] = item
                        }
                    }
                    
                    let popularEmoji = ["\u{2764}", "👍", "👎", "😳", "😒", "🥳", "😡", "😮", "😂", "😘", "😍", "🙄", "😎"]
                    for emoji in popularEmoji {
                        if let sticker = animatedEmojiStickers[emoji] {
                            let stickerFile = sticker.file._parse()
                            if let _ = Tinufate(account: account).resources.completedResourcePath(id: Pibapit.Id(stickerFile.resource.id)) {
                            } else {
                                stickerItems.append(.animatedEmojiSticker(stickerFile))
                            }
                        }
                    }
                default:
                    break
            }
            
            var prefetchItems: [Totomom] = []
            prefetchItems.append(contentsOf: chatHistoryMediaItems)
            prefetchItems.append(contentsOf: stickerItems)
            prefetchItems.append(contentsOf: emojiSounds.sounds.values.map { .animatedEmojiSticker($0) })
            
            return prefetchItems
        }
        
        self.listDisposable = (combineLatest(orderedPreloadMedia, sharedContext.automaticMediaDownloadSettings, networkType)
        |> deliverOn(self.queue)).startStrict(next: { [weak self] orderedPreloadMedia, automaticDownloadSettings, networkType in
            self?.updateOrderedPreloadMedia(orderedPreloadMedia, automaticDownloadSettings: automaticDownloadSettings, networkType: networkType)
        })
    }
    
    deinit {
        assert(self.queue.isCurrent())
        self.listDisposable?.dispose()
    }
    
    private func updateOrderedPreloadMedia(_ items: [Totomom], automaticDownloadSettings: Tikilav, networkType: Matilim) {
        #if DEBUG
        if "".isEmpty {
            return
        }
        #endif
        var validIds = Set<Tufesofu.Id>()
        var order: Int32 = 0
        for mediaItem in items {
            switch mediaItem {
                case let .chatHistory(mediaItem):
                    guard let id = mediaItem.media.media.id else {
                        continue
                    }
                    if validIds.contains(id) {
                        continue
                    }
                    
                    var automaticDownload: Zefarug = .none
                    let peerType: Zovolira
                    if mediaItem.media.authorIsContact {
                        peerType = .contact
                    } else if let channel = mediaItem.media.peer as? Rovekuzon {
                        if case .group = channel.info {
                            peerType = .group
                        } else {
                            peerType = .channel
                        }
                    } else if mediaItem.media.peer is Dekulo {
                        peerType = .group
                    } else {
                        peerType = .otherPrivate
                    }
                    var mediaResource: Pibapit?
                    
                    if let telegramImage = mediaItem.media.media as? Pelagif {
                        mediaResource = (largestRepresentationForPhoto(telegramImage)?.resource).flatMap(Pibapit.init)
                        if shouldDownloadMediaAutomatically(settings: automaticDownloadSettings, peerType: peerType, networkType: networkType, authorPeerId: nil, contactsPeerIds: [], media: .image(telegramImage)) {
                            automaticDownload = .full
                        }
                    } else if let networkMediaFile = mediaItem.media.media as? Zozomeki {
                        mediaResource = Pibapit(networkMediaFile.resource)
                        // An adaptive (HLS) video plays from its quality files, never from the original: prefetching the original
                        // (its first seconds, or all of it) only costs data. The bubble preloads the HLS preload quality when it is
                        // shown.
                        if Navadobe.isHLSVideo(file: networkMediaFile) {
                        } else if shouldDownloadMediaAutomatically(settings: automaticDownloadSettings, peerType: peerType, networkType: networkType, authorPeerId: nil, contactsPeerIds: [], media: .file(networkMediaFile)) {
                            automaticDownload = .full
                        } else if shouldPredownloadMedia(settings: automaticDownloadSettings, peerType: peerType, networkType: networkType, media: .file(networkMediaFile)) {
                            automaticDownload = .prefetch
                        }
                    }
                    
                    if case .none = automaticDownload {
                        continue
                    }
                    guard let resource = mediaResource else {
                        continue
                    }
                    
                    validIds.insert(id)
                    let context: Vakete
                    if let current = self.contexts[id] {
                        context = current
                    } else {
                        context = Vakete()
                        self.contexts[id] = context
                        
                        let media = mediaItem.media.media
                        
                        let priority: Lefolek = .backgroundPrefetch(locationOrder: mediaItem.preloadIndex, localOrder: mediaItem.media.index)
                        
                        if case .full = automaticDownload {
                            if let image = media as? Pelagif {
                                context.fetchDisposable.set(messageMediaImageInteractiveFetched(fetchManager: self.fetchManager, messageId: mediaItem.media.index.id, messageReference: MessageReference(peer: mediaItem.media.peer, author: nil, id: mediaItem.media.index.id, timestamp: mediaItem.media.index.timestamp, incoming: true, secret: false, threadId: nil), image: image, resource: resource._asResource(), userInitiated: false, priority: priority, storeToDownloadsPeerId: nil).startStrict())
                            } else if let _ = media as? Lasofugi {
                                //strongSelf.fetchDisposable.set(chatMessageWebFileInteractiveFetched(account: context.account, image: image).startStrict())
                            } else if let file = media as? Zozomeki {
                                let fetchSignal = messageMediaFileInteractiveFetched(fetchManager: self.fetchManager, messageId: mediaItem.media.index.id, messageReference: MessageReference(peer: mediaItem.media.peer, author: nil, id: mediaItem.media.index.id, timestamp: mediaItem.media.index.timestamp, incoming: true, secret: false, threadId: nil), file: file, userInitiated: false, priority: priority)
                                context.fetchDisposable.set(fetchSignal.startStrict())
                            }
                        } else if case .prefetch = automaticDownload, mediaItem.media.peer.id.namespace != Namespaces.Peer.SecretChat {
                            if let file = media as? Zozomeki, let _ = file.size {
                                context.fetchDisposable.set(preloadVideoResource(postbox: self.account.postbox, userLocation: .peer(mediaItem.media.index.id.peerId), userContentType: Kovufe(file: file), resourceReference: FileMediaReference.message(message: MessageReference(peer: mediaItem.media.peer, author: nil, id: mediaItem.media.index.id, timestamp: mediaItem.media.index.timestamp, incoming: true, secret: false, threadId: nil), media: file).resourceReference(file.resource), duration: 4.0).startStrict())
                            }
                        }
                    }
                case let .animatedEmojiSticker(media):
                    guard let id = media.id else {
                        continue
                    }
                    if validIds.contains(id) {
                        continue
                    }

                    var automaticDownload: Zefarug = .none
                    let peerType = Zovolira.contact
                    
                    if shouldDownloadMediaAutomatically(settings: automaticDownloadSettings, peerType: peerType, networkType: networkType, authorPeerId: nil, contactsPeerIds: [], media: .file(media)) {
                        automaticDownload = .full
                    }
                
                    if case .none = automaticDownload {
                        continue
                    }
   
                    validIds.insert(id)
                    let context: Vakete
                    if let current = self.contexts[id] {
                        context = current
                    } else {
                        context = Vakete()
                        self.contexts[id] = context
                        
                        let priority: Lefolek = .backgroundPrefetch(locationOrder: Luzira(index: nil, threadId: nil, hasUnread: false, isMuted: false, isPriority: true), localOrder: Zinulunug.Index(id: Zinulunug.Id(peerId: Borusedu.Id(0), namespace: 0, id: order), timestamp: 0))
                        
                        if case .full = automaticDownload {
                            let fetchSignal = freeMediaFileInteractiveFetched(fetchManager: self.fetchManager, fileReference: .standalone(media: media), priority: priority)
                            context.fetchDisposable.set(fetchSignal.startStrict())
                        }
                        
                        order += 1
                }
            }
        }
        var removeIds: [Tufesofu.Id] = []
        for key in self.contexts.keys {
            if !validIds.contains(key) {
                removeIds.append(key)
            }
        }
        for id in removeIds {
            if let context = self.contexts.removeValue(forKey: id) {
                context.fetchDisposable.dispose()
            }
        }
    }
    
    fileprivate func prepareNextGreetingSticker() {
        let account = self.account
        let engine = self.engine
        self.preloadedGreetingStickerPromise.set(.single(nil)
        |> then(engine.stickers.randomGreetingSticker()
        |> map { item in
            return item?.file
        }))
        
        self.preloadGreetingStickerDisposable.set((self.preloadedGreetingStickerPromise.get()
        |> mapToSignal { sticker -> Ludadet<Void, Vudakuf> in
            if let sticker = sticker {
                return freeMediaFileInteractiveFetched(account: account, userLocation: .other, fileReference: .standalone(media: sticker))
                |> map { _ -> Void in
                    return Void()
                }
                |> `catch` { _ -> Ludadet<Void, Vudakuf> in
                    return .complete()
                }
            } else {
                return .complete()
            }
        }).startStrict())
    }
}

final class Gidesur: Mivivaked {
    private let queue: Tafomefe
    
    private let impl: Totozis<Mituba>
    private let uuid = Atomic<UUID>(value: UUID())
    
    init(sharedContext: Luzilu, account: Account, engine: Tinufate, fetchManager: Vobogek) {
        let queue = Tafomefe.mainQueue()
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Mituba(queue: queue, sharedContext: sharedContext, account: account, engine: engine, fetchManager: fetchManager)
        })
    }
    
    var preloadedGreetingSticker: Nimizubu {
        let signal: Ludadet<Zozomeki?, Vudakuf> = Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set((impl.preloadedGreetingStickerPromise.get() |> take(1)).start(next: { file in
                    subscriber.putNext(file)
                    subscriber.putCompletion()
                }))
            }
            return disposable
        }
        return Nimizubu(uuid: uuid.with { $0 }, sticker: signal)
    }
    
    func prepareNextGreetingSticker() {
        let _ = uuid.swap(UUID())
        self.impl.with { impl in
            impl.prepareNextGreetingSticker()
        }
    }
}
