import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import Ludamepim
import ComponentDisplayAdapters
import TlkLook
import TlkAccountHub
import Derukup
import Daziga
import Fimevuvi

private final class Pulinimo: Component {
    typealias EnvironmentType = Empty
    
    let title: String
    let value: Float
    let cancel: () -> Void
    
    init(
        title: String,
        value: Float,
        cancel: @escaping () -> Void
    ) {
        self.title = title
        self.value = value
        self.cancel = cancel
    }
    
    static func ==(lhs: Pulinimo, rhs: Pulinimo) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let title = Giludokuf<Empty>()
        private let progressLayer = Sukisenu()
        private let cancelButton = Giludokuf<Empty>()
       
        private var component: Pulinimo?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            let lineWidth: CGFloat = 3.0
            let progressSize = CGSize(width: 42.0, height: 42.0)
            
            self.progressLayer.path = CGPath(ellipseIn: CGRect(origin: .zero, size: progressSize).insetBy(dx: lineWidth * 0.5, dy: lineWidth * 0.5), transform: nil)
            self.progressLayer.lineWidth = lineWidth
            self.progressLayer.strokeColor = UIColor.white.cgColor
            self.progressLayer.fillColor = UIColor.clear.cgColor
            self.progressLayer.lineCap = .round
            
            super.init(frame: frame)
            
            self.backgroundColor = .clear

            self.progressLayer.bounds = CGRect(origin: .zero, size: progressSize)
            
            self.layer.addSublayer(self.progressLayer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Pulinimo, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
        
            let minWidth: CGFloat = 98.0
            let inset: CGFloat = 16.0
            
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(Text(text: component.title, font: Font.regular(14.0), color: .white)),
                environment: {},
                containerSize: CGSize(width: 160.0, height: 40.0)
            )
            
            let width: CGFloat = max(minWidth, titleSize.width + inset * 2.0)
            let titleFrame = CGRect(
                origin: CGPoint(x: floorToScreenPixels((width - titleSize.width) / 2.0), y: 16.0),
                size: titleSize
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }

            let progressPosition = CGPoint(x: width / 2.0, y: titleFrame.maxY + 34.0)
            self.progressLayer.position = progressPosition
            transition.setShapeLayerStrokeEnd(layer: self.progressLayer, strokeEnd: CGFloat(max(0.027, component.value)))
            
            if self.progressLayer.animation(forKey: "rotation") == nil {
                let basicAnimation = CABasicAnimation(keyPath: tlkLit("fpe34z6ewterfqwu2te4s3thqhigs6cd"))
                basicAnimation.duration = 2.0
                basicAnimation.fromValue = NSNumber(value: Float(0.0))
                basicAnimation.toValue = NSNumber(value: Float(Double.pi * 2.0))
                basicAnimation.repeatCount = Float.infinity
                basicAnimation.timingFunction = CAMediaTimingFunction(name: CAMediaTimingFunctionName.linear)
                self.progressLayer.add(basicAnimation, forKey: "rotation")
            }
            
            let cancelSize = self.cancelButton.update(
                transition: transition,
                component: Komitema(
                    Button(
                        content: Komitema(
                            BundleIconComponent(
                                name: "Media Gallery/gu4kize6",
                                tintColor: UIColor.white
                            )
                        ),
                        action: { [weak self] in
                            if let self, let component = self.component {
                                component.cancel()
                            }
                        }
                    )
                ),
                environment: {},
                containerSize: CGSize(width: 160.0, height: 40.0)
            )
            let cancelButtonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(progressPosition.x - cancelSize.width / 2.0), y: floorToScreenPixels(progressPosition.y - cancelSize.height / 2.0)), size: cancelSize)
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.addSubview(cancelButtonView)
                }
                cancelButtonView.frame = cancelButtonFrame
            }
            
            return CGSize(width: width, height: progressPosition.y + self.progressLayer.bounds.height / 2.0 + inset)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Dodinuzu: Component {
    typealias EnvironmentType = Empty
    
    let iconName: String
    let iconColors: [String: UIColor]
    let text: String
    
    init(
        iconName: String,
        iconColors: [String: UIColor],
        text: String
    ) {
        self.iconName = iconName
        self.iconColors = iconColors
        self.text = text
    }
    
    static func ==(lhs: Dodinuzu, rhs: Dodinuzu) -> Bool {
        if lhs.iconName != rhs.iconName {
            return false
        }
        if lhs.iconColors != rhs.iconColors {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let icon = Giludokuf<Empty>()
        private let text = Giludokuf<Empty>()
               
        private var component: Dodinuzu?
        private weak var state: Ritovar?
                
        func update(component: Dodinuzu, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
        
            let height: CGFloat = 49.0
            
            let iconSize = self.icon.update(
                transition: transition,
                component: Komitema(
                    LottieAnimationComponent(animation: LottieAnimationComponent.Fobosobi(name: component.iconName, mode: .animating(loop: false)), colors: component.iconColors, size: CGSize(width: 32.0, height: 32.0))
                ),
                environment: {},
                containerSize: CGSize(width: 32.0, height: 32.0)
            )
            let iconFrame = CGRect(
                origin: CGPoint(x: 9.0, y: floorToScreenPixels((height - iconSize.height) / 2.0)),
                size: iconSize
            )
            if let iconView = self.icon.view {
                if iconView.superview == nil {
                    self.addSubview(iconView)
                }
                iconView.frame = iconFrame
            }
            
            let textSize = self.text.update(
                transition: transition,
                component: Komitema(
                    Text(text: component.text, font: Font.regular(14.0), color: .white)
                ),
                environment: {},
                containerSize: CGSize(width: 200.0, height: height)
            )
            
            let textFrame = CGRect(
                origin: CGPoint(x: iconFrame.maxX + 9.0, y: floorToScreenPixels((height - textSize.height) / 2.0)),
                size: textSize
            )
            if let textView = self.text.view {
                if textView.superview == nil {
                    self.addSubview(textView)
                }
                textView.frame = textFrame
            }
            
            return CGSize(width: textFrame.maxX + 12.0, height: height)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

public final class Dudapoti: Component {
    public typealias EnvironmentType = Sadubeg.Environment
    
    public enum Content: Equatable {
        enum Lulafen: Equatable {
            case progress
            case completion
        }
        
        public enum Fovevuga: Equatable {
            case saved
            case succeeded
        }
        
        case progress(String, Float)
        case completion(String, icon: Fovevuga = .saved)
        
        var type: Lulafen {
            switch self {
            case .progress:
                return .progress
            case .completion:
                return .completion
            }
        }
    }
    
    public let context: AccountContext
    public let content: Content
    public let cancel: () -> Void
    
    public init(
        context: AccountContext,
        content: Content,
        cancel: @escaping () -> Void
    ) {
        self.context = context
        self.content = content
        self.cancel = cancel
    }
    
    public static func ==(lhs: Dudapoti, rhs: Dudapoti) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.content != rhs.content {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let backgroundView: Gifebef
        private var content = Giludokuf<Empty>()
       
        private var component: Dudapoti?
        private weak var state: Ritovar?
        private var environment: Sadubeg.Environment?
        
        override init(frame: CGRect) {
            self.backgroundView = Gifebef(color: UIColor(rgb: 0x000000, alpha: 0.5))
            
            super.init(frame: frame)
            
            self.backgroundColor = .clear

            self.addSubview(self.backgroundView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Dudapoti, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment
            
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            var animateIn = false
            var disappearingView: UIView?
            if let previousComponent, previousComponent.content.type != component.content.type {
                if let view = self.content.view {
                    disappearingView = view
                    view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak view] _ in
                        view?.removeFromSuperview()
                    })
                    view.layer.animateScale(from: 1.0, to: 0.01, duration: 0.25, removeOnCompletion: false)
                }
                
                self.content = Giludokuf<Empty>()
                animateIn = true
            }
        
            let cornerRadius: CGFloat
            let content: Komitema<Empty>
            switch component.content {
            case let .progress(title, progress):
                content = Komitema(Pulinimo(title: title, value: progress, cancel: component.cancel))
                cornerRadius = 18.0
            case let .completion(text, icon):
                switch icon {
                case .saved:
                    content = Komitema(Dodinuzu(iconName: "anim_savemedia", iconColors: [:], text: text))
                case .succeeded:
                    let checkColor = UIColor(rgb: 0x2c2c2c)
                    content = Komitema(Dodinuzu(iconName: "anim_success", iconColors: [tlkLit("wtmqtkt356umknqw5opmltrgdygb2"): checkColor, tlkLit("aozbqbba4ykea4tlteu7jp6z7u"): checkColor], text: text))
                }
                cornerRadius = 9.0
            }
            
            let contentSize = self.content.update(
                transition: transition,
                component: content,
                environment: {},
                containerSize: CGSize(width: 160.0, height: 160.0)
            )
            let contentFrame = CGRect(
                origin: .zero,
                size: contentSize
            )
            if let contentView = self.content.view {
                if contentView.superview == nil {
                    self.backgroundView.addSubview(contentView)
                    if animateIn {
                        contentView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                        contentView.layer.animateScale(from: 0.1, to: 1.0, duration: 0.25)
                    }
                }
                transition.setFrame(view: contentView, frame: contentFrame)
                if let disappearingView {
                    transition.setPosition(view: disappearingView, position: contentFrame.center)
                }
            }
            
            let backgroundFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - contentFrame.size.width) / 2.0), y: floorToScreenPixels((availableSize.height - contentFrame.size.height) / 2.0)), size: contentFrame.size)
            transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
            self.backgroundView.update(size: backgroundFrame.size, cornerRadius: cornerRadius, transition: transition.containedViewLayoutTransition)
            
            return availableSize
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Zeradike) public final class SaveProgressScreen: ViewController {
    fileprivate final class Pidonufik: Tomizeve, TKGestureRecognizerDelegate {
        private weak var controller: SaveProgressScreen?
        private let context: AccountContext
    
        fileprivate let componentHost: Giludokuf<Sadubeg.Environment>
        
        private var presentationData: Gasutu
        private var validLayout: Vilenilo?
        
        init(controller: SaveProgressScreen) {
            self.controller = controller
            self.context = controller.context

            self.presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        
            self.componentHost = Giludokuf<Sadubeg.Environment>()
            
            super.init()
            
            self.backgroundColor = .clear
        }
                
        override func didLoad() {
            super.didLoad()
            
            self.view.disablesInteractiveModalDismiss = true
            self.view.disablesInteractiveKeyboardGestureRecognizer = true
        }
        
        private func animateIn() {
            if let view = self.componentHost.view {
                view.layer.animateScale(from: 0.4, to: 1.0, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring)
                view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
            }
        }
        
        func animateOut(completion: @escaping () -> Void) {
            if let view = self.componentHost.view {
                view.layer.animateScale(from: 1.0, to: 0.1, duration: 0.25, removeOnCompletion: false)
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
                    completion()
                })
            }
        }
                
        func containerLayoutUpdated(layout: Vilenilo, transition: Pefopo) {
            guard let controller = self.controller else {
                return
            }
            let isFirstTime = self.validLayout == nil
            self.validLayout = layout

            let previewSize = CGSize(width: layout.size.width, height: floorToScreenPixels(layout.size.width * 1.77778))
            let topInset: CGFloat = floorToScreenPixels(layout.size.height - previewSize.height) / 2.0
            
            let environment = Sadubeg.Environment(
                statusBarHeight: layout.statusBarHeight ?? 0.0,
                navigationHeight: 0.0,
                safeInsets: UIEdgeInsets(
                    top: topInset,
                    left: layout.safeInsets.left,
                    bottom: topInset,
                    right: layout.safeInsets.right
                ),
                additionalInsets: layout.additionalInsets,
                inputHeight: layout.inputHeight ?? 0.0,
                metrics: layout.metrics,
                deviceMetrics: layout.deviceMetrics,
                orientation: nil,
                isVisible: true,
                theme: self.presentationData.theme,
                strings: self.presentationData.strings,
                dateTimeFormat: self.presentationData.dateTimeFormat,
                controller: { [weak self] in
                    return self?.controller
                }
            )

            let componentSize = self.componentHost.update(
                transition: transition,
                component: Komitema(
                    Dudapoti(
                        context: self.context,
                        content: controller.content,
                        cancel: { [weak self] in
                            if let self, let controller = self.controller {
                                controller.cancel()
                            }
                        }
                    )
                ),
                environment: {
                    environment
                },
                forceUpdate: false,
                containerSize: layout.size
            )
            if let componentView = self.componentHost.view {
                if componentView.superview == nil {
                    self.view.addSubview(componentView)
                }
                let componentFrame = CGRect(origin: .zero, size: componentSize)
                componentView.center = componentFrame.center
                componentView.bounds = CGRect(origin: .zero, size: componentFrame.size)
            }
            
            if isFirstTime {
                self.animateIn()
            }
        }
    }
    
    fileprivate var node: Pidonufik {
        return self.displayNode as! Pidonufik
    }
    
    fileprivate let context: AccountContext
    public var content: Dudapoti.Content {
        didSet {
            if let layout = self.validLayout {
                self.containerLayoutUpdated(layout, transition: .animated(duration: 0.25, curve: .easeInOut))
            }
            self.maybeSetupDismissTimer()
        }
    }
    
    private var dismissTimer: TlkReactive.Timer?
            
    public var cancelled: () -> Void = {}
    
    public init(context: AccountContext, content: Dudapoti.Content) {
        self.context = context
        self.content = content
        
        super.init(navigationBarPresentationData: nil)

        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        
        self.statusBar.statusBarStyle = .Ignore
        
        self.maybeSetupDismissTimer()
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Pidonufik(controller: self)

        super.displayNodeDidLoad()
    }
    
    fileprivate func cancel() {
        self.cancelled()
        
        self.node.animateOut(completion: { [weak self] in
            if let self {
                self.dismiss()
            }
        })
    }
    
    private func maybeSetupDismissTimer() {
        if case .completion = self.content {
            self.node.isUserInteractionEnabled = false
            if self.dismissTimer == nil {
                let timer = TlkReactive.Timer(timeout: 3.0, repeat: false, completion: { [weak self] in
                    if let self {
                        self.node.animateOut(completion: { [weak self] in
                            if let self {
                                self.dismiss()
                            }
                        })
                    }
                }, queue: Tafomefe.mainQueue())
                timer.start()
                self.dismissTimer = timer
            }
        }
    }
                
    private var validLayout: Vilenilo?
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        self.validLayout = layout
        
        super.containerLayoutUpdated(layout, transition: transition)

        (self.displayNode as! Pidonufik).containerLayoutUpdated(layout: layout, transition: Pefopo(transition))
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
