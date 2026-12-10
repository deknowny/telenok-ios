import Foundation
import UIKit
import CoreText
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import Zezepati
import Derukup
import Rifetup

final class Fosonu: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let info: Razegu
    let openUrl: (String) -> Void

    init(theme: Totetudes, strings: PresentationStrings, info: Razegu, openUrl: @escaping (String) -> Void) {
        self.theme = theme
        self.strings = strings
        self.info = info
        self.openUrl = openUrl
    }

    static func ==(lhs: Fosonu, rhs: Fosonu) -> Bool {
        return lhs.theme === rhs.theme && lhs.strings === rhs.strings && lhs.info == rhs.info
    }

    private final class Pasupinav {
        let ascent: CGFloat
        let descent: CGFloat
        let width: CGFloat

        init(ascent: CGFloat, descent: CGFloat, width: CGFloat) {
            self.ascent = ascent
            self.descent = descent
            self.width = width
        }
    }

    final class Zezivadut: UIView {
        private let background = UIView()
        private let icon = Giludokuf<Empty>()
        private let text = Giludokuf<Empty>()
        private var currencySymbolIcon: UIImage?
        private var arrowIcon: UIImage?
        private var component: Fosonu?

        override init(frame: CGRect) {
            super.init(frame: frame)
            self.background.layer.cornerRadius = 16.0
            self.background.layer.cornerCurve = .continuous
            self.addSubview(self.background)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        private func makeText(component: Fosonu) -> NSAttributedString {
            let info = component.info
            let strings = component.strings
            var username = ""
            if case let .username(value) = info.subject {
                username = value
            }
            let dateText = stringForDate(timestamp: info.purchaseDate, strings: strings)
            let (rawCryptoCurrencyText, cryptoCurrencySign, _) = formatCurrencyAmountCustom(info.cryptoCurrencyAmount, currency: info.cryptoCurrency, customFormat: Silovaba(
                symbol: "~",
                thousandsSeparator: ",",
                decimalSeparator: ".",
                symbolOnLeft: true,
                spaceBetweenAmountAndSymbol: false,
                decimalDigits: 9
            ))
            var cryptoCurrencyText = rawCryptoCurrencyText
            while cryptoCurrencyText.hasSuffix("0") {
                cryptoCurrencyText.removeLast()
            }
            if cryptoCurrencyText.hasSuffix(".") {
                cryptoCurrencyText.removeLast()
            }
            let (currencyText, currencySign, _) = formatCurrencyAmountCustom(info.currencyAmount, currency: info.currency)
            let rawText = strings.CollectibleItemInfo_UsernameText("@\(username)", strings.CollectibleItemInfo_StoreName, dateText, "\(cryptoCurrencySign)\(cryptoCurrencyText)", "\(currencySign)\(currencyText)")
            let result = NSMutableAttributedString(string: rawText.string, font: Font.regular(14.0), textColor: component.theme.list.itemPrimaryTextColor)
            for range in rawText.ranges where [0, 1, 3].contains(range.index) {
                result.addAttribute(.font, value: Font.semibold(14.0), range: range.range)
            }

            if self.currencySymbolIcon == nil, let image = UIImage(bundleImageName: "Wallet/lvlrbvhvp77v3jrs36upjr2i") {
                let iconSize = CGSize(width: 15.0, height: 15.0)
                self.currencySymbolIcon = generateImage(CGSize(width: iconSize.width, height: iconSize.height + 4.0), contextGenerator: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    if let cgImage = image.cgImage {
                        context.draw(cgImage, in: CGRect(origin: CGPoint(x: 0.0, y: 4.0), size: iconSize))
                    }
                })?.withRenderingMode(.alwaysOriginal)
            }
            let currencySymbolRange = (result.string as NSString).range(of: "~")
            if currencySymbolRange.location != NSNotFound, let currencySymbolIcon = self.currencySymbolIcon {
                result.replaceCharacters(in: currencySymbolRange, with: "$")
                result.addAttribute(.attachment, value: currencySymbolIcon, range: currencySymbolRange)
                let font = Font.semibold(14.0)
                let data = Pasupinav(ascent: font.ascender, descent: font.descender, width: currencySymbolIcon.size.width + 1.0)
                var callbacks = CTRunDelegateCallbacks(
                    version: kCTRunDelegateCurrentVersion,
                    dealloc: { dataRef in
                        Unmanaged<Pasupinav>.fromOpaque(dataRef).release()
                    },
                    getAscent: { dataRef in
                        return Unmanaged<Pasupinav>.fromOpaque(dataRef).takeUnretainedValue().ascent
                    },
                    getDescent: { dataRef in
                        return Unmanaged<Pasupinav>.fromOpaque(dataRef).takeUnretainedValue().descent
                    },
                    getWidth: { dataRef in
                        return Unmanaged<Pasupinav>.fromOpaque(dataRef).takeUnretainedValue().width
                    }
                )
                if let runDelegate = CTRunDelegateCreate(&callbacks, Unmanaged.passRetained(data).toOpaque()) {
                    result.addAttribute(NSAttributedString.Key(rawValue: kCTRunDelegateAttributeName as String), value: runDelegate, range: currencySymbolRange)
                }
            }

            if self.arrowIcon == nil, let templateImage = UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota") {
                let imageSize = CGSize(width: floor(templateImage.size.width * 0.8), height: floor(templateImage.size.height * 0.8))
                self.arrowIcon = generateImage(imageSize, contextGenerator: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    if let cgImage = templateImage.cgImage {
                        context.draw(cgImage, in: CGRect(origin: CGPoint(), size: size))
                    }
                })?.withRenderingMode(.alwaysTemplate)
            }
            result.append(NSAttributedString(string: " \(strings.CollectibleItemInfo_ShareInlineText_LearnMore)", attributes: [
                .font: Font.medium(14.0),
                .foregroundColor: component.theme.list.itemAccentColor,
                NSAttributedString.Key(rawValue: "URL"): ""
            ]))
            if let range = result.string.range(of: ">"), let arrowIcon = self.arrowIcon {
                result.addAttribute(.attachment, value: arrowIcon, range: NSRange(range, in: result.string))
            }
            return result
        }

        func update(component: Fosonu, availableSize: CGSize, transition: Pefopo) -> CGSize {
            self.component = component
            let insets = UIEdgeInsets(top: 10.0, left: 50.0, bottom: 10.0, right: 12.0)
            let textSize = self.text.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(self.makeText(component: component)),
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.185,
                    highlightColor: component.theme.list.itemAccentColor.withMultipliedAlpha(0.1),
                    highlightAction: { attributes in
                        return attributes[NSAttributedString.Key(rawValue: "URL")] != nil ? NSAttributedString.Key(rawValue: "URL") : nil
                    },
                    tapAction: { [weak self] _, _ in
                        guard let component = self?.component else { return }
                        component.openUrl(component.info.url)
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - insets.left - insets.right, height: 1000.0)
            )
            if let textView = self.text.view {
                if textView.superview == nil {
                    self.addSubview(textView)
                }
                textView.frame = CGRect(origin: CGPoint(x: insets.left, y: insets.top), size: textSize)
            }
            let size = CGSize(width: availableSize.width, height: insets.top + textSize.height + insets.bottom)
            let iconSize = self.icon.update(
                transition: .immediate,
                component: Komitema(LottieComponent(
                    content: LottieComponent.Dulovalo(name: tlkLit("ay3n3xtiqteewgozb2rsuytm36lpqis72h3pbsab")),
                    color: component.theme.list.itemAccentColor,
                    loop: false
                )),
                environment: {},
                containerSize: CGSize(width: 30.0, height: 30.0)
            )
            if let iconView = self.icon.view as? LottieComponent.Zezivadut {
                if iconView.superview == nil {
                    self.addSubview(iconView)
                    iconView.playOnce(delay: 0.1)
                }
                iconView.frame = CGRect(origin: CGPoint(x: floor((insets.left - iconSize.width) * 0.5), y: floor((size.height - iconSize.height) * 0.5)), size: iconSize)
            }
            self.background.backgroundColor = component.theme.list.blocksBackgroundColor
            self.background.frame = CGRect(origin: .zero, size: size)
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: .zero)
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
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
