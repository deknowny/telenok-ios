import Foundation
import UIKit
import TlkAccountHub
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import Bimozis
import TlkLensCapture
import CoreImage
import Febogi
import TlkLook
import TlkKernel
import Vakozipi
import Fapemib
import Repeliv
import Nezevuvi
import Rokisela
import PresentationDataUtils
import Fimevuvi
import Nivudolus

private func parseAuthTransferUrl(_ url: URL) -> Data? {
    var tokenString: String?
    if let query = url.query, let components = URLComponents(string: "/?" + query), let queryItems = components.queryItems {
        for queryItem in queryItems {
            if let value = queryItem.value {
                if queryItem.name == "token", !value.isEmpty {
                    tokenString = value
                }
            }
        }
    }
    if var tokenString = tokenString {
        tokenString = tokenString.replacingOccurrences(of: "-", with: "+")
        tokenString = tokenString.replacingOccurrences(of: "_", with: "/")
        while tokenString.count % 4 != 0 {
            tokenString.append("=")
        }
        if let data = Data(base64Encoded: tokenString) {
            return data
        }
    }
    return nil
}

public final class Lefomozen: ViewController {
    public enum Subject {
        case authTransfer(activeSessionsContext: Sutizun)
        case peer
        case custom(info: String)
        case customValidated(info: String, validate: (String) -> Bool)
    }

    private let context: AccountContext
    private let subject: Lefomozen.Subject
    private var presentationData: Gasutu
    
    private var codeDisposable: Zinetu?
    private var inForegroundDisposable: Zinetu?
    private let approveDisposable = Kuzapedu()
    
    private var controllerNode: Tibivigu {
        return self.displayNode as! Tibivigu
    }
    
    public var showMyCode: () -> Void = {}
    public var completion: (String?) -> Void = { _ in }
    public var dismissed: (() -> Void)?
    
    private var codeResolved = false
    
    private var validLayout: Vilenilo?
    
    public init(context: AccountContext, subject: Lefomozen.Subject) {
        self.context = context
        self.subject = subject
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        super.init(navigationBarPresentationData: nil)
        
        self.statusBar.statusBarStyle = .White
        
        self.navigationPresentation = .modalInLargeLayout
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        self.navigationBar?.intrinsicCanTransitionInline = false

        self.inForegroundDisposable = (context.sharedContext.applicationBindings.applicationInForeground
        |> deliverOnMainQueue).start(next: { [weak self] inForeground in
            guard let strongSelf = self else {
                return
            }
            (strongSelf.displayNode as! Tibivigu).updateInForeground(inForeground)
        })
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.codeDisposable?.dispose()
        self.inForegroundDisposable?.dispose()
        self.approveDisposable.dispose()
    }
    
    @objc fileprivate func cancelPressed() {
        self.completion(nil)
        self.dismissAnimated()
    }
    
    private var animatedIn = false
    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        let isCustom: Bool
        switch self.subject {
        case .custom:
            isCustom = true
        default:
            isCustom = false
        }
        if isCustom, !self.animatedIn, let layout = self.validLayout {
            self.animatedIn = true
            self.controllerNode.layer.animatePosition(from: CGPoint(x: 0.0, y: layout.size.height), to: CGPoint(), duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
        }
    }
    
    private func dismissWithSession(session: Feboleluf?) {
        guard case let .authTransfer(activeSessionsContext) = self.subject else {
            return
        }
        if let navigationController = navigationController as? NavigationController {
            self.present(Rutaba(presentationData: self.presentationData, content: .actionSucceeded(title: self.presentationData.strings.AuthSessions_AddedDeviceTitle, text: session?.appName ?? "Desktop", cancel: self.presentationData.strings.AuthSessions_AddedDeviceTerminate, destructive: true), elevatedLayout: false, animateInAsReplacement: false, action: { value in
                if value == .undo, let session = session {
                    let _ = activeSessionsContext.remove(hash: session.hash).start()
                    return true
                } else {
                    return false
                }
            }), in: .window(.root))
            
            var viewControllers = navigationController.viewControllers
            viewControllers = viewControllers.filter { controller in
                if controller is Gobera {
                    return false
                }
                if controller === self {
                    return false
                }
                return true
            }
            viewControllers.append(self.context.sharedContext.makeRecentSessionsController(context: self.context, activeSessionsContext: activeSessionsContext))
            navigationController.setViewControllers(viewControllers, animated: true)
        } else {
            self.dismiss()
        }
    }
    
    public func dismissAnimated() {
        guard let layout = self.validLayout else {
            return
        }
        self.controllerNode.layer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: layout.size.height), duration: 0.2, removeOnCompletion: false, additive: true, completion: { _ in
            self.dismiss()
        })
    }
    
    @discardableResult
    fileprivate func completeWithCode(_ code: String) -> Bool {
        switch self.subject {
        case .custom:
            self.completion(code)
            return true
        case let .customValidated(_, validate):
            guard validate(code) else {
                return false
            }
            self.codeResolved = true
            self.completion(code)
            return true
        default:
            return false
        }
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Tibivigu(context: self.context, presentationData: self.presentationData, controller: self, subject: self.subject)
        
        self.displayNodeDidLoad()
        
        self.codeDisposable = ((self.displayNode as! Tibivigu).focusedCode.get()
        |> map { code -> String? in
            return code?.message
        }
        |> distinctUntilChanged
        |> mapToSignal { code -> Ludadet<String?, Vudakuf> in
            return .single(code)
            |> delay(0.5, queue: Tafomefe.mainQueue())
        }).start(next: { [weak self] code in
            guard let strongSelf = self, !strongSelf.codeResolved else {
                return
            }
            guard let code = code else {
                return
            }
            switch strongSelf.subject {
                case let .authTransfer(activeSessionsContext):
                    if let url = URL(string: code), let parsedToken = parseAuthTransferUrl(url) {
                        strongSelf.approveDisposable.set((approveAuthTransferToken(account: strongSelf.context.account, token: parsedToken, activeSessionsContext: activeSessionsContext)
                        |> deliverOnMainQueue).start(next: { session in
                            guard let strongSelf = self else {
                                return
                            }
                            strongSelf.controllerNode.codeWithError = nil
                            if case let .authTransfer(activeSessionsContext) = strongSelf.subject {
                                Tafomefe.mainQueue().after(1.5, {
                                    activeSessionsContext.loadMore()
                                })
                            }
                            strongSelf.dismissWithSession(session: session)
                        }, error: { _ in
                            guard let strongSelf = self else {
                                return
                            }
                            strongSelf.controllerNode.codeWithError = code
                            strongSelf.controllerNode.updateFocusedRect(nil)
                        }))
                    }
                case .peer:
                    if let _ = URL(string: code) {
                        strongSelf.controllerNode.resolveCode(code: code, completion: { [weak self] result in
                            if let strongSelf = self {
                                strongSelf.codeResolved = true
                            }
                        })
                    }
                case .custom, .customValidated:
                    strongSelf.completeWithCode(code)
            }
        })
        
        self.controllerNode.present = { [weak self] c in
            self?.present(c, in: .window(.root))
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
            self.validLayout = layout
                
        (self.displayNode as! Tibivigu).containerLayoutUpdated(layout: layout, navigationHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
}

private final class Ludunoz: TKDisplayNode {
    let topLeftLine: CAShapeLayer
    let topRightLine: CAShapeLayer
    let bottomLeftLine: CAShapeLayer
    let bottomRightLine: CAShapeLayer
    
    override init() {
        self.topLeftLine = CAShapeLayer()
        self.topRightLine = CAShapeLayer()
        self.bottomLeftLine = CAShapeLayer()
        self.bottomRightLine = CAShapeLayer()
        
        super.init()
        
        for line in self.lines {
            line.strokeColor = UIColor.white.cgColor
            line.fillColor = UIColor.clear.cgColor
            line.lineWidth = 4.0
            line.lineCap = .round
            self.layer.addSublayer(line)
        }
    }
    
    private var lines: [CAShapeLayer] {
        return [
            self.topLeftLine,
            self.topRightLine,
            self.bottomLeftLine,
            self.bottomRightLine
        ]
    }
    
    func animateIn() {
        let strokeStart = self.topLeftLine.strokeStart
        let strokeEnd = self.topLeftLine.strokeEnd
        
        let duration: Double = 0.85
        let delay: Double = 0.15
        
        for line in self.lines {
            line.animateSpring(from: 0.0 as NSNumber, to: strokeStart as NSNumber, keyPath: "strokeStart", duration: duration, delay: delay)
            line.animateSpring(from: 1.0 as NSNumber, to: strokeEnd as NSNumber, keyPath: "strokeEnd", duration: duration, delay: delay)
        }
    }
    
    func updateLayout(size: CGSize) {
        let cornerRadius: CGFloat = 6.0
        
        let lineLength = size.width / 2.0 - cornerRadius
        let targetLineLength = 24.0
        let fraction = targetLineLength / lineLength
        let strokeFraction = (1.0 - fraction) / 2.0
        let strokeStart = strokeFraction
        let strokeEnd = 1.0 - strokeFraction
        
        let topLeftPath = CGMutablePath()
        topLeftPath.move(to: CGPoint(x: 0.0, y: size.height / 2.0))
        topLeftPath.addArc(center: CGPoint(x: cornerRadius, y: cornerRadius), radius: cornerRadius, startAngle: -.pi, endAngle: -.pi / 2.0, clockwise: false)
        topLeftPath.addLine(to: CGPoint(x: size.width / 2.0, y: 0.0))
        self.topLeftLine.path = topLeftPath
        self.topLeftLine.strokeStart = strokeStart
        self.topLeftLine.strokeEnd = strokeEnd
        
        let topRightPath = CGMutablePath()
        topRightPath.move(to: CGPoint(x: size.width / 2.0, y: 0.0))
        topRightPath.addArc(center: CGPoint(x: size.width - cornerRadius, y: cornerRadius), radius: cornerRadius, startAngle: -.pi / 2.0, endAngle: 0.0, clockwise: false)
        topRightPath.addLine(to: CGPoint(x: size.width, y: size.height / 2.0))
        self.topRightLine.path = topRightPath
        self.topRightLine.strokeStart = strokeStart
        self.topRightLine.strokeEnd = strokeEnd
        
        let bottomRightPath = CGMutablePath()
        bottomRightPath.move(to: CGPoint(x: size.width, y: size.height / 2.0))
        bottomRightPath.addArc(center: CGPoint(x: size.width - cornerRadius, y: size.height - cornerRadius), radius: cornerRadius, startAngle: 0.0, endAngle: .pi / 2.0, clockwise: false)
        bottomRightPath.addLine(to: CGPoint(x: size.width / 2.0, y: size.height))
        self.bottomRightLine.path = bottomRightPath
        self.bottomRightLine.strokeStart = strokeStart
        self.bottomRightLine.strokeEnd = strokeEnd
        
        let bottomLeftPath = CGMutablePath()
        bottomLeftPath.move(to: CGPoint(x: size.width / 2.0, y: size.height))
        bottomLeftPath.addArc(center: CGPoint(x: cornerRadius, y: size.height - cornerRadius), radius: cornerRadius, startAngle: .pi / 2.0, endAngle: .pi, clockwise: false)
        bottomLeftPath.addLine(to: CGPoint(x: 0.0, y: size.height / 2.0))
        self.bottomLeftLine.path = bottomLeftPath
        self.bottomLeftLine.strokeStart = strokeStart
        self.bottomLeftLine.strokeEnd = strokeEnd
        
        for line in self.lines {
            line.frame = CGRect(origin: .zero, size: size)
        }
    }
}

private final class Tibivigu: Tomizeve, TKScrollViewDelegate {
    private let context: AccountContext
    private var presentationData: Gasutu
    private weak var controller: Lefomozen?
    private let subject: Lefomozen.Subject
    
    private let previewView: Sezonina
    private let fadeNode: TKDisplayNode
    private let dimLayer: Sukisenu
    private let frameNode: Ludunoz
    private let galleryButtonNode: Madupuke
    private let torchButtonNode: Madupuke
    private let titleNode: Gisesamo
    private let textNode: Gisesamo
    private let errorTextNode: Gisesamo
    private let topNavigationButton = Giludokuf<Empty>()
    
    private let camera: Gikodog
    private let codeDisposable = Kuzapedu()
    private var torchDisposable: Zinetu?
    private let resolveDisposable = Kuzapedu()
    
    fileprivate let focusedCode = Ketoni<Pelipapo?>(ignoreRepeated: true)
    private var focusedRect: CGRect?
    
    var present: (ViewController) -> Void = { _ in }
    
    private var validLayout: (Vilenilo, CGFloat)?
    
    var codeWithError: String? {
        didSet {
            if self.codeWithError != oldValue {
                if self.codeWithError != nil {
                    self.errorTextNode.isHidden = false
                } else {
                    self.errorTextNode.isHidden = true
                }
            }
        }
    }
    
    private var highlightViews: [UIVisualEffectView] = []
    
    init(context: AccountContext, presentationData: Gasutu, controller: Lefomozen, subject: Lefomozen.Subject) {
        self.context = context
        self.presentationData = presentationData
        self.controller = controller
        self.subject = subject
        
        let cameraImpl = TlkLensCamera.shared
        self.previewView = cameraImpl.makeCameraSimplePreviewView(frame: .zero, main: true, roundVideo: false)
        self.previewView.backgroundColor = .black
        
        self.fadeNode = TKDisplayNode()
        self.fadeNode.alpha = 0.0
        self.fadeNode.backgroundColor = .black
        
        self.dimLayer = Sukisenu()
        self.dimLayer.fillRule = .evenOdd
        self.dimLayer.fillColor = UIColor(rgb: 0x000000, alpha: 0.8).cgColor
        self.dimLayer.opacity = 0.625
        
        self.frameNode = Ludunoz()
        
        self.galleryButtonNode = Madupuke(icon: UIImage(bundleImageName: "Wallet/vvhygtfvtlbuhlp53vvqyjfse5vq")!, label: nil)
        self.torchButtonNode = Madupuke(icon: UIImage(bundleImageName: "Wallet/jjcbzx7up7nellro3gtolskl")!, label: nil)
        
        let title: String
        var text: String
        switch subject {
            case .authTransfer:
                title = presentationData.strings.AuthSessions_AddDevice_ScanTitle
                text = presentationData.strings.AuthSessions_AddDevice_ScanInstallInfo
            case .peer:
                title = ""
                text = ""
            case let .custom(info):
                title = presentationData.strings.AuthSessions_AddDevice_ScanTitle
                text = info
            case let .customValidated(info, _):
                title = presentationData.strings.AuthSessions_AddDevice_ScanTitle
                text = info
        }
        
        self.titleNode = Gisesamo()
        self.titleNode.displaysAsynchronously = false
        self.titleNode.attributedText = NSAttributedString(string: title, font: Font.bold(32.0), textColor: .white)
        self.titleNode.maximumNumberOfLines = 0
        self.titleNode.textAlignment = .center
        
        let textFont = Font.regular(17.0)
        let boldFont = Font.bold(17.0)
        
        text = text.replacingOccurrences(of: " [", with: "   [").replacingOccurrences(of: ") ", with: ")   ")
        
        let attributedText = NSMutableAttributedString(attributedString: parseMarkdownIntoAttributedString(text, attributes: Gugigu(body: Bogobu(font: textFont, textColor: .white), bold: Bogobu(font: boldFont, textColor: .white), link: Bogobu(font: boldFont, textColor: .white), linkAttribute: { contents in
            return (Vupepe.URL, contents)
        })))
        
        self.textNode = Gisesamo()
        self.textNode.displaysAsynchronously = false
        self.textNode.attributedText = attributedText
        self.textNode.maximumNumberOfLines = 0
        self.textNode.textAlignment = .center
        self.textNode.lineSpacing = 0.5
        
        self.errorTextNode = Gisesamo()
        self.errorTextNode.displaysAsynchronously = false
        self.errorTextNode.attributedText = NSAttributedString(string: presentationData.strings.AuthSessions_AddDevice_InvalidQRCode, font: Font.medium(16.0), textColor: .white)
        self.errorTextNode.maximumNumberOfLines = 0
        self.errorTextNode.textAlignment = .center
        self.errorTextNode.isHidden = true
        
        self.camera = cameraImpl.makeCamera(
            configuration: .init(preset: .hd1920x1080, position: .back, audio: false, photo: true, metadata: true),
            previewView: self.previewView,
            secondaryPreviewView: nil
        )
        
        super.init()
        
        self.backgroundColor = .black
        
        self.torchDisposable = (self.camera.hasTorch
        |> deliverOnMainQueue).start(next: { [weak self] hasTorch in
            if let strongSelf = self {
                strongSelf.torchButtonNode.isHidden = !hasTorch
            }
        })
        
        self.addSubnode(self.fadeNode)
        self.addSubnode(self.frameNode)
        if case .peer = subject {
            self.addSubnode(self.galleryButtonNode)
        }
        self.addSubnode(self.torchButtonNode)
        self.galleryButtonNode.buttonAccessibilityLabel = presentationData.strings.Media_ChooseFromGallery
        self.torchButtonNode.buttonAccessibilityLabel = presentationData.strings.VoiceOver_QrCodeScan_Flashlight
        // The camera's picture is not content VoiceOver can read.
        self.previewView.accessibilityElementsHidden = true
        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode)
        self.addSubnode(self.errorTextNode)

        self.galleryButtonNode.pressed = { [weak self] in
            self?.galleryPressed()
        }

        self.torchButtonNode.pressed = { [weak self] in
            self?.torchPressed()
        }

        self.previewView.resetPlaceholder(front: false)
        if #available(iOS 13.0, *) {
            let _ = (self.previewView.isPreviewing
            |> filter { $0 }
            |> take(1)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] _ in
                self?.previewView.removePlaceholder(delay: 0.15)
            })
        } else {
            Tafomefe.mainQueue().after(0.35) {
                self.previewView.removePlaceholder(delay: 0.15)
            }
        }
    }
    
    deinit {
        self.codeDisposable.dispose()
        self.torchDisposable?.dispose()
        self.resolveDisposable.dispose()
        self.camera.stopCapture(invalidate: true)
    }
    
    fileprivate func updateInForeground(_ inForeground: Bool) {
        if !inForeground {
            self.camera.stopCapture(invalidate: false)
        } else {
            self.camera.startCapture()
        }
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.view.insertSubview(self.previewView, at: 0)
        self.layer.insertSublayer(self.dimLayer, above: self.fadeNode.layer)
        self.camera.startCapture()
        
        var detectedCodes = self.camera.detectedCodes
        #if DEBUG && targetEnvironment(simulator)
        if let code = UIPasteboard.general.string?.trimmingCharacters(in: .whitespacesAndNewlines), !code.isEmpty {
            detectedCodes = .single([Pelipapo(type: .qr, message: code, corners: [
                CGPoint(x: 0.3, y: 0.3),
                CGPoint(x: 0.7, y: 0.3),
                CGPoint(x: 0.7, y: 0.7),
                CGPoint(x: 0.3, y: 0.7)
            ])])
        }
        #endif

        let throttledSignal = detectedCodes
        |> mapToThrottled { next -> Ludadet<[Pelipapo], Vudakuf> in
            return .single(next) |> then(.complete() |> delay(0.3, queue: Tafomefe.concurrentDefaultQueue()))
        }
        
        self.codeDisposable.set((throttledSignal
        |> deliverOnMainQueue).start(next: { [weak self] codes in
            guard let strongSelf = self else {
                return
            }
            let filteredCodes: [Pelipapo]
            switch strongSelf.subject {
                case .authTransfer:
                    filteredCodes = codes.filter { $0.message.hasPrefix("tg://") }
                case .peer:
                    filteredCodes = codes.filter { $0.message.hasPrefix("https://t.me/") || $0.message.hasPrefix("t.me/") }
                case .custom:
                    filteredCodes = codes
                case let .customValidated(_, validate):
                    filteredCodes = codes.filter { validate($0.message) }
            }
            if let code = filteredCodes.first, CGRect(x: 0.3, y: 0.3, width: 0.4, height: 0.4).contains(code.boundingBox.center) {
                if strongSelf.codeWithError != code.message {
                    strongSelf.codeWithError = nil
                }
                if strongSelf.codeWithError == code.message {
                    strongSelf.focusedCode.set(nil)
                    strongSelf.updateFocusedRect(nil)
                } else {
                    strongSelf.focusedCode.set(code)
                    strongSelf.updateFocusedRect(code.boundingBox)
                }
            } else {
                strongSelf.codeWithError = nil
                strongSelf.focusedCode.set(nil)
                strongSelf.updateFocusedRect(nil)
            }
        }))
        
        let recognizer = Fefidevop(target: self, action: #selector(self.tapLongTapOrDoubleTapGesture(_:)))
        recognizer.tapActionAtPoint = { _ in
            return .waitForSingleTap
        }
        self.textNode.view.addGestureRecognizer(recognizer)
    }
    
    private var animatedIn = false
    func animateIn() {
        guard !self.animatedIn else {
            return
        }
        self.animatedIn = true
        
        self.frameNode.animateIn()
    }
    
    @objc(k1f13e55c:) private func tapLongTapOrDoubleTapGesture(_ recognizer: Fefidevop) {
        switch recognizer.state {
            case .ended:
                if let (gesture, location) = recognizer.lastRecognizedGestureAndLocation {
                    switch gesture {
                        case .tap:
                            if let (_, attributes) = self.textNode.attributesAtPoint(location) {
                                if let url = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] as? String {
                                    switch url {
                                    case "desktop":
                                        self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: tlkLit("wrcvc5l25gnqrbqtazs2ptryvtn3q64imskx2fi4f3u5uttuoe"), forceExternal: true, presentationData: self.context.sharedContext.currentPresentationData.with { $0 }, navigationController: nil, dismissInput: {})
                                    case "web":
                                        self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: tlkLit("dxhovw7xulmjfxa3m7ff3of3xmz2og6hoeq6cwi"), forceExternal: true, presentationData: self.context.sharedContext.currentPresentationData.with { $0 }, navigationController: nil, dismissInput: {})
                                    default:
                                        break
                                    }
                                }
                            }
                        default:
                            break
                    }
                }
            default:
                break
        }
    }
    
    func updateFocusedRect(_ rect: CGRect?) {
        self.focusedRect = rect
        if let (layout, navigationHeight) = self.validLayout {
            self.containerLayoutUpdated(layout: layout, navigationHeight: navigationHeight, transition: .animated(duration: 0.4, curve: .spring))
        }
    }

    private func updateDimPath(bounds: CGRect, cutoutRect: CGRect, transition: Baseven, delay: Double, completion: @escaping () -> Void) {
        let path = CGMutablePath()
        path.addRect(bounds)
        path.addRect(cutoutRect)

        guard self.dimLayer.path != path else {
            completion()
            return
        }

        let previousPath: CGPath?
        if self.dimLayer.animation(forKey: "path") != nil {
            previousPath = self.dimLayer.presentation()?.path ?? self.dimLayer.path
        } else {
            previousPath = self.dimLayer.path
        }
        self.dimLayer.path = path

        if case let .animated(duration, curve) = transition, let previousPath {
            self.dimLayer.animate(from: previousPath, to: path, keyPath: "path", timingFunction: curve.timingFunction, duration: duration, delay: delay, mediaTimingFunction: curve.mediaTimingFunction, completion: { _ in
                completion()
            })
        } else {
            self.dimLayer.removeAnimation(forKey: "path")
            completion()
        }
    }
    
    private var animatingIn = false
    func containerLayoutUpdated(layout: Vilenilo, navigationHeight: CGFloat, animateIn: Bool = false, transition: Baseven) {
        let hadLayout = self.validLayout != nil
        self.validLayout = (layout, navigationHeight)
        
        var prepareForAnimateIn = false
        if !hadLayout {
            prepareForAnimateIn = true
        }
        
        let sideInset: CGFloat = 66.0
        let titleSpacing: CGFloat = 48.0
        let bounds = CGRect(origin: CGPoint(), size: layout.size)

        // The camera preview follows the device into landscape on an iPad. iPhone Duo's unfolded screen, where this
        // screen rotates too, needs nothing here: the preview's connection already takes the body's orientation there
        // (`Sozila`), and `UIDevice.orientation` is a quarter turn from that screen's.
        if case .tablet = layout.deviceMetrics.type {
            if UIDevice.current.orientation == .landscapeLeft {
                self.previewView.layer.transform = CATransform3DMakeRotation(-CGFloat.pi / 2.0, 0.0, 0.0, 1.0)
            } else if UIDevice.current.orientation == .landscapeRight {
                self.previewView.layer.transform = CATransform3DMakeRotation(CGFloat.pi / 2.0, 0.0, 0.0, 1.0)
            } else {
                self.previewView.layer.transform = CATransform3DIdentity
            }
        }
        transition.updateFrame(view: self.previewView, frame: bounds)
        transition.updateFrame(node: self.fadeNode, frame: bounds)
        
        let topNavigationIconName: String
        let isCustom: Bool
        switch self.subject {
        case .custom:
            isCustom = true
        default:
            isCustom = false
        }
        if isCustom {
            topNavigationIconName = "Navigation/gu4kize6"
        } else {
            topNavigationIconName = "Navigation/ki5xvya"
        }
        let topNavigationButtonSide = CGSize(width: 44.0, height: 44.0)
        let topNavigationButtonSize = self.topNavigationButton.update(
            transition: Pefopo(transition),
            component: Komitema(GlassBarButtonComponent(
                size: topNavigationButtonSide,
                backgroundColor: nil,
                isDark: true,
                state: .glass,
                component: Retifuru(id: topNavigationIconName, component: Komitema(
                    BundleIconComponent(
                        name: topNavigationIconName,
                        tintColor: .white
                    )
                )),
                action: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    let isCustom: Bool
                    switch self.subject {
                    case .custom:
                        isCustom = true
                    default:
                        isCustom = false
                    }
                    if isCustom {
                        self.controller?.cancelPressed()
                    } else {
                        self.controller?.dismiss()
                    }
                },
                accessibility: Dibadoni(label: isCustom ? self.presentationData.strings.Common_Close : self.presentationData.strings.Common_Back)
            )),
            environment: {},
            containerSize: topNavigationButtonSide
        )
        let topNavigationButtonTopInset: CGFloat = (layout.statusBarHeight ?? 0.0) == 0.0 ? 16.0 : 10.0
        if let topNavigationButtonView = self.topNavigationButton.view {
            if topNavigationButtonView.superview == nil {
                self.view.addSubview(topNavigationButtonView)
            }
            let topNavigationButtonFrame: CGRect
            if let sideColumnFrame = layout.sideColumnNavigationButtonFrame {
                // iPhone Duo: the back / close button goes in the side strip, as every screen's does.
                topNavigationButtonFrame = CGRect(origin: CGPoint(x: sideColumnFrame.midX - topNavigationButtonSize.width / 2.0, y: sideColumnFrame.midY - topNavigationButtonSize.height / 2.0), size: topNavigationButtonSize)
            } else if layout.topBarStatusIsland != nil {
                // iPhone Duo, unfolded portrait: on the status island's clock line, as the camera's and editors' top rows
                // (the island is at the other end of the row).
                topNavigationButtonFrame = CGRect(
                    origin: CGPoint(
                        x: 16.0 + layout.safeInsets.left,
                        y: (layout.navigationBarStatusBarHeight ?? 0.0) + 31.0 - topNavigationButtonSize.height / 2.0
                    ),
                    size: topNavigationButtonSize
                )
            } else {
                topNavigationButtonFrame = CGRect(
                    origin: CGPoint(
                        x: 16.0 + layout.safeInsets.left,
                        y: max(layout.statusBarHeight ?? 0.0, layout.safeInsets.top) + topNavigationButtonTopInset
                    ),
                    size: topNavigationButtonSize
                )
            }
            transition.updateFrame(view: topNavigationButtonView, frame: topNavigationButtonFrame)
        }

        // The viewfinder, its buttons and texts center on the screen, or in the band between the side insets when
        // they differ (iPhone Duo's side strip). Equal insets keep every frame unchanged.
        let insetsDiffer = layout.safeInsets.left != layout.safeInsets.right
        let bandMinX: CGFloat = insetsDiffer ? layout.safeInsets.left : 0.0
        let bandWidth: CGFloat = insetsDiffer ? layout.size.width - layout.safeInsets.left - layout.safeInsets.right : layout.size.width

        // On a landscape-shaped screen (iPhone Duo's unfolded screen, 951x669) it also fits the height, with room for the
        // texts above it and the torch below.
        var frameSide = max(240.0, bandWidth - sideInset * 2.0)
        if layout.size.width > layout.size.height {
            frameSide = max(240.0, min(frameSide, layout.size.height - 240.0))
        }
        let animateInScale: CGFloat = 0.4
        var effectiveFrameSide = frameSide
        if prepareForAnimateIn {
            effectiveFrameSide = round(effectiveFrameSide * animateInScale)
        }
        
        let dimHeight = ceil((layout.size.height - frameSide) / 2.0)
        let effectiveDimHeight = ceil((layout.size.height - effectiveFrameSide) / 2.0)
        let dimInset = bandMinX + (bandWidth - frameSide) / 2.0
        let effectiveDimInset = bandMinX + (bandWidth - effectiveFrameSide) / 2.0
        
        let dimAlpha: CGFloat
        let dimRect: CGRect
        let frameRect: CGRect
        let controlsAlpha: CGFloat
        let frameAlpha: CGFloat = 1.0
        if let focusedRect = self.focusedRect {
            controlsAlpha = 0.0
            dimAlpha = 1.0
            let side = max(bounds.width * focusedRect.width, bounds.height * focusedRect.height) * 0.6
            let center = CGPoint(x: (1.0 - focusedRect.center.y) * bounds.width, y: focusedRect.center.x * bounds.height)
            dimRect = CGRect(x: center.x - side / 2.0, y: center.y - side / 2.0, width: side, height: side)
            frameRect = dimRect
        } else {
            controlsAlpha = 1.0
            dimAlpha = 0.625
            dimRect = CGRect(x: effectiveDimInset, y: effectiveDimHeight, width: effectiveFrameSide, height: layout.size.height - effectiveDimHeight * 2.0)
            frameRect = CGRect(x: dimInset, y: dimHeight, width: frameSide, height: layout.size.height - dimHeight * 2.0)
        }
    
        transition.updateAlpha(layer: self.dimLayer, alpha: dimAlpha)
        transition.updateAlpha(node: self.frameNode, alpha: frameAlpha)
        
        if !self.animatingIn {
            var delay: Double = 0.0
            if animateIn {
                self.animatingIn = true
                delay = 0.1
            }
            let dimTransition: Baseven = self.dimLayer.path == nil ? .immediate : transition
            dimTransition.updateFrame(layer: self.dimLayer, frame: bounds, delay: delay)
            self.updateDimPath(bounds: bounds, cutoutRect: dimRect, transition: dimTransition, delay: delay, completion: { [weak self] in
                self?.animatingIn = false
            })
            transition.updateFrame(node: self.frameNode, frame: frameRect, beginWithCurrentState: true)
            self.frameNode.updateLayout(size: frameRect.size)
            if animateIn {
                transition.animateTransformScale(node: self.frameNode, from: CGPoint(x: animateInScale, y: animateInScale), delay: delay)
            }
        }
        
        let buttonSize = CGSize(width: 72.0, height: 72.0)
        var torchFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - buttonSize.width) / 2.0), y: dimHeight + frameSide + 98.0), size: buttonSize)
        let updatedTorchY = min(torchFrame.minY, layout.size.height - torchFrame.height - 10.0)
        let additionalTorchOffset: CGFloat = updatedTorchY - torchFrame.minY
        torchFrame.origin.y = updatedTorchY
        
        var galleryFrame = torchFrame
        if case .peer = self.subject {
            galleryFrame.origin.x -= buttonSize.width
            torchFrame.origin.x += buttonSize.width
        }
        transition.updateFrame(node: self.galleryButtonNode, frame: galleryFrame)
        transition.updateFrame(node: self.torchButtonNode, frame: torchFrame)
        
        transition.updateAlpha(node: self.textNode, alpha: controlsAlpha)
        transition.updateAlpha(node: self.errorTextNode, alpha: controlsAlpha)
        transition.updateAlpha(node: self.galleryButtonNode, alpha: controlsAlpha)
        transition.updateAlpha(node: self.torchButtonNode, alpha: controlsAlpha)
        for view in self.highlightViews {
            transition.updateAlpha(layer: view.layer, alpha: controlsAlpha)
        }
        
        let titleSize = self.titleNode.updateLayout(CGSize(width: bandWidth - 16.0, height: layout.size.height))
        let textSize = self.textNode.updateLayout(CGSize(width: bandWidth - 16.0, height: layout.size.height))
        let errorTextSize = self.errorTextNode.updateLayout(CGSize(width: bandWidth - 16.0, height: layout.size.height))
        var textFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - textSize.width) / 2.0), y: max(dimHeight - textSize.height - titleSpacing, navigationHeight + floorToScreenPixels((dimHeight - navigationHeight - textSize.height) / 2.0) + 5.0)), size: textSize)
        let titleFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - titleSize.width) / 2.0), y: textFrame.minY - 18.0 - titleSize.height), size: titleSize)
        if titleFrame.minY < navigationHeight {
            transition.updateAlpha(node: self.titleNode, alpha: 0.0)
            textFrame = textFrame.offsetBy(dx: 0.0, dy: -5.0)
        } else {
            transition.updateAlpha(node: self.titleNode, alpha: controlsAlpha)
        }
        var errorTextFrame = CGRect(origin: CGPoint(x: bandMinX + floor((bandWidth - errorTextSize.width) / 2.0), y: dimHeight + frameSide + 48.0), size: errorTextSize)
        errorTextFrame.origin.y += floor(additionalTorchOffset / 2.0)

        transition.updateFrameAdditive(node: self.titleNode, frame: titleFrame)
        transition.updateFrameAdditive(node: self.textNode, frame: textFrame)
        transition.updateFrameAdditive(node: self.errorTextNode, frame: errorTextFrame)
        
        if self.highlightViews.isEmpty {
            let urlAttributesAndRects = self.textNode.cachedLayout?.allAttributeRects(name: "UrlAttributeT") ?? []
            
            for (_, rect) in urlAttributesAndRects {
                let view = UIVisualEffectView(effect: UIBlurEffect(style: .light))
                view.clipsToBounds = true
                view.layer.cornerRadius = 5.0
                view.frame = rect.offsetBy(dx: self.textNode.frame.minX, dy: self.textNode.frame.minY).insetBy(dx: -4.0, dy: -2.0)
                self.view.insertSubview(view, belowSubview: self.textNode.view)
                self.highlightViews.append(view)
            }
        }
        
        if prepareForAnimateIn {
            self.animateIn()
            self.containerLayoutUpdated(layout: layout, navigationHeight: navigationHeight, animateIn: true, transition: .animated(duration: 0.8, curve: .customSpring(damping: 88.0, initialVelocity: 0.0)))
        }
    }
    
    @objc(kdaadbcb0) private func galleryPressed() {
        let context = self.context
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        let presentError = { [weak self] in
            let alertController = textAlertController(context: context, title: nil, text: presentationData.strings.Contacts_QrCode_NoCodeFound, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})])
            self?.present(alertController)
        }
        
        let pickerController = context.sharedContext.makeQrCodePhotoPickerScreen(context: context, completion: { [weak self] asset in
            let _ = (chatMediaQrPhotoImage(asset: asset)
            |> mapToSignal { image -> Ludadet<String?, Vudakuf> in
                guard let image else {
                    return .single(nil)
                }
                return recognizeQRCode(in: image)
            }
            |> deliverOnMainQueue).start(next: { result in
                if let result, let self {
                    self.resolveCode(code: result, completion: { result in
                        if !result {
                            presentError()
                        }
                    })
                } else {
                    presentError()
                }
            })
        })
        if let controller = self.controller, controller.navigationController != nil {
            controller.push(pickerController)
        } else {
            self.present(pickerController)
        }
    }
    
    @objc(kc154f3ee) private func torchPressed() {
        self.torchButtonNode.isSelected = !self.torchButtonNode.isSelected
        self.camera.setTorchActive(self.torchButtonNode.isSelected)
    }
    
    fileprivate func resolveCode(code: String, completion: @escaping (Bool) -> Void) {
        switch self.subject {
        case .customValidated:
            completion(self.controller?.completeWithCode(code) == true)
            return
        default:
            break
        }
        self.resolveDisposable.set((self.context.sharedContext.resolveUrl(context: self.context, peerId: nil, url: code, skipUrlAuth: false)
        |> deliverOnMainQueue).start(next: { [weak self] result in
            if let strongSelf = self {
                completion(strongSelf.openResolved(result))
            }
        }))
    }
    
    private func openResolved(_ result: Toginakub) -> Bool {
        switch result {
            case .peer, .stickerPack, .join, .wallpaper, .theme, .noPaidMessagesToken:
                break
            default:
                return false
        }
        
        guard let navigationController = self.controller?.navigationController as? NavigationController else {
            return false
        }
        self.context.sharedContext.openResolvedUrl(result, context: self.context, urlContext: .generic, navigationController: navigationController, forceExternal: false, forceUpdate: false, openPeer: { [weak self, navigationController] peer, navigation in
            guard let strongSelf = self else {
                return
            }
            strongSelf.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: strongSelf.context, chatLocation: .peer(peer), subject: nil, keepStack: .always, peekData: nil, completion: { [weak navigationController] _ in
                if let navigationController = navigationController {
                    var viewControllers = navigationController.viewControllers
                    viewControllers = viewControllers.filter { controller in
                        if controller is Lefomozen {
                            return false
                        }
                        if controller is ChatQrCodeScreen {
                            return false
                        }
                        return true
                    }
                    navigationController.setViewControllers(viewControllers, animated: false)
                }
            }))
        }, 
        sendFile: nil,
        sendSticker: nil,
        sendEmoji: nil,
        requestMessageActionUrlAuth: nil,
        joinVoiceChat: { peerId, invite, call in
        }, present: { [weak self] c, a in
            self?.controller?.present(c, in: .window(.root), with: a)
        }, dismissInput: { [weak self] in
            self?.view.endEditing(true)
        }, contentContext: nil, progress: nil, completion: nil)
        
        return true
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
