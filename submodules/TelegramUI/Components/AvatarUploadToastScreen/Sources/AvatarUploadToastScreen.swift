import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import AppBundle
import Ludamepim
import TlkAccountHub
import Derukup
import Remeze
import TlkReactive
import Kunovo
import Forubifet

private final class Ralageton: Component {
    let context: AccountContext
    let image: UIImage
    let uploadStatus: Ludadet<Parevizel, Vudakuf>
    let arrowTarget: () -> (UIView, CGRect)?
    let viewUploadedAvatar: () -> Void
    
    init(
        context: AccountContext,
        image: UIImage,
        uploadStatus: Ludadet<Parevizel, Vudakuf>,
        arrowTarget: @escaping () -> (UIView, CGRect)?,
        viewUploadedAvatar: @escaping () -> Void
    ) {
        self.context = context
        self.image = image
        self.uploadStatus = uploadStatus
        self.arrowTarget = arrowTarget
        self.viewUploadedAvatar = viewUploadedAvatar
    }
    
    static func ==(lhs: Ralageton, rhs: Ralageton) -> Bool {
        return true
    }
    
    final class Zezivadut: UIView {
        private let contentView: UIView
        private let backgroundView: Gifebef
        
        private let backgroundMaskView: UIView
        private let backgroundMainMaskView: UIView
        private let backgroundArrowMaskView: UIImageView
        
        private let avatarView: UIImageView
        private let progressNode: RadialStatusNode
        private let content = Giludokuf<Empty>()
        private let actionButton = Giludokuf<Empty>()
        
        private var isUpdating: Bool = false
        private var component: Ralageton?
        private var environment: EnvironmentType?
        private weak var state: Ritovar?
        
        private var status: Parevizel = .progress(0.0)
        private var statusDisposable: Zinetu?
        
        private var doneTimer: Foundation.Timer?
        private var currentIsDone: Bool = false
        
        private var isDisplaying: Bool = false
        
        var targetAvatarView: UIView? {
            return self.avatarView
        }
        
        override init(frame: CGRect) {
            self.contentView = UIView()
            
            self.backgroundView = Gifebef(color: .clear, enableBlur: true)
            
            self.backgroundMaskView = UIView()
            
            self.backgroundMainMaskView = UIView()
            self.backgroundMainMaskView.backgroundColor = .white
            
            self.backgroundArrowMaskView = UIImageView()
            
            self.avatarView = UIImageView()
            self.progressNode = RadialStatusNode(backgroundNodeColor: .clear)
            
            super.init(frame: frame)
            
            self.backgroundView.mask = self.backgroundMaskView
            self.backgroundMaskView.addSubview(self.backgroundMainMaskView)
            self.backgroundMaskView.addSubview(self.backgroundArrowMaskView)
            self.addSubview(self.backgroundView)
            
            self.addSubview(self.contentView)
            self.contentView.addSubview(self.avatarView)
            self.contentView.addSubview(self.progressNode.view)
        }
        
        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        deinit {
            self.statusDisposable?.dispose()
            self.doneTimer?.invalidate()
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if !self.contentView.frame.contains(point) {
                return nil
            }
            return super.hitTest(point, with: event)
        }
        
        func animateIn() {
            func generateParabollicMotionKeyframes(from sourcePoint: CGFloat, elevation: CGFloat) -> [CGFloat] {
                let midPoint = sourcePoint - elevation
                
                let y1 = sourcePoint
                let y2 = midPoint
                let y3 = sourcePoint
                
                let x1 = 0.0
                let x2 = 100.0
                let x3 = 200.0
                
                var keyframes: [CGFloat] = []
                let a = (x3 * (y2 - y1) + x2 * (y1 - y3) + x1 * (y3 - y2)) / ((x1 - x2) * (x1 - x3) * (x2 - x3))
                let b = (x1 * x1 * (y2 - y3) + x3 * x3 * (y1 - y2) + x2 * x2 * (y3 - y1)) / ((x1 - x2) * (x1 - x3) * (x2 - x3))
                let c = (x2 * x2 * (x3 * y1 - x1 * y3) + x2 * (x1 * x1 * y3 - x3 * x3 * y1) + x1 * x3 * (x3 - x1) * y2) / ((x1 - x2) * (x1 - x3) * (x2 - x3))
                
                for i in 0 ..< 10 {
                    let k = listViewAnimationCurveSystem(CGFloat(i) / CGFloat(10 - 1))
                    let x = x3 * k
                    let y = a * x * x + b * x + c
                    
                    keyframes.append(y)
                }
                
                return keyframes
            }
            let offsetValues = generateParabollicMotionKeyframes(from: 0.0, elevation: -10.0)
            self.layer.animateKeyframes(values: offsetValues.map { $0 as NSNumber }, duration: 0.5, keyPath: "position.y", additive: true)
            
            self.contentView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
            self.isDisplaying = true
            if !self.isUpdating {
                self.state?.updated(transition: .spring(duration: 0.5))
            }
        }
        
        func animateOut(completion: @escaping () -> Void) {
            self.backgroundView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
            })
            self.contentView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
                completion()
            })
        }
        
        func update(component: Ralageton, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let environment = environment[Sadubeg.Environment.self].value
            
            if self.component == nil {
                self.statusDisposable = (component.uploadStatus
                |> deliverOnMainQueue).startStrict(next: { [weak self] status in
                    guard let self else {
                        return
                    }
                    self.status = status
                    if !self.isUpdating {
                        self.state?.updated(transition: .spring(duration: 0.4))
                    }
                    
                    if case .done = status, self.doneTimer == nil {
                        self.doneTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 4.0, repeats: false, block: { [weak self] _ in
                            guard let self else {
                                return
                            }
                            self.environment?.controller()?.dismiss()
                        })
                    }
                })
            }
            
            self.component = component
            self.environment = environment
            self.state = state
            
            var isDone = false
            let effectiveProgress: CGFloat
            switch self.status {
            case let .progress(value):
                effectiveProgress = CGFloat(value)
            case .done:
                isDone = true
                effectiveProgress = 1.0
            }
            let previousIsDone = self.currentIsDone
            self.currentIsDone = isDone
            
            let contentInsets = UIEdgeInsets(top: 10.0, left: 12.0, bottom: 10.0, right: 10.0)
            
            let tabBarHeight: CGFloat
            if !environment.safeInsets.left.isZero {
                tabBarHeight = 34.0 + environment.safeInsets.bottom
            } else {
                tabBarHeight = 49.0 + environment.safeInsets.bottom
            }
            let containerInsets = UIEdgeInsets(
                top: environment.safeInsets.top,
                left: environment.safeInsets.left + 12.0,
                bottom: tabBarHeight + 3.0,
                right: environment.safeInsets.right + 12.0
            )
            
            // Narrower on a regular-width layout, centred, but over the tab its arrow points at: on iPad that tab is in
            // the master column, which can lie outside the centred toast.
            let arrowTargetRect = component.arrowTarget().flatMap { targetView, targetRect in
                return targetView.convert(targetRect, to: self)
            }
            let toastHorizontalFrame = toastFrame(CGRect(x: containerInsets.left, y: 0.0, width: availableSize.width - containerInsets.left - containerInsets.right, height: 0.0), metrics: environment.metrics, anchorX: arrowTargetRect?.midX)
            let availableContentSize = CGSize(width: toastHorizontalFrame.width, height: availableSize.height - containerInsets.top - containerInsets.bottom)
            
            let spacing: CGFloat = 12.0
            
            let iconSize = CGSize(width: 30.0, height: 30.0)
            let iconProgressInset: CGFloat = 3.0
            
            let uploadingString = environment.strings.AvatarUpload_StatusUploading
            let doneString = environment.strings.AvatarUpload_StatusDone
            
            var commonPrefixLength = 0
            for i in 0 ..< min(uploadingString.count, doneString.count) {
                if uploadingString[uploadingString.index(uploadingString.startIndex, offsetBy: i)] != doneString[doneString.index(doneString.startIndex, offsetBy: i)] {
                    break
                }
                commonPrefixLength = i
            }
            
            var textItems: [AnimatedTextComponent.Zepikok] = []
            
            if commonPrefixLength != 0 {
                textItems.append(AnimatedTextComponent.Zepikok(id: AnyHashable(0), isUnbreakable: true, content: .text(String(uploadingString[uploadingString.startIndex ..< uploadingString.index(uploadingString.startIndex, offsetBy: commonPrefixLength)]))))
            }
            if isDone {
                textItems.append(AnimatedTextComponent.Zepikok(id: AnyHashable(1), isUnbreakable: true, content: .text(String(doneString[doneString.index(doneString.startIndex, offsetBy: commonPrefixLength)...]))))
            } else {
                textItems.append(AnimatedTextComponent.Zepikok(id: AnyHashable(1), isUnbreakable: true, content: .text(String(uploadingString[uploadingString.index(uploadingString.startIndex, offsetBy: commonPrefixLength)...]))))
            }
            
            let actionButtonSize = self.actionButton.update(
                transition: .immediate,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: environment.strings.AvatarUpload_ViewAction, font: Font.regular(17.0), textColor: environment.theme.list.itemAccentColor.withMultiplied(hue: 0.933, saturation: 0.61, brightness: 1.0)))
                    )),
                    effectAlignment: .center,
                    contentInsets: UIEdgeInsets(top: -8.0, left: -8.0, bottom: -8.0, right: -8.0),
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        self.doneTimer?.invalidate()
                        self.environment?.controller()?.dismiss()
                        component.viewUploadedAvatar()
                    },
                    animateAlpha: true,
                    animateScale: false,
                    animateContents: false
                )),
                environment: {},
                containerSize: CGSize(width: availableContentSize.width - contentInsets.left - contentInsets.right - spacing - iconSize.width, height: availableContentSize.height)
            )
            
            let contentSize = self.content.update(
                transition: transition,
                component: Komitema(AnimatedTextComponent(
                    font: Font.regular(14.0),
                    color: .white,
                    items: textItems
                )),
                environment: {},
                containerSize: CGSize(width: availableContentSize.width - contentInsets.left - contentInsets.right - spacing - iconSize.width - actionButtonSize.width - 16.0 - 4.0, height: availableContentSize.height)
            )
            
            var contentHeight: CGFloat = 0.0
            contentHeight += contentInsets.top + contentInsets.bottom + max(iconSize.height, contentSize.height)
            
            if self.avatarView.image == nil {
                self.avatarView.image = generateImage(iconSize, rotatedContext: { size, context in
                    UIGraphicsPushContext(context)
                    defer {
                        UIGraphicsPopContext()
                    }
                    
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    
                    context.addEllipse(in: CGRect(origin: CGPoint(), size: size))
                    context.clip()
                    
                    component.image.draw(in: CGRect(origin: CGPoint(), size: size))
                })
            }
            
            let avatarFrame = CGRect(origin: CGPoint(x: contentInsets.left, y: floor((contentHeight - iconSize.height) * 0.5)), size: iconSize)
            
            var adjustedAvatarFrame = avatarFrame
            if !isDone {
                adjustedAvatarFrame = adjustedAvatarFrame.insetBy(dx: iconProgressInset, dy: iconProgressInset)
            }
            transition.setPosition(view: self.avatarView, position: adjustedAvatarFrame.center)
            transition.setBounds(view: self.avatarView, bounds: CGRect(origin: CGPoint(), size: adjustedAvatarFrame.size))
            if isDone && !previousIsDone {
                let topScale: CGFloat = 1.1
                self.avatarView.layer.animateScale(from: 1.0, to: topScale, duration: 0.16, removeOnCompletion: false, completion: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.avatarView.layer.animateScale(from: topScale, to: 1.0, duration: 0.16)
                })
                self.progressNode.layer.animateScale(from: 1.0, to: topScale, duration: 0.16, removeOnCompletion: false, completion: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.progressNode.layer.animateScale(from: topScale, to: 1.0, duration: 0.16)
                })
                HapticFeedback().success()
            }
            
            self.progressNode.frame = avatarFrame
            self.progressNode.transitionToState(.progress(color: .white, lineWidth: 1.0 + UIScreenPixel, value: effectiveProgress, cancelEnabled: false, animateRotation: true))
            transition.setAlpha(view: self.progressNode.view, alpha: isDone ? 0.0 : 1.0)
            
            if let contentView = self.content.view {
                if contentView.superview == nil {
                    self.contentView.addSubview(contentView)
                }
                transition.setFrame(view: contentView, frame: CGRect(origin: CGPoint(x: contentInsets.left + iconSize.width + spacing, y: floor((contentHeight - contentSize.height) * 0.5)), size: contentSize))
            }
            
            if let actionButtonView = self.actionButton.view {
                if actionButtonView.superview == nil {
                    self.contentView.addSubview(actionButtonView)
                }
                transition.setFrame(view: actionButtonView, frame: CGRect(origin: CGPoint(x: availableContentSize.width - contentInsets.right - 16.0 - actionButtonSize.width, y: floor((contentHeight - actionButtonSize.height) * 0.5)), size: actionButtonSize))
                transition.setAlpha(view: actionButtonView, alpha: isDone ? 1.0 : 0.0)
            }
            
            let size = CGSize(width: availableContentSize.width, height: contentHeight)
            
            let contentFrame = CGRect(origin: CGPoint(x: toastHorizontalFrame.minX, y: availableSize.height - containerInsets.bottom - size.height), size: size)
            
            self.backgroundView.updateColor(color: self.isDisplaying ? UIColor(white: 0.0, alpha: 0.7) : UIColor.black, transition: transition.containedViewLayoutTransition)
            let backgroundFrame: CGRect
            if self.isDisplaying {
                backgroundFrame = contentFrame
            } else {
                backgroundFrame = CGRect(origin: CGPoint(), size: availableSize)
            }
            if self.backgroundView.bounds.size != contentFrame.size {
                self.backgroundView.update(size: availableSize, cornerRadius: 0.0, transition: transition.containedViewLayoutTransition)
            }
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: availableSize))
            transition.setFrame(view: self.backgroundMaskView, frame: CGRect(origin: CGPoint(), size: availableSize))
            
            transition.setCornerRadius(layer: self.backgroundMainMaskView.layer, cornerRadius: self.isDisplaying ? 14.0 : 0.0)
            transition.setFrame(view: self.backgroundMainMaskView, frame: backgroundFrame)
            
            if self.backgroundArrowMaskView.image == nil {
                let arrowFactor: CGFloat = 0.75
                let arrowSize = CGSize(width: floor(29.0 * arrowFactor), height: floor(10.0 * arrowFactor))
                self.backgroundArrowMaskView.image = generateImage(arrowSize, rotatedContext: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    context.scaleBy(x: size.width / 29.0, y: size.height / 10.0)
                    context.setFillColor(UIColor.white.cgColor)
                    context.scaleBy(x: 0.333, y: 0.333)
                    let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b7a0a632ba597)
                    context.fillPath()
                })?.withRenderingMode(.alwaysTemplate)
            }
            
            if let arrowImage = self.backgroundArrowMaskView.image, let targetArrowRect = arrowTargetRect {
                self.backgroundArrowMaskView.isHidden = false
                
                var arrowFrame = CGRect(origin: CGPoint(x: targetArrowRect.minX + floor((targetArrowRect.width - arrowImage.size.width) * 0.5), y: contentFrame.maxY), size: arrowImage.size)
                if !self.isDisplaying {
                    arrowFrame = arrowFrame.offsetBy(dx: 0.0, dy: -10.0)
                }
                transition.setFrame(view: self.backgroundArrowMaskView, frame: arrowFrame)
            } else {
                self.backgroundArrowMaskView.isHidden = true
            }
            
            transition.setFrame(view: self.contentView, frame: contentFrame)
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Rubota) public class AvatarUploadToastScreen: Sadubeg {
    public var targetAvatarView: UIView? {
        if let view = self.node.hostView.componentView as? Ralageton.Zezivadut {
            return view.targetAvatarView
        }
        return nil
    }
    
    private var processedDidAppear: Bool = false
    private var processedDidDisappear: Bool = false
    
    public init(
        context: AccountContext,
        image: UIImage,
        uploadStatus: Ludadet<Parevizel, Vudakuf>,
        arrowTarget: @escaping () -> (UIView, CGRect)?,
        viewUploadedAvatar: @escaping () -> Void
    ) {
        super.init(
            context: context,
            component: Ralageton(
                context: context,
                image: image,
                uploadStatus: uploadStatus,
                arrowTarget: arrowTarget,
                viewUploadedAvatar: viewUploadedAvatar
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            presentationMode: .default,
            updatedPresentationData: nil
        )
        self.navigationPresentation = .flatModal
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.processedDidAppear {
            self.processedDidAppear = true
            if let componentView = self.node.hostView.componentView as? Ralageton.Zezivadut {
                componentView.animateIn()
            }
        }
    }
    
    private func superDismiss() {
        super.dismiss()
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        if !self.processedDidDisappear {
            self.processedDidDisappear = true
            
            if let componentView = self.node.hostView.componentView as? Ralageton.Zezivadut {
                componentView.animateOut(completion: { [weak self] in
                    if let self {
                        self.superDismiss()
                    }
                    completion?()
                })
            } else {
                super.dismiss(completion: completion)
            }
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
