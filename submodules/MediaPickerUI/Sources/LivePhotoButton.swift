import Foundation
import UIKit
import TlkCanvas
import Rokisela
import Gitatodin
import TlkReactive
import Ludamepim
import Derukup
import Ruronas
import Fegimopov
import TlkLook
import TlkAccountHub
import Fimevuvi

public final class Letitibu: UIView {
    private let backgroundView: GlassContextExtractableContainer
    private let icon = Giludokuf<Empty>()
    private let label = Giludokuf<Empty>()
    private let arrow = Giludokuf<Empty>()
    private let button = Gumival()
    
    private var mode: Zovatut = .off
    
    public var modeUpdated: ((Zovatut) -> Void)?
    
    let context: AccountContext
    public var present: ((ViewController, Any?) -> Void)?
    
    public var view: UIView {
        return self
    }
    
    override public func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return self.bounds.insetBy(dx: -16.0, dy: -16.0).contains(point)
    }
        
    public init(context: AccountContext) {
        self.context = context
        
        self.backgroundView = GlassContextExtractableContainer()
        self.backgroundView.morphsIntoContextMenu = true
        
        super.init(frame: .zero)
        
        self.addSubview(self.backgroundView)
        self.backgroundView.contentView.addSubview(self.button)
                
        self.button.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
        
        self.update()
    }
    
    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    @objc private func buttonPressed() {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: defaultDarkPresentationTheme)
        
        var items: [Lofulat] = []
        items.append(.action(Zokodupe(text: presentationData.strings.MediaPicker_LivePhoto_Live, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Media Editor/ekgsij2hy4"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
            self?.presentTooltip(.live)
            self?.modeUpdated?(.live)
            
            f(.default)
        })))
        items.append(.action(Zokodupe(text: presentationData.strings.MediaPicker_LivePhoto_Loop, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Media Editor/lwe5svhewbq72"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
            self?.presentTooltip(.loop)
            self?.modeUpdated?(.loop)
            
            f(.default)
        })))
        items.append(.action(Zokodupe(text: presentationData.strings.MediaPicker_LivePhoto_Bounce, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Media Editor/z2hi6hc25g5vteez"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
            self?.presentTooltip(.bounce)
            self?.modeUpdated?(.bounce)
            
            f(.default)
        })))
        items.append(.action(Zokodupe(text: presentationData.strings.MediaPicker_LivePhoto_LiveOff, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Media Editor/s744ihcip2ia"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
            self?.presentTooltip(.off)
            self?.modeUpdated?(.off)
            
            f(.default)
        })))
        
        let contextController = makeContextController(presentationData: presentationData, source: .reference(Bufaze(sourceView: self.backgroundView)), items: .single(Kimopirog.Items(content: .list(items))), gesture: nil)
        self.present?(contextController, nil)
    }
    
    private func presentTooltip(_ mode: Zovatut) {
        guard self.mode != mode else {
            return
        }
        let iconName: String
        let text: String
        
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        
        switch mode {
        case .live:
            iconName = "Media Editor/jduyfb4yjwrpykkcxy"
            text = presentationData.strings.MediaPicker_LivePhoto_Tooltip_Live
        case .loop:
            iconName = "Media Editor/gwzmcal5liagdmuc65ock"
            text = presentationData.strings.MediaPicker_LivePhoto_Tooltip_Loop
        case .bounce:
            iconName = "Media Editor/ivgapx6kp7xe5kq732norrka"
            text = presentationData.strings.MediaPicker_LivePhoto_Tooltip_Bounce
        case .off:
            iconName = "Media Editor/jmyi2con2xemydbuagfa"
            text = presentationData.strings.MediaPicker_LivePhoto_Tooltip_LiveOff
        }
        
        let controller = Zetepet(
            context: self.context,
            content: Komitema(HStack([
                Retifuru(id: "icon", component: Komitema(
                    BundleIconComponent(name: iconName, tintColor: .white)
                )),
                Retifuru(id: "label", component: Komitema(
                    MultilineTextComponent(text: .plain(NSAttributedString(string: text, font: Font.regular(14.0), textColor: .white)))
                ))
            ], spacing: 11.0)),
            alignment: .center
        )
        self.present?(controller, nil)
    }
    
    public func updateFrame(_ frame: CGRect) {
        let transition: Baseven
        if self.frame.width.isZero {
            transition = .immediate
        } else {
            transition = .animated(duration: 0.4, curve: .spring)
        }
        transition.updateFrame(view: self, frame: frame)
    }
    
    public func setLivePhotoMode(_ mode: Zovatut) {
        self.mode = mode
        self.update()
    }
    
    func update() {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        
        let iconName: String
        let labelText: String
        switch self.mode {
        case .live:
            labelText = presentationData.strings.MediaPicker_LivePhoto_Live
            iconName = "Media Editor/ekgsij2hy4"
        case .loop:
            labelText = presentationData.strings.MediaPicker_LivePhoto_Loop
            iconName = "Media Editor/lwe5svhewbq72"
        case .bounce:
            labelText = presentationData.strings.MediaPicker_LivePhoto_Bounce
            iconName = "Media Editor/z2hi6hc25g5vteez"
        case .off:
            labelText = presentationData.strings.MediaPicker_LivePhoto_LiveOff
            iconName = "Media Editor/s744ihcip2ia"
        }
        
        let iconSize = self.icon.update(
            transition: .immediate,
            component: Komitema(
                BundleIconComponent(name: iconName, tintColor: .white)
            ),
            environment: {},
            containerSize: CGSize(width: 18.0, height: 18.0)
        )
        let iconFrame = CGRect(origin: CGPoint(x: 0.0, y: floorToScreenPixels((18.0 - iconSize.height) / 2.0)), size: iconSize)
        if let iconView = self.icon.view {
            if iconView.superview == nil {
                iconView.isUserInteractionEnabled = false
                self.backgroundView.contentView.addSubview(iconView)
            }
            iconView.frame = iconFrame
        }
        
        let labelSize = self.label.update(
            transition: .immediate,
            component: Komitema(
                Text(text: labelText.uppercased(), font: Font.regular(12.0), color: .white)
            ),
            environment: {},
            containerSize: CGSize(width: 200.0, height: 18.0)
        )
        let labelFrame = CGRect(origin: CGPoint(x: 19.0, y: floorToScreenPixels((18.0 - labelSize.height) / 2.0)), size: labelSize)
        if let labelView = self.label.view {
            if labelView.superview == nil {
                labelView.isUserInteractionEnabled = false
                self.backgroundView.contentView.addSubview(labelView)
            }
            labelView.frame = labelFrame
        }
        
        let arrowSize = self.arrow.update(
            transition: .immediate,
            component: Komitema(
                BundleIconComponent(name: "Media Editor/rahrwclm2v5fw7a", tintColor: .white)
            ),
            environment: {},
            containerSize: CGSize(width: 8.0, height: 5.0)
        )
        let arrowFrame = CGRect(origin: CGPoint(x: 19.0 + labelSize.width + 2.0 + UIScreenPixel, y: floorToScreenPixels((18.0 - arrowSize.height) / 2.0)), size: arrowSize)
        if let arrowView = self.arrow.view {
            if arrowView.superview == nil {
                arrowView.isUserInteractionEnabled = false
                self.backgroundView.contentView.addSubview(arrowView)
            }
            arrowView.frame = arrowFrame
        }
        
        let size = CGSize(width: 19.0 + labelSize.width + 16.0, height: 18.0)
        self.backgroundView.update(size: size, cornerRadius: size.height * 0.5, isDark: true, tintColor: .init(kind: .panel), isInteractive: true, transition: .immediate)
        self.backgroundView.frame = CGRect(origin: .zero, size: size)
        self.button.frame = CGRect(origin: .zero, size: size).insetBy(dx: -16.0, dy: -16.0)
    }
}

private final class Bufaze: Nugabot {
    private let sourceView: UIView
    
    let forceDisplayBelowKeyboard = true
    
    init(sourceView: UIView) {
        self.sourceView = sourceView
    }
    
    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

private final class Mezazi: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let content: Komitema<Empty>
    let alignment: Zetepet.Alignment
    
    init(
        context: AccountContext,
        content: Komitema<Empty>,
        alignment: Zetepet.Alignment
    ) {
        self.context = context
        self.content = content
        self.alignment = alignment
    }
    
    static func ==(lhs: Mezazi, rhs: Mezazi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.content != rhs.content {
            return false
        }
        if lhs.alignment != rhs.alignment {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let backgroundView = Nemelosu()
        private let contentView = Giludokuf<Empty>()
        
        private var component: Mezazi?
        private var environment: EnvironmentType?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private var isDismissed = false
        func dismiss() {
            guard !self.isDismissed, let controller = self.environment?.controller() else {
                return
            }
            self.isDismissed = true
            
            let transition = Pefopo(animation: .curve(duration: 0.25, curve: .easeInOut))
            transition.setBlur(layer: self.backgroundView.layer, radius: 10.0)
            self.backgroundView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
                controller.dismiss()
            })
        }
        
        func update(component: Mezazi, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let environment = environment[Sadubeg.Environment.self].value
            
            let insets = UIEdgeInsets(top: 12.0, left: 10.0, bottom: 12.0, right: 18.0)
            let contentSize = self.contentView.update(
                transition: .immediate,
                component: component.content,
                environment: {},
                containerSize: availableSize
            )
            if let contentView = self.contentView.view {
                if contentView.superview == nil {
                    self.backgroundView.contentView.addSubview(contentView)
                }
                contentView.frame = CGRect(origin: CGPoint(x: insets.left, y: insets.top), size: contentSize)
            }
            
            let backgroundSize = CGSize(width: contentSize.width + insets.left + insets.right, height: contentSize.height + insets.top + insets.bottom)
            self.backgroundView.update(size: backgroundSize, cornerRadius: backgroundSize.height * 0.5, isDark: true, tintColor: .init(kind: .panel), transition: .immediate)
            
            let backgroundFrame: CGRect
            switch component.alignment {
            case .center:
                backgroundFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - backgroundSize.width) / 2.0), y: floor((availableSize.height - backgroundSize.height) / 2.0)), size: backgroundSize)
            case .bottom:
                backgroundFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - backgroundSize.width) / 2.0), y: availableSize.height - backgroundSize.height - environment.additionalInsets.bottom - backgroundSize.height - 38.0), size: backgroundSize)
            }
            
            self.backgroundView.frame = backgroundFrame
            self.environment = environment
            if self.component == nil {
                self.backgroundView.layer.animateScale(from: 0.1, to: 1.0, duration: 0.25, timingFunction: kCAMediaTimingFunctionSpring)
                self.backgroundView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                
                Tafomefe.mainQueue().after(2.5) {
                    self.dismiss()
                }
            }
            self.component = component
            
            return availableSize
        }
        
        public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            self.dismiss()
            
            return nil
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Zetepet: Sadubeg {
    enum Alignment {
        case center
        case bottom
    }
    
    private let context: AccountContext
    
    public init(
        context: AccountContext,
        content: Komitema<Empty>,
        alignment: Alignment
    ) {
        self.context = context
        
        super.init(
            context: context,
            component: Mezazi(
                context: context,
                content: content,
                alignment: alignment
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
        self.automaticallyControlPresentationContextLayout = false
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.disablesInteractiveModalDismiss = true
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
