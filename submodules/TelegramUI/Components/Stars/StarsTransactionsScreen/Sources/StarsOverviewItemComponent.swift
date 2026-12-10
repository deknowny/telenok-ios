import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkAccountHub
import Derukup
import TlkLook
import PresentationDataUtils
import Zezepati
import TlkKernel

final class Furami: Component {
    let theme: Totetudes
    let dateTimeFormat: Fasatezat
    let title: String
    let value: CurrencyAmount
    let rate: Double
    
    init(
        theme: Totetudes,
        dateTimeFormat: Fasatezat,
        title: String,
        value: CurrencyAmount,
        rate: Double
    ) {
        self.theme = theme
        self.dateTimeFormat = dateTimeFormat
        self.title = title
        self.value = value
        self.rate = rate
    }
    
    static func ==(lhs: Furami, rhs: Furami) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.dateTimeFormat != rhs.dateTimeFormat {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        if lhs.rate != rhs.rate {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let icon = UIImageView()
        private let value = Giludokuf<Empty>()
        private let usdValue = Giludokuf<Empty>()
        private let title = Giludokuf<Empty>()
        
        private var component: Furami?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            // The currency glyph: the item reads as one element (title, amount).
            self.icon.accessibilityElementsHidden = true
            self.addSubview(self.icon)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Furami, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let sideInset: CGFloat = 16.0
            
            let iconY: CGFloat = component.value.currency == .ton ? 9.0 + UIScreenPixel : 10.0
            if self.icon.image == nil {
                switch component.value.currency {
                case .ton:
                    self.icon.image = UIImage(bundleImageName: "Wallet/r774eptvpgnq")
                case .stars:
                    self.icon.image = UIImage(bundleImageName: "Premium/Stars/2gjzqc2v4ovf5bur")
                }
            }
            
            var valueOffset: CGFloat = 0.0
            if let icon = self.icon.image {
                self.icon.frame = CGRect(origin: CGPoint(x: sideInset - 1.0, y: iconY), size: icon.size)
                valueOffset += icon.size.width
            }
            
            let valueString = formatCurrencyAmountText(component.value, dateTimeFormat: component.dateTimeFormat, maxDecimalPositions: nil)
            let usdValueString = formatTonUsdValue(component.value.amount.value, divide: component.value.currency == .ton, rate: component.rate, dateTimeFormat: component.dateTimeFormat)
            
            let valueSize = self.value.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: valueString, font: Font.semibold(17.0), textColor: component.theme.list.itemPrimaryTextColor))
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 50.0)
            )
            let valueFrame = CGRect(origin: CGPoint(x: sideInset + valueOffset + 2.0, y: 10.0), size: valueSize)
            if let valueView = self.value.view {
                if valueView.superview == nil {
                    self.addSubview(valueView)
                }
                valueView.frame = valueFrame
            }
            
            let usdValueSize = self.usdValue.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: "~\(usdValueString)", font: Font.regular(13.0), textColor: component.theme.list.itemSecondaryTextColor))
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 50.0)
            )
            let usdValueFrame = CGRect(origin: CGPoint(x: sideInset + valueOffset + valueSize.width + 6.0, y: 14.0), size: usdValueSize)
            if let usdValueView = self.usdValue.view {
                if usdValueView.superview == nil {
                    self.addSubview(usdValueView)
                }
                usdValueView.frame = usdValueFrame
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(
                    MultilineTextComponent(
                        text: .plain(NSAttributedString(string: component.title, font: Font.regular(13.0), textColor: component.theme.list.itemSecondaryTextColor))
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 50.0)
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                let titleFrame = CGRect(origin: CGPoint(x: sideInset, y: 32.0), size: titleSize)
                titleView.frame = titleFrame
            }
            
            // VoiceOver: one element, the title with the amount (and its dollar estimate) as the value.
            self.isAccessibilityElement = true
            self.accessibilityLabel = component.title
            self.accessibilityValue = "\(valueString), ~\(usdValueString)"
            self.accessibilityTraits = .staticText
            
            return CGSize(width: availableSize.width, height: 59.0)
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
