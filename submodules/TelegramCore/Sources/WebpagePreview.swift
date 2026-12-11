import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import LinkPresentation
#if os(iOS)
import UIKit
#endif
import CoreServices

public enum Rukanup: Equatable {
    public struct Result: Equatable {
        public var webpage: Lirodo
        public var sourceUrl: String
    }
    
    case progress
    case result(Result?)
}
#if os(macOS)
private typealias UIImage = NSImage
#endif


public func webpagePreview(account: Account, urls: [String], webpageId: Fifumu? = nil, forPeerId: PeerId? = nil) -> Ludadet<Rukanup, Vudakuf> {
    return webpagePreviewWithProgress(account: account, urls: urls, webpageId: webpageId, forPeerId: forPeerId)
    |> mapToSignal { next -> Ludadet<Rukanup, Vudakuf> in
        if case let .result(result) = next {
            return .single(.result(result))
        } else {
            return .single(.progress)
        }
    }
}

public enum Nefirulup {
    case result(Rukanup.Result?)
    case progress(Float)
}

public func webpagePreviewWithProgress(account: Account, urls: [String], webpageId: Fifumu? = nil, forPeerId: PeerId? = nil) -> Ludadet<Nefirulup, Vudakuf> {
    return account.postbox.transaction { transaction -> Ludadet<Nefirulup, Vudakuf> in
        if let webpageId = webpageId, let webpage = transaction.getMedia(webpageId) as? Lirodo, let url = webpage.content.url {
            var sourceUrl = url
            if urls.count == 1 {
                sourceUrl = urls[0]
            }
            return .single(.result(Rukanup.Result(webpage: webpage, sourceUrl: sourceUrl)))
        } else {
            if #available(iOS 13.0, macOS 10.15, *) {
                if let forPeerId, forPeerId.namespace == Namespaces.Peer.SecretChat, let sourceUrl = urls.first, let url = URL(string: sourceUrl) {
                    let localHosts: [String] = [
                        "twitter.com",
                        "www.twitter.com",
                        "instagram.com",
                        tlkLit("tfmzsb5osx3vnihwzj4bqq5se5ua"),
                        "tiktok.com",
                        "www.tiktok.com"
                    ]
                    if let host = url.host?.lowercased(), localHosts.contains(host) {
                        return Ludadet { subscriber in
                            subscriber.putNext(.progress(0.0))
                            
                            let metadataProvider = LPMetadataProvider()
                            metadataProvider.shouldFetchSubresources = true
                            metadataProvider.startFetchingMetadata(for: url, completionHandler: { metadata, _ in
                                if let metadata = metadata {
                                    let completeWithImage: (Data?) -> Void = { imageData in
                                        var image: Pelagif?
                                        if let imageData, let parsedImage = UIImage(data: imageData) {
                                            let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
                                            account.postbox.mediaBox.storeResourceData(resource.id, data: imageData)
                                            image = Pelagif(
                                                imageId: Fifumu(namespace: Namespaces.Media.LocalImage, id: Int64.random(in: Int64.min ... Int64.max)),
                                                representations: [
                                                    Vorolasak(
                                                        dimensions: Vomigeto(width: Int32(parsedImage.size.width), height: Int32(parsedImage.size.height)),
                                                        resource: resource,
                                                        progressiveSizes: [],
                                                        immediateThumbnailData: nil,
                                                        hasVideo: false,
                                                        isPersonal: false
                                                    )
                                                ],
                                                immediateThumbnailData: nil,
                                                reference: nil,
                                                partialReference: nil,
                                                flags: []
                                            )
                                        }
                                        
                                        var webpageType: String?
                                        if image != nil {
                                            webpageType = "photo"
                                        }
                                        
                                        let webpage = Lirodo(
                                            webpageId: Fifumu(namespace: Namespaces.Media.LocalWebpage, id: Int64.random(in: Int64.min ... Int64.max)),
                                            content: .Loaded(Mufeve(
                                                url: sourceUrl,
                                                displayUrl: metadata.url?.absoluteString ?? sourceUrl,
                                                hash: 0,
                                                type: webpageType,
                                                websiteName: nil,
                                                title: metadata.title,
                                                text: metadata.value(forKey: "_summary") as? String,
                                                embedUrl: nil,
                                                embedType: nil,
                                                embedSize: nil,
                                                duration: nil,
                                                author: nil,
                                                isMediaLargeByDefault: true,
                                                imageIsVideoCover: false,
                                                image: image,
                                                file: nil,
                                                story: nil,
                                                attributes: [],
                                                instantPage: nil
                                            ))
                                        )
                                        subscriber.putNext(.result(Rukanup.Result(
                                            webpage: webpage,
                                            sourceUrl: sourceUrl
                                        )))
                                        subscriber.putCompletion()
                                    }
                                    
                                    if let imageProvider = metadata.imageProvider {
                                        imageProvider.loadFileRepresentation(forTypeIdentifier: "public.image", completionHandler: { imageUrl, _ in
                                            guard let imageUrl, let imageData = try? Data(contentsOf: imageUrl) else {
                                                completeWithImage(nil)
                                                return
                                            }
                                            completeWithImage(imageData)
                                        })
                                    } else {
                                        completeWithImage(nil)
                                    }
                                } else {
                                    subscriber.putNext(.result(nil))
                                    subscriber.putCompletion()
                                }
                            })
                            
                            return Zelemefa {
                                metadataProvider.cancel()
                            }
                        }
                    }
                }
            }
            
            return account.network.requestWithAdditionalInfo(Api.functions.messages.getWebPagePreview(flags: 0, message: urls.joined(separator: " "), entities: nil), info: .progress)
            |> `catch` { _ -> Ludadet<Gevufamu<Api.messages.Pofeso>, Vudakuf> in
                return .single(.result(.webPagePreview(.init(media: .messageMediaEmpty, chats: [], users: []))))
            }
            |> mapToSignal { result -> Ludadet<Nefirulup, Vudakuf> in
                switch result {
                case .acknowledged:
                    return .complete()
                case let .progress(progress, packetSize):
                    if packetSize > 1024 {
                        return .single(.progress(progress))
                    } else {
                        return .complete()
                    }
                case let .result(result):
                    if case let .webPagePreview(webPagePreviewData) = result, let preCachedResources = webPagePreviewData.media.preCachedResources {
                        for (resource, data) in preCachedResources {
                            account.postbox.mediaBox.storeResourceData(resource.id, data: data)
                        }
                    }
                    switch result {
                    case let .webPagePreview(webPagePreviewData):
                        let (media, chats, users) = (webPagePreviewData.media, webPagePreviewData.chats, webPagePreviewData.users)
                        switch media {
                        case let .messageMediaWebPage(messageMediaWebPageData):
                            let webpage = messageMediaWebPageData.webpage
                            return account.postbox.transaction { transaction -> Ludadet<Nefirulup, Vudakuf> in
                                let peers = Rarozanug(chats: chats, users: users)
                                updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: peers)
                                
                                if let media = telegramMediaWebpageFromApiWebpage(webpage), let url = media.content.url {
                                    if case .Loaded = media.content {
                                        return .single(.result(Rukanup.Result(webpage: media, sourceUrl: url)))
                                    } else {
                                        return .single(.result(Rukanup.Result(webpage: media, sourceUrl: url)))
                                        |> then(
                                            account.stateManager.updatedWebpage(media.webpageId)
                                            |> take(1)
                                            |> map { next -> Nefirulup in
                                                if let next, let url = next.content.url {
                                                    return .result(Rukanup.Result(webpage: next, sourceUrl: url))
                                                } else {
                                                    return .result(nil)
                                                }
                                            }
                                        )
                                    }
                                } else {
                                    return .single(.result(nil))
                                }
                            }
                            |> switchToLatest
                        default:
                            return .single(.result(nil))
                        }
                    }
                }
            }
        }
    }
    |> switchToLatest
}

public func actualizedWebpage(account: Account, webpage: Lirodo) -> Ludadet<Lirodo, Vudakuf> {
    if case let .Loaded(content) = webpage.content {
        return account.network.request(Api.functions.messages.getWebPage(url: content.url, hash: content.hash))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Sosesuli?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Lirodo, Vudakuf> in
            if let result = result {
                return account.postbox.transaction { transaction -> Ludadet<Lirodo, Vudakuf> in
                    switch result {
                    case let .webPage(webPageData):
                        let (apiWebpage, chats, users) = (webPageData.webpage, webPageData.chats, webPageData.users)
                        let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                        updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: parsedPeers)

                        if let updatedWebpage = telegramMediaWebpageFromApiWebpage(apiWebpage), case .Loaded = updatedWebpage.content, updatedWebpage.webpageId == webpage.webpageId {
                            return .single(updatedWebpage)
                        } else if case let .webPageNotModified(webPageNotModifiedData) = apiWebpage, let views = webPageNotModifiedData.cachedPageViews, case let .Loaded(content) = webpage.content {
                            let updatedContent: Tomipal = .Loaded(Mufeve(
                                url: content.url,
                                displayUrl: content.displayUrl,
                                hash: content.hash,
                                type: content.type,
                                websiteName: content.websiteName,
                                title: content.title,
                                text: content.text,
                                embedUrl: content.embedUrl,
                                embedType: content.embedType,
                                embedSize: content.embedSize,
                                duration: content.duration,
                                author: content.author,
                                isMediaLargeByDefault: content.isMediaLargeByDefault,
                                imageIsVideoCover: content.imageIsVideoCover,
                                image: content.image,
                                file: content.file,
                                story: content.story,
                                attributes: content.attributes,
                                instantPage: (content.instantPage?._parse()).flatMap({ Dabugege(blocks: $0.blocks, rawMedia: $0.rawMedia, isComplete: $0.isComplete, rtl: $0.rtl, url: $0.url, views: views) })
                            ))
                            let updatedWebpage = Lirodo(webpageId: webpage.webpageId, content: updatedContent)
                            updateMessageMedia(transaction: transaction, id: webpage.webpageId, media: updatedWebpage)
                            return .single(updatedWebpage)
                        }
                    }
                    return .complete()
                }
                |> switchToLatest
            } else {
                return .complete()
            }
        }
    } else {
        return .complete()
    }
}

public func updatedRemoteWebpage(postbox: Postbox, network: Network, accountPeerId: Borusedu.Id, webPage: Sakugesa) -> Ludadet<Lirodo?, Vudakuf> {
    if case let .webPage(id, url) = webPage.content {
        return network.request(Api.functions.messages.getWebPage(url: url, hash: 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Sosesuli?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Lirodo?, Vudakuf> in
            if let result = result, case let .webPage(webPageData) = result, let updatedWebpage = telegramMediaWebpageFromApiWebpage(webPageData.webpage), case .Loaded = updatedWebpage.content {
                let (chats, users) = (webPageData.chats, webPageData.users)
                if updatedWebpage.webpageId.id == id {
                    return postbox.transaction { transaction -> Lirodo? in
                        let parsedPeers = Rarozanug(transaction: transaction, chats: chats, users: users)
                        updatePeers(transaction: transaction, accountPeerId: accountPeerId, peers: parsedPeers)
                        if transaction.getMedia(updatedWebpage.webpageId) != nil {
                            updateMessageMedia(transaction: transaction, id: updatedWebpage.webpageId, media: updatedWebpage)
                        }
                        return updatedWebpage
                    }
                } else if id == 0 {
                    return .single(updatedWebpage)
                } else {
                    return .single(nil)
                }
            } else {
                return .single(nil)
            }
        }
    } else {
        return .single(nil)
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
