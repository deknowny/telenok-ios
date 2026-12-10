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
import Semada
import Fapemib
import Mogimorus
import Refazatos
import Fimevuvi
import Repeliv
import Vakozipi
import Latebali
import Bevogem
import Zezepati
import Gebiba
import Sasevo
import Domimog
import Fomezir
import Zaseruded
import Tepogaku

private let initialSubscriptionsDisplayedLimit: Int32 = 3

final class Gafavo: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let starsContext: Sududub
    let starsRevenueStatsContext: Tanodin
    let subscriptionsContext: Kabuvom?
    let openTransaction: (Sududub.Bozemevek.Transaction) -> Void
    let openSubscription: (Sududub.Bozemevek.Subscription) -> Void
    let buy: () -> Void
    let withdraw: () -> Void
    let showTimeoutTooltip: (Int32) -> Void
    let gift: () -> Void
    
    init(
        context: AccountContext,
        starsContext: Sududub,
        starsRevenueStatsContext: Tanodin,
        subscriptionsContext: Kabuvom?,
        openTransaction: @escaping (Sududub.Bozemevek.Transaction) -> Void,
        openSubscription: @escaping (Sududub.Bozemevek.Subscription) -> Void,
        buy: @escaping () -> Void,
        withdraw: @escaping () -> Void,
        showTimeoutTooltip: @escaping (Int32) -> Void,
        gift: @escaping () -> Void
    ) {
        self.context = context
        self.starsContext = starsContext
        self.starsRevenueStatsContext = starsRevenueStatsContext
        self.subscriptionsContext = subscriptionsContext
        self.openTransaction = openTransaction
        self.openSubscription = openSubscription
        self.buy = buy
        self.withdraw = withdraw
        self.showTimeoutTooltip = showTimeoutTooltip
        self.gift = gift
    }
    
    static func ==(lhs: Gafavo, rhs: Gafavo) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.starsContext !== rhs.starsContext {
            return false
        }
        return true
    }
    
    private final class Tofiva: UIScrollView {
        /// VoiceOver: the content top to bottom (the transactions container starts at the top of the content).
        var accessibilityOrder: (() -> [UIView])?
        
        override var accessibilityElements: [Any]? {
            get {
                if let accessibilityOrder = self.accessibilityOrder {
                    return accessibilityOrder().filter { $0.superview === self }
                }
                return super.accessibilityElements
            } set(value) {
                super.accessibilityElements = value
            }
        }
        
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
        
        override var contentOffset: CGPoint {
            set(value) {
                var value = value
                if value.y > self.contentSize.height - self.bounds.height {
                    value.y = max(0.0, self.contentSize.height - self.bounds.height)
                    self.bounces = false
                } else {
                    self.bounces = true
                }
                super.contentOffset = value
            } get {
                return super.contentOffset
            }
        }
    }
    
    class Zezivadut: UIView, UIScrollViewDelegate {
        private let scrollView: Tofiva
        private let topEdgeEffectView: Kevivapi
        
        private var currentSelectedPanelId: AnyHashable?
                
        private let scrollContainerView: UIView
        
        private let overscroll = Giludokuf<Empty>()
        private let fade = Giludokuf<Empty>()
        private let starView = Giludokuf<Empty>()
        private let titleView = Giludokuf<Empty>()
        private let descriptionView = Giludokuf<Empty>()
        
        private let proceedsView = Giludokuf<Empty>()
        private let balanceView = Giludokuf<Empty>()
        private let earnStarsSection = Giludokuf<Empty>()
        
        private let subscriptionsView = Giludokuf<Empty>()
        
        private let topBalanceTitleView = Giludokuf<Empty>()
        private let topBalanceValueView = Giludokuf<Empty>()
        private let topBalanceIconView = Giludokuf<Empty>()
                
        private let panelContainer = Giludokuf<Fifuri>()
                                
        private var component: Gafavo?
        private weak var state: Ritovar?
        private var navigationMetrics: (navigationHeight: CGFloat, titleCenterY: CGFloat)?
        /// iPhone Duo: the center of the band between the side safe insets (one of them is the side strip), which
        /// the header and the content are centered on; the full width's center elsewhere.
        private var bandCenterX: CGFloat?
        private var controller: (() -> ViewController?)?
        
        private var enableVelocityTracking: Bool = false
        private var previousVelocityM1: CGFloat = 0.0
        private var previousVelocity: CGFloat = 0.0
        
        private var ignoreScrolling: Bool = false
        
        private var stateDisposable: Zinetu?
        private var starsState: Sududub.Bozemevek?
        
        private var revenueStateDisposable: Zinetu?
        private var revenueState: StarsRevenueStats?
        
        private var previousBalance: StarsAmount?
        
        private var subscriptionsStateDisposable: Zinetu?
        private var subscriptionsState: Kabuvom.Bozemevek?
        private var subscriptionsExpanded = false
        private var subscriptionsMoreDisplayed: Int32 = 0
        
        private var allTransactionsContext: Gukimo?
        private var incomingTransactionsContext: Gukimo?
        private var outgoingTransactionsContext: Gukimo?
        
        private var cachedChevronImage: (UIImage, Totetudes)?
                
        override init(frame: CGRect) {
            self.scrollContainerView = UIView()
            self.scrollView = Tofiva()
            self.topEdgeEffectView = Kevivapi()
                                    
            super.init(frame: frame)
            
            self.scrollView.delaysContentTouches = true
            self.scrollView.canCancelContentTouches = true
            self.scrollView.clipsToBounds = false
            if #available(iOSApplicationExtension 11.0, iOS 11.0, *) {
                self.scrollView.contentInsetAdjustmentBehavior = .never
            }
            if #available(iOS 13.0, *) {
                self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            }
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.alwaysBounceHorizontal = false
            self.scrollView.scrollsToTop = false
            self.scrollView.delegate = self
            self.scrollView.clipsToBounds = true
            self.addSubview(self.scrollView)
            
            self.scrollView.addSubview(self.scrollContainerView)
            self.scrollView.accessibilityOrder = { [weak self] in
                guard let self else {
                    return []
                }
                return [
                    self.starView.view,
                    self.descriptionView.view,
                    self.proceedsView.view,
                    self.balanceView.view,
                    self.earnStarsSection.view,
                    self.subscriptionsView.view,
                    self.scrollContainerView
                ].compactMap { $0 }
            }

            self.topEdgeEffectView.alpha = 0.0
            self.topEdgeEffectView.isUserInteractionEnabled = false
            self.addSubview(self.topEdgeEffectView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.stateDisposable?.dispose()
            self.revenueStateDisposable?.dispose()
            self.subscriptionsStateDisposable?.dispose()
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            guard let result = super.hitTest(point, with: event) else {
                return nil
            }
            var currentParent: UIView? = result
            while true {
                if currentParent == nil || currentParent === self {
                    break
                }
                if let scrollView = currentParent as? UIScrollView {
                    if scrollView === self.scrollView {
                        break
                    }
                    if scrollView.isDecelerating && scrollView.contentOffset.y < -scrollView.contentInset.top {
                        return self.scrollView
                    }
                }
                currentParent = currentParent?.superview
            }
            return result
        }
        
        func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            self.enableVelocityTracking = true
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            guard !self.ignoreScrolling else {
                return
            }
            if self.enableVelocityTracking {
                self.previousVelocityM1 = self.previousVelocity
                if let value = (scrollView.value(forKey: (["_", tlkLit("ds4qyh33vmoeeqtby5undp6b5a")] as [String]).joined()) as? NSNumber)?.doubleValue {
                    self.previousVelocity = CGFloat(value)
                }
            }
            
            self.updateScrolling(transition: .immediate)
        }
        
        func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
            if !"".isEmpty, self.isLockedAtPanels(scrollBounds: scrollView.bounds), let panelContainerView = self.panelContainer.view as? Samoli.Zezivadut {
                panelContainerView.transferVelocity(self.previousVelocityM1)
            }
        }
        
        func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
            guard let _ = self.navigationMetrics else {
                return
            }
            
            let paneAreaExpansionDistance: CGFloat = 32.0
            let paneAreaExpansionFinalPoint: CGFloat = scrollView.contentSize.height - scrollView.bounds.height
            if targetContentOffset.pointee.y > paneAreaExpansionFinalPoint - paneAreaExpansionDistance && targetContentOffset.pointee.y < paneAreaExpansionFinalPoint {
                targetContentOffset.pointee.y = paneAreaExpansionFinalPoint
                self.enableVelocityTracking = false
                self.previousVelocity = 0.0
                self.previousVelocityM1 = 0.0
            }
        }
        
        func scrollToTop() {
            if let panelContainerView = self.panelContainer.view as? Samoli.Zezivadut, !panelContainerView.scrollToTop() {
                self.scrollView.setContentOffset(.zero, animated: true)
            }
        }

        private func isLockedAtPanels(scrollBounds: CGRect) -> Bool {
            guard let panelContainerView = self.panelContainer.view, panelContainerView.superview != nil, let navigationMetrics = self.navigationMetrics else {
                return false
            }
            let pinnedOffset = max(0.0, panelContainerView.frame.minY - navigationMetrics.navigationHeight)
            return abs(scrollBounds.minY - pinnedOffset) <= 1.0
        }
                
        private func updateScrolling(transition: Pefopo) {
            let scrollBounds = self.scrollView.bounds

            let edgeEffectAlpha = max(0.0, min(1.0, scrollBounds.minY / 20.0))
            transition.setAlpha(view: self.topEdgeEffectView, alpha: edgeEffectAlpha)
            
            let isLockedAtPanels = self.isLockedAtPanels(scrollBounds: scrollBounds)
            var topContentAlpha: CGFloat = 1.0
            
            if let navigationMetrics = self.navigationMetrics {
                let topInset: CGFloat = navigationMetrics.navigationHeight - 56.0
                
                let titleOffset: CGFloat
                let titleScale: CGFloat
                let titleOffsetDelta = (topInset + 160.0) - navigationMetrics.titleCenterY
                
                var topContentOffset = self.scrollView.contentOffset.y
                
                topContentOffset = topContentOffset + max(0.0, min(1.0, topContentOffset / titleOffsetDelta)) * 10.0
                titleOffset = topContentOffset
                let fraction = max(0.0, min(1.0, titleOffset / titleOffsetDelta))
                titleScale = 1.0 - fraction * 0.36
                
                let headerTransition: Pefopo = .immediate
                
                if let titleView = self.titleView.view {
                    let titlePosition = CGPoint(x: self.bandCenterX ?? scrollBounds.width / 2.0, y: max(topInset + 160.0 - titleOffset, navigationMetrics.titleCenterY))
                    
                    headerTransition.setPosition(view: titleView, position: titlePosition)
                    headerTransition.setScale(view: titleView, scale: titleScale)
                }
                
                let expansionDistance: CGFloat = 32.0
                var expansionDistanceFactor: CGFloat = abs(scrollBounds.maxY - self.scrollView.contentSize.height) / expansionDistance
                expansionDistanceFactor = isLockedAtPanels ? 0.0 : max(0.0, min(1.0, expansionDistanceFactor))

                if self.panelContainer.view?.superview != nil {
                    topContentAlpha = expansionDistanceFactor
                }
                
                if let panelContainerView = self.panelContainer.view as? Samoli.Zezivadut {
                    panelContainerView.updateNavigationMergeFactor(value: 1.0 - expansionDistanceFactor, transition: transition)
                }
                
                let topBalanceAlpha = 1.0 - expansionDistanceFactor
                if let view = self.topBalanceTitleView.view {
                    view.alpha = topBalanceAlpha
                }
                if let view = self.topBalanceValueView.view {
                    view.alpha = topBalanceAlpha
                }
                if let view = self.topBalanceIconView.view {
                    view.alpha = topBalanceAlpha
                }
            }

            for view in [self.descriptionView.view, self.proceedsView.view, self.balanceView.view, self.earnStarsSection.view, self.subscriptionsView.view] {
                if let view {
                    transition.setAlpha(view: view, alpha: topContentAlpha)
                }
            }
            
            let _ = self.panelContainer.updateEnvironment(
                transition: transition,
                environment: {
                    Fifuri(isScrollable: isLockedAtPanels)
                }
            )
        }
                
        private var isUpdating = false
        func update(component: Gafavo, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.component = component
            self.state = state
            
            var balanceUpdated = false
            if let starsState = self.starsState {
                if let previousBalance = self.previousBalance, starsState.balance != previousBalance {
                    balanceUpdated = true
                }
                self.previousBalance = starsState.balance
            }
            
            let environment = environment[Sadubeg.Environment.self].value
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            
            if self.stateDisposable == nil {
                self.stateDisposable = (component.starsContext.state
                |> deliverOnMainQueue).start(next: { [weak self] state in
                    guard let self else {
                        return
                    }
                    self.starsState = state
                    
                    if !self.isUpdating {
                        self.state?.updated()
                    }
                })
                
                self.revenueStateDisposable = (component.starsRevenueStatsContext.state
                |> deliverOnMainQueue).start(next: { [weak self] state in
                    guard let self else {
                        return
                    }
                    self.revenueState = state.stats
                    
                    if !self.isUpdating {
                        self.state?.updated()
                    }
                })
                
                if let subscriptionsContext = component.subscriptionsContext {
                    self.subscriptionsStateDisposable = (subscriptionsContext.state
                    |> deliverOnMainQueue).start(next: { [weak self] state in
                        guard let self else {
                            return
                        }
                        let isFirstTime = self.subscriptionsState == nil
                        if !state.subscriptions.isEmpty {
                            self.subscriptionsState = state
                        } else {
                            self.subscriptionsState = nil
                        }
                        
                        if !self.isUpdating {
                            self.state?.updated(transition: isFirstTime ? .immediate : .spring(duration: 0.4))
                        }
                    })
                }
            }
            
            let wasLockedAtPanels = self.isLockedAtPanels(scrollBounds: self.scrollView.bounds)
            
            self.controller = environment.controller
            
            let navigationTitleCenterY: CGFloat
            if environment.metrics.widthClass == .regular {
                navigationTitleCenterY = environment.navigationHeight - 60.0 / 2.0 + 2.0
            } else {
                navigationTitleCenterY = environment.statusBarHeight + (environment.navigationHeight - environment.statusBarHeight) / 2.0
            }
            self.navigationMetrics = (environment.navigationHeight, navigationTitleCenterY)
            let bandCenterX = environment.safeInsets.left + (availableSize.width - environment.safeInsets.left - environment.safeInsets.right) / 2.0
            self.bandCenterX = bandCenterX
            
            self.backgroundColor = environment.theme.list.blocksBackgroundColor

            let topEdgeEffectFrame = CGRect(
                origin: CGPoint(x: 0.0, y: -20.0),
                size: CGSize(width: availableSize.width, height: environment.navigationHeight + 44.0)
            )
            transition.setFrame(view: self.topEdgeEffectView, frame: topEdgeEffectFrame)
            self.topEdgeEffectView.update(
                content: environment.theme.list.blocksBackgroundColor,
                blur: true,
                rect: CGRect(origin: .zero, size: topEdgeEffectFrame.size),
                edge: .top,
                edgeSize: 64.0,
                transition: transition
            )
            
            var contentHeight: CGFloat = 0.0
                        
            let sideInsets: CGFloat = environment.safeInsets.left + environment.safeInsets.right + 16.0 * 2.0
            let bottomInset: CGFloat = environment.safeInsets.bottom
             
            if environment.statusBarHeight > 0.0 {
                contentHeight += environment.statusBarHeight
            } else {
                contentHeight += 12.0
            }
            
            let starTransition: Pefopo = .immediate
            
            var topBackgroundColor = environment.theme.list.plainBackgroundColor
            let bottomBackgroundColor = environment.theme.list.blocksBackgroundColor
            if environment.theme.overallDarkAppearance {
                topBackgroundColor = bottomBackgroundColor
            }
            
            let overscrollSize = self.overscroll.update(
                transition: .immediate,
                component: Komitema(Rectangle(color: topBackgroundColor)),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 1000.0)
            )
            let overscrollFrame = CGRect(origin: CGPoint(x: 0.0, y: -overscrollSize.height), size: overscrollSize)
            if let overscrollView = self.overscroll.view {
                if overscrollView.superview == nil {
                    self.scrollView.addSubview(overscrollView)
                }
                starTransition.setFrame(view: overscrollView, frame: overscrollFrame)
            }
            
            let fadeSize = self.fade.update(
                transition: .immediate,
                component: Komitema(RoundedRectangle(
                    colors: [
                        topBackgroundColor,
                        bottomBackgroundColor
                    ],
                    cornerRadius: 0.0,
                    gradientDirection: .vertical
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 1000.0)
            )
            let fadeFrame = CGRect(origin: CGPoint(x: 0.0, y: -fadeSize.height), size: fadeSize)
            if let fadeView = self.fade.view {
                if fadeView.superview == nil {
                    self.scrollView.addSubview(fadeView)
                }
                starTransition.setFrame(view: fadeView, frame: fadeFrame)
            }
            
            let headerComponent: Komitema<Empty>
            if component.starsContext.ton {
                headerComponent = Komitema(PremiumDiamondComponent(theme: environment.theme))
            } else {
                headerComponent = Komitema(PremiumStarComponent(
                    theme: environment.theme,
                    isIntro: true,
                    isVisible: true,
                    hasIdleAnimations: true,
                    colors: [
                        UIColor(rgb: 0xe57d02),
                        UIColor(rgb: 0xf09903),
                        UIColor(rgb: 0xf9b004),
                        UIColor(rgb: 0xfdd219)
                    ],
                    particleColor: UIColor(rgb: 0xf9b004),
                    backgroundColor: nil
                ))
            }
                    
            let starSize = self.starView.update(
                transition: .immediate,
                component: headerComponent,
                environment: {},
                containerSize: CGSize(width: min(414.0, availableSize.width), height: 220.0)
            )
            let starFrame = CGRect(
                origin: CGPoint(x: bandCenterX - starSize.width / 2.0, y: environment.navigationHeight - 56.0 - 30.0),
                size: starSize
            )
            if let starView = self.starView.view {
                if starView.superview == nil {
                    self.scrollView.addSubview(starView)
                }
                starTransition.setFrame(view: starView, frame: starFrame)
            }
            
            let titleString: String
            let descriptionString: String
            if component.starsContext.ton {
                titleString = environment.strings.Stars_Ton_Title
                descriptionString = environment.strings.Stars_Ton_Description
            } else {
                titleString = environment.strings.Stars_Intro_Title
                descriptionString = environment.strings.Stars_Intro_Description
            }
                       
            let titleSize = self.titleView.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: titleString, font: Font.bold(28.0), textColor: environment.theme.list.itemPrimaryTextColor)),
                        horizontalAlignment: .center,
                        truncationType: .end,
                        maximumNumberOfLines: 1
                    )
                ),
                environment: {},
                containerSize: availableSize
            )
            if let titleView = self.titleView.view {
                if titleView.superview == nil {
                    if let navigationBar = environment.controller()?.navigationBar {
                        // The page title ("Telegram Stars", "Gram Balance").
                        titleView.accessibilityTraits = .header
                        navigationBar.customOverBackgroundContentView.insertSubview(titleView, at: 0)
                    }
                }
                starTransition.setBounds(view: titleView, bounds: CGRect(origin: .zero, size: titleSize))
            }
            
            let topBalanceTitleSize = self.topBalanceTitleView.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: environment.strings.Stars_Intro_Balance,
                        font: Font.regular(14.0),
                        textColor: environment.theme.actionSheet.primaryTextColor
                    )),
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: 120.0, height: 100.0)
            )
            
            let formattedBalance: String
            if component.starsContext.ton {
                formattedBalance = formatTonAmountText(self.starsState?.balance.value ?? 0, dateTimeFormat: environment.dateTimeFormat)
            } else {
                formattedBalance = formatStarsAmountText(self.starsState?.balance ?? StarsAmount.zero, dateTimeFormat: environment.dateTimeFormat)
            }
            let smallLabelFont = Font.regular(11.0)
            let labelFont = Font.semibold(14.0)
            let balanceText = tonAmountAttributedString(formattedBalance, integralFont: labelFont, fractionalFont: smallLabelFont, color: environment.theme.actionSheet.primaryTextColor, decimalSeparator: environment.dateTimeFormat.decimalSeparator)
            
            let topBalanceValueSize = self.topBalanceValueView.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(balanceText),
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: 120.0, height: 100.0)
            )
            let topBalanceIconSize = self.topBalanceIconView.update(
                transition: .immediate,
                component: Komitema(BundleIconComponent(
                    name: component.starsContext.ton ? "Ads/ttrngfcfogiq" : "Premium/Stars/t4ka2fl6zjuvqzy",
                    tintColor:  nil,
                    maxSize: component.starsContext.ton ? CGSize(width: 12.0, height: 12.0) : nil
                )),
                environment: {},
                containerSize: availableSize
            )
            
            let topBalanceOriginY = navigationTitleCenterY - (topBalanceTitleSize.height + topBalanceValueSize.height) / 2.0
            // iPhone Duo, unfolded portrait: the balance sits in the bar's top row, so it moves left of the status island
            // as the bar's trailing buttons do (0 elsewhere).
            let topBalanceTitleFrame = CGRect(origin: CGPoint(x: availableSize.width - topBalanceTitleSize.width - 16.0 - environment.safeInsets.right - environment.navigationBarTrailingButtonsInset, y: topBalanceOriginY), size: topBalanceTitleSize)
            if let topBalanceTitleView = self.topBalanceTitleView.view {
                if topBalanceTitleView.superview == nil {
                    topBalanceTitleView.alpha = 0.0
                    if let navigationBar = environment.controller()?.navigationBar {
                        if let titleView = self.titleView.view, titleView.superview != nil {
                            navigationBar.customOverBackgroundContentView.insertSubview(topBalanceTitleView, aboveSubview: titleView)
                        } else {
                            navigationBar.customOverBackgroundContentView.insertSubview(topBalanceTitleView, at: 0)
                        }
                    }
                }
                starTransition.setFrame(view: topBalanceTitleView, frame: topBalanceTitleFrame)
            }
    
            let topBalanceValueFrame = CGRect(origin: CGPoint(x: availableSize.width - topBalanceValueSize.width - 16.0 - environment.safeInsets.right - environment.navigationBarTrailingButtonsInset, y: topBalanceTitleFrame.maxY), size: topBalanceValueSize)
            if let topBalanceValueView = self.topBalanceValueView.view {
                if topBalanceValueView.superview == nil {
                    topBalanceValueView.alpha = 0.0
                    if let navigationBar = environment.controller()?.navigationBar {
                        if let titleView = self.titleView.view, titleView.superview != nil {
                            navigationBar.customOverBackgroundContentView.insertSubview(topBalanceValueView, aboveSubview: titleView)
                        } else {
                            navigationBar.customOverBackgroundContentView.insertSubview(topBalanceValueView, at: 0)
                        }
                    }
                }
                starTransition.setFrame(view: topBalanceValueView, frame: topBalanceValueFrame)
            }
            
            var topBalanceIconFrame = CGRect(origin: CGPoint(x: topBalanceValueFrame.minX - topBalanceIconSize.width - 2.0, y: floorToScreenPixels(topBalanceValueFrame.midY - topBalanceIconSize.height / 2.0) - UIScreenPixel), size: topBalanceIconSize)
            if component.starsContext.ton {
                topBalanceIconFrame.origin.y += 1.0 - UIScreenPixel
            }
            if let topBalanceIconView = self.topBalanceIconView.view {
                if topBalanceIconView.superview == nil {
                    topBalanceIconView.alpha = 0.0
                    if let navigationBar = environment.controller()?.navigationBar {
                        if let titleView = self.titleView.view, titleView.superview != nil {
                            navigationBar.customOverBackgroundContentView.insertSubview(topBalanceIconView, aboveSubview: titleView)
                        } else {
                            navigationBar.customOverBackgroundContentView.insertSubview(topBalanceIconView, at: 0)
                        }
                    }
                }
                starTransition.setFrame(view: topBalanceIconView, frame: topBalanceIconFrame)
            }

            contentHeight += 197.0
            
            let descriptionSize = self.descriptionView.update(
                transition: .immediate,
                component: Komitema(
                    BalancedTextComponent(
                        text: .plain(NSAttributedString(string: descriptionString, font: Font.regular(15.0), textColor: environment.theme.list.itemPrimaryTextColor)),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 0,
                        lineSpacing: 0.2
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInsets - 8.0, height: 240.0)
            )
            let descriptionFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(bandCenterX - descriptionSize.width / 2.0), y: contentHeight + 20.0 - floor(descriptionSize.height / 2.0)), size: descriptionSize)
            if let descriptionView = self.descriptionView.view {
                if descriptionView.superview == nil {
                    self.scrollView.addSubview(descriptionView)
                }
                
                starTransition.setFrame(view: descriptionView, frame: descriptionFrame)
            }
    
            contentHeight += descriptionSize.height
            contentHeight += 29.0
            
            let withdrawAvailable = (self.revenueState?.balances.overallRevenue.amount.value ?? 0) > 0
            let tonWithdrawAvailable = (self.revenueState?.balances.availableBalance.amount ?? StarsAmount.zero) > StarsAmount.zero
             
            if component.starsContext.ton {
                let proceedsSize = self.proceedsView.update(
                    transition: .immediate,
                    component: Komitema(ListSectionComponent(
                        theme: environment.theme,
                        style: .glass,
                        header: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: environment.strings.Ton_ProceedsOverview.uppercased(),
                                font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                                textColor: environment.theme.list.freeTextColor
                            )),
                            maximumNumberOfLines: 0
                        )),
                        footer: nil,
                        items: [
                            Retifuru(id: 0, component: Komitema(Furami(
                                theme: environment.theme,
                                dateTimeFormat: environment.dateTimeFormat,
                                title: environment.strings.Ton_AvailableBalance,
                                value: self.revenueState?.balances.availableBalance ?? CurrencyAmount(amount: .zero, currency: .ton),
                                rate: self.revenueState?.usdRate ?? 0.0
                            ))),
                            Retifuru(id: 1, component: Komitema(Furami(
                                theme: environment.theme,
                                dateTimeFormat: environment.dateTimeFormat,
                                title: environment.strings.Ton_LifetimeProceeds,
                                value: self.revenueState?.balances.overallRevenue ?? CurrencyAmount(amount: .zero, currency: .ton),
                                rate: self.revenueState?.usdRate ?? 0.0
                            )))
                        ],
                        displaySeparators: false
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInsets, height: availableSize.height)
                )
                let proceedsFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(bandCenterX - proceedsSize.width / 2.0), y: contentHeight), size: proceedsSize)
                if let proceedsView = self.proceedsView.view {
                    if proceedsView.superview == nil {
                        self.scrollView.addSubview(proceedsView)
                    }
                    transition.setFrame(view: proceedsView, frame: proceedsFrame)
                }
                contentHeight += proceedsSize.height
                contentHeight += 31.0
            }
            
            let termsFont = Font.regular(13.0)
            let termsTextColor = environment.theme.list.freeTextColor
            let termsMarkdownAttributes = Gugigu(body: Bogobu(font: termsFont, textColor: termsTextColor), bold: Bogobu(font: termsFont, textColor: termsTextColor), link: Bogobu(font: termsFont, textColor: environment.theme.list.itemAccentColor), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            })
            
            let balanceInfoRawString = environment.strings.Ton_WithdrawViaFragment_Info
            let balanceInfoString = NSMutableAttributedString(attributedString: parseMarkdownIntoAttributedString(balanceInfoRawString, attributes: termsMarkdownAttributes, textAlignment: .natural))
            if self.cachedChevronImage == nil || self.cachedChevronImage?.1 !== environment.theme {
                self.cachedChevronImage = (generateTintedImage(image: UIImage(bundleImageName: "Contact List/fkxnkecyj4pghfv45joce"), color: environment.theme.list.itemAccentColor)!, environment.theme)
            }
            if let range = balanceInfoString.string.range(of: ">"), let chevronImage = self.cachedChevronImage?.0 {
                balanceInfoString.addAttribute(.attachment, value: chevronImage, range: NSRange(range, in: balanceInfoString.string))
            }
            
            let premiumConfiguration = Polefape.with(appConfiguration: component.context.currentAppConfiguration.with { $0 })
            let balanceSize = self.balanceView.update(
                transition: .immediate,
                component: Komitema(ListSectionComponent(
                    theme: environment.theme,
                    style: .glass,
                    header: nil,
                    footer: component.starsContext.ton ? Komitema(MultilineTextComponent(
                        text: .plain(balanceInfoString),
                        maximumNumberOfLines: 0,
                        highlightColor: environment.theme.list.itemAccentColor.withAlphaComponent(0.1),
                        highlightInset: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: -8.0),
                        highlightAction: { attributes in
                            if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                                return NSAttributedString.Key(rawValue: Vupepe.URL)
                            } else {
                                return nil
                            }
                        },
                        tapAction: { [weak self] attributes, _ in
                            if let controller = self?.controller?() as? StarsTransactionsScreen, let navigationController = controller.navigationController as? NavigationController {
                                component.context.sharedContext.openExternalUrl(context: component.context, urlContext: .generic, url: component.starsContext.ton ? environment.strings.Ton_WithdrawViaFragment_Info_URL : environment.strings.Stars_BotRevenue_Withdraw_Info_URL, forceExternal: false, presentationData: presentationData, navigationController: navigationController, dismissInput: {})
                            }
                        }
                    )) : nil,
                    items: [Retifuru(id: 0, component: Komitema(
                        Gufovotu(
                            theme: environment.theme,
                            strings: environment.strings,
                            dateTimeFormat: environment.dateTimeFormat,
                            count: self.starsState?.balance ?? StarsAmount.zero,
                            currency: component.starsContext.ton ? .ton : .stars,
                            rate: nil,
                            actionTitle: component.starsContext.ton ? environment.strings.Ton_WithdrawViaFragment : (withdrawAvailable ? environment.strings.Stars_Intro_BuyShort : environment.strings.Stars_Intro_Buy),
                            actionAvailable: (!premiumConfiguration.areStarsDisabled && !premiumConfiguration.isPremiumDisabled) && (!component.starsContext.ton || tonWithdrawAvailable),
                            actionIsEnabled: true,
                            actionIcon: component.starsContext.ton ? nil : Siruvuzek.itemListRoundTopupIcon(environment.theme),
                            action: { [weak self] in
                                guard let self, let component = self.component else {
                                    return
                                }
                                if component.starsContext.ton {
                                    component.withdraw()
                                } else {
                                    component.buy()
                                }
                            },
                            secondaryActionTitle: withdrawAvailable && !component.starsContext.ton ? environment.strings.Stars_Intro_Stats : nil,
                            secondaryActionIcon: withdrawAvailable && !component.starsContext.ton ? Siruvuzek.itemListStatsIcon(environment.theme) : nil,
                            secondaryAction: withdrawAvailable && !component.starsContext.ton ? { [weak self] in
                                guard let self, let component = self.component else {
                                    return
                                }
                                component.withdraw()
                            } : nil,
                            additionalAction: (premiumConfiguration.starsGiftsPurchaseAvailable && !premiumConfiguration.isPremiumDisabled && !component.starsContext.ton) ? Komitema(
                                Button(
                                    content: Komitema(
                                        HStack([
                                            Retifuru(
                                                id: "icon",
                                                component: Komitema(BundleIconComponent(name: "Premium/Stars/k4zx77y", tintColor: environment.theme.list.itemAccentColor))
                                            ),
                                            Retifuru(
                                                id: "label",
                                                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: environment.strings.Stars_Intro_GiftStars, font: Font.regular(17.0), textColor: environment.theme.list.itemAccentColor))))
                                            )
                                        ],
                                        spacing: 6.0)
                                    ),
                                    action: {
                                        component.gift()
                                    }
                                )
                            ) : nil
                        )
                    ))]
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInsets, height: availableSize.height)
            )
            let balanceFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(bandCenterX - balanceSize.width / 2.0), y: contentHeight), size: balanceSize)
            if let balanceView = self.balanceView.view {
                if balanceView.superview == nil {
                    self.scrollView.addSubview(balanceView)
                }
                starTransition.setFrame(view: balanceView, frame: balanceFrame)
            }
            contentHeight += balanceSize.height
            contentHeight += 34.0
            var lastSectionMaxY = balanceFrame.maxY
            
            var canJoinRefProgram = false
            if !component.starsContext.ton, let data = component.context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("bvgvgmqnku3vwisjkasyd3x2kx34xyeetl3wi")] {
                if let value = value as? Double {
                    canJoinRefProgram = value != 0.0
                } else if let value = value as? Bool {
                    canJoinRefProgram = value
                }
            }
            
            if canJoinRefProgram {
                let earnStarsSectionSize = self.earnStarsSection.update(
                    transition: .immediate,
                    component: Komitema(ListSectionComponent(
                        theme: environment.theme,
                        style: .glass,
                        header: nil,
                        footer: nil,
                        items: [
                            Retifuru(id: 0, component: Komitema(ListItemComponentAdaptor(
                                itemGenerator: Bopozobes(presentationData: Vuretefa(presentationData), icon: Fekote.earnStars, title: environment.strings.Monetization_EarnStarsInfo_Title, titleBadge: nil, label: environment.strings.Monetization_EarnStarsInfo_Text, labelStyle: .multilineDetailText, sectionId: 0, style: .blocks, action: {
                                }),
                                params: Zivokos(width: availableSize.width - sideInsets, leftInset: 0.0, rightInset: 0.0, availableHeight: 10000.0, isStandalone: true),
                                action: { [weak self] in
                                    guard let self, let component = self.component else {
                                        return
                                    }
                                    let _ = (component.context.sharedContext.makeAffiliateProgramSetupScreenInitialData(context: component.context, peerId: component.context.account.peerId, mode: .connectedPrograms)
                                    |> deliverOnMainQueue).startStandalone(next: { [weak self] initialData in
                                        guard let self, let component = self.component else {
                                            return
                                        }
                                        let setupScreen = component.context.sharedContext.makeAffiliateProgramSetupScreen(context: component.context, initialData: initialData)
                                        self.controller?()?.push(setupScreen)
                                    })
                                }
                            )))
                        ]
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInsets, height: availableSize.height)
                )
                let earnStarsSectionFrame = CGRect(origin: CGPoint(x: bandCenterX - earnStarsSectionSize.width / 2.0, y: contentHeight), size: earnStarsSectionSize)
                if let earnStarsSectionView = self.earnStarsSection.view {
                    if earnStarsSectionView.superview == nil {
                        self.scrollView.addSubview(earnStarsSectionView)
                    }
                    starTransition.setFrame(view: earnStarsSectionView, frame: earnStarsSectionFrame)
                }
                contentHeight += earnStarsSectionSize.height
                contentHeight += 44.0
                lastSectionMaxY = earnStarsSectionFrame.maxY
            }
            
            let fontBaseDisplaySize = 17.0
            var subscriptionsItems: [Retifuru<Empty>] = []
            if let subscriptionsState = self.subscriptionsState {
                var subscriptions = subscriptionsState.subscriptions
                var limit: Int32
                if self.subscriptionsExpanded {
                    limit = 25 + self.subscriptionsMoreDisplayed
                } else {
                    limit = initialSubscriptionsDisplayedLimit
                }
                subscriptions = Array(subscriptions.prefix(Int(limit)))
                
                for subscription in subscriptions {
                    var titleComponents: [Retifuru<Empty>] = []
                    titleComponents.append(
                        Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: subscription.peer.compactDisplayTitle,
                                font: Font.semibold(fontBaseDisplaySize),
                                textColor: environment.theme.list.itemPrimaryTextColor
                            )),
                            maximumNumberOfLines: 1
                        )))
                    )
                    let dateText: String
                    let dateValue = stringForDateWithoutYear(date: Date(timeIntervalSince1970: Double(subscription.untilDate)), strings: environment.strings)
                    var isExpired = false
                    if subscription.untilDate > Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970) {
                        if subscription.flags.contains(.isCancelled) {
                            dateText = environment.strings.Stars_Intro_Subscriptions_Expires(dateValue).string
                        } else {
                            dateText = environment.strings.Stars_Intro_Subscriptions_Renews(dateValue).string
                        }
                    } else {
                        dateText = environment.strings.Stars_Intro_Subscriptions_Expired(dateValue).string
                        if !subscription.flags.contains(.isCancelled) {
                            isExpired = true
                        }
                    }
                    
                    if let title = subscription.title {
                        let nameComponent = Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: title,
                                font: Font.regular(fontBaseDisplaySize * 16.0 / 17.0),
                                textColor: environment.theme.list.itemPrimaryTextColor
                            ))
                        ))
                        var nameGroupComponent: Komitema<Empty>
                        if let photo = subscription.photo {
                            nameGroupComponent = Komitema(
                                HStack([
                                    Retifuru(id: AnyHashable(0), component: Komitema(StarsAvatarComponent(context: component.context, theme: environment.theme, peer: nil, photo: photo, media: [], gift: nil, backgroundColor: .clear, size: CGSize(width: 19.0, height: 19.0)))),
                                    Retifuru(id: AnyHashable(1), component: nameComponent)
                                ], spacing: 6.0)
                            )
                        } else {
                            nameGroupComponent = nameComponent
                        }
                        titleComponents.append(
                            Retifuru(id: AnyHashable(1), component: nameGroupComponent)
                        )
                    }
                    
                    titleComponents.append(
                        Retifuru(id: AnyHashable(2), component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: dateText,
                                font: Font.regular(floor(fontBaseDisplaySize * 15.0 / 17.0)),
                                textColor: environment.theme.list.itemSecondaryTextColor
                            )),
                            maximumNumberOfLines: 1
                        )))
                    )
                    let labelComponent: Retifuru<Empty>
                    if subscription.flags.contains(.isCancelled) || isExpired {
                        labelComponent = Retifuru(id: "cancelledLabel", component: Komitema(
                            MultilineTextComponent(text: .plain(NSAttributedString(string: isExpired ? environment.strings.Stars_Intro_Subscriptions_ExpiredStatus : environment.strings.Stars_Intro_Subscriptions_Cancelled, font: Font.regular(floor(fontBaseDisplaySize * 13.0 / 17.0)), textColor: environment.theme.list.itemDestructiveColor)))
                        ))
                    } else {
                        let itemLabelColor = environment.theme.list.itemPrimaryTextColor
                        let itemLabel = NSAttributedString(string: "\(subscription.pricing.amount)", font: Font.medium(fontBaseDisplaySize), textColor: itemLabelColor)
                        let itemSublabel = NSAttributedString(string: environment.strings.Stars_Intro_Subscriptions_PerMonth, font: Font.regular(floor(fontBaseDisplaySize * 13.0 / 17.0)), textColor: environment.theme.list.itemSecondaryTextColor)
                        
                        labelComponent = Retifuru(id: "label", component: Komitema(Zuputug(text: itemLabel, subtext: itemSublabel)))
                    }
                    
                    subscriptionsItems.append(Retifuru(
                        id: subscription.id,
                        component: Komitema(
                            ListActionItemComponent(
                                theme: environment.theme,
                                style: .glass,
                                title: Komitema(VStack(titleComponents, alignment: .left, spacing: 2.0)),
                                contentInsets: UIEdgeInsets(top: 9.0, left: 0.0, bottom: 8.0, right: 0.0),
                                leftIcon: .custom(Retifuru(id: "avatar", component: Komitema(StarsAvatarComponent(context: component.context, theme: environment.theme, peer: .transactionPeer(.peer(subscription.peer)), photo: nil, media: [], gift: nil, backgroundColor: environment.theme.list.plainBackgroundColor))), false),
                                icon: nil,
                                accessory: .custom(ListActionItemComponent.Dunudubo(component: labelComponent, insets: UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 16.0))),
                                action: { [weak self] _ in
                                    guard let self, let component = self.component else {
                                        return
                                    }
                                    component.openSubscription(subscription)
                                }
                            )
                        )
                    ))
                }
                if subscriptionsState.canLoadMore {
                    subscriptionsItems.append(Retifuru(
                        id: "showMore",
                        component: Komitema(
                            ListActionItemComponent(
                                theme: environment.theme,
                                style: .glass,
                                title: Komitema(Text(
                                    text: environment.strings.Stars_Intro_Subscriptions_ShowMore,
                                    font: Font.regular(17.0),
                                    color: environment.theme.list.itemAccentColor
                                )),
                                leftIcon: .custom(
                                    Retifuru(
                                        id: "icon",
                                        component: Komitema(Image(
                                            image: Siruvuzek.downArrowImage(environment.theme),
                                            size: CGSize(width: 30.0, height: 30.0)
                                        ))
                                    ),
                                    false
                                ),
                                accessory: nil,
                                action: { [weak self] _ in
                                    guard let self, let component = self.component else {
                                        return
                                    }
                                    if self.subscriptionsExpanded {
                                        self.subscriptionsMoreDisplayed += 10
                                    } else {
                                        self.subscriptionsExpanded = true
                                    }
                                    self.state?.updated(transition: .spring(duration: 0.4))
                                    component.subscriptionsContext?.loadMore()
                                },
                                highlighting: .default,
                                updateIsHighlighted: { view, _ in
                                    
                                })
                        )
                    ))
                }
            }
            
            if !subscriptionsItems.isEmpty {
                let subscriptionsSize = self.subscriptionsView.update(
                    transition: transition,
                    component: Komitema(ListSectionComponent(
                        theme: environment.theme,
                        style: .glass,
                        header: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: environment.strings.Stars_Intro_Subscriptions_Title.uppercased(),
                                font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                                textColor: environment.theme.list.freeTextColor
                            )),
                            maximumNumberOfLines: 0
                        )),
                        footer: nil,
                        items: subscriptionsItems
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInsets, height: availableSize.height)
                )
                let subscriptionsFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(bandCenterX - subscriptionsSize.width / 2.0), y: contentHeight), size: subscriptionsSize)
                if let subscriptionsView = self.subscriptionsView.view {
                    if subscriptionsView.superview == nil {
                        self.scrollView.addSubview(subscriptionsView)
                    }
                    starTransition.setFrame(view: subscriptionsView, frame: subscriptionsFrame)
                }
                contentHeight += subscriptionsSize.height
                contentHeight += 44.0
                lastSectionMaxY = subscriptionsFrame.maxY
            }
            
            let initialTransactions = self.starsState?.transactions ?? []
            var panelItems: [Samoli.Zepikok] = []
            if !initialTransactions.isEmpty {
                let allTransactionsContext: Gukimo
                if let current = self.allTransactionsContext {
                    allTransactionsContext = current
                } else {
                    allTransactionsContext = component.context.engine.payments.peerStarsTransactionsContext(subject: .starsContext(component.starsContext), mode: .all)
                    self.allTransactionsContext = allTransactionsContext
                }
                
                let incomingTransactionsContext: Gukimo
                if let current = self.incomingTransactionsContext {
                    incomingTransactionsContext = current
                } else {
                    incomingTransactionsContext = component.context.engine.payments.peerStarsTransactionsContext(subject: .starsContext(component.starsContext), mode: .incoming)
                    self.incomingTransactionsContext = incomingTransactionsContext
                }
                
                let outgoingTransactionsContext: Gukimo
                if let current = self.outgoingTransactionsContext {
                    outgoingTransactionsContext = current
                } else {
                    outgoingTransactionsContext = component.context.engine.payments.peerStarsTransactionsContext(subject: .starsContext(component.starsContext), mode: .outgoing)
                    self.outgoingTransactionsContext = outgoingTransactionsContext
                }
                
                panelItems.append(Samoli.Zepikok(
                    id: "all",
                    title: environment.strings.Stars_Intro_AllTransactions,
                    panel: Komitema(Besivumi(
                        context: component.context,
                        transactionsContext: allTransactionsContext,
                        isAccount: true,
                        action: { transaction in
                            component.openTransaction(transaction)
                        }
                    ))
                ))
                
                panelItems.append(Samoli.Zepikok(
                    id: "incoming",
                    title: environment.strings.Stars_Intro_Incoming,
                    panel: Komitema(Besivumi(
                        context: component.context,
                        transactionsContext: incomingTransactionsContext,
                        isAccount: true,
                        action: { transaction in
                            component.openTransaction(transaction)
                        }
                    ))
                ))
                
                panelItems.append(Samoli.Zepikok(
                    id: "outgoing",
                    title: environment.strings.Stars_Intro_Outgoing,
                    panel: Komitema(Besivumi(
                        context: component.context,
                        transactionsContext: outgoingTransactionsContext,
                        isAccount: true,
                        action: { transaction in
                            component.openTransaction(transaction)
                        }
                    ))
                ))
            }
            
            var panelTransition = transition
            if balanceUpdated {
                panelTransition = .easeInOut(duration: 0.25)
            }
            
            if !panelItems.isEmpty {
                contentHeight = lastSectionMaxY + 22.0
                let panelContainerInset: CGFloat = 16.0
                let panelContainerCornerRadius: CGFloat = 26.0
                
                let panelContainerSize = self.panelContainer.update(
                    transition: panelTransition,
                    component: Komitema(Samoli(
                        theme: environment.theme,
                        strings: environment.strings,
                        dateTimeFormat: environment.dateTimeFormat,
                        insets: UIEdgeInsets(top: 0.0, left: environment.safeInsets.left + panelContainerInset, bottom: bottomInset, right: environment.safeInsets.right + panelContainerInset),
                        items: panelItems,
                        currentPanelUpdated: { [weak self] id, transition in
                            guard let self else {
                                return
                            }
                            self.currentSelectedPanelId = id
                            self.state?.updated(transition: transition)
                        }
                    )),
                    environment: {
                        Fifuri(isScrollable: wasLockedAtPanels)
                    },
                    containerSize: CGSize(width: availableSize.width, height: availableSize.height - environment.navigationHeight)
                )
                if let panelContainerView = self.panelContainer.view {
                    if panelContainerView.superview == nil {
                        self.scrollContainerView.addSubview(panelContainerView)
                    }
                    transition.setFrame(view: panelContainerView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - panelContainerSize.width) / 2.0), y: contentHeight), size: panelContainerSize))
                    transition.setCornerRadius(layer: panelContainerView.layer, cornerRadius: panelContainerCornerRadius)
                }
                contentHeight += panelContainerSize.height
            } else {
                self.panelContainer.view?.removeFromSuperview()
            }
            
            self.ignoreScrolling = true
            
            let contentOffset = self.scrollView.bounds.minY
            transition.setPosition(view: self.scrollView, position: CGRect(origin: CGPoint(), size: availableSize).center)
            let contentSize = CGSize(width: availableSize.width, height: contentHeight)
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }
            transition.setFrame(view: self.scrollContainerView, frame: CGRect(origin: CGPoint(), size: contentSize))
            
            var scrollViewBounds = self.scrollView.bounds
            scrollViewBounds.size = availableSize
            if wasLockedAtPanels, let panelContainerView = self.panelContainer.view {
                scrollViewBounds.origin.y = panelContainerView.frame.minY - environment.navigationHeight
            }
            transition.setBounds(view: self.scrollView, bounds: scrollViewBounds)
            
            if !wasLockedAtPanels && !transition.animation.isImmediate && self.scrollView.bounds.minY != contentOffset {
                let deltaOffset = self.scrollView.bounds.minY - contentOffset
                transition.animateBoundsOrigin(view: self.scrollView, from: CGPoint(x: 0.0, y: -deltaOffset), to: CGPoint(), additive: true)
            }
            
            self.ignoreScrolling = false
            
            self.updateScrolling(transition: transition)
            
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

@objc(Bemized) public final class StarsTransactionsScreen: Sadubeg {
    private let context: AccountContext
    private let starsContext: Sududub
    private let starsRevenueStatsContext: Tanodin
    private let subscriptionsContext: Kabuvom?
    
    private let options = Promise<[Neveve]>()
    
    private let navigateDisposable = Kuzapedu()
    
    private weak var tooltipScreen: Rutaba?
    private var timer: Foundation.Timer?
    
    public init(context: AccountContext, starsContext: Sududub, forceDark: Bool = false) {
        self.context = context
        self.starsContext = starsContext
        
        self.starsRevenueStatsContext = context.engine.payments.peerStarsRevenueContext(peerId: context.account.peerId, ton: starsContext.ton)
        if !starsContext.ton {
            self.subscriptionsContext = context.engine.payments.peerStarsSubscriptionsContext(starsContext: starsContext)
        } else {
            self.subscriptionsContext = nil
        }
        
        var buyImpl: (() -> Void)?
        var withdrawImpl: (() -> Void)?
        var showTimeoutTooltipImpl: ((Int32) -> Void)?
        var giftImpl: (() -> Void)?
        var openTransactionImpl: ((Sududub.Bozemevek.Transaction) -> Void)?
        var openSubscriptionImpl: ((Sududub.Bozemevek.Subscription) -> Void)?
        super.init(context: context, component: Gafavo(
            context: self.context,
            starsContext: self.starsContext,
            starsRevenueStatsContext: self.starsRevenueStatsContext,
            subscriptionsContext: self.subscriptionsContext,
            openTransaction: { transaction in
                openTransactionImpl?(transaction)
            },
            openSubscription: { subscription in
                openSubscriptionImpl?(subscription)
            },
            buy: {
                buyImpl?()
            },
            withdraw: {
                withdrawImpl?()
            },
            showTimeoutTooltip: { timestamp in
                showTimeoutTooltipImpl?(timestamp)
            },
            gift: {
                giftImpl?()
            }
        ), navigationBarAppearance: .transparent)
        
        self.navigationPresentation = .modalInLargeLayout
        
        self.options.set(.single([]) |> then(context.engine.payments.starsTopUpOptions()))
        
        openTransactionImpl = { [weak self] transaction in
            guard let self else {
                return
            }
            let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                guard let self, let peer else {
                    return
                }
                let controller = context.sharedContext.makeStarsTransactionScreen(context: context, transaction: transaction, peer: peer)
                self.push(controller)
            })
        }
        
        openSubscriptionImpl = { [weak self] subscription in
            guard let self else {
                return
            }
            let controller = context.sharedContext.makeStarsSubscriptionScreen(context: context, subscription: subscription, update: { [weak self] cancel in
                guard let self else {
                    return
                }
                if subscription.untilDate > Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970) {
                    var updated = false
                    
                    var hasLeft = false
                    var isKicked = false
                    if case let .channel(channel) = subscription.peer {
                        switch channel.participationStatus {
                        case .left:
                            hasLeft = true
                        case .kicked:
                            isKicked = true
                        default:
                            break
                        }
                    }
                    
                    if hasLeft && !subscription.flags.contains(.isCancelled) {
                        let _ = self.context.engine.payments.fulfillStarsSubscription(peerId: context.account.peerId, subscriptionId: subscription.id).startStandalone()
                        updated = true
                    } else if let _ = subscription.inviteHash, hasLeft && !isKicked && !subscription.flags.contains(.isCancelledByBot) {
                        let _ = self.context.engine.payments.fulfillStarsSubscription(peerId: context.account.peerId, subscriptionId: subscription.id).startStandalone()
                        updated = true
                    }
                    if !updated {
                        if subscription.flags.contains(.isCancelled) {
                            self.subscriptionsContext?.updateSubscription(id: subscription.id, cancel: false)
                        } else {
                            self.subscriptionsContext?.updateSubscription(id: subscription.id, cancel: true)
                        }
                    }
                } else {
                    if let inviteHash = subscription.inviteHash {
                        self.context.sharedContext.handleTextLinkAction(context: self.context, peerId: nil, navigateDisposable: self.navigateDisposable, controller: self, action: .tap, itemLink: .url(url: "https://t.me/+\(inviteHash)", concealed: false))
                    } else if let invoiceSlug = subscription.invoiceSlug {
                        self.context.sharedContext.handleTextLinkAction(context: self.context, peerId: nil, navigateDisposable: self.navigateDisposable, controller: self, action: .tap, itemLink: .url(url: "https://t.me/$\(invoiceSlug)", concealed: false))
                    }
                }
            })
            self.push(controller)
        }
        
        buyImpl = { [weak self] in
            guard let self else {
                return
            }
            let _ = (self.options.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak self] options in
                guard let self else {
                    return
                }
                let controller = context.sharedContext.makeStarsPurchaseScreen(context: context, starsContext: starsContext, options: options, purpose: .generic, targetPeerId: nil, customTheme: nil, completion: { [weak self] stars in
                    guard let self else {
                        return
                    }
                    self.starsContext.add(balance: StarsAmount(value: stars, nanos: 0))
                    
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    let resultController = Rutaba(
                        presentationData: presentationData,
                        content: .universal(
                            animation: "StarsBuy",
                            scale: 0.066,
                            colors: [:],
                            title: presentationData.strings.Stars_Intro_PurchasedTitle, 
                            text: presentationData.strings.Stars_Intro_PurchasedText(presentationData.strings.Stars_Intro_PurchasedText_Stars(Int32(clamping: stars))).string,
                            customUndoText: nil,
                            timeout: nil
                        ),
                        elevatedLayout: false,
                        action: { _ in return true})
                    self.present(resultController, in: .window(.root))
                })
                self.push(controller)
            })
        }
        
        withdrawImpl = { [weak self] in
            guard let self else {
                return
            }
            
            if self.starsContext.ton {
                let _ = (context.engine.peers.checkStarsRevenueWithdrawalAvailability()
                |> deliverOnMainQueue).start(error: { [weak self] error in
                    guard let self else {
                        return
                    }
                    let controller = revenueWithdrawalController(context: context, peerId: context.account.peerId, initialError: error, present: { [weak self] c, _ in
                        self?.present(c, in: .window(.root))
                    }, completion: { url in
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        context.sharedContext.openExternalUrl(context: context, urlContext: .generic, url: url, forceExternal: true, presentationData: presentationData, navigationController: nil, dismissInput: {})
                    })
                    self.present(controller, in: .window(.root))
                })
            } else {
                let controller = self.context.sharedContext.makeStarsStatisticsScreen(context: context, peerId: context.account.peerId, revenueContext: self.starsRevenueStatsContext)
                self.push(controller)
            }
        }
        
        showTimeoutTooltipImpl = { [weak self] cooldownUntilTimestamp in
            guard let self, self.tooltipScreen == nil else {
                return
            }
            
            let remainingCooldownSeconds = cooldownUntilTimestamp - Int32(Date().timeIntervalSince1970)
        
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            let content: Lubegaz = .universal(
                animation: "anim_clock",
                scale: 0.058,
                colors: [:],
                title: nil,
                text: presentationData.strings.Stars_Withdraw_Withdraw_ErrorTimeout(stringForRemainingTime(remainingCooldownSeconds)).string,
                customUndoText: nil,
                timeout: nil
            )
            let controller = Rutaba(presentationData: presentationData, content: content, elevatedLayout: false, position: .bottom, animateInAsReplacement: false, action: { _ in
                return true
            })
            self.tooltipScreen = controller
            self.present(controller, in: .window(.root))
            
            if remainingCooldownSeconds < 3600 {
                if self.timer == nil {
                    self.timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true, block: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        
                        if let tooltipScreen = self.tooltipScreen {
                            let remainingCooldownSeconds = cooldownUntilTimestamp - Int32(Date().timeIntervalSince1970)
                            let content: Lubegaz = .universal(
                                animation: "anim_clock",
                                scale: 0.058,
                                colors: [:],
                                title: nil,
                                text: presentationData.strings.Stars_Withdraw_Withdraw_ErrorTimeout(stringForRemainingTime(remainingCooldownSeconds)).string,
                                customUndoText: nil,
                                timeout: nil
                            )
                            tooltipScreen.content = content
                        } else {
                            if let timer = self.timer {
                                self.timer = nil
                                timer.invalidate()
                            }
                        }
                    })
                }
            }
        }
        
        giftImpl = { [weak self] in
            guard let self else {
                return
            }
            let _ = combineLatest(queue: Tafomefe.mainQueue(),
                self.options.get() |> take(1),
                self.context.account.stateManager.contactBirthdays |> take(1)
            ).start(next: { [weak self] options, birthdays in
                guard let self else {
                    return
                }
                let controller = self.context.sharedContext.makeStarsGiftController(context: self.context, birthdays: birthdays, completion: { [weak self] peerIds in
                    guard let self, let peerId = peerIds.first else {
                        return
                    }
                    let purchaseController = self.context.sharedContext.makeStarsPurchaseScreen(
                        context: self.context,
                        starsContext: starsContext,
                        options: options,
                        purpose: .gift(peerId: peerId),
                        targetPeerId: nil,
                        customTheme: nil,
                        completion: { [weak self] stars in
                            guard let self else {
                                return
                            }
                            
                            if let navigationController = self.navigationController as? NavigationController {
                                var controllers = navigationController.viewControllers
                                controllers = controllers.filter { !($0 is Fanekison) }
                                navigationController.setViewControllers(controllers, animated: true)
                            }
                            
                            Tafomefe.mainQueue().after(2.0) { [weak self] in
                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                let resultController = Rutaba(
                                    presentationData: presentationData,
                                    content: .universal(
                                        animation: tlkLit("fth3467iudbqdteoz7e5gudstdhwen2l"),
                                        scale: 0.066,
                                        colors: [:],
                                        title: nil,
                                        text: presentationData.strings.Stars_Intro_StarsSent(Int32(stars)),
                                        customUndoText: presentationData.strings.Stars_Intro_StarsSent_ViewChat,
                                        timeout: nil
                                    ),
                                    elevatedLayout: false,
                                    action: { [weak self] action in
                                        guard let self else {
                                            return false
                                        }

                                        if case .undo = action, let navigationController = self.navigationController as? NavigationController {
                                            let _ = (context.engine.data.get(
                                                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                                            )
                                            |> deliverOnMainQueue).start(next: { peer in
                                                guard let peer else {
                                                    return
                                                }
                                                context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, chatController: nil, context: context, chatLocation: .peer(peer), subject: nil, botStart: nil, updateTextInputState: nil, keepStack: .always, useExisting: true, purposefulAction: nil, scrollToEndIfExists: false, activateMessageSearch: nil, animated: true))
                                            })
                                        }
                                        return true
                                    })
                                self?.present(resultController, in: .window(.root))
                            }
                        }
                    )
                    self.push(purchaseController)
                })
                self.push(controller)
            })
        }
        
        self.starsContext.load(force: false)
        self.subscriptionsContext?.loadMore()
        
        self.scrollToTop = { [weak self] in
            guard let self else {
                return
            }
            if let componentView = self.node.hostView.componentView as? Gafavo.Zezivadut {
                componentView.scrollToTop()
            }
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.navigateDisposable.dispose()
    }
    
    public func update() {
        self.subscriptionsContext?.loadMore()
    }

    override public func preferredContentSizeForLayout(_ layout: Vilenilo) -> CGSize? {
        guard layout.metrics.widthClass == .regular else {
            return nil
        }
        return CGSize(
            width: min(480.0, layout.size.width - 20.0),
            height: min(layout.size.width, layout.size.height) - 88.0
        )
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
