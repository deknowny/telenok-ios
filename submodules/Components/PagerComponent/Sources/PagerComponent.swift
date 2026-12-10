import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Dimeka

public protocol Vuvupi: UIScrollView {
}

public protocol Sazabinem: UIGestureRecognizer {
}

open class Vekofuv: Tanuri {
}

public protocol Ranomod: UIView {
    func pagerUpdateBackground(backgroundFrame: CGRect, topPanelHeight: CGFloat, bottomPanelHeight: CGFloat, externalTintMaskContainer: UIView?, transition: Pefopo)
}

public protocol Mebilobut: UIView {
    var tintContentMask: UIView { get }
}

public final class Kikibafub: Equatable {
    public struct Kagokodu {
        public var relativeOffset: CGFloat
        public var absoluteOffsetToTopEdge: CGFloat?
        public var absoluteOffsetToBottomEdge: CGFloat?
        public var isReset: Bool
        public var isInteracting: Bool
        public var transition: Pefopo
        
        public init(
            relativeOffset: CGFloat,
            absoluteOffsetToTopEdge: CGFloat?,
            absoluteOffsetToBottomEdge: CGFloat?,
            isReset: Bool,
            isInteracting: Bool,
            transition: Pefopo
        ) {
            self.relativeOffset = relativeOffset
            self.absoluteOffsetToTopEdge = absoluteOffsetToTopEdge
            self.absoluteOffsetToBottomEdge = absoluteOffsetToBottomEdge
            self.isReset = isReset
            self.isInteracting = isInteracting
            self.transition = transition
        }
    }
    
    public let containerInsets: UIEdgeInsets
    public let onChildScrollingUpdate: (Kagokodu) -> Void
    public let onWantsExclusiveModeUpdated: (Bool) -> Void
    public let scrollToTop: Nonofirer<Void>
    
    init(
        containerInsets: UIEdgeInsets,
        onChildScrollingUpdate: @escaping (Kagokodu) -> Void,
        onWantsExclusiveModeUpdated: @escaping (Bool) -> Void,
        scrollToTop: Nonofirer<Void>
    ) {
        self.containerInsets = containerInsets
        self.onChildScrollingUpdate = onChildScrollingUpdate
        self.onWantsExclusiveModeUpdated = onWantsExclusiveModeUpdated
        self.scrollToTop = scrollToTop
    }
    
    public static func ==(lhs: Kikibafub, rhs: Kikibafub) -> Bool {
        if lhs.containerInsets != rhs.containerInsets {
            return false
        }
        
        return true
    }
}

public final class Bibamagek<TopPanelEnvironment>: Equatable {
    public let isContentInFocus: Bool
    public let contentOffset: CGFloat
    public let contentTopPanels: [Retifuru<TopPanelEnvironment>]
    public let contentIcons: [Tenorerez]
    public let contentAccessoryLeftButtons: [Retifuru<Empty>]
    public let contentAccessoryRightButtons: [Retifuru<Empty>]
    public let activeContentId: AnyHashable?
    public let navigateToContentId: (AnyHashable) -> Void
    public let visibilityFractionUpdated: Nonofirer<(CGFloat, Pefopo)>
    public let isExpandedUpdated: (Bool, Pefopo) -> Void
    
    init(
        isContentInFocus: Bool,
        contentOffset: CGFloat,
        contentTopPanels: [Retifuru<TopPanelEnvironment>],
        contentIcons: [Tenorerez],
        contentAccessoryLeftButtons: [Retifuru<Empty>],
        contentAccessoryRightButtons: [Retifuru<Empty>],
        activeContentId: AnyHashable?,
        navigateToContentId: @escaping (AnyHashable) -> Void,
        visibilityFractionUpdated: Nonofirer<(CGFloat, Pefopo)>,
        isExpandedUpdated: @escaping (Bool, Pefopo) -> Void
    ) {
        self.isContentInFocus = isContentInFocus
        self.contentOffset = contentOffset
        self.contentTopPanels = contentTopPanels
        self.contentIcons = contentIcons
        self.contentAccessoryLeftButtons = contentAccessoryLeftButtons
        self.contentAccessoryRightButtons = contentAccessoryRightButtons
        self.activeContentId = activeContentId
        self.navigateToContentId = navigateToContentId
        self.visibilityFractionUpdated = visibilityFractionUpdated
        self.isExpandedUpdated = isExpandedUpdated
    }
    
    public static func ==(lhs: Bibamagek, rhs: Bibamagek) -> Bool {
        if lhs.isContentInFocus != rhs.isContentInFocus {
            return false
        }
        if lhs.contentOffset != rhs.contentOffset {
            return false
        }
        if lhs.contentTopPanels != rhs.contentTopPanels {
            return false
        }
        if lhs.contentIcons != rhs.contentIcons {
            return false
        }
        if lhs.contentAccessoryLeftButtons != rhs.contentAccessoryLeftButtons {
            return false
        }
        if lhs.contentAccessoryRightButtons != rhs.contentAccessoryRightButtons {
            return false
        }
        if lhs.activeContentId != rhs.activeContentId {
            return false
        }
        if lhs.visibilityFractionUpdated !== rhs.visibilityFractionUpdated {
            return false
        }
        
        return true
    }
}

public struct Mesefad {
    public var topPanelHeight: CGFloat
    public var scrollingPanelOffsetToTopEdge: CGFloat
    
    public init(topPanelHeight: CGFloat, scrollingPanelOffsetToTopEdge: CGFloat) {
        self.topPanelHeight = topPanelHeight
        self.scrollingPanelOffsetToTopEdge = scrollingPanelOffsetToTopEdge
    }
}

public final class Bunikizo {
    public init() {
    }
}

public enum Gipogeb {
    case hideOnScroll
    case show
    case hide
    case disable
}

public final class Tenorerez: Equatable {
    public let id: AnyHashable
    public let imageName: String
    public let title: String
    
    public init(id: AnyHashable, imageName: String, title: String) {
        self.id = id
        self.imageName = imageName
        self.title = title
    }
    
    public static func ==(lhs: Tenorerez, rhs: Tenorerez) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.id != rhs.id {
            return false
        }
        if lhs.imageName != rhs.imageName {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        return true
    }
}

public final class Zabafumu {
    public init() {
    }
}

public final class PagerComponent<ChildEnvironmentType: Equatable, TopPanelEnvironment: Equatable>: Component {
    public typealias EnvironmentType = ChildEnvironmentType
    
    public let isContentInFocus: Bool
    public let contentInsets: UIEdgeInsets
    public let contents: [Retifuru<(ChildEnvironmentType, Kikibafub)>]
    public let contentTopPanels: [Retifuru<TopPanelEnvironment>]
    public let contentIcons: [Tenorerez]
    public let contentAccessoryLeftButtons:[Retifuru<Empty>]
    public let contentAccessoryRightButtons:[Retifuru<Empty>]
    public let defaultId: AnyHashable?
    public let contentBackground: Komitema<Empty>?
    public let topPanel: Komitema<Bibamagek<TopPanelEnvironment>>?
    public let externalTopPanelContainer: Vekofuv?
    public let bottomPanel: Komitema<Bibamagek<TopPanelEnvironment>>?
    public let externalBottomPanelContainer: Vekofuv?
    public let externalTintMaskContainer: UIView?
    public let panelStateUpdated: ((Mesefad, Pefopo) -> Void)?
    public let isTopPanelExpandedUpdated: (Bool, Pefopo) -> Void
    public let isTopPanelHiddenUpdated: (Bool, Pefopo) -> Void
    public let contentIdUpdated: (AnyHashable) -> Void
    public let panelHideBehavior: Gipogeb
    public let clipContentToTopPanel: Bool
    public let isExpanded: Bool
    
    public init(
        isContentInFocus: Bool,
        contentInsets: UIEdgeInsets,
        contents: [Retifuru<(ChildEnvironmentType, Kikibafub)>],
        contentTopPanels: [Retifuru<TopPanelEnvironment>],
        contentIcons: [Tenorerez],
        contentAccessoryLeftButtons: [Retifuru<Empty>],
        contentAccessoryRightButtons: [Retifuru<Empty>],
        defaultId: AnyHashable?,
        contentBackground: Komitema<Empty>?,
        topPanel: Komitema<Bibamagek<TopPanelEnvironment>>?,
        externalTopPanelContainer: Vekofuv?,
        bottomPanel: Komitema<Bibamagek<TopPanelEnvironment>>?,
        externalBottomPanelContainer: Vekofuv?,
        externalTintMaskContainer: UIView?,
        panelStateUpdated: ((Mesefad, Pefopo) -> Void)?,
        isTopPanelExpandedUpdated: @escaping (Bool, Pefopo) -> Void,
        isTopPanelHiddenUpdated: @escaping (Bool, Pefopo) -> Void,
        contentIdUpdated: @escaping (AnyHashable) -> Void,
        panelHideBehavior: Gipogeb,
        clipContentToTopPanel: Bool,
        isExpanded: Bool
    ) {
        self.isContentInFocus = isContentInFocus
        self.contentInsets = contentInsets
        self.contents = contents
        self.contentTopPanels = contentTopPanels
        self.contentIcons = contentIcons
        self.contentAccessoryLeftButtons = contentAccessoryLeftButtons
        self.contentAccessoryRightButtons = contentAccessoryRightButtons
        self.defaultId = defaultId
        self.contentBackground = contentBackground
        self.topPanel = topPanel
        self.externalTopPanelContainer = externalTopPanelContainer
        self.bottomPanel = bottomPanel
        self.externalBottomPanelContainer = externalBottomPanelContainer
        self.externalTintMaskContainer = externalTintMaskContainer
        self.panelStateUpdated = panelStateUpdated
        self.isTopPanelExpandedUpdated = isTopPanelExpandedUpdated
        self.isTopPanelHiddenUpdated = isTopPanelHiddenUpdated
        self.contentIdUpdated = contentIdUpdated
        self.panelHideBehavior = panelHideBehavior
        self.clipContentToTopPanel = clipContentToTopPanel
        self.isExpanded = isExpanded
    }
    
    public static func ==(lhs: PagerComponent, rhs: PagerComponent) -> Bool {
        if lhs.isContentInFocus != rhs.isContentInFocus {
            return false
        }
        if lhs.contentInsets != rhs.contentInsets {
            return false
        }
        if lhs.contents != rhs.contents {
            return false
        }
        if lhs.contentTopPanels != rhs.contentTopPanels {
            return false
        }
        if lhs.contentIcons != rhs.contentIcons {
            return false
        }
        if lhs.defaultId != rhs.defaultId {
            return false
        }
        if lhs.contentBackground != rhs.contentBackground {
            return false
        }
        if lhs.topPanel != rhs.topPanel {
            return false
        }
        if lhs.externalTopPanelContainer !== rhs.externalTopPanelContainer {
            return false
        }
        if lhs.bottomPanel != rhs.bottomPanel {
            return false
        }
        if lhs.externalBottomPanelContainer !== rhs.externalBottomPanelContainer {
            return false
        }
        if lhs.externalTintMaskContainer !== rhs.externalTintMaskContainer {
            return false
        }
        if lhs.panelHideBehavior != rhs.panelHideBehavior {
            return false
        }
        if lhs.clipContentToTopPanel != rhs.clipContentToTopPanel {
            return false
        }
        if lhs.isExpanded != rhs.isExpanded {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView, Donogekif {
        private final class ContentView {
            let view: Fusiri<(ChildEnvironmentType, Kikibafub)>
            let tintMaskContainer: UIView
            var scrollingPanelOffsetToTopEdge: CGFloat = 0.0
            var scrollingPanelOffsetToBottomEdge: CGFloat = .greatestFiniteMagnitude
            var scrollingPanelOffsetFraction: CGFloat = 0.0
            var wantsExclusiveMode: Bool = false
            let scrollToTop = Nonofirer<Void>()
                                            
            init(view: Fusiri<(ChildEnvironmentType, Kikibafub)>) {
                self.view = view
                self.tintMaskContainer = UIView()
            }
        }
        
        private final class Liduben: Zopabe, Sazabinem {
        }
        
        private struct Kepufipen {
            var fraction: CGFloat = 0.0
            var nextIndex: Int? = nil
        }
        
        private var contentClippingView: UIView
        private var contentViews: [AnyHashable: ContentView] = [:]
        private var contentBackgroundView: Fusiri<Empty>?
        private let topPanelVisibilityFractionUpdated = Nonofirer<(CGFloat, Pefopo)>()
        private var topPanelView: Fusiri<Bibamagek<TopPanelEnvironment>>?
        private let bottomPanelVisibilityFractionUpdated = Nonofirer<(CGFloat, Pefopo)>()
        private var bottomPanelView: Fusiri<Bibamagek<TopPanelEnvironment>>?
        
        private var topPanelHeight: CGFloat?
        private var bottomPanelHeight: CGFloat?
        
        public private(set) var centralId: AnyHashable?
        private var paneTransitionGestureState: Kepufipen?
        
        private var component: PagerComponent<ChildEnvironmentType, TopPanelEnvironment>?
        private weak var state: Ritovar?
        
        private var panRecognizer: Liduben?
        
        private var isTopPanelExpanded: Bool = false
        
        public var topPanelComponentView: UIView? {
            return self.topPanelView?.componentView
        }
        
        override init(frame: CGRect) {
            self.contentClippingView = UIView()
            self.contentClippingView.clipsToBounds = true
            
            super.init(frame: frame)
            
            self.addSubview(self.contentClippingView)
            
            self.disablesInteractiveTransitionGestureRecognizer = true
            
            let panRecognizer = Liduben(target: self, action: #selector(self.panGesture(_:)))
            panRecognizer.direction = .horizontal
            self.panRecognizer = panRecognizer
            self.addGestureRecognizer(panRecognizer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        public func matches(tag: Any) -> Bool {
            if tag is Bunikizo {
                return true
            }
            
            return false
        }
        
        @objc private func panGesture(_ recognizer: UIPanGestureRecognizer) {
            switch recognizer.state {
            case .began:
                self.paneTransitionGestureState = Kepufipen()
            case .changed:
                if let centralId = self.centralId, let component = self.component, let centralIndex = component.contents.firstIndex(where: { $0.id == centralId }), let centralView = self.contentViews[centralId], !centralView.wantsExclusiveMode, var paneTransitionGestureState = self.paneTransitionGestureState, self.bounds.width > 0.0 {
                    var fraction = recognizer.translation(in: self).x / self.bounds.width
                    if centralIndex <= 0 {
                        fraction = min(0.0, fraction)
                    }
                    if centralIndex >= component.contents.count - 1 {
                        fraction = max(0.0, fraction)
                    }
                    paneTransitionGestureState.fraction = fraction
                    
                    let nextIndex: Int
                    if fraction > 0.0 {
                        nextIndex = max(0, centralIndex - 1)
                    } else {
                        nextIndex = min(component.contents.count - 1, centralIndex + 1)
                    }
                    
                    paneTransitionGestureState.nextIndex = nextIndex
                    
                    self.paneTransitionGestureState = paneTransitionGestureState
                    self.state?.updated(transition: .immediate)
                }
            case .ended, .cancelled:
                if let paneTransitionGestureState = self.paneTransitionGestureState {
                    self.paneTransitionGestureState = nil
                    
                    var updateTopPanelExpanded = false
                    
                    if paneTransitionGestureState.fraction != 0.0, let component = self.component, let centralId = self.centralId, let centralIndex = component.contents.firstIndex(where: { $0.id == centralId }) {
                        let fraction = recognizer.translation(in: self).x / self.bounds.width
                        let velocity = recognizer.velocity(in: self)
                        
                        var updatedCentralIndex = centralIndex
                        if abs(velocity.x) > 180.0 {
                            if velocity.x > 0.0 {
                                updatedCentralIndex = max(0, updatedCentralIndex - 1)
                            } else {
                                updatedCentralIndex = min(component.contents.count - 1, updatedCentralIndex + 1)
                            }
                        } else if abs(fraction) > 0.35 {
                            if fraction > 0.0 {
                                updatedCentralIndex = max(0, updatedCentralIndex - 1)
                            } else {
                                updatedCentralIndex = min(component.contents.count - 1, updatedCentralIndex + 1)
                            }
                        }
                        if updatedCentralIndex != centralIndex {
                            self.centralId = component.contents[updatedCentralIndex].id
                            
                            if self.isTopPanelExpanded {
                                updateTopPanelExpanded = true
                            }
                        }
                    }
                    
                    if updateTopPanelExpanded {
                        self.isTopPanelExpandedUpdated(isExpanded: false, transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
                    } else {
                        self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
                    }
                    if let centralId = self.centralId {
                        self.component?.contentIdUpdated(centralId)
                    }
                }
            default:
                break
            }
        }
        
        public func navigateToContentId(_ id: AnyHashable) {
            guard let centralId = self.centralId, let component = self.component, let _ = component.contents.firstIndex(where: { $0.id == centralId }), let nextIndex = component.contents.firstIndex(where: { $0.id == id }) else {
                return
            }
            
            var updateTopPanelExpanded = false
            if self.centralId != id {
                var paneTransitionGestureState = Kepufipen()
                paneTransitionGestureState.fraction = 0.0
                paneTransitionGestureState.nextIndex = nextIndex
                
                self.paneTransitionGestureState = paneTransitionGestureState
                self.state?.updated(transition: .immediate)
                
                self.paneTransitionGestureState = nil
                
                /*paneTransitionGestureState.fraction = 1.0
                
                self.paneTransitionGestureState = paneTransitionGestureState
                self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))*/
                
                self.centralId = id
                
                if self.isTopPanelExpanded {
                    updateTopPanelExpanded = true
                }
            } else {
                self.contentViews[id]?.scrollToTop.invoke(Void())
            }
            
            if updateTopPanelExpanded {
                self.isTopPanelExpandedUpdated(isExpanded: false, transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
            } else {
                self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
            }
            self.component?.contentIdUpdated(id)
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
            return result
        }
        
        func update(component: PagerComponent<ChildEnvironmentType, TopPanelEnvironment>, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let previousPanelHideBehavior = self.component?.panelHideBehavior
            
            var panelStateTransition = transition
            if let previousPanelHideBehavior = previousPanelHideBehavior, previousPanelHideBehavior != component.panelHideBehavior, panelStateTransition.animation.isImmediate {
                panelStateTransition = Pefopo(animation: .curve(duration: 0.3, curve: .spring))
            }
            
            self.component = component
            self.state = state
            
            let navigateToContentId: (AnyHashable) -> Void = { [weak self] id in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.navigateToContentId(id)
            }
            
            var centralId: AnyHashable?
            if let current = self.centralId {
                if component.contents.contains(where: { $0.id == current }) {
                    centralId = current
                }
            }
            if centralId == nil {
                if let defaultId = component.defaultId {
                    if component.contents.contains(where: { $0.id == defaultId }) {
                        centralId = defaultId
                    }
                }
                if centralId == nil {
                    centralId = component.contents.first?.id
                }
            }
            
            if self.centralId != centralId {
                self.centralId = centralId
            }
            
            let contentSize = CGSize(width: availableSize.width, height: availableSize.height)
            var contentInsets = component.contentInsets
            contentInsets.bottom = 0.0
            var contentInsetTopPanelValue: CGFloat = 0.0
            
            var scrollingPanelOffsetFraction: CGFloat
            if let centralId = centralId, let centralContentView = self.contentViews[centralId], centralContentView.wantsExclusiveMode {
                scrollingPanelOffsetFraction = 1.0
            } else if case .show = component.panelHideBehavior {
                scrollingPanelOffsetFraction = 0.0
            } else if let centralId = centralId, let centralContentView = self.contentViews[centralId] {
                scrollingPanelOffsetFraction = centralContentView.scrollingPanelOffsetFraction
            } else {
                scrollingPanelOffsetFraction = 0.0
            }
            
            var scrollingPanelOffsetToTopEdge: CGFloat = 0.0
            if let centralId = centralId, let centralContentView = self.contentViews[centralId] {
                scrollingPanelOffsetToTopEdge = centralContentView.scrollingPanelOffsetToTopEdge
            }
            
            var topPanelVisibility: CGFloat = 1.0
            if let centralId = centralId, let index = component.contents.firstIndex(where: { $0.id == centralId }) {
                if let paneTransitionGestureState = self.paneTransitionGestureState {
                    var nextIndex: Int
                    if paneTransitionGestureState.fraction > 0.0 {
                        nextIndex = max(0, index - 1)
                    } else {
                        nextIndex = min(component.contents.count - 1, index + 1)
                    }
                    if let nextIndexValue = paneTransitionGestureState.nextIndex {
                        nextIndex = nextIndexValue
                    }
                    
                    let nextId = component.contents[nextIndex].id
                    
                    var centralPanelFraction: CGFloat = 1.0
                    if !component.contentTopPanels.contains(where: { $0.id == centralId }) {
                        centralPanelFraction = 0.0
                    }
                    var nextPanelFraction: CGFloat = 1.0
                    if !component.contentTopPanels.contains(where: { $0.id == nextId }) {
                        nextPanelFraction = 0.0
                    }
                    
                    topPanelVisibility = centralPanelFraction * (1.0 - abs(paneTransitionGestureState.fraction)) + nextPanelFraction * abs(paneTransitionGestureState.fraction)
                } else {
                    if !component.contentTopPanels.contains(where: { $0.id == centralId }) {
                        topPanelVisibility = 0.0
                    }
                }
            }
            
            if case .disable = component.panelHideBehavior {
                topPanelVisibility = 0.0
            }
            
            var topPanelHeight: CGFloat = 0.0
            if let topPanel = component.topPanel {
                let effectiveTopPanelOffsetFraction = scrollingPanelOffsetFraction
                
                let topPanelView: Fusiri<Bibamagek<TopPanelEnvironment>>
                var topPanelTransition = panelStateTransition
                if let current = self.topPanelView {
                    topPanelView = current
                } else {
                    topPanelTransition = .immediate
                    topPanelView = Fusiri<Bibamagek<TopPanelEnvironment>>()
                    self.topPanelView = topPanelView
                }
                
                let topPanelSuperview = component.externalTopPanelContainer ?? self
                if topPanelView.superview !== topPanelSuperview {
                    topPanelSuperview.addSubview(topPanelView)
                }
                
                var effectivePanelActiveContentId = centralId
                if let centralId = centralId, !component.contentTopPanels.contains(where: { $0.id == centralId }) {
                    effectivePanelActiveContentId = component.contentTopPanels.first?.id
                }
                
                let topPanelSize = topPanelView.update(
                    transition: topPanelTransition,
                    component: topPanel,
                    environment: {
                        Bibamagek(
                            isContentInFocus: component.isContentInFocus,
                            contentOffset: 0.0,
                            contentTopPanels: component.contentTopPanels,
                            contentIcons: [],
                            contentAccessoryLeftButtons: [],
                            contentAccessoryRightButtons: [],
                            activeContentId: effectivePanelActiveContentId,
                            navigateToContentId: navigateToContentId,
                            visibilityFractionUpdated: self.topPanelVisibilityFractionUpdated,
                            isExpandedUpdated: { [weak self] isExpanded, transition in
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.isTopPanelExpandedUpdated(isExpanded: isExpanded, transition: transition)
                            }
                        )
                    },
                    containerSize: availableSize
                )
                
                self.topPanelHeight = topPanelSize.height
                
                var topPanelOffset = topPanelSize.height * effectiveTopPanelOffsetFraction
                
                topPanelOffset = min(topPanelSize.height, topPanelOffset + topPanelSize.height * (1.0 - topPanelVisibility))
                
                var topPanelVisibilityFraction: CGFloat = 1.0 - effectiveTopPanelOffsetFraction
                switch component.panelHideBehavior {
                case .hide, .disable:
                    topPanelVisibilityFraction = 0.0
                case .show:
                    topPanelVisibilityFraction = 1.0
                case .hideOnScroll:
                    break
                }
                topPanelVisibilityFraction *= topPanelVisibility
                
                self.topPanelVisibilityFractionUpdated.invoke((topPanelVisibilityFraction, topPanelTransition))
                
                topPanelHeight = max(0.0, topPanelSize.height - topPanelOffset)
                
                if case .hide = component.panelHideBehavior {
                    topPanelOffset = topPanelSize.height
                } else if case .disable = component.panelHideBehavior {
                    topPanelOffset = topPanelSize.height
                }
                
                if let topPanelView = topPanelView.componentView as? Mebilobut {
                    if let externalTintMaskContainer = component.externalTintMaskContainer, topPanelView.tintContentMask.superview == nil {
                        externalTintMaskContainer.addSubview(topPanelView.tintContentMask)
                    }
                }
                
                if component.externalTopPanelContainer != nil {
                    var visibleTopPanelHeight = max(0.0, topPanelSize.height - topPanelOffset)
                    if case .hide = component.panelHideBehavior {
                        visibleTopPanelHeight = 0.0
                    } else if case .disable = component.panelHideBehavior {
                        visibleTopPanelHeight = 0.0
                    }
                    let topPanelFrame = CGRect(origin: CGPoint(), size: CGSize(width: topPanelSize.width, height: visibleTopPanelHeight))
                    panelStateTransition.setFrame(view: topPanelView, frame: topPanelFrame)
                    if let topPanelView = topPanelView.componentView as? Mebilobut {
                        panelStateTransition.setFrame(view: topPanelView.tintContentMask, frame: topPanelFrame)
                    }
                    
                    panelStateTransition.setFrame(view: self.contentClippingView, frame: CGRect(origin: .zero, size: contentSize))
                    panelStateTransition.setBounds(view: self.contentClippingView, bounds: CGRect(origin: .zero, size: contentSize))
                } else {
                    let topPanelFrame = CGRect(origin: CGPoint(x: 0.0, y: -topPanelOffset), size: topPanelSize)
                    panelStateTransition.setFrame(view: topPanelView, frame: topPanelFrame)
                    if let topPanelView = topPanelView.componentView as? Mebilobut {
                        panelStateTransition.setFrame(view: topPanelView.tintContentMask, frame: topPanelFrame)
                    }
                    
                    let clippingOffset: CGFloat = component.clipContentToTopPanel ? topPanelSize.height - topPanelOffset : 0.0
                    panelStateTransition.setFrame(view: self.contentClippingView, frame: CGRect(origin: CGPoint(x: 0.0, y: clippingOffset), size: contentSize))
                    panelStateTransition.setBounds(view: self.contentClippingView, bounds: CGRect(origin: CGPoint(x: 0.0, y: clippingOffset), size: contentSize))
                }
                
                contentInsetTopPanelValue = topPanelSize.height
                contentInsets.top += topPanelSize.height
            } else {
                if let topPanelView = self.topPanelView {
                    self.topPanelView = nil
                    
                    topPanelView.removeFromSuperview()
                }
                
                self.topPanelHeight = 0.0
            }
            
            var bottomPanelOffset: CGFloat = 0.0
            var bottomPanelHeight: CGFloat = 0.0
            if let bottomPanel = component.bottomPanel {
                let bottomPanelView: Fusiri<Bibamagek<TopPanelEnvironment>>
                var bottomPanelTransition = panelStateTransition
                if let current = self.bottomPanelView {
                    bottomPanelView = current
                } else {
                    bottomPanelTransition = .immediate
                    bottomPanelView = Fusiri<Bibamagek<TopPanelEnvironment>>()
                    self.bottomPanelView = bottomPanelView
                }
                
                let bottomPanelSuperview = component.externalBottomPanelContainer ?? self
                if bottomPanelView.superview !== bottomPanelSuperview {
                    bottomPanelSuperview.addSubview(bottomPanelView)
                }
                
                let bottomPanelSize = bottomPanelView.update(
                    transition: bottomPanelTransition,
                    component: bottomPanel,
                    environment: {
                        Bibamagek<TopPanelEnvironment>(
                            isContentInFocus: component.isContentInFocus,
                            contentOffset: 0.0,
                            contentTopPanels: [],
                            contentIcons: component.contentIcons,
                            contentAccessoryLeftButtons: component.contentAccessoryLeftButtons,
                            contentAccessoryRightButtons: component.contentAccessoryRightButtons,
                            activeContentId: centralId,
                            navigateToContentId: navigateToContentId,
                            visibilityFractionUpdated: self.bottomPanelVisibilityFractionUpdated,
                            isExpandedUpdated: { _, _ in
                            }
                        )
                    },
                    containerSize: availableSize
                )
                
                self.bottomPanelHeight = bottomPanelSize.height
                
                bottomPanelOffset = bottomPanelSize.height * scrollingPanelOffsetFraction
                if case .hide = component.panelHideBehavior {
                    bottomPanelOffset = bottomPanelSize.height
                } else if case .disable = component.panelHideBehavior {
                    bottomPanelOffset = bottomPanelSize.height
                }
                
                let bottomPanelFrame = CGRect(origin: CGPoint(x: 0.0, y: availableSize.height - bottomPanelSize.height + bottomPanelOffset), size: bottomPanelSize)
                
                panelStateTransition.setFrame(view: bottomPanelView, frame: bottomPanelFrame)
                
                if let externalTintMaskContainer = component.externalTintMaskContainer, let bottomPanelView = bottomPanelView.componentView as? Mebilobut {
                    if bottomPanelView.tintContentMask !== externalTintMaskContainer {
                        externalTintMaskContainer.addSubview(bottomPanelView.tintContentMask)
                    }
                    panelStateTransition.setFrame(view: bottomPanelView.tintContentMask, frame: bottomPanelFrame)
                }
                
                contentInsets.bottom += bottomPanelSize.height
                bottomPanelHeight = max(0.0, bottomPanelSize.height - bottomPanelOffset)
            } else {
                if let bottomPanelView = self.bottomPanelView {
                    self.bottomPanelView = nil
                    
                    bottomPanelView.removeFromSuperview()
                    if let bottomPanelView = bottomPanelView.componentView as? Mebilobut {
                        bottomPanelView.tintContentMask.removeFromSuperview()
                    }
                }
                
                self.bottomPanelHeight = 0.0
                
                contentInsets.bottom = component.contentInsets.bottom
            }
            
            contentInsets.top *= topPanelVisibility
            
            let effectiveTopPanelHeight: CGFloat
            switch component.panelHideBehavior {
            case .hide, .disable:
                effectiveTopPanelHeight = 0.0
            case .show, .hideOnScroll:
                if component.externalTopPanelContainer != nil {
                    effectiveTopPanelHeight = component.isExpanded ? 0.0 : topPanelHeight
                } else {
                    effectiveTopPanelHeight = 0.0
                }
            }
            
            let backgroundFrame = CGRect(origin: CGPoint(x: 0.0, y: effectiveTopPanelHeight), size: CGSize(width: availableSize.width, height: availableSize.height - effectiveTopPanelHeight + bottomPanelOffset))
            if let contentBackground = component.contentBackground {
                let contentBackgroundView: Fusiri<Empty>
                var contentBackgroundTransition = panelStateTransition
                if let current = self.contentBackgroundView {
                    contentBackgroundView = current
                } else {
                    contentBackgroundTransition = .immediate
                    contentBackgroundView = Fusiri<Empty>()
                    self.contentBackgroundView = contentBackgroundView
                    self.contentClippingView.insertSubview(contentBackgroundView, at: 0)
                }
                let _ = contentBackgroundView.update(
                    transition: contentBackgroundTransition,
                    component: contentBackground,
                    environment: {},
                    containerSize: backgroundFrame.size
                )
                contentBackgroundTransition.setFrame(view: contentBackgroundView, frame: backgroundFrame)
            } else {
                if let contentBackgroundView = self.contentBackgroundView {
                    self.contentBackgroundView = nil
                    contentBackgroundView.removeFromSuperview()
                }
            }

            var validIds: [AnyHashable] = []
            if let centralId = self.centralId, let centralIndex = component.contents.firstIndex(where: { $0.id == centralId }) {
                var referenceFrames: [AnyHashable: CGRect] = [:]
                if case .none = transition.animation {
                } else {
                    for (id, contentView) in self.contentViews {
                        referenceFrames[id] = contentView.view.frame
                    }
                }
                
                for index in 0 ..< component.contents.count {
                    let indexOffset = index - centralIndex
                    let clippedIndexOffset = max(-1, min(1, indexOffset))
                    var checkingContentFrame = CGRect(origin: CGPoint(x: contentSize.width * CGFloat(indexOffset), y: 0.0), size: contentSize)
                    var contentFrame = CGRect(origin: CGPoint(x: contentSize.width * CGFloat(clippedIndexOffset), y: 0.0), size: contentSize)
                    
                    var isInBounds = CGRect(origin: CGPoint(), size: availableSize).intersects(checkingContentFrame)
                    if let paneTransitionGestureState = self.paneTransitionGestureState {
                        checkingContentFrame.origin.x += paneTransitionGestureState.fraction * availableSize.width
                        contentFrame.origin.x += paneTransitionGestureState.fraction * availableSize.width
                        if let nextIndex = paneTransitionGestureState.nextIndex, nextIndex == index {
                            isInBounds = true
                        }
                    }
                    let content = component.contents[index]
                    
                    var isPartOfTransition = false
                    if case .none = transition.animation {
                    } else if self.contentViews[content.id] != nil {
                        isPartOfTransition = true
                    }
                    
                    if isInBounds || isPartOfTransition || content.id == centralId {
                        let id = content.id
                        validIds.append(content.id)
                        
                        var wasAdded = false
                        var contentTransition = transition
                        let contentView: ContentView
                        if let current = self.contentViews[content.id] {
                            contentView = current
                        } else {
                            wasAdded = true
                            contentView = ContentView(view: Fusiri<(ChildEnvironmentType, Kikibafub)>())
                            contentTransition = transition.withAnimation(.none)
                            self.contentViews[content.id] = contentView
                            if let contentBackgroundView = self.contentBackgroundView {
                                self.contentClippingView.insertSubview(contentView.view, aboveSubview: contentBackgroundView)
                            } else {
                                self.contentClippingView.insertSubview(contentView.view, at: 0)
                            }
                            if let externalTintMaskContainer = component.externalTintMaskContainer {
                                externalTintMaskContainer.addSubview(contentView.tintMaskContainer)
                            }
                        }
                        
                        let childContentInsets = contentInsets
                        if contentView.wantsExclusiveMode {
                            let _ = contentInsetTopPanelValue
                            //childContentInsets.top -= contentInsetTopPanelValue
                        }
                        
                        let pagerChildEnvironment = Kikibafub(
                            containerInsets: childContentInsets,
                            onChildScrollingUpdate: { [weak self] update in
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.onChildScrollingUpdate(id: id, update: update)
                            },
                            onWantsExclusiveModeUpdated: { [weak self] wantsExclusiveMode in
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.onChildWantsExclusiveModeUpdated(id: id, wantsExclusiveMode: wantsExclusiveMode)
                            },
                            scrollToTop: contentView.scrollToTop
                        )
                        
                        var forceUpdate = false
                        if let _ = transition.userData(Zabafumu.self) {
                            forceUpdate = true
                        }
                        let _ = contentView.view.update(
                            transition: contentTransition,
                            component: content.component,
                            environment: {
                                environment[ChildEnvironmentType.self]
                                pagerChildEnvironment
                            },
                            forceUpdate: forceUpdate,
                            containerSize: contentFrame.size
                        )
                        
                        if wasAdded {
                            if case .none = transition.animation {
                                contentView.view.frame = contentFrame
                                contentView.tintMaskContainer.frame = contentFrame
                            } else {
                                var referenceDirectionIsRight: Bool?
                                for (previousId, previousFrame) in referenceFrames {
                                    if let previousIndex = component.contents.firstIndex(where: { $0.id == previousId }) {
                                        if previousFrame.minX == 0.0 {
                                            if previousIndex < index {
                                                referenceDirectionIsRight = true
                                            } else {
                                                referenceDirectionIsRight = false
                                            }
                                            break
                                        }
                                    }
                                }
                                if let referenceDirectionIsRight = referenceDirectionIsRight {
                                    contentView.view.frame = contentFrame.offsetBy(dx: referenceDirectionIsRight ? contentFrame.width : (-contentFrame.width), dy: 0.0)
                                    contentView.tintMaskContainer.frame = contentView.view.frame
                                    transition.setFrame(view: contentView.view, frame: contentFrame, completion: { [weak self] completed in
                                        if completed && !isInBounds && isPartOfTransition {
                                            DispatchQueue.main.async {
                                                self?.state?.updated(transition: .immediate)
                                            }
                                        }
                                    })
                                    transition.setFrame(view: contentView.tintMaskContainer, frame: contentFrame)
                                } else {
                                    contentView.view.frame = contentFrame
                                }
                            }
                        } else {
                            transition.setFrame(view: contentView.view, frame: contentFrame, completion: { [weak self] completed in
                                if completed && !isInBounds && isPartOfTransition {
                                    DispatchQueue.main.async {
                                        self?.state?.updated(transition: .immediate)
                                    }
                                }
                            })
                            transition.setFrame(view: contentView.tintMaskContainer, frame: contentFrame)
                        }
                        
                        let _ = bottomPanelHeight
                        if let contentViewWithBackground = contentView.view.componentView as? Ranomod {
                            contentViewWithBackground.pagerUpdateBackground(backgroundFrame: CGRect(origin: CGPoint(), size: CGSize(width: backgroundFrame.width, height: availableSize.height)), topPanelHeight: topPanelHeight, bottomPanelHeight: 0.0, externalTintMaskContainer: component.externalTintMaskContainer == nil ? nil : contentView.tintMaskContainer, transition: contentTransition)
                        }
                    }
                }
            }
            
            var removedIds: [AnyHashable] = []
            for (id, _) in self.contentViews {
                if !validIds.contains(id) {
                    removedIds.append(id)
                }
            }
            for id in removedIds {
                if let contentView = self.contentViews.removeValue(forKey: id) {
                    contentView.view.removeFromSuperview()
                    contentView.tintMaskContainer.removeFromSuperview()
                }
            }
            
            if let panelStateUpdated = component.panelStateUpdated {
                panelStateUpdated(
                    Mesefad(
                        topPanelHeight: topPanelHeight,
                        scrollingPanelOffsetToTopEdge: scrollingPanelOffsetToTopEdge
                    ),
                    panelStateTransition
                )
            }
            
            return availableSize
        }
        
        private func onChildScrollingUpdate(id: AnyHashable, update: Kikibafub.Kagokodu) {
            guard let contentView = self.contentViews[id] else {
                return
            }
            
            var offsetDelta: CGFloat?
            offsetDelta = (update.absoluteOffsetToTopEdge ?? 0.0) - contentView.scrollingPanelOffsetToTopEdge
            if update.isReset {
                offsetDelta = 0.0
            }
            
            contentView.scrollingPanelOffsetToTopEdge = update.absoluteOffsetToTopEdge ?? 0.0
            contentView.scrollingPanelOffsetToBottomEdge = update.absoluteOffsetToBottomEdge ?? .greatestFiniteMagnitude
            
            if let topPanelHeight = self.topPanelHeight, let bottomPanelHeight = self.bottomPanelHeight {
                var scrollingPanelOffsetFraction = contentView.scrollingPanelOffsetFraction
                
                if topPanelHeight > 0.0, let offsetDelta = offsetDelta {
                    let fractionDelta = -offsetDelta / topPanelHeight
                    scrollingPanelOffsetFraction = max(0.0, min(1.0, contentView.scrollingPanelOffsetFraction - fractionDelta))
                }
                
                if bottomPanelHeight > 0.0 && contentView.scrollingPanelOffsetToBottomEdge < bottomPanelHeight {
                    scrollingPanelOffsetFraction = min(scrollingPanelOffsetFraction, contentView.scrollingPanelOffsetToBottomEdge / bottomPanelHeight)
                } else if topPanelHeight > 0.0 && contentView.scrollingPanelOffsetToTopEdge < topPanelHeight {
                    scrollingPanelOffsetFraction = min(scrollingPanelOffsetFraction, contentView.scrollingPanelOffsetToTopEdge / topPanelHeight)
                }
                
                var transition = update.transition
                if !update.isInteracting {
                    if scrollingPanelOffsetFraction < 0.5 {
                        scrollingPanelOffsetFraction = 0.0
                    } else {
                        scrollingPanelOffsetFraction = 1.0
                    }
                    if case .none = transition.animation {
                    } else {
                        transition = transition.withAnimation(.curve(duration: 0.25, curve: .easeInOut))
                    }
                }
                
                if scrollingPanelOffsetFraction != contentView.scrollingPanelOffsetFraction {
                    contentView.scrollingPanelOffsetFraction = scrollingPanelOffsetFraction
                    self.state?.updated(transition: transition)
                }
                
                if self.isTopPanelExpanded {
                    self.isTopPanelExpanded = false
                    self.component?.isTopPanelExpandedUpdated(self.isTopPanelExpanded, Pefopo(animation: .curve(duration: 0.25, curve: .easeInOut)))
                }
            }
        }
        
        private func onChildWantsExclusiveModeUpdated(id: AnyHashable, wantsExclusiveMode: Bool) {
            guard let contentView = self.contentViews[id] else {
                return
            }
            
            if contentView.wantsExclusiveMode != wantsExclusiveMode {
                contentView.wantsExclusiveMode = wantsExclusiveMode
                //self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
                self.component?.isTopPanelHiddenUpdated(wantsExclusiveMode, Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
            }
        }
        
        private func isTopPanelExpandedUpdated(isExpanded: Bool, transition: Pefopo) {
            if self.isTopPanelExpanded == isExpanded {
                return
            }
            self.isTopPanelExpanded = isExpanded
            
            self.component?.isTopPanelExpandedUpdated(self.isTopPanelExpanded, transition)
        }
        
        public func collapseTopPanel() {
            if !self.isTopPanelExpanded {
                return
            }
            
            self.isTopPanelExpandedUpdated(isExpanded: false, transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
        }
        
        public func revealHiddenPanels() {
            guard let component = self.component else {
                return
            }
            guard case .hideOnScroll = component.panelHideBehavior else {
                return
            }
            guard let centralId = self.centralId, let contentView = self.contentViews[centralId] else {
                return
            }
            guard !contentView.wantsExclusiveMode else {
                return
            }
            guard contentView.scrollingPanelOffsetFraction != 0.0 else {
                return
            }
            
            contentView.scrollingPanelOffsetFraction = 0.0
            self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.25, curve: .easeInOut)))
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
