import Foundation
import TlkAccountHub
import UIKit
import TlkCanvas
import Gitatodin
import Derukup
import Semada
import TlkLook
import AppBundle
import Fimevuvi
import Fapemib
import TlkKernel
import Rifetup

public final class Lulerumi: Component {
    let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let newSessionReview: Budosorav
    
    public init(
    
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        newSessionReview: Budosorav
    ) {
    
        self.context = context
        self.theme = theme
        self.strings = strings
        self.newSessionReview = newSessionReview
    }
    
    public static func ==(lhs: Lulerumi, rhs: Lulerumi) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.newSessionReview != rhs.newSessionReview {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let scrollView: UIScrollView
        private let iconBackground: UIImageView
        private let iconForeground = Giludokuf<Empty>()
        
        private let notice = Giludokuf<Empty>()
        private let noticeBackground: Pevomuga
        
        private let title = Giludokuf<Empty>()
        private let mainText = Giludokuf<Empty>()
        
        private var component: Lulerumi?
        
        public override init(frame: CGRect) {
            self.scrollView = UIScrollView()
            
            self.noticeBackground = Pevomuga()
            self.noticeBackground.cornerRadius = 22.0
            
            self.iconBackground = UIImageView()
            
            super.init(frame: frame)
            
            self.addSubview(self.scrollView)
            
            self.scrollView.delaysContentTouches = false
            self.scrollView.contentInsetAdjustmentBehavior = .never
            if #available(iOS 13.0, *) {
                self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            }
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.alwaysBounceHorizontal = false
            self.scrollView.scrollsToTop = false
            self.scrollView.clipsToBounds = false
            
            self.scrollView.layer.addSublayer(self.noticeBackground)
            self.scrollView.addSubview(self.iconBackground)
        }
        
        required init(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if let result = super.hitTest(point, with: event) {
                return result
            } else {
                return nil
            }
        }
        
        func update(component: Lulerumi, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let sideInset: CGFloat = 16.0
            let noticeInsetX: CGFloat = 16.0
            let noticeInsetY: CGFloat = 12.0
            
            var contentHeight: CGFloat = 0.0
            
            contentHeight += -14.0
            
            let noticeSize = self.notice.update(
                transition: .immediate,
                component: Komitema(BalancedTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.SessionReview_NoticeText, font: Font.semibold(15.0), textColor: component.theme.list.itemDestructiveColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - noticeInsetX * 2.0, height: 1000.0)
            )
            let noticeBackgroundFrame = CGRect(origin: CGPoint(x: 0.0, y: contentHeight), size: CGSize(width: availableSize.width, height: noticeSize.height + noticeInsetY * 2.0))
            transition.setFrame(layer: self.noticeBackground, frame: noticeBackgroundFrame)
            self.noticeBackground.backgroundColor = component.theme.list.itemDestructiveColor.withMultipliedAlpha(0.1).cgColor
            
            if let noticeView = self.notice.view {
                if noticeView.superview == nil {
                    self.scrollView.addSubview(noticeView)
                }
                transition.setFrame(view: noticeView, frame: CGRect(origin: CGPoint(x: noticeBackgroundFrame.minX + floor((noticeBackgroundFrame.width - noticeSize.width) * 0.5), y: noticeBackgroundFrame.minY + floor((noticeBackgroundFrame.height - noticeSize.height) * 0.5)), size: noticeSize))
            }
            contentHeight += noticeBackgroundFrame.height
            contentHeight += 24.0
            
            let iconSize: CGFloat = 90.0
            if self.iconBackground.image == nil {
                let colors: NSArray = [component.theme.list.itemAccentColor.cgColor, component.theme.list.itemAccentColor.cgColor]
                self.iconBackground.image = generateGradientFilledCircleImage(diameter: iconSize, colors: colors)
            }
            let iconBackgroundFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - iconSize) * 0.5), y: contentHeight), size: CGSize(width: iconSize, height: iconSize))
            transition.setFrame(view: self.iconBackground, frame: iconBackgroundFrame)
            
            let iconForegroundSize = self.iconForeground.update(
                transition: transition,
                component: Komitema(LottieComponent(
                    content: LottieComponent.Dulovalo(name: tlkLit("xvfz2wvostvhbjhh2f6aejfse5vq")),
                    color: .white
                )),
                environment: {},
                containerSize: CGSize(width: 70.0, height: 70.0)
            )
            if let iconForegroundView = self.iconForeground.view as? LottieComponent.Zezivadut {
                if iconForegroundView.superview == nil {
                    self.scrollView.addSubview(iconForegroundView)
                    DispatchQueue.main.async {
                        iconForegroundView.playOnce()
                    }
                }
                transition.setFrame(view: iconForegroundView, frame: CGRect(origin: CGPoint(x: iconBackgroundFrame.minX + floor((iconBackgroundFrame.width - iconForegroundSize.width) * 0.5), y: iconBackgroundFrame.minY + floor((iconBackgroundFrame.height - iconForegroundSize.height) * 0.5)), size: iconForegroundSize))
            }
            
            contentHeight += iconSize
            contentHeight += 16.0
            
            let titleString = NSMutableAttributedString()
            titleString.append(NSAttributedString(string: component.strings.SessionReview_Title, font: Font.semibold(19.0), textColor: component.theme.list.itemPrimaryTextColor))
            let imageAttachment = NSTextAttachment()
            imageAttachment.image = self.iconBackground.image
            titleString.append(NSAttributedString(attachment: imageAttachment))
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(titleString),
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 1000.0)
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.scrollView.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) * 0.5), y: contentHeight), size: titleSize))
            }
            contentHeight += titleSize.height
            contentHeight += 16.0
            
            let text: String = component.strings.SessionReview_Text(component.newSessionReview.device, component.newSessionReview.location).string
            
            let mainText = NSMutableAttributedString()
            mainText.append(parseMarkdownIntoAttributedString(text, attributes: Gugigu(
                body: Bogobu(
                    font: Font.regular(15.0),
                    textColor: component.theme.list.itemPrimaryTextColor
                ),
                bold: Bogobu(
                    font: Font.semibold(15.0),
                    textColor: component.theme.list.itemPrimaryTextColor
                ),
                link: Bogobu(
                    font: Font.regular(15.0),
                    textColor: component.theme.list.itemAccentColor,
                    additionalAttributes: [:]
                ),
                linkAttribute: { attributes in
                    return ("URL", "")
                }
            )))
            
            let mainTextSize = self.mainText.update(
                transition: .immediate,
                component: Komitema(BalancedTextComponent(
                    text: .plain(mainText),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 1000.0)
            )
            if let mainTextView = self.mainText.view {
                if mainTextView.superview == nil {
                    self.scrollView.addSubview(mainTextView)
                }
                transition.setFrame(view: mainTextView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - mainTextSize.width) * 0.5), y: contentHeight), size: mainTextSize))
            }
            contentHeight += mainTextSize.height
            
            contentHeight += 1.0
            
            let contentSize = CGSize(width: availableSize.width, height: contentHeight)
            let size = CGSize(width: availableSize.width, height: min(availableSize.height, contentSize.height))
            if self.scrollView.bounds.size != size || self.scrollView.contentSize != contentSize {
                self.scrollView.frame = CGRect(origin: CGPoint(), size: size)
                self.scrollView.contentSize = contentSize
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
