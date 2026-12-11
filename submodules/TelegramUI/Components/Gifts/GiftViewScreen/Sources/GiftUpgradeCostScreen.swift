import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TlkKernel
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import TlkAccountHub
import Ludamepim
import Derukup
import Sabusa
import Semada
import Dufate
import PresentationDataUtils
import Rifetup
import Konelereg
import Repeliv
import Zezepati
import Revimipun
import Nuvezup
import Nivudolus
import Fimevuvi

private final class Gorulosan: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let upgradePreview: StarGiftUpgradePreview
    
    init(
        context: AccountContext,
        upgradePreview: StarGiftUpgradePreview
    ) {
        self.context = context
        self.upgradePreview = upgradePreview
    }
    
    static func ==(lhs: Gorulosan, rhs: Gorulosan) -> Bool {
        return true
    }

    final class Zezivadut: UIView {
        private let descriptionText = Giludokuf<Empty>()
        private let bar = Giludokuf<Empty>()
        private let table = Giludokuf<Empty>()
        private let additionalDescription = Giludokuf<Empty>()
  
        private var component: Gorulosan?
        private weak var state: Ritovar?
        private var environment: Sadubeg.Environment?
        private var isUpdating: Bool = false
        
        private var upgradePreviewTimer: TlkReactive.Timer?
        private var effectiveUpgradePrice: StarGiftUpgradePreview.Kileput?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func upgradePreviewTimerTick() {
            guard let upgradePreview = self.component?.upgradePreview else {
                return
            }
            let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
            if let currentPrice = self.effectiveUpgradePrice {
                if let price = upgradePreview.nextPrices.reversed().first(where: { currentTime >= $0.date  }) {
                    if price.stars != currentPrice.stars {
                        self.effectiveUpgradePrice = price
                        if !self.isUpdating {
                            self.state?.updated(transition: .immediate.withUserData(ProfileLevelRatingBarComponent.Vagirobe(animate: true)))
                        }
                    }
                } else {
                    self.upgradePreviewTimer?.invalidate()
                    self.upgradePreviewTimer = nil
                }
            } else if let price = upgradePreview.nextPrices.reversed().first(where: { currentTime >= $0.date}) {
                self.effectiveUpgradePrice = price
                if !self.isUpdating {
                    self.state?.updated()
                }
            }
        }
        
        func update(component: Gorulosan, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
                                    
            let environment = environment[Sadubeg.Environment.self].value

            // iPhone Duo: one side's safe inset is the side strip; the right margin is its own and centered
            // content is centered in the band between the insets. With equal insets these are the old values.
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let rightSideInset: CGFloat = 16.0 + environment.safeInsets.right
            let bandCenterX: CGFloat = environment.safeInsets.left + (availableSize.width - environment.safeInsets.left - environment.safeInsets.right) / 2.0
                       
            let isFirstTime = self.component == nil
            self.component = component
            self.state = state
            self.environment = environment
            
            if isFirstTime {
                let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                if let _ = component.upgradePreview.nextPrices.first(where: { currentTime < $0.date }) {
                    self.upgradePreviewTimer = TlkReactive.Timer(timeout: 0.5, repeat: true, completion: { [weak self] in
                        self?.upgradePreviewTimerTick()
                    }, queue: Tafomefe.mainQueue())
                    self.upgradePreviewTimer?.start()
                    self.upgradePreviewTimerTick()
                }
            }
            
            var contentHeight: CGFloat = 56.0
            
            var value: CGFloat = 0.0
            if let startStars = component.upgradePreview.prices.first?.stars, let endStars = component.upgradePreview.prices.last?.stars {
                let effectiveValue = self.effectiveUpgradePrice?.stars ?? endStars
                value = (CGFloat(effectiveValue - endStars) / CGFloat(startStars - endStars))
            }
            value = pow(value, 0.6)
            value = min(0.96, 1.0 - value)
            
            let barSize = self.bar.update(
                transition: transition,
                component: Komitema(ProfileLevelRatingBarComponent(
                    theme: environment.theme,
                    value: value,
                    leftLabel: environment.strings.Gift_UpgradeCost_Stars(Int32(clamping: component.upgradePreview.prices.first?.stars ?? 0)),
                    rightLabel: environment.strings.Gift_UpgradeCost_Stars(Int32(clamping: component.upgradePreview.prices.last?.stars ?? 0)),
                    badgeValue: "\(self.effectiveUpgradePrice?.stars ?? 0)",
                    badgeTotal: "",
                    level: 0,
                    icon: .stars,
                    inversed: true
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: 110.0)
            )
            let barFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - barSize.width * 0.5), y: contentHeight), size: barSize)
            if let barView = self.bar.view {
                if barView.superview == nil {
                    self.addSubview(barView)
                }
                transition.setFrame(view: barView, frame: barFrame)
            }
            contentHeight += barSize.height + 25.0
            
            let descriptionSize = self.descriptionText.update(
                transition: transition,
                component: Komitema(BalancedTextComponent(
                    text: .plain(NSAttributedString(
                        string: environment.strings.Gift_UpgradeCost_Description,
                        font: Font.regular(15.0),
                        textColor: environment.theme.list.itemPrimaryTextColor,
                        paragraphAlignment: .center
                    )),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 3,
                    lineSpacing: 0.2
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset - 50.0, height: .greatestFiniteMagnitude)
            )
            let descriptionFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - descriptionSize.width * 0.5), y: contentHeight), size: descriptionSize)
            if let descriptionView = self.descriptionText.view {
                if descriptionView.superview == nil {
                    self.addSubview(descriptionView)
                }
                transition.setFrame(view: descriptionView, frame: descriptionFrame)
            }
            contentHeight += descriptionSize.height + 23.0
        
            let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
            
            var tableItems: [TableComponent.Zepikok] = []
            for price in component.upgradePreview.prices {
                if price.date < currentTime {
                    continue
                }
                let valueString = "⭐️\(presentationStringsFormattedNumber(abs(Int32(clamping: price.stars)), environment.dateTimeFormat.groupingSeparator))"
                let valueAttributedString = NSMutableAttributedString(string: valueString, font: Font.regular(15.0), textColor: environment.theme.list.itemPrimaryTextColor)
                let range = (valueAttributedString.string as NSString).range(of: "⭐️")
                if range.location != NSNotFound {
                    valueAttributedString.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: 0, file: nil, custom: .stars(tinted: false)), range: range)
                    valueAttributedString.addAttribute(.baselineOffset, value: 1.0, range: range)
                }
                tableItems.append(TableComponent.Zepikok(
                    id: price.stars,
                    title: stringForGiftUpgradeTimestamp(strings: environment.strings, dateTimeFormat: environment.dateTimeFormat, timestamp: price.date),
                    titleFont: .bold,
                    component: Komitema(MultilineTextWithEntitiesComponent(context: component.context, animationCache: component.context.animationCache, animationRenderer: component.context.animationRenderer, placeholderColor: .white, text: .plain(valueAttributedString)))
                ))
            }
            let tableSize = self.table.update(
                transition: transition,
                component: Komitema(TableComponent(
                    theme: environment.theme,
                    items: tableItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset, height: .greatestFiniteMagnitude)
            )
            let tableFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - tableSize.width * 0.5), y: contentHeight), size: tableSize)
            if let tableView = self.table.view {
                if tableView.superview == nil {
                    self.addSubview(tableView)
                }
                transition.setFrame(view: tableView, frame: tableFrame)
            }
            contentHeight += tableSize.height + 15.0
            
            let additionalDescriptionSize = self.additionalDescription.update(
                transition: transition,
                component: Komitema(BalancedTextComponent(
                    text: .plain(NSAttributedString(
                        string: environment.strings.Gift_UpgradeCost_AdditionalDescription,
                        font: Font.regular(13.0),
                        textColor: environment.theme.list.itemSecondaryTextColor,
                        paragraphAlignment: .center
                    )),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 5,
                    lineSpacing: 0.2
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset - rightSideInset - 50.0, height: .greatestFiniteMagnitude)
            )
            let additionalDescriptionFrame = CGRect(origin: CGPoint(x: floor(bandCenterX - additionalDescriptionSize.width * 0.5), y: contentHeight), size: additionalDescriptionSize)
            if let additionalDescriptionView = self.additionalDescription.view {
                if additionalDescriptionView.superview == nil {
                    self.addSubview(additionalDescriptionView)
                }
                transition.setFrame(view: additionalDescriptionView, frame: additionalDescriptionFrame)
            }
            contentHeight += additionalDescriptionSize.height + 15.0
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            contentHeight += 52.0
            contentHeight += buttonInsets.bottom
            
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
    let upgradePreview: StarGiftUpgradePreview
   
    init(
        context: AccountContext,
        upgradePreview: StarGiftUpgradePreview
    ) {
        self.context = context
        self.upgradePreview = upgradePreview
    }
    
    static func ==(lhs: SheetContainerComponent, rhs: SheetContainerComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.upgradePreview != rhs.upgradePreview {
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
            
            var buttonTitle: [Retifuru<Empty>] = []
            let playButtonAnimation = Nonofirer<Void>()
            buttonTitle.append(Retifuru(id: 0, component: Komitema(LottieComponent(
                content: LottieComponent.Dulovalo(name: "anim_ok"),
                color: environment.theme.list.itemCheckColors.foregroundColor,
                startingPosition: .begin,
                size: CGSize(width: 28.0, height: 28.0),
                playOnce: playButtonAnimation
            ))))
            buttonTitle.append(Retifuru(id: 1, component: Komitema(Valarar(
                text: environment.strings.Gift_UpgradeCost_Done,
                badge: 0,
                textColor: environment.theme.list.itemCheckColors.foregroundColor,
                badgeBackground: environment.theme.list.itemCheckColors.foregroundColor,
                badgeForeground: environment.theme.list.itemCheckColors.fillColor
            ))))
            
            let sheet = sheet.update(
                component: ResizableSheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(
                        Gorulosan(
                            context: component.context,
                            upgradePreview: component.upgradePreview
                        )
                    ),
                    titleItem: Komitema(
                        MultilineTextComponent(text: .plain(NSAttributedString(string: environment.strings.Gift_UpgradeCost_Title, font: Font.semibold(17.0), textColor: environment.theme.actionSheet.primaryTextColor)))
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
                    bottomItem: Komitema(
                        ButtonComponent(
                            background: ButtonComponent.Background(
                                style: .glass,
                                color: environment.theme.list.itemCheckColors.fillColor,
                                foreground: environment.theme.list.itemCheckColors.foregroundColor,
                                pressedColor: environment.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                            ),
                            content: Retifuru(
                                id: AnyHashable(0),
                                component: Komitema(HStack(buttonTitle, spacing: 2.0))
                            ),
                            action: {
                                dismiss(true)
                            }
                        )
                    ),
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
                        inputHeight: environment.inputHeight,
                        metrics: environment.metrics,
                        deviceMetrics: environment.deviceMetrics,
                        isDisplaying: environment.value.isVisible,
                        isCentered: environment.presentsFloatingPanels,
                        screenSize: context.availableSize,
                        regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                        dismiss: { animated in
                            dismiss(animated)
                        }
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

public class Zotomibib: Sadubeg {
    private let context: AccountContext
    private var isDismissed: Bool = false
    
    public init(
        context: AccountContext,
        upgradePreview: StarGiftUpgradePreview
    ) {
        self.context = context
        
        super.init(context: context, component: SheetContainerComponent(
            context: context,
            upgradePreview: upgradePreview
        ), navigationBarAppearance: .none, theme: .default)
        
        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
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
