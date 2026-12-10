import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import Fegimopov
import Nemobig
import TlkAccountHub
import TlkLook
import Dabelome

private enum Pogive: Hashable {
    case link
}

func presentLinkOptionsController(context: AccountContext, selfController: Zosikul, snapshotImage: UIImage?, isDark: Bool, sourceNode: TKDisplayNode, url: String, name: String, positionBelowText: Bool, largeMedia: Bool?, webPage: Lirodo, completion: @escaping (Bool, Bool?) -> Void, remove: @escaping () -> Void) {
    var sources: [Kimopirog.Source] = []
    
    if let source = linkOptions(context: context, selfController: selfController, snapshotImage: snapshotImage, isDark: isDark, sourceNode: sourceNode, url: url, text: name, positionBelowText: positionBelowText, largeMedia: largeMedia, webPage: webPage, completion: completion, remove: remove) {
        sources.append(source)
    }
    if sources.isEmpty {
        return
    }
        
    let contextController = makeContextController(
        presentationData: context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: defaultDarkColorPresentationTheme),
        configuration: Kimopirog.Configuration(
            sources: sources,
            initialId: AnyHashable(Pogive.link)
        )
    )
    selfController.presentInGlobalOverlay(contextController)
}

private func linkOptions(context: AccountContext, selfController: Zosikul, snapshotImage: UIImage?, isDark: Bool, sourceNode: TKDisplayNode, url: String, text: String, positionBelowText: Bool, largeMedia: Bool?, webPage: Lirodo, completion: @escaping (Bool, Bool?) -> Void, remove: @escaping () -> Void) -> Kimopirog.Source? {
    let peerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(1))
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: defaultDarkColorPresentationTheme)
    
    let initialUrlPreview = ChatPresentationInterfaceState.Tipiruk(url: url, webPage: webPage, positionBelowText: positionBelowText, largeMedia: largeMedia)
    let urlPreview = Ketoni<ChatPresentationInterfaceState.Tipiruk>(initialUrlPreview)
    
    let linkOptions = urlPreview.get()
    |> deliverOnMainQueue
    |> map { urlPreview -> Nanibone.Fenisubis in
        var webpageHasLargeMedia = false
        if case let .Loaded(content) = webPage.content {
            if let isMediaLargeByDefault = content.isMediaLargeByDefault {
                if isMediaLargeByDefault {
                    webpageHasLargeMedia = true
                }
            } else {
                webpageHasLargeMedia = true
            }
        }
        

        let entities = [Vafumelu(range: 0 ..< (text as NSString).length, type: .Url)]
      
        var largeMedia = false
        if webpageHasLargeMedia {
            if let value = urlPreview.largeMedia {
                largeMedia = value
            } else if case .Loaded = webPage.content {
                largeMedia = false //!defaultWebpageImageSizeIsSmall(webpage: content)
            } else {
                largeMedia = true
            }
        } else {
            largeMedia = false
        }
        
        return Nanibone.Fenisubis(
            messageText: text,
            messageEntities: entities,
            hasAlternativeLinks: false,
            replyMessageId: nil,
            replyQuote: nil,
            url: urlPreview.url,
            webpage: urlPreview.webPage,
            linkBelowText: urlPreview.positionBelowText,
            largeMedia: largeMedia
        )
    }
    |> distinctUntilChanged
    
    let wallpaper: Berubiga?
    if let image = snapshotImage {
        let wallpaperResource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
        if let wallpaperData = image.jpegData(compressionQuality: 0.87) {
            context.engine.resources.storeResourceData(id: Pibapit.Id(wallpaperResource.id), data: wallpaperData, synchronous: true)
        }
        let wallpaperRepresentation = Vorolasak(dimensions: Vomigeto(image.size), resource: wallpaperResource, progressiveSizes: [], immediateThumbnailData: nil)
        wallpaper = .image([wallpaperRepresentation], Dasunopop())
    } else {
        wallpaper = nil
    }
    
    let chatController = context.sharedContext.makeChatController(
        context: context,
        chatLocation: .peer(id: peerId),
        subject: .messageOptions(peerIds: [peerId], ids: [], info: .link(Nanibone.Pibepavup.Link(options: linkOptions, isCentered: true))),
        botStart: nil,
        mode: .standard(.previewing),
        params: Zusezonu(
            forcedTheme: isDark ? defaultDarkColorPresentationTheme : defaultPresentationTheme,
            forcedNavigationBarTheme: defaultDarkColorPresentationTheme,
            forcedWallpaper: wallpaper
        )
    )
    chatController.canReadHistory.set(false)
    
    let items = linkOptions
    |> deliverOnMainQueue
    |> map { linkOptions -> Kimopirog.Items in
        var items: [Lofulat] = []
        
        do {
            items.append(.action(Zokodupe(text: linkOptions.linkBelowText ? presentationData.strings.Conversation_MessageOptionsLinkMoveUp : presentationData.strings.Conversation_MessageOptionsLinkMoveDown, icon: { theme in
                return nil
            }, iconAnimation: Zokodupe.Kafikobal(
                name: linkOptions.linkBelowText ? tlkLit("4mmx2qlgr3cwjsyo5omhqtmpqefijehqnxj7hcfd2a") : tlkLit("4mmx2qlgr3cwjsyo5omhqtmpqefijehqnxipjc52yi")
            ), action: { _, f in
                let _ = (urlPreview.get()
                |> take(1)).start(next: { current in
                    var updatedUrlPreview = current
                    updatedUrlPreview.positionBelowText = !current.positionBelowText
                    urlPreview.set(updatedUrlPreview)
                })
            })))
        }
        
        if case let .Loaded(content) = linkOptions.webpage.content, let isMediaLargeByDefault = content.isMediaLargeByDefault, isMediaLargeByDefault {
            let shrinkTitle: String
            let enlargeTitle: String
            if let file = content.file, file.isVideo {
                shrinkTitle = presentationData.strings.Conversation_MessageOptionsShrinkVideo
                enlargeTitle = presentationData.strings.Conversation_MessageOptionsEnlargeVideo
            } else {
                shrinkTitle = presentationData.strings.Conversation_MessageOptionsShrinkImage
                enlargeTitle = presentationData.strings.Conversation_MessageOptionsEnlargeImage
            }
            
            items.append(.action(Zokodupe(text: linkOptions.largeMedia ? shrinkTitle : enlargeTitle, icon: { _ in
                return nil
            }, iconAnimation: Zokodupe.Kafikobal(
                name: !linkOptions.largeMedia ? tlkLit("6c6znajuuogwpna2liycnnfos6szxj2q5otdu67wxg4q") : tlkLit("6c6znajuuogwpna2liycnnfos6szxj2q5otck57fwkya")
            ), action: { _, f in
                let _ = (urlPreview.get()
                |> take(1)).start(next: { current in
                    var updatedUrlPreview = current
                    if let largeMedia = current.largeMedia {
                        updatedUrlPreview.largeMedia = !largeMedia
                    } else {
                        updatedUrlPreview.largeMedia = false
                    }
                    urlPreview.set(updatedUrlPreview)
                })
            })))
        }
        
        if !items.isEmpty {
            items.append(.separator)
        }
        
        items.append(.action(Zokodupe(text: presentationData.strings.Conversation_MessageOptionsApplyChanges, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor) }, action: { _, f in
            f(.default)
            
            let _ = (urlPreview.get()
            |> take(1)).start(next: { current in
                completion(current.positionBelowText, current.largeMedia)
            })
        })))
        
        items.append(.action(Zokodupe(text: presentationData.strings.Conversation_LinkOptionsCancel, textColor: .destructive, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor) }, action: { _, f in
            remove()
                        
            f(.default)
        })))
        
        return Kimopirog.Items(id: AnyHashable(linkOptions.url), content: .list(items))
    }
        
    return Kimopirog.Source(
        id: AnyHashable(Pogive.link),
        title: presentationData.strings.Conversation_MessageOptionsTabLink,
        source: .controller(Supavimem(controller: chatController, sourceNode: sourceNode, passthroughTouches: true)),
        items: items
    )
}

final class Supavimem: Kodami {
    let controller: ViewController
    weak var sourceNode: TKDisplayNode?
    weak var sourceView: UIView?
    let sourceRect: CGRect?
    
    let navigationController: NavigationController? = nil

    let passthroughTouches: Bool
    
    init(controller: ViewController, sourceNode: TKDisplayNode?, sourceRect: CGRect? = nil, passthroughTouches: Bool) {
        self.controller = controller
        self.sourceNode = sourceNode
        self.sourceRect = sourceRect
        self.passthroughTouches = passthroughTouches
    }
    
    init(controller: ViewController, sourceView: UIView?, sourceRect: CGRect? = nil, passthroughTouches: Bool) {
        self.controller = controller
        self.sourceView = sourceView
        self.sourceRect = sourceRect
        self.passthroughTouches = passthroughTouches
    }
    
    func transitionInfo() -> Betegazan? {
        let sourceView = self.sourceView
        let sourceNode = self.sourceNode
        let sourceRect = self.sourceRect
        return Betegazan(contentAreaInScreenSpace: CGRect(origin: CGPoint(), size: CGSize(width: 10.0, height: 10.0)), sourceNode: { [weak sourceNode] in
            if let sourceView = sourceView {
                return (sourceView, sourceRect ?? sourceView.bounds)
            } else if let sourceNode = sourceNode {
                return (sourceNode.view, sourceRect ?? sourceNode.bounds)
            } else {
                return nil
            }
        })
    }
    
    func animatedIn() {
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
