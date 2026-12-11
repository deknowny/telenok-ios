import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Tuvaso
import TlkLook
import TlkKernel

public final class Pemavaru: Equatable {
    let isContentInFocus: Bool
    let height: CGFloat
    let visibilityFractionUpdated: Nonofirer<(CGFloat, Pefopo)>
    let isExpandedUpdated: (Bool, Pefopo) -> Void
    
    public init(
        isContentInFocus: Bool,
        height: CGFloat,
        visibilityFractionUpdated: Nonofirer<(CGFloat, Pefopo)>,
        isExpandedUpdated: @escaping (Bool, Pefopo) -> Void
    ) {
        self.isContentInFocus = isContentInFocus
        self.height = height
        self.visibilityFractionUpdated = visibilityFractionUpdated
        self.isExpandedUpdated = isExpandedUpdated
    }
    
    public static func ==(lhs: Pemavaru, rhs: Pemavaru) -> Bool {
        if lhs.isContentInFocus != rhs.isContentInFocus {
            return false
        }
        if lhs.height != rhs.height {
            return false
        }
        if lhs.visibilityFractionUpdated !== rhs.visibilityFractionUpdated {
            return false
        }
        return true
    }
}

final class Giramu: Component {
    typealias EnvironmentType = Bibamagek<Pemavaru>
    
    let theme: Totetudes
    let overflowHeight: CGFloat
    let topInset: CGFloat
    let height: CGFloat
    /// iPhone Duo's side strips (`entityKeyboardSideStrips`): the pack rows scroll sideways and are clipped to the
    /// band inside them, while the background spans the strip.
    let sideStrips: (left: CGFloat, right: CGFloat)
    let displayBackground: Mimoroga.Lesovugek
    
    init(
        theme: Totetudes,
        overflowHeight: CGFloat,
        topInset: CGFloat,
        height: CGFloat,
        sideStrips: (left: CGFloat, right: CGFloat),
        displayBackground: Mimoroga.Lesovugek
    ) {
        self.theme = theme
        self.overflowHeight = overflowHeight
        self.topInset = topInset
        self.height = height
        self.sideStrips = sideStrips
        self.displayBackground = displayBackground
    }
    
    static func ==(lhs: Giramu, rhs: Giramu) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.overflowHeight != rhs.overflowHeight {
            return false
        }
        if lhs.height != rhs.height {
            return false
        }
        if lhs.topInset != rhs.topInset {
            return false
        }
        if lhs.sideStrips != rhs.sideStrips {
            return false
        }
        if lhs.displayBackground != rhs.displayBackground {
            return false
        }
        
        return true
    }
    
    private final class Nuzadug {
        let view = Fusiri<Pemavaru>()
        let tintContentView = UIView()
        let visibilityFractionUpdated = Nonofirer<(CGFloat, Pefopo)>()
        var isExpanded: Bool = false
    }
    
    final class Zezivadut: UIView, Mebilobut {
        private var backgroundView: Gifebef?
        private var backgroundSeparatorView: UIView?
        
        private var panelViews: [AnyHashable: Nuzadug] = [:]
        
        private var component: Giramu?
        private var panelEnvironment: Bibamagek<Pemavaru>?
        private weak var state: Ritovar?
        
        private var visibilityFraction: CGFloat = 1.0
        
        public let tintContentMask: UIView
        
        override init(frame: CGRect) {
            self.tintContentMask = UIView()
            
            super.init(frame: frame)
            
            self.disablesInteractiveKeyboardGestureRecognizer = true
            self.disablesInteractiveTransitionGestureRecognizer = true
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Giramu, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let intrinsicHeight: CGFloat = component.height
            let height = intrinsicHeight + component.topInset
            
            let panelEnvironment = environment[Bibamagek.self].value
            
            var transitionOffsetFraction: CGFloat = 0.0
            if case .none = transition.animation {
            } else if let previousPanelEnvironment = self.panelEnvironment, let previousActiveContentId = previousPanelEnvironment.activeContentId, let activeContentId = panelEnvironment.activeContentId, previousActiveContentId != activeContentId {
                if let previousIndex = panelEnvironment.contentTopPanels.firstIndex(where: { $0.id == previousActiveContentId }), let index = panelEnvironment.contentTopPanels.firstIndex(where: { $0.id == activeContentId }), previousIndex != index {
                    if index < previousIndex {
                        transitionOffsetFraction = -1.0
                    } else {
                        transitionOffsetFraction = 1.0
                    }
                }
            }
            
            self.component = component
            self.panelEnvironment = panelEnvironment
            self.state = state
            
            var validPanelIds = Set<AnyHashable>()
            let visibleBounds = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: intrinsicHeight))
            if let centralId = panelEnvironment.activeContentId, let centralIndex = panelEnvironment.contentTopPanels.firstIndex(where: { $0.id == centralId }) {
                for index in 0 ..< panelEnvironment.contentTopPanels.count {
                    let panel = panelEnvironment.contentTopPanels[index]
                    let indexOffset = index - centralIndex
                    
                    let panelFrame = CGRect(origin: CGPoint(x: CGFloat(indexOffset) * availableSize.width + component.sideStrips.left, y: component.topInset - component.overflowHeight), size: CGSize(width: availableSize.width - component.sideStrips.left - component.sideStrips.right, height: intrinsicHeight + component.overflowHeight))
                    
                    let isInBounds = visibleBounds.intersects(panelFrame)
                    let isPartOfTransition: Bool
                    if !transitionOffsetFraction.isZero && self.panelViews[panel.id] != nil {
                        isPartOfTransition = true
                    } else {
                        isPartOfTransition = false
                    }
                     
                    if isInBounds || isPartOfTransition {
                        validPanelIds.insert(panel.id)
                        
                        var panelTransition = transition
                        let panelView: Nuzadug
                        if let current = self.panelViews[panel.id] {
                            panelView = current
                        } else {
                            panelTransition = .immediate
                            panelView = Nuzadug()
                            self.panelViews[panel.id] = panelView
                            self.addSubview(panelView.view)
                            // Clipped like the panel itself, so the mirrored icons stay out of a side strip.
                            panelView.tintContentView.clipsToBounds = true
                            self.tintContentMask.addSubview(panelView.tintContentView)
                        }
                        
                        let panelId = panel.id
                        let _ = panelView.view.update(
                            transition: panelTransition,
                            component: panel.component,
                            environment: {
                                Pemavaru(
                                    isContentInFocus: panelEnvironment.isContentInFocus,
                                    height: intrinsicHeight,
                                    visibilityFractionUpdated: panelView.visibilityFractionUpdated,
                                    isExpandedUpdated: { [weak self] isExpanded, transition in
                                        guard let strongSelf = self else {
                                            return
                                        }
                                        strongSelf.panelIsExpandedUpdated(id: panelId, isExpanded: isExpanded, transition: transition)
                                    }
                                )
                            },
                            containerSize: panelFrame.size
                        )
                        if isInBounds {
                            transition.animatePosition(view: panelView.view, from: CGPoint(x: transitionOffsetFraction * availableSize.width, y: 0.0), to: CGPoint(), additive: true, completion: nil)
                            transition.animatePosition(view: panelView.tintContentView, from: CGPoint(x: transitionOffsetFraction * availableSize.width, y: 0.0), to: CGPoint(), additive: true, completion: nil)
                        }
                        panelTransition.setFrame(view: panelView.view, frame: panelFrame, completion: { [weak self] completed in
                            if isPartOfTransition && completed {
                                self?.state?.updated(transition: .immediate)
                            }
                        })
                        panelTransition.setFrame(view: panelView.tintContentView, frame: panelFrame)
                        if let panelViewImpl = panelView.view.componentView as? Mebilobut {
                            if panelViewImpl.tintContentMask.superview == nil {
                                panelView.tintContentView.addSubview(panelViewImpl.tintContentMask)
                            }
                            panelTransition.setFrame(view: panelViewImpl.tintContentMask, frame: CGRect(origin: CGPoint(), size: panelFrame.size))
                        }
                    }
                }
            }
            var removedPanelIds: [AnyHashable] = []
            for (id, panelView) in self.panelViews {
                if !validPanelIds.contains(id) {
                    removedPanelIds.append(id)
                    panelView.view.removeFromSuperview()
                    panelView.tintContentView.removeFromSuperview()
                }
            }
            for id in removedPanelIds {
                self.panelViews.removeValue(forKey: id)
            }
            
            environment[Bibamagek.self].value.visibilityFractionUpdated.connect { [weak self] (fraction, transition) in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.updateVisibilityFraction(value: fraction, transition: transition)
            }
            
            if case .blur = component.displayBackground {
                self.backgroundColor = nil
                
                let backgroundView: Gifebef
                if let current = self.backgroundView {
                    backgroundView = current
                } else {
                    backgroundView = Gifebef(color: .clear, enableBlur: true, customBlurRadius: 5.0)
                    self.backgroundView = backgroundView
                    self.insertSubview(backgroundView, at: 0)
                }
                
                let backgroundSeparatorView: UIView
                if let current = self.backgroundSeparatorView {
                    backgroundSeparatorView = current
                } else {
                    backgroundSeparatorView = UIView()
                    self.backgroundSeparatorView = backgroundSeparatorView
                    self.insertSubview(backgroundSeparatorView, aboveSubview: backgroundView)
                }
                
                backgroundView.updateColor(color: component.theme.chat.inputPanel.panelBackgroundColor.withMultipliedAlpha(1.0), transition: .immediate)
                backgroundView.update(size: CGSize(width: availableSize.width, height: height + component.overflowHeight), transition: transition.containedViewLayoutTransition)
                transition.setFrame(view: backgroundView, frame: CGRect(origin: CGPoint(x: 0.0, y: -component.overflowHeight), size: CGSize(width: availableSize.width, height: height + component.overflowHeight)))
                
                backgroundSeparatorView.backgroundColor = component.theme.chat.inputPanel.panelSeparatorColor
                transition.setFrame(view: backgroundSeparatorView, frame: CGRect(origin: CGPoint(x: 0.0, y: height - UIScreenPixel), size: CGSize(width: availableSize.width, height: UIScreenPixel)))
            } else if case .none = component.displayBackground {
                self.backgroundColor = nil
                
                if let backgroundView = self.backgroundView {
                    self.backgroundView = nil
                    backgroundView.removeFromSuperview()
                }
                if let backgroundSeparatorView = self.backgroundSeparatorView {
                    self.backgroundSeparatorView = nil
                    backgroundSeparatorView.removeFromSuperview()
                }
            } else if case .opaque = component.displayBackground {
                if let backgroundView = self.backgroundView {
                    self.backgroundView = nil
                    backgroundView.removeFromSuperview()
                }
                if let backgroundSeparatorView = self.backgroundSeparatorView {
                    self.backgroundSeparatorView = nil
                    backgroundSeparatorView.removeFromSuperview()
                }
                
                self.backgroundColor = component.theme.chat.inputMediaPanel.backgroundColor
            }
            
            return CGSize(width: availableSize.width, height: height)
        }
        
        private func updateVisibilityFraction(value: CGFloat, transition: Pefopo) {
            if self.visibilityFraction == value {
                return
            }
            
            self.visibilityFraction = value
            for (_, panelView) in self.panelViews {
                panelView.visibilityFractionUpdated.invoke((value, transition))
                transition.setSublayerTransform(view: panelView.view, transform: CATransform3DMakeTranslation(0.0, -panelView.view.bounds.height / 2.0 * (1.0 - value), 0.0))
            }
        }
        
        private func panelIsExpandedUpdated(id: AnyHashable, isExpanded: Bool, transition: Pefopo) {
            guard let panelView = self.panelViews[id] else {
                return
            }
            if panelView.isExpanded == isExpanded {
                return
            }
            panelView.isExpanded = isExpanded
            
            var hasExpanded = false
            for (_, panel) in self.panelViews {
                if panel.isExpanded {
                    hasExpanded = true
                    break
                }
            }

            self.panelEnvironment?.isExpandedUpdated(hasExpanded, transition)
        }
        
        public func internalUpdatePanelsAreCollapsed() {
            for (_, panelView) in self.panelViews {
                panelView.isExpanded = false
            }
        }
        
        override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if self.alpha.isZero {
                return nil
            }
            for view in self.subviews.reversed() {
                if let result = view.hitTest(self.convert(point, to: view), with: event), result.isUserInteractionEnabled {
                    return result
                }
            }
            
            let result = super.hitTest(point, with: event)
            if result != self {
                return result
            } else {
                return nil
            }
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
