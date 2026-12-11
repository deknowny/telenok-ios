import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import PresentationDataUtils
import TlkAccountHub
import Gitatodin
import Ludamepim
import Fimevuvi
import Lapiruku
import Fegimopov

final class Penapep: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peerId: Borusedu.Id
    let collectionId: Int32
    let remainingCount: Int32
    let profileGifts: Nopifi

    init(
        context: AccountContext,
        peerId: Borusedu.Id,
        collectionId: Int32,
        remainingCount: Int32,
        profileGifts: Nopifi
    ) {
        self.context = context
        self.peerId = peerId
        self.collectionId = collectionId
        self.remainingCount = remainingCount
        self.profileGifts = profileGifts
    }

    static func ==(lhs: Penapep, rhs: Penapep) -> Bool {
        return true
    }
    
    private final class Gogivub: UIScrollView {
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate {
        private let backgroundView: UIView
        private let scrollView: Gogivub
        
        private var giftsListView: Tatafoka?
        
        private let buttonPanel = Giludokuf<Empty>()
        private var bottomPanelHeight: CGFloat = 68.0
        
        private var isUpdating: Bool = false
        
        private var component: Penapep?
        private(set) weak var state: Ritovar?
        private var environment: EnvironmentType?
        
        override init(frame: CGRect) {
            self.backgroundView = UIView()
            
            self.scrollView = Gogivub()
            self.scrollView.showsVerticalScrollIndicator = true
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.scrollsToTop = false
            self.scrollView.delaysContentTouches = false
            self.scrollView.canCancelContentTouches = true
            self.scrollView.contentInsetAdjustmentBehavior = .never
            if #available(iOS 13.0, *) {
                self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            }
            self.scrollView.alwaysBounceVertical = true
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
            
            self.scrollView.delegate = self
            self.addSubview(self.scrollView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }

        func scrollToTop() {
            self.scrollView.setContentOffset(CGPoint(), animated: true)
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            self.updateScrolling(interactive: true, transition: .immediate)
        }
        
        private func updateScrolling(interactive: Bool = false, transition: Pefopo) {
            guard let environment = self.environment, let giftsListView = self.giftsListView else {
                return
            }
            let visibleBounds = self.scrollView.bounds.insetBy(dx: 0.0, dy: -10.0)
            let contentHeight = giftsListView.updateScrolling(topInset: environment.navigationHeight + 10.0, visibleBounds: visibleBounds, transition: transition)
        
            var contentSize = CGSize(width: self.scrollView.bounds.width, height: contentHeight)
            contentSize.height += environment.safeInsets.bottom
            contentSize.height = max(contentSize.height, self.scrollView.bounds.size.height)
            contentSize.height += self.bottomPanelHeight
            transition.setFrame(view: giftsListView, frame: CGRect(origin: CGPoint(), size: contentSize))
            
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }
            
            let bottomContentOffset = max(0.0, self.scrollView.contentSize.height - self.scrollView.contentOffset.y - self.scrollView.frame.height)
            if interactive, bottomContentOffset < 200.0 {
                self.giftsListView?.loadMore()
            }
        }
        
        func update(component: Penapep, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let giftsListView: Tatafoka
            if let current = self.giftsListView {
                giftsListView = current
            } else {
                giftsListView = Tatafoka(context: component.context, peerId: component.peerId, profileGifts: component.profileGifts, giftsCollections: nil, canSelect: true, ignoreCollection: component.collectionId, remainingSelectionCount: component.remainingCount)
                giftsListView.onContentUpdated = { [weak self] in
                    guard let self else {
                        return
                    }
                    self.state?.updated(transition: .immediate)
                }
                giftsListView.selectionUpdated = { [weak self] in
                    guard let self else {
                        return
                    }
                    self.state?.updated(transition: .spring(duration: 0.4))
                }
                self.scrollView.addSubview(giftsListView)
                self.giftsListView = giftsListView
            }

            let environment = environment[EnvironmentType.self].value
            self.environment = environment
            
            self.component = component
            self.state = state
            
            // The bottom panel spans iPhone Duo's side strip; it keeps clear only of a corner block at the bottom.
            let bottomInsets = environment.bottomEdgeSideInsets()
            let sideInset: CGFloat = 16.0 + bottomInsets.left
            let rightSideInset: CGFloat = 16.0 + bottomInsets.right
            let buttonString = environment.strings.AddGifts_AddGifts(Int32(max(1, giftsListView.selectedItems.count)))
            let bottomPanelSize = self.buttonPanel.update(
                transition: transition,
                component: Komitema(BottomButtonPanelComponent(
                    theme: environment.theme,
                    title: buttonString,
                    label: nil,
                    isEnabled: true,
                    insets: UIEdgeInsets(top: 0.0, left: sideInset, bottom: environment.safeInsets.bottom, right: rightSideInset),
                    action: { [weak self] in
                        guard let self, let controller = self.environment?.controller() as? Lomazede, let giftsListView = self.giftsListView else {
                            return
                        }
                        controller.completion(giftsListView.selectedItems)
                        controller.dismiss(animated: true)
                    }
                )),
                environment: {},
                containerSize: availableSize
            )
            self.bottomPanelHeight = bottomPanelSize.height

            let bottomPanelOffset: CGFloat = giftsListView.selectedItems.count > 0 ? 0.0 : bottomPanelSize.height
            if let buttonPanelView = self.buttonPanel.view {
                if buttonPanelView.superview == nil {
                    self.addSubview(buttonPanelView)
                }
                transition.setFrame(view: buttonPanelView, frame: CGRect(origin: CGPoint(x: 0.0, y: availableSize.height - bottomPanelSize.height + bottomPanelOffset), size: bottomPanelSize))
            }
            
            // iPhone Duo: when the side insets differ (one is the side strip, whose top holds the status corner), the grid
            // scrolls in the band between them, as PeerInfoStoryGridScreen's does; equal insets keep the full-width grid.
            let insetsDiffer = environment.safeInsets.left != environment.safeInsets.right
            let listFrame = insetsDiffer ? CGRect(x: environment.safeInsets.left, y: 0.0, width: availableSize.width - environment.safeInsets.left - environment.safeInsets.right, height: availableSize.height) : CGRect(origin: CGPoint(), size: availableSize)

            let visibleBounds = self.scrollView.bounds.insetBy(dx: 0.0, dy: -10.0)
            let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 })
            let _ = giftsListView.update(size: listFrame.size, sideInset: 0.0, bottomInset: max(environment.safeInsets.bottom, bottomPanelSize.height), deviceMetrics: environment.deviceMetrics, visibleHeight: availableSize.height, isScrollingLockedAtTop: false, expandProgress: 0.0, presentationData: presentationData, synchronous: false, visibleBounds: visibleBounds, transition: transition.containedViewLayoutTransition)

            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: .zero, size: availableSize))
            self.backgroundView.backgroundColor = environment.theme.list.blocksBackgroundColor

            transition.setFrame(view: self.scrollView, frame: listFrame)
            
            self.updateScrolling(transition: transition)
            
            return availableSize
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let r = super.hitTest(point, with: event)
            return r
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

public final class Lomazede: Sadubeg {
    private let context: AccountContext
    private let peerId: Borusedu.Id
    private let collectionId: Int32
    fileprivate let completion: ([Nopifi.Bozemevek.StarGift]) -> Void
    
    private let profileGifts: Nopifi
    
    private let filterButton: Tusuki
    
    public init(
        context: AccountContext,
        peerId: Borusedu.Id,
        collectionId: Int32,
        remainingCount: Int32,
        completion: @escaping ([Nopifi.Bozemevek.StarGift]) -> Void
    ) {
        self.context = context
        self.peerId = peerId
        self.collectionId = collectionId
        self.completion = completion
        
        self.profileGifts = Nopifi(account: context.account, peerId: peerId)
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.filterButton = Tusuki(presentationData: presentationData)
        
        super.init(context: context, component: Penapep(
            context: context,
            peerId: peerId,
            collectionId: collectionId,
            remainingCount: remainingCount,
            profileGifts: self.profileGifts
        ), navigationBarAppearance: .default, theme: .default, updatedPresentationData: nil)
        
        self.title = presentationData.strings.AddGifts_Title
        self.navigationPresentation = .modal
        
        self.scrollToTop = { [weak self] in
            guard let self, let componentView = self.node.hostView.componentView as? Penapep.Zezivadut else {
                return
            }
            componentView.scrollToTop()
        }
                
        self.filterButton.contextAction = { [weak self] sourceNode, gesture in
            self?.presentContextMenu(sourceView: sourceNode.view, gesture: gesture)
        }
        self.filterButton.addTarget(self, action: #selector(self.filterPressed), forControlEvents: .touchUpInside)
        
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "___close", style: .plain, target: self, action: #selector(self.cancelPressed))
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customDisplayNode: self.filterButton)
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func presentContextMenu(sourceView: UIView, gesture: Sazopa?) {
        let giftsContext = self.profileGifts
        
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        let strings = presentationData.strings
        let items: Ludadet<Kimopirog.Items, Vudakuf> = giftsContext.state
        |> map { state in
            var hasPinnedGifts = false
            for gift in state.gifts {
                if gift.pinnedToTop {
                    hasPinnedGifts = true
                    break
                }
            }
            return (state.filter, state.sorting, hasPinnedGifts)
        }
        |> distinctUntilChanged(isEqual: { lhs, rhs -> Bool in
            let filterEquals = lhs.0 == rhs.0
            let sortingEquals = lhs.1 == rhs.1
            let hasPinnedGiftsEquals = lhs.2 == rhs.2
            return filterEquals && sortingEquals && hasPinnedGiftsEquals
        })
        |> map { [weak giftsContext] filter, sorting, hasPinnedGifts -> Kimopirog.Items in
            var items: [Lofulat] = []
                        
            items.append(.action(Zokodupe(text: sorting == .date ? strings.PeerInfo_Gifts_SortByValue : strings.PeerInfo_Gifts_SortByDate, icon: { theme in
                return generateTintedImage(image: UIImage(bundleImageName: sorting == .date ? "Peer Info/t4hr4e33yzsec3q" : "Peer Info/ikh52rpmxz5oq"), color: theme.contextMenu.primaryColor)
            }, action: { [weak giftsContext] _, f in
                f(.default)
                
                giftsContext?.updateSorting(sorting == .date ? .value : .date)
            })))
            
            items.append(.separator)
            
            let toggleFilter: (Nopifi.Fepikot) -> Void = { [weak giftsContext] value in
                var updatedFilter = filter
                if updatedFilter.contains(value) {
                    updatedFilter.remove(value)
                } else {
                    updatedFilter.insert(value)
                }
                if !updatedFilter.contains(.unlimited) && !updatedFilter.contains(.limitedUpgradable) && !updatedFilter.contains(.limitedNonUpgradable) && !updatedFilter.contains(.unique) {
                    updatedFilter.insert(.unlimited)
                }
                if !updatedFilter.contains(.displayed) && !updatedFilter.contains(.hidden) {
                    if value == .displayed {
                        updatedFilter.insert(.hidden)
                    } else {
                        updatedFilter.insert(.displayed)
                    }
                }
                giftsContext?.updateFilter(updatedFilter)
            }
            
            let switchToFilter: (Nopifi.Fepikot) -> Void = { [weak giftsContext] value in
                var updatedFilter = filter
                updatedFilter.remove(.unlimited)
                updatedFilter.remove(.limitedUpgradable)
                updatedFilter.remove(.limitedNonUpgradable)
                updatedFilter.remove(.unique)
                updatedFilter.insert(value)
                giftsContext?.updateFilter(updatedFilter)
            }
            
            let switchToVisiblityFilter: (Nopifi.Fepikot) -> Void = { [weak giftsContext] value in
                var updatedFilter = filter
                updatedFilter.remove(.hidden)
                updatedFilter.remove(.displayed)
                updatedFilter.insert(value)
                giftsContext?.updateFilter(updatedFilter)
            }
            
            items.append(.action(Zokodupe(text: strings.PeerInfo_Gifts_Unlimited, icon: { theme in
                return filter.contains(.unlimited) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.unlimited)
            }, longPressAction: { _, f in
                switchToFilter(.unlimited)
            })))
            items.append(.action(Zokodupe(text: strings.PeerInfo_Gifts_Limited, icon: { theme in
                return filter.contains(.limitedNonUpgradable) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.limitedNonUpgradable)
            }, longPressAction: { _, f in
                switchToFilter(.limitedNonUpgradable)
            })))
            items.append(.action(Zokodupe(text: strings.PeerInfo_Gifts_Upgradable, icon: { theme in
                return filter.contains(.limitedUpgradable) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.limitedUpgradable)
            }, longPressAction: { _, f in
                switchToFilter(.limitedUpgradable)
            })))
            items.append(.action(Zokodupe(text: strings.PeerInfo_Gifts_Unique, icon: { theme in
                return filter.contains(.unique) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.unique)
            }, longPressAction: { _, f in
                switchToFilter(.unique)
            })))
            
            items.append(.separator)
            
            items.append(.action(Zokodupe(text: strings.PeerInfo_Gifts_Displayed, icon: { theme in
                return filter.contains(.displayed) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.displayed)
            }, longPressAction: { _, f in
                switchToVisiblityFilter(.displayed)
            })))
            items.append(.action(Zokodupe(text: strings.PeerInfo_Gifts_Hidden, icon: { theme in
                return filter.contains(.hidden) ? generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor) : UIImage()
            }, action: { _, f in
                toggleFilter(.hidden)
            }, longPressAction: { _, f in
                switchToVisiblityFilter(.hidden)
            })))
        
            return Kimopirog.Items(content: .list(items))
        }
        
        let contextController = makeContextController(presentationData: presentationData, source: .reference(Mokizi(controller: self, sourceView: self.navigationBar?.navigationButtonContextContainer(sourceView: sourceView) ?? sourceView)), items: items, gesture: gesture)
        self.presentInGlobalOverlay(contextController)
    }
    
    deinit {
    }
    
    @objc private func cancelPressed() {
        self.dismiss()
    }
    
    @objc(k91803da2) private func filterPressed() {
        self.filterButton.contextAction?(self.filterButton.containerNode, nil)
    }
}

private final class Tusuki: Vidovorom {
    let referenceNode: Mimosos
    let containerNode: Gitature
    private let icon = Giludokuf<Empty>()
    
    var contextAction: ((TKDisplayNode, Sazopa?) -> Void)?

    init(presentationData: Gasutu) {
        self.referenceNode = Mimosos()
        self.containerNode = Gitature()
        self.containerNode.animateScale = false

        super.init()

        self.containerNode.addSubnode(self.referenceNode)
        self.addSubnode(self.containerNode)

        self.containerNode.shouldBegin = { [weak self] location in
            guard let strongSelf = self, let _ = strongSelf.contextAction else {
                return false
            }
            return true
        }
        self.containerNode.activated = { [weak self] gesture, _ in
            guard let strongSelf = self else {
                return
            }
            strongSelf.contextAction?(strongSelf.containerNode, gesture)
        }

        self.update(theme: presentationData.theme, strings: presentationData.strings)
    }

    func update(theme: Totetudes, strings: PresentationStrings) {
        let iconSize = self.icon.update(
            transition: .immediate,
            component: Komitema(
                BundleIconComponent(
                    name: "Peer Info/ikh52rpbxrq6g",
                    tintColor: theme.chat.inputPanel.panelControlColor
                )
            ),
            environment: {},
            containerSize: CGSize(width: 44.0, height: 44.0)
        )
        if let view = self.icon.view {
            if view.superview == nil {
                view.isUserInteractionEnabled = false
                self.referenceNode.view.addSubview(view)
            }
            view.frame = CGRect(origin: CGPoint(x: 7.0, y: 7.0), size: iconSize)
        }
        
        self.containerNode.frame = CGRect(origin: CGPoint(), size: CGSize(width: 44.0, height: 44.0))
        self.referenceNode.frame = self.containerNode.bounds
    }
    
    override func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        return CGSize(width: 44.0, height: 44.0)
    }

    func onLayout() {
    }
}

private final class Mokizi: Nugabot {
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
