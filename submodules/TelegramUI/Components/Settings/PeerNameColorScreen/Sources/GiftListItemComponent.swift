import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import Sibanula
import Forubifet
import TlkLook
import TlkAccountHub
import Tudobener
import Bisebim
import Rifetup
import Derukup
import Semada
import Lunedupe

final class Tumenipup: Component {
    enum Subject {
        case profile
        case name
    }
    
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let subject: Subject
    let gifts: [StarGift.Gisinur]
    let starGifts: [StarGift]
    let selectedId: Int64?
    let selectionUpdated: (StarGift.Gisinur) -> Void
    let onTabChange: () -> Void
    let tag: AnyObject?
    let updated: (Pefopo) -> Void
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        subject: Subject,
        gifts: [StarGift.Gisinur],
        starGifts: [StarGift],
        selectedId: Int64?,
        selectionUpdated: @escaping (StarGift.Gisinur) -> Void,
        onTabChange: @escaping () -> Void,
        tag: AnyObject?,
        updated: @escaping (Pefopo) -> Void
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.subject = subject
        self.gifts = gifts
        self.starGifts = starGifts
        self.selectedId = selectedId
        self.selectionUpdated = selectionUpdated
        self.onTabChange = onTabChange
        self.tag = tag
        self.updated = updated
    }
    
    static func ==(lhs: Tumenipup, rhs: Tumenipup) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.subject != rhs.subject {
            return false
        }
        if lhs.gifts != rhs.gifts {
            return false
        }
        if lhs.starGifts != rhs.starGifts {
            return false
        }
        if lhs.selectedId != rhs.selectedId {
            return false
        }
        if lhs.tag !== rhs.tag {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView, Donogekif {
        public func matches(tag: Any) -> Bool {
            if let component = self.component, let componentTag = component.tag {
                let tag = tag as AnyObject
                if componentTag === tag {
                    return true
                }
            }
            return false
        }
        
        private let tabSelector = Giludokuf<Empty>()
        
        private var selectedGiftId: Int64 = 0
        private var resaleGiftsContexts: [Int64: Fivulili] = [:]
        private var resaleGiftsState: Fivulili.Bozemevek?
        private var resaleGiftsDisposable = Kuzapedu()
        
        private let emptyResultsAnimation = Giludokuf<Empty>()
        private let emptyResultsText = Giludokuf<Empty>()
        private let emptyResultsAction = Giludokuf<Empty>()
        
        private let loadingView = GiftLoadingShimmerView()
        
        private var giftItems: [AnyHashable: Giludokuf<Empty>] = [:]
        
        private(set) var visibleBounds: CGRect?
        
        private var cachedChevronImage: (UIImage, Totetudes)?
        
        private var component: Tumenipup?
        private var state: Ritovar?
        
        private var isUpdating: Bool = false
        
        override public init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.resaleGiftsDisposable.dispose()
        }
        
        func updateVisibleBounds(_ bounds: CGRect) {
            self.visibleBounds = bounds
            if !self.isUpdating {
                self.state?.updated()
            }
        }
        
        func loadMore() -> Bool {
            guard self.selectedGiftId != 0 else {
                return false
            }
            if let resaleGiftsContext = self.resaleGiftsContexts[self.selectedGiftId] {
                resaleGiftsContext.loadMore()
            }
            return true
        }
                
        func setSelectedGift(id: Int64) {
            guard let component = self.component, self.selectedGiftId != id else {
                return
            }
            
            let previousGiftId = self.selectedGiftId
            self.selectedGiftId = id
            
            if id == 0 {
                self.resaleGiftsState = nil
                self.resaleGiftsDisposable.set(nil)
            } else {
                if previousGiftId == 0 {
                    component.onTabChange()
                }
                
                let resaleGiftsContext: Fivulili
                if let current = self.resaleGiftsContexts[id] {
                    resaleGiftsContext = current
                } else {
                    resaleGiftsContext = Fivulili(account: component.context.account, giftId: id, forCrafting: false)
                    self.resaleGiftsContexts[id] = resaleGiftsContext
                }
                
                var isFirstTime = true
                self.resaleGiftsDisposable.set((resaleGiftsContext.state
                |> deliverOnMainQueue).start(next: { [weak self] state in
                    guard let self else {
                        return
                    }
                    self.resaleGiftsState = state
                    if !self.isUpdating {
                        let transition: Pefopo = isFirstTime ? .easeInOut(duration: 0.25) : .immediate
                        component.updated(transition)
                    }
                    isFirstTime = false
                }))
            }
            
            if !self.isUpdating {
                let transition: Pefopo = .easeInOut(duration: 0.25)
                component.updated(transition)
            }
        }
                
        func update(component: Tumenipup, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.component = component
            self.state = state
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                  
            let sideInset: CGFloat = self.selectedGiftId != 0 ? 18.0 : 16.0
            let edgeInset: CGFloat = 16.0
            var topInset: CGFloat = edgeInset
            let columnSpacing: CGFloat = self.selectedGiftId != 0 ? 14.0 : 10.0
            let rowSpacing: CGFloat = 10.0
            let itemsInRow = 3
            
            var tabSelectorItems: [TabSelectorComponent.Zepikok] = []
            tabSelectorItems.append(TabSelectorComponent.Zepikok(
                id: AnyHashable(Int64(0)),
                title: component.strings.ProfileColorSetup_MyGifts
            ))
            
            for gift in component.starGifts {
                guard case let .generic(gift) = gift, let title = gift.title, let resale = gift.availability?.resale, resale > 0 else {
                    continue
                }
                tabSelectorItems.append(TabSelectorComponent.Zepikok(
                    id: AnyHashable(gift.id),
                    content: .component(Komitema(
                        CollectionTabItemComponent(
                            context: component.context,
                            icon: .collection(gift.file),
                            title: title,
                            theme: component.theme
                        )
                    )),
                    isReorderable: false,
                    contextAction: nil
                ))
            }
            
            let tabSelectorSize = self.tabSelector.update(
                transition: transition,
                component: Komitema(TabSelectorComponent(
                    context: component.context,
                    colors: TabSelectorComponent.Colors(
                        foreground: component.theme.list.itemSecondaryTextColor,
                        selection: component.theme.list.itemSecondaryTextColor.withMultipliedAlpha(0.15),
                        simple: true
                    ),
                    theme: component.theme,
                    customLayout: TabSelectorComponent.CustomLayout(
                        font: Font.medium(14.0),
                        spacing: 2.0
                    ),
                    items: tabSelectorItems,
                    selectedId: AnyHashable(self.selectedGiftId),
                    reorderItem: nil,
                    setSelectedId: { [weak self] id in
                        guard let self, let idValue = id.base as? Int64 else {
                            return
                        }
                        self.setSelectedGift(id: idValue)
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - 14.0 * 2.0, height: 50.0)
            )
            if let tabSelectorView = self.tabSelector.view {
                if tabSelectorView.superview == nil {
                    tabSelectorView.alpha = 1.0
                    self.insertSubview(tabSelectorView, at: 0)
                }
                transition.setFrame(view: tabSelectorView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - tabSelectorSize.width) / 2.0), y: topInset), size: tabSelectorSize))
                
                topInset += tabSelectorSize.height + 16.0
            }
            
            var effectiveGifts: [StarGift.Gisinur] = []
            var isLoading = false
            if self.selectedGiftId == 0 {
                effectiveGifts = component.gifts
            } else if let resaleGiftsState = self.resaleGiftsState {
                var uniqueGifts: [StarGift.Gisinur] = []
                for gift in resaleGiftsState.gifts {
                    if case let .unique(uniqueGift) = gift {
                        if case let .peerId(peerId) = uniqueGift.owner, component.context.account.peerId == peerId {
                            continue
                        }
                        uniqueGifts.append(uniqueGift)
                    }
                }
                effectiveGifts = uniqueGifts
                
                if effectiveGifts.isEmpty, case .loading = resaleGiftsState.dataState {
                    isLoading = true
                }
            }
            
            let rowsCount = Int(ceil(CGFloat(effectiveGifts.count) / CGFloat(itemsInRow)))
            let itemWidth = floorToScreenPixels((availableSize.width - sideInset * 2.0 - columnSpacing * CGFloat(itemsInRow - 1)) / CGFloat(itemsInRow))
            let itemHeight: CGFloat = self.selectedGiftId == 0 ? itemWidth : 154.0
            var validIds: [AnyHashable] = []
            var itemFrame = CGRect(origin: CGPoint(x: sideInset, y: topInset), size: CGSize(width: itemWidth, height: itemHeight))
            
            var contentHeight = topInset + edgeInset + itemHeight * CGFloat(rowsCount) + rowSpacing * CGFloat(rowsCount - 1)

            let fadeTransition: Pefopo = .easeInOut(duration: 0.25)
            if self.selectedGiftId == 0 && effectiveGifts.isEmpty {
                let emptyTextSpacing: CGFloat = 16.0
                let emptyAnimationHeight: CGFloat = 100.0
                
                let emptyResultsAnimationSize = self.emptyResultsAnimation.update(
                    transition: .immediate,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(name: "Style")
                    )),
                    environment: {},
                    containerSize: CGSize(width: emptyAnimationHeight, height: emptyAnimationHeight)
                )
                
 
                let emptyText: String
                switch component.subject {
                case .profile:
                    emptyText = component.strings.ProfileColorSetup_NoProfileGiftsPlaceholder
                case .name:
                    emptyText = component.strings.ProfileColorSetup_NoNameGiftsPlaceholder
                }
                
                let emptyResultsTextSize = self.emptyResultsText.update(
                    transition: .immediate,
                    component: Komitema(
                        BalancedTextComponent(
                            text: .plain(NSAttributedString(string: emptyText, font: Font.regular(13.0), textColor: component.theme.list.itemSecondaryTextColor)),
                            horizontalAlignment: .center,
                            maximumNumberOfLines: 0
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: .greatestFiniteMagnitude)
                )
                
                if self.cachedChevronImage == nil || self.cachedChevronImage?.1 !== component.theme {
                    self.cachedChevronImage = (generateTintedImage(image: UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota"), color: component.theme.list.itemAccentColor)!, component.theme)
                }
                
                let buttonAttributedString = NSMutableAttributedString(string: component.strings.ProfileColorSetup_BrowseGiftsForPurchase, font: Font.regular(15.0), textColor: component.theme.list.itemAccentColor, paragraphAlignment: .center)
                if let range = buttonAttributedString.string.range(of: ">"), let chevronImage = self.cachedChevronImage?.0 {
                    buttonAttributedString.addAttribute(.attachment, value: chevronImage, range: NSRange(range, in: buttonAttributedString.string))
                }
                
                let emptyResultsActionSize = self.emptyResultsAction.update(
                    transition: .immediate,
                    component: Komitema(
                        PlainButtonComponent(
                            content: Komitema(MultilineTextComponent(
                                text: .plain(buttonAttributedString),
                                horizontalAlignment: .center,
                                maximumNumberOfLines: 0
                            )),
                            action: { [weak self] in
                                guard let self else {
                                    return
                                }
                                if case let .generic(gift) = component.starGifts.first {
                                    self.setSelectedGift(id: gift.id)
                                }
                            },
                            animateScale: false
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 3.0, height: 50.0)
                )
      
                let emptyTotalHeight = emptyResultsAnimationSize.height + emptyTextSpacing + emptyResultsTextSize.height + emptyTextSpacing + emptyResultsActionSize.height
                let emptyAnimationY = topInset
                
                let emptyResultsAnimationFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - emptyResultsAnimationSize.width) / 2.0), y: emptyAnimationY), size: emptyResultsAnimationSize)
                let emptyResultsTextFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - emptyResultsTextSize.width) / 2.0), y: emptyResultsAnimationFrame.maxY + emptyTextSpacing), size: emptyResultsTextSize)
                let emptyResultsActionFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - emptyResultsActionSize.width) / 2.0), y: emptyResultsTextFrame.maxY + emptyTextSpacing), size: emptyResultsActionSize)
                
                if let view = self.emptyResultsAnimation.view as? LottieComponent.Zezivadut {
                    if view.superview == nil {
                        view.alpha = 0.0
                        fadeTransition.setAlpha(view: view, alpha: 1.0)
                        self.addSubview(view)
                        view.playOnce()
                    }
                    view.frame = emptyResultsAnimationFrame
                }
                if let view = self.emptyResultsText.view {
                    if view.superview == nil {
                        view.alpha = 0.0
                        fadeTransition.setAlpha(view: view, alpha: 1.0)
                        self.addSubview(view)
                    }
                    view.frame = emptyResultsTextFrame
                }
                if let view = self.emptyResultsAction.view {
                    if view.superview == nil {
                        view.alpha = 0.0
                        fadeTransition.setAlpha(view: view, alpha: 1.0)
                        self.addSubview(view)
                    }
                    view.frame = emptyResultsActionFrame
                }
                
                contentHeight = topInset + emptyTotalHeight + 21.0
            } else {
                if let view = self.emptyResultsAnimation.view {
                    fadeTransition.setAlpha(view: view, alpha: 0.0, completion: { _ in
                        view.removeFromSuperview()
                    })
                }
                if let view = self.emptyResultsText.view {
                    fadeTransition.setAlpha(view: view, alpha: 0.0, completion: { _ in
                        view.removeFromSuperview()
                    })
                }
                if let view = self.emptyResultsAction.view {
                    fadeTransition.setAlpha(view: view, alpha: 0.0, completion: { _ in
                        view.removeFromSuperview()
                    })
                }
            }
            
            
            var index: Int32 = 0
            for gift in effectiveGifts {
                var isVisible = false
                if let visibleBounds = self.visibleBounds, visibleBounds.intersects(itemFrame) {
                    isVisible = true
                }
                if isVisible {
                    let id = gift.id
                    let itemId = AnyHashable(id)
                    validIds.append(itemId)
                    
                    var itemTransition = transition
                    let visibleItem: Giludokuf<Empty>
                    if let current = self.giftItems[itemId] {
                        visibleItem = current
                    } else {
                        visibleItem = Giludokuf()
                        self.giftItems[itemId] = visibleItem
                        itemTransition = .immediate
                    }
                                        
                    let subject: GiftItemComponent.Subject = .uniqueGift(
                        gift: gift,
                        price: self.selectedGiftId != 0 ? "# \(presentationStringsFormattedNumber(Int32(gift.resellAmounts?.first(where: { $0.currency == .stars })?.amount.value ?? 0), presentationData.dateTimeFormat.groupingSeparator))" : nil
                    )
                    
                    var ribbon: GiftItemComponent.Gibuga?
                    if self.selectedGiftId != 0 {
                        var ribbonColor: GiftItemComponent.Gibuga.Color = .blue
                        for attribute in gift.attributes {
                            if case let .backdrop(_, _, innerColor, outerColor, _, _, _) = attribute {
                                ribbonColor = .custom(outerColor, innerColor)
                                break
                            }
                        }
                        ribbon = GiftItemComponent.Gibuga(
                            text: "#\(gift.number)",
                            font: .monospaced,
                            color: ribbonColor
                        )
                    }
                    
                    let _ = visibleItem.update(
                        transition: itemTransition,
                        component: Komitema(
                            PlainButtonComponent(
                                content: Komitema(
                                    GiftItemComponent(
                                        context: component.context,
                                        style: .glass,
                                        theme: component.theme,
                                        strings: presentationData.strings,
                                        peer: nil,
                                        subject: subject,
                                        ribbon: ribbon,
                                        isHidden: false,
                                        isSelected: gift.id == component.selectedId,
                                        mode: self.selectedGiftId != 0 ? .generic : .grid
                                    )
                                ),
                                effectAlignment: .center,
                                action: { [weak self] in
                                    guard let self, let component = self.component else {
                                        return
                                    }
                                    component.selectionUpdated(gift)
                                },
                                animateAlpha: false,
                                // VoiceOver: the collectible as "Title #number", selected while it is the chosen one.
                                accessibility: Dibadoni(label: gift.title.contains("#\(gift.number)") ? gift.title : "\(gift.title) #\(gift.number)", traits: gift.id == component.selectedId ? .selected : [])
                            )
                        ),
                        environment: {},
                        containerSize: itemFrame.insetBy(dx: -2.0, dy: -2.0).size
                    )
                    if let itemView = visibleItem.view {
                        if itemView.superview == nil {
                            if self.loadingView.superview != nil {
                                self.insertSubview(itemView, at: self.subviews.count - 2)
                            } else {
                                self.insertSubview(itemView, at: self.subviews.count - 1)
                            }
                            
                            if !transition.animation.isImmediate {
                                itemView.layer.animateScale(from: 0.01, to: 1.0, duration: 0.25)
                                itemView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                            }
                        }
                        itemTransition.setFrame(view: itemView, frame: itemFrame.insetBy(dx: -2.0, dy: -2.0))
                    }
                }
                itemFrame.origin.x += itemFrame.width + columnSpacing
                if itemFrame.maxX > availableSize.width {
                    itemFrame.origin.x = sideInset
                    itemFrame.origin.y += itemFrame.height + rowSpacing
                }
                index += 1
            }
            
            var removeIds: [AnyHashable] = []
            for (id, item) in self.giftItems {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    if let itemView = item.view {
                        if !transition.animation.isImmediate {
                            itemView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.25, removeOnCompletion: false)
                            itemView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
                                itemView.removeFromSuperview()
                            })
                        } else {
                            itemView.removeFromSuperview()
                        }
                    }
                }
            }
            for id in removeIds {
                self.giftItems.removeValue(forKey: id)
            }
            
            let loadingTransition: Pefopo = .easeInOut(duration: 0.25)
            if isLoading {
                if let tabSelectorView = self.tabSelector.view {
                    if self.subviews.last !== tabSelectorView || self.loadingView.superview == nil {
                        self.addSubview(self.loadingView)
                        self.addSubview(tabSelectorView)
                    }
                }
                contentHeight = 568.0
                let loadingSize = CGSize(width: availableSize.width, height: contentHeight)
                self.loadingView.update(size: loadingSize, theme: component.theme, isPlain: true, transition: .immediate)
                transition.setFrame(view: self.loadingView, frame: CGRect(origin: CGPoint(x: 0.0, y: topInset - 50.0), size: loadingSize))
                loadingTransition.setAlpha(view: self.loadingView, alpha: 1.0)
            } else {
                loadingTransition.setAlpha(view: self.loadingView, alpha: 0.0)
            }
            
            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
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
