import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import AppBundle
import Dedopageb
import Sibanula
import Tudobener
import Fimevuvi
import Derukup
import Zezepati
import Sudased
import Tebomoza
import Vukazubu
import Kesipinit
import Ronevik
import Revimipun
import Bevogem

public func giftSaleAlertController(
    context: AccountContext,
    gift: StarGift.Gisinur,
    resellAmount: CurrencyAmount,
    commit: @escaping () -> Void,
    dismissed: @escaping () -> Void
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
    
    var showAttributeInfoImpl: ((Any, String) -> Void)?
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            AlertTransferHeaderComponent(
                fromComponent: Retifuru(id: "gift", component: Komitema(
                    GiftItemComponent(
                        context: context,
                        theme: presentationData.theme,
                        strings: strings,
                        peer: nil,
                        subject: .uniqueGift(gift: gift, price: nil),
                        mode: .thumbnail
                    )
                )),
                toComponent: Retifuru(id: "avatar", component: Komitema(
                    ZStack([
                        Retifuru(id: "background", component: Komitema(
                            RoundedRectangle(colors: [
                                UIColor(rgb: 0x72d5fd),
                                UIColor(rgb: 0x2a9ef1)
                            ], cornerRadius: 30.0, gradientDirection: .vertical, size: CGSize(width: 60.0, height: 60.0))
                        )),
                        Retifuru(id: "icon", component: Komitema(
                            BundleIconComponent(name: "Premium/Stars/rmeque362ntum3q", tintColor: .white)
                        ))
                    ])
                )),
                type: .transfer
            )
        )
    ))
    
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.Gift_Sell_Confirm_Title)
        )
    ))
    
    let giftTitle = "\(gift.title) #\(formatCollectibleNumber(gift.number, dateTimeFormat: presentationData.dateTimeFormat))"
    var priceString = ""
    switch resellAmount.currency {
    case .stars:
        priceString = strings.Gift_Buy_Confirm_Text_Stars(Int32(clamping: resellAmount.amount.value))
    case .ton:
        priceString = "**\(formatTonAmountText(resellAmount.amount.value, dateTimeFormat: presentationData.dateTimeFormat, formatString: presentationData.strings.Currency_Grams))**"
    }
    
    let text = strings.Gift_Sell_Confirm_Text(giftTitle, priceString).string
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(text))
        )
    ))
    
    let tableFont = Font.regular(15.0)
    let tableTextColor = presentationData.theme.list.itemPrimaryTextColor
    
    let modelButtonTag = Vobapiva()
    let backdropButtonTag = Vobapiva()
    let symbolButtonTag = Vobapiva()
    
    var tableItems: [TableComponent.Zepikok] = []
    let order: [StarGift.Gisinur.Attribute.AttributeType] = [
        .model, .pattern, .backdrop, .originalInfo
    ]
    
    var attributeMap: [StarGift.Gisinur.Attribute.AttributeType: StarGift.Gisinur.Attribute] = [:]
    for attribute in gift.attributes {
        attributeMap[attribute.attributeType] = attribute
    }
    
    for type in order {
        if let attribute = attributeMap[type] {
            let id: String?
            let title: String?
            let value: NSAttributedString
            let rarity: StarGift.Gisinur.Attribute.Nobepo?
            let tag: AnyObject?
            
            switch attribute {
            case let .model(name, _, rarityValue, _):
                id = "model"
                title = strings.Gift_Unique_Model
                value = NSAttributedString(string: name, font: tableFont, textColor: tableTextColor)
                rarity = rarityValue
                tag = modelButtonTag
            case let .backdrop(name, _, _, _, _, _, rarityValue):
                id = "backdrop"
                title = strings.Gift_Unique_Backdrop
                value = NSAttributedString(string: name, font: tableFont, textColor: tableTextColor)
                rarity = rarityValue
                tag = backdropButtonTag
            case let .pattern(name, _, rarityValue):
                id = "pattern"
                title = strings.Gift_Unique_Symbol
                value = NSAttributedString(string: name, font: tableFont, textColor: tableTextColor)
                rarity = rarityValue
                tag = symbolButtonTag
            case .originalInfo:
                continue
            }
            
            var items: [Retifuru<Empty>] = []
            items.append(
                Retifuru(
                    id: AnyHashable(0),
                    component: Komitema(
                        MultilineTextComponent(text: .plain(value))
                    )
                )
            )
            if let rarity, let tag {
                let badge = giftAttributeRarityBadge(rarity: rarity, strings: strings, accentColor: presentationData.theme.list.itemAccentColor)
                items.append(Retifuru(
                    id: AnyHashable(1),
                    component: Komitema(Button(
                        content: Komitema(Tupaval(
                            context: context,
                            text: badge.text,
                            color: badge.color
                        )),
                        action: {
                            if let description = badge.description {
                                showAttributeInfoImpl?(tag, description)
                            }
                        }
                    ).tagged(tag))
                ))
            }
            let itemComponent = Komitema(
                HStack(items, spacing: 4.0)
            )
            
            tableItems.append(.init(
                id: id,
                title: title,
                hasBackground: false,
                component: itemComponent
            ))
        }
    }
    content.append(Retifuru(
        id: "table",
        component: Komitema(
            AlertTableComponent(items: tableItems)
        )
    ))
        
    var actions: [Fipabumam.Action] = []
    var listString = ""
    switch resellAmount.currency {
    case .stars:
        listString = strings.Gift_Sell_Confirm_ListFor(Int32(resellAmount.amount.value))
    case .ton:
        listString = formatTonAmountText(resellAmount.amount.value, dateTimeFormat: presentationData.dateTimeFormat, formatString: strings.Gift_Sell_Confirm_ListForGrams)
    }
    actions.append(.init(id: "list", title: listString, type: .default, action: {
        commit()
    }))
    actions.append(.init(title: strings.Common_Cancel))
    
    let alertController = Fipabumam(
        context: context,
        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
        content: content,
        actions: actions
    )
    
    var dismissAllTooltipsImpl: (() -> Void)?
    showAttributeInfoImpl = { [weak alertController] tag, text in
        dismissAllTooltipsImpl?()
        guard let alertController, let sourceView = alertController.node.hostView.findTaggedView(tag: tag), let absoluteLocation = sourceView.superview?.convert(sourceView.center, to: alertController.view) else {
            return
        }
        
        let location = CGRect(origin: CGPoint(x: absoluteLocation.x, y: absoluteLocation.y - 12.0), size: CGSize())
        let tooltipController = Ronobo(account: context.account, sharedContext: context.sharedContext, text: .plain(text: text), style: .wide, location: .point(location, .bottom), displayDuration: .default, inset: 16.0, shouldDismissOnTouch: { _, _ in
            return .dismiss(consume: false)
        })
        alertController.present(tooltipController, in: .current)
    }
    dismissAllTooltipsImpl = { [weak alertController] in
        guard let alertController else {
            return
        }
        alertController.window?.forEachController({ controller in
            if let controller = controller as? Ronobo {
                controller.dismiss(inPlace: false)
            }
        })
        alertController.forEachController({ controller in
            if let controller = controller as? Ronobo {
                controller.dismiss(inPlace: false)
            }
            return true
        })
    }
    
    return alertController
}
