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
import TlkKernel
import Derukup
import Vulusefe
import Zezepati
import Tevilun
import Dedopageb

private let avatarFont = avatarPlaceholderFont(size: 15.0)

func cancelContextGestures(view: UIView) {
    if let gestureRecognizers = view.gestureRecognizers {
        for gesture in gestureRecognizers {
            if let gesture = gesture as? Sazopa {
                gesture.cancel()
            }
        }
    }
    for subview in view.subviews {
        cancelContextGestures(view: subview)
    }
}

private final class PeerListItemComponent: Component {
    enum Kodozi: Equatable {
        case none
        case editing(isSelected: Bool)
    }
    
    let context: AccountContext
    let theme: Totetudes
    let sideInset: CGFloat
    let title: String
    let peer: Borusedu?
    let label: String
    let selectionState: Kodozi
    let hasNext: Bool
    let action: (Borusedu) -> Void
    let contextAction: (Borusedu, Pagemo, Sazopa?) -> Void
    
    init(
        context: AccountContext,
        theme: Totetudes,
        sideInset: CGFloat,
        title: String,
        peer: Borusedu?,
        label: String,
        selectionState: Kodozi,
        hasNext: Bool,
        action: @escaping (Borusedu) -> Void,
        contextAction: @escaping (Borusedu, Pagemo, Sazopa?) -> Void
    ) {
        self.context = context
        self.theme = theme
        self.sideInset = sideInset
        self.title = title
        self.peer = peer
        self.label = label
        self.selectionState = selectionState
        self.hasNext = hasNext
        self.action = action
        self.contextAction = contextAction
    }
    
    static func ==(lhs: PeerListItemComponent, rhs: PeerListItemComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.sideInset != rhs.sideInset {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.label != rhs.label {
            return false
        }
        if lhs.selectionState != rhs.selectionState {
            return false
        }
        if lhs.hasNext != rhs.hasNext {
            return false
        }
        return true
    }
    
    final class Zezivadut: Varagusil {
        private let extractedContainerView: Pagemo
        private let containerButton: Gumival
        
        private let title = Giludokuf<Empty>()
        private let label = Giludokuf<Empty>()
        private let separatorLayer: Pevomuga
        private let avatarNode: AvatarNode
        
        private var checkLayer: Zefezosov?
        
        private var isExtractedToContextMenu: Bool = false
        
        private var highlightBackgroundFrame: CGRect?
        private var highlightBackgroundLayer: Pevomuga?
        
        private var component: PeerListItemComponent?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.separatorLayer = Pevomuga()
            
            self.extractedContainerView = Pagemo()
            self.containerButton = Gumival()
            
            self.avatarNode = AvatarNode(font: avatarFont)
            self.avatarNode.isLayerBacked = true
            
            super.init(frame: frame)
            
            self.layer.addSublayer(self.separatorLayer)
            
            self.addSubview(self.extractedContainerView)
            self.targetViewForActivationProgress = self.extractedContainerView.contentView
            
            self.extractedContainerView.contentView.addSubview(self.containerButton)
            
            self.containerButton.layer.addSublayer(self.avatarNode.layer)
            
            self.extractedContainerView.isExtractedToContextPreviewUpdated = { [weak self] value in
                guard let self, let component = self.component else {
                    return
                }
                self.containerButton.clipsToBounds = value
                self.containerButton.backgroundColor = value ? component.theme.list.plainBackgroundColor : nil
                self.containerButton.layer.cornerRadius = value ? 10.0 : 0.0
            }
            self.extractedContainerView.willUpdateIsExtractedToContextPreview = { [weak self] value, transition in
                guard let self else {
                    return
                }
                self.isExtractedToContextMenu = value
                
                let mappedTransition: Pefopo
                if value {
                    mappedTransition = Pefopo(transition)
                } else {
                    mappedTransition = Pefopo(animation: .curve(duration: 0.2, curve: .easeInOut))
                }
                self.state?.updated(transition: mappedTransition)
            }
            
            self.containerButton.highligthedChanged = { [weak self] isHighlighted in
                guard let self, let component = self.component, let highlightBackgroundFrame = self.highlightBackgroundFrame else {
                    return
                }
                
                if isHighlighted, case .none = component.selectionState {
                    self.superview?.bringSubviewToFront(self)
                    
                    let highlightBackgroundLayer: Pevomuga
                    if let current = self.highlightBackgroundLayer {
                        highlightBackgroundLayer = current
                    } else {
                        highlightBackgroundLayer = Pevomuga()
                        self.highlightBackgroundLayer = highlightBackgroundLayer
                        self.layer.insertSublayer(highlightBackgroundLayer, above: self.separatorLayer)
                        highlightBackgroundLayer.backgroundColor = component.theme.list.itemHighlightedBackgroundColor.cgColor
                    }
                    highlightBackgroundLayer.frame = highlightBackgroundFrame
                    highlightBackgroundLayer.opacity = 1.0
                } else {
                    if let highlightBackgroundLayer = self.highlightBackgroundLayer {
                        self.highlightBackgroundLayer = nil
                        highlightBackgroundLayer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { [weak highlightBackgroundLayer] _ in
                            highlightBackgroundLayer?.removeFromSuperlayer()
                        })
                    }
                }
            }
            self.containerButton.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            
            self.activated = { [weak self] gesture, _ in
                guard let self, let component = self.component, let peer = component.peer else {
                    gesture.cancel()
                    return
                }
                component.contextAction(peer, self.extractedContainerView, gesture)
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            guard let component = self.component, let peer = component.peer else {
                return
            }
            component.action(peer)
        }
        
        private var moreAccessibilityAction: UIAccessibilityCustomAction?
        
        func update(component: PeerListItemComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme
            
            var hasSelectionUpdated = false
            if let previousComponent = self.component {
                switch previousComponent.selectionState {
                case .none:
                    if case .none = component.selectionState {
                    } else {
                        hasSelectionUpdated = true
                    }
                case .editing:
                    if case .editing = component.selectionState {
                    } else {
                        hasSelectionUpdated = true
                    }
                }
            }
            
            self.component = component
            self.state = state
            
            let contextInset: CGFloat = self.isExtractedToContextMenu ? 12.0 : 0.0
            
            // VoiceOver: the row is one button (name, size; selected while picked in edit mode); its long-press menu
            // is the "More" custom action, offered while that gesture is on.
            self.containerButton.isAccessibilityElement = true
            self.containerButton.accessibilityLabel = component.title
            self.containerButton.accessibilityValue = component.label
            if case .editing(true) = component.selectionState {
                self.containerButton.accessibilityTraits = [.button, .selected]
            } else {
                self.containerButton.accessibilityTraits = .button
            }
            if component.peer != nil {
                if self.moreAccessibilityAction == nil {
                    // Created once per row view (the strings are read here, not on every update).
                    let title = component.context.sharedContext.currentPresentationData.with { $0 }.strings.Common_More
                    self.moreAccessibilityAction = UIAccessibilityCustomAction(name: title, actionHandler: { [weak self] _ in
                        guard let self, self.isGestureEnabled, let component = self.component, let peer = component.peer else {
                            return false
                        }
                        component.contextAction(peer, self.extractedContainerView, nil)
                        return true
                    })
                }
                self.containerButton.accessibilityCustomActions = self.moreAccessibilityAction.flatMap { [$0] }
            } else {
                self.containerButton.accessibilityCustomActions = nil
            }
            
            let height: CGFloat = 52.0
            let verticalInset: CGFloat = 1.0
            var leftInset: CGFloat = 62.0 + component.sideInset
            var avatarLeftInset: CGFloat = component.sideInset + 10.0
            
            if case let .editing(isSelected) = component.selectionState {
                leftInset += 48.0
                avatarLeftInset += 48.0
                
                let checkSize: CGFloat = 22.0
                
                let checkLayer: Zefezosov
                if let current = self.checkLayer {
                    checkLayer = current
                    if themeUpdated {
                        checkLayer.theme = Kudeta(theme: component.theme, style: .plain)
                    }
                    checkLayer.setSelected(isSelected, animated: !transition.animation.isImmediate)
                } else {
                    checkLayer = Zefezosov(theme: Kudeta(theme: component.theme, style: .plain))
                    self.checkLayer = checkLayer
                    self.containerButton.layer.addSublayer(checkLayer)
                    checkLayer.frame = CGRect(origin: CGPoint(x: -checkSize, y: floor((height - verticalInset * 2.0 - checkSize) / 2.0)), size: CGSize(width: checkSize, height: checkSize))
                    checkLayer.setSelected(isSelected, animated: false)
                    checkLayer.setNeedsDisplay()
                }
                transition.setFrame(layer: checkLayer, frame: CGRect(origin: CGPoint(x: component.sideInset + 20.0, y: floor((height - verticalInset * 2.0 - checkSize) / 2.0)), size: CGSize(width: checkSize, height: checkSize)))
            } else {
                if let checkLayer = self.checkLayer {
                    self.checkLayer = nil
                    transition.setPosition(layer: checkLayer, position: CGPoint(x: -checkLayer.bounds.width * 0.5, y: checkLayer.position.y), completion: { [weak checkLayer] _ in
                        checkLayer?.removeFromSuperlayer()
                    })
                }
            }
            
            let rightInset: CGFloat = contextInset * 2.0 + 16.0 + component.sideInset
            
            let avatarSize: CGFloat = 40.0
            
            let avatarFrame = CGRect(origin: CGPoint(x: avatarLeftInset, y: floor((height - verticalInset * 2.0 - avatarSize) / 2.0)), size: CGSize(width: avatarSize, height: avatarSize))
            if self.avatarNode.bounds.isEmpty {
                self.avatarNode.frame = avatarFrame
            } else {
                transition.setFrame(layer: self.avatarNode.layer, frame: avatarFrame)
            }
            if let peer = component.peer {
                let clipStyle: Bitotadaf
                if case let .channel(channel) = peer, channel.isForumOrMonoForum {
                    clipStyle = .roundedRect
                } else {
                    clipStyle = .round
                }
                if peer.id == component.context.account.peerId {
                    self.avatarNode.setPeer(context: component.context, theme: component.theme, peer: peer, overrideImage: .savedMessagesIcon, clipStyle: clipStyle, displayDimensions: CGSize(width: avatarSize, height: avatarSize))
                } else {
                    self.avatarNode.setPeer(context: component.context, theme: component.theme, peer: peer, clipStyle: clipStyle, displayDimensions: CGSize(width: avatarSize, height: avatarSize))
                }
            }
            
            let labelSize = self.label.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.label, font: Font.regular(17.0), textColor: component.theme.list.itemSecondaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset, height: 100.0)
            )
            
            let previousTitleFrame = self.title.view?.frame
            var previousTitleContents: UIView?
            if hasSelectionUpdated && !"".isEmpty {
                previousTitleContents = self.title.view?.snapshotView(afterScreenUpdates: false)
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.semibold(17.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - leftInset - rightInset - labelSize.width - 4.0, height: 100.0)
            )
            let titleFrame = CGRect(origin: CGPoint(x: leftInset, y: floor((height - verticalInset * 2.0 - titleSize.height) / 2.0)), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(titleView)
                }
                titleView.frame = titleFrame
                if let previousTitleFrame, previousTitleFrame.origin.x != titleFrame.origin.x {
                    transition.animatePosition(view: titleView, from: CGPoint(x: previousTitleFrame.origin.x - titleFrame.origin.x, y: 0.0), to: CGPoint(), additive: true)
                }
                
                if let previousTitleFrame, let previousTitleContents, previousTitleFrame.size != titleSize {
                    previousTitleContents.frame = CGRect(origin: previousTitleFrame.origin, size: previousTitleFrame.size)
                    self.addSubview(previousTitleContents)
                    
                    transition.setFrame(view: previousTitleContents, frame: CGRect(origin: titleFrame.origin, size: previousTitleFrame.size))
                    transition.setAlpha(view: previousTitleContents, alpha: 0.0, completion: { [weak previousTitleContents] _ in
                        previousTitleContents?.removeFromSuperview()
                    })
                    transition.animateAlpha(view: titleView, from: 0.0, to: 1.0)
                }
            }
            if let labelView = self.label.view {
                if labelView.superview == nil {
                    labelView.isUserInteractionEnabled = false
                    self.containerButton.addSubview(labelView)
                }
                transition.setFrame(view: labelView, frame: CGRect(origin: CGPoint(x: availableSize.width - rightInset - labelSize.width, y: floor((height - verticalInset * 2.0 - labelSize.height) / 2.0)), size: labelSize))
            }
            
            if themeUpdated {
                self.separatorLayer.backgroundColor = component.theme.list.itemPlainSeparatorColor.cgColor
            }
            transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: leftInset, y: height), size: CGSize(width: availableSize.width - leftInset, height: UIScreenPixel)))
            self.separatorLayer.isHidden = !component.hasNext
            
            self.highlightBackgroundFrame = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height + ((component.hasNext) ? UIScreenPixel : 0.0)))
            
            let resultBounds = CGRect(origin: CGPoint(), size: CGSize(width: availableSize.width, height: height))
            transition.setFrame(view: self.extractedContainerView, frame: resultBounds)
            transition.setFrame(view: self.extractedContainerView.contentView, frame: resultBounds)
            self.extractedContainerView.contentRect = resultBounds
            
            let containerFrame = CGRect(origin: CGPoint(x: contextInset, y: verticalInset), size: CGSize(width: availableSize.width - contextInset * 2.0, height: height - verticalInset * 2.0))
            transition.setFrame(view: self.containerButton, frame: containerFrame)
            
            return CGSize(width: availableSize.width, height: height)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Dutosani: Component {    
    typealias EnvironmentType = Fipupe
    
    final class Zepikok: Equatable {
        let peer: Borusedu
        let size: Int64
        
        init(
            peer: Borusedu,
            size: Int64
        ) {
            self.peer = peer
            self.size = size
        }
        
        static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.peer != rhs.peer {
                return false
            }
            if lhs.size != rhs.size {
                return false
            }
            return true
        }
    }
    
    final class Items: Equatable {
        let items: [Zepikok]
        
        init(items: [Zepikok]) {
            self.items = items
        }
        
        static func ==(lhs: Items, rhs: Items) -> Bool {
            if lhs === rhs {
                return true
            }
            return lhs.items == rhs.items
        }
    }
    
    let context: AccountContext
    let items: Items?
    let selectionState: Porekuro.Kodozi?
    let peerAction: (Borusedu) -> Void
    let contextAction: (Borusedu, Pagemo, Sazopa?) -> Void

    init(
        context: AccountContext,
        items: Items?,
        selectionState: Porekuro.Kodozi?,
        peerAction: @escaping (Borusedu) -> Void,
        contextAction: @escaping (Borusedu, Pagemo, Sazopa?) -> Void
    ) {
        self.context = context
        self.items = items
        self.selectionState = selectionState
        self.peerAction = peerAction
        self.contextAction = contextAction
    }
    
    static func ==(lhs: Dutosani, rhs: Dutosani) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.items != rhs.items {
            return false
        }
        if lhs.selectionState != rhs.selectionState {
            return false
        }
        return true
    }
    
    private struct Lodozegav: Equatable {
        let containerInsets: UIEdgeInsets
        let containerWidth: CGFloat
        let sideInset: CGFloat
        let rightSideInset: CGFloat
        let itemHeight: CGFloat
        let itemCount: Int

        let contentHeight: CGFloat

        init(
            containerInsets: UIEdgeInsets,
            containerWidth: CGFloat,
            sideInset: CGFloat,
            rightSideInset: CGFloat,
            itemHeight: CGFloat,
            itemCount: Int
        ) {
            self.containerInsets = containerInsets
            self.containerWidth = containerWidth
            self.sideInset = sideInset
            self.rightSideInset = rightSideInset
            self.itemHeight = itemHeight
            self.itemCount = itemCount

            self.contentHeight = containerInsets.top + containerInsets.bottom + CGFloat(itemCount) * itemHeight
        }

        func visibleItems(for rect: CGRect) -> Range<Int>? {
            let offsetRect = rect.offsetBy(dx: -self.containerInsets.left, dy: -self.containerInsets.top)
            var minVisibleRow = Int(floor((offsetRect.minY) / (self.itemHeight)))
            minVisibleRow = max(0, minVisibleRow)
            let maxVisibleRow = Int(ceil((offsetRect.maxY) / (self.itemHeight)))

            let minVisibleIndex = minVisibleRow
            let maxVisibleIndex = maxVisibleRow

            if maxVisibleIndex >= minVisibleIndex {
                return minVisibleIndex ..< (maxVisibleIndex + 1)
            } else {
                return nil
            }
        }

        func itemFrame(for index: Int) -> CGRect {
            return CGRect(origin: CGPoint(x: self.sideInset, y: self.containerInsets.top + CGFloat(index) * self.itemHeight), size: CGSize(width: self.containerWidth - self.sideInset - self.rightSideInset, height: self.itemHeight))
        }
    }
    
    private final class Tofiva: UIScrollView {
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
    }
    
    class Zezivadut: UIView, UIScrollViewDelegate {
        private let scrollView: Tofiva
        private let listBackgroundView: UIImageView
        private let listMaskView: UIImageView

        private let measureItem = Giludokuf<Empty>()
        private var visibleItems: [Borusedu.Id: Giludokuf<Empty>] = [:]
        
        private var ignoreScrolling: Bool = false
        
        private var component: Dutosani?
        private var environment: Fipupe?
        private var itemLayout: Lodozegav?
        
        override init(frame: CGRect) {
            self.scrollView = Tofiva()

            self.listBackgroundView = UIImageView()
            self.listBackgroundView.accessibilityElementsHidden = true // decoration
            self.listBackgroundView.image = generateStretchableFilledCircleImage(diameter: 26.0 * 2.0, color: .white)?.withRenderingMode(.alwaysTemplate)
            self.listMaskView = UIImageView()
            self.listMaskView.accessibilityElementsHidden = true // decoration
            self.listMaskView.image = generateImage(CGSize(width: 16.0 + 26.0 * 2.0 + 16.0, height: 26.0 * 2.0), rotatedContext: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(UIColor.white.cgColor)
                context.fill(CGRect(origin: CGPoint(), size: size))
                context.setFillColor(UIColor.clear.cgColor)
                context.setBlendMode(.copy)
                context.fillEllipse(in: CGRect(origin: CGPoint(x: 16.0, y: 0.0), size: CGSize(width: 26.0 * 2.0, height: 26.0 * 2.0)))
            })?.stretchableImage(withLeftCapWidth: 16 + 26, topCapHeight: 26).withRenderingMode(.alwaysTemplate)

            super.init(frame: frame)

            self.addSubview(self.listBackgroundView)

            self.scrollView.delaysContentTouches = true
            self.scrollView.canCancelContentTouches = true
            self.scrollView.contentInsetAdjustmentBehavior = .never
            self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.alwaysBounceHorizontal = false
            self.scrollView.scrollsToTop = false
            self.scrollView.delegate = self
            self.scrollView.clipsToBounds = true
            self.addSubview(self.scrollView)
            self.addSubview(self.listMaskView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if !self.ignoreScrolling {
                self.updateScrolling(transition: .immediate)
                self.updateListBackground(transition: .immediate)
            }
        }
        
        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            cancelContextGestures(view: scrollView)
        }

        private func updateListBackground(transition: Pefopo) {
            guard let itemLayout = self.itemLayout else {
                return
            }
            let size = CGSize(width: itemLayout.containerWidth, height: self.scrollView.bounds.height)
            guard size.width != 0.0 else {
                return
            }

            let topInset = itemLayout.containerInsets.top

            var distanceToTop: CGFloat = -100.0
            var distanceToBottom: CGFloat = -100.0

            let scrollingOffset = self.scrollView.contentOffset.y
            distanceToTop = -scrollingOffset + topInset

            let itemsContentHeight = self.scrollView.contentSize.height - itemLayout.containerInsets.bottom
            let contentBottomOffset = itemsContentHeight - scrollingOffset - self.scrollView.bounds.height
            distanceToBottom = -contentBottomOffset

            distanceToTop = max(-100.0, distanceToTop)
            distanceToBottom = max(-100.0, distanceToBottom)

            let listBackgroundFrame = CGRect(origin: CGPoint(x: itemLayout.sideInset, y: distanceToTop), size: CGSize(width: max(1.0, size.width - itemLayout.sideInset - itemLayout.rightSideInset), height: max(1.0, size.height - distanceToBottom - distanceToTop)))
            let listMaskFrame = CGRect(origin: CGPoint(x: listBackgroundFrame.minX - 16.0, y: listBackgroundFrame.minY), size: CGSize(width: listBackgroundFrame.width + 16.0 * 2.0, height: listBackgroundFrame.height))
            transition.setFrame(view: self.listBackgroundView, frame: listBackgroundFrame)
            transition.setFrame(view: self.listMaskView, frame: listMaskFrame)
        }

        private func updateScrolling(transition: Pefopo) {
            guard let component = self.component, let environment = self.environment, let items = component.items, let itemLayout = self.itemLayout else {
                return
            }
            
            let visibleBounds = self.scrollView.bounds.insetBy(dx: 0.0, dy: -100.0)
            
            let dataSizeFormatting = Fezato(strings: environment.strings, decimalSeparator: ".")
            
            var validIds = Set<Borusedu.Id>()
            if let visibleItems = itemLayout.visibleItems(for: visibleBounds) {
                for index in visibleItems.lowerBound ..< visibleItems.upperBound {
                    if index >= items.items.count {
                        continue
                    }
                    let item = items.items[index]
                    let id = item.peer.id
                    validIds.insert(id)
                    
                    var itemTransition = transition
                    let itemView: Giludokuf<Empty>
                    if let current = self.visibleItems[id] {
                        itemView = current
                    } else {
                        itemTransition = .immediate
                        itemView = Giludokuf()
                        self.visibleItems[id] = itemView
                    }
                    
                    let itemSelectionState: PeerListItemComponent.Kodozi
                    if let selectionState = component.selectionState {
                        itemSelectionState = .editing(isSelected: selectionState.selectedPeers.contains(id))
                    } else {
                        itemSelectionState = .none
                    }
                    
                    let itemTitle: String
                    if item.peer.id == component.context.account.peerId {
                        itemTitle = environment.strings.DialogList_SavedMessages
                    } else {
                        itemTitle = item.peer.displayTitle(strings: environment.strings, displayOrder: .firstLast)
                    }
                    
                    let _ = itemView.update(
                        transition: itemTransition,
                        component: Komitema(PeerListItemComponent(
                            context: component.context,
                            theme: environment.theme,
                            sideInset: min(environment.containerInsets.left, environment.containerInsets.right),
                            title: itemTitle,
                            peer: item.peer,
                            label: dataSizeString(item.size, formatting: dataSizeFormatting),
                            selectionState: itemSelectionState,
                            hasNext: index != items.items.count - 1,
                            action: component.peerAction,
                            contextAction: component.contextAction
                        )),
                        environment: {},
                        containerSize: CGSize(width: itemLayout.containerWidth - itemLayout.sideInset - itemLayout.rightSideInset, height: itemLayout.itemHeight)
                    )
                    let itemFrame = itemLayout.itemFrame(for: index)
                    if let itemComponentView = itemView.view {
                        if itemComponentView.superview == nil {
                            self.scrollView.addSubview(itemComponentView)
                        }
                        itemTransition.setFrame(view: itemComponentView, frame: itemFrame)
                    }
                }
            }
            
            var removeIds: [Borusedu.Id] = []
            for (id, itemView) in self.visibleItems {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    if let itemComponentView = itemView.view {
                        transition.setAlpha(view: itemComponentView, alpha: 0.0, completion: { [weak itemComponentView] _ in
                            itemComponentView?.removeFromSuperview()
                        })
                    }
                }
            }
            for id in removeIds {
                self.visibleItems.removeValue(forKey: id)
            }
        }
        
        func update(component: Dutosani, availableSize: CGSize, state: Ritovar, environment: Environment<Fipupe>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let environment = environment[Fipupe.self].value
            self.environment = environment

            self.listBackgroundView.tintColor = environment.theme.list.itemBlocksBackgroundColor
            self.listMaskView.tintColor = environment.theme.list.blocksBackgroundColor
            
            let measureItemSize = self.measureItem.update(
                transition: .immediate,
                component: Komitema(PeerListItemComponent(
                    context: component.context,
                    theme: environment.theme,
                    sideInset: min(environment.containerInsets.left, environment.containerInsets.right),
                    title: "ABCDEF",
                    peer: nil,
                    label: "1000",
                    selectionState: .none,
                    hasNext: false,
                    action: { _ in
                    },
                    contextAction: { _, _, _ in
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 1000.0)
            )
            
            let itemLayout = Lodozegav(
                containerInsets: environment.containerInsets,
                containerWidth: availableSize.width,
                // iPhone Duo: the part of one side's inset beyond the other's is the side strip; the list keeps 16pt
                // clear of it, and the rows' own inset is the part both sides share. Equal insets give 16pt
                // margins and the left inset in the rows, as before.
                sideInset: 16.0 + max(0.0, environment.containerInsets.left - environment.containerInsets.right),
                rightSideInset: 16.0 + max(0.0, environment.containerInsets.right - environment.containerInsets.left),
                itemHeight: measureItemSize.height,
                itemCount: component.items?.items.count ?? 0
            )
            self.itemLayout = itemLayout
            
            self.ignoreScrolling = true
            let contentOffset = self.scrollView.bounds.minY
            transition.setPosition(view: self.scrollView, position: CGRect(origin: CGPoint(), size: availableSize).center)
            var scrollBounds = self.scrollView.bounds
            scrollBounds.size = availableSize
            if !environment.isScrollable {
                scrollBounds.origin = CGPoint()
            }
            transition.setBounds(view: self.scrollView, bounds: scrollBounds)
            self.scrollView.isScrollEnabled = environment.isScrollable
            let contentSize = CGSize(width: availableSize.width, height: itemLayout.contentHeight)
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }
            self.scrollView.verticalScrollIndicatorInsets = environment.containerInsets
            if !transition.animation.isImmediate && self.scrollView.bounds.minY != contentOffset {
                let deltaOffset = self.scrollView.bounds.minY - contentOffset
                transition.animateBoundsOrigin(view: self.scrollView, from: CGPoint(x: 0.0, y: -deltaOffset), to: CGPoint(), additive: true)
            }
            self.ignoreScrolling = false
            self.updateScrolling(transition: transition)
            self.updateListBackground(transition: transition)

            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Fipupe>, transition: Pefopo) -> CGSize {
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
