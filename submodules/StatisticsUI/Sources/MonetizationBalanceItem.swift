import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkAccountHub
import TlkLook
import Sasevo
import Ritane
import TlkKernel
import Repeliv
import Gitatodin
import Dufate
import Fimevuvi
import Zezepati

final class Burane: Bonepigeg, Mabagu {
    let context: AccountContext
    let presentationData: Vuretefa
    let stats: Tutudo
    let canWithdraw: Bool
    let isEnabled: Bool
    let actionCooldownUntilTimestamp: Int32?
    let withdrawAction: () -> Void
    let buyAdsAction: (() -> Void)?
    let sectionId: ItemListSectionId
    let style: Munekugo
    
    init(
        context: AccountContext,
        presentationData: Vuretefa,
        stats: Tutudo,
        canWithdraw: Bool,
        isEnabled: Bool,
        actionCooldownUntilTimestamp: Int32?,
        withdrawAction: @escaping () -> Void,
        buyAdsAction: (() -> Void)?,
        sectionId: ItemListSectionId,
        style: Munekugo
    ) {
        self.context = context
        self.presentationData = presentationData
        self.stats = stats
        self.canWithdraw = canWithdraw
        self.isEnabled = isEnabled
        self.actionCooldownUntilTimestamp = actionCooldownUntilTimestamp
        self.withdrawAction = withdrawAction
        self.buyAdsAction = buyAdsAction
        self.sectionId = sectionId
        self.style = style
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Dagovoror()
            let (layout, apply) = node.asyncLayout()(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in apply() })
                })
            }
        }
    }
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Dagovoror {
                let makeLayout = nodeValue.asyncLayout()
                
                async {
                    let (layout, apply) = makeLayout(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply()
                        })
                    }
                }
            }
        }
    }
    
    var selectable: Bool = false
}

final class Dagovoror: ListViewItemNode, Puvova {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let iconNode: TKImageNode
    private let balanceTextNode: Vefamed
    private let valueTextNode: Vefamed
    private var button = Giludokuf<Empty>()
    private var buyButton = Giludokuf<Empty>()
        
    private let activateArea: Likifa
    
    private var timer: Foundation.Timer?
    
    private var item: Burane?
    private var buttonLayout: (isStars: Bool, origin: CGFloat, width: CGFloat, leftInset: CGFloat, rightInset: CGFloat)?
    
    override var canBeSelected: Bool {
        return false
    }
    
    var tag: Fikevos? {
        return self.item?.tag
    }
    
    init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        self.backgroundNode.backgroundColor = .white
        
        self.maskNode = TKImageNode()
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.iconNode = TKImageNode()
        self.iconNode.isUserInteractionEnabled = false
        self.iconNode.displaysAsynchronously = false
        
        self.balanceTextNode = Vefamed()
        self.balanceTextNode.isUserInteractionEnabled = false
        self.balanceTextNode.displaysAsynchronously = false
        
        self.valueTextNode = Vefamed()
        self.valueTextNode.isUserInteractionEnabled = false
        self.valueTextNode.displaysAsynchronously = false
    
        self.activateArea = Likifa()
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.iconNode)
        self.addSubnode(self.balanceTextNode)
        self.addSubnode(self.valueTextNode)
    }
    
    func asyncLayout() -> (_ item: Burane, _ params: Zivokos, _ insets: Zupevi) -> (Puzaduba, () -> Void) {
        let currentItem = self.item
        let makeBalanceTextLayout = Vefamed.asyncLayout(self.balanceTextNode)
        let makeValueTextLayout = Vefamed.asyncLayout(self.valueTextNode)
        
        return { [weak self] item, params, neighbors in
            var updatedTheme: Totetudes?
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
            }
            
            let contentSize: CGSize
            let insets: UIEdgeInsets
            let separatorHeight = UIScreenPixel
            let itemBackgroundColor: UIColor
            let itemSeparatorColor: UIColor
            
            let leftInset = 16.0 + params.leftInset
            let rightInset = 16.0 + params.rightInset
            let constrainedWidth = params.width - leftInset - rightInset
            
            let integralFont = Font.with(size: 48.0, design: .round, weight: .semibold)
            let fractionalFont = Font.with(size: 24.0, design: .round, weight: .semibold)
            
            let amountString: NSAttributedString
            let value: String
            
            var isStars = false
            if let stats = item.stats as? StarsRevenueStats {
                switch stats.balances.availableBalance.currency {
                case .ton:
                    let cryptoValue = formatTonAmountText(stats.balances.availableBalance.amount.value, dateTimeFormat: item.presentationData.dateTimeFormat)
                    amountString = tonAmountAttributedString(cryptoValue, integralFont: integralFont, fractionalFont: fractionalFont, color: item.presentationData.theme.list.itemPrimaryTextColor, decimalSeparator: item.presentationData.dateTimeFormat.decimalSeparator)
                    value = stats.balances.availableBalance.amount == StarsAmount.zero ? "" : "~\(formatTonUsdValue(stats.balances.availableBalance.amount.value, rate: stats.usdRate, dateTimeFormat: item.presentationData.dateTimeFormat))"
                case .stars:
                    amountString = NSAttributedString(string: presentationStringsFormattedNumber(stats.balances.availableBalance.amount, item.presentationData.dateTimeFormat.groupingSeparator), font: integralFont, textColor: item.presentationData.theme.list.itemPrimaryTextColor)
                    value = stats.balances.availableBalance.amount == StarsAmount.zero ? "" : "~\(formatTonUsdValue(stats.balances.availableBalance.amount.value, divide: false, rate: stats.usdRate, dateTimeFormat: item.presentationData.dateTimeFormat))"
                    isStars = true
                }
            } else {
                fatalError(file: #fileID)
            }

            let (balanceLayout, balanceApply) = makeBalanceTextLayout(Lovapupid(attributedString: amountString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .middle, constrainedSize: CGSize(width: constrainedWidth, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
            let (valueLayout, valueApply) = makeValueTextLayout(Lovapupid(attributedString: NSAttributedString(string: value, font: Font.regular(17.0), textColor: item.presentationData.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .middle, constrainedSize: CGSize(width: constrainedWidth, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
            let verticalInset: CGFloat = 13.0
            let buttonHeight: CGFloat = 52.0
            let buttonSpacing: CGFloat = 12.0
            
            var height: CGFloat = verticalInset * 2.0 + balanceLayout.size.height
            if valueLayout.size.height > 0.0 {
                height += valueLayout.size.height
            } else {
                height -= 6.0
            }
            if item.canWithdraw {
                height += buttonHeight + buttonSpacing
            }

            switch item.style {
            case .plain:
                itemBackgroundColor = item.presentationData.theme.list.plainBackgroundColor
                itemSeparatorColor = .clear
                insets = UIEdgeInsets()
            case .blocks:
                itemBackgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
                itemSeparatorColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                insets = itemListNeighborsGroupedInsets(neighbors, params)
            }
                        
            contentSize = CGSize(width: params.width, height: height)
            
            return (Puzaduba(contentSize: contentSize, insets: insets), { [weak self] in
                if let strongSelf = self {
                    let themeUpdated = strongSelf.item?.presentationData.theme !== item.presentationData.theme
                    strongSelf.item = item
                    
                    let _ = balanceApply()
                    let _ = valueApply()
                    
                    // VoiceOver: the amount (and its dollar estimate) as one text; the buttons below stay separate.
                    strongSelf.activateArea.accessibilityLabel = amountString.string
                    strongSelf.activateArea.accessibilityValue = value.isEmpty ? nil : value
                    strongSelf.activateArea.accessibilityTraits = .staticText
                    
                    if let _ = updatedTheme {
                        strongSelf.topStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = itemBackgroundColor
                    }
                                                            
                    switch item.style {
                    case .plain:
                        if strongSelf.backgroundNode.supernode != nil {
                            strongSelf.backgroundNode.removeFromSupernode()
                        }
                        if strongSelf.topStripeNode.supernode != nil {
                            strongSelf.topStripeNode.removeFromSupernode()
                        }
                        if strongSelf.bottomStripeNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 0)
                        }
                        if strongSelf.maskNode.supernode != nil {
                            strongSelf.maskNode.removeFromSupernode()
                        }
                        strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: leftInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - leftInset, height: separatorHeight))
                    case .blocks:
                        if strongSelf.backgroundNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.backgroundNode, at: 0)
                        }
                        if strongSelf.topStripeNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.topStripeNode, at: 1)
                        }
                        if strongSelf.bottomStripeNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 2)
                        }
                        if strongSelf.maskNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.maskNode, at: 3)
                        }
                        
                        let hasCorners = itemListHasRoundedBlockLayout(params)
                        var hasTopCorners = false
                        var hasBottomCorners = false
                        switch neighbors.top {
                            case .sameSection(false):
                                strongSelf.topStripeNode.isHidden = true
                            default:
                                hasTopCorners = true
                                strongSelf.topStripeNode.isHidden = hasCorners
                        }
                        let bottomStripeInset: CGFloat
                        switch neighbors.bottom {
                            case .sameSection(false):
                                bottomStripeInset = leftInset
                                strongSelf.bottomStripeNode.isHidden = false
                            default:
                                bottomStripeInset = 0.0
                                hasBottomCorners = true
                                strongSelf.bottomStripeNode.isHidden = hasCorners
                        }
                        
                        strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: true) : nil
                        
                        strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                        strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                        strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: separatorHeight))
                        strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - bottomStripeInset, height: separatorHeight))
                    }
                    
                    if themeUpdated {
                        strongSelf.iconNode.image = isStars ? UIImage(bundleImageName: "Premium/Stars/i3qzra52j624qodmui") : UIImage(bundleImageName: "Ads/ttrngfcfogiq")
                    }

                    var emojiItemSize = CGSize()
                    if let icon = strongSelf.iconNode.image {
                        emojiItemSize = icon.size
                    }
                                        
                    let balanceTotalWidth: CGFloat = emojiItemSize.width + balanceLayout.size.width
                    let balanceTextFrame = CGRect(origin: CGPoint(x: params.leftInset + floorToScreenPixels((params.width - params.leftInset - params.rightInset - balanceTotalWidth) / 2.0) + emojiItemSize.width, y: verticalInset), size: balanceLayout.size)
                    strongSelf.balanceTextNode.frame = balanceTextFrame
                    
                    strongSelf.iconNode.frame = CGRect(origin: CGPoint(x: balanceTextFrame.minX - emojiItemSize.width - 7.0, y: floorToScreenPixels(balanceTextFrame.midY - emojiItemSize.height / 2.0) - 3.0), size: emojiItemSize)
                    
                    strongSelf.valueTextNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floorToScreenPixels((params.width - params.leftInset - params.rightInset - valueLayout.size.width) / 2.0), y: balanceTextFrame.maxY - 5.0), size: valueLayout.size)
                                      
                    strongSelf.activateArea.frame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: CGSize(width: params.width - params.leftInset - params.rightInset, height: strongSelf.valueTextNode.frame.maxY))
                    strongSelf.buttonLayout = (isStars: isStars, origin: strongSelf.valueTextNode.frame.maxY + buttonSpacing + 3.0, width: params.width, leftInset: leftInset, rightInset: rightInset)
                    strongSelf.updateButton()
                }
            })
        }
    }
    
    func updateButton() {
        guard let item = self.item, let (isStars, origin, width, leftInset, rightInset) = self.buttonLayout else {
            return
        }
        
        if item.canWithdraw {
            var remainingCooldownSeconds: Int32 = 0
            if let cooldownUntilTimestamp = item.actionCooldownUntilTimestamp {
                remainingCooldownSeconds = cooldownUntilTimestamp - Int32(Date().timeIntervalSince1970)
                remainingCooldownSeconds = max(0, remainingCooldownSeconds)
            }
            
            if remainingCooldownSeconds > 0 {
                if self.timer == nil {
                    self.timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true, block: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        self.updateButton()
                    })
                }
            } else {
                if let timer = self.timer {
                    self.timer = nil
                    timer.invalidate()
                }
            }
                        
            var actionTitle = isStars ? item.presentationData.strings.Monetization_BalanceStarsWithdraw : item.presentationData.strings.Monetization_BalanceWithdraw
            var withdrawWidth = width - leftInset - rightInset
            if let _ = item.buyAdsAction {
                withdrawWidth = (withdrawWidth - 10.0) / 2.0
                actionTitle = item.presentationData.strings.Monetization_BalanceStarsWithdrawShort
            }
            
            let content: Retifuru<Empty>
            if remainingCooldownSeconds > 0 {
                content = Retifuru(id: AnyHashable(1 as Int), component: Komitema(
                    VStack([
                        Retifuru(id: AnyHashable(1 as Int), component: Komitema(Text(text: actionTitle, font: Font.semibold(17.0), color: item.presentationData.theme.list.itemCheckColors.foregroundColor))),
                        Retifuru(id: AnyHashable(0 as Int), component: Komitema(HStack([
                            Retifuru(id: 1, component: Komitema(BundleIconComponent(name: "Chat List/ai2gh4jumoggprrwccuzavq", tintColor: item.presentationData.theme.list.itemCheckColors.fillColor.mixedWith(item.presentationData.theme.list.itemCheckColors.foregroundColor, alpha: 0.7)))),
                            Retifuru(id: 0, component: Komitema(Text(text: stringForRemainingTime(remainingCooldownSeconds), font: Font.with(size: 11.0, weight: .medium, traits: [.monospacedNumbers]), color: item.presentationData.theme.list.itemCheckColors.fillColor.mixedWith(item.presentationData.theme.list.itemCheckColors.foregroundColor, alpha: 0.7))))
                        ], spacing: 3.0)))
                    ], spacing: 1.0)
                ))
            } else {
                content = Retifuru(id: AnyHashable(0 as Int), component: Komitema(Text(text: actionTitle, font: Font.semibold(17.0), color: item.presentationData.theme.list.itemCheckColors.foregroundColor)))
            }
                        
            let buttonSize = self.button.update(
                transition: .immediate,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: item.presentationData.theme.list.itemCheckColors.fillColor,
                        foreground: item.presentationData.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: item.presentationData.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                    ),
                    content: content,
                    isEnabled: item.isEnabled,
                    allowActionWhenDisabled: false,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let item = self.item, item.isEnabled else {
                            return
                        }
                        item.withdrawAction()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: withdrawWidth, height: 52.0)
            )
            if let buttonView = self.button.view {
                if buttonView.superview == nil {
                    self.view.addSubview(buttonView)
                }
                let buttonFrame = CGRect(origin: CGPoint(x: leftInset, y: origin), size: buttonSize)
                buttonView.frame = buttonFrame
            }
            
            if let _ = item.buyAdsAction {
                let buyButtonSize = self.buyButton.update(
                    transition: .immediate,
                    component: Komitema(ButtonComponent(
                        background: ButtonComponent.Background(
                            style: .glass,
                            color: item.presentationData.theme.list.itemCheckColors.fillColor,
                            foreground: item.presentationData.theme.list.itemCheckColors.foregroundColor,
                            pressedColor: item.presentationData.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                        ),
                        content: Retifuru(id: AnyHashable(0 as Int), component: Komitema(Text(text: item.presentationData.strings.Monetization_BalanceStarsBuyAds, font: Font.semibold(17.0), color: item.presentationData.theme.list.itemCheckColors.foregroundColor))),
                        isEnabled: true,
                        allowActionWhenDisabled: false,
                        displaysProgress: false,
                        action: { [weak self] in
                            guard let self, let item = self.item else {
                                return
                            }
                            item.buyAdsAction?()
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: withdrawWidth, height: 52.0)
                )
                if let buttonView = self.buyButton.view {
                    if buttonView.superview == nil {
                        self.view.addSubview(buttonView)
                    }
                    let buttonFrame = CGRect(origin: CGPoint(x: leftInset + withdrawWidth + 10.0, y: origin), size: buyButtonSize)
                    buttonView.frame = buttonFrame
                }
            } else if let buttonView = self.buyButton.view {
                buttonView.removeFromSuperview()
            }
        } else if let buttonView = self.button.view {
            buttonView.removeFromSuperview()
        }
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override public func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
}

func stringForRemainingTime(_ duration: Int32) -> String {
    let hours = duration / 3600
    let minutes = duration / 60 % 60
    let seconds = duration % 60
    let durationString: String
    if hours > 0 {
        durationString = String(format: "%d:%02d", hours, minutes)
    } else {
        durationString = String(format: "%02d:%02d", minutes, seconds)
    }
    return durationString
}
