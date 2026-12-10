import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkAccountHub
import Derukup
import TlkLook
import PresentationDataUtils
import Dufate
import Fimevuvi
import Zezepati
import TlkKernel

final class Gufovotu: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let dateTimeFormat: Fasatezat
    let count: StarsAmount
    let currency: CurrencyAmount.Kezosis
    let rate: Double?
    let actionTitle: String
    let actionAvailable: Bool
    let actionIsEnabled: Bool
    let actionCooldownUntilTimestamp: Int32?
    let actionIcon: UIImage?
    let action: () -> Void
    let secondaryActionTitle: String?
    let secondaryActionIcon: UIImage?
    let secondaryActionCooldownUntilTimestamp: Int32?
    let secondaryAction: (() -> Void)?
    let additionalAction: Komitema<Empty>?
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        dateTimeFormat: Fasatezat,
        count: StarsAmount,
        currency: CurrencyAmount.Kezosis,
        rate: Double?,
        actionTitle: String,
        actionAvailable: Bool,
        actionIsEnabled: Bool,
        actionCooldownUntilTimestamp: Int32? = nil,
        actionIcon: UIImage? = nil,
        action: @escaping () -> Void,
        secondaryActionTitle: String? = nil,
        secondaryActionIcon: UIImage? = nil,
        secondaryActionCooldownUntilTimestamp: Int32? = nil,
        secondaryAction: (() -> Void)? = nil,
        additionalAction: Komitema<Empty>? = nil
    ) {
        self.theme = theme
        self.strings = strings
        self.dateTimeFormat = dateTimeFormat
        self.count = count
        self.currency = currency
        self.rate = rate
        self.actionTitle = actionTitle
        self.actionAvailable = actionAvailable
        self.actionIsEnabled = actionIsEnabled
        self.actionCooldownUntilTimestamp = actionCooldownUntilTimestamp
        self.actionIcon = actionIcon
        self.action = action
        self.secondaryActionTitle = secondaryActionTitle
        self.secondaryActionCooldownUntilTimestamp = secondaryActionCooldownUntilTimestamp
        self.secondaryActionIcon = secondaryActionIcon
        self.secondaryAction = secondaryAction
        self.additionalAction = additionalAction
    }
    
    static func ==(lhs: Gufovotu, rhs: Gufovotu) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.dateTimeFormat != rhs.dateTimeFormat {
            return false
        }
        if lhs.actionTitle != rhs.actionTitle {
            return false
        }
        if lhs.actionAvailable != rhs.actionAvailable {
            return false
        }
        if lhs.actionIsEnabled != rhs.actionIsEnabled {
            return false
        }
        if lhs.actionCooldownUntilTimestamp != rhs.actionCooldownUntilTimestamp {
            return false
        }
        if lhs.secondaryActionTitle != rhs.secondaryActionTitle {
            return false
        }
        if lhs.secondaryActionCooldownUntilTimestamp != rhs.secondaryActionCooldownUntilTimestamp {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if lhs.currency != rhs.currency {
            return false
        }
        if lhs.rate != rhs.rate {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let icon = UIImageView()
        private let title = Giludokuf<Empty>()
        private let subtitle = Giludokuf<Empty>()
        private var button = Giludokuf<Empty>()
        private var secondaryButton = Giludokuf<Empty>()
        
        private var additionalButton = Giludokuf<Empty>()
        
        private var component: Gufovotu?
        private weak var state: Ritovar?
        
        private var timer: Timer?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            // The currency glyph beside the amount: the screen's title names the currency.
            self.icon.accessibilityElementsHidden = true
            self.addSubview(self.icon)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Gufovotu, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            if self.component == nil {
                switch component.currency {
                case .ton:
                    self.icon.image = UIImage(bundleImageName: "Ads/ttrngfcfogiq")
                case .stars:
                    self.icon.image = UIImage(bundleImageName: "Premium/Stars/i3qzra52j624qodmui")
                }
            }
            
            self.component = component
            self.state = state
            
            var remainingCooldownSeconds: Int32 = 0
            if let cooldownUntilTimestamp = component.actionCooldownUntilTimestamp {
                remainingCooldownSeconds = cooldownUntilTimestamp - Int32(Date().timeIntervalSince1970)
                remainingCooldownSeconds = max(0, remainingCooldownSeconds)
            }
            
            var remainingSecondaryCooldownSeconds: Int32 = 0
            if let cooldownUntilTimestamp = component.secondaryActionCooldownUntilTimestamp {
                remainingSecondaryCooldownSeconds = cooldownUntilTimestamp - Int32(Date().timeIntervalSince1970)
                remainingSecondaryCooldownSeconds = max(0, remainingSecondaryCooldownSeconds)
            }
            
            if remainingCooldownSeconds > 0 || remainingSecondaryCooldownSeconds > 0  {
                if self.timer == nil {
                    self.timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true, block: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        self.state?.updated(transition: .immediate)
                    })
                }
            } else {
                if let timer = self.timer {
                    self.timer = nil
                    timer.invalidate()
                }
            }
            
            let sideInset: CGFloat = 16.0
            var contentHeight: CGFloat = sideInset
            
            let formattedLabel: String
            switch component.currency {
            case .ton:
                formattedLabel = formatTonAmountText(component.count.value, dateTimeFormat: component.dateTimeFormat, maxDecimalPositions: 3)
            case .stars:
                formattedLabel = formatStarsAmountText(component.count, dateTimeFormat: component.dateTimeFormat)
            }
            let labelFont: UIFont
            if formattedLabel.contains(component.dateTimeFormat.decimalSeparator) {
                labelFont = Font.with(size: 48.0, design: .round, weight: .semibold)
            } else {
                labelFont = Font.with(size: 48.0, design: .round, weight: .semibold)
            }
            let smallLabelFont = Font.with(size: 32.0, design: .round, weight: .regular)
            let balanceString = tonAmountAttributedString(formattedLabel, integralFont: labelFont, fractionalFont: smallLabelFont, color: component.theme.list.itemPrimaryTextColor, decimalSeparator: component.dateTimeFormat.decimalSeparator)
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(balanceString)
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 50.0)
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                if let icon = self.icon.image {
                    let spacing: CGFloat = 4.0
                    let totalWidth = titleSize.width + icon.size.width + spacing
                    let origin = floorToScreenPixels((availableSize.width - totalWidth) / 2.0)
                    let titleFrame = CGRect(origin: CGPoint(x: origin + icon.size.width + spacing, y: contentHeight - 3.0), size: titleSize)
                    titleView.frame = titleFrame
                                        
                    self.icon.frame = CGRect(origin: CGPoint(x: origin, y: floorToScreenPixels(titleFrame.midY - icon.size.height / 2.0)), size: icon.size)
                }
            }
            contentHeight += titleSize.height
        
            let subtitleText: String
            if let rate = component.rate {
                subtitleText = "~\(formatTonUsdValue(component.count.value, divide: false, rate: rate, dateTimeFormat: component.dateTimeFormat))"
            } else {
                subtitleText = component.strings.Stars_Intro_YourBalance
            }
            
            let subtitleSize = self.subtitle.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: subtitleText, font: Font.regular(17.0), textColor: component.theme.list.itemSecondaryTextColor)),
                        horizontalAlignment: .center
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 50.0)
            )
            if let subtitleView = self.subtitle.view {
                if subtitleView.superview == nil {
                    self.addSubview(subtitleView)
                }
                let subtitleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - subtitleSize.width) / 2.0), y: contentHeight - 4.0), size: subtitleSize)
                subtitleView.frame = subtitleFrame
            }
            contentHeight += subtitleSize.height
            
            if component.actionAvailable {
                contentHeight += 12.0
                
                var withdrawWidth = availableSize.width - sideInset * 2.0
                if let _ = component.secondaryAction {
                    withdrawWidth = (withdrawWidth - 10.0) / 2.0
                }
                
                let content: Retifuru<Empty>
                if remainingCooldownSeconds > 0 {
                    content = Retifuru(id: AnyHashable(1 as Int), component: Komitema(
                        VStack([
                            Retifuru(id: AnyHashable(1 as Int), component: Komitema(Text(text: component.actionTitle, font: Font.semibold(17.0), color: component.theme.list.itemCheckColors.foregroundColor))),
                            Retifuru(id: AnyHashable(0 as Int), component: Komitema(HStack([
                                Retifuru(id: 1, component: Komitema(BundleIconComponent(name: "Chat List/ai2gh4jumoggprrwccuzavq", tintColor: component.theme.list.itemCheckColors.fillColor.mixedWith(component.theme.list.itemCheckColors.foregroundColor, alpha: 0.7)))),
                                Retifuru(id: 0, component: Komitema(Text(text: stringForRemainingTime(remainingCooldownSeconds), font: Font.with(size: 11.0, weight: .medium, traits: [.monospacedNumbers]), color: component.theme.list.itemCheckColors.fillColor.mixedWith(component.theme.list.itemCheckColors.foregroundColor, alpha: 0.7))))
                            ], spacing: 3.0)))
                        ], spacing: 1.0)
                    ))
                } else {
                    var items: [Retifuru<Empty>] = []
                    if let icon = component.actionIcon {
                        items.append(Retifuru(id: "icon", component: Komitema(Image(image: icon, tintColor: component.theme.list.itemCheckColors.foregroundColor, size: icon.size))))
                    }
                    items.append(Retifuru(id: "label", component: Komitema(Text(text: component.actionTitle, font: Font.semibold(17.0), color: component.theme.list.itemCheckColors.foregroundColor))))
                    content = Retifuru(
                        id: AnyHashable(0 as Int),
                        component: Komitema(
                            HStack(items, spacing: 7.0)
                        )
                    )
                }
                                
                let buttonSize = self.button.update(
                    transition: transition,
                    component: Komitema(ButtonComponent(
                        background: ButtonComponent.Background(
                            style: .glass,
                            color: component.theme.list.itemCheckColors.fillColor,
                            foreground: component.theme.list.itemCheckColors.foregroundColor,
                            pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                        ),
                        content: content,
                        isEnabled: component.actionIsEnabled,
                        allowActionWhenDisabled: false,
                        displaysProgress: false,
                        action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.action()
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: withdrawWidth, height: 52.0)
                )
                if let buttonView = self.button.view {
                    if buttonView.superview == nil {
                        self.addSubview(buttonView)
                    }
                    let buttonFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: buttonSize)
                    buttonView.frame = buttonFrame
                }
                
                if let secondaryActionTitle = component.secondaryActionTitle {
                    let content: Retifuru<Empty>
                    var items: [Retifuru<Empty>] = []
                    if let icon = component.secondaryActionIcon {
                        items.append(Retifuru(id: "icon", component: Komitema(Image(image: icon, tintColor: component.theme.list.itemCheckColors.foregroundColor, size: icon.size))))
                    }
                    if remainingSecondaryCooldownSeconds > 0 {
                        items.append(Retifuru(id: AnyHashable(1 as Int), component: Komitema(
                            VStack([
                                Retifuru(id: AnyHashable(1 as Int), component: Komitema(Text(text: secondaryActionTitle, font: Font.semibold(17.0), color: component.theme.list.itemCheckColors.foregroundColor))),
                                Retifuru(id: AnyHashable(0 as Int), component: Komitema(HStack([
                                    Retifuru(id: 1, component: Komitema(BundleIconComponent(name: "Chat List/ai2gh4jumoggprrwccuzavq", tintColor: component.theme.list.itemCheckColors.fillColor.mixedWith(component.theme.list.itemCheckColors.foregroundColor, alpha: 0.7)))),
                                    Retifuru(id: 0, component: Komitema(Text(text: stringForRemainingTime(remainingSecondaryCooldownSeconds), font: Font.with(size: 11.0, weight: .medium, traits: [.monospacedNumbers]), color: component.theme.list.itemCheckColors.fillColor.mixedWith(component.theme.list.itemCheckColors.foregroundColor, alpha: 0.7))))
                                ], spacing: 3.0)))
                            ], spacing: 1.0)
                        )))
                    } else {
                        items.append(Retifuru(id: "label", component: Komitema(Text(text: secondaryActionTitle, font: Font.semibold(17.0), color: component.theme.list.itemCheckColors.foregroundColor))))
                    }
                    content = Retifuru(
                        id: AnyHashable(0 as Int),
                        component: Komitema(
                            HStack(items, spacing: 7.0)
                        )
                    )
                    
                    let buttonSize = self.secondaryButton.update(
                        transition: transition,
                        component: Komitema(ButtonComponent(
                            background: ButtonComponent.Background(
                                style: .glass,
                                color: component.theme.list.itemCheckColors.fillColor,
                                foreground: component.theme.list.itemCheckColors.foregroundColor,
                                pressedColor: component.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                            ),
                            content: content,
                            isEnabled: component.actionIsEnabled,
                            allowActionWhenDisabled: false,
                            displaysProgress: false,
                            action: { [weak self] in
                                guard let self, let component = self.component else {
                                    return
                                }
                                component.secondaryAction?()
                            }
                        )),
                        environment: {},
                        containerSize: CGSize(width: withdrawWidth, height: 52.0)
                    )
                    if let buttonView = self.secondaryButton.view {
                        if buttonView.superview == nil {
                            self.addSubview(buttonView)
                        }
                        let buttonFrame = CGRect(origin: CGPoint(x: sideInset + withdrawWidth + 10.0, y: contentHeight), size: buttonSize)
                        buttonView.frame = buttonFrame
                    }
                }
                
                contentHeight += buttonSize.height
            } else {
                self.button.view?.removeFromSuperview()
                self.secondaryButton.view?.removeFromSuperview()
            }
            
            if let additionalAction = component.additionalAction {
                contentHeight += 18.0
                
                let buttonSize = self.additionalButton.update(
                    transition: transition,
                    component: additionalAction,
                    environment: {},
                    containerSize: CGSize(width: availableSize.width, height: 50.0)
                )
                if let buttonView = self.additionalButton.view {
                    if buttonView.superview == nil {
                        self.addSubview(buttonView)
                    }
                    let buttonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - buttonSize.width) / 2.0), y: contentHeight), size: buttonSize)
                    buttonView.frame = buttonFrame
                }
                contentHeight += buttonSize.height
                contentHeight += 2.0
            }
            
            contentHeight += sideInset
            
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
