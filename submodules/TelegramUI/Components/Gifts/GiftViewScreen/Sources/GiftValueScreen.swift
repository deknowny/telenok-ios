import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkAccountHub
import TlkLook
import PresentationDataUtils
import Gitatodin
import Ludamepim
import Pebivizot
import Derukup
import Sabusa
import Fimevuvi
import Fapemib
import Semada
import Repeliv
import Zezepati
import Bevogem
import Forubifet
import Sudased
import Tomiga
import Fegimopov
import Sibanula
import Nivudolus
import Revimipun

private final class Sokane: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let gift: StarGift
    let valueInfo: StarGift.Gisinur.Mokeli
    let animateOut: Nonofirer<Action<()>>
    let getController: () -> ViewController?
    
    init(
        context: AccountContext,
        gift: StarGift,
        valueInfo: StarGift.Gisinur.Mokeli,
        animateOut: Nonofirer<Action<()>>,
        getController: @escaping () -> ViewController?
    ) {
        self.context = context
        self.gift = gift
        self.valueInfo = valueInfo
        self.animateOut = animateOut
        self.getController = getController
    }
    
    static func ==(lhs: Sokane, rhs: Sokane) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.gift != rhs.gift {
            return false
        }
        if lhs.valueInfo != rhs.valueInfo {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        let lastSalePriceTag = Vobapiva()
        let floorPriceTag = Vobapiva()
        let averagePriceTag = Vobapiva()
        
        private let context: AccountContext
        private let animateOut: Nonofirer<Action<()>>
        private let getController: () -> ViewController?
        
        private var disposable: Zinetu?
        var initialized = false
        
        var starGiftsMap: [Int64: StarGift.Vaveger] = [:]
        
        var cachedStarImage: (UIImage, Totetudes)?
        var cachedSmallStarImage: (UIImage, Totetudes)?
        var cachedSubtitleStarImage: (UIImage, Totetudes)?
        var cachedTonImage: (UIImage, Totetudes)?
        
        var cachedChevronImage: (UIImage, Totetudes)?
        var cachedSmallChevronImage: (UIImage, Totetudes)?
                                        
        init(
            context: AccountContext,
            animateOut: Nonofirer<Action<()>>,
            getController: @escaping () -> ViewController?
        ) {
            self.context = context
            self.animateOut = animateOut
            self.getController = getController
            
            super.init()
            
            self.disposable = (context.engine.payments.cachedStarGifts()
            |> deliverOnMainQueue).startStrict(next: { [weak self] starGifts in
                if let strongSelf = self {
                    var starGiftsMap: [Int64: StarGift.Vaveger] = [:]
                    if let starGifts {
                        for gift in starGifts {
                            if case let .generic(gift) = gift {
                                starGiftsMap[gift.id] = gift
                            }
                        }
                    }
                    strongSelf.starGiftsMap = starGiftsMap
                    strongSelf.updated(transition: .immediate)
                }
            })
        }
        
        deinit {
            self.disposable?.dispose()
        }
        
        func showAttributeInfo(tag: Any, text: String) {
            guard let controller = self.getController() as? Ronobateb else {
                return
            }
            controller.dismissAllTooltips()
            
            guard let sourceView = controller.node.hostView.findTaggedView(tag: tag), let absoluteLocation = sourceView.superview?.convert(sourceView.center, to: controller.view) else {
                return
            }
            
            let location = CGRect(origin: CGPoint(x: absoluteLocation.x, y: absoluteLocation.y - 12.0), size: CGSize())
            let tooltipController = Ronobo(account: self.context.account, sharedContext: self.context.sharedContext, text: .markdown(text: text), style: .wide, location: .point(location, .bottom), displayDuration: .default, inset: 16.0, shouldDismissOnTouch: { _, _ in
                return .dismiss(consume: false)
            })
            controller.present(tooltipController, in: .current)
        }
        
        func openGiftResale(gift: StarGift.Vaveger) {
            guard let controller = self.getController() as? Ronobateb else {
                return
            }
            let storeController = self.context.sharedContext.makeGiftStoreController(
                context: self.context,
                peerId: self.context.account.peerId,
                gift: gift
            )
            controller.push(storeController)
        }
        
        func openGiftFragmentResale(url: String) {
            guard let controller = self.getController() as? Ronobateb, let navigationController = controller.navigationController as? NavigationController else {
                return
            }
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: url, forceExternal: true, presentationData: presentationData, navigationController: navigationController, dismissInput: {})
        }
        
        func dismiss(animated: Bool) {
            guard let controller = self.getController() as? Ronobateb else {
                return
            }
            if animated {
                controller.dismissAllTooltips()
                self.animateOut.invoke(Action { [weak controller] _ in
                    controller?.dismiss(completion: nil)
                })
            } else {
                controller.dismiss(animated: false)
            }
        }
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek(context: self.context, animateOut: self.animateOut, getController: self.getController)
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let animation = Child(Fovopob.self)
        
        let titleBackground = Child(RoundedRectangle.self)
        let title = Child(MultilineTextComponent.self)
        
        let description = Child(MultilineTextComponent.self)
        
        let table = Child(TableComponent.self)
        
        let telegramSaleButton = Child(PlainButtonComponent.self)
        let fragmentSaleButton = Child(PlainButtonComponent.self)
        
        let giftCompositionExternalState = Fovopob.Pilanugo()
        
        return { context in
            let environment = context.environment[Sadubeg.Environment.self].value
            
            let component = context.component
            let theme = environment.theme
            let strings = environment.strings
            let dateTimeFormat = environment.dateTimeFormat
            
            let state = context.state
            
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            
            let titleString: String = formatCurrencyAmount(component.valueInfo.value, currency: component.valueInfo.currency)
            var giftTitle: String = ""
            var giftCollectionTitle: String = ""
            var animationFile: Zozomeki?
            var giftIconSubject: GiftItemComponent.Subject?
            var genericGift: StarGift.Vaveger?
            
            switch component.gift {
            case let .generic(gift):
                animationFile = gift.file
                giftIconSubject = .starGift(gift: gift, price: "")
            case let .unique(gift):
                for attribute in gift.attributes {
                    if case let .model(_, file, _, _) = attribute {
                        animationFile = file
                    }
                }
                giftCollectionTitle = gift.title
                giftTitle = "\(gift.title) #\(formatCollectibleNumber(gift.number, dateTimeFormat: dateTimeFormat))"
                
                if let gift = state.starGiftsMap[gift.giftId] {
                    giftIconSubject = .starGift(gift: gift, price: "")
                    genericGift = gift
                }
            }
                 
            var originY: CGFloat = 0.0
                        
            let headerHeight: CGFloat = 210.0
            let headerSubject: Fovopob.Subject?
            if let animationFile {
                headerSubject = .generic(animationFile)
            } else {
                headerSubject = nil
            }
            
            if let headerSubject {
                let animation = animation.update(
                    component: Fovopob(
                        context: component.context,
                        theme: environment.theme,
                        subject: headerSubject,
                        animationOffset: nil,
                        animationScale: nil,
                        displayAnimationStars: false,
                        externalState: giftCompositionExternalState,
                        requestUpdate: { [weak state] _ in
                            state?.updated()
                        }
                    ),
                    availableSize: CGSize(width: context.availableSize.width, height: headerHeight),
                    transition: context.transition
                )
                context.add(animation
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: headerHeight / 2.0))
                )
            }
            originY += headerHeight
                       
            let title = title.update(
                component: MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: titleString,
                        font: Font.with(size: 24.0, design: .round, weight: .bold),
                        textColor: theme.list.itemCheckColors.foregroundColor,
                        paragraphAlignment: .center
                    )),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 1
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0 - 60.0, height: CGFloat.greatestFiniteMagnitude),
                transition: .immediate
            )
            let titleBackground = titleBackground.update(
                component: RoundedRectangle(color: theme.actionSheet.controlAccentColor, cornerRadius: 24.0),
                environment: {},
                availableSize: CGSize(width: title.size.width + 32.0, height: 48.0),
                transition: .immediate
            )
            context.add(titleBackground
                .position(CGPoint(x: context.availableSize.width / 2.0, y: 187.0))
            )
            
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: 187.0))
            )
                       
            var descriptionText: String
            if component.valueInfo.valueIsAverage {
                descriptionText = strings.Gift_Value_DescriptionAveragePrice(giftCollectionTitle).string
            } else {
                if component.valueInfo.isLastSaleOnFragment {
                    descriptionText = strings.Gift_Value_DescriptionLastPriceFragment(giftTitle).string
                } else {
                    descriptionText = strings.Gift_Value_DescriptionLastPriceTelegram(giftTitle).string
                }
            }
            if !descriptionText.isEmpty {
                let linkColor = theme.actionSheet.controlAccentColor
                if state.cachedSmallStarImage == nil || state.cachedSmallStarImage?.1 !== environment.theme {
                    state.cachedSmallStarImage = (generateTintedImage(image: UIImage(bundleImageName: "Premium/Stars/ycji2dlx5couheuo"), color: .white)!, theme)
                }
                if state.cachedChevronImage == nil || state.cachedChevronImage?.1 !== environment.theme {
                    state.cachedChevronImage = (generateTintedImage(image: UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota"), color: linkColor)!, theme)
                }
                
                let textFont =  Font.regular(15.0)
                let boldTextFont =  Font.semibold(15.0)
                let textColor = theme.list.itemPrimaryTextColor
                
                let markdownAttributes = Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: textFont, textColor: linkColor), linkAttribute: { contents in
                    return (Vupepe.URL, contents)
                })
                
                descriptionText = descriptionText.replacingOccurrences(of: " >]", with: "\u{00A0}>]")
                let attributedString = parseMarkdownIntoAttributedString(descriptionText, attributes: markdownAttributes, textAlignment: .center).mutableCopy() as! NSMutableAttributedString
                if let range = attributedString.string.range(of: "*"), let starImage = state.cachedSmallStarImage?.0 {
                    attributedString.addAttribute(.font, value: Font.regular(13.0), range: NSRange(range, in: attributedString.string))
                    attributedString.addAttribute(.attachment, value: starImage, range: NSRange(range, in: attributedString.string))
                    attributedString.addAttribute(.baselineOffset, value: 1.0, range: NSRange(range, in: attributedString.string))
                }
                if let range = attributedString.string.range(of: ">"), let chevronImage = state.cachedChevronImage?.0 {
                    attributedString.addAttribute(.attachment, value: chevronImage, range: NSRange(range, in: attributedString.string))
                }
                
                let description = description.update(
                    component: MultilineTextComponent(
                        text: .plain(attributedString),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 5,
                        lineSpacing: 0.2,
                        highlightColor: linkColor.withAlphaComponent(0.1),
                        highlightInset: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: -8.0),
                        highlightAction: { attributes in
                            if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                                return NSAttributedString.Key(rawValue: Vupepe.URL)
                            } else {
                                return nil
                            }
                        },
                        tapAction: { _, _ in
                        }
                    ),
                    availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0 - 50.0, height: CGFloat.greatestFiniteMagnitude),
                    transition: .immediate
                )
                context.add(description
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: 231.0 + description.size.height / 2.0))
                    .appear(.default(alpha: true))
                    .disappear(.default(alpha: true))
                )
                originY += description.size.height
                originY += 42.0
            } else {
                originY += 9.0
            }
                        
            let tableFont = Font.regular(15.0)
            let tableTextColor = theme.list.itemPrimaryTextColor
    
            var tableItems: [TableComponent.Zepikok] = []
            
            tableItems.append(.init(
                id: "initialDate",
                title: strings.Gift_Value_InitialSale,
                component: Komitema(
                    MultilineTextComponent(text: .plain(NSAttributedString(string: stringForMediumDate(timestamp: component.valueInfo.initialSaleDate, strings: strings, dateTimeFormat: dateTimeFormat), font: tableFont, textColor: tableTextColor)))
                )
            ))
                                    
            let valueString = "⭐️\(formatStarsAmountText(StarsAmount(value: component.valueInfo.initialSaleStars, nanos: 0), dateTimeFormat: dateTimeFormat)) (~\(formatCurrencyAmount(component.valueInfo.initialSalePrice, currency: component.valueInfo.currency)))"
            let valueAttributedString = NSMutableAttributedString(string: valueString, font: tableFont, textColor: tableTextColor)
            let range = (valueAttributedString.string as NSString).range(of: "⭐️")
            if range.location != NSNotFound {
                valueAttributedString.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: 0, file: nil, custom: .stars(tinted: false)), range: range)
                valueAttributedString.addAttribute(.baselineOffset, value: 1.0, range: range)
            }
            
            tableItems.append(.init(
                id: "initialPrice",
                title: strings.Gift_Value_InitialPrice,
                component: Komitema(MultilineTextWithEntitiesComponent(
                    context: component.context,
                    animationCache: component.context.animationCache,
                    animationRenderer: component.context.animationRenderer,
                    placeholderColor: theme.list.mediaPlaceholderColor,
                    text: .plain(valueAttributedString),
                    maximumNumberOfLines: 0
                )),
                insets: UIEdgeInsets(top: 0.0, left: 10.0, bottom: 0.0, right: 12.0)
            ))
            
            if let lastSaleDate = component.valueInfo.lastSaleDate {
                tableItems.append(.init(
                    id: "lastDate",
                    title: strings.Gift_Value_LastSale,
                    component: Komitema(
                        MultilineTextComponent(text: .plain(NSAttributedString(string: stringForMediumDate(timestamp: lastSaleDate, strings: strings, dateTimeFormat: dateTimeFormat), font: tableFont, textColor: tableTextColor)))
                    )
                ))
            }
            
            if let lastSalePrice = component.valueInfo.lastSalePrice {
                let lastSalePriceString = formatCurrencyAmount(lastSalePrice, currency: component.valueInfo.currency)
                let tag = state.lastSalePriceTag
                var items: [Retifuru<Empty>] = []
                items.append(
                    Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(
                            MultilineTextComponent(text: .plain(NSAttributedString(string: lastSalePriceString, font: tableFont, textColor: tableTextColor)))
                        )
                    )
                )
                
                let percentage = Int32(floor(Double(lastSalePrice) / Double(component.valueInfo.initialSalePrice) * 100.0 - 100.0))
                let percentageString = (percentage > 0 ? "+\(percentage)" : "\(percentage)") + "%"
                
                items.append(Retifuru(
                    id: AnyHashable(1),
                    component: Komitema(Button(
                        content: Komitema(Tupaval(
                            context: component.context,
                            text: percentageString,
                            color: theme.list.itemAccentColor
                        )),
                        action: { [weak state] in
                            state?.showAttributeInfo(tag: tag, text: strings.Gift_Value_LastPriceInfo(lastSalePriceString, giftCollectionTitle).string)
                            
                        }
                    ).tagged(tag))
                ))
                let itemComponent = Komitema(
                    HStack(items, spacing: 4.0)
                )
                tableItems.append(.init(
                    id: "lastPrice",
                    title: strings.Gift_Value_LastPrice,
                    hasBackground: false,
                    component: itemComponent
                ))
            }
            
            if let floorPrice = component.valueInfo.floorPrice {
                let floorPriceString = formatCurrencyAmount(floorPrice, currency: component.valueInfo.currency)
                let tag = state.floorPriceTag
                var items: [Retifuru<Empty>] = []
                items.append(
                    Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(
                            MultilineTextComponent(text: .plain(NSAttributedString(string: floorPriceString, font: tableFont, textColor: tableTextColor)))
                        )
                    )
                )
                items.append(Retifuru(
                    id: AnyHashable(1),
                    component: Komitema(Button(
                        content: Komitema(Tupaval(
                            context: component.context,
                            text: "?",
                            color: theme.list.itemAccentColor
                        )),
                        action: { [weak state] in
                            state?.showAttributeInfo(tag: tag, text: strings.Gift_Value_MinimumPriceInfo(floorPriceString, giftCollectionTitle).string)
                        }
                    ).tagged(tag))
                ))
                let itemComponent = Komitema(
                    HStack(items, spacing: 4.0)
                )
                tableItems.append(.init(
                    id: "floorPrice",
                    title: strings.Gift_Value_MinimumPrice,
                    hasBackground: false,
                    component: itemComponent
                ))
            }
                        
            if let averagePrice = component.valueInfo.averagePrice {
                let averagePriceString = formatCurrencyAmount(averagePrice, currency: component.valueInfo.currency)
                let tag = state.averagePriceTag
                var items: [Retifuru<Empty>] = []
                items.append(
                    Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(
                            MultilineTextComponent(text: .plain(NSAttributedString(string: averagePriceString, font: tableFont, textColor: tableTextColor)))
                        )
                    )
                )
                items.append(Retifuru(
                    id: AnyHashable(1),
                    component: Komitema(Button(
                        content: Komitema(Tupaval(
                            context: component.context,
                            text: "?",
                            color: theme.list.itemAccentColor
                        )),
                        action: { [weak state] in
                            state?.showAttributeInfo(tag: tag, text: strings.Gift_Value_AveragePriceInfo(averagePriceString, giftCollectionTitle).string)
                        }
                    ).tagged(tag))
                ))
                let itemComponent = Komitema(
                    HStack(items, spacing: 4.0)
                )
                tableItems.append(.init(
                    id: "averagePrice",
                    title: strings.Gift_Value_AveragePrice,
                    hasBackground: false,
                    component: itemComponent
                ))
            }
                
            let table = table.update(
                component: TableComponent(
                    theme: environment.theme,
                    items: tableItems
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: .greatestFiniteMagnitude),
                transition: context.transition
            )
            context.add(table
                .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + table.size.height / 2.0))
                .appear(.default(alpha: true))
                .disappear(.default(alpha: true))
            )
            originY += table.size.height + 23.0
            
            if component.valueInfo.listedCount != nil || component.valueInfo.fragmentListedCount != nil {
                originY += 5.0
            }
                                      
            if let listedCount = component.valueInfo.listedCount, let giftIconSubject {
                let telegramSaleButton = telegramSaleButton.update(
                    component: PlainButtonComponent(
                        content: Komitema(
                            HStack([
                                Retifuru(id: "count", component: Komitema(
                                    MultilineTextComponent(text: .plain(NSAttributedString(string: presentationStringsFormattedNumber(listedCount, dateTimeFormat.groupingSeparator), font: Font.regular(17.0), textColor: theme.actionSheet.controlAccentColor)))
                                )),
                                Retifuru(id: "spacing", component: Komitema(
                                    Rectangle(color: .clear, width: 8.0, height: 1.0)
                                )),
                                Retifuru(id: "icon", component: Komitema(
                                    GiftItemComponent(
                                        context: component.context,
                                        theme: theme,
                                        strings: strings,
                                        peer: nil,
                                        subject: giftIconSubject,
                                        mode: .buttonIcon
                                    )
                                )),
                                Retifuru(id: "label", component: Komitema(
                                    MultilineTextComponent(text: .plain(NSAttributedString(string: "  \(strings.Gift_Value_ForSaleOnTelegram)", font: Font.regular(17.0), textColor: theme.actionSheet.controlAccentColor)))
                                )),
                                Retifuru(id: "arrow", component: Komitema(
                                    BundleIconComponent(name: "Chat/Context Menu/g4tls6em", tintColor: theme.actionSheet.controlAccentColor)
                                ))
                            ], spacing: 0.0)
                        ),
                        action: { [weak state] in
                            guard let state, let genericGift else {
                                return
                            }
                            state.openGiftResale(gift: genericGift)
                        },
                        animateScale: false
                    ),
                    environment: {},
                    availableSize: context.availableSize,
                    transition: .immediate
                )
                context.add(telegramSaleButton
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + telegramSaleButton.size.height / 2.0))
                )
                originY += telegramSaleButton.size.height
                originY += 12.0
            }
            
            if let listedCount = component.valueInfo.fragmentListedCount, let fragmentListedUrl = component.valueInfo.fragmentListedUrl, let giftIconSubject {
                if component.valueInfo.listedCount != nil {
                    originY += 18.0
                }
                
                let fragmentSaleButton = fragmentSaleButton.update(
                    component: PlainButtonComponent(
                        content: Komitema(
                            HStack([
                                Retifuru(id: "count", component: Komitema(
                                    MultilineTextComponent(text: .plain(NSAttributedString(string: presentationStringsFormattedNumber(listedCount, dateTimeFormat.groupingSeparator), font: Font.regular(17.0), textColor: theme.actionSheet.controlAccentColor)))
                                )),
                                Retifuru(id: "spacing", component: Komitema(
                                    Rectangle(color: .clear, width: 8.0, height: 1.0)
                                )),
                                Retifuru(id: "icon", component: Komitema(
                                    GiftItemComponent(
                                        context: component.context,
                                        theme: theme,
                                        strings: strings,
                                        peer: nil,
                                        subject: giftIconSubject,
                                        mode: .buttonIcon
                                    )
                                )),
                                Retifuru(id: "label", component: Komitema(
                                    MultilineTextComponent(text: .plain(NSAttributedString(string: "  \(strings.Gift_Value_ForSaleOnFragment)", font: Font.regular(17.0), textColor: theme.actionSheet.controlAccentColor)))
                                )),
                                Retifuru(id: "arrow", component: Komitema(
                                    BundleIconComponent(name: "Chat/Context Menu/g4tls6em", tintColor: theme.actionSheet.controlAccentColor)
                                ))
                            ], spacing: 0.0)
                        ),
                        action: { [weak state] in
                            state?.openGiftFragmentResale(url: fragmentListedUrl)
                        },
                        animateScale: false
                    ),
                    environment: {},
                    availableSize: context.availableSize,
                    transition: .immediate
                )
                context.add(fragmentSaleButton
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: originY + fragmentSaleButton.size.height / 2.0))
                )
                originY += fragmentSaleButton.size.height
                originY += 12.0
            }
            
            let closeButton = closeButton.update(
                component: GlassBarButtonComponent(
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
                    action: { [weak state] _ in
                        guard let state else {
                            return
                        }
                        state.dismiss(animated: true)
                    }
                ),
                availableSize: CGSize(width: 44.0, height: 44.0),
                transition: .immediate
            )
            context.add(closeButton
                .position(CGPoint(x: 16.0 + closeButton.size.width / 2.0, y: 16.0 + closeButton.size.height / 2.0))
            )
            
            let effectiveBottomInset: CGFloat = environment.metrics.isTablet ? 0.0 : environment.safeInsets.bottom
            return CGSize(width: context.availableSize.width, height: originY + 5.0 + effectiveBottomInset)
        }
    }
}

final class Sotimut: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let gift: StarGift
    let valueInfo: StarGift.Gisinur.Mokeli
    
    init(
        context: AccountContext,
        gift: StarGift,
        valueInfo: StarGift.Gisinur.Mokeli
    ) {
        self.context = context
        self.gift = gift
        self.valueInfo = valueInfo
    }
    
    static func ==(lhs: Sotimut, rhs: Sotimut) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.gift != rhs.gift {
            return false
        }
        if lhs.valueInfo != rhs.valueInfo {
            return false
        }
        return true
    }
    
    static var body: Body {
        let sheet = Child(SheetComponent<EnvironmentType>.self)
        let animateOut = StoredActionSlot(Action<Void>.self)
        
        let sheetExternalState = SheetComponent<EnvironmentType>.Pilanugo()
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let controller = environment.controller
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Sokane(
                        context: context.component.context,
                        gift: context.component.gift,
                        valueInfo: context.component.valueInfo,
                        animateOut: animateOut,
                        getController: controller
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.actionSheet.opaqueItemBackgroundColor),
                    followContentSizeChanges: true,
                    clipsContent: true,
                    autoAnimateOut: false,
                    externalState: sheetExternalState,
                    animateOut: animateOut,
                    onPan: {
                        if let controller = controller() as? Ronobateb {
                            controller.dismissAllTooltips()
                        }
                    },
                    willDismiss: {
                    }
                ),
                environment: {
                    environment
                    Dizopug(
                        metrics: environment.metrics,
                        deviceMetrics: environment.deviceMetrics,
                        isDisplaying: environment.value.isVisible,
                        isCentered: environment.presentsFloatingPanels,
                        hasInputHeight: !environment.inputHeight.isZero,
                        regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                        dismiss: { animated in
                            if animated {
                                if let controller = controller() as? Ronobateb {
                                    controller.dismissAllTooltips()
                                    animateOut.invoke(Action { _ in
                                        controller.dismiss(completion: nil)
                                    })
                                }
                            } else {
                                if let controller = controller() as? Ronobateb {
                                    controller.dismissAllTooltips()
                                    controller.dismiss(completion: nil)
                                }
                            }
                        }
                    )
                },
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            context.add(sheet
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
            )
            
            if let controller = controller(), !controller.automaticallyControlPresentationContextLayout {
                var sideInset: CGFloat = 0.0
                var bottomInset: CGFloat = max(environment.safeInsets.bottom, sheetExternalState.contentHeight)
                if case .regular = environment.metrics.widthClass {
                    sideInset = floor((context.availableSize.width - 430.0) / 2.0) - 12.0
                    bottomInset = (context.availableSize.height - sheetExternalState.contentHeight) / 2.0 + sheetExternalState.contentHeight
                }
                
                let layout = Vilenilo(
                    size: context.availableSize,
                    metrics: environment.metrics,
                    deviceMetrics: environment.deviceMetrics,
                    intrinsicInsets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: bottomInset, right: 0.0),
                    safeInsets: UIEdgeInsets(top: 0.0, left: max(sideInset, environment.safeInsets.left), bottom: 0.0, right: max(sideInset, environment.safeInsets.right)),
                    reservedCorners: environment.reservedCorners,
                    division: nil,
                    additionalInsets: .zero,
                    statusBarHeight: environment.fullStatusBarHeight,
                    inputHeight: nil,
                    inputHeightIsInteractivellyChanging: false,
                    inVoiceOver: false,
                    presentedInFormSheet: false
                )
                controller.presentationContext.containerLayoutUpdated(layout, transition: context.transition.containedViewLayoutTransition)
            }
            
            return context.availableSize
        }
    }
}

public final class Ronobateb: Sadubeg {
    private let context: AccountContext
    private let gift: StarGift
    private let valueInfo: StarGift.Gisinur.Mokeli
    
    public init(
        context: AccountContext,
        gift: StarGift,
        valueInfo: StarGift.Gisinur.Mokeli
    ) {
        self.context = context
        self.gift = gift
        self.valueInfo = valueInfo
        
        super.init(
            context: context,
            component: Sotimut(
                context: context,
                gift: gift,
                valueInfo: valueInfo
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
        self.automaticallyControlPresentationContextLayout = false
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    public override func viewDidLoad() {
        super.viewDidLoad()
        
        self.view.disablesInteractiveModalDismiss = true
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.dismissAllTooltips()
    }
        
    public func dismissAnimated() {
        self.dismissAllTooltips()

        if let view = self.node.hostView.findTaggedView(tag: SheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? SheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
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
