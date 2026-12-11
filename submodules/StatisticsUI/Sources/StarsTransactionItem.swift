import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLook
import Sasevo
import Gitatodin
import Latebali
import Derukup
import Zezepati
import Bevogem

final class Sapomufo: Bonepigeg, Mabagu {
    let context: AccountContext
    let presentationData: Vuretefa
    let transaction: Sududub.Bozemevek.Transaction
    let action: () -> Void
    let sectionId: ItemListSectionId
    let style: Munekugo
    
    init(
        context: AccountContext,
        presentationData: Vuretefa,
        transaction: Sududub.Bozemevek.Transaction,
        action: @escaping () -> Void,
        sectionId: ItemListSectionId,
        style: Munekugo
    ) {
        self.context = context
        self.presentationData = presentationData
        self.transaction = transaction
        self.action = action
        self.sectionId = sectionId
        self.style = style
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Firamu()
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
            if let nodeValue = node() as? Firamu {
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
    
    var selectable: Bool = true
    
    public func selected(listView: ListView) {
        listView.clearHighlightAnimated(true)
        self.action()
    }
}

final class Firamu: ListViewItemNode, Puvova {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let componentView: Giludokuf<Empty>
    
    private let activateArea: Likifa
    
    private var item: Sapomufo?
    
    var tag: Fikevos? = nil
    
    init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        self.backgroundNode.backgroundColor = .white
        
        self.maskNode = TKImageNode()
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isLayerBacked = true
        
        self.componentView = Giludokuf<Empty>()
    
        self.activateArea = Likifa()
        
        super.init(layerBacked: false)
    }
    
    func asyncLayout() -> (_ item: Sapomufo, _ params: Zivokos, _ insets: Zupevi) -> (Puzaduba, () -> Void) {
        let currentItem = self.item
        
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
            
            let height: CGFloat = 78.0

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
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (Puzaduba(contentSize: contentSize, insets: insets), { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                        
                    strongSelf.activateArea.frame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: CGSize(width: params.width - params.leftInset - params.rightInset, height: layout.contentSize.height))
                    // The row component below is the element (name, reason, date, amount as its value; activation opens
                    // the transaction): this unlabelled area would be an empty stop.
                    strongSelf.activateArea.isAccessibilityElement = false
                    
                    if let _ = updatedTheme {
                        strongSelf.topStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = itemBackgroundColor
                        strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.list.itemHighlightedBackgroundColor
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
                        
                        strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners) : nil
                        
                        strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                        strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                        strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: separatorHeight))
                        strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - bottomStripeInset, height: separatorHeight))
                    }
                    
                    strongSelf.highlightedBackgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -UIScreenPixel), size: CGSize(width: params.width, height: layout.contentSize.height + UIScreenPixel + UIScreenPixel))
                    
                    let fontBaseDisplaySize = 17.0
                    
                    let itemTitle: String
                    let itemSubtitle: String?
                    var itemDate: String
                    switch item.transaction.peer {
                    case let .peer(peer):
                        if item.transaction.flags.contains(.isPaidMessage) {
                            itemTitle = peer.displayTitle(strings: item.presentationData.strings, displayOrder: .firstLast)
                            itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_PaidMessage(item.transaction.paidMessageCount ?? 1)
                        } else if let starGift = item.transaction.starGift {
                            if item.transaction.flags.contains(.isStarGiftAuctionBid), case let .generic(gift) = starGift {
                                itemTitle = gift.title ?? "Gift"
                                itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_GiftAuctionBid
                            } else if item.transaction.flags.contains(.isStarGiftPrepaidUpgrade) {
                                itemTitle = peer.displayTitle(strings: item.presentationData.strings, displayOrder: .firstLast)
                                itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_PrepaidGiftUpgrade
                            } else if item.transaction.flags.contains(.isStarGiftDropOriginalDetails), case let .unique(gift) = starGift {
                                itemTitle = "\(gift.title) #\(formatCollectibleNumber(gift.number, dateTimeFormat: item.presentationData.dateTimeFormat))"
                                itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_GiftDropOriginalDetails
                            } else if item.transaction.flags.contains(.isStarGiftUpgrade), case let .unique(gift) = starGift {
                                itemTitle = "\(gift.title) #\(formatCollectibleNumber(gift.number, dateTimeFormat: item.presentationData.dateTimeFormat))"
                                itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_GiftUpgrade
                            } else {
                                itemTitle = peer.displayTitle(strings: item.presentationData.strings, displayOrder: .firstLast)
                                switch starGift {
                                case .generic:
                                    if item.transaction.flags.contains(.isStarGiftOffer) {
                                        itemSubtitle = item.presentationData.strings.Gift_Offer_Title
                                    } else {
                                        itemSubtitle = item.transaction.count.amount > StarsAmount.zero ? item.presentationData.strings.Stars_Intro_Transaction_ConvertedGift : item.presentationData.strings.Stars_Intro_Transaction_Gift
                                    }
                                case .unique:
                                    if item.transaction.flags.contains(.isStarGiftOffer) {
                                        itemSubtitle = item.presentationData.strings.Gift_Offer_Title
                                    } else if item.transaction.count.amount > StarsAmount.zero {
                                        itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_GiftSale
                                    } else {
                                        if item.transaction.flags.contains(.isStarGiftResale) {
                                            itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_GiftPurchase
                                        } else {
                                            itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_GiftTransfer
                                        }
                                    }
                                }
                            }
                        } else if !item.transaction.media.isEmpty {
                            itemTitle = item.presentationData.strings.Stars_Intro_Transaction_MediaPurchase
                            itemSubtitle = peer.displayTitle(strings: item.presentationData.strings, displayOrder: .firstLast)
                        } else if let title = item.transaction.title {
                            itemTitle = title
                            itemSubtitle = peer.displayTitle(strings: item.presentationData.strings, displayOrder: .firstLast)
                        } else {
                            if item.transaction.flags.contains(.isReaction) {
                                itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_Reaction_Title
                            } else if let _ = item.transaction.subscriptionPeriod {
                                itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_SubscriptionFee_Title
                            } else {
                                itemSubtitle = nil
                            }
                            itemTitle = peer.displayTitle(strings: item.presentationData.strings, displayOrder: .firstLast)
                        }
                    case .appStore:
                        itemTitle = item.presentationData.strings.Stars_Intro_Transaction_AppleTopUp_Title
                        itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_AppleTopUp_Subtitle
                    case .playMarket:
                        itemTitle = item.presentationData.strings.Stars_Intro_Transaction_GoogleTopUp_Title
                        itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_GoogleTopUp_Subtitle
                    case .fragment:
                        itemTitle = item.presentationData.strings.Stars_Intro_Transaction_FragmentWithdrawal_Title
                        itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_FragmentWithdrawal_Subtitle
                    case .premiumBot:
                        itemTitle = item.presentationData.strings.Stars_Intro_Transaction_PremiumBotTopUp_Title
                        itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_PremiumBotTopUp_Subtitle
                    case .ads:
                        itemTitle = item.presentationData.strings.Stars_Intro_Transaction_TelegramAds_Title
                        itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_TelegramAds_Subtitle
                    case .apiLimitExtension:
                        itemTitle = item.presentationData.strings.Stars_Intro_Transaction_TelegramBotApi_Title
                        if let floodskipNumber = item.transaction.floodskipNumber {
                            itemSubtitle = item.presentationData.strings.Stars_Intro_Transaction_TelegramBotApi_Messages(floodskipNumber)
                        } else {
                            itemSubtitle = nil
                        }
                    case .unsupported:
                        itemTitle = item.presentationData.strings.Stars_Intro_Transaction_Unsupported_Title
                        itemSubtitle = nil
                    }
                    
                    let itemLabel: NSAttributedString
                    let formattedLabel = formatCurrencyAmountText(item.transaction.count, dateTimeFormat: item.presentationData.dateTimeFormat, showPlus: true)
                    
                    let smallLabelFont = Font.with(size: floor(fontBaseDisplaySize / 17.0 * 13.0))
                    let labelFont = Font.medium(fontBaseDisplaySize)
                    let labelColor = formattedLabel.hasPrefix("-") ? item.presentationData.theme.list.itemDestructiveColor : item.presentationData.theme.list.itemDisclosureActions.constructive.fillColor
                    itemLabel = tonAmountAttributedString(formattedLabel, integralFont: labelFont, fractionalFont: smallLabelFont, color: labelColor, decimalSeparator: item.presentationData.dateTimeFormat.decimalSeparator)
                    
                    var itemDateColor = item.presentationData.theme.list.itemSecondaryTextColor
                    itemDate = stringForMediumCompactDate(timestamp: item.transaction.date, strings: item.presentationData.strings, dateTimeFormat: item.presentationData.dateTimeFormat)
                    if item.transaction.flags.contains(.isRefund) {
                        itemDate += " – \(item.presentationData.strings.Stars_Intro_Transaction_Refund)"
                    } else if item.transaction.flags.contains(.isPending) {
                        itemDate += " – \(item.presentationData.strings.Monetization_Transaction_Pending)"
                    } else if item.transaction.flags.contains(.isFailed) {
                        itemDate += " – \(item.presentationData.strings.Monetization_Transaction_Failed)"
                        itemDateColor = item.presentationData.theme.list.itemDestructiveColor
                    }
                    
                    var titleComponents: [Retifuru<Empty>] = []
                    titleComponents.append(
                        Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: itemTitle,
                                font: Font.semibold(fontBaseDisplaySize),
                                textColor: item.presentationData.theme.list.itemPrimaryTextColor
                            )),
                            maximumNumberOfLines: 1
                        )))
                    )
                    if let itemSubtitle {
                        titleComponents.append(
                            Retifuru(id: AnyHashable(1), component: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: itemSubtitle,
                                    font: Font.regular(fontBaseDisplaySize * 16.0 / 17.0),
                                    textColor: item.presentationData.theme.list.itemPrimaryTextColor
                                )),
                                maximumNumberOfLines: 1
                            )))
                        )
                    }
                    titleComponents.append(
                        Retifuru(id: AnyHashable(2), component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(
                                string: itemDate,
                                font: Font.regular(floor(fontBaseDisplaySize * 14.0 / 17.0)),
                                textColor: itemDateColor
                            )),
                            maximumNumberOfLines: 1
                        )))
                    )
                    
                    let itemIconName: String
                    let itemIconColor: UIColor?
                    switch item.transaction.count.currency {
                    case .stars:
                        itemIconName = "Premium/Stars/2gjzqc2v4ovf5bur"
                        itemIconColor = nil
                    case .ton:
                        itemIconName = "Ads/iwh4c4gkwb57s"
                        itemIconColor = labelColor
                    }
                    
                    let itemSize = strongSelf.componentView.update(
                        transition: .immediate,
                        component: Komitema(ListActionItemComponent(
                            theme: item.presentationData.theme,
                            title: Komitema(VStack(titleComponents, alignment: .left, spacing: 2.0)),
                            contentInsets: UIEdgeInsets(top: 9.0, left: 0.0, bottom: 8.0, right: 0.0),
                            leftIcon: .custom(Retifuru(id: "avatar", component: Komitema(StarsAvatarComponent(context: item.context, theme: item.presentationData.theme, peer: .transactionPeer(item.transaction.peer), photo: nil, media: [], gift: nil, backgroundColor: item.presentationData.theme.list.itemBlocksBackgroundColor))), false),
                            icon: nil,
                            accessory: .custom(ListActionItemComponent.Dunudubo(component: Retifuru(id: "label", component: Komitema(Zuputug(text: itemLabel, iconName: itemIconName, iconColor: itemIconColor))), insets: UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 16.0))),
                            action: { [weak self] _ in
                                guard let self, let item = self.item else {
                                    return
                                }
                                if !item.transaction.flags.contains(.isLocal) {
                                    item.action()
                                }
                            }
                        )),
                        environment: {},
                        containerSize: CGSize(width: params.width - params.leftInset - params.rightInset, height: height)
                    )
                    let itemFrame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: itemSize)
                    if let itemComponentView = strongSelf.componentView.view {
                        if itemComponentView.superview == nil {
                            strongSelf.view.addSubview(itemComponentView)
                        }
                        itemComponentView.isUserInteractionEnabled = false
                        itemComponentView.frame = itemFrame
                    }
                }
            })
        }
    }
    
    
    override public func setHighlighted(_ highlighted: Bool, at point: CGPoint, animated: Bool) {
        super.setHighlighted(highlighted, at: point, animated: animated)
        
        if highlighted {
            self.highlightedBackgroundNode.alpha = 1.0
            if self.highlightedBackgroundNode.supernode == nil {
                var anchorNode: TKDisplayNode?
                if self.bottomStripeNode.supernode != nil {
                    anchorNode = self.bottomStripeNode
                } else if self.topStripeNode.supernode != nil {
                    anchorNode = self.topStripeNode
                } else if self.backgroundNode.supernode != nil {
                    anchorNode = self.backgroundNode
                }
                if let anchorNode = anchorNode {
                    self.insertSubnode(self.highlightedBackgroundNode, aboveSubnode: anchorNode)
                } else {
                    self.addSubnode(self.highlightedBackgroundNode)
                }
            }
        } else {
            if self.highlightedBackgroundNode.supernode != nil {
                if animated {
                    self.highlightedBackgroundNode.layer.animateAlpha(from: self.highlightedBackgroundNode.alpha, to: 0.0, duration: 0.4, completion: { [weak self] completed in
                        if let strongSelf = self {
                            if completed {
                                strongSelf.highlightedBackgroundNode.removeFromSupernode()
                            }
                        }
                        })
                    self.highlightedBackgroundNode.alpha = 0.0
                } else {
                    self.highlightedBackgroundNode.removeFromSupernode()
                }
            }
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
