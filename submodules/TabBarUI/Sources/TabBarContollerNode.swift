import Foundation
import UIKit
import UIKitRuntimeUtils
import TKRender
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import Tibeded
import Ruronas
import Rorebob
import Vomabi

final class Nevuteko: TKDisplayNode {
    private struct Salasakes: Equatable {
        let layout: Vilenilo
        let toolbar: Rifunutak?
        let isTabBarHidden: Bool
        let currentControllerSearchState: ViewController.Fuvatugel?
        /// The side placement depends on it, and with it the bottom inset the tab gets.
        let itemCount: Int
        
        init(
            layout: Vilenilo,
            toolbar: Rifunutak?,
            isTabBarHidden: Bool,
            currentControllerSearchState: ViewController.Fuvatugel?,
            itemCount: Int
        ) {
            self.layout = layout
            self.toolbar = toolbar
            self.isTabBarHidden = isTabBarHidden
            self.currentControllerSearchState = currentControllerSearchState
            self.itemCount = itemCount
        }
    }
    
    private struct LayoutResult {
        let params: Salasakes
        let bottomInset: CGFloat?
        
        init(params: Salasakes, bottomInset: CGFloat?) {
            self.params = params
            self.bottomInset = bottomInset
        }
    }
    
    private final class Zezivadut: UIView {
        var onLayout: (() -> Void)?
        
        override func layoutSubviews() {
            super.layoutSubviews()
            
            self.onLayout?()
        }
    }
    
    private var theme: Totetudes
    private var strings: PresentationStrings
    private let itemSelected: (Int, Bool, [TKDisplayNode]) -> Void
    private let itemHasDoubleTapAction: (Int) -> Bool
    private let itemDoubleTapped: (Int) -> Void
    private let contextAction: (Int, Pagemo, Sazopa) -> Void
    
    private let tabBarView = Giludokuf<Empty>()
    private var telenokTabBar: TelenokTabBarView?
    private var telenokBarWasHidden = false
    
    private let disabledOverlayNode: TKDisplayNode
    private var toolbar: Giludokuf<Empty>?
    private let toolbarActionSelected: (Renobi) -> Void
    private let disabledPressed: () -> Void
    private let activateSearch: () -> Void
    private let deactivateSearch: () -> Void
    
    private(set) var tabBarItems: [Bitapok] = []
    private(set) var selectedIndex: Int = 0

    private weak var currentController: ViewController?
    
    private var layoutResult: LayoutResult?
    /// What the last layout pass applied to the bar; its placement is nil while the bar is horizontal.
    private var appliedPlacement: Megibi?
    private var isUpdateRequested: Bool = false
    private var isChangingSelectedIndex: Bool = false
    
    func setCurrentController(_ controller: ViewController?) -> () -> Void {
        guard controller !== self.currentController else {
            return {}
        }
        
        let previousNode = self.currentController?.displayNode
        self.currentController = controller
        if let currentControllerNode = self.currentController?.displayNode {
            if let previousNode {
                self.insertSubnode(currentControllerNode, aboveSubnode: previousNode)
            } else {
                self.insertSubnode(currentControllerNode, at: 0)
            }
            if let tabBarView = self.tabBarView.view {
                self.view.bringSubviewToFront(tabBarView)
            }
            if let telenokTabBar = self.telenokTabBar {
                self.view.bringSubviewToFront(telenokTabBar)
            }
        }
        
        return { [weak self, weak previousNode] in
            if previousNode !== self?.currentController?.displayNode {
                previousNode?.removeFromSupernode()
            }
        }
    }

    var currentSearchNode: TKDisplayNode? {
        if let tabBarComponentView = self.tabBarView.view as? TabBarComponent.Zezivadut {
            return tabBarComponentView.currentSearchNode
        }
        return nil
    }
    
    init(theme: Totetudes, strings: PresentationStrings, itemSelected: @escaping (Int, Bool, [TKDisplayNode]) -> Void, itemHasDoubleTapAction: @escaping (Int) -> Bool, itemDoubleTapped: @escaping (Int) -> Void, contextAction: @escaping (Int, Pagemo, Sazopa) -> Void, swipeAction: @escaping (Int, Sisebanu) -> Void, toolbarActionSelected: @escaping (Renobi) -> Void, disabledPressed: @escaping () -> Void, activateSearch: @escaping () -> Void, deactivateSearch: @escaping () -> Void) {
        self.theme = theme
        self.strings = strings
        self.itemSelected = itemSelected
        self.itemHasDoubleTapAction = itemHasDoubleTapAction
        self.itemDoubleTapped = itemDoubleTapped
        self.contextAction = contextAction
        self.disabledOverlayNode = TKDisplayNode()
        self.disabledOverlayNode.backgroundColor = theme.rootController.tabBar.backgroundColor.withAlphaComponent(0.5)
        self.disabledOverlayNode.alpha = 0.0
        self.toolbarActionSelected = toolbarActionSelected
        self.disabledPressed = disabledPressed
        self.activateSearch = activateSearch
        self.deactivateSearch = deactivateSearch

        super.init()
        
        self.setViewBlock({
            return Zezivadut(frame: CGRect())
        })
        
        (self.view as? Zezivadut)?.onLayout = { [weak self] in
            guard let self else {
                return
            }
            if self.isUpdateRequested {
                self.isUpdateRequested = false
                if let layoutResult = self.layoutResult {
                    let _ = self.updateImpl(params: layoutResult.params, transition: .immediate)
                }
            }
        }
        
        self.backgroundColor = theme.list.plainBackgroundColor
        
        //self.addSubnode(self.tabBarNode)
        //self.addSubnode(self.disabledOverlayNode)
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.disabledOverlayNode.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.disabledTapGesture(_:))))
    }
    
    @objc(k4beea28a:) private func disabledTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.disabledPressed()
        }
    }
    
    func updateTheme(_ theme: Totetudes) {
        self.theme = theme
        self.backgroundColor = theme.list.plainBackgroundColor
        
        self.disabledOverlayNode.backgroundColor = theme.rootController.tabBar.backgroundColor.withAlphaComponent(0.5)
        self.requestUpdate()
    }
    
    func updateIsTabBarEnabled(_ value: Bool, transition: Baseven) {
        transition.updateAlpha(node: self.disabledOverlayNode, alpha: value ? 0.0 : 1.0)
    }
    
    var tabBarHidden = false {
        didSet {
            if self.tabBarHidden != oldValue {
                self.requestUpdate()
            }
        }
    }
    
    /// Where the bar goes in `layout` when it is vertical, nil for the horizontal bar. Every path that lays
    /// out a tab asks this, so they agree on whether the bar's inset applies.
    func sidePlacement(for layout: Vilenilo) -> Mebozona? {
        return tabBarSidePlacement(layout: layout, itemCount: self.tabBarItems.count)
    }
    
    /// The bottom inset the current tab gets, or nil to leave the tab's own.
    func containerLayoutUpdated(_ layout: Vilenilo, toolbar: Rifunutak?, transition: Baseven) -> CGFloat? {
        let params = Salasakes(layout: layout, toolbar: toolbar, isTabBarHidden: self.tabBarHidden, currentControllerSearchState: self.currentController?.tabBarSearchState, itemCount: self.tabBarItems.count)
        if let layoutResult = self.layoutResult, layoutResult.params == params {
            return layoutResult.bottomInset
        } else {
            let bottomInset = self.updateImpl(params: params, transition: transition)
            self.layoutResult = LayoutResult(params: params, bottomInset: bottomInset)
            return bottomInset
        }
    }
    
    private func requestUpdate() {
        self.isUpdateRequested = true
        self.view.setNeedsLayout()
    }
    
    private func updateImpl(params: Salasakes, transition: Baseven) -> CGFloat? {
        var panelsBottomInset: CGFloat = params.layout.insets(options: []).bottom
        if params.layout.metrics.widthClass == .regular, let inputHeight = params.layout.inputHeight, inputHeight != 0.0 {
            panelsBottomInset = inputHeight + 8.0
        }
        panelsBottomInset = tabBarFloatingBottomInset(bottomInset: panelsBottomInset)

        let sidePlacement = self.sidePlacement(for: params.layout)
        let isCompact = tabBarIsCompact(layout: params.layout, sidePlacement: sidePlacement)
        // Where iOS 27 would switch its tab bar to the wide variant (a vertically compact phone, the bar at least
        // 568pt wide), the bar keeps its own horizontal layout; elsewhere a horizontal bar takes iOS 27's portrait one.
        let isWide = params.layout.size.width > params.layout.size.height && params.layout.size.width >= 568.0
        let isSystemLayout = sidePlacement == nil && !isCompact && !isWide

        var keyboardBottomInset: CGFloat = 0.0
        if let currentController = self.currentController {
            if let tabBarSearchState = currentController.tabBarSearchState, tabBarSearchState.isActive, let inputHeight = params.layout.inputHeight, inputHeight != 0.0 {
                keyboardBottomInset = inputHeight + 8.0
            }
        }

        var sideInset: CGFloat = 12.0
        if max(panelsBottomInset, keyboardBottomInset) <= 28.0 {
            sideInset = 20.0
        }

        let tabBarBottomInset: CGFloat
        let tabBarSideInset: CGFloat
        if isSystemLayout {
            // iOS 27 floats the bar at least 21pt above the bottom edge and from the sides (`minimumPlatterInsets`),
            // and higher by as much as the safe area reaches past the home affordance's 21pt allowance in a 34pt
            // portrait inset.
            tabBarBottomInset = max(max(21.0, params.layout.insets(options: []).bottom - 13.0), keyboardBottomInset)
            tabBarSideInset = 21.0
        } else {
            tabBarBottomInset = max(panelsBottomInset, keyboardBottomInset)
            tabBarSideInset = sideInset
        }

        let previousAppliedPlacement = self.tabBarView.view == nil ? nil : self.appliedPlacement
        let appliedPlacement = Megibi(placement: sidePlacement, containerSize: params.layout.size, isHidden: self.tabBarHidden)
        self.appliedPlacement = appliedPlacement
        // Folding or unfolding switches the axis without animation. A rotation that moves the vertical bar
        // fades it from its old place to its new one instead of moving it across the screen.
        var transition = transition
        var tabBarFrameTransition = transition
        var crossfadeDuration: Double?
        switch tabBarPlacementChange(from: previousAppliedPlacement, to: appliedPlacement) {
        case .animate:
            break
        case .immediate:
            transition = .immediate
            tabBarFrameTransition = .immediate
        case .crossfade:
            tabBarFrameTransition = .immediate
            if case let .animated(duration, _) = transition {
                crossfadeDuration = duration
            }
        }
        
        var selectedId: AnyHashable?
        if self.selectedIndex < self.tabBarItems.count {
            selectedId = ObjectIdentifier(self.tabBarItems[self.selectedIndex].item)
        }
        var tabBarTransition = Pefopo(transition)
        if self.isChangingSelectedIndex {
            self.isChangingSelectedIndex = false
            tabBarTransition = .spring(duration: 0.4)
        }
        if self.tabBarView.view == nil {
            tabBarTransition = .immediate
        }
        let tabBarSize = self.tabBarView.update(
            transition: tabBarTransition,
            component: Komitema(TabBarComponent(
                theme: self.theme,
                strings: self.strings,
                items: self.tabBarItems.map { item in
                    let itemId = AnyHashable(ObjectIdentifier(item.item))
                    
                    let index = self.tabBarItems.firstIndex(where: { AnyHashable(ObjectIdentifier($0.item)) == itemId }) ?? 0
                    
                    return TabBarComponent.Zepikok(
                        content: .tabBarItem(item.item),
                        action: { [weak self] isLongTap in
                            guard let self else {
                                return
                            }
                            if let index = self.tabBarItems.firstIndex(where: { AnyHashable(ObjectIdentifier($0.item)) == itemId }) {
                                self.itemSelected(index, isLongTap, [])
                            }
                        },
                        doubleTapAction: self.itemHasDoubleTapAction(index) ? { [weak self] in
                            guard let self else {
                                return
                            }
                            if let index = self.tabBarItems.firstIndex(where: { AnyHashable(ObjectIdentifier($0.item)) == itemId }) {
                                self.itemDoubleTapped(index)
                            }
                        } : nil,
                        contextAction: { [weak self] gesture, sourceView in
                            guard let self else {
                                return
                            }
                            if let index = self.tabBarItems.firstIndex(where: { AnyHashable(ObjectIdentifier($0.item)) == itemId }) {
                                self.contextAction(index, sourceView, gesture)
                            }
                        }
                    )
                },
                search: sidePlacement != nil ? nil : self.currentController?.tabBarSearchState.flatMap { tabBarSearchState in
                    return TabBarComponent.Search(
                        isActive: tabBarSearchState.isActive,
                        activate: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.activateSearch()
                        },
                        deactivate: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.deactivateSearch()
                        }
                    )
                },
                selectedId: selectedId,
                outerInsets: UIEdgeInsets(top: 0.0, left: tabBarSideInset, bottom: tabBarBottomInset, right: tabBarSideInset),
                axis: sidePlacement == nil ? .horizontal : .vertical,
                isCompact: isCompact,
                usesSystemLayout: !isWide
            )),
            environment: {},
            containerSize: sidePlacement?.frame.size ?? CGSize(width: params.layout.size.width - tabBarSideInset * 2.0, height: 100.0)
        )
        let tabBarFrame: CGRect
        if let sidePlacement {
            tabBarFrame = self.tabBarHidden ? sidePlacement.hiddenFrame(containerWidth: params.layout.size.width) : sidePlacement.frame
        } else {
            let centeredX: CGFloat
            if isSystemLayout {
                // UIKit rounds the centered bar to pixels half away from zero.
                centeredX = floor((params.layout.size.width - tabBarSize.width) * 0.5 * UIScreenScale + 0.5) / UIScreenScale
            } else {
                centeredX = floor((params.layout.size.width - tabBarSize.width) * 0.5)
            }
            tabBarFrame = CGRect(origin: CGPoint(x: centeredX, y: params.layout.size.height - (self.tabBarHidden ? 0.0 : (tabBarSize.height + tabBarBottomInset))), size: tabBarSize)
        }
        
        if let tabBarComponentView = self.tabBarView.view {
            if tabBarComponentView.superview == nil {
                self.view.addSubview(tabBarComponentView)
            }
            let tabBarAlpha: CGFloat = params.toolbar == nil ? 1.0 : 0.0
            if let crossfadeDuration, let previousAppliedPlacement, let previousPlacement = previousAppliedPlacement.placement {
                if !previousAppliedPlacement.isHidden && tabBarComponentView.alpha > 0.0, let snapshotView = tabBarComponentView.snapshotView(afterScreenUpdates: false) {
                    snapshotView.frame = previousPlacement.movedFrame(from: previousAppliedPlacement.containerSize, to: params.layout.size)
                    self.view.insertSubview(snapshotView, aboveSubview: tabBarComponentView)
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: crossfadeDuration * 0.5, removeOnCompletion: false, completion: { [weak snapshotView] _ in
                        snapshotView?.removeFromSuperview()
                    })
                }
                if !self.tabBarHidden && tabBarAlpha > 0.0 {
                    tabBarComponentView.layer.animateAlpha(from: 0.0, to: tabBarAlpha, duration: crossfadeDuration * 0.5, delay: crossfadeDuration * 0.5)
                }
            }
            tabBarFrameTransition.updateFrame(view: tabBarComponentView, frame: tabBarFrame)
            transition.updateAlpha(layer: tabBarComponentView.layer, alpha: tabBarAlpha)
            // A hidden bar is moved below the screen, not removed: VoiceOver must not reach it there.
            tabBarComponentView.accessibilityElementsHidden = self.tabBarHidden
        }
        
        tabBarFrameTransition.updateFrame(node: self.disabledOverlayNode, frame: tabBarFrame)
        
        let toolbarHeight = 44.0
        let toolbarFrame: CGRect
        if sidePlacement != nil {
            toolbarFrame = tabBarSideToolbarFrame(layout: params.layout, sideMargin: sideInset, bottomInset: panelsBottomInset, height: toolbarHeight)
        } else {
            toolbarFrame = CGRect(origin: CGPoint(x: sideInset, y: params.layout.size.height - panelsBottomInset - toolbarHeight), size: CGSize(width: params.layout.size.width - sideInset * 2.0, height: toolbarHeight))
        }
        
        if let toolbarData = params.toolbar {
            let toolbar: Giludokuf<Empty>
            var toolbarTransition = Pefopo(transition)
            if let current = self.toolbar {
                toolbar = current
            } else {
                toolbar = Giludokuf()
                self.toolbar = toolbar
                toolbarTransition = .immediate
            }
            
            let _ = toolbar.update(
                transition: toolbarTransition,
                component: Komitema(Napitan(
                    theme: self.theme,
                    leftItem: toolbarData.leftAction.flatMap { value in
                        return Napitan.Zepikok(
                            items: [Pafazup.Zepikok(
                                id: "left_" + value.title,
                                content: .text(value.title),
                                foregroundColor: value.customTitleColor,
                                action: value.isEnabled ? { [weak self] in
                                    guard let self else {
                                        return
                                    }
                                    self.toolbarActionSelected(.left)
                                } : nil
                            )],
                            background: .panel
                        )
                    },
                    centralItem: toolbarData.middleAction.flatMap { value in
                        return Napitan.Zepikok(
                            items: [Pafazup.Zepikok(
                                id: "right_" + value.title,
                                content: .text(value.title),
                                foregroundColor: value.customTitleColor,
                                action: value.isEnabled ? { [weak self] in
                                    guard let self else {
                                        return
                                    }
                                    self.toolbarActionSelected(.middle)
                                } : nil
                            )],
                            background: .panel
                        )
                    },
                    rightItem: toolbarData.rightAction.flatMap { value in
                        return Napitan.Zepikok(
                            items: [Pafazup.Zepikok(
                                id: "right_" + value.title,
                                content: .text(value.title),
                                foregroundColor: value.customTitleColor,
                                action: value.isEnabled ? { [weak self] in
                                    guard let self else {
                                        return
                                    }
                                    self.toolbarActionSelected(.right)
                                } : nil
                            )],
                            background: .panel
                        )
                    },
                    centerAlignmentIfPossible: true
                )),
                environment: {},
                containerSize: toolbarFrame.size
            )
            
            if let toolbarView = toolbar.view {
                if toolbarView.superview == nil {
                    self.view.addSubview(toolbarView)
                    toolbarView.alpha = 0.0
                }
                toolbarTransition.setFrame(view: toolbarView, frame: toolbarFrame)
                Pefopo(transition).setAlpha(view: toolbarView, alpha: 1.0)
            }
        } else if let toolbar = self.toolbar {
            self.toolbar = nil
            if let toolbarView = toolbar.view {
                Pefopo(transition).setAlpha(view: toolbarView, alpha: 0.0, completion: { [weak toolbarView] _ in
                    toolbarView?.removeFromSuperview()
                })
            }
        }
        
        if TelenokStyle.isOn && sidePlacement == nil {
            // The capsule sits on the centre line of Telegram's own bar (system layout: 62pt, max(21, safe bottom - 13) above the edge).
            return self.updateTelenokBar(params: params, transition: transition, barTransition: tabBarTransition, officialCenterFromBottom: tabBarBottomInset + tabBarSize.height * 0.5)
        }
        
        if sidePlacement != nil {
            // The content already keeps clear of the strip through the side safe inset; only the edit
            // toolbar at the bottom needs an inset.
            return params.toolbar != nil ? panelsBottomInset + toolbarHeight : nil
        }
        return params.layout.size.height - tabBarFrame.minY
    }
    
    /// TELENOK_STYLE=1: Telegram's bar stays laid out (search, context menus keep their anchors) but hidden;
    /// the capsule and the fade take its place.
    private func updateTelenokBar(params: Salasakes, transition: Baseven, barTransition: Pefopo, officialCenterFromBottom: CGFloat) -> CGFloat {
        let size = params.layout.size
        self.tabBarView.view?.alpha = 0.0
        self.tabBarView.view?.isUserInteractionEnabled = false

        let bar: TelenokTabBarView
        var barTransition = barTransition
        if let current = self.telenokTabBar {
            bar = current
        } else {
            bar = TelenokTabBarView(frame: CGRect())
            bar.select = { [weak self] index in
                self?.itemSelected(index, false, [])
            }
            bar.contextAction = { [weak self] index, sourceView, gesture in
                self?.contextAction(index, sourceView, gesture)
            }
            self.telenokTabBar = bar
            self.view.addSubview(bar)
            barTransition = .immediate
        }
        let items = self.tabBarItems.map { item -> TelenokTabBarView.Zepikok in
            return TelenokTabBarView.Zepikok(image: item.item.image, selectedImage: item.item.selectedImage, title: item.item.title ?? "", badge: item.item.badgeValue)
        }
        let barSize = bar.update(items: items, selectedIndex: self.selectedIndex, availableWidth: size.width, accent: self.theme.rootController.tabBar.selectedIconColor, profileTitle: self.strings.baseLanguageCode == "ru" ? "Профиль" : "Profile", plateColor: self.theme.chatList.pinnedItemBackgroundColor, chipColor: self.telenokChipColor(), oldBars: Nemelosu.telenokOldBars ? TelenokTabBarView.OldBars(background: self.theme.rootController.navigationBar.blurredBackgroundColor, chip: self.theme.list.itemPrimaryTextColor, chipInk: self.theme.list.plainBackgroundColor, ink: self.theme.list.itemPrimaryTextColor.withAlphaComponent(0.85)) : nil, transition: barTransition)
        // Owner 18.11: 25 pt above the edge (Telegram's line is 20; it was 35).
        let bottom = max(8.0, floor(officialCenterFromBottom - barSize.height * 0.5) + 5.0)
        let hidden = self.tabBarHidden || params.toolbar != nil
        let barFrame = CGRect(x: floor((size.width - barSize.width) / 2.0), y: size.height - (hidden ? 0.0 : (barSize.height + bottom)), width: barSize.width, height: barSize.height)
        // A hide or show (telenok.edges 4 hides the bar on scroll) slides with the layout's own animation.
        if hidden != self.telenokBarWasHidden && transition.isAnimated {
            barTransition = Pefopo(transition)
        }
        self.telenokBarWasHidden = hidden
        barTransition.setFrame(view: bar, frame: barFrame)
        transition.updateAlpha(layer: bar.layer, alpha: hidden ? 0.0 : 1.0)
        self.view.bringSubviewToFront(bar)
        return size.height - barFrame.minY
    }
    
    /// The selected chip takes the header buttons' colour; when the plate variant makes that the bar's own colour,
    /// it is lifted a step so the chip still shows.
    private func telenokChipColor() -> UIColor {
        let isDark = self.theme.overallDarkAppearance
        let plate = self.theme.chatList.pinnedItemBackgroundColor
        let chip = Nemelosu.telenokPlateColor(tintColor: .init(kind: .panel), isDark: isDark)
        if abs(chip.lightness - plate.lightness) < 0.03 {
            return plate.mixedWith(isDark ? .white : .black, alpha: isDark ? 0.1 : 0.06)
        }
        return chip
    }

    func frameForControllerTab(at index: Int) -> CGRect? {
        guard let tabBarView = self.tabBarView.view as? TabBarComponent.Zezivadut else {
            return nil
        }
        guard let itemFrame = tabBarView.frameForItem(at: index) else {
            return nil
        }
        return self.view.convert(itemFrame, from: tabBarView)
    }
    
    func isPointInsideContentArea(point: CGPoint) -> Bool {
        guard let tabBarView = self.tabBarView.view else {
            return false
        }
        if let sidePlacement = self.appliedPlacement?.placement {
            switch sidePlacement.edge {
            case .left:
                return point.x > tabBarView.frame.maxX
            case .right:
                return point.x < tabBarView.frame.minX
            }
        }
        if point.y < tabBarView.frame.minY {
            return true
        }
        return false
    }
    
    /// The Telenok capsule's listeners on the items (image, selected image, title, badge), as Telegram's TabBarComponent
    /// keeps its own. Without them the capsule redrew only on the next layout: an item resolved later (the profile tab's
    /// picture, the demo's profile tab added after the first layout) left an empty key on «Лента» until a tab switch.
    private var itemListeners: [(item: UITabBarItem, image: Int, selectedImage: Int, title: Int, badge: Int)] = []

    func updateTabBarItems(items: [Bitapok]) {
        self.tabBarItems = items
        for listener in self.itemListeners {
            listener.item.removeSetImageListener(listener.image)
            listener.item.removeSetSelectedImageListener(listener.selectedImage)
            listener.item.removeSetTitleListener(listener.title)
            listener.item.removeSetBadgeListener(listener.badge)
        }
        self.itemListeners = []
        if TelenokStyle.isOn {
            for entry in items {
                let item = entry.item
                let image = item.addSetImageListener { [weak self] _ in
                    self?.requestUpdate()
                }
                let selectedImage = item.addSetSelectedImageListener { [weak self] _ in
                    self?.requestUpdate()
                }
                let title = item.addSetTitleListener { [weak self] _, _ in
                    self?.requestUpdate()
                }
                let badge = UITabBarItem_addSetBadgeListener(item) { [weak self] _ in
                    self?.requestUpdate()
                }
                self.itemListeners.append((item, image, selectedImage, title, badge))
            }
        }
        self.requestUpdate()
    }
    
    func updateSelectedIndex(index: Int) {
        self.selectedIndex = index
        self.isChangingSelectedIndex = true
        self.requestUpdate()
    }
}
