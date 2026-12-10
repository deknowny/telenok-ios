import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkLook
import Zezepati
import Ludamepim
import Fimevuvi
import Derukup
import Sibanula
import TlkAccountHub
import Kunovo
import Fapemib
import PresentationDataUtils
import Damodula
import Mivudur
import Nuvezup
import Sudased
import Nivudolus
import Sazatinog
import Lunedupe

final class Fubokate: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let craftContext: Lizogaveb
    let resaleContext: Fivulili
    let gift: StarGift.Gisinur
    let genericGift: StarGift.Vaveger
    let selectedGiftIds: Set<Int64>
    let selectingMainGift: Bool
    let starsTopUpOptions: Ludadet<[Neveve]?, Vudakuf>
    let selectGift: (Tofeminu) -> Void
    let dismiss: () -> Void
    let boundsUpdated: Nonofirer<Zikovidak.Nisevu>
    
    init(
        context: AccountContext,
        craftContext: Lizogaveb,
        resaleContext: Fivulili,
        gift: StarGift.Gisinur,
        genericGift: StarGift.Vaveger,
        selectedGiftIds: Set<Int64>,
        selectingMainGift: Bool,
        starsTopUpOptions: Ludadet<[Neveve]?, Vudakuf>,
        selectGift: @escaping (Tofeminu) -> Void,
        dismiss: @escaping () -> Void,
        boundsUpdated: Nonofirer<Zikovidak.Nisevu>
    ) {
        self.context = context
        self.craftContext = craftContext
        self.resaleContext = resaleContext
        self.gift = gift
        self.genericGift = genericGift
        self.selectedGiftIds = selectedGiftIds
        self.selectingMainGift = selectingMainGift
        self.starsTopUpOptions = starsTopUpOptions
        self.selectGift = selectGift
        self.dismiss = dismiss
        self.boundsUpdated = boundsUpdated
    }
    
    static func ==(lhs: Fubokate, rhs: Fubokate) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.gift != rhs.gift {
            return false
        }
        if lhs.selectedGiftIds != rhs.selectedGiftIds {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate {
        private let myGiftsTitle = Giludokuf<Empty>()
        private var gifts: [AnyHashable: Giludokuf<Empty>] = [:]
        private let myGiftsPlaceholder = Giludokuf<Empty>()
        private let loadingView = GiftLoadingShimmerView()
        
        
        private var craftState: Lizogaveb.Bozemevek?
        private var craftStateDisposable: Zinetu?
                
        private var availableGifts: [Tofeminu] = []
        private var giftMap: [Int64: Nopifi.Bozemevek.StarGift] = [:]
                
        private var availableSize: CGSize?
        private var currentBounds: CGRect?
        
        private var component: Fubokate?
        private weak var state: Ritovar?
        private var environment: Sadubeg.Environment?
        private var isUpdating: Bool = false
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.layer.cornerRadius = 40.0
            self.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
                        
            self.addSubview(self.loadingView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.craftStateDisposable?.dispose()
        }
        
        func updateScrolling(interactive: Bool, transition: Pefopo) -> CGFloat {
            guard let bounds = self.currentBounds, let availableSize = self.availableSize, let component = self.component, let environment = self.environment else {
                return 0.0
            }
            
            let visibleBounds = bounds.insetBy(dx: 0.0, dy: -10.0)
            
            var contentHeight: CGFloat = 88.0 + 32.0
            
            let itemSpacing: CGFloat = 10.0
            let itemSideInset = 16.0
            let itemsInRow: Int
            if availableSize.width > availableSize.height || availableSize.width > 480.0 {
                if case .tablet = environment.deviceMetrics.type {
                    itemsInRow = 4
                } else {
                    itemsInRow = 5
                }
            } else {
                itemsInRow = 3
            }
            let itemWidth = (availableSize.width - itemSideInset * 2.0 - itemSpacing * CGFloat(itemsInRow - 1)) / CGFloat(itemsInRow)
            let itemSize = CGSize(width: itemWidth, height: itemWidth)

            var isLoading = false
            if self.availableGifts.isEmpty, case .loading = (self.craftState?.dataState ?? .loading) {
                isLoading = true
            }
            let loadingTransition: Pefopo = .easeInOut(duration: 0.25)
            let loadingSize = CGSize(width: availableSize.width, height: 180.0)
            if isLoading {
                contentHeight += 120.0
                self.loadingView.update(size: loadingSize, theme: environment.theme, itemSize: itemSize, showFilters: false, isPlain: true, transition: .immediate)
                loadingTransition.setAlpha(view: self.loadingView, alpha: 1.0)
            } else {
                loadingTransition.setAlpha(view: self.loadingView, alpha: 0.0)
            }
            transition.setFrame(view: self.loadingView, frame: CGRect(origin: CGPoint(x: 0.0, y: contentHeight - 170.0), size: loadingSize))
            
            let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
            
            var itemFrame = CGRect(origin: CGPoint(x: itemSideInset, y: contentHeight), size: itemSize)
            var itemsHeight: CGFloat = 0.0
            var validIds: [AnyHashable] = []
            for gift in self.availableGifts {
                var isVisible = false
                if visibleBounds.intersects(itemFrame) {
                    isVisible = true
                }
                if isVisible {
                    let itemId = AnyHashable(gift.gift.id)
                    validIds.append(itemId)
                    
                    var itemTransition = transition
                    let visibleItem: Giludokuf<Empty>
                    if let current = self.gifts[itemId] {
                        visibleItem = current
                    } else {
                        visibleItem = Giludokuf()
                        self.gifts[itemId] = visibleItem
                        itemTransition = .immediate
                    }
                    
                    var ribbonColor: GiftItemComponent.Gibuga.Color = .blue
                    let ribbonText = "#\(gift.gift.number)"
                    for attribute in gift.gift.attributes {
                        if case let .backdrop(_, _, innerColor, outerColor, _, _, _) = attribute {
                            ribbonColor = .custom(outerColor, innerColor)
                            break
                        }
                    }
                    
                    let _ = visibleItem.update(
                        transition: itemTransition,
                        component: Komitema(
                            GiftItemComponent(
                                context: component.context,
                                style: .glass,
                                theme: environment.theme,
                                strings: environment.strings,
                                peer: nil,
                                subject: .uniqueGift(gift: gift.gift, price: nil),
                                ribbon: GiftItemComponent.Gibuga(text: ribbonText, font: .monospaced, color: ribbonColor, outline: nil),
                                badge: gift.gift.craftChancePermille.flatMap { "+\($0 / 10)%" },
                                resellPrice: nil,
                                isHidden: false,
                                isSelected: false,
                                isPinned: false,
                                isEditing: false,
                                mode: .grid,
                                action: { [weak self] in
                                    guard let self, let component = self.component, let environment = self.environment else {
                                        return
                                    }
                                    HapticFeedback().impact(.light)
                                    
                                    let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                                    if let profileGift = self.giftMap[gift.gift.id], let canCraftDate = profileGift.canCraftAt, currentTime < canCraftDate {
                                        let dateString = stringForFullDate(timestamp: canCraftDate, strings: environment.strings, dateTimeFormat: environment.dateTimeFormat)
                                        let alertController = textAlertController(
                                            context: component.context,
                                            title: environment.strings.Gift_Craft_Unavailable_Title,
                                            text: environment.strings.Gift_Craft_Unavailable_Text(dateString).string,
                                            actions: [
                                                Gabigo(type: .defaultAction, title: environment.strings.Common_OK, action: {})
                                            ],
                                            parseMarkdown: true
                                        )
                                        environment.controller()?.present(alertController, in: .window(.root))
                                        return
                                    }
                                    
                                    component.selectGift(gift)
                                    component.dismiss()
                                },
                                contextAction: { _, _ in }
                            )
                        ),
                        environment: {},
                        containerSize: itemSize
                    )
                    if let itemView = visibleItem.view {
                        if itemView.superview == nil {
                            if let _ = self.loadingView.superview {
                                self.insertSubview(itemView, belowSubview: self.loadingView)
                            } else {
                                self.addSubview(itemView)
                            }
                            if !transition.animation.isImmediate {
                                itemView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                            }
                        }
                        itemTransition.setFrame(view: itemView, frame: itemFrame)
                        
                        var canCraft = true
                        if let profileGift = self.giftMap[gift.gift.id], let canCraftDate = profileGift.canCraftAt, currentTime < canCraftDate {
                            canCraft = false
                        }
                        transition.setAlpha(view: itemView, alpha: canCraft ? 1.0 : 0.5)
                    }
                }
                
                itemsHeight = itemFrame.maxY - contentHeight
                
                itemFrame.origin.x += itemFrame.width + itemSpacing
                if itemFrame.maxX > availableSize.width {
                    itemFrame.origin.x = itemSideInset
                    itemFrame.origin.y += itemSize.height + itemSpacing
                }
            }
            
            var removeIds: [AnyHashable] = []
            for (id, item) in self.gifts {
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
                self.gifts.removeValue(forKey: id)
            }
                        
            if let state = self.craftState, case .ready = state.dataState, self.availableGifts.isEmpty {
                contentHeight += 10.0
                let myGiftsPlaceholderSize = self.myGiftsPlaceholder.update(
                    transition: .immediate,
                    component: Komitema(
                        MultilineTextComponent(
                            text: .plain(NSAttributedString(string: environment.strings.Gift_Craft_Select_NoGiftsFromCollection, font: Font.regular(13.0), textColor: environment.theme.list.itemSecondaryTextColor)),
                            horizontalAlignment: .center,
                            maximumNumberOfLines: 3,
                            lineSpacing: 0.1
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - 32.0, height: .greatestFiniteMagnitude)
                )
                let myGiftsPlaceholderFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - myGiftsPlaceholderSize.width) / 2.0), y: contentHeight), size: myGiftsPlaceholderSize)
                if let myGiftsPlaceholderView = self.myGiftsPlaceholder.view {
                    if myGiftsPlaceholderView.superview == nil {
                        self.addSubview(myGiftsPlaceholderView)
                    }
                    myGiftsPlaceholderView.frame = myGiftsPlaceholderFrame
                }
                contentHeight += myGiftsPlaceholderSize.height
                contentHeight += 32.0
            } else {
                contentHeight += itemsHeight
                contentHeight += 24.0
            }
            
            let bottomContentOffset = max(0.0, contentHeight - bounds.origin.y - bounds.height)
            if interactive, bottomContentOffset < 800.0 {
                Tafomefe.mainQueue().justDispatch {
                    component.craftContext.loadMore()
                }
            }
            
            return contentHeight
        }
                
        func update(component: Fubokate, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.availableSize = availableSize
            if self.component == nil {
                self.currentBounds = CGRect(origin: .zero, size: availableSize)
                
                component.boundsUpdated.connect { [weak self] update in
                    guard let self else {
                        return
                    }
                    self.currentBounds = update.bounds
                    let _ = self.updateScrolling(interactive: update.isInteractive, transition: .immediate)
                }
                
                let initialGiftItem = Tofeminu(
                    gift: component.gift,
                    reference: .slug(slug: component.gift.slug)
                )
                self.availableGifts = [
                    initialGiftItem
                ]
                
                self.craftStateDisposable = (component.craftContext.state
                |> deliverOnMainQueue).start(next: { [weak self] state in
                    guard let self else {
                        return
                    }
                    self.craftState = state
                    
                    var items: [Tofeminu] = []
                    var giftMap: [Int64: Nopifi.Bozemevek.StarGift] = [:]
                    var existingIds = Set<Int64>()
                    for gift in state.gifts {
                        guard let reference = gift.reference, case let .unique(uniqueGift) = gift.gift, !existingIds.contains(uniqueGift.id) else {
                            continue
                        }
                        existingIds.insert(uniqueGift.id)
                        
                        if component.selectingMainGift && uniqueGift.giftAddress != nil {
                            continue
                        }
                        
                        let giftItem = Tofeminu(
                            gift: uniqueGift,
                            reference: reference
                        )
                        giftMap[uniqueGift.id] = gift
   
                        if component.selectedGiftIds.contains(uniqueGift.id) {
                            continue
                        }
                        items.append(giftItem)
                    }
                    
                    self.availableGifts = items
                    self.giftMap = giftMap
                    
                    if !self.isUpdating {
                        self.state?.updated(transition: .spring(duration: 0.4))
                    }
                })
            }
            
            let environment = environment[Sadubeg.Environment.self].value
            
            // iPhone Duo: one side's safe inset is the side strip; the right margin is its own and centered
            // content is centered in the band between the insets. With equal insets these are the old values.
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let rightSideInset: CGFloat = 16.0 + environment.safeInsets.right
            
            self.component = component
            self.state = state
            self.environment = environment
            
            self.backgroundColor = environment.theme.actionSheet.opaqueItemBackgroundColor
                                    
            var contentHeight: CGFloat = 88.0
                                   
            let myGiftsTitleSize = self.myGiftsTitle.update(
                transition: transition,
                component: Komitema(
                    MultilineTextComponent(text: .plain(NSAttributedString(string: environment.strings.Gift_Craft_Select_YourGifts.uppercased(), font: Font.semibold(14.0), textColor: environment.theme.actionSheet.secondaryTextColor)))
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 100.0)
            )
            let myGiftsTitleFrame = CGRect(origin: CGPoint(x: 26.0, y: contentHeight), size: myGiftsTitleSize)
            if let myGiftsTitleView = self.myGiftsTitle.view {
                if myGiftsTitleView.superview == nil {
                    self.addSubview(myGiftsTitleView)
                }
                transition.setFrame(view: myGiftsTitleView, frame: myGiftsTitleFrame)
            }
            
            contentHeight += 32.0
                        
            contentHeight = self.updateScrolling(interactive: false, transition: transition)
            contentHeight += 90.0
                        
            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class SheetContainerComponent: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let craftContext: Lizogaveb
    let resaleContext: Fivulili
    let gift: StarGift.Gisinur
    let genericGift: StarGift.Vaveger
    let selectedGiftIds: Set<Int64>
    let selectingMainGift: Bool
    let starsTopUpOptions: Ludadet<[Neveve]?, Vudakuf>
    let selectGift: (Tofeminu) -> Void
    
    init(
        context: AccountContext,
        craftContext: Lizogaveb,
        resaleContext: Fivulili,
        gift: StarGift.Gisinur,
        genericGift: StarGift.Vaveger,
        selectedGiftIds: Set<Int64>,
        selectingMainGift: Bool,
        starsTopUpOptions: Ludadet<[Neveve]?, Vudakuf>,
        selectGift: @escaping (Tofeminu) -> Void
    ) {
        self.context = context
        self.craftContext = craftContext
        self.resaleContext = resaleContext
        self.gift = gift
        self.genericGift = genericGift
        self.selectedGiftIds = selectedGiftIds
        self.selectingMainGift = selectingMainGift
        self.starsTopUpOptions = starsTopUpOptions
        self.selectGift = selectGift
    }
    
    static func ==(lhs: SheetContainerComponent, rhs: SheetContainerComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.gift != rhs.gift {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }
    
    static var body: Body {
        let sheet = Child(ResizableSheetComponent<EnvironmentType>.self)
        let animateOut = StoredActionSlot(Action<Void>.self)
        
        let boundsUpdated = Nonofirer<Zikovidak.Nisevu>()
                        
        return { context in
            let component = context.component
            let environment = context.environment[EnvironmentType.self]
            
            let controller = environment.controller
            
            let dismiss: (Bool) -> Void = { animated in
                if animated {
                    animateOut.invoke(Action { _ in
                        if let controller = controller() {
                            controller.dismiss(completion: nil)
                        }
                    })
                } else {
                    if let controller = controller() {
                        controller.dismiss(completion: nil)
                    }
                }
            }
            
            let theme = environment.theme
                        
            let backgroundColor = environment.theme.list.modalPlainBackgroundColor
            
            let sheet = sheet.update(
                component: ResizableSheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(
                        Fubokate(
                            context: component.context,
                            craftContext: component.craftContext,
                            resaleContext: component.resaleContext,
                            gift: component.gift,
                            genericGift: component.genericGift,
                            selectedGiftIds: component.selectedGiftIds,
                            selectingMainGift: component.selectingMainGift,
                            starsTopUpOptions: component.starsTopUpOptions,
                            selectGift: component.selectGift,
                            dismiss: {
                                dismiss(true)
                            },
                            boundsUpdated: boundsUpdated
                        )
                    ),
                    titleItem: Komitema(
                        MultilineTextComponent(text: .plain(NSAttributedString(string: environment.strings.Gift_Craft_Select_Title, font: Font.semibold(17.0), textColor: environment.theme.actionSheet.primaryTextColor)))
                    ),
                    leftItem: Komitema(
                        GlassBarButtonComponent(
                            size: CGSize(width: 44.0, height: 44.0),
                            backgroundColor: nil,
                            isDark: theme.overallDarkAppearance,
                            state: .glass,
                            component: Retifuru(id: "close", component: Komitema(
                                BundleIconComponent(
                                    name: "Navigation/gu4kize6",
                                    tintColor: theme.chat.inputPanel.panelControlColor
                                )
                            )),
                            action: { _ in
                                dismiss(true)
                            }
                        )
                    ),
                    rightItem: nil,
                    bottomItem: nil,
                    backgroundColor: .color(backgroundColor),
                    isFullscreen: false,
                    animateOut: animateOut
                ),
                environment: {
                    environment
                    Zikovidak(
                        theme: theme,
                        statusBarHeight: environment.statusBarHeight,
                        safeInsets: environment.safeInsets,
                        inputHeight: 0.0,
                        metrics: environment.metrics,
                        deviceMetrics: environment.deviceMetrics,
                        isDisplaying: environment.value.isVisible,
                        isCentered: environment.presentsFloatingPanels,
                        screenSize: context.availableSize,
                        regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                        dismiss: { animated in
                            dismiss(animated)
                        },
                        boundsUpdated: boundsUpdated
                    )
                },
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            context.add(sheet
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
            )
                        
            return context.availableSize
        }
    }
}

final class Segoguge: Sadubeg {
    public init(
        context: AccountContext,
        craftContext: Lizogaveb,
        resaleContext: Fivulili,
        gift: StarGift.Gisinur,
        genericGift: StarGift.Vaveger,
        selectedGiftIds: Set<Int64>,
        selectingMainGift: Bool,
        starsTopUpOptions: Ludadet<[Neveve]?, Vudakuf>,
        selectGift: @escaping (Tofeminu) -> Void
    ) {
        super.init(
            context: context,
            component: SheetContainerComponent(
                context: context,
                craftContext: craftContext,
                resaleContext: resaleContext,
                gift: gift,
                genericGift: genericGift,
                selectedGiftIds: selectedGiftIds,
                selectingMainGift: selectingMainGift,
                starsTopUpOptions: starsTopUpOptions,
                selectGift: selectGift
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    fileprivate func dismissAllTooltips() {
        self.window?.forEachController({ controller in
            if let controller = controller as? Ronobo {
                controller.dismiss(inPlace: false)
            }
        })
        self.forEachController({ controller in
            if let controller = controller as? Ronobo {
                controller.dismiss(inPlace: false)
            }
            return true
        })
    }
    
    public func dismissAnimated() {
        self.dismissAllTooltips()
        
        if let view = self.node.hostView.findTaggedView(tag: ResizableSheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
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
