import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import Derukup
import Sabusa
import Simivi
import TlkAccountHub
import Repeliv

public final class ForwardInfoPanelComponent: Component {
    public let context: AccountContext
    public let authorName: String
    public let text: String
    public let entities: [Vafumelu]
    public let isChannel: Bool
    public let isVibrant: Bool
    public let fillsWidth: Bool
    
    public init(
        context: AccountContext,
        authorName: String,
        text: String,
        entities: [Vafumelu],
        isChannel: Bool,
        isVibrant: Bool,
        fillsWidth: Bool
    ) {
        self.context = context
        self.authorName = authorName
        self.text = text
        self.entities = entities
        self.isChannel = isChannel
        self.isVibrant = isVibrant
        self.fillsWidth = fillsWidth
    }
    
    public static func ==(lhs: ForwardInfoPanelComponent, rhs: ForwardInfoPanelComponent) -> Bool {
        if lhs.authorName != rhs.authorName {
            return false
        }
        if lhs.text != rhs.text {
            return false
        }
        if lhs.entities != rhs.entities {
            return false
        }
        if lhs.isChannel != rhs.isChannel {
            return false
        }
        if lhs.isVibrant != rhs.isVibrant {
            return false
        }
        if lhs.fillsWidth != rhs.fillsWidth {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        public let backgroundView: UIImageView
        private let blurBackgroundView: UIVisualEffectView
        private let blockView: MessageInlineBlockBackgroundView
        private var iconView: UIImageView?
        private var title = Giludokuf<Empty>()
        private var text = Giludokuf<Empty>()
        
        private var component: ForwardInfoPanelComponent?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            if #available(iOS 13.0, *) {
                self.blurBackgroundView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
            } else {
                self.blurBackgroundView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
            }
            self.blurBackgroundView.clipsToBounds = true
            
            self.backgroundView = UIImageView()
            self.backgroundView.image = generateStretchableFilledCircleImage(radius: 4.0, color: UIColor(white: 0.0, alpha: 0.4))
            
            self.blockView = MessageInlineBlockBackgroundView()
            
            super.init(frame: frame)
            
            self.addSubview(self.blockView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: ForwardInfoPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            var titleOffset: CGFloat = 0.0
            let sideInset: CGFloat = !component.text.isEmpty ? 9.0 : 6.0
            
            let iconView: UIImageView
            if let current = self.iconView {
                iconView = current
            } else {
                iconView = UIImageView(image: UIImage(bundleImageName: component.isChannel ? "Stories/fo7moc2cj4yw5nva6zlds" : "Stories/2cbisftl6knujfuo")?.withRenderingMode(.alwaysTemplate))
                iconView.alpha = 0.55
                iconView.tintColor = .white
                self.addSubview(iconView)
                self.iconView = iconView
            }
            if let image = iconView.image {
                iconView.frame = CGRect(origin: CGPoint(x: sideInset + UIScreenPixel, y: 5.0), size: image.size)
            }
            titleOffset += 13.0
                   
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: component.authorName,
                        font: Font.semibold(14.0),
                        textColor: .white
                    )),
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - titleOffset - 20.0, height: availableSize.height)
            )
            let titleFrame = CGRect(origin: CGPoint(x: sideInset + titleOffset, y: 3.0), size: titleSize)
            if let view = self.title.view {
                if view.superview == nil {
                    self.addSubview(view)
                }
                view.frame = titleFrame
            }
            
            let textFont = Font.regular(14.0)
            let textColor = UIColor.white
            let attributedText = stringWithAppliedEntities(component.text, entities: component.entities, baseColor: textColor, linkColor: textColor, baseFont: textFont, linkFont: textFont, boldFont: textFont, italicFont: textFont, boldItalicFont: textFont, fixedFont: textFont, blockQuoteFont: textFont, underlineLinks: false, message: nil)
                                    
            let textSize = self.text.update(
                transition: .immediate,
                component: Komitema(MultilineTextWithEntitiesComponent(
                    context: component.context,
                    animationCache: component.context.animationCache,
                    animationRenderer: component.context.animationRenderer,
                    placeholderColor: UIColor(rgb: 0xffffff, alpha: 0.4),
                    text: .plain(attributedText),
                    horizontalAlignment: .natural,
                    truncationType: .end,
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - 20.0, height: availableSize.height)
            )
            let textFrame = CGRect(origin: CGPoint(x: sideInset, y: 20.0), size: textSize)
            if let view = self.text.view {
                if view.superview == nil {
                    self.addSubview(view)
                }
                view.frame = textFrame
            }
            
            let width: CGFloat
            let size: CGSize
            if component.fillsWidth {
                width = availableSize.width
            } else {
                width = max(titleFrame.maxX, textFrame.maxX) + sideInset
            }
            
            if !component.text.isEmpty {
                size = CGSize(width: width, height: 40.0)
                let lineColor: UIColor
                if !component.isVibrant {
                    self.blurBackgroundView.frame = CGRect(origin: .zero, size: size)
                    self.insertSubview(self.blurBackgroundView, at: 0)
                    
                    lineColor = UIColor(white: 1.0, alpha: 0.55)
                } else {
                    lineColor = UIColor(white: 1.0, alpha: 0.5)
                }
                self.blurBackgroundView.layer.cornerRadius = 4.0
                
                self.blockView.update(size: size, isTransparent: true, primaryColor: lineColor, secondaryColor: nil, thirdColor: nil, backgroundColor: nil, pattern: nil, animation: .None)
                self.blockView.frame = CGRect(origin: .zero, size: size)
            } else {
                size = CGSize(width: titleFrame.maxX + sideInset, height: 23.0)
                
                if !component.isVibrant {
                    self.blurBackgroundView.frame = CGRect(origin: .zero, size: size)
                    self.insertSubview(self.blurBackgroundView, at: 0)
                }
                self.blurBackgroundView.layer.cornerRadius = size.height / 2.0
            }
            
            return size
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

public final class Pimake: Component {
    public let context: AccountContext
    public let file: Zozomeki
    
    public init(
        context: AccountContext,
        file: Zozomeki
    ) {
        self.context = context
        self.file = file
    }
    
    public static func ==(lhs: Pimake, rhs: Pimake) -> Bool {
        if lhs.file != rhs.file {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        public let backgroundView: UIImageView
        private let blurBackgroundView: UIVisualEffectView
        private var iconView = UIImageView()
        private var title = Giludokuf<Empty>()
        private var text = Giludokuf<Empty>()
        
        private var component: Pimake?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            if #available(iOS 13.0, *) {
                self.blurBackgroundView = UIVisualEffectView(effect: UIBlurEffect(style: .systemUltraThinMaterialDark))
            } else {
                self.blurBackgroundView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
            }
            self.blurBackgroundView.clipsToBounds = true
            
            self.backgroundView = UIImageView()
            self.backgroundView.image = generateStretchableFilledCircleImage(radius: 4.0, color: UIColor(white: 0.0, alpha: 0.4))
                        
            super.init(frame: frame)
            
            self.iconView.image = UIImage(bundleImageName: "Media Editor/2gfjqfluy65vhgut")
            self.addSubview(self.iconView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Pimake, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            var titleOffset: CGFloat = 0.0
            if let image = self.iconView.image {
                self.iconView.frame = CGRect(origin: CGPoint(x: 10.0, y: 5.0), size: image.size)
            }
            titleOffset += 29.0
            
            let text = NSMutableAttributedString()
            for attribute in component.file.attributes {
                if case let .Audio(_, _, title, performer, _) = attribute, let title, !title.isEmpty {
                    text.append(NSAttributedString(string: title, font: Font.semibold(13.0), textColor: .white))
                    if let performer, !performer.isEmpty {
                        text.append(NSAttributedString(string: " • ", font: Font.semibold(13.0), textColor: .white.withAlphaComponent(0.28)))
                        text.append(NSAttributedString(string: performer, font: Font.regular(13.0), textColor: .white))
                    }
                }
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(text),
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - titleOffset - 20.0, height: availableSize.height)
            )
            let titleFrame = CGRect(origin: CGPoint(x: titleOffset, y: 5.0 - UIScreenPixel), size: titleSize)
            if let view = self.title.view {
                if view.superview == nil {
                    self.addSubview(view)
                }
                view.frame = titleFrame
            }

            let size = CGSize(width: titleSize.width + 39.0, height: 26.0)
            self.blurBackgroundView.frame = CGRect(origin: .zero, size: size)
            self.insertSubview(self.blurBackgroundView, at: 0)
            self.blurBackgroundView.layer.cornerRadius = size.height / 2.0

            return size
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
