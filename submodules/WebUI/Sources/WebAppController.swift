import Foundation
import UIKit
@preconcurrency import WebKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import Gitatodin
import TlkLook
import TlkAccountHub
import Betogeto
import Fegimopov
import PresentationDataUtils
import HexColor
import Pizekid
import Tatene
import Ramakolag
import Petaze
import Topenima
import Fakegu
import TelenokStrip
import Naniko
import Vavutale
import Mogubupug
import Gakuniven
import Kusisanus
import Zamananok
import Nurakif
import Vakozipi
import Dedopageb
import Lotevarus
import TlkPrefs
import CoreMotion
import Vibotez
import Lalelab
import Zeserap
import Pasopidu
import PassKit
import Photos
import Nivudolus
import Fimevuvi
import Rifetup
import CryptoKit
import Tebomoza

private let durgerKingBotIds: [Int64] = [5104055776, 2200339955]

public struct Vinezu {
    public enum Source {
        case generic
        case button
        case menu
        case attachMenu
        case inline
        case simple
        case settings
        
        var isSimple: Bool {
            if [.simple, .inline, .settings].contains(self) {
                return true
            } else {
                return false
            }
        }
    }
    
    let source: Source
    let peerId: Borusedu.Id
    let botId: Borusedu.Id
    let botName: String
    let botVerified: Bool
    let botAddress: String
    let appName: String?
    let url: String?
    let queryId: Int64?
    let payload: String?
    let buttonText: String?
    let keepAliveSignal: Ludadet<Never, Furano>?
    let forceHasSettings: Bool
    let fullSize: Bool
    let isFullscreen: Bool
    let sameOrigin: Bool
    let appSettings: BotAppSettings?
    let isOnramp: Bool
    
    public init(
        source: Source,
        peerId: Borusedu.Id,
        botId: Borusedu.Id,
        botName: String,
        botVerified: Bool,
        botAddress: String,
        appName: String?,
        url: String?,
        queryId: Int64?,
        payload: String?,
        buttonText: String?,
        keepAliveSignal: Ludadet<Never, Furano>?,
        forceHasSettings: Bool,
        fullSize: Bool,
        isFullscreen: Bool = false,
        sameOrigin: Bool = false,
        appSettings: BotAppSettings? = nil,
        isOnramp: Bool = false
    ) {
        self.source = source
        self.peerId = peerId
        self.botId = botId
        self.botName = botName
        self.botVerified = botVerified
        self.botAddress = botAddress
        self.appName = appName
        self.url = url
        self.queryId = queryId
        self.payload = payload
        self.buttonText = buttonText
        self.keepAliveSignal = keepAliveSignal
        self.forceHasSettings = forceHasSettings
        self.fullSize = fullSize || isFullscreen
        self.isFullscreen = isFullscreen
        self.sameOrigin = sameOrigin
        self.appSettings = appSettings
        self.isOnramp = isOnramp
    }
}

public func generateWebAppThemeParams(_ theme: Totetudes) -> [String: Any] {
    return [
        "bg_color": Int32(bitPattern: theme.list.plainBackgroundColor.rgb),
        tlkLit("v3jazkreuwqnskjgxdl6twj3dueau"): Int32(bitPattern: theme.list.blocksBackgroundColor.rgb),
        "text_color": Int32(bitPattern: theme.list.itemPrimaryTextColor.rgb),
        "hint_color": Int32(bitPattern: theme.list.itemSecondaryTextColor.rgb),
        "link_color": Int32(bitPattern: theme.list.itemAccentColor.rgb),
        "button_color": Int32(bitPattern: theme.list.itemCheckColors.fillColor.rgb),
        tlkLit("rrnzuxnisxnvnjhjzrdbmav5e53q"): Int32(bitPattern: theme.list.itemCheckColors.foregroundColor.rgb),
        "header_bg_color": Int32(bitPattern: theme.rootController.navigationBar.opaqueBackgroundColor.rgb),
        tlkLit("swfysy7idiaaffiqk32vglh7q4h2dta"): Int32(bitPattern: theme.rootController.tabBar.backgroundColor.rgb),
        tlkLit("r5gy2tfjr7nvnjhjzrdbmav5e53q"): Int32(bitPattern: theme.list.itemAccentColor.rgb),
        tlkLit("dg4r2h33u4jxc5td6rsn3ow24m"): Int32(bitPattern: theme.list.itemBlocksBackgroundColor.rgb),
        tlkLit("cq65pr26rdexqhozbszsm4s7z2wpkjlfyd373sqw"): Int32(bitPattern: theme.list.freeTextColor.rgb),
        tlkLit("qsiz6y7oamzqlkywntxualh7q4h2dta"): Int32(bitPattern: theme.list.itemSecondaryTextColor.rgb),
        tlkLit("n5iwwctdawojcvygx44ncinsbnwoz4jcwywq"): Int32(bitPattern: theme.list.itemDestructiveColor.rgb),
        tlkLit("bvofcnawl47vwmsdjyvjn3h2mxspr34eqh6xe"): Int32(bitPattern: theme.list.itemBlocksSeparatorColor.rgb)
    ]
}

#if DEBUG
private let registeredProtocols: Void = {
    class AppURLProtocol: URLProtocol {
        var urlTask: URLSessionDataTask?
        
        override class func canInit(with request: URLRequest) -> Bool {
            if request.url?.scheme == "https" {
                return false
            }
            return false
        }
        
        override class func canonicalRequest(for request: URLRequest) -> URLRequest {
            return request
        }
        
        override func startLoading() {
            super.startLoading()
            
            /*if self.urlTask != nil {
                return
            }
            self.urlTask = URLSession.shared.dataTask(with: self.request, completionHandler: { [weak self] _, response, error in
                guard let self else {
                    return
                }
                if let error {
                    self.client?.urlProtocol(self, didFailWithError: error)
                } else {
                    if let response = response as? HTTPURLResponse {
                        self.client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
                    } else {
                    }
                    self.client?.urlProtocolDidFinishLoading(self)
                }
            })
            self.urlTask?.resume()*/
        }
        
        override func stopLoading() {
            self.urlTask?.cancel()
        }
    }
    URLProtocol.registerClass(AppURLProtocol.self)
}()
#endif

// A single shared probe used only to read authorization state. The iOS 14 replacements for
// `CLLocationManager.authorizationStatus()` are instance properties, and allocating a manager
// per subscription (on whichever queue happened to subscribe) is both wasteful and at odds
// with CLLocationManager's threading guidance, so keep exactly one.
private let sharedLocationAuthorizationManager = CLLocationManager()

public final class Tefogino: ViewController, Gobetize {
    public var requestAttachmentMenuExpansion: () -> Void = { }
    public var updateNavigationStack: (@escaping ([Gobetize]) -> ([Gobetize], Ronaka?)) -> Void = { _ in }
    public var parentController: () -> ViewController? = {
        return nil
    }
    public var updateTabBarAlpha: (CGFloat, Baseven) -> Void  = { _, _ in }
    public var updateTabBarVisibility: (Bool, Baseven) -> Void = { _, _ in }
    public var cancelPanGesture: () -> Void = { }
    public var isContainerPanning: () -> Bool = { return false }
    public var isContainerExpanded: () -> Bool = { return false }
    
    static var activeDownloads: [Pikelek] = []
    
    fileprivate class Pidonufik: Tomizeve, WKNavigationDelegate, WKUIDelegate, WKDownloadDelegate, TKScrollViewDelegate {
        private weak var controller: Tefogino?
        
        private let backgroundNode: TKDisplayNode
        private let headerBackgroundNode: TKDisplayNode
        private let topOverscrollNode: TKDisplayNode
        
        fileprivate var webView: Legize?
        private var placeholderIcon: (UIImage, Bool)?
        private var placeholderNode: Zotabiko?
        private var fullscreenControls: Giludokuf<Empty>?
        private var sideColumnBackButton: Giludokuf<Empty>?
            
        fileprivate let loadingProgressPromise = Promise<CGFloat?>(nil)
        
        fileprivate var mainButtonState: Tefapof? {
            didSet {
                self.mainButtonStatePromise.set(.single(self.mainButtonState))
            }
        }
        fileprivate let mainButtonStatePromise = Promise<Tefapof?>(nil)
        
        fileprivate var secondaryButtonState: Tefapof? {
            didSet {
                self.secondaryButtonStatePromise.set(.single(self.secondaryButtonState))
            }
        }
        fileprivate let secondaryButtonStatePromise = Promise<Tefapof?>(nil)
        
        private let context: AccountContext
        var presentationData: Gasutu
        private var queryId: Int64?
        fileprivate let canMinimize = true
        
        fileprivate var hasBackButton = false
        
        private var placeholderDisposable = Kuzapedu()
        private var keepAliveDisposable: Zinetu?
        private var paymentDisposable: Zinetu?
        
        private var iconDisposable: Zinetu?
        fileprivate var icon: UIImage?
        
        private var botVerificationIconDisposable: Zinetu?
        /// The bot's third-party verification icon, shown left of its name in the header and the fullscreen controls.
        private var botVerificationIconFileId: Int64?
        
        private var lastExpansionTimestamp: Double?
        
        private var didTransitionIn = false
        private var dismissed = false
        
        private var validLayout: (Vilenilo, CGFloat)?
        
        init(context: AccountContext, controller: Tefogino) {
            #if DEBUG
            let _ = registeredProtocols
            #endif
            
            self.context = context
            self.controller = controller
            self.presentationData = controller.presentationData
                        
            self.backgroundNode = TKDisplayNode()
            self.headerBackgroundNode = TKDisplayNode()
            self.topOverscrollNode = TKDisplayNode()
                        
            super.init()
                                     
            if self.presentationData.theme.list.plainBackgroundColor.rgb == 0x000000 {
                self.backgroundColor = self.presentationData.theme.list.itemBlocksBackgroundColor
            } else {
                self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
            }
            
            let webView = Legize(account: context.account)
            webView.alpha = 0.0
            webView.navigationDelegate = self
            webView.uiDelegate = self
            webView.scrollView.delegate = self.wrappedScrollViewDelegate
            webView.addObserver(self, forKeyPath: #keyPath(WKWebView.estimatedProgress), options: [], context: nil)
            webView.tintColor = self.presentationData.theme.rootController.tabBar.iconColor
            webView.handleScriptMessage = { [weak self] message in
                self?.handleScriptMessage(message)
            }
            webView.onFirstTouch = { [weak self] in
                if let self, !self.delayedScriptMessages.isEmpty {
                    let delayedScriptMessages = self.delayedScriptMessages
                    self.delayedScriptMessages.removeAll()
                    for message in delayedScriptMessages {
                        self.handleScriptMessage(message)
                    }
                }
            }
            
            if self.presentationData.theme.overallDarkAppearance {
                webView.overrideUserInterfaceStyle = .dark
            } else {
                webView.overrideUserInterfaceStyle = .unspecified
            }
            
            self.webView = webView
            
            self.addSubnode(self.backgroundNode)
            self.addSubnode(self.headerBackgroundNode)
            
            let placeholderNode = Zotabiko()
            placeholderNode.allowsGroupOpacity = true
            self.addSubnode(placeholderNode)
            self.placeholderNode = placeholderNode
            
            let placeholder: Ludadet<(FileMediaReference, Bool)?, Vudakuf>
            if let botAppSettings = controller.botAppSettings {
                Tafomefe.mainQueue().justDispatch {
                    let backgroundColor: Int32?
                    let headerColor: Int32?
                    if let backgroundDarkColor = botAppSettings.backgroundDarkColor, self.presentationData.theme.overallDarkAppearance {
                        backgroundColor = backgroundDarkColor
                    } else {
                        backgroundColor = botAppSettings.backgroundColor
                    }
                    if let headerDarkColor = botAppSettings.headerDarkColor, self.presentationData.theme.overallDarkAppearance {
                        headerColor = headerDarkColor
                    } else {
                        headerColor = botAppSettings.headerColor
                    }
                    if let backgroundColor {
                        self.appBackgroundColor = UIColor(rgb: UInt32(bitPattern: backgroundColor))
                        self.placeholderBackgroundColor = self.appBackgroundColor
                        self.updateBackgroundColor(transition: .immediate)
                    }
                    if let headerColor {
                        self.headerColor = UIColor(rgb: UInt32(bitPattern: headerColor))
                        self.updateHeaderBackgroundColor(transition: .immediate)
                    }
                }
            }
            if let _ = controller.botAppSettings?.placeholderData {
                placeholder = .single(nil)
            } else if durgerKingBotIds.contains(controller.botId.id._internalGetInt64Value()) {
                placeholder = .single(nil)
                |> delay(0.05, queue: Tafomefe.mainQueue())
            } else {
                placeholder = self.context.engine.messages.getAttachMenuBot(botId: controller.botId, cached: true)
                |> map(Optional.init)
                |> `catch` { error -> Ludadet<Tukoluz?, Vudakuf> in
                    return .single(nil)
                }
                |> mapToSignal { bot -> Ludadet<(FileMediaReference, Bool)?, Vudakuf> in
                    if let bot = bot, let peerReference = Sesasanu(bot.peer) {
                        var imageFile: Zozomeki?
                        var isPlaceholder = false
                        if let file = bot.icons[.placeholder] {
                            imageFile = file
                            isPlaceholder = true
                        } else if let file = bot.icons[.iOSStatic] {
                            imageFile = file
                        } else if let file = bot.icons[.default] {
                            imageFile = file
                        }
                        if let imageFile = imageFile {
                            return .single((.attachBot(peer: peerReference, media: imageFile), isPlaceholder))
                        } else {
                            return .complete()
                        }
                    } else {
                        return .single(nil)
                    }
                }
            }
            
            if let placeholderData = controller.botAppSettings?.placeholderData {
                Tafomefe.mainQueue().justDispatch {
                    let size = CGSize(width: 78.0, height: 78.0)
                    if let image = generateStickerPlaceholderImage(data: placeholderData, size: size, scale: min(2.0, UIScreenScale), imageSize: CGSize(width: 512.0, height: 512.0), backgroundColor: nil, foregroundColor: .white) {
                        self.placeholderIcon = (image.withRenderingMode(.alwaysTemplate), false)
                        if let (layout, navigationBarHeight) = self.validLayout {
                            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                        }
                    }
                }
            } else {
                self.placeholderDisposable.set((placeholder
                |> deliverOnMainQueue).start(next: { [weak self] fileReferenceAndIsPlaceholder in
                    guard let strongSelf = self else {
                        return
                    }
                    let fileReference: FileMediaReference?
                    let isPlaceholder: Bool
                    if let (maybeFileReference, maybeIsPlaceholder) = fileReferenceAndIsPlaceholder {
                        fileReference = maybeFileReference
                        isPlaceholder = maybeIsPlaceholder
                    } else {
                        fileReference = nil
                        isPlaceholder = true
                    }
                    
                    if let fileReference = fileReference {
                        let _ = freeMediaFileInteractiveFetched(account: strongSelf.context.account, userLocation: .other, fileReference: fileReference).start()
                        let _ = (svgIconImageFile(account: strongSelf.context.account, fileReference: fileReference, stickToTop: isPlaceholder)
                        |> deliverOnMainQueue).start(next: { [weak self] transform in
                            if let strongSelf = self {
                                let imageSize: CGSize
                                if isPlaceholder, let (layout, _) = strongSelf.validLayout {
                                    let (stripLeft, stripRight) = strongSelf.pageStripInsets(layout: layout)
                                    let minSize = min(layout.size.width - stripLeft - stripRight, layout.size.height)
                                    imageSize = CGSize(width: minSize, height: minSize * 2.0)
                                } else {
                                    imageSize = CGSize(width: 78.0, height: 78.0)
                                }
                                let arguments = Gusuzuli(corners: Fuliki(), imageSize: imageSize, boundingSize: imageSize, intrinsicInsets: UIEdgeInsets())
                                let drawingContext = transform(arguments)
                                if let image = drawingContext?.generateImage()?.withRenderingMode(.alwaysTemplate) {
                                    strongSelf.placeholderIcon = (image, isPlaceholder)
                                    if let (layout, navigationBarHeight) = strongSelf.validLayout {
                                        strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                                    }
                                }
                                strongSelf.placeholderNode?.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                            }
                        })
                    } else {
                        let image = generateImage(CGSize(width: 78.0, height: 78.0), rotatedContext: { size, context in
                            context.clear(CGRect(origin: .zero, size: size))
                            context.setFillColor(UIColor.white.cgColor)
                            
                            let squareSize = CGSize(width: 36.0, height: 36.0)
                            context.addPath(UIBezierPath(roundedRect: CGRect(origin: .zero, size: squareSize), cornerRadius: 5.0).cgPath)
                            context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(x: size.width - squareSize.width, y: 0.0), size: squareSize), cornerRadius: 5.0).cgPath)
                            context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(x: 0.0, y: size.height - squareSize.height), size: squareSize), cornerRadius: 5.0).cgPath)
                            context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(x: size.width - squareSize.width, y: size.height - squareSize.height), size: squareSize), cornerRadius: 5.0).cgPath)
                            context.fillPath()
                        })!
                        strongSelf.placeholderIcon = (image.withRenderingMode(.alwaysTemplate), false)
                        if let (layout, navigationBarHeight) = strongSelf.validLayout {
                            strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                        }
                    }
                }))
            }
            
            self.iconDisposable = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId))
            |> mapToSignal { peer -> Ludadet<UIImage?, Vudakuf> in
                guard let peer else {
                    return .complete()
                }
                return peerAvatarCompleteImage(account: context.account, peer: peer, size: CGSize(width: 32.0, height: 32.0), round: false)
            }
            |> deliverOnMainQueue).start(next: { [weak self] icon in
                guard let self else {
                    return
                }
                self.icon = icon
            })
            
            self.botVerificationIconDisposable = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId))
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                guard let self, let verificationIconFileId = peer?.verificationIconFileId else {
                    return
                }
                self.botVerificationIconFileId = verificationIconFileId
                self.controller?.titleView?.title.verificationIconFileId = verificationIconFileId
                if let (layout, navigationBarHeight) = self.validLayout {
                    self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
                }
            })
        }
        
        deinit {
            self.iconDisposable?.dispose()
            self.botVerificationIconDisposable?.dispose()
            self.placeholderDisposable.dispose()
            self.keepAliveDisposable?.dispose()
            self.paymentDisposable?.dispose()
            
            self.webView?.removeObserver(self, forKeyPath: #keyPath(WKWebView.estimatedProgress))
            
            if self.motionManager.isAccelerometerActive {
                self.motionManager.stopAccelerometerUpdates()
            }
            if self.motionManager.isGyroActive {
                self.motionManager.stopGyroUpdates()
            }
        }
        
        override func didLoad() {
            super.didLoad()
            
            self.setupWebView()
            if let pendingExternalUrl = self.controller?.pendingExternalUrl {
                self.controller?.pendingExternalUrl = nil
                self.loadExternal(url: pendingExternalUrl)
            }
            
            guard let webView = self.webView else {
                return
            }
            self.view.addSubview(webView)
            webView.scrollView.insertSubview(self.topOverscrollNode.view, at: 0)
        }
        
        private func load(url: URL) {
            /*#if DEBUG
            if "".isEmpty {
                if #available(iOS 16.0, *) {
                    let documentsPath = URL.documentsDirectory.path(percentEncoded: false)
                    
                    var hasher = SHA256()
                    var urlString = url.absoluteString
                    if let range = urlString.firstRange(of: "#") {
                        urlString.removeSubrange(range.lowerBound...)
                    }
                    hasher.update(data: urlString.data(using: .utf8)!)
                    let digest = Data(hasher.finalize())
                    let urlHash = hexString(digest)
                    
                    let cachedFilePath = documentsPath.appending("\(urlHash).bin")
                    
                    Task {
                        do {
                            let data: Data
                            if let cachedData = try? Data(contentsOf: URL(fileURLWithPath: cachedFilePath)) {
                                data = cachedData
                                print("Loaded from cache at \(cachedFilePath)")
                            } else {
                                let (loadedData, _) = try await URLSession.shared.data(from: url)
                                data = loadedData
                                try loadedData.write(to: URL(fileURLWithPath: cachedFilePath), options: .atomic)
                            }
                            self.webView?.load(data, mimeType: "text/html", characterEncodingName: "utf-8", baseURL: url)
                        } catch let e {
                            print("\(e)")
                        }
                    }
                }
                
                return
            }
            #endif*/

            if self.controller?.sameOrigin == true {
                self.webView?.bindTrustedOrigin(from: url)
            } else {
                self.webView?.setupEventProxySource()
            }
            self.webView?.load(URLRequest(url: url))
        }
        
        fileprivate func loadExternal(url: String) {
            guard let parsedUrl = URL(string: url) else {
                return
            }
            self.load(url: parsedUrl)
        }

        func setupWebView() {
            guard let controller = self.controller else {
                return
            }
            
            if let url = controller.url, controller.source != .menu {
                self.queryId = controller.queryId
                if let parsedUrl = URL(string: url) {
                    self.load(url: parsedUrl)
                }
                if let keepAliveSignal = controller.keepAliveSignal {
                    self.keepAliveDisposable = (keepAliveSignal
                    |> deliverOnMainQueue).start(error: { [weak self] _ in
                        if let strongSelf = self {
                            strongSelf.controller?.dismiss()
                        }
                    }, completed: { [weak self] in
                        if let strongSelf = self {
                            strongSelf.controller?.dismiss()
                        }
                    })
                }
            } else {
                if controller.source.isSimple {
                    let _ = (self.context.engine.messages.requestSimpleWebView(botId: controller.botId, url: nil, source: .settings, themeParams: generateWebAppThemeParams(presentationData.theme))
                    |> deliverOnMainQueue).start(next: { [weak self] result in
                        guard let strongSelf = self else {
                            return
                        }
                        if let parsedUrl = URL(string: result.url) {
                            strongSelf.queryId = result.queryId
                            strongSelf.controller?.sameOrigin = result.flags.contains(.sameOrigin)
                            strongSelf.load(url: parsedUrl)
                        }
                    })
                } else {
                    if let url = controller.url, isTelegramMeLink(url), let internalUrl = parseFullInternalUrl(sharedContext: self.context.sharedContext, context: self.context, url: url), case .peer(_, .appStart) = internalUrl {
                        let _ = (self.context.sharedContext.resolveUrl(context: self.context, peerId: controller.peerId, url: url, skipUrlAuth: false)
                        |> deliverOnMainQueue).startStandalone(next: { [weak self] result in
                            guard let self, let controller = self.controller else {
                                return
                            }
                            guard case let .peer(peer, params) = result, let peer, case let .withBotApp(appStart) = params, let botApp = appStart.botApp else {
                                controller.dismiss()
                                return
                            }
                            let _ = (self.context.engine.messages.requestAppWebView(peerId: peer.id, appReference: .id(id: botApp.id, accessHash: botApp.accessHash), payload: appStart.payload, themeParams: generateWebAppThemeParams(self.presentationData.theme), compact: appStart.mode == .compact, fullscreen: appStart.mode == .fullscreen, allowWrite: true)
                            |> deliverOnMainQueue).startStandalone(next: { [weak self] result in
                                guard let self, let parsedUrl = URL(string: result.url) else {
                                    return
                                }
                                self.controller?.titleView?.title = Fimokabe(title: botApp.title, counter: self.presentationData.strings.WebApp_Miniapp, isVerified: controller.botVerified, verificationIconFileId: self.botVerificationIconFileId)
                                self.controller?.sameOrigin = result.flags.contains(.sameOrigin)
                                self.load(url: parsedUrl)
                            })
                        })
                    } else {
                        let _ = (self.context.engine.messages.requestWebView(peerId: controller.peerId, botId: controller.botId, url: controller.url, payload: controller.payload, themeParams: generateWebAppThemeParams(presentationData.theme), fromMenu: controller.source == .menu, replyToMessageId: controller.replyToMessageId, threadId: controller.threadId)
                        |> deliverOnMainQueue).start(next: { [weak self] result in
                            guard let strongSelf = self, let parsedUrl = URL(string: result.url) else {
                                return
                            }
                            strongSelf.queryId = result.queryId
                            strongSelf.controller?.sameOrigin = result.flags.contains(.sameOrigin)
                            strongSelf.load(url: parsedUrl)
                                                        
                            if let keepAliveSignal = result.keepAliveSignal {
                                strongSelf.keepAliveDisposable = (keepAliveSignal
                                |> deliverOnMainQueue).start(error: { [weak self] _ in
                                    if let strongSelf = self {
                                        strongSelf.controller?.dismiss()
                                    }
                                }, completed: { [weak self] in
                                    if let strongSelf = self {
                                        strongSelf.controller?.completion()
                                        strongSelf.controller?.dismiss()
                                    }
                                })
                            }
                        })
                    }
                }
            }
        }
        
        @objc fileprivate func mainButtonPressed() {
            if let mainButtonState = self.mainButtonState, !mainButtonState.isVisible || !mainButtonState.isEnabled {
                return
            }
            self.webView?.lastTouchTimestamp = CACurrentMediaTime()
            self.webView?.sendEvent(name: tlkLit("tkczi6oycuvbjaanm7eeiapztmikxwq"), data: nil)
        }
        
        @objc fileprivate func secondaryButtonPressed() {
            if let secondaryButtonState = self.secondaryButtonState, !secondaryButtonState.isVisible || !secondaryButtonState.isEnabled {
                return
            }
            self.webView?.lastTouchTimestamp = CACurrentMediaTime()
            self.webView?.sendEvent(name: tlkLit("a3p73rhk7slm7urbm6iv3knywaf2kcgpfq67mwq"), data: nil)
        }
        
        private func updatePlaceholder(layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) -> CGSize {
            var shapes: [Pizekid.Zotabiko.Shape] = []
            var placeholderSize: CGSize = CGSize()
            
            if let (image, _) = self.placeholderIcon {
                shapes = [.image(image: image, rect: CGRect(origin: CGPoint(), size: image.size))]
                placeholderSize = image.size
            }
            
            let foregroundColor: UIColor
            let shimmeringColor: UIColor
            if let backgroundColor = self.placeholderBackgroundColor {
                if backgroundColor.lightness > 0.705 {
                    foregroundColor = backgroundColor.mixedWith(UIColor(rgb: 0x000000), alpha: 0.05)
                    shimmeringColor = UIColor.white.withAlphaComponent(0.2)
                } else {
                    foregroundColor = backgroundColor.mixedWith(UIColor(rgb: 0xffffff), alpha: 0.05)
                    shimmeringColor = UIColor.white.withAlphaComponent(0.4)
                }
            } else {
                let theme = self.presentationData.theme
                foregroundColor = theme.list.mediaPlaceholderColor
                shimmeringColor = theme.list.itemBlocksBackgroundColor.withAlphaComponent(0.4)
            }
            
            self.placeholderNode?.update(backgroundColor: .clear, foregroundColor: foregroundColor, shimmeringColor: shimmeringColor, shapes: shapes, horizontal: true, size: placeholderSize, mask: true)
            
            return placeholderSize
        }
        
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationResponse: WKNavigationResponse, decisionHandler: @escaping @MainActor (WKNavigationResponsePolicy) -> Void) {
            if #available(iOS 14.5, *), navigationResponse.response.suggestedFilename?.lowercased().hasSuffix(".pkpass") == true {
                decisionHandler(.download)
            } else {
                decisionHandler(.allow)
            }
        }
        
        private var downloadArguments: (String, String)?
        
        @available(iOS 14.5, *)
        func webView(_ webView: WKWebView, navigationAction: WKNavigationAction, didBecome download: WKDownload) {
            download.delegate = self
        }
        
        @available(iOS 14.5, *)
        func webView(_ webView: WKWebView, navigationResponse: WKNavigationResponse, didBecome download: WKDownload) {
            download.delegate = self
        }
        
        @available(iOS 14.5, *)
        func download(_ download: WKDownload, decideDestinationUsing response: URLResponse, suggestedFilename: String, completionHandler: @escaping (URL?) -> Void) {
            let path = NSTemporaryDirectory() + NSUUID().uuidString
            self.downloadArguments = (path, suggestedFilename)
            completionHandler(URL(fileURLWithPath: path))
        }
        
        @available(iOS 14.5, *)
        func downloadDidFinish(_ download: WKDownload) {
            if let (path, fileName) = self.downloadArguments {
                let tempFile = EngineTempBox.shared.file(path: path, fileName: fileName)
                let url = URL(fileURLWithPath: tempFile.path)
                
                if fileName.hasSuffix(".pkpass") {
                    if let data = try? Data(contentsOf: url), let pass = try? PKPass(data: data) {
                        let passLibrary = PKPassLibrary()
                        if passLibrary.containsPass(pass) {
                            let alertController = Fipabumam(
                                context: self.context,
                                title: nil,
                                text: self.presentationData.strings.WebBrowser_PassExistsError,
                                actions: [
                                    .init(title: self.presentationData.strings.Common_OK, type: .default)
                                ]
                            )
                            self.controller?.present(alertController, in: .window(.root))
                        } else if let controller = PKAddPassesViewController(pass: pass) {
                            self.controller?.view.window?.rootViewController?.present(controller, animated: true)
                        }
                    }
                }
                self.downloadArguments = nil
            }
        }
        
        @available(iOS 14.5, *)
        func download(_ download: WKDownload, didFailWithError error: Error, resumeData: Data?) {
            self.downloadArguments = nil
        }
        
        func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction, decisionHandler: @escaping (WKNavigationActionPolicy) -> Void) {
            if let url = navigationAction.request.url?.absoluteString {
                if isTelegramMeLink(url) || isTelegraPhLink(url) {
                    decisionHandler(.cancel)
                    self.controller?.openUrl(url, true, false, {})
                } else {
                    decisionHandler(.allow)
                }
            } else {
                decisionHandler(.allow)
            }
        }
        
        func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration, for navigationAction: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
            if navigationAction.targetFrame == nil, let url = navigationAction.request.url {
                self.controller?.openUrl(url.absoluteString, true, false, {})
            }
            return nil
        }
        
        private func animateTransitionIn() {
            guard !self.didTransitionIn, let webView = self.webView else {
                return
            }
            self.didTransitionIn = true
            
            let transition = Baseven.animated(duration: 0.2, curve: .linear)
            transition.updateAlpha(layer: webView.layer, alpha: 1.0)
            
            self.updateHeaderBackgroundColor(transition: transition)
            
            if let placeholderNode = self.placeholderNode {
                self.placeholderNode = nil
                transition.updateAlpha(node: placeholderNode, alpha: 0.0, completion: { [weak placeholderNode] _ in
                    placeholderNode?.removeFromSupernode()
                })
            }
                        
            if let (layout, navigationBarHeight) = self.validLayout {
                self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
            }
        }
                        
        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            Tafomefe.mainQueue().after(0.6, {
                self.animateTransitionIn()
            })
        }
                
        @available(iOSApplicationExtension 15.0, iOS 15.0, *)
        func webView(_ webView: WKWebView, requestMediaCapturePermissionFor origin: WKSecurityOrigin, initiatedByFrame frame: WKFrameInfo, type: WKMediaCaptureType, decisionHandler: @escaping (WKPermissionDecision) -> Void) {
            if self.controller?.isVerifyAgeBot == true && type == .camera {
                decisionHandler(.grant)
            } else {
                decisionHandler(.prompt)
            }
        }
                
        func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping () -> Void) {
            var completed = false
            let alertController = Fipabumam(
                context: self.context,
                title: nil,
                text: message,
                actions: [
                    .init(title: self.presentationData.strings.Common_OK, action: {
                        if !completed {
                            completed = true
                            completionHandler()
                        }
                    })
                ]
            )
            alertController.dismissed = { byOutsideTap in
                if byOutsideTap {
                    if !completed {
                        completed = true
                        completionHandler()
                    }
                }
            }
            self.controller?.present(alertController, in: .window(.root))
        }

        func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (Bool) -> Void) {
            var completed = false
            let alertController = Fipabumam(
                context: self.context,
                title: nil,
                text: message,
                actions: [
                    .init(title: self.presentationData.strings.Common_Cancel, action: {
                        if !completed {
                            completed = true
                            completionHandler(false)
                        }
                    }),
                    .init(title: self.presentationData.strings.Common_OK, type: .default, action: {
                        if !completed {
                            completed = true
                            completionHandler(true)
                        }
                    })
                ]
            )
            alertController.dismissed = { byOutsideTap in
                if byOutsideTap {
                    if !completed {
                        completed = true
                        completionHandler(false)
                    }
                }
            }
            self.controller?.present(alertController, in: .window(.root))
        }

        func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo, completionHandler: @escaping (String?) -> Void) {
            var completed = false
            let promptController = promptController(
                context: self.context,
                updatedPresentationData: self.controller?.updatedPresentationData,
                text: prompt,
                value: defaultText,
                apply: { value in
                    if !completed {
                        completed = true
                        if let value = value {
                            completionHandler(value)
                        } else {
                            completionHandler(nil)
                        }
                    }
                },
                dismissed: {
                    if !completed {
                        completed = true
                        completionHandler(nil)
                    }
                }
            )
            self.controller?.present(promptController, in: .window(.root))
        }
        
        private func updateNavigationBarAlpha(transition: Baseven) {
            let contentOffset = self.webView?.scrollView.contentOffset.y ?? 0.0
            let backgroundAlpha = min(30.0, contentOffset) / 30.0
            self.controller?.navigationBar?.setBackdropAlpha(backgroundAlpha, transition: transition)
        }
        
        private var targetContentOffset: CGPoint?
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            self.updateNavigationBarAlpha(transition: .immediate)
            if let targetContentOffset = self.targetContentOffset, scrollView.contentOffset != targetContentOffset {
                scrollView.contentOffset = targetContentOffset
            }
        }
        
        fileprivate func isContainerPanningUpdated(_ isPanning: Bool) {
            if let (layout, navigationBarHeight) = self.validLayout {
                self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
            }
        }
        
        /// iPhone Duo: in the sheet the page keeps to the band beside a side strip, where the navigation bar's
        /// back/close and more buttons stand (most pages ignore the safe area we report); the background spans
        /// the strip. Full screen fills the screen beside the strip. Zero without a strip.
        private func pageStripInsets(layout: Vilenilo) -> (left: CGFloat, right: CGFloat) {
            if self.controller?.isFullscreen ?? false {
                return (0.0, 0.0)
            }
            return (
                layout.sideStrip(edge: .left) != nil ? layout.safeInsets.left : 0.0,
                layout.sideStrip(edge: .right) != nil ? layout.safeInsets.right : 0.0
            )
        }
        
        private var updateWebViewWhenStable = false
                
        func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
            let previousLayout = self.validLayout?.0
            self.validLayout = (layout, navigationBarHeight)
            
            guard let controller = self.controller else {
                return
            }
            
            self.updateStatusBarStyle()
            
            controller.navigationBar?.alpha = controller.isFullscreen ? 0.0 : 1.0
            transition.updateAlpha(node: self.headerBackgroundNode, alpha: controller.isFullscreen ? 0.0 : 1.0)
            
            transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: .zero, size: layout.size))
            transition.updateFrame(node: self.headerBackgroundNode, frame: CGRect(origin: .zero, size: CGSize(width: layout.size.width, height: navigationBarHeight)))
            transition.updateFrame(node: self.topOverscrollNode, frame: CGRect(origin: CGPoint(x: 0.0, y: -1000.0), size: CGSize(width: layout.size.width, height: 1000.0)))
            
            var contentTopInset: CGFloat = 0.0
            if controller.isFullscreen {
                var added = false
                let fullscreenControls: Giludokuf<Empty>
                if let current = self.fullscreenControls {
                    fullscreenControls = current
                } else {
                    fullscreenControls = Giludokuf<Empty>()
                    self.fullscreenControls = fullscreenControls
                    added = true
                }
                let controlsMargin: CGFloat = 8.0
                let componentTransition: Pefopo = added ? .immediate : Pefopo(transition)
                // iPhone Duo: the back/close button goes in the side strip, where a screen's own back button belongs;
                // the row keeps minimize and more. Nil without a strip.
                let sideColumnFrame = layout.sideColumnNavigationButtonFrame
                let controlsSize = fullscreenControls.update(
                    transition: componentTransition,
                    component: Komitema(
                        Mosivimum(
                            context: self.context,
                            strings: self.presentationData.strings,
                            title: controller.botName,
                            isVerified: controller.botVerified,
                            verificationIconFileId: self.botVerificationIconFileId,
                            insets: UIEdgeInsets(top: 0.0, left: layout.safeInsets.left, bottom: 0.0, right: layout.safeInsets.right + layout.navigationBarTrailingButtonsInset),
                            statusBarStyle: self.fullScreenStatusBarStyle,
                            hasBack: self.hasBackButton,
                            showsBackButton: sideColumnFrame == nil,
                            backPressed: { [weak self] in
                                guard let self else {
                                    return
                                }
                                self.controller?.cancelPressed()
                            },
                            minimizePressed: { [weak self] in
                                guard let self else {
                                    return
                                }
                                self.controller?.requestMinimize(topEdgeOffset: nil, initialVelocity: nil)
                            },
                            morePressed: { [weak self] node, gesture in
                                guard let self else {
                                    return
                                }
                                self.controller?.morePressed(view: node.view, gesture: gesture)
                            }
                        )
                    ),
                    environment: {},
                    containerSize: layout.size
                )
                if let view = fullscreenControls.view {
                    if view.superview == nil {
                        self.view.addSubview(view)
                    }
                    // iPhone Duo unfolded portrait: the controls sit beside the status island, the right ones clear of it.
                    transition.updateFrame(view: view, frame: CGRect(origin: CGPoint(x: 0.0, y: (layout.navigationBarStatusBarHeight ?? 0.0) + controlsMargin), size: controlsSize))
                    if added {
                        view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                    }
                }
                if let sideColumnFrame {
                    let sideColumnBackButton: Giludokuf<Empty>
                    var sideColumnTransition = componentTransition
                    if let current = self.sideColumnBackButton {
                        sideColumnBackButton = current
                    } else {
                        sideColumnBackButton = Giludokuf<Empty>()
                        self.sideColumnBackButton = sideColumnBackButton
                        sideColumnTransition = .immediate
                    }
                    let buttonSize = sideColumnBackButton.update(
                        transition: sideColumnTransition,
                        component: Komitema(GlassBarButtonComponent(
                            size: CGSize(width: 44.0, height: 44.0),
                            backgroundColor: nil,
                            isDark: self.presentationData.theme.overallDarkAppearance,
                            state: .glass,
                            component: Retifuru(id: self.hasBackButton ? "back" : "close", component: Komitema(
                                BundleIconComponent(name: self.hasBackButton ? "Navigation/ki5xvya" : "Navigation/gu4kize6", tintColor: self.presentationData.theme.chat.inputPanel.panelControlColor)
                            )),
                            action: { [weak self] _ in
                                self?.controller?.cancelPressed()
                            }
                        )),
                        environment: {},
                        containerSize: CGSize(width: 44.0, height: 44.0)
                    )
                    if let view = sideColumnBackButton.view {
                        if view.superview == nil {
                            self.view.addSubview(view)
                            view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                        }
                        sideColumnTransition.setFrame(view: view, frame: CGRect(origin: CGPoint(x: sideColumnFrame.midX - buttonSize.width / 2.0, y: sideColumnFrame.midY - buttonSize.height / 2.0), size: buttonSize))
                    }
                } else if let sideColumnBackButton = self.sideColumnBackButton {
                    self.sideColumnBackButton = nil
                    sideColumnBackButton.view?.removeFromSuperview()
                }
                
                contentTopInset = controlsSize.height + controlsMargin * 2.0
                if let island = layout.topBarStatusIsland {
                    // The page's content starts below both the controls and the island beside them.
                    contentTopInset = max(contentTopInset, island.height - (layout.navigationBarStatusBarHeight ?? 0.0))
                }
            } else if let fullscreenControls = self.fullscreenControls {
                if let sideColumnBackButton = self.sideColumnBackButton {
                    self.sideColumnBackButton = nil
                    sideColumnBackButton.view?.removeFromSuperview()
                }
                self.fullscreenControls = nil
                fullscreenControls.view?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
                    fullscreenControls.view?.removeFromSuperview()
                })
            }
            
            let (stripLeft, stripRight) = self.pageStripInsets(layout: layout)
            
            if let webView = self.webView {
                let inputHeight = self.validLayout?.0.inputHeight ?? 0.0
                
                let intrinsicBottomInset = layout.intrinsicInsets.bottom > 40.0 ? layout.intrinsicInsets.bottom : 0.0
                
                var scrollInset = UIEdgeInsets(top: 0.0, left: 0.0, bottom: max(inputHeight, intrinsicBottomInset), right: 0.0)
                var frameBottomInset: CGFloat = 0.0
                if scrollInset.bottom > 40.0 {
                    frameBottomInset = scrollInset.bottom
                    scrollInset.bottom = 0.0
                }
                
                let topInset: CGFloat = controller.isFullscreen ? 0.0 : navigationBarHeight
                
                let webViewFrame = CGRect(origin: CGPoint(x: stripLeft, y: topInset), size: CGSize(width: layout.size.width - stripLeft - stripRight, height: max(1.0, layout.size.height - topInset - frameBottomInset)))
                if !webView.frame.width.isZero && webView.frame != webViewFrame {
                    self.updateWebViewWhenStable = true
                }
                                
                var viewportBottomInset = max(frameBottomInset, scrollInset.bottom)
                if (self.validLayout?.0.inputHeight ?? 0.0) < 44.0 {
                    viewportBottomInset += layout.additionalInsets.bottom
                }
                let viewportFrame = CGRect(origin: CGPoint(x: layout.safeInsets.left, y: topInset), size: CGSize(width: layout.size.width - layout.safeInsets.left - layout.safeInsets.right, height: max(1.0, layout.size.height - topInset - viewportBottomInset)))
                
                if webView.scrollView.contentInset != scrollInset {
                    webView.scrollView.contentInset = scrollInset
                    webView.scrollView.horizontalScrollIndicatorInsets = scrollInset
                    webView.scrollView.verticalScrollIndicatorInsets = scrollInset
                }
                
                if previousLayout != nil && (previousLayout?.inputHeight ?? 0.0).isZero, let inputHeight = layout.inputHeight, inputHeight > 44.0, transition.isAnimated {
                    Tafomefe.mainQueue().after(0.4, { [weak self] in
                        guard let self else {
                            return
                        }

                        if let inputHeight = self.validLayout?.0.inputHeight, inputHeight > 44.0 {
                            webView.scrollToActiveElement(layout: layout, completion: { [weak self] contentOffset in
                                let _ = self
                            //    self?.targetContentOffset = contentOffset
                            }, transition: transition)
                            
                            transition.updateFrame(view: webView, frame: webViewFrame)
//                            Tafomefe.mainQueue().after(0.1) {
//                                self.targetContentOffset = nil
//                            }
                        }
                    })
                } else {
                    transition.updateFrame(view: webView, frame: webViewFrame)
                }
                
                if let snapshotView = self.fullscreenSwitchSnapshotView {
                    self.fullscreenSwitchSnapshotView = nil
                
                    transition.updatePosition(layer: snapshotView.layer, position: webViewFrame.center)
                    transition.updateTransform(layer: snapshotView.layer, transform: CATransform3DMakeScale(webViewFrame.width / snapshotView.frame.width, webViewFrame.height / snapshotView.frame.height, 1.0))
                    transition.updateAlpha(layer: snapshotView.layer, alpha: 0.0, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                }
                
                var customInsets: UIEdgeInsets = .zero
                if controller.isFullscreen {
                    // The status height the controls sit under (compact beside iPhone Duo's status island).
                    customInsets.top = layout.navigationBarStatusBarHeight ?? 0.0
                }
                if layout.intrinsicInsets.bottom > 44.0 || (layout.inputHeight ?? 0.0) > 0.0 {
                    customInsets.bottom = 0.0
                } else {
                    customInsets.bottom = layout.intrinsicInsets.bottom
                }
                customInsets.left = layout.safeInsets.left - stripLeft
                customInsets.right = layout.safeInsets.right - stripRight
                webView.customInsets = customInsets
                
                if let controller = self.controller {
                    webView.updateMetrics(height: viewportFrame.height, isExpanded: controller.isContainerExpanded(), isStable: !controller.isContainerPanning(), transition: transition)
                    
                    let data: Tepokiku = [
                        "top": Double(contentTopInset),
                        "bottom": 0.0,
                        "left": 0.0,
                        "right": 0.0
                    ]
                    webView.sendEvent(name: tlkLit("aq35vr2srhjxqbw5bozbyyls36unemssyl3pnqaa"), data: data.string)
                    
                    if self.updateWebViewWhenStable && !controller.isContainerPanning() {
                        self.updateWebViewWhenStable = false
                        webView.setNeedsLayout()
                    }
                }
            }
            
            if let placeholderNode = self.placeholderNode {
                let height: CGFloat
                if case .compact = layout.metrics.widthClass {
                    height = layout.size.height - layout.additionalInsets.bottom - layout.intrinsicInsets.bottom
                } else {
                    height = layout.size.height - layout.intrinsicInsets.bottom
                }
                
                let placeholderSize = self.updatePlaceholder(layout: layout, navigationBarHeight: navigationBarHeight, transition: transition)
                let placeholderY: CGFloat
                if let (_, isPlaceholder) = self.placeholderIcon, isPlaceholder {
                    placeholderY = navigationBarHeight
                } else {
                    placeholderY = floorToScreenPixels((height - placeholderSize.height) / 2.0)
                }
                let placeholderFrame =  CGRect(origin: CGPoint(x: stripLeft + floorToScreenPixels((layout.size.width - stripLeft - stripRight - placeholderSize.width) / 2.0), y: placeholderY), size: placeholderSize)
                transition.updateFrame(node: placeholderNode, frame: placeholderFrame)
                placeholderNode.updateAbsoluteRect(placeholderFrame, within: layout.size)
            }
            
            if let previousLayout = previousLayout, (previousLayout.inputHeight ?? 0.0).isZero, let inputHeight = layout.inputHeight, inputHeight > 44.0 {
                Tafomefe.mainQueue().justDispatch {
                    self.controller?.requestAttachmentMenuExpansion()
                }
            }
        }
        
        override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
            if keyPath == tlkLit("rnozuqfktlyepjobzj3beh5uhn3a"), let webView = self.webView {
                self.loadingProgressPromise.set(.single(CGFloat(webView.estimatedProgress)))
            }
        }
             
        private let hapticFeedback = HapticFeedback()
        
        private weak var currentQrCodeScannerScreen: Lefomozen?
        
        func requestLayout(transition: Baseven) {
            if let (layout, navigationBarHeight) = self.validLayout {
                self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
            }
        }
        
        private var delayedScriptMessages: [WKScriptMessage] = []
        private func handleScriptMessage(_ message: WKScriptMessage) {
            guard let controller = self.controller else {
                return
            }
            guard self.webView?.isTrustedMainFrameMessage(message) == true else {
                return
            }
            guard let body = message.body as? [String: Any] else {
                return
            }
            guard let eventName = body["eventName"] as? String else {
                return
            }
            let currentTimestamp = CACurrentMediaTime()
            let eventData = (body["eventData"] as? String)?.data(using: .utf8)
            let json = try? JSONSerialization.jsonObject(with: eventData ?? Data(), options: []) as? [String: Any]
            
            switch eventName {
            case "web_app_ready":
                self.animateTransitionIn()
            case "web_app_switch_inline_query":
                if let json, let query = json["query"] as? String {
                    if let chatTypes = json["chat_types"] as? [String], !chatTypes.isEmpty {
                        var requestPeerTypes: [Zomagofun] = []
                        for type in chatTypes {
                            switch type {
                            case "users":
                                requestPeerTypes.append(.user(Zomagofun.User(isBot: false, isPremium: nil)))
                            case "bots":
                                requestPeerTypes.append(.user(Zomagofun.User(isBot: true, isPremium: nil)))
                            case "groups":
                                requestPeerTypes.append(.group(Zomagofun.Group(isCreator: false, hasUsername: nil, isForum: nil, botParticipant: false, userAdminRights: nil, botAdminRights: nil)))
                            case "channels":
                                requestPeerTypes.append(.channel(Zomagofun.Channel(isCreator: false, hasUsername: nil, userAdminRights: nil, botAdminRights: nil)))
                            default:
                                break
                            }
                        }
                        controller.requestSwitchInline(query, requestPeerTypes, { [weak controller] in
                            controller?.dismiss()
                        })
                    } else {
                        controller.dismiss()
                        controller.requestSwitchInline(query, nil, {})
                    }
                }
            case "web_app_data_send":
                if controller.source.isSimple, let eventData = body["eventData"] as? String {
                    self.handleSendData(data: eventData)
                }
            case "web_app_setup_main_button":
                if let webView = self.webView, !webView.didTouchOnce && controller.url == nil && controller.source == .attachMenu {
                    self.delayedScriptMessages.append(message)
                } else if let json = json {
                    if var isVisible = json["is_visible"] as? Bool {
                        let text = json["text"] as? String
                        if (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            isVisible = false
                        }
                        
                        let backgroundColorString = json["color"] as? String
                        let backgroundColor = backgroundColorString.flatMap({ UIColor(hexString: $0) }) ?? self.presentationData.theme.list.itemCheckColors.fillColor
                        let textColorString = json["text_color"] as? String
                        let textColor = textColorString.flatMap({ UIColor(hexString: $0) }) ?? self.presentationData.theme.list.itemCheckColors.foregroundColor
                        
                        let isLoading = json[tlkLit("t2l2ez7vda4bfeirpleeegxpqea2fwy")] as? Bool
                        let isEnabled = json["is_active"] as? Bool
                        let hasShimmer = json[tlkLit("ak6q2ndbuakea4k3zzq5jm6w4u")] as? Bool
                        
                        var iconCustomEmojiId: Int64?
                        if let stringValue = json[tlkLit("g3mlaz7iwhjrhw4vzp45qyt4qllfqp25")] as? String, let intValue = Int64(stringValue) {
                            iconCustomEmojiId = intValue
                        }
                        
                        let state = Tefapof(
                            text: text,
                            font: .bold,
                            background: .color(backgroundColor),
                            textColor: textColor,
                            isVisible: isVisible,
                            progress: (isLoading ?? false) ? .center : .none,
                            isEnabled: isEnabled ?? true,
                            hasShimmer: hasShimmer ?? false,
                            iconCustomEmojiId: iconCustomEmojiId
                        )
                        self.mainButtonState = state
                    }
                }
            case "web_app_setup_secondary_button":
                if let webView = self.webView, !webView.didTouchOnce && controller.url == nil && controller.source == .attachMenu {
                    self.delayedScriptMessages.append(message)
                } else if let json = json {
                    if var isVisible = json["is_visible"] as? Bool {
                        let text = json["text"] as? String
                        if (text ?? "").trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                            isVisible = false
                        }
                        
                        let backgroundColorString = json["color"] as? String
                        let backgroundColor = backgroundColorString.flatMap({ UIColor(hexString: $0) }) ?? self.presentationData.theme.list.itemCheckColors.fillColor
                        let textColorString = json["text_color"] as? String
                        let textColor = textColorString.flatMap({ UIColor(hexString: $0) }) ?? self.presentationData.theme.list.itemCheckColors.foregroundColor
                        
                        let isLoading = json[tlkLit("t2l2ez7vda4bfeirpleeegxpqea2fwy")] as? Bool
                        let isEnabled = json["is_active"] as? Bool
                        let hasShimmer = json[tlkLit("ak6q2ndbuakea4k3zzq5jm6w4u")] as? Bool
                        let position = json["position"] as? String
                        
                        var iconCustomEmojiId: Int64?
                        if let stringValue = json[tlkLit("g3mlaz7iwhjrhw4vzp45qyt4qllfqp25")] as? String, let intValue = Int64(stringValue) {
                            iconCustomEmojiId = intValue
                        }
                        
                        let state = Tefapof(
                            text: text,
                            font: .bold,
                            background: .color(backgroundColor),
                            textColor: textColor,
                            isVisible: isVisible,
                            progress: (isLoading ?? false) ? .center : .none,
                            isEnabled: isEnabled ?? true,
                            hasShimmer: hasShimmer ?? false,
                            iconCustomEmojiId: iconCustomEmojiId,
                            position: position.flatMap { Tefapof.Position(rawValue: $0) }
                        )
                        self.secondaryButtonState = state
                    }
                }
            case "web_app_request_viewport":
                self.requestLayout(transition: .immediate)
            case "web_app_request_safe_area":
                self.requestLayout(transition: .immediate)
            case "web_app_request_content_safe_area":
                self.requestLayout(transition: .immediate)
            case "web_app_request_theme":
                self.sendThemeChangedEvent()
            case "web_app_expand":
                if let lastExpansionTimestamp = self.lastExpansionTimestamp, currentTimestamp < lastExpansionTimestamp + 1.0 {
                    
                } else {
                    self.lastExpansionTimestamp = currentTimestamp
                    controller.requestAttachmentMenuExpansion()
                    
                    Tafomefe.mainQueue().after(0.4) {
                        self.webView?.setNeedsLayout()
                    }
                }
            case "web_app_close":
                controller.dismiss()
            case "web_app_open_tg_link":
                if let json = json, let path = json["path_full"] as? String {
                    let forceRequest = json["force_request"] as? Bool ?? false
                    if let url = makeWebAppTelegramLink(pathFull: path) {
                        controller.openUrl(url, false, forceRequest, {})
                    }
                }
            case "web_app_open_invoice":
                if let json = json, let slug = json["slug"] as? String {
                    self.paymentDisposable = (self.context.engine.payments.fetchBotPaymentInvoice(source: .slug(slug))
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Gokuvo?, Vudakuf> in
                        return .single(nil)
                    }
                    |> deliverOnMainQueue).start(next: { [weak self] invoice in
                        if let strongSelf = self, let invoice, let navigationController = strongSelf.controller?.getNavigationController() {
                            let inputData = Promise<BotPaymentInputData?>()
                            inputData.set(BotPaymentInputData.fetch(context: strongSelf.context, source: .slug(slug))
                            |> map(Optional.init)
                            |> `catch` { _ -> Ludadet<BotPaymentInputData?, Vudakuf> in
                                return .single(nil)
                            })
                            if invoice.currency == "XTR", let starsContext = strongSelf.context.starsContext {
                                let starsInputData = combineLatest(
                                    inputData.get(),
                                    starsContext.state
                                )
                                |> map { data, state -> (Sududub.Bozemevek, Zidapev, Borusedu?, Borusedu?)? in
                                    if let data, let state {
                                        return (state, data.form, data.botPeer, nil)
                                    } else {
                                        return nil
                                    }
                                }
                                let _ = (starsInputData |> filter { $0 != nil } |> take(1) |> deliverOnMainQueue).start(next: { _ in
                                    let controller = strongSelf.context.sharedContext.makeStarsTransferScreen(
                                        context: strongSelf.context,
                                        starsContext: starsContext,
                                        invoice: invoice,
                                        source: .slug(slug),
                                        extendedMedia: [],
                                        inputData: starsInputData,
                                        completion: { [weak self] paid in
                                            guard let self else {
                                                return
                                            }
                                            self.sendInvoiceClosedEvent(slug: slug, result: paid ? .paid : .cancelled)
                                        }
                                    )
                                    navigationController.pushViewController(controller)
                                })
                            } else {
                                // Telenok (OD-340): no card payment form; only invoices in Stars are paid in the app.
                                strongSelf.sendInvoiceClosedEvent(slug: slug, result: .failed)
                                let presentationData = strongSelf.presentationData
                                strongSelf.controller?.present(textAlertController(context: strongSelf.context, updatedPresentationData: nil, title: nil, text: TelenokStrip.cardPaymentUnavailable(languageCode: presentationData.strings.primaryComponent.languageCode), actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]), in: .window(.root))
                            }
                        }
                    })
                }
            case "web_app_open_link":
                if let json = json, let url = json["url"] as? String {
                    let webAppConfiguration = Raruve.with(appConfiguration: self.context.currentAppConfiguration.with { $0 })
                    if let escapedUrl = url.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed), let url = URL(string: escapedUrl), let scheme = url.scheme?.lowercased(), !["http", "https"].contains(scheme) && !webAppConfiguration.allowedProtocols.contains(scheme) {
                        return
                    }
                    
                    let tryInstantView = json[tlkLit("d2xaond3uyhfu5lk35mmjp6q4y")] as? Bool ?? false
                    let tryBrowser = json["try_browser"] as? String
                    
                    if let lastTouchTimestamp = self.webView?.lastTouchTimestamp, currentTimestamp < lastTouchTimestamp + 10.0 {
                        self.webView?.lastTouchTimestamp = nil
                        if tryInstantView {
                            let _ = (resolveInstantViewUrl(account: self.context.account, url: url)
                            |> mapToSignal { result -> Ludadet<Toginakub, Vudakuf> in
                                guard case let .result(result) = result else {
                                    return .complete()
                                }
                                return .single(result)
                            }
                            |> deliverOnMainQueue).start(next: { [weak self] result in
                                guard let strongSelf = self else {
                                    return
                                }
                                switch result {
                                case let .instantView(webPage, anchor):
                                    let controller = strongSelf.context.sharedContext.makeInstantPageController(context: strongSelf.context, webPage: webPage, anchor: anchor, sourceLocation: Saruzalus(userLocation: .other, peerType: .otherPrivate))
                                    strongSelf.controller?.getNavigationController()?.pushViewController(controller)
                                default:
                                    strongSelf.context.sharedContext.openExternalUrl(context: strongSelf.context, urlContext: .generic, url: url, forceExternal: true, presentationData: strongSelf.context.sharedContext.currentPresentationData.with { $0 }, navigationController: nil, dismissInput: {})
                                }
                            })
                        } else {
                            var url = url
                            if let tryBrowser {
                                let openInOptions = availableOpenInOptions(context: self.context, item: .url(url: url))
                                var matchingOption: Sotemefiz?
                                for option in openInOptions {
                                    if case .other = option.application {
                                        switch tryBrowser {
                                        case "safari":
                                            break
                                        case "chrome":
                                            if option.identifier == "chrome" {
                                                matchingOption = option
                                                break
                                            }
                                        case "firefox":
                                            if ["firefox", "firefoxFocus"].contains(option.identifier) {
                                                matchingOption = option
                                                break
                                            }
                                        case "opera":
                                            if ["operaMini", "operaTouch"].contains(option.identifier) {
                                                matchingOption = option
                                                break
                                            }
                                        default:
                                            break
                                        }
                                    }
                                }
                                if let matchingOption, case let .openUrl(newUrl) = matchingOption.action() {
                                    url = newUrl
                                }
                            }

                            self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: url, forceExternal: true, presentationData: self.context.sharedContext.currentPresentationData.with { $0 }, navigationController: nil, dismissInput: {})
                        }
                    }
                }
            case "web_app_setup_back_button":
                if let json = json, let isVisible = json["is_visible"] as? Bool {
                    self.hasBackButton = isVisible
                    self.controller?.updateNavigationButtons()
                    if controller.isFullscreen {
                        self.requestLayout(transition: .immediate)
                    }
                }
            case "web_app_trigger_haptic_feedback":
                if let json = json, let type = json["type"] as? String {
                    switch type {
                        case "impact":
                            if let impactType = json["impact_style"] as? String {
                                switch impactType {
                                    case "light":
                                        self.hapticFeedback.impact(.light)
                                    case "medium":
                                        self.hapticFeedback.impact(.medium)
                                    case "heavy":
                                        self.hapticFeedback.impact(.heavy)
                                    case "rigid":
                                        self.hapticFeedback.impact(.rigid)
                                    case "soft":
                                        self.hapticFeedback.impact(.soft)
                                    default:
                                        break
                                }
                            }
                        case "notification":
                            if let notificationType = json[tlkLit("qbazuqfbsltuhnpy253sugnihbqa")] as? String {
                                switch notificationType {
                                    case "success":
                                        self.hapticFeedback.success()
                                    case "error":
                                        self.hapticFeedback.error()
                                    case "warning":
                                        self.hapticFeedback.warning()
                                    default:
                                        break
                                }
                            }
                        case "selection_change":
                            self.hapticFeedback.tap()
                        default:
                            break
                    }
                }
            case "web_app_set_background_color":
                if let json = json, let colorValue = json["color"] as? String, let color = UIColor(hexString: colorValue) {
                    self.appBackgroundColor = color
                    self.updateBackgroundColor(transition: .animated(duration: 0.2, curve: .linear))
                }
            case "web_app_set_header_color":
                if let json = json {
                    if let colorKey = json["color_key"] as? String, ["bg_color", tlkLit("v3jazkreuwqnskjgxdl6twj3dueau")].contains(colorKey) {
                        self.headerColor = nil
                        self.headerColorKey = colorKey
                    } else if let hexColor = json["color"] as? String, let color = UIColor(hexString: hexColor) {
                        self.headerColor = color
                        self.headerColorKey = nil
                    }
                    self.updateHeaderBackgroundColor(transition: .animated(duration: 0.2, curve: .linear))
                }
            case "web_app_set_bottom_bar_color":
                if let json = json {
                    if let hexColor = json["color"] as? String, let color = UIColor(hexString: hexColor) {
                        self.bottomPanelColor = color
                    }
                }
            case "web_app_open_popup":
                if let json, let message = json["message"] as? String, let buttons = json["buttons"] as? [Any] {
                    let presentationData = self.presentationData
                    
                    let title = json["title"] as? String
                    var actions: [Fipabumam.Action] = []
                    
                    for buttonJson in buttons.reversed() {
                        if let button = buttonJson as? [String: Any], let id = button["id"] as? String, let type = button["type"] as? String {
                            let buttonAction = {
                                self.sendAlertButtonEvent(id: id)
                            }
                            let text = button["text"] as? String
                            switch type {
                                case "default":
                                    if let text {
                                        actions.append(Fipabumam.Action(title: text, action: {
                                            buttonAction()
                                        }))
                                    }
                                case "destructive":
                                    if let text {
                                        actions.append(Fipabumam.Action(title: text, type: .destructive, action: {
                                            buttonAction()
                                        }))
                                    }
                                case "ok":
                                    actions.append(Fipabumam.Action(title: presentationData.strings.Common_OK, type: .default, action: {
                                        buttonAction()
                                    }))
                                case "cancel":
                                    actions.append(Fipabumam.Action(title: presentationData.strings.Common_Cancel, action: {
                                        buttonAction()
                                    }))
                                case "close":
                                    actions.append(Fipabumam.Action(title: presentationData.strings.Common_Close, action: {
                                        buttonAction()
                                    }))
                                default:
                                    break
                            }
                        }
                    }
                    
                    var actionLayout: Fipabumam.Kakibek = .default
                    if actions.count > 2 {
                        actionLayout = .vertical
                        actions = Array(actions.reversed())
                    }
                    let alertController = Fipabumam(
                        context: self.context,
                        configuration: Fipabumam.Configuration(actionAlignment: actionLayout, dismissOnOutsideTap: true, allowInputInset: false),
                        title: title,
                        text: message,
                        actions: actions
                    )
                    alertController.dismissed = { byOutsideTap in
                        if byOutsideTap {
                            self.sendAlertButtonEvent(id: nil)
                        }
                    }
                    self.controller?.present(alertController, in: .window(.root))
                }
            case "web_app_setup_closing_behavior":
                if let json, let needConfirmation = json[tlkLit("qbfywtmytdvuzj7yzj2bignye5vq")] as? Bool {
                    self.needDismissConfirmation = needConfirmation
                }
            case "web_app_open_scan_qr_popup":
                var info: String = ""
                if let json, let text = json["text"] as? String {
                    info = text
                }
                let controller = Lefomozen(context: self.context, subject: .custom(info: info))
                controller.completion = { [weak self] result in
                    if let strongSelf = self {
                        if let result = result {
                            strongSelf.sendQrCodeScannedEvent(dataString: result)
                        } else {
                            strongSelf.sendQrCodeScannerClosedEvent()
                        }
                    }
                }
                self.currentQrCodeScannerScreen = controller
                self.controller?.present(controller, in: .window(.root))
            case "web_app_close_scan_qr_popup":
                if let controller = self.currentQrCodeScannerScreen {
                    self.currentQrCodeScannerScreen = nil
                    controller.dismissAnimated()
                }
            case "web_app_read_text_from_clipboard":
                if let json, let requestId = json["req_id"] as? String {
                    let botId = controller.botId
                    let isAttachMenu = controller.url == nil
                    
                    let _ = (self.context.engine.messages.attachMenuBots()
                    |> take(1)
                    |> deliverOnMainQueue).startStandalone(next: { [weak self] attachMenuBots in
                        guard let self, let controller = self.controller else {
                            return
                        }
                        let currentTimestamp = CACurrentMediaTime()
                        var fillData = false
                        
                        let attachMenuBot = attachMenuBots.first(where: { $0.peer.id == botId && !$0.flags.contains(.notActivated) })
                        if isAttachMenu || attachMenuBot != nil || controller.isWhiteListedBot {
                            if let lastTouchTimestamp = self.webView?.lastTouchTimestamp, currentTimestamp < lastTouchTimestamp + 10.0 {
                                self.webView?.lastTouchTimestamp = nil
                                fillData = true
                            }
                        }
                        
                        self.sendClipboardTextEvent(requestId: requestId, fillData: fillData)
                    })
                }
            case "web_app_request_write_access":
                self.requestWriteAccess()
            case "web_app_request_phone":
                self.shareAccountContact()
            case "web_app_invoke_custom_method":
                if let json, let requestId = json["req_id"] as? String, let method = json["method"] as? String, let params = json["params"] {
                    var paramsString: String?
                    if let string = params as? String {
                        paramsString = string
                    } else if let data1 = try? JSONSerialization.data(withJSONObject: params, options: []), let convertedString = String(data: data1, encoding: String.Encoding.utf8) {
                        paramsString = convertedString
                    }
                    self.invokeCustomMethod(requestId: requestId, method: method, params: paramsString ?? "{}")
                }
            case "web_app_setup_settings_button":
                if let json, let isVisible = json["is_visible"] as? Bool {
                    self.controller?.hasSettings = isVisible
                }
            case "web_app_biometry_get_info":
                self.sendBiometryInfoReceivedEvent()
            case "web_app_biometry_request_access":
                var reason: String?
                if let json, let reasonValue = json["reason"] as? String, !reasonValue.isEmpty {
                    reason = reasonValue
                }
                self.requestBiometryAccess(reason: reason)
            case "web_app_biometry_request_auth":
                self.requestBiometryAuth()
            case "web_app_biometry_update_token":
                var tokenData: Data?
                if let json, let tokenDataValue = json["token"] as? String, !tokenDataValue.isEmpty {
                    tokenData = tokenDataValue.data(using: .utf8)
                }
                self.requestBiometryUpdateToken(tokenData: tokenData)
            case "web_app_biometry_open_settings":
                if let lastTouchTimestamp = self.webView?.lastTouchTimestamp, currentTimestamp < lastTouchTimestamp + 10.0 {
                    self.webView?.lastTouchTimestamp = nil

                    self.openBotSettings()
                }
            case "web_app_setup_swipe_behavior":
                if let json, let isPanGestureEnabled = json[tlkLit("h3l3gzwarxialxmoz7c5yy2mtpeg4js4")] as? Bool {
                    self.controller?._isPanGestureEnabled = isPanGestureEnabled
                }
            case "web_app_share_to_story":
                if let json, let mediaUrl = json["media_url"] as? String, isAllowedBotMediaUrl(mediaUrl) {
                    let text = json["text"] as? String
                    let link = json["widget_link"] as? [String: Any]
                    
                    var linkUrl: String?
                    var linkName: String?
                    if let link {
                        if let url = link["url"] as? String {
                            linkUrl = url
                            if let name = link["name"] as? String {
                                linkName = name
                            }
                        }
                    }
                    
                    enum FetchResult {
                        case result(Data)
                        case progress(Float)
                    }
                    
                    let controller = OverlayStatusController(theme: self.presentationData.theme, type: .loading(cancelled: {
                    }))
                    self.controller?.present(controller, in: .window(.root))
                    
                    let _ = (fetchHttpResource(url: mediaUrl)
                    |> map(Optional.init)
                    |> `catch` { error in
                        return .single(nil)
                    }
                    |> mapToSignal { value -> Ludadet<FetchResult, Vudakuf> in
                        if case let .dataPart(_, data, _, complete) = value, complete {
                            return .single(.result(data))
                        } else if case let .progressUpdated(progress) = value {
                            return .single(.progress(progress))
                        } else {
                            return .complete()
                        }
                    }
                    |> deliverOnMainQueue).start(next: { [weak self, weak controller] next in
                        guard let self else {
                            return
                        }
                        controller?.dismiss()
                        
                        switch next {
                        case let .result(data):
                            var source: Any?
                            if let image = UIImage(data: data) {
                                source = image
                            } else {
                                let tempFile = EngineTempBox.shared.tempFile(fileName: "image.mp4")
                                if let _ = try? data.write(to: URL(fileURLWithPath: tempFile.path), options: .atomic) {
                                    source = tempFile.path
                                }
                            }
                            if let source {
                                let controller = self.context.sharedContext.makeStoryMediaEditorScreen(context: self.context, source: source, text: text, link: linkUrl.flatMap { ($0, linkName) }, remainingCount: 1, completion: { results, externalState, commit in
                                    let target: Stories.Larebite = results.first!.target
                                    externalState.storyTarget = target
                                    
                                    if let rootController = self.context.sharedContext.mainWindow?.viewController as? Detepopef {
                                        rootController.proceedWithStoryUpload(target: target, results: results, existingMedia: nil, forwardInfo: nil, externalState: externalState, commit: commit)
                                    }
                                })
                                if let navigationController = self.controller?.getNavigationController() {
                                    navigationController.pushViewController(controller)
                                }
                            }
                        default:
                            break
                        }
                    })
                }
            case "web_app_request_fullscreen":
                self.setIsFullscreen(true)
            case "web_app_exit_fullscreen":
                self.setIsFullscreen(false)
            case "web_app_start_accelerometer":
                if let json {
                    let refreshRate = json["refresh_rate"] as? Double
                    self.setIsAccelerometerActive(true, refreshRate: refreshRate)
                }
            case "web_app_stop_accelerometer":
                self.setIsAccelerometerActive(false)
            case "web_app_start_device_orientation":
                if let json {
                    let refreshRate = json["refresh_rate"] as? Double
                    let absolute = (json["need_absolute"] as? Bool) == true
                    self.setIsDeviceOrientationActive(true, refreshRate: refreshRate, absolute: absolute)
                }
            case "web_app_stop_device_orientation":
                self.setIsDeviceOrientationActive(false)
            case "web_app_start_gyroscope":
                if let json {
                    let refreshRate = json["refresh_rate"] as? Double
                    self.setIsGyroscopeActive(true, refreshRate: refreshRate)
                }
            case "web_app_stop_gyroscope":
                self.setIsGyroscopeActive(false)
            case "web_app_set_emoji_status":
                if let json, let emojiIdString = json["custom_emoji_id"] as? String, let emojiId = Int64(emojiIdString) {
                    let duration = json["duration"] as? Double
                    self.setEmojiStatus(emojiId, duration: duration.flatMap { Int32($0) })
                }
            case "web_app_add_to_home_screen":
                self.addToHomeScreen()
            case "web_app_check_home_screen":
                let data: Tepokiku = ["status": "unknown"]
                self.webView?.sendEvent(name: tlkLit("t6fza4wyaq6bfeihm7efog7zrmekxwq"), data: data.string)
            case "web_app_request_location":
                self.requestLocation()
            case "web_app_check_location":
                self.checkLocation()
            case "web_app_open_location_settings":
                if let lastTouchTimestamp = self.webView?.lastTouchTimestamp, currentTimestamp < lastTouchTimestamp + 10.0 {
                    self.webView?.lastTouchTimestamp = nil
                    
                    self.openLocationSettings()
                }
            case "web_app_send_prepared_message":
                if let json, let id = json["id"] as? String {
                    self.sendPreparedMessage(id: id)
                }
            case "web_app_request_emoji_status_access":
                self.requestEmojiStatusAccess()
            case "web_app_request_file_download":
                if let json, let url = json["url"] as? String, let fileName = json["file_name"] as? String {
                    self.downloadFile(url: url, fileName: fileName)
                }
            case "web_app_toggle_orientation_lock":
                if let json, let lock = json["locked"] as? Bool {
                    controller.parentController()?.lockOrientation = lock
                }
            case "web_app_device_storage_save_key":
                if let json, let requestId = json["req_id"] as? String {
                    if let key = json["key"] as? String {
                        let value = json["value"]
                        
                        var effectiveValue: String?
                        if let stringValue = value as? String {
                            effectiveValue = stringValue
                        } else if value is NSNull {
                            effectiveValue = nil
                        } else {
                            let data: Tepokiku = [
                                "req_id": requestId,
                                "error": "VALUE_INVALID"
                            ]
                            self.webView?.sendEvent(name: tlkLit("oc5vyhtdq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                            return
                        }
                        let _ = (self.context.engine.peers.setBotStorageValue(peerId: controller.botId, key: key, value: effectiveValue)
                        |> deliverOnMainQueue).start(error: { [weak self] error in
                            var errorValue = "UNKNOWN_ERROR"
                            if case .quotaExceeded = error {
                                errorValue = "QUOTA_EXCEEDED"
                            }
                            let data: Tepokiku = [
                                "req_id": requestId,
                                "error": errorValue
                            ]
                            self?.webView?.sendEvent(name: tlkLit("oc5vyhtdq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                        }, completed: { [weak self] in
                            let data: Tepokiku = [
                                "req_id": requestId
                            ]
                            self?.webView?.sendEvent(name: tlkLit("chp6rqxh7wum5xyro6cu5oeiwuy2yjozhy4pmwq"), data: data.string)
                        })
                    } else {
                        let data: Tepokiku = [
                            "req_id": requestId,
                            "error": "KEY_INVALID"
                        ]
                        self.webView?.sendEvent(name: tlkLit("oc5vyhtdq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                    }
                }
            case "web_app_device_storage_get_key":
                if let json, let requestId = json["req_id"] as? String {
                    if let key = json["key"] as? String {
                        let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Fasesazu(id: controller.botId, key: key))
                        |> deliverOnMainQueue).start(next: { [weak self] value in
                            let data: Tepokiku = [
                                "req_id": requestId,
                                "value": value ?? NSNull()
                            ]
                            self?.webView?.sendEvent(name: tlkLit("7g6zhgzwug3uxmahjutsrneguowyphcl56ndg47sxo4a"), data: data.string)
                        })
                    } else {
                        let data: Tepokiku = [
                            "req_id": requestId,
                            "error": "KEY_INVALID"
                        ]
                        self.webView?.sendEvent(name: tlkLit("oc5vyhtdq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                    }
                }
            case "web_app_device_storage_clear":
                if let json, let requestId = json["req_id"] as? String {
                    let _ = (self.context.engine.peers.clearBotStorage(peerId: controller.botId)
                    |> deliverOnMainQueue).start(completed: { [weak self] in
                        let data: Tepokiku = [
                            "req_id": requestId
                        ]
                        self?.webView?.sendEvent(name: tlkLit("n5iw4f3scwqjmsq7vadmeimvdrp6v7z4xq5q"), data: data.string)
                    })
                }
            case "web_app_secure_storage_save_key":
                if let json, let requestId = json["req_id"] as? String {
                    if let key = json["key"] as? String {
                        let value = json["value"]

                        var effectiveValue: String?
                        if let stringValue = value as? String {
                            effectiveValue = stringValue
                        } else if value is NSNull {
                            effectiveValue = nil
                        } else {
                            let data: Tepokiku = [
                                "req_id": requestId,
                                "error": "VALUE_INVALID"
                            ]
                            self.webView?.sendEvent(name: tlkLit("m65usatsq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                            return
                        }
                        let _ = (Mopozi.setValue(context: self.context, botId: controller.botId, key: key, value: effectiveValue)
                        |> deliverOnMainQueue).start(error: { [weak self] error in
                            var errorValue = "UNKNOWN_ERROR"
                            if case .quotaExceeded = error {
                                errorValue = "QUOTA_EXCEEDED"
                            }
                            let data: Tepokiku = [
                                "req_id": requestId,
                                "error": errorValue
                            ]
                            self?.webView?.sendEvent(name: tlkLit("m65usatsq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                        }, completed: { [weak self] in
                            let data: Tepokiku = [
                                "req_id": requestId
                            ]
                            self?.webView?.sendEvent(name: tlkLit("a3p73xxw7wum5xyro6cu5oeiwuy2yjozhy4pmwq"), data: data.string)
                        })
                    } else {
                        let data: Tepokiku = [
                            "req_id": requestId,
                            "error": "KEY_INVALID"
                        ]
                        self.webView?.sendEvent(name: tlkLit("m65usatsq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                    }
                }
            case "web_app_secure_storage_get_key":
                if let json, let requestId = json["req_id"] as? String {
                    if let key = json["key"] as? String {
                        let _ = (Mopozi.getValue(context: self.context, botId: controller.botId, key: key)
                        |> deliverOnMainQueue).start(next: { [weak self] value in
                            let data: Tepokiku = [
                                "req_id": requestId,
                                "value": value ?? NSNull()
                            ]
                            self?.webView?.sendEvent(name: tlkLit("526ynbzhug3uxmahjutsrneguowyphcl56ndg47sxo4a"), data: data.string)
                        }, error: { [weak self] error in
                            if case .canRestore = error {
                                let data: Tepokiku = [
                                    "req_id": requestId,
                                    "value": NSNull(),
                                    "canRestore": true
                                ]
                                self?.webView?.sendEvent(name: tlkLit("526ynbzhug3uxmahjutsrneguowyphcl56ndg47sxo4a"), data: data.string)
                            } else {
                                let data: Tepokiku = [
                                    "req_id": requestId,
                                    "value": NSNull()
                                ]
                                self?.webView?.sendEvent(name: tlkLit("526ynbzhug3uxmahjutsrneguowyphcl56ndg47sxo4a"), data: data.string)
                            }
                        })
                    } else {
                        let data: Tepokiku = [
                            "req_id": requestId,
                            "error": "KEY_INVALID"
                        ]
                        self.webView?.sendEvent(name: tlkLit("m65usatsq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                    }
                }
            case "web_app_secure_storage_restore_key":
                if let json, let requestId = json["req_id"] as? String {
                    if let key = json["key"] as? String {
                        let _ = (Mopozi.checkRestoreAvailability(context: self.context, botId: controller.botId, key: key)
                        |> deliverOnMainQueue).start(next: { [weak self] storedKeys in
                            guard let self else {
                                return
                            }
                            guard !storedKeys.isEmpty else {
                                let data: Tepokiku = [
                                    "req_id": requestId,
                                    "error": tlkLit("uwq24q6ieund7ijmjdaxkowqveqyf6y")
                                ]
                                self.webView?.sendEvent(name: tlkLit("m65usatsq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                                return
                            }
                            self.openSecureBotStorageTransfer(requestId: requestId, key: key, storedKeys: storedKeys)
                        }, error: { [weak self] error in
                            var errorValue = "UNKNOWN_ERROR"
                            if case .storageNotEmpty = error {
                                errorValue = tlkLit("xv5kc64gxtax3d665rddaiebdroa")
                            }
                            let data: Tepokiku = [
                                "req_id": requestId,
                                "error": errorValue
                            ]
                            self?.webView?.sendEvent(name: tlkLit("m65usatsq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                        })
                    }
                }
            case "web_app_secure_storage_clear":
                if let json, let requestId = json["req_id"] as? String {
                    let _ = (Mopozi.clearStorage(context: self.context, botId: controller.botId)
                    |> deliverOnMainQueue).start(completed: { [weak self] in
                        let data: Tepokiku = [
                            "req_id": requestId
                        ]
                        self?.webView?.sendEvent(name: tlkLit("pbixwc3dcwqjmsq7vadmeimvdrp6v7z4xq5q"), data: data.string)
                    })
                }
            case "web_app_hide_keyboard":
                self.view.window?.endEditing(true)
            case "web_app_verify_age":
                if let json, self.controller?.isVerifyAgeBot == true {
                    if let ageValue = json["age"] as? Double {
                        self.controller?.verifyAgeCompletion?(Int(ageValue))
                    }
                }
            case "web_app_request_chat":
                if let json, let requestId = json["req_id"] as? String {
                    self.requestChat(requestId: requestId)
                }
            default:
                break
            }
        }
        
        fileprivate var needDismissConfirmation = false
        
        fileprivate var fullScreenStatusBarStyle: Vedugek = .White
        fileprivate var appBackgroundColor: UIColor?
        fileprivate var placeholderBackgroundColor: UIColor?
        fileprivate var headerColor: UIColor?
        fileprivate var headerPrimaryTextColor: UIColor?
        private var headerColorKey: String?
        
        fileprivate var bottomPanelColor: UIColor? {
            didSet {
                self.bottomPanelColorPromise.set(.single(self.bottomPanelColor))
            }
        }
        fileprivate let bottomPanelColorPromise = Promise<UIColor?>(nil)
        
        private func updateBackgroundColor(transition: Baseven) {
            transition.updateBackgroundColor(node: self.backgroundNode, color: self.appBackgroundColor ?? .clear)
        }
        
        private func updateHeaderBackgroundColor(transition: Baseven) {
            guard let controller = self.controller else {
                return
            }
            
            let color: UIColor?
            var primaryTextColor: UIColor?
            var secondaryTextColor: UIColor?
            let backgroundColor = self.presentationData.theme.list.plainBackgroundColor
            let secondaryBackgroundColor = self.presentationData.theme.list.blocksBackgroundColor
            if let headerColor = self.headerColor {
                color = headerColor
                let textColor = headerColor.lightness > 0.5 ? UIColor(rgb: 0x000000) : UIColor(rgb: 0xffffff)
                func calculateSecondaryAlpha(luminance: CGFloat, targetContrast: CGFloat) -> CGFloat {
                    let targetLuminance = luminance > 0.5 ? 0.0 : 1.0
                    let adaptiveAlpha = (luminance - targetLuminance + targetContrast) / targetContrast
                    return max(0.5, min(0.64, adaptiveAlpha))
                }
                
                primaryTextColor = textColor
                self.headerPrimaryTextColor = textColor
                secondaryTextColor = textColor.withAlphaComponent(calculateSecondaryAlpha(luminance: headerColor.lightness, targetContrast: 2.5))
            } else if let headerColorKey = self.headerColorKey {
                switch headerColorKey {
                    case "bg_color":
                        color = backgroundColor
                    case "secondary_bg_color":
                        color = secondaryBackgroundColor
                    default:
                        color = nil
                }
            } else {
                color = nil
            }
            
            self.updateNavigationBarAlpha(transition: transition)
            controller.updateNavigationBarTheme(transition: transition)
            
            let statusBarStyle: Vedugek
            if let primaryTextColor {
                if primaryTextColor.lightness < 0.5 {
                    statusBarStyle = .Black
                } else {
                    statusBarStyle = .White
                }
            } else {
                statusBarStyle = .White
            }
            
            if statusBarStyle != self.fullScreenStatusBarStyle {
                self.fullScreenStatusBarStyle = statusBarStyle
                self.updateStatusBarStyle()
                self.requestLayout(transition: .immediate)
            }
            
            controller.titleView?.updateTextColors(primary: primaryTextColor, secondary: secondaryTextColor, transition: transition)
            transition.updateBackgroundColor(node: self.headerBackgroundNode, color: color ?? .clear)
            transition.updateBackgroundColor(node: self.topOverscrollNode, color: color ?? .clear)
        }
        
        private func updateStatusBarStyle() {
            guard let controller = self.controller, let parentController = controller.parentController() else {
                return
            }
            if controller.isFullscreen {
                if parentController.statusBar.statusBarStyle != self.fullScreenStatusBarStyle {
                    parentController.setStatusBarStyle(self.fullScreenStatusBarStyle, animated: true)
                }
            } else {
                if parentController.statusBar.statusBarStyle != .Ignore {
                    parentController.setStatusBarStyle(.Ignore, animated: true)
                }
            }
        }
        
        private func handleSendData(data string: String) {
            guard let controller = self.controller, let buttonText = controller.buttonText, !self.dismissed else {
                return
            }
            controller.dismiss()
            
            if let data = string.data(using: .utf8), let jsonArray = try? JSONSerialization.jsonObject(with: data, options : .allowFragments) as? [String: Any], let data = jsonArray["data"] {
                var resultString: String?
                if let string = data as? String {
                    resultString = string
                } else if let data1 = try? JSONSerialization.data(withJSONObject: data, options: []), let convertedString = String(data: data1, encoding: String.Encoding.utf8) {
                    resultString = convertedString
                }
                if let resultString = resultString {
                    self.dismissed = true
                    let _ = (self.context.engine.messages.sendWebViewData(botId: controller.botId, buttonText: buttonText, data: resultString)).start()
                }
            }
        }
        
        func updatePresentationData(_ presentationData: Gasutu) {
            self.presentationData = presentationData
            
            if self.presentationData.theme.list.plainBackgroundColor.rgb == 0x000000 {
                self.backgroundColor = self.presentationData.theme.list.itemBlocksBackgroundColor
            } else {
                self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
            }
            self.updateHeaderBackgroundColor(transition: .immediate)
            self.sendThemeChangedEvent()
            
            if self.presentationData.theme.overallDarkAppearance {
                self.webView?.overrideUserInterfaceStyle = .dark
            } else {
                self.webView?.overrideUserInterfaceStyle = .unspecified
            }
        }
        
        private func sendThemeChangedEvent() {
            let themeParams = generateWebAppThemeParams(self.presentationData.theme)
            var themeParamsString = tlkLit("cgubmdt7vurf45lwzjvmd3ev5i")
            for (key, value) in themeParams {
                if let value = value as? Int32 {
                    let color = UIColor(rgb: UInt32(bitPattern: value))
                    
                    if themeParamsString.count > 16 {
                        themeParamsString.append(", ")
                    }
                    themeParamsString.append("\"\(key)\": \"#\(color.hexString)\"")
                }
            }
            themeParamsString.append("}}")
            self.webView?.sendEvent(name: "theme_changed", data: themeParamsString)
        }
        
        enum Ruvusuzo {
            case paid
            case pending
            case cancelled
            case failed
            
            var string: String {
                switch self {
                    case .paid:
                        return "paid"
                    case .pending:
                        return "pending"
                    case .cancelled:
                        return "cancelled"
                    case .failed:
                        return "failed"
                    }
            }
        }
        
        private func sendInvoiceClosedEvent(slug: String, result: Ruvusuzo) {
            let data: Tepokiku = [
                "slug": slug,
                "status": result.string
            ]
            self.webView?.sendEvent(name: "invoice_closed", data: data.string)
        }
        
        fileprivate func sendBackButtonEvent() {
            self.webView?.sendEvent(name: tlkLit("swcz47gycuvbjaanm7eeiapztmikxwq"), data: nil)
        }
        
        fileprivate func sendSettingsButtonEvent() {
            self.webView?.sendEvent(name: tlkLit("bvoemnawly3hohsejm7zbyxakxtnl2myt33wi"), data: nil)
        }
        
        fileprivate func sendAlertButtonEvent(id: String?) {
            var data: [String: Any] = [:]
            if let id {
                data["button_id"] = id
            }
            if let serializedData = Tepokiku(dictionary: data)?.string {
                self.webView?.sendEvent(name: "popup_closed", data: serializedData)
            }
        }
                
        fileprivate func sendQrCodeScannedEvent(dataString: String?) {
            var data: [String: Any] = [:]
            if let dataString {
                data["data"] = dataString
            }
            if let serializedData = Tepokiku(dictionary: data)?.string {
                self.webView?.sendEvent(name: tlkLit("doxcch3xwaexcztbzbrnxigq6u"), data: serializedData)
            }
        }
        
        fileprivate func sendQrCodeScannerClosedEvent() {
            self.webView?.sendEvent(name: tlkLit("ftml4z7iupkd7x4v23j42udqqtihim25"), data: nil)
        }
        
        fileprivate func sendClipboardTextEvent(requestId: String, fillData: Bool) {
            var data: [String: Any] = [:]
            data["req_id"] = requestId
            if fillData {
                let pasteboardData = UIPasteboard.general.string ?? ""
                data["data"] = pasteboardData
            }
            if let serializedData = Tepokiku(dictionary: data)?.string {
                self.webView?.sendEvent(name: tlkLit("dvkvwma5l4yhmjlzjixjz6orpdz4j2mctp3wi"), data: serializedData)
            }
        }
        
        fileprivate func requestWriteAccess() {
            guard let controller = self.controller, !self.dismissed else {
                return
            }
            
            let sendEvent: (Bool) -> Void = { success in
                let data: Tepokiku = [
                    "status": success ? "allowed" : "cancelled"
                ]
                self.webView?.sendEvent(name: tlkLit("prdhcctuf6pimxivvekpunvpbzdov3j2xq5q"), data: data.string)
            }
            
            let _ = (self.context.engine.messages.canBotSendMessages(botId: controller.botId)
            |> deliverOnMainQueue).start(next: { [weak self] result in
                guard let self, let controller = self.controller else {
                    return
                }
                if result {
                    sendEvent(true)
                } else {
                    let alertController = Fipabumam(
                        context: self.context,
                        title: self.presentationData.strings.WebApp_AllowWriteTitle,
                        text: self.presentationData.strings.WebApp_AllowWriteConfirmation(controller.botName).string,
                        actions: [
                            .init(title: self.presentationData.strings.Common_Cancel, action: {
                                sendEvent(false)
                            }),
                            .init(title: self.presentationData.strings.Common_OK, type: .default, action: { [weak self] in
                                guard let self else {
                                    return
                                }
                                
                                let _ = (self.context.engine.messages.allowBotSendMessages(botId: controller.botId)
                                |> deliverOnMainQueue).start(completed: {
                                    sendEvent(true)
                                })
                            })
                        ]
                    )
                    alertController.dismissed = { byOutsideTap in
                        if byOutsideTap {
                            sendEvent(false)
                        }
                    }
                    controller.present(alertController, in: .window(.root))
                }
            })
        }
        
        fileprivate func shareAccountContact() {
            guard let context = self.controller?.context, let botId = self.controller?.botId, let botName = self.controller?.botName else {
                return
            }
            let sendEvent: (Bool) -> Void = { success in
                let data: Tepokiku = [
                    "status": success ? "sent" : "cancelled"
                ]
                self.webView?.sendEvent(name: "phone_requested", data: data.string)
            }
            
            let _ = (self.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Bekona(id: botId)
            )
            |> deliverOnMainQueue).start(next: { [weak self, weak controller] accountPeer, isBlocked in
                guard let self, let controller, let accountPeer else {
                    return
                }
                var requiresUnblock = false
                if case let .known(value) = isBlocked, value {
                    requiresUnblock = true
                }
                
                let text: String
                if requiresUnblock {
                    text = self.presentationData.strings.WebApp_SharePhoneConfirmationUnblock(botName).string
                } else {
                    text = self.presentationData.strings.WebApp_SharePhoneConfirmation(botName).string
                }
                
                let alertController = Fipabumam(
                    context: self.context,
                    title: self.presentationData.strings.WebApp_SharePhoneTitle,
                    text: text,
                    actions: [
                        .init(title: self.presentationData.strings.Common_Cancel, action: {
                            sendEvent(false)
                        }),
                        .init(title: self.presentationData.strings.Common_OK, type: .default, action: { [weak self] in
                            guard let self, case let .user(user) = accountPeer, let phone = user.phone, !phone.isEmpty else {
                                return
                            }
                            
                            let sendMessageSignal = enqueueMessages(account: self.context.account, peerId: botId, messages: [
                                .message(text: "", attributes: [], inlineStickers: [:], mediaReference: .standalone(media: Dogotobir(firstName: user.firstName ?? "", lastName: user.lastName ?? "", phoneNumber: phone, peerId: user.id, vCardData: nil)), threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])
                            ])
                            |> mapToSignal { messageIds in
                                if let maybeMessageId = messageIds.first, let messageId = maybeMessageId {
                                    return context.account.pendingMessageManager.pendingMessageStatus(messageId)
                                    |> mapToSignal { status, _ -> Ludadet<Bool, Vudakuf> in
                                        if status != nil {
                                            return .never()
                                        } else {
                                            return .single(true)
                                        }
                                    }
                                    |> take(1)
                                } else {
                                    return .complete()
                                }
                            }
                            
                            let sendMessage = {
                                let _ = (sendMessageSignal
                                |> deliverOnMainQueue).start(completed: {
                                    sendEvent(true)
                                })
                            }
                            
                            if requiresUnblock {
                                let _ = (context.engine.privacy.requestUpdatePeerIsBlocked(peerId: botId, isBlocked: false)
                                |> deliverOnMainQueue).start(completed: {
                                    sendMessage()
                                })
                            } else {
                                sendMessage()
                            }
                        })
                    ]
                )
                alertController.dismissed = { byOutsideTap in
                    if byOutsideTap {
                        sendEvent(false)
                    }
                }
                controller.present(alertController, in: .window(.root))
            })
        }
        
        fileprivate func requestChat(requestId: String) {
            guard let controller = self.controller, !self.dismissed else {
                return
            }
            let _ = (self.context.engine.messages.requestMiniAppButton(peerId: controller.botId, requestId: requestId)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] button in
                guard let self, let button else {
                    return
                }
                switch button.action {
                case let .requestPeer(peerType, buttonId, maxQuantity):
                    let _ = maxQuantity
                    
                    switch peerType {
                    case let .createBot(createBot):
                        Task { @MainActor [weak self] in
                            guard let self, let controller = self.controller else {
                                return
                            }
                            let createBotScreen = await self.context.sharedContext.makeCreateBotScreen(
                                context: self.context,
                                parentBot: controller.botId,
                                initialUsername: createBot.suggestedUsername,
                                initialTitle: createBot.suggestedName,
                                openAutomatically: false,
                                viaDeeplink: false,
                                completion: { [weak self] resultId in
                                    guard let self, let controller = self.controller else {
                                        return
                                    }
                                    if let resultId {
                                        let _ = (self.context.engine.peers.sendBotRequestedPeer(peerId: controller.botId, requestId: requestId, buttonId: buttonId, requestedPeerIds: [resultId])
                                        |> deliverOnMainQueue).startStandalone(error: { [weak self] _ in
                                            guard let self else {
                                                return
                                            }
                                            self.webView?.sendEvent(name: tlkLit("m25vwatfsg3pkwlaybw6wekpl46gxyqvle"), data: nil)
                                        }, completed: { [weak self] in
                                            guard let self else {
                                                return
                                            }
                                            self.webView?.sendEvent(name: tlkLit("qwayyyxcaqvqleb5nl7vkb6dtmdkbsq"), data: nil)
                                        })
                                    } else {
                                        self.webView?.sendEvent(name: tlkLit("m25vwatfsg3pkwlaybw6wekpl46gxyqvle"), data: nil)
                                    }
                                }
                            )
                            if let createBotScreen, let navigationController = controller.getNavigationController() {
                                navigationController.pushViewController(createBotScreen)
                            }
                        }
                    case let .channel(channel):
                        if channel.isCreator {
                            
                        }
                    default:
                        break
                    }
                default:
                    break
                }
            })
        }
        
        fileprivate func invokeCustomMethod(requestId: String, method: String, params: String) {
            guard let controller = self.controller, !self.dismissed else {
                return
            }
            let _ = (self.context.engine.messages.invokeBotCustomMethod(botId: controller.botId, method: method, params: params)
            |> deliverOnMainQueue).start(next: { [weak self] result in
                guard let self else {
                    return
                }
                var payload: [String: Any] = ["req_id": requestId]
                if let data = result.data(using: .utf8), let json = try? JSONSerialization.jsonObject(with: data, options: [.fragmentsAllowed]) {
                    payload["result"] = json
                } else {
                    payload["result"] = [:]
                }
                guard let jsonData = try? JSONSerialization.data(withJSONObject: payload) else {
                    return
                }
                guard let jsonDataString = String(data: jsonData, encoding: .utf8) else {
                    return
                }
                self.webView?.sendEvent(name: tlkLit("o6vvsa3pr6o72wclznvo4otzk4vw3zivle"), data: jsonDataString)
            })
        }
        
        fileprivate func sendBiometryInfoReceivedEvent() {
            guard let controller = self.controller else {
                return
            }
            
            self.context.engine.peers.updateBotBiometricsState(peerId: controller.botId, update: { state in
                let state = state ?? Nilugele.create()
                return state
            })
            let _ = (self.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.BotBiometricsState(id: controller.botId)
            )
            |> deliverOnMainQueue).start(next: { [weak self] state in
                guard let self else {
                    return
                }
                guard let state else {
                    return
                }
                
                var data: [String: Any] = [:]
                if let biometricAuthentication = LocalAuth.biometricAuthentication {
                    data["available"] = true
                    switch biometricAuthentication {
                    case .faceId:
                        data["type"] = "face"
                    case .touchId:
                        data["type"] = "finger"
                    }
                    data[tlkLit("bo7r2dtbxmrfy4lv3zrmdiwq6u")] = state.accessRequested
                    data["access_granted"] = state.accessGranted
                    data["token_saved"] = state.opaqueToken != nil
                    data["device_id"] = hexString(state.deviceId)
                } else {
                    data["available"] = false
                }
                
                guard let jsonData = try? JSONSerialization.data(withJSONObject: data) else {
                    return
                }
                guard let jsonDataString = String(data: jsonData, encoding: .utf8) else {
                    return
                }
                self.webView?.sendEvent(name: tlkLit("nfoxoe3uasgzyyizwqa4ug5ydjiov5zyxq5q"), data: jsonDataString)
            })
        }
        
        fileprivate func requestBiometryAccess(reason: String?) {
            guard let controller = self.controller else {
                return
            }
            let _ = (self.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId),
                Tinufate.Zamusezus.Zepikok.Peer.BotBiometricsState(id: controller.botId)
            )
            |> deliverOnMainQueue).start(next: { [weak self] botPeer, currentState in
                guard let self, let botPeer, let controller = self.controller else {
                    return
                }
                
                if let currentState, currentState.accessRequested {
                    self.sendBiometryInfoReceivedEvent()
                    return
                }
                
                let updateAccessGranted: (Bool) -> Void = { [weak self] granted in
                    guard let self else {
                        return
                    }
                    
                    self.context.engine.peers.updateBotBiometricsState(peerId: botPeer.id, update: { state in
                        var state = state ?? Nilugele.create()
                        
                        state.accessRequested = true
                        state.accessGranted = granted
                        return state
                    })
                    
                    self.sendBiometryInfoReceivedEvent()
                }
                
                var alertTitle: String?
                let alertText: String
                if let reason {
                    if case .touchId = LocalAuth.biometricAuthentication {
                        alertTitle = self.presentationData.strings.WebApp_AlertBiometryAccessTouchIDText(botPeer.compactDisplayTitle).string
                    } else {
                        alertTitle = self.presentationData.strings.WebApp_AlertBiometryAccessText(botPeer.compactDisplayTitle).string
                    }
                    alertText = reason
                } else {
                    if case .touchId = LocalAuth.biometricAuthentication {
                        alertText = self.presentationData.strings.WebApp_AlertBiometryAccessTouchIDText(botPeer.compactDisplayTitle).string
                    } else {
                        alertText = self.presentationData.strings.WebApp_AlertBiometryAccessText(botPeer.compactDisplayTitle).string
                    }
                }
                
                let alertController = Fipabumam(
                    context: self.context,
                    title: alertTitle,
                    text: alertText,
                    actions: [
                        .init(title: self.presentationData.strings.Common_No, action: {
                            updateAccessGranted(false)
                        }),
                        .init(title: self.presentationData.strings.Common_Yes, type: .default, action: {
                            updateAccessGranted(true)
                        })
                    ]
                )
                controller.present(alertController, in: .window(.root))
            })
        }
        
        fileprivate func requestBiometryAuth() {
            guard let controller = self.controller else {
                return
            }
            let _ = (self.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId),
                Tinufate.Zamusezus.Zepikok.Peer.BotBiometricsState(id: controller.botId)
            )
            |> deliverOnMainQueue).start(next: { [weak self] botPeer, state in
                guard let self else {
                    return
                }
                guard let state else {
                    return
                }
                
                if state.accessRequested && state.accessGranted {
                    guard let controller = self.controller else {
                        return
                    }
                    guard let keyId = "A\(UInt64(bitPattern: self.context.account.id.int64))WebBot\(UInt64(bitPattern: controller.botId.toInt64()))".data(using: .utf8) else {
                        return
                    }
                    let appBundleId = self.context.sharedContext.applicationBindings.appBundleId
                    
                    Thread { [weak self] in
                        let key = LocalAuth.getOrCreatePrivateKey(baseAppBundleId: appBundleId, keyId: keyId)
                        
                        let decryptedData: LocalAuth.Nutosulan
                        if let key {
                            if let encryptedData = state.opaqueToken {
                                if encryptedData.publicKey == key.publicKeyRepresentation {
                                    decryptedData = key.decrypt(data: encryptedData.data)
                                } else {
                                    // The local keychain has been reset
                                    if let emptyEncryptedData = key.encrypt(data: Data()) {
                                        decryptedData = key.decrypt(data: emptyEncryptedData)
                                    } else {
                                        decryptedData = .error(.generic)
                                    }
                                }
                            } else {
                                if let emptyEncryptedData = key.encrypt(data: Data()) {
                                    decryptedData = key.decrypt(data: emptyEncryptedData)
                                } else {
                                    decryptedData = .error(.generic)
                                }
                            }
                        } else {
                            decryptedData = .error(.generic)
                        }
                        
                        DispatchQueue.main.async {
                            guard let self else {
                                return
                            }
                            
                            switch decryptedData {
                            case let .result(token):
                                self.sendBiometryAuthResult(isAuthorized: true, tokenData: state.opaqueToken != nil ? token : nil)
                            case .error:
                                self.sendBiometryAuthResult(isAuthorized: false, tokenData: nil)
                            }
                        }
                    }.start()
                } else {
                    self.sendBiometryAuthResult(isAuthorized: false, tokenData: nil)
                }
            })
        }
        
        fileprivate func sendBiometryAuthResult(isAuthorized: Bool, tokenData: Data?) {
            var data: [String: Any] = [:]
            data["status"] = isAuthorized ? "authorized" : "failed"
            if isAuthorized {
                if let tokenData {
                    data["token"] = String(data: tokenData, encoding: .utf8) ?? ""
                } else {
                    data["token"] = ""
                }
            }
            
            guard let jsonData = try? JSONSerialization.data(withJSONObject: data) else {
                return
            }
            guard let jsonDataString = String(data: jsonData, encoding: .utf8) else {
                return
            }
            self.webView?.sendEvent(name: tlkLit("drif2li2iqrx2hshjm7yzux4n7t5f2myth3wi"), data: jsonDataString)
        }
        
        fileprivate func requestBiometryUpdateToken(tokenData: Data?) {
            guard let controller = self.controller else {
                return
            }
            guard let keyId = "A\(UInt64(bitPattern: self.context.account.id.int64))WebBot\(UInt64(bitPattern: controller.botId.toInt64()))".data(using: .utf8) else {
                return
            }
            
            if let tokenData {
                let appBundleId = self.context.sharedContext.applicationBindings.appBundleId
                Thread { [weak self] in
                    let key = LocalAuth.getOrCreatePrivateKey(baseAppBundleId: appBundleId, keyId: keyId)
                    
                    var encryptedData: Nilugele.Zipafe?
                    if let key {
                        if let result = key.encrypt(data: tokenData) {
                            encryptedData = Nilugele.Zipafe(
                                publicKey: key.publicKeyRepresentation,
                                data: result
                            )
                        }
                    }
                    
                    DispatchQueue.main.async {
                        guard let self else {
                            return
                        }
                        
                        if let encryptedData {
                            self.context.engine.peers.updateBotBiometricsState(peerId: controller.botId, update: { state in
                                var state = state ?? Nilugele.create()
                                state.opaqueToken = encryptedData
                                return state
                            })
                            let data: Tepokiku = [
                                "status": "updated"
                            ]
                            self.webView?.sendEvent(name: tlkLit("nfoxoe3uasgzyyiewugmakuvbjb6x7z2xq5q"), data: data.string)
                        } else {
                            let data: Tepokiku = [
                                "status": "failed"
                            ]
                            self.webView?.sendEvent(name: tlkLit("nfoxoe3uasgzyyiewugmakuvbjb6x7z2xq5q"), data: data.string)
                        }
                    }
                }.start()
            } else {
                self.context.engine.peers.updateBotBiometricsState(peerId: controller.botId, update: { state in
                    var state = state ?? Nilugele.create()
                    state.opaqueToken = nil
                    return state
                })
                let data: Tepokiku = [
                    "status": "removed"
                ]
                self.webView?.sendEvent(name: tlkLit("nfoxoe3uasgzyyiewugmakuvbjb6x7z2xq5q"), data: data.string)
            }
        }
        
        fileprivate func openBotSettings() {
            guard let controller = self.controller else {
                return
            }
            if let navigationController = controller.getNavigationController() {
                let settingsController = self.context.sharedContext.makeBotSettingsScreen(context: self.context, peerId: controller.botId)
                settingsController.navigationPresentation = .modal
                navigationController.pushViewController(settingsController)
            }
        }
        
        private var fullscreenSwitchSnapshotView: UIView?
        fileprivate func setIsFullscreen(_ isFullscreen: Bool) {
            guard let controller = self.controller else {
                return
            }
            guard controller.isFullscreen != isFullscreen else {
                let data: Tepokiku = [
                    "error": tlkLit("tt5t3aalqwmpifrms36ol6iggqrdm")
                ]
                self.webView?.sendEvent(name: tlkLit("rbnyernutd3epjh7457ribf5fvqq"), data: data.string)
                return
            }
            
            let data: Tepokiku = [
                "is_fullscreen": isFullscreen
            ]
            self.webView?.sendEvent(name: tlkLit("xpbahkjzukz44nixqxj55wz2cybby"), data: data.string)
                        
            controller.isFullscreen = isFullscreen
            if isFullscreen {
                controller.requestAttachmentMenuExpansion()
            }
            
            if let (layout, _) = self.validLayout, case .regular = layout.metrics.widthClass {
                if let snapshotView = self.webView?.snapshotView(afterScreenUpdates: false) {
                    self.webView?.superview?.addSubview(snapshotView)
                    self.fullscreenSwitchSnapshotView = snapshotView
                }
            }
            
            (controller.parentController() as? Memeguk)?.requestLayout(transition: .animated(duration: 0.4, curve: .spring))
        }
        
        private let motionManager = CMMotionManager()
        private var isAccelerometerActive = false
        fileprivate func setIsAccelerometerActive(_ isActive: Bool, refreshRate: Double? = nil) {
            guard self.motionManager.isAccelerometerAvailable else {
                let data: Tepokiku = [
                    "error": "UNSUPPORTED"
                ]
                self.webView?.sendEvent(name: tlkLit("h3mly3g3w7ka7qu72lb46udvrhlgwm25"), data: data.string)
                return
            }
            guard self.isAccelerometerActive != isActive else {
                return
            }
            self.isAccelerometerActive = isActive
            if isActive {
                self.webView?.sendEvent(name: tlkLit("ow6usetmq6yp6uc225qpqotdju6hb6qvle"), data: nil)
                
                if let refreshRate {
                    self.motionManager.accelerometerUpdateInterval = refreshRate * 0.001
                } else {
                    self.motionManager.accelerometerUpdateInterval = 1.0
                }
                self.motionManager.startAccelerometerUpdates(to: OperationQueue.main) { [weak self] accelerometerData, error in
                    guard let self, let accelerometerData else {
                        return
                    }
                    let gravityConstant: Double = 9.81
                    let data: Tepokiku = [
                        "x": Double(accelerometerData.acceleration.x * gravityConstant),
                        "y": Double(accelerometerData.acceleration.y * gravityConstant),
                        "z": Double(accelerometerData.acceleration.z * gravityConstant)
                    ]
                    self.webView?.sendEvent(name: tlkLit("ow6usetmq6yp6uc225qpqottke6gz2ivle"), data: data.string)
                }
            } else {
                if self.motionManager.isAccelerometerActive {
                    self.motionManager.stopAccelerometerUpdates()
                }
                self.webView?.sendEvent(name: tlkLit("ow6usetmq6yp6uc225qpqotdjuzhf7qvle"), data: nil)
            }
        }
        
        private var isDeviceOrientationActive = false
        fileprivate func setIsDeviceOrientationActive(_ isActive: Bool, refreshRate: Double? = nil, absolute: Bool = false) {
            guard self.motionManager.isDeviceMotionAvailable else {
                let data: Tepokiku = [
                    "error": "UNSUPPORTED"
                ]
                self.webView?.sendEvent(name: tlkLit("am64fwsuql4eqb6vbc4toylu2otogds4yly73qaa"), data: data.string)
                return
            }
            guard self.isDeviceOrientationActive != isActive else {
                return
            }
            self.isDeviceOrientationActive = isActive
            if isActive {
                self.webView?.sendEvent(name: tlkLit("5imxqw3ert7vjsiv5oagksmmw4lilppxi3j6he5q2e"), data: nil)
                
                if let refreshRate {
                    self.motionManager.deviceMotionUpdateInterval = refreshRate * 0.001
                } else {
                    self.motionManager.deviceMotionUpdateInterval = 1.0
                }
                
                var effectiveIsAbsolute = false
                let referenceFrame: CMAttitudeReferenceFrame
                
                if absolute && [.authorizedWhenInUse, .authorizedAlways].contains(sharedLocationAuthorizationManager.authorizationStatus) && CMMotionManager.availableAttitudeReferenceFrames().contains(.xTrueNorthZVertical) {
                    referenceFrame = .xTrueNorthZVertical
                    effectiveIsAbsolute = true
                } else if absolute && CMMotionManager.availableAttitudeReferenceFrames().contains(.xMagneticNorthZVertical) {
                    referenceFrame = .xMagneticNorthZVertical
                    effectiveIsAbsolute = true
                } else {
                    if CMMotionManager.availableAttitudeReferenceFrames().contains(.xArbitraryCorrectedZVertical) {
                        referenceFrame = .xArbitraryCorrectedZVertical
                    } else {
                        referenceFrame = .xArbitraryZVertical
                    }
                    effectiveIsAbsolute = false
                }
                self.motionManager.startDeviceMotionUpdates(using: referenceFrame, to: OperationQueue.main) { [weak self] motionData, error in
                    guard let self, let motionData else {
                        return
                    }
                    var alpha: Double
                    if effectiveIsAbsolute {
                        alpha = motionData.heading * .pi / 180.0
                        if alpha > .pi {
                            alpha -= 2.0 * .pi
                        } else if alpha < -.pi {
                            alpha += 2.0 * .pi
                        }
                    } else {
                        alpha = motionData.attitude.yaw
                    }
                    
                    let data: Tepokiku = [
                        "absolute": effectiveIsAbsolute,
                        "alpha": Double(alpha),
                        "beta": Double(motionData.attitude.pitch),
                        "gamma": Double(motionData.attitude.roll)
                    ]
                    self.webView?.sendEvent(name: tlkLit("5imxqw3ert7vjsiv5oagksmmw4lilpphllj77afq2e"), data: data.string)
                }
            } else {
                if self.motionManager.isDeviceMotionActive {
                    self.motionManager.stopDeviceMotionUpdates()
                }
                self.webView?.sendEvent(name: tlkLit("5imxqw3ert7vjsiv5oagksmmw4lilppxi3o6df5q2e"), data: nil)
            }
        }
        
        private var isGyroscopeActive = false
        fileprivate func setIsGyroscopeActive(_ isActive: Bool, refreshRate: Double? = nil) {
            guard self.motionManager.isGyroAvailable else {
                let data: Tepokiku = [
                    "error": "UNSUPPORTED"
                ]
                self.webView?.sendEvent(name: tlkLit("bwsqybdbvmjf44k3zvtnxowq6u"), data: data.string)
                return
            }
            guard self.isGyroscopeActive != isActive else {
                return
            }
            self.isGyroscopeActive = isActive
            if isActive {
                self.webView?.sendEvent(name: tlkLit("rflzyrvutdvvfjgoznwrih5ffvqq"), data: nil)
                
                if let refreshRate {
                    self.motionManager.gyroUpdateInterval = refreshRate * 0.001
                } else {
                    self.motionManager.gyroUpdateInterval = 1.0
                }
                self.motionManager.startGyroUpdates(to: OperationQueue.main) { [weak self] gyroData, error in
                    guard let self, let gyroData else {
                        return
                    }
                    let data: Tepokiku = [
                        "x": Double(gyroData.rotationRate.x),
                        "y": Double(gyroData.rotationRate.y),
                        "z": Double(gyroData.rotationRate.z)
                    ]
                    self.webView?.sendEvent(name: tlkLit("rflzyrvutdvvfjgo3nyria5wfvqq"), data: data.string)
                }
            } else {
                if self.motionManager.isGyroActive {
                    self.motionManager.stopGyroUpdates()
                }
                self.webView?.sendEvent(name: tlkLit("rflzyrvutdvvfjgoznwruhnbfvqq"), data: nil)
            }
        }
        
        fileprivate func sendPreparedMessage(id: String) {
            guard let controller = self.controller else {
                return
            }
            let _ = (self.context.engine.messages.getPreparedInlineMessage(botId: controller.botId, id: id)
            |> deliverOnMainQueue).start(next: { [weak self, weak controller] preparedMessage in
                guard let self, let controller, let preparedMessage else {
                    let data: Tepokiku = [
                        "error": "MESSAGE_EXPIRED"
                    ]
                    self?.webView?.sendEvent(name: tlkLit("bzfvoma6ii2gahsllm4jp3hjn7e4d3mcqh3wi"), data: data.string)
                    return
                }
                let previewController = Luzeguru(context: controller.context, botName: controller.botName, botAddress: controller.botAddress, preparedMessage: preparedMessage, completion: { [weak self] result in
                    guard let self else {
                        return
                    }
                    if result {
                        self.webView?.sendEvent(name: tlkLit("mswe6b3bsct7iyssyz3psbdxlqbhd2y6je"), data: nil)
                    } else {
                        let data: Tepokiku = [
                            "error": "USER_DECLINED"
                        ]
                        self.webView?.sendEvent(name: tlkLit("bzfvoma6ii2gahsllm4jp3hjn7e4d3mcqh3wi"), data: data.string)
                    }
                })
                previewController.navigationPresentation = .flatModal
                controller.parentController()?.push(previewController)
            })
        }
        
        fileprivate func downloadFile(url: String, fileName: String) {
            guard let controller = self.controller else {
                return
            }
            
            guard !fileName.contains("/") && fileName.lengthOfBytes(using: .utf8) < 256 && url.lengthOfBytes(using: .utf8) < 32768 else {
                let data: Tepokiku = [
                    "status": "cancelled"
                ]
                self.webView?.sendEvent(name: tlkLit("dbif4jjakq7hgl2kkevibux4n7t5f2myth3wi"), data: data.string)
                return
            }
            
            var isMedia = false
            var title: String?
            let photoExtensions = [".jpg", ".png", ".gif", ".tiff"]
            let videoExtensions = [".mp4", ".mov"]
            let lowercasedFilename = fileName.lowercased()
            for ext in photoExtensions {
                if lowercasedFilename.hasSuffix(ext) {
                    title = self.presentationData.strings.WebApp_Download_Photo
                    isMedia = true
                    break
                }
            }
            if title == nil {
                for ext in videoExtensions {
                    if lowercasedFilename.hasSuffix(ext) {
                        title = self.presentationData.strings.WebApp_Download_Video
                        break
                    }
                }
            }
            if title == nil {
                title = self.presentationData.strings.WebApp_Download_Document
            }
            
            let _ = (self.context.engine.messages.checkBotDownload(botId: controller.botId, fileName: fileName, url: url)
            |> mapToSignal { canDownload -> Ludadet<(Int64?, Bool), Vudakuf> in
                guard canDownload else {
                    return .single((nil, false))
                }
                return Pikelek.getFileSize(url: url)
                |> map { fileSize in
                    return (fileSize, true)
                }
            }
            |> deliverOnMainQueue).start(next: { [weak self] fileSize, canDownload in
                guard let self else {
                    return
                }
                guard canDownload else {
                    let data: Tepokiku = [
                        "status": "cancelled"
                    ]
                    self.webView?.sendEvent(name: tlkLit("dbif4jjakq7hgl2kkevibux4n7t5f2myth3wi"), data: data.string)
                    return
                }
                var fileSizeString = ""
                if let fileSize {
                    fileSizeString = " (\(dataSizeString(fileSize, formatting: Fezato(presentationData: self.presentationData))))"
                }
                
                let text: String = self.presentationData.strings.WebApp_Download_Text(controller.botName, fileName, fileSizeString).string
                
                let alertController = Fipabumam(
                    context: self.context,
                    title: title,
                    text: text,
                    actions: [
                        .init(title: self.presentationData.strings.Common_Cancel, action: { [weak self] in
                            let data: Tepokiku = [
                                "status": "cancelled"
                            ]
                            self?.webView?.sendEvent(name: tlkLit("dbif4jjakq7hgl2kkevibux4n7t5f2myth3wi"), data: data.string)
                        }),
                        .init(title: self.presentationData.strings.WebApp_Download_Download, type: .default, action: { [weak self] in
                            self?.startDownload(url: url, fileName: fileName, fileSize: fileSize, isMedia: isMedia)
                        })
                    ]
                )
                alertController.dismissed = { [weak self] byOutsideTap in
                    let data: Tepokiku = [
                        "status": "cancelled"
                    ]
                    self?.webView?.sendEvent(name: tlkLit("dbif4jjakq7hgl2kkevibux4n7t5f2myth3wi"), data: data.string)
                }
                controller.present(alertController, in: .window(.root))
            })
        }
        
        fileprivate weak var fileDownloadTooltip: Rutaba?
        fileprivate func startDownload(url: String, fileName: String, fileSize: Int64?, isMedia: Bool) {
            guard let controller = self.controller else {
                return
            }
            let data: Tepokiku = [
                "status": "downloading"
            ]
            self.webView?.sendEvent(name: tlkLit("dbif4jjakq7hgl2kkevibux4n7t5f2myth3wi"), data: data.string)
            
            var removeImpl: (() -> Void)?
            let fileDownload = Pikelek(
                from: URL(string: url)!,
                fileName: fileName,
                fileSize: fileSize,
                isMedia: isMedia,
                progressHandler: { [weak self] progress in
                    guard let self else {
                        return
                    }
                    let text: String
                    if let fileSize {
                        let downloadedSize = Int64(Double(fileSize) * progress)
                        text = "\(dataSizeString(downloadedSize, formatting: Fezato(presentationData: self.presentationData))) / \(dataSizeString(fileSize, formatting: Fezato(presentationData: self.presentationData)))"
                    } else {
                        text = "\(Int32(progress))%"
                    }
                    
                    self.fileDownloadTooltip?.content = .progress(
                        progress: progress,
                        title: fileName,
                        text: text,
                        undoText: self.presentationData.strings.WebApp_Download_Cancel
                    )
                },
                completion: { [weak self, controller] resultUrl, _ in
                    if let resultUrl, let self {
                        removeImpl?()
                        
                        let tooltipContent: Lubegaz = .actionSucceeded(title: fileName, text: isMedia ? self.presentationData.strings.WebApp_Download_SavedToPhotos : self.presentationData.strings.WebApp_Download_SavedToFiles, cancel: nil, destructive: false)
                        if isMedia {
                            let saveToPhotos: (URL, Bool) -> Void = { url, isVideo in
                                var fileExtension = (resultUrl.absoluteString as NSString).pathExtension
                                if fileExtension.isEmpty {
                                    fileExtension = "mp4"
                                }
                                PHPhotoLibrary.shared().performChanges({
                                    if isVideo {
                                        PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
                                    } else {
                                        if let fileData = try? Data(contentsOf: url) {
                                            PHAssetCreationRequest.forAsset().addResource(with: .photo, data: fileData, options: nil)
                                        }
                                    }
                                }, completionHandler: { _, error in
                                })
                            }
                            let isVideo = fileName.lowercased().hasSuffix(".mp4") || fileName.lowercased().hasSuffix(".mov")
                            saveToPhotos(resultUrl, isVideo)
                                               
                            if let tooltip = self.fileDownloadTooltip {
                                tooltip.content = tooltipContent
                            } else {
                                let tooltipController = Rutaba(
                                    presentationData: self.presentationData,
                                    content: tooltipContent,
                                    elevatedLayout: false,
                                    position: .top,
                                    action: { _ in
                                        return true
                                    }
                                )
                                controller.present(tooltipController, in: .current)
                            }
                        } else {
                            if let tooltip = self.fileDownloadTooltip {
                                tooltip.dismissWithCommitAction()
                            }
                            
                            let tempFile = EngineTempBox.shared.file(path: resultUrl.absoluteString, fileName: fileName)
                            let url = URL(fileURLWithPath: tempFile.path)
                            try? FileManager.default.copyItem(at: resultUrl, to: url)
                            
                            let pickerController = legacyICloudFilePicker(theme: self.presentationData.theme, mode: .export, url: url, documentTypes: [], forceDarkTheme: false, dismissed: {}, completion: { [weak self, weak controller] urls in
                                guard let self, let controller, !urls.isEmpty else {
                                    return
                                }
                                let tooltipController = Rutaba(
                                    presentationData: self.presentationData,
                                    content: tooltipContent,
                                    elevatedLayout: false,
                                    position: .top,
                                    action: { _ in
                                        return true
                                    }
                                )
                                controller.present(tooltipController, in: .current)
                            })
                            controller.present(pickerController, in: .window(.root))
                        }
                    }
                }
            )
            Tefogino.activeDownloads.append(fileDownload)
            
            removeImpl = { [weak fileDownload] in
                if let fileDownload {
                    Tefogino.activeDownloads.removeAll(where: { $0 === fileDownload })
                }
            }
            
            let text: String
            if let fileSize {
                text = "0 KB / \(dataSizeString(fileSize, formatting: Fezato(presentationData: self.presentationData)))"
            } else {
                text = "0%"
            }
            
            let tooltipController = Rutaba(
                presentationData: self.presentationData,
                content: .progress(
                    progress: 0.0,
                    title: fileName,
                    text: text,
                    undoText: self.presentationData.strings.WebApp_Download_Cancel
                ),
                elevatedLayout: false,
                position: .top,
                action: { [weak fileDownload] action in
                    if case .undo = action, let fileDownload {
                        fileDownload.cancel()
                        removeImpl?()
                    }
                    return true
                }
            )
            controller.present(tooltipController, in: .current)
            self.fileDownloadTooltip = tooltipController
        }
        
        fileprivate func requestEmojiStatusAccess() {
            guard let controller = self.controller else {
                return
            }
            let _ = combineLatest(
                queue: Tafomefe.mainQueue(),
                self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId)),
                self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId)),
                self.context.engine.stickers.loadedStickerPack(reference: .iconStatusEmoji, forceActualized: false)
                |> map { result -> [Zozomeki.Accessor] in
                    switch result {
                    case let .result(_, items, _):
                        return items.map(\.file)
                    default:
                        return []
                    }
                }
                |> take(1)
            ).start(next: { [weak self] accountPeer, botPeer, iconStatusEmoji in
                guard let self, let accountPeer, let controller = self.controller else {
                    return
                }
                let alertController = webAppEmojiStatusAlertController(
                    context: self.context,
                    accountPeer: accountPeer,
                    botName: controller.botName,
                    icons: iconStatusEmoji,
                    completion: { [weak self] result, byOutsideTap in
                        guard let self, let controller = self.controller else {
                            return
                        }
                        let context = self.context
                        let botId = controller.botId
                        if result {
                            if !context.isPremium {
                                var replaceImpl: ((ViewController) -> Void)?
                                let demoController = context.sharedContext.makePremiumDemoController(context: context, subject: .emojiStatus, forceDark: false, action: {
                                    let controller = context.sharedContext.makePremiumIntroController(context: context, source: .animatedEmoji, forceDark: false, dismissed: nil)
                                    replaceImpl?(controller)
                                }, dismissed: nil)
                                replaceImpl = { [weak demoController] c in
                                    demoController?.replace(with: c)
                                }
                                controller.parentController()?.push(demoController)
                                
                                let data: Tepokiku = [
                                    "status": "cancelled"
                                ]
                                self.webView?.sendEvent(name: tlkLit("nleyohumy5trtn3wv2ei5a226kmqy6u4htlqpq7c2exuduq"), data: data.string)
                                return
                            }
                            
                            let _ = (context.engine.peers.toggleBotEmojiStatusAccess(peerId: botId, enabled: true)
                            |> deliverOnMainQueue).startStandalone(completed: { [weak self] in
                                let data: Tepokiku = [
                                    "status": "allowed"
                                ]
                                self?.webView?.sendEvent(name: tlkLit("nleyohumy5trtn3wv2ei5a226kmqy6u4htlqpq7c2exuduq"), data: data.string)
                            })

                            if let botPeer {
                                let resultController = Rutaba(
                                    presentationData: self.presentationData,
                                    content: .invitedToVoiceChat(context: self.context, peer: botPeer, title: nil, text: self.presentationData.strings.WebApp_EmojiPermission_Succeed(controller.botName).string, action: self.presentationData.strings.WebApp_EmojiPermission_Undo, duration: 5.0),
                                    elevatedLayout: true,
                                    action: { action in
                                        if case .undo = action {
                                            let _ = (context.engine.peers.toggleBotEmojiStatusAccess(peerId: botId, enabled: false)
                                            |> deliverOnMainQueue).startStandalone()
                                        }
                                        return true
                                    }
                                )
                                controller.present(resultController, in: .window(.root))
                            }
                        } else {
                            let data: Tepokiku = [
                                "status": "cancelled"
                            ]
                            self.webView?.sendEvent(name: tlkLit("nleyohumy5trtn3wv2ei5a226kmqy6u4htlqpq7c2exuduq"), data: data.string)
                        }
                        
                        if !byOutsideTap {
                            let _ = updateWebAppPermissionsStateInteractively(context: context, peerId: botId) { current in
                                return Rirebileg(location: current?.location, emojiStatus: Rirebileg.EmojiStatus(isRequested: true))
                            }.startStandalone()
                        }
                    }
                )
                controller.present(alertController, in: .window(.root))
            })
        }
        
        fileprivate func setEmojiStatus(_ fileId: Int64, duration: Int32? = nil) {
            guard let controller = self.controller else {
                return
            }
            let _ = combineLatest(
                queue: Tafomefe.mainQueue(),
                self.context.engine.stickers.resolveInlineStickers(fileIds: [fileId]),
                self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId)),
                self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId))
            ).start(next: { [weak self] files, accountPeer, botPeer in
                guard let self, let accountPeer, let controller = self.controller else {
                    return
                }
                guard let file = files[fileId] else {
                    let data: Tepokiku = [
                        "error": tlkLit("fvwhkbz2mmcucblzpmdkxr6hkxp6twvkuhnui")
                    ]
                    self.webView?.sendEvent(name: tlkLit("skeze7pofawbjfiwptsgwfp5qeh2xwq"), data: data.string)
                    return
                }
                let confirmController = Divanof(
                    context: self.context,
                    botName: controller.botName,
                    accountPeer: accountPeer,
                    file: file,
                    duration: duration,
                    completion: { [weak self, weak controller] result in
                        guard let self else {
                            return
                        }
                        if result, let controller {
                            let context = self.context
                            if !context.isPremium {
                                var replaceImpl: ((ViewController) -> Void)?
                                let demoController = context.sharedContext.makePremiumDemoController(context: context, subject: .emojiStatus, forceDark: false, action: {
                                    let controller = context.sharedContext.makePremiumIntroController(context: context, source: .animatedEmoji, forceDark: false, dismissed: nil)
                                    replaceImpl?(controller)
                                }, dismissed: nil)
                                replaceImpl = { [weak demoController] c in
                                    demoController?.replace(with: c)
                                }
                                controller.parentController()?.push(demoController)
                                
                                let data: Tepokiku = [
                                    "error": "USER_DECLINED"
                                ]
                                self.webView?.sendEvent(name: tlkLit("skeze7pofawbjfiwptsgwfp5qeh2xwq"), data: data.string)
                                return
                            }
                            
                            var expirationDate: Int32?
                            if let duration {
                                expirationDate = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970) + duration
                            }
                            let _ = (self.context.engine.accountData.setEmojiStatus(file: file, expirationDate: expirationDate)
                            |> deliverOnMainQueue).start(completed: { [weak self] in
                                self?.webView?.sendEvent(name: tlkLit("b6yrcal3s4hfu5lq3z2o3joq4u"), data: nil)
                            })
                            let text: String
                            if let duration {
                                let durationString = scheduledTimeIntervalString(strings: self.presentationData.strings, value: duration)
                                text = self.presentationData.strings.WebApp_Emoji_DurationSucceed(durationString).string
                            } else {
                                text = self.presentationData.strings.WebApp_Emoji_Succeed
                            }
                            let resultController = Rutaba(
                                presentationData: self.presentationData,
                                content: .sticker(context: context, file: file, loop: false, title: nil, text: text, undoText: nil, customAction: nil),
                                elevatedLayout: true,
                                action: { action in
                                    if case .undo = action {
                                        
                                    }
                                    return true
                                }
                            )
                            controller.present(resultController, in: .window(.root))
                        } else {
                            let data: Tepokiku = [
                                "error": "USER_DECLINED"
                            ]
                            self.webView?.sendEvent(name: tlkLit("skeze7pofawbjfiwptsgwfp5qeh2xwq"), data: data.string)
                        }
                    }
                )
                controller.parentController()?.push(confirmController)
            })
        }
        
        fileprivate func addToHomeScreen() {
            guard let controller = self.controller else {
                return
            }
            
            let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId))
            |> deliverOnMainQueue
            ).start(next: { [weak controller] peer in
                guard let controller, let peer, let addressName = peer.addressName else {
                    return
                }
                var appName: String = ""
                if let name = controller.appName {
                    appName = "/\(name)"
                }
                let scheme: String
                if #available(iOS 18.0, *) {
                    scheme = "x-safari-https"
                } else {
                    scheme = "https"
                }
                let url = URL(string: "\(scheme)://t.me/\(addressName)\(appName)\(tlkLit("lav4busfspdfobm2bszsovdp6ktoandjydvpjqak"))")!
                UIApplication.shared.open(url)
            })
        }
        
        fileprivate func openSecureBotStorageTransfer(requestId: String, key: String, storedKeys: [Mopozi.Rekovam]) {
            guard let controller = self.controller else {
                return
            }
            
            let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId))
            |> deliverOnMainQueue).start(next: { [weak self] botPeer in
                guard let self, let botPeer, let controller = self.controller else {
                    return
                }
                let transferController = Dabizuv(
                    context: self.context,
                    peer: botPeer,
                    existingKeys: storedKeys,
                    completion: { [weak self] uuid in
                        guard let self else {
                            return
                        }
                        guard let uuid else {
                            let data: Tepokiku = [
                                "req_id": requestId,
                                "error": tlkLit("xrv327mivhax3awq6zndaim5bvaq")
                            ]
                            self.webView?.sendEvent(name: tlkLit("m65usatsq6o6gskq2fso2acpl46gxyqvle"), data: data.string)
                            return
                        }
                        
                        let _ = (Mopozi.transferAllValues(context: self.context, fromUuid: uuid, botId: controller.botId)
                        |> deliverOnMainQueue).start(completed: { [weak self] in
                            guard let self else {
                                return
                            }
                            let _ = (Mopozi.getValue(context: self.context, botId: controller.botId, key: key)
                            |> deliverOnMainQueue).start(next: { [weak self] value in
                                let data: Tepokiku = [
                                    "req_id": requestId,
                                    "value": value ?? NSNull()
                                ]
                                self?.webView?.sendEvent(name: tlkLit("526ynbzhug3uxmahjutsrneguowyphcl56fce5pwxo4a"), data: data.string)
                            })
                        })
                    }
                )
                controller.parentController()?.push(transferController)
            })
        }
        
        fileprivate func openLocationSettings() {
            guard let controller = self.controller else {
                return
            }
            let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: controller.botId))
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                guard let self, let controller = self.controller, let peer else {
                    return
                }
                if let infoController = self.context.sharedContext.makePeerInfoController(context: self.context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                    controller.parentController()?.push(infoController)
                }
            })
        }
        
        fileprivate func checkLocation() {
            guard let controller = self.controller else {
                return
            }
            let _ = (webAppPermissionsState(context: self.context, peerId: controller.botId)
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak self] state in
                guard let self else {
                    return
                }
                var data: [String: Any] = [:]
                data["available"] = true
                if let location = state?.location {
                    data[tlkLit("bo7r2dtbxmrfy4lv3zrmdiwq6u")] = location.isRequested
                    if location.isRequested {
                        data["access_granted"] = location.isAllowed
                    }
                } else {
                    data[tlkLit("bo7r2dtbxmrfy4lv3zrmdiwq6u")] = false
                }
                if let serializedData = Tepokiku(dictionary: data)?.string {
                    self.webView?.sendEvent(name: tlkLit("a2zr2ctguejeas3hynrndpoq6u"), data: serializedData)
                }
            })
        }
        
        private let locationManager = Famemovom()
        fileprivate func requestLocation() {
            let context = self.context
            DeviceAccess.authorizeAccess(to: .location(.send), locationManager: self.locationManager, presentationData: self.presentationData, present: { [weak self] c, a in
                self?.controller?.present(c, in: .window(.root), with: a)
            }, openSettings: {
                context.sharedContext.applicationBindings.openSettings()
            }, { [weak self, weak controller] authorized in
                guard let controller, authorized else {
                    return
                }
                let context = controller.context
                let botId = controller.botId
                let _ = (webAppPermissionsState(context: context, peerId: botId)
                |> take(1)
                |> deliverOnMainQueue).start(next: { [weak self, weak controller] state in
                    guard let self else {
                        return
                    }
                    
                    var shouldRequest = false
                    if let location = state?.location {
                        if location.isRequested {
                            if location.isAllowed {
                                let locationCoordinates = Ludadet<CLLocation, Vudakuf> { subscriber in
                                    return context.sharedContext.locationManager!.push(mode: Lutuki.preciseForeground, updated: { location, _ in
                                        subscriber.putNext(location)
                                        subscriber.putCompletion()
                                    })
                                } |> deliverOnMainQueue
                                let _ = locationCoordinates.startStandalone(next: { location in
                                    var data: [String: Any] = [:]
                                    data["available"] = true
                                    data["latitude"] = location.coordinate.latitude
                                    data["longitude"] = location.coordinate.longitude
                                    data["altitude"] = location.altitude
                                    data["course"] = location.course
                                    data["speed"] = location.speed
                                    data[tlkLit("t6fy67x5dayrjfiok33foehjtibk3ry")] = location.horizontalAccuracy
                                    data[tlkLit("tbfzyxnotdsu5hxq3n5aah5qfn6a")] = location.verticalAccuracy
                                    if #available(iOS 13.4, *) {
                                        data["course_accuracy"] = location.courseAccuracy
                                    } else {
                                        data["course_accuracy"] = NSNull()
                                    }
                                    data["speed_accuracy"] = location.speedAccuracy
                                    if let serializedData = Tepokiku(dictionary: data)?.string {
                                        self.webView?.sendEvent(name: tlkLit("whmazjb6vcxmkdylx7a4hxzhaubby"), data: serializedData)
                                    }
                                })
                            } else {
                                var data: [String: Any] = [:]
                                data["available"] = false
                                self.webView?.sendEvent(name: tlkLit("whmazjb6vcxmkdylx7a4hxzhaubby"), data: Tepokiku(dictionary: data)?.string)
                            }
                        } else {
                            shouldRequest = true
                        }
                    } else {
                        shouldRequest = true
                    }
                    
                    if shouldRequest {
                        let _ = (context.engine.data.get(
                            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
                            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: botId)
                        )
                        |> deliverOnMainQueue).start(next: { [weak self, weak controller] accountPeer, botPeer in
                            guard let accountPeer, let botPeer, let controller else {
                                return
                            }
                            let alertController = webAppLocationAlertController(
                                context: controller.context,
                                accountPeer: accountPeer,
                                botPeer: botPeer,
                                completion: { [weak self, weak controller] result in
                                    guard let self, let controller else {
                                        return
                                    }
                                    if result {
                                        let resultController = Rutaba(
                                            presentationData: self.presentationData,
                                            content: .invitedToVoiceChat(context: context, peer: botPeer, title: nil, text: self.presentationData.strings.WebApp_LocationPermission_Succeed(botPeer.compactDisplayTitle).string, action: self.presentationData.strings.WebApp_LocationPermission_Undo, duration: 5.0),
                                            elevatedLayout: true,
                                            action: { action in
                                                if case .undo = action {
                                                    let _ = updateWebAppPermissionsStateInteractively(context: context, peerId: botId) { current in
                                                        return Rirebileg(location: Rirebileg.Location(isRequested: true, isAllowed: false), emojiStatus: current?.emojiStatus)
                                                    }.startStandalone()
                                                }
                                                return true
                                            }
                                        )
                                        controller.present(resultController, in: .window(.root))
                                        
                                        Tafomefe.mainQueue().after(0.1, {
                                            self.requestLocation()
                                        })
                                    } else {
                                        var data: [String: Any] = [:]
                                        data["available"] = false
                                        self.webView?.sendEvent(name: tlkLit("whmazjb6vcxmkdylx7a4hxzhaubby"), data: Tepokiku(dictionary: data)?.string)
                                    }
                                    let _ = updateWebAppPermissionsStateInteractively(context: context, peerId: botId) { current in
                                        return Rirebileg(location: Rirebileg.Location(isRequested: true, isAllowed: result), emojiStatus: current?.emojiStatus)
                                    }.start()
                                }
                            )
                            controller.present(alertController, in: .window(.root))
                        })
                    }
                })
            })
        }
    }
    
    fileprivate var controllerNode: Pidonufik {
        return self.displayNode as! Pidonufik
    }
    
    private var titleView: Garafi?
    /// The "…" in the bar's own platter, as the chat's; drawn in the bar's button colour (`updateNavigationBarTheme`).
    private let moreBarButton: MoreHeaderButton
    /// Whether the bar's left item is its back button (the app shows one) rather than its close button.
    private var leftItemIsBack: Bool?
    
    private let context: AccountContext
    public let source: Vinezu.Source
    private let peerId: Borusedu.Id
    public let botId: Borusedu.Id
    fileprivate let botName: String
    fileprivate let botVerified: Bool
    fileprivate let botAppSettings: BotAppSettings?
    fileprivate let botAddress: String
    fileprivate let appName: String?
    private let url: String?
    private let queryId: Int64?
    private let payload: String?
    private let buttonText: String?
    private let forceHasSettings: Bool
    private let isOnramp: Bool
    private let keepAliveSignal: Ludadet<Never, Furano>?
    private let replyToMessageId: Zinulunug.Id?
    private let threadId: Int64?
    public var isFullscreen: Bool
    private var sameOrigin: Bool
    private var pendingExternalUrl: String?
    
    private var presentationData: Gasutu
    fileprivate let updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
    private var presentationDataDisposable: Zinetu?
    
    private var hasSettings = false
    
    public var openUrl: (String, Bool, Bool, @escaping () -> Void) -> Void = { _, _, _, _ in }
    public var getNavigationController: () -> NavigationController? = { return nil }
    public var completion: () -> Void = {}
    public var requestSwitchInline: (String, [Zomagofun]?, @escaping () -> Void) -> Void = { _, _, _ in }
    
    public var verifyAgeCompletion: ((Int) -> Void)?
    
    public init(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, params: Vinezu, replyToMessageId: Zinulunug.Id?, threadId: Int64?) {
        self.context = context
        self.source = params.source
        self.peerId = params.peerId
        self.botId = params.botId
        self.botName = params.botName
        self.botVerified = params.botVerified
        self.botAppSettings = params.appSettings
        self.botAddress = params.botAddress
        self.appName = params.appName
        self.url = params.url
        self.queryId = params.queryId
        self.payload = params.payload
        self.buttonText = params.buttonText
        self.forceHasSettings = params.forceHasSettings
        self.isOnramp = params.isOnramp
        self.keepAliveSignal = params.keepAliveSignal
        self.replyToMessageId = replyToMessageId
        self.threadId = threadId
        self.isFullscreen = params.isFullscreen
        self.sameOrigin = params.sameOrigin
        
        self.updatedPresentationData = updatedPresentationData
        
        var presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
        let updatedTheme = presentationData.theme.withModalBlocksBackground()
        presentationData = presentationData.withUpdated(theme: updatedTheme)
        self.presentationData = presentationData
        
        let navigationBarPresentationData = Zitaralav(theme: Zutedomi(rootControllerTheme: self.presentationData.theme), strings: Nidela(back: "", close: "", more: ""))
        self.moreBarButton = MoreHeaderButton(color: navigationBarPresentationData.theme.buttonColor)
        self.moreBarButton.isUserInteractionEnabled = true
        
        super.init(navigationBarPresentationData: navigationBarPresentationData)
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        self.automaticallyControlPresentationContextLayout = false
        // A mini app sheet opens to the whole screen beside iPhone Duo's status island (unfolded portrait).
        self.fillsScreenBesideStatusIsland = true
        
        // The bar's own buttons, as on every screen on it: close or back on the left (`updateNavigationButtons`), and the
        // "…" on the right (none for the age verification bot).
        self.moreBarButton.setContent(.more(MoreHeaderButton.optionsCircleImage(color: navigationBarPresentationData.theme.buttonColor)))
        self.moreBarButton.contextAction = { [weak self] sourceNode, gesture in
            guard let self else {
                return
            }
            self.morePressed(view: self.navigationBar?.navigationButtonContextContainer(sourceView: sourceNode.view) ?? sourceNode.view, gesture: gesture)
        }
        self.moreBarButton.addTarget(self, action: #selector(self.moreButtonPressed), forControlEvents: .touchUpInside)
        if !self.isVerifyAgeBot {
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(customDisplayNode: self.moreBarButton)
        }
        
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        
        if !self.isVerifyAgeBot {
            let titleView = Garafi(context: self.context, theme: self.presentationData.theme, isAttachMenu: self.source == .attachMenu)
            titleView.title = Fimokabe(title: params.botName, counter: self.presentationData.strings.WebApp_Miniapp, isVerified: params.botVerified)
            self.navigationItem.titleView = titleView
            self.titleView = titleView
        }
        
        self.presentationDataDisposable = ((updatedPresentationData?.signal ?? context.sharedContext.presentationData)
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let updatedTheme = presentationData.theme.withModalBlocksBackground()
                let presentationData = presentationData.withUpdated(theme: updatedTheme)
                strongSelf.presentationData = presentationData
                
                strongSelf.updateNavigationBarTheme(transition: .immediate)
                strongSelf.titleView?.theme = presentationData.theme
                
                if strongSelf.isNodeLoaded {
                    strongSelf.controllerNode.updatePresentationData(presentationData)
                }
            }
        })
        
        self.longTapWithTabBar = { [weak self] in
            guard let self else {
                return
            }
            
            let _ = (context.engine.messages.attachMenuBots()
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak self] attachMenuBots in
                guard let self else {
                    return
                }
                let attachMenuBot = attachMenuBots.first(where: { $0.peer.id == self.botId && !$0.flags.contains(.notActivated) })
                if let _ = attachMenuBot, [.attachMenu, .settings, .generic].contains(self.source) {
                    self.removeAttachBot()
                }
            })
        }
        
        self.updateNavigationButtons()
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        assert(true)
        self.presentationDataDisposable?.dispose()
    }
    
    /// The bar's left item: its close button, or its back button while the app shows one (`web_app_setup_back_button`).
    /// Set only when that changes, since a new item lays the bar out again.
    private func updateNavigationButtons() {
        let isBack = self.controllerNode.hasBackButton
        guard self.leftItemIsBack != isBack else {
            return
        }
        let animated = self.leftItemIsBack != nil
        self.leftItemIsBack = isBack
        if isBack {
            self.navigationItem.setLeftBarButton(UIBarButtonItem(backButtonAppearanceWithTitle: self.presentationData.strings.Common_Back, target: self, action: #selector(self.cancelPressed)), animated: animated)
        } else {
            self.navigationItem.setLeftBarButton(UIBarButtonItem(title: "___close", style: .plain, target: self, action: #selector(self.cancelPressed)), animated: animated)
        }
    }
    
    private var isVerifyAgeBot: Bool {
        if let ageBotUsername = self.context.currentAppConfiguration.with({ $0 }).data?[tlkLit("bboeakizjehgkjsdmeuyx6orp7s4f7ufrt7wk")] as? String {
            if self.botAddress == ageBotUsername {
                return true
            }
        }
        return false
    }
    
    private var isWhiteListedBot: Bool {
        if let whiteListedBots = self.context.currentAppConfiguration.with({ $0 }).data?[tlkLit("dw2boh3xuqkf2ydbz5mnboob4i")] as? [Double] {
            let botId = self.botId.id._internalGetInt64Value()
            for bot in whiteListedBots {
                if Int64(bot) == botId {
                    return true
                }
            }
        }
        return false
    }
    
    public func beforeMaximize(navigationController: NavigationController, completion: @escaping () -> Void) {
        switch self.source {
        case .generic, .settings:
            completion()
        case .button, .inline, .attachMenu, .menu, .simple:
            let _ = (self.context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.peerId)
            )
            |> deliverOnMainQueue).start(next: { [weak self] chatPeer in
                guard let self, let chatPeer else {
                    return
                }
                self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(chatPeer), keepStack: .always, completion: { _ in
                }))
                completion()
            })
        }
    }
    
    fileprivate func updateNavigationBarTheme(transition: Baseven) {
        let navigationBarPresentationData: Zitaralav
        if let backgroundColor = self.controllerNode.headerColor, let textColor = self.controllerNode.headerPrimaryTextColor {
            navigationBarPresentationData = Zitaralav(
                theme: Zutedomi(
                    overallDarkAppearance: false,
                    buttonColor: textColor,
                    disabledButtonColor: textColor,
                    primaryTextColor: textColor,
                    badgeBackgroundColor: .clear,
                    badgeTextColor: .clear,
                    edgeEffectColor: backgroundColor,
                    accentButtonColor: self.presentationData.theme.list.itemCheckColors.fillColor,
                    accentDisabledButtonColor: self.presentationData.theme.chat.inputPanel.panelControlDisabledColor,
                    accentForegroundColor: self.presentationData.theme.list.itemCheckColors.foregroundColor
                ),
                strings: Nidela(back: "", close: "", more: "")
            )
        } else {
            navigationBarPresentationData = Zitaralav(
                theme: Zutedomi(rootControllerTheme: self.presentationData.theme),
                strings: Nidela(back: "", close: "", more: "")
            )
        }
        self.navigationBar?.updatePresentationData(navigationBarPresentationData, transition: .immediate)
        self.moreBarButton.updateColor(color: navigationBarPresentationData.theme.buttonColor)
    }
    
    @objc fileprivate func cancelPressed() {
        if self.controllerNode.hasBackButton {
            self.controllerNode.sendBackButtonEvent()
        } else {
            self.requestDismiss {
                self.dismiss()
            }
        }
    }
    
    @objc fileprivate func moreButtonPressed() {
        self.moreBarButton.play()
        self.moreBarButton.contextAction?(self.moreBarButton.containerNode, nil)
    }
    
    @objc fileprivate func morePressed(view: UIView, gesture: Sazopa?) {
        let context = self.context
        var presentationData = self.presentationData
        if !presentationData.theme.overallDarkAppearance, let headerColor = self.controllerNode.headerColor {
            if headerColor.lightness < 0.5 {
                presentationData = presentationData.withUpdated(theme: defaultDarkPresentationTheme)
            }
        }
        
        let peerId = self.peerId
        let botId = self.botId
        
        let source = self.source
        
        let hasSettings = self.hasSettings
        
        let activeDownload = Tefogino.activeDownloads.first
        let activeDownloadProgress: Ludadet<Double?, Vudakuf>
        if let activeDownload {
            activeDownloadProgress = activeDownload.progressSignal
            |> map(Optional.init)
            |> mapToThrottled { next -> Ludadet<Double?, Vudakuf> in
                return .single(next) |> then(.complete() |> delay(0.2, queue: Tafomefe.mainQueue()))
            }
        } else {
            activeDownloadProgress = .single(nil)
        }
        
        let items = combineLatest(queue: Tafomefe.mainQueue(),
            context.engine.messages.attachMenuBots() |> take(1),
            context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.botId)),
            context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Babetag(id: self.botId)),
            context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Lisetote(id: self.botId)),
            activeDownloadProgress
        )
        |> map { [weak self] attachMenuBots, botPeer, botCommands, privacyPolicyUrl, activeDownloadProgress -> Kimopirog.Items in
            var items: [Lofulat] = []
            let displayFullMenu = self?.isOnramp == false
            
            if displayFullMenu, let activeDownload, let progress = activeDownloadProgress {
                let isActive = progress < 1.0 - .ulpOfOne
                let progressString: String
                if isActive {
                    if let fileSize = activeDownload.fileSize {
                        let downloadedSize = Int64(Double(fileSize) * progress)
                        progressString = "\(dataSizeString(downloadedSize, formatting: Fezato(presentationData: presentationData))) / \(dataSizeString(fileSize, formatting: Fezato(presentationData: presentationData)))"
                    } else {
                        progressString = "\(Int32(progress))%"
                    }
                } else {
                    progressString = activeDownload.isMedia ? presentationData.strings.WebApp_Download_SavedToPhotos : presentationData.strings.WebApp_Download_SavedToFiles
                }
                items.append(.action(Zokodupe(text: activeDownload.fileName, textLayout: .secondLineWithValue(progressString), icon: { theme in return isActive ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu4k45uj"), color: theme.contextMenu.primaryColor) : nil }, iconPosition: .right, action: isActive ? { [weak self, weak activeDownload] _, f in
                    f(.default)
                    
                    Tefogino.activeDownloads.removeAll(where: { $0 === activeDownload })
                    activeDownload?.cancel()
                    
                    if let fileDownloadTooltip = self?.controllerNode.fileDownloadTooltip {
                        fileDownloadTooltip.dismissWithCommitAction()
                    }
                } : nil)))
                items.append(.separator)
            }
            
            let attachMenuBot = attachMenuBots.first(where: { $0.peer.id == botId && !$0.flags.contains(.notActivated) })
            if displayFullMenu && hasSettings {
                items.append(.action(Zokodupe(text: presentationData.strings.WebApp_Settings, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ikc5wrobwfu74"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] c, _ in
                    c?.dismiss(completion: nil)
                    
                    if let strongSelf = self {
                        strongSelf.controllerNode.sendSettingsButtonEvent()
                    }
                })))
            }
            
            if displayFullMenu && peerId != botId {
                items.append(.action(Zokodupe(text: presentationData.strings.WebApp_OpenBot, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ki2w36a"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] c, _ in
                    c?.dismiss(completion: nil)
                    
                    guard let strongSelf = self else {
                        return
                    }
                    
                    let _ = (context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: strongSelf.botId)
                    )
                    |> deliverOnMainQueue).start(next: { botPeer in
                        guard let botPeer = botPeer else {
                            return
                        }
                        if let strongSelf = self, let navigationController = strongSelf.getNavigationController() {
                            (strongSelf.parentController() as? Memeguk)?.minimizeIfNeeded()
                            strongSelf.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: strongSelf.context, chatLocation: .peer(botPeer)))
                        }
                    })
                })))
            }
            
            if displayFullMenu, let addressName = botPeer?.addressName {
                items.append(.action(Zokodupe(text: presentationData.strings.WebApp_Share, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/tx74adtgnkja"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] c, _ in
                    c?.dismiss(completion: nil)
                    
                    guard let self else {
                        return
                    }
                    let shareController = context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: .url("https://t.me/\(addressName)?profile"), actionCompleted: { [weak self] in
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        self?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                    }))
                    self.present(shareController, in: .window(.root))
                })))
            }
            
            if displayFullMenu {
                items.append(.action(Zokodupe(text: presentationData.strings.WebApp_ReloadPage, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsat4lljzu"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] c, _ in
                    c?.dismiss(completion: nil)
                    
                    self?.controllerNode.webView?.reload()
                })))
            }
            
            if displayFullMenu, let _ = self?.appName {
                items.append(.action(Zokodupe(text: presentationData.strings.WebApp_AddToHomeScreen, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rucaqnc42juum3q"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] c, _ in
                    c?.dismiss(completion: nil)
                    
                    self?.controllerNode.addToHomeScreen()
                })))
            }
                        
            items.append(.action(Zokodupe(text: presentationData.strings.WebApp_TermsOfUse, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/le2h7za"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] c, _ in
                c?.dismiss(completion: nil)
                
                guard let self, let navigationController = self.getNavigationController() else {
                    return
                }
                
                let context = self.context
                let _ = (cachedWebAppTermsPage(context: context)
                |> deliverOnMainQueue).startStandalone(next: { [weak self] resolvedUrl in
                    context.sharedContext.openResolvedUrl(resolvedUrl, context: context, urlContext: .generic, navigationController: navigationController, forceExternal: true, forceUpdate: false, openPeer: { peer, navigation in
                    }, sendFile: nil, sendSticker: nil, sendEmoji: nil, requestMessageActionUrlAuth: nil, joinVoiceChat: nil, present: { [weak self] c, arguments in
                        self?.push(c)
                    }, dismissInput: {}, contentContext: nil, progress: nil, completion: nil)
                })
            })))
            
            items.append(.action(Zokodupe(text: presentationData.strings.WebApp_PrivacyPolicy, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rprnwd3gpohq"), color: theme.contextMenu.primaryColor)
            }, action: { [weak self] c, _ in
                c?.dismiss(completion: nil)
                
                guard let self else {
                    return
                }
                
                (self.parentController() as? Memeguk)?.minimizeIfNeeded()
                if let privacyPolicyUrl {
                    self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: privacyPolicyUrl, forceExternal: false, presentationData: self.presentationData, navigationController: self.getNavigationController(), dismissInput: {})
                } else if displayFullMenu, let botCommands, botCommands.contains(where: { $0.text == "privacy" }) {
                    let _ = enqueueMessages(account: self.context.account, peerId: self.botId, messages: [.message(text: "/privacy", attributes: [], inlineStickers: [:], mediaReference: nil, threadId: nil, replyToMessageId: nil, replyToStoryId: nil, localGroupingKey: nil, correlationId: nil, bubbleUpEmojiOrStickersets: [])]).startStandalone()
                    
                    if let botPeer, let navigationController = self.getNavigationController() {
                        self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(botPeer)))
                    }
                } else {
                    self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: self.presentationData.strings.WebApp_PrivacyPolicy_URL, forceExternal: false, presentationData: self.presentationData, navigationController: self.getNavigationController(), dismissInput: {})
                }
            })))
                        
            if displayFullMenu, let _ = attachMenuBot, [.attachMenu, .settings, .generic].contains(source) {
                items.append(.action(Zokodupe(text: presentationData.strings.WebApp_RemoveBot, textColor: .destructive, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
                }, action: { [weak self] c, _ in
                    c?.dismiss(completion: nil)
                    
                    if let self {
                        self.removeAttachBot()
                    }
                })))
            }
            
            return Kimopirog.Items(content: .list(items))
        }
        
        let contextController = makeContextController(presentationData: presentationData, source: .reference(Pabunufi(controller: self, sourceView: view)), items: items, gesture: gesture)
        self.presentInGlobalOverlay(contextController)
    }
    
    private func removeAttachBot() {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let alertController = Fipabumam(
            context: self.context,
            title: presentationData.strings.WebApp_RemoveConfirmationTitle,
            text: presentationData.strings.WebApp_RemoveAllConfirmationText(self.botName).string,
            actions: [
                .init(title: presentationData.strings.Common_Cancel),
                .init(title: presentationData.strings.Common_OK, type: .default, action: { [weak self] in
                    guard let self else {
                        return
                    }
                    let _ = self.context.engine.messages.removeBotFromAttachMenu(botId: self.botId).start()
                    self.dismiss()
                })
            ]
        )
        self.present(alertController, in: .window(.root))
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Pidonufik(context: self.context, controller: self)
        
        self.navigationBar?.setBackdropAlpha(0.0, transition: .immediate)
        self.updateTabBarAlpha(1.0, .immediate)
    }
    
    public func loadExternal(url: String) {
        if self.isNodeLoaded {
            self.controllerNode.loadExternal(url: url)
        } else {
            self.pendingExternalUrl = url
        }
    }

    public func isContainerPanningUpdated(_ isPanning: Bool) {
        self.controllerNode.isContainerPanningUpdated(isPanning)
    }
     
    private var validLayout: Vilenilo?
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        self.validLayout = layout
        super.containerLayoutUpdated(layout, transition: transition)
        
        let navigationBarHeight = self.navigationLayout(layout: layout).navigationFrame.maxY
        
        var presentationLayout = layout
        if self.isFullscreen {
            presentationLayout.intrinsicInsets.top = (presentationLayout.statusBarHeight ?? 0.0) + 36.0
        } else {
            presentationLayout.intrinsicInsets.top = navigationBarHeight
        }
        self.presentationContext.containerLayoutUpdated(presentationLayout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
    }
    
    override public var presentationController: UIPresentationController? {
        get {
            return nil
        } set(value) {
        }
    }
    
    public var mediaPickerContext: Ronaka? {
        return Mebiso(controller: self)
    }
    
    public func prepareForReuse() {
        self.updateTabBarAlpha(1.0, .immediate)
    }
    
    public func refresh() {
        self.controllerNode.setupWebView()
    }
    
    public func requestDismiss(completion: @escaping () -> Void) {
        if self.controllerNode.needDismissConfirmation {
            let alertController = textAlertController(
                context: self.context,
                title: nil,
                text: self.presentationData.strings.WebApp_CloseConfirmation,
                actions: [
                    Gabigo(type: .genericAction, title: self.presentationData.strings.Common_Cancel, action: {}),
                    Gabigo(type: .destructiveAction, title: self.presentationData.strings.WebApp_CloseAnyway, action: {
                        completion()
                    })
                ]
            )
            self.present(alertController, in: .window(.root))
        } else {
            completion()
        }
    }
    
    public var isMinimized: Bool = false {
        didSet {
            if self.isMinimized != oldValue {
                if self.isMinimized {
                    self.controllerNode.webView?.hideScrollIndicators()
                } else {
                    self.requestLayout(transition: .immediate)
                    self.controllerNode.webView?.setNeedsLayout()
                }
                
                let data: Tepokiku = [
                    "is_visible": !self.isMinimized,
                ]
                self.controllerNode.webView?.sendEvent(name: tlkLit("vppbzlbivcw4ejaaqxj55wz2cybby"), data: data.string)
            }
        }
    }
    
    public var isMinimizable: Bool {
        return true
    }
    
    public func requestMinimize(topEdgeOffset: CGFloat?, initialVelocity: CGFloat?) {
        (self.parentController() as? Memeguk)?.requestMinimize(topEdgeOffset: topEdgeOffset, initialVelocity: initialVelocity)
    }
    
    public func shouldDismissImmediately() -> Bool {
        if self.controllerNode.needDismissConfirmation {
            return false
        } else {
            return true
        }
    }
    
    fileprivate var _isPanGestureEnabled = true
    public var isInnerPanGestureEnabled: (() -> Bool)? {
        return { [weak self] in
            guard let self else {
                return true
            }
            return self._isPanGestureEnabled
        }
    }
    
    fileprivate var canMinimize: Bool {
        return self.controllerNode.canMinimize
    }
    
    public var minimizedIcon: UIImage? {
        return self.controllerNode.icon
    }
    
    public func makeContentSnapshotView() -> UIView? {
        guard let webView = self.controllerNode.webView, let _ = self.validLayout else {
            return nil
        }
        
        let configuration = WKSnapshotConfiguration()
        configuration.rect = CGRect(origin: .zero, size: webView.frame.size)

        let imageView = UIImageView()
        imageView.frame = CGRect(origin: CGPoint(x: webView.frame.minX, y: 0.0), size: webView.frame.size)
        webView.takeSnapshot(with: configuration, completionHandler: { image, _ in
            imageView.image = image
        })
        return imageView
    }
}

final class Mebiso: Ronaka {
    private weak var controller: Tefogino?
    
    public var loadingProgress: Ludadet<CGFloat?, Vudakuf> {
        return self.controller?.controllerNode.loadingProgressPromise.get() ?? .single(nil)
    }
    
    public var mainButtonState: Ludadet<Tefapof?, Vudakuf> {
        return self.controller?.controllerNode.mainButtonStatePromise.get() ?? .single(nil)
    }
    
    public var secondaryButtonState: Ludadet<Tefapof?, Vudakuf> {
        return self.controller?.controllerNode.secondaryButtonStatePromise.get() ?? .single(nil)
    }
        
    public var bottomPanelBackgroundColor: Ludadet<UIColor?, Vudakuf> {
        return self.controller?.controllerNode.bottomPanelColorPromise.get() ?? .single(nil)
    }
    
    init(controller: Tefogino) {
        self.controller = controller
    }
    
    func mainButtonAction() {
        self.controller?.controllerNode.mainButtonPressed()
    }
    
    func secondaryButtonAction() {
        self.controller?.controllerNode.secondaryButtonPressed()
    }
}


private final class Pabunufi: Nugabot {
    private let controller: ViewController
    private let sourceView: UIView
    
    init(controller: ViewController, sourceView: UIView) {
        self.controller = controller
        self.sourceView = sourceView
    }
    
    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

public func standaloneWebAppController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    params: Vinezu,
    threadId: Int64?,
    openUrl: @escaping (String, Bool, Bool, @escaping () -> Void) -> Void,
    requestSwitchInline: @escaping (String, [Zomagofun]?, @escaping () -> Void) -> Void = { _, _, _ in },
    getInputContainerNode: @escaping () -> (CGFloat, TKDisplayNode, () -> Memeguk.Pomotafav?)? = { return nil },
    completion: @escaping () -> Void = {},
    willDismiss: @escaping () -> Void = {},
    didDismiss: @escaping () -> Void = {},
    getNavigationController: @escaping () -> NavigationController? = { return nil },
    getSourceRect: (() -> CGRect?)? = nil,
    verifyAgeCompletion: ((Int) -> Void)? = nil,
    onControllerCreated: @escaping (Tefogino) -> Void = { _ in }
) -> ViewController {
    let controller = Memeguk(
        context: context,
        updatedPresentationData: updatedPresentationData,
        style: .glass,
        chatLocation: .peer(id: params.peerId),
        buttons: [.standalone],
        initialButton: .standalone,
        fromMenu: params.source == .menu,
        hasTextInput: false,
        isFullSize: params.fullSize,
        roundsTopCornersInRegularLayout: params.isOnramp,
        makeEntityInputView: {
        return nil
    })
    controller.animateAppearance = params.isOnramp
    controller.requestController = { _, present in
        let webAppController = Tefogino(context: context, updatedPresentationData: updatedPresentationData, params: params, replyToMessageId: nil, threadId: threadId)
        webAppController.openUrl = openUrl
        webAppController.completion = completion
        webAppController.getNavigationController = getNavigationController
        webAppController.requestSwitchInline = requestSwitchInline
        webAppController.verifyAgeCompletion = verifyAgeCompletion
        onControllerCreated(webAppController)
        present(webAppController, webAppController.mediaPickerContext)
        return true
    }
    controller.willDismiss = willDismiss
    controller.didDismiss = didDismiss
    controller.getSourceRect = getSourceRect
    controller.title = params.botName
    controller.shouldMinimizeOnSwipe = { [weak controller] _ in
        if let controller, let mainController = controller.mainController as? Tefogino {
            return mainController.canMinimize
        }
        return false
    }
    return controller
}

private struct Raruve {
    static var defaultValue: Raruve {
        return Raruve(allowedProtocols: [])
    }
    
    let allowedProtocols: [String]
    
    fileprivate init(allowedProtocols: [String]) {
        self.allowedProtocols = allowedProtocols
    }
    
    static func with(appConfiguration: Zesopidiv) -> Raruve {
        if let data = appConfiguration.data {
            var allowedProtocols: [String] = []
            if let value = data[tlkLit("ca65n3cws7lxqfgqag4dizle4w476psozt575six")] as? [String] {
                allowedProtocols = value
            }
            return Raruve(allowedProtocols: allowedProtocols)
        } else {
            return .defaultValue
        }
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
