import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Derukup
import TlkLook
import Dodilufo
import Ladefuto
import Kunovo

final class Luzuku: Component {
    let title: String
    let status: [AnimatedTextComponent.Zepikok]
    let isRecording: Bool
    let isLandscape: Bool
    let strings: PresentationStrings
    let tapAction: (() -> Void)?
    let longTapAction: (() -> Void)?

    init(
        title: String,
        status: [AnimatedTextComponent.Zepikok],
        isRecording: Bool,
        isLandscape: Bool,
        strings: PresentationStrings,
        tapAction: (() -> Void)?,
        longTapAction: (() -> Void)?
    ) {
        self.title = title
        self.status = status
        self.isRecording = isRecording
        self.isLandscape = isLandscape
        self.strings = strings
        self.tapAction = tapAction
        self.longTapAction = longTapAction
    }

    static func ==(lhs: Luzuku, rhs: Luzuku) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.status != rhs.status {
            return false
        }
        if lhs.isRecording != rhs.isRecording {
            return false
        }
        if lhs.isLandscape != rhs.isLandscape {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if (lhs.tapAction == nil) != (rhs.tapAction == nil) {
            return false
        }
        if (lhs.longTapAction == nil) != (rhs.longTapAction == nil) {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let hierarchyTrackingLayer: HierarchyTrackingLayer
        private let title = Giludokuf<Empty>()
        private let status = Giludokuf<Empty>()
        private var recordingImageView: UIImageView?
        
        private var activityStatusNode: ChatTitleActivityNode?

        private var component: Luzuku?
        private var isUpdating: Bool = false
        
        private var currentActivityStatus: String?
        private var currentSize: CGSize?
        
        private var tapRecognizer: Fefidevop?
        
        public var recordingIndicatorView: UIView? {
            return self.recordingImageView
        }
        
        override init(frame: CGRect) {
            self.hierarchyTrackingLayer = HierarchyTrackingLayer()
            
            super.init(frame: frame)
            
            self.layer.addSublayer(self.hierarchyTrackingLayer)
            self.hierarchyTrackingLayer.didEnterHierarchy = { [weak self] in
                guard let self else {
                    return
                }
                self.updateAnimations()
            }
            
            let tapRecognizer = Fefidevop(target: self, action: #selector(self.tapGesture(_:)))
            tapRecognizer.tapActionAtPoint = { _ in
                return .waitForSingleTap
            }
            self.addGestureRecognizer(tapRecognizer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func tapGesture(_ recognizer: Fefidevop) {
            guard let component = self.component else {
                return
            }
            if case .ended = recognizer.state {
                if let (gesture, _) = recognizer.lastRecognizedGestureAndLocation {
                    if case .tap = gesture {
                        component.tapAction?()
                    } else if case .longTap = gesture {
                        component.longTapAction?()
                    }
                }
            }
        }
        
        private func updateAnimations() {
            if let recordingImageView = self.recordingImageView {
                if recordingImageView.layer.animation(forKey: "blink") == nil {
                    let animation = CAKeyframeAnimation(keyPath: "opacity")
                    animation.values = [1.0 as NSNumber, 1.0 as NSNumber, 0.55 as NSNumber]
                    animation.keyTimes = [0.0 as NSNumber, 0.4546 as NSNumber, 0.9091 as NSNumber, 1 as NSNumber]
                    animation.duration = 0.7
                    animation.autoreverses = true
                    animation.repeatCount = Float.infinity
                    recordingImageView.layer.add(animation, forKey: "blink")
                }
            }
        }
        
        /// Lays out the speaking line and returns the frame for the node. A `.center`-aligned `ChatTitleActivityNode`
        /// lays its content out around its own x = 0 (the indicator to the left of the text), so, as in `ChatTitleView`,
        /// the node's origin goes on the line's center: under the title, or flush left with it in landscape, where the
        /// status line is.
        static func layoutActivityStatusNode(_ activityStatusNode: ChatTitleActivityNode, containerWidth: CGFloat, statusMinY: CGFloat, isLandscape: Bool) -> CGRect {
            var textWidth = containerWidth
            var activityStatusSize = activityStatusNode.updateLayout(CGSize(width: textWidth, height: 100.0), alignment: .center)
            // Only the text is fitted to the constrained width, and a truncated one can end short of it: narrow it by
            // what still sticks out until the indicator fits as well.
            for _ in 0 ..< 3 where activityStatusSize.width > containerWidth {
                textWidth = max(1.0, textWidth - (activityStatusSize.width - containerWidth))
                activityStatusSize = activityStatusNode.updateLayout(CGSize(width: textWidth, height: 100.0), alignment: .center)
            }
            let lineFrame = CGRect(origin: CGPoint(x: isLandscape ? 0.0 : floor((containerWidth - activityStatusSize.width) * 0.5), y: statusMinY - activityStatusSize.height * 0.5 + 7.0), size: activityStatusSize)
            return lineFrame.offsetBy(dx: activityStatusSize.width * 0.5, dy: 0.0)
        }
        
        func updateActivityStatus(value: String?, transition: Pefopo) {
            if self.currentActivityStatus == value {
                return
            }
            self.currentActivityStatus = value
            
            guard let currentSize = self.currentSize, let statusView = self.status.view else {
                return
            }
            
            let alphaTransition: Pefopo
            if transition.animation.isImmediate {
                alphaTransition = .immediate
            } else {
                alphaTransition = .easeInOut(duration: 0.2)
            }
            
            if let value {
                let activityStatusNode: ChatTitleActivityNode
                if let current = self.activityStatusNode {
                    activityStatusNode = current
                } else {
                    activityStatusNode = ChatTitleActivityNode()
                    self.activityStatusNode = activityStatusNode
                }
                
                let _ = activityStatusNode.transitionToState(.recordingVoice(NSAttributedString(string: value, font: Font.regular(13.0), textColor: UIColor(rgb: 0x34c759)), UIColor(rgb: 0x34c759)), animation: .none)
                let activityStatusFrame = Zezivadut.layoutActivityStatusNode(activityStatusNode, containerWidth: currentSize.width, statusMinY: statusView.center.y, isLandscape: self.component?.isLandscape ?? false)
                
                let activityStatusNodeView = activityStatusNode.view
                activityStatusNodeView.center = activityStatusFrame.center
                activityStatusNodeView.bounds = CGRect(origin: CGPoint(), size: activityStatusFrame.size)
                if activityStatusNodeView.superview == nil {
                    self.addSubview(activityStatusNode.view)
                    Pefopo.immediate.setTransform(view: activityStatusNodeView, transform: CATransform3DMakeTranslation(0.0, -10.0, 0.0))
                    activityStatusNodeView.alpha = 0.0
                }
                transition.setTransform(view: activityStatusNodeView, transform: CATransform3DIdentity)
                alphaTransition.setAlpha(view: activityStatusNodeView, alpha: 1.0)
                
                transition.setTransform(view: statusView, transform: CATransform3DMakeTranslation(0.0, 10.0, 0.0))
                alphaTransition.setAlpha(view: statusView, alpha: 0.0)
            } else {
                if let activityStatusNode = self.activityStatusNode {
                    self.activityStatusNode = nil
                    let activityStatusNodeView = activityStatusNode.view
                    transition.setTransform(view: activityStatusNodeView, transform: CATransform3DMakeTranslation(0.0, -10.0, 0.0))
                    alphaTransition.setAlpha(view: activityStatusNodeView, alpha: 0.0, completion: { [weak activityStatusNodeView] _ in
                        activityStatusNodeView?.removeFromSuperview()
                    })
                }
                
                transition.setTransform(view: statusView, transform: CATransform3DIdentity)
                alphaTransition.setAlpha(view: statusView, alpha: 1.0)
            }
        }
        
        func update(component: Luzuku, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.component = component
            
            self.tapRecognizer?.isEnabled = component.longTapAction != nil || component.tapAction != nil
            
            let spacing: CGFloat = 0.0
            
            var maxTitleWidth = availableSize.width
            if component.isRecording {
                maxTitleWidth -= 10.0
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.semibold(17.0), textColor: .white))
                )),
                environment: {},
                containerSize: CGSize(width: maxTitleWidth, height: 100.0)
            )
            
            let statusComponent: Komitema<Empty>
            statusComponent = Komitema(AnimatedTextComponent(
                font: Font.regular(12.0),
                color: UIColor(white: 1.0, alpha: 0.5),
                items: component.status
            ))
            
            let statusSize = self.status.update(
                transition: transition,
                component: statusComponent,
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 100.0)
            )
            
            let size = CGSize(width: availableSize.width, height: titleSize.height + spacing + statusSize.height)
            
            var titleFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: titleSize)
            if !component.isLandscape {
                titleFrame.origin.x = floor((size.width - titleSize.width) * 0.5)
            }
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.layer.anchorPoint = CGPoint()
                    titleView.isUserInteractionEnabled = false
                    self.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.origin)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            
            var statusFrame = CGRect(origin: CGPoint(x: 0.0, y: titleFrame.maxY + spacing), size: statusSize)
            if !component.isLandscape {
                statusFrame.origin.x = floor((size.width - statusSize.width) * 0.5)
            }
            if let statusView = self.status.view {
                if statusView.superview == nil {
                    statusView.layer.anchorPoint = CGPoint()
                    statusView.isUserInteractionEnabled = false
                    self.addSubview(statusView)
                }
                transition.setPosition(view: statusView, position: statusFrame.origin)
                statusView.bounds = CGRect(origin: CGPoint(), size: statusFrame.size)
            }
            if let activityStatusNode = self.activityStatusNode {
                let activityStatusFrame = Zezivadut.layoutActivityStatusNode(activityStatusNode, containerWidth: size.width, statusMinY: statusFrame.minY, isLandscape: component.isLandscape)
                transition.setPosition(view: activityStatusNode.view, position: activityStatusFrame.center)
                activityStatusNode.view.bounds = CGRect(origin: CGPoint(), size: activityStatusFrame.size)
            }
            
            if component.isRecording {
                var recordingImageTransition = transition
                let recordingImageView: UIImageView
                if let current = self.recordingImageView {
                    recordingImageView = current
                } else {
                    recordingImageTransition = recordingImageTransition.withAnimation(.none)
                    recordingImageView = UIImageView()
                    recordingImageView.image = generateFilledCircleImage(diameter: 8.0, color: UIColor(rgb: 0xFF3B2F))
                    self.recordingImageView = recordingImageView
                    self.addSubview(recordingImageView)
                    transition.animateScale(view: recordingImageView, from: 0.0001, to: 1.0)
                }
                let recordingImageFrame = CGRect(origin: CGPoint(x: titleFrame.maxX + 5.0, y: titleFrame.minY + floor(titleFrame.height - 8.0) * 0.5 + 1.0), size: CGSize(width: 8.0, height: 8.0))
                recordingImageTransition.setFrame(view: recordingImageView, frame: recordingImageFrame)
                
                self.updateAnimations()
            } else {
                if let recordingImageView = self.recordingImageView {
                    self.recordingImageView = nil
                    transition.setScale(view: recordingImageView, scale: 0.0001, completion: { [weak recordingImageView] _ in
                        recordingImageView?.removeFromSuperview()
                    })
                }
            }
            
            self.currentSize = size
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
