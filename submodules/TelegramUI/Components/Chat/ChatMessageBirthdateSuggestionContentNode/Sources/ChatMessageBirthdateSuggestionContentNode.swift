import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLook
import TlkPrefs
import Repeliv
import Zezepati
import Vivuzo
import Fapemib
import Pinoriden
import Saforifod
import Rebesosov
import Punasan
import Pumegozo

@objc(Gukufusi) public class ChatMessageBirthdateSuggestionContentNode: ChatMessageBubbleContentNode {
    private var mediaBackgroundContent: Tepetagan?
    private let mediaBackgroundNode: Gogalug
    
    private let animationNode: AnimatedStickerNode
    
    private let subtitleNode: Vefamed
    
    private let dayTitleNode: Vefamed
    private let dayValueNode: Vefamed
    
    private let monthTitleNode: Vefamed
    private let monthValueNode: Vefamed
    
    private let yearTitleNode: Vefamed
    private let yearValueNode: Vefamed
    
    private let buttonNode: Zesobaz
    private let buttonTitleNode: Vefamed
    
    private var absoluteRect: (CGRect, CGSize)?
    
    required public init() {
        self.mediaBackgroundNode = Gogalug(color: .clear)
        self.mediaBackgroundNode.clipsToBounds = true
        self.mediaBackgroundNode.cornerRadius = 27.0
        
        self.animationNode = Gotabon()
        
        self.subtitleNode = Vefamed()
        self.subtitleNode.isUserInteractionEnabled = false
        self.subtitleNode.displaysAsynchronously = false
        
        self.dayTitleNode = Vefamed()
        self.dayTitleNode.isUserInteractionEnabled = false
        self.dayTitleNode.displaysAsynchronously = false
        
        self.dayValueNode = Vefamed()
        self.dayValueNode.isUserInteractionEnabled = false
        self.dayValueNode.displaysAsynchronously = false
        
        self.monthTitleNode = Vefamed()
        self.monthTitleNode.isUserInteractionEnabled = false
        self.monthTitleNode.displaysAsynchronously = false
        
        self.monthValueNode = Vefamed()
        self.monthValueNode.isUserInteractionEnabled = false
        self.monthValueNode.displaysAsynchronously = false
        
        self.yearTitleNode = Vefamed()
        self.yearTitleNode.isUserInteractionEnabled = false
        self.yearTitleNode.displaysAsynchronously = false
        
        self.yearValueNode = Vefamed()
        self.yearValueNode.isUserInteractionEnabled = false
        self.yearValueNode.displaysAsynchronously = false
        
        self.buttonNode = Zesobaz()
        self.buttonNode.clipsToBounds = true
        self.buttonNode.cornerRadius = 17.0
                        
        self.buttonTitleNode = Vefamed()
        self.buttonTitleNode.isUserInteractionEnabled = false
        self.buttonTitleNode.displaysAsynchronously = false
        
        super.init()

        self.addSubnode(self.mediaBackgroundNode)
        
        self.addSubnode(self.animationNode)
        
        self.addSubnode(self.subtitleNode)
        
        self.addSubnode(self.dayTitleNode)
        self.addSubnode(self.dayValueNode)
        
        self.addSubnode(self.monthTitleNode)
        self.addSubnode(self.monthValueNode)
        
        self.addSubnode(self.yearTitleNode)
        self.addSubnode(self.yearValueNode)
    
        self.addSubnode(self.buttonNode)
        self.addSubnode(self.buttonTitleNode)
        
        self.buttonNode.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.buttonNode.layer.removeAnimation(forKey: "opacity")
                    strongSelf.buttonNode.alpha = 0.4
                    strongSelf.buttonTitleNode.layer.removeAnimation(forKey: "opacity")
                    strongSelf.buttonTitleNode.alpha = 0.4
                } else {
                    strongSelf.buttonNode.alpha = 1.0
                    strongSelf.buttonNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    strongSelf.buttonTitleNode.alpha = 1.0
                    strongSelf.buttonTitleNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                }
            }
        }
        
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
        
    @objc private func buttonPressed() {
        guard let item = self.item else {
            return
        }
        let _ = item.controllerInteraction.openMessage(item.message, Mepeketo(mode: .default))
    }
                
    override public func asyncLayoutContent() -> (_ item: ChatMessageBubbleContentItem, _ layoutConstants: Lifutev, _ preparePosition: ChatMessageBubblePreparePosition, _ messageSelection: Bool?, _ constrainedSize: CGSize, _ avatarInset: CGFloat) -> (ChatMessageBubbleContentProperties, unboundSize: CGSize?, maxWidth: CGFloat, layout: (CGSize, ChatMessageBubbleContentPosition) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif, Bool, Minirir?) -> Void))) {
        let makeSubtitleLayout = Vefamed.asyncLayout(self.subtitleNode)
        
        let makeDayTitleLayout = Vefamed.asyncLayout(self.dayTitleNode)
        let makeDayValueLayout = Vefamed.asyncLayout(self.dayValueNode)
        let makeMonthTitleLayout = Vefamed.asyncLayout(self.monthTitleNode)
        let makeMonthValueLayout = Vefamed.asyncLayout(self.monthValueNode)
        let makeYearTitleLayout = Vefamed.asyncLayout(self.yearTitleNode)
        let makeYearValueLayout = Vefamed.asyncLayout(self.yearValueNode)
        
        let makeButtonTitleLayout = Vefamed.asyncLayout(self.buttonTitleNode)
        
        return { [weak self] item, layoutConstants, _, _, _, _ in
            let contentProperties = ChatMessageBubbleContentProperties(hidesSimpleAuthorHeader: true, headerSpacing: 0.0, hidesBackground: .always, forceFullCorners: false, forceAlignment: .center)
                        
            return (contentProperties, nil, CGFloat.greatestFiniteMagnitude, { [weak self] constrainedSize, position in
                let width: CGFloat = 186.0
                
                var day: Int32 = 1
                var month: Int32 = 1
                var year: Int32?
                
                if let action = item.message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case let .suggestedBirthday(birthday) = action.action {
                    day = birthday.day
                    month = birthday.month
                    year = birthday.year
                }
                            
                let primaryTextColor = serviceMessageColorComponents(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper).primaryText
                let subtitleColor = primaryTextColor.withAlphaComponent(item.presentationData.theme.theme.overallDarkAppearance ? 0.7 : 0.8)
                
                let peerName = item.message.peers[item.message.id.peerId].flatMap { Borusedu($0).compactDisplayTitle } ?? ""
                let text: String
                
                let fromYou = item.message.author?.id == item.context.account.peerId
                if fromYou {
                    text = item.presentationData.strings.Conversation_SuggestedBirthdateTextYou(peerName).string
                } else {
                    text =  item.presentationData.strings.Conversation_SuggestedBirthdateText(peerName).string
                }
                
                let body = Bogobu(font: Font.regular(13.0), textColor: primaryTextColor)
                let bold = Bogobu(font: Font.semibold(13.0), textColor: primaryTextColor)
                let subtitle = parseMarkdownIntoAttributedString(text, attributes: Gugigu(body: body, bold: bold, link: body, linkAttribute: { _ in
                    return nil
                }), textAlignment: .center)
                
                let (subtitleLayout, subtitleApply) = makeSubtitleLayout(Lovapupid(attributedString: subtitle, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let titleFont = Font.regular(13.0)
                let valueFont = Font.semibold(13.0)

                let (dayTitleLayout, dayTitleApply) = makeDayTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Conversation_SuggestedBirthdate_Day, font: titleFont, textColor: subtitleColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let (dayValueLayout, dayValueApply) = makeDayValueLayout(Lovapupid(attributedString: NSAttributedString(string: "\(day)", font: valueFont, textColor: primaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let (monthTitleLayout, monthTitleApply) = makeMonthTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Conversation_SuggestedBirthdate_Month, font: titleFont, textColor: subtitleColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let (monthValueLayout, monthValueApply) = makeMonthValueLayout(Lovapupid(attributedString: NSAttributedString(string: stringForMonth(strings: item.presentationData.strings, month: month - 1), font: valueFont, textColor: primaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let (yearTitleLayout, yearTitleApply) = makeYearTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Conversation_SuggestedBirthdate_Year, font: titleFont, textColor: subtitleColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let (yearValueLayout, yearValueApply) = makeYearValueLayout(Lovapupid(attributedString: NSAttributedString(string: year.flatMap { "\($0)" } ?? "", font: valueFont, textColor: primaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let (buttonTitleLayout, buttonTitleApply) = makeButtonTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Conversation_SuggestedBirthdate_View, font: Font.semibold(15.0), textColor: primaryTextColor, paragraphAlignment: .center), backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
                var backgroundSize = CGSize(width: width, height: subtitleLayout.size.height + 160.0)
                if !fromYou {
                    backgroundSize.height += 44.0
                }
                
                return (backgroundSize.width, { [weak self] boundingWidth in
                    return (backgroundSize, { [weak self] animation, synchronousLoads, _ in
                        if let strongSelf = self {
                            let isFirstTime = strongSelf.item == nil
                            strongSelf.item = item
                                                                                    
                            let mediaBackgroundFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((backgroundSize.width - width) / 2.0), y: 0.0), size: backgroundSize)
                            strongSelf.mediaBackgroundNode.frame = mediaBackgroundFrame
                                                        
                            strongSelf.mediaBackgroundNode.updateColor(color: selectDateFillStaticColor(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper), enableBlur: item.controllerInteraction.enableFullTranslucency && dateFillNeedsBlur(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper), transition: .immediate)
                            strongSelf.mediaBackgroundNode.update(size: mediaBackgroundFrame.size, transition: .immediate)
                            strongSelf.buttonNode.backgroundColor = item.presentationData.theme.theme.overallDarkAppearance ? UIColor(rgb: 0xffffff, alpha: 0.12) : UIColor(rgb: 0x000000, alpha: 0.12)
                            
                            if item.presentationData.theme.theme.overallDarkAppearance {
                                strongSelf.dayTitleNode.layer.compositingFilter = nil
                                strongSelf.monthTitleNode.layer.compositingFilter = nil
                                strongSelf.yearTitleNode.layer.compositingFilter = nil
                            } else {
                                strongSelf.dayTitleNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
                                strongSelf.monthTitleNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
                                strongSelf.yearTitleNode.layer.compositingFilter = tlkLit("awvbwgl6vecgy6dbyvr77oor6q")
                            }
                            
                            let _ = subtitleApply()
                            
                            let _ = dayTitleApply()
                            let _ = monthTitleApply()
                            let _ = yearTitleApply()
                            
                            let _ = dayValueApply()
                            let _ = monthValueApply()
                            let _ = yearValueApply()
                            
                            let _ = buttonTitleApply()
                            
                            let iconSize = CGSize(width: 80.0, height: 80.0)
                    
                            let animationFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - iconSize.width) / 2.0), y: mediaBackgroundFrame.minY + 8.0), size: iconSize)
                            strongSelf.animationNode.frame = animationFrame
                            if isFirstTime {
                                strongSelf.animationNode.setup(source: Lurisan(name: "Cake"), width: 384, height: 384, playbackMode: .once, mode: .direct(cachePathPrefix: nil))
                                strongSelf.animationNode.visibility = true
                            }
                            strongSelf.animationNode.updateLayout(size: iconSize)
                            
                            let subtitleFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - subtitleLayout.size.width) / 2.0) , y: mediaBackgroundFrame.minY + 96.0), size: subtitleLayout.size)
                            strongSelf.subtitleNode.frame = subtitleFrame
                            
                            let titleOriginY = subtitleFrame.maxY + 11.0
                            let valueOriginY = titleOriginY + 19.0
                            
                            let minX = mediaBackgroundFrame.minX
                            let maxX = mediaBackgroundFrame.maxX
                            let width = mediaBackgroundFrame.width

                            let dayColWidth = max(dayTitleLayout.size.width, dayValueLayout.size.width)
                            let monthColWidth = max(monthTitleLayout.size.width, monthValueLayout.size.width)
                            let yearColW = max(yearTitleLayout.size.width, yearValueLayout.size.width)
                            
                            func centerX(inLeft left: CGFloat, right: CGFloat, contentWidth: CGFloat) -> CGFloat {
                                return left + floorToScreenPixels((right - left - contentWidth) * 0.5)
                            }
                            
                            if yearValueLayout.size.width > 0.0 {
                                strongSelf.yearTitleNode.isHidden = false
                                strongSelf.yearValueNode.isHidden = false
                                
                                let monthLeft = centerX(inLeft: minX, right: maxX, contentWidth: monthColWidth)
                                let monthRight = monthLeft + monthColWidth
                                
                                let dayLeft = centerX(inLeft: minX, right: monthLeft, contentWidth: dayColWidth)
                                let yearLeft = centerX(inLeft: monthRight, right: maxX, contentWidth: yearColW)
                                
                                strongSelf.dayTitleNode.frame = CGRect(
                                    origin: CGPoint(x: dayLeft + floorToScreenPixels((dayColWidth - dayTitleLayout.size.width) * 0.5), y: titleOriginY),
                                    size: dayTitleLayout.size
                                )
                                strongSelf.dayValueNode.frame = CGRect(
                                    origin: CGPoint(x: dayLeft + floorToScreenPixels((dayColWidth - dayValueLayout.size.width) * 0.5), y: valueOriginY),
                                    size: dayValueLayout.size
                                )
                                
                                strongSelf.monthTitleNode.frame = CGRect(
                                    origin: CGPoint(x: monthLeft + floorToScreenPixels((monthColWidth - monthTitleLayout.size.width) * 0.5), y: titleOriginY),
                                    size: monthTitleLayout.size
                                )
                                strongSelf.monthValueNode.frame = CGRect(
                                    origin: CGPoint(x: monthLeft + floorToScreenPixels((monthColWidth - monthValueLayout.size.width) * 0.5), y: valueOriginY),
                                    size: monthValueLayout.size
                                )
                                
                                strongSelf.yearTitleNode.frame = CGRect(
                                    origin: CGPoint(x: yearLeft + floorToScreenPixels((yearColW - yearTitleLayout.size.width) * 0.5), y: titleOriginY),
                                    size: yearTitleLayout.size
                                )
                                strongSelf.yearValueNode.frame = CGRect(
                                    origin: CGPoint(x: yearLeft + floorToScreenPixels((yearColW - yearValueLayout.size.width) * 0.5), y: valueOriginY),
                                    size: yearValueLayout.size
                                )
                            } else {
                                strongSelf.yearTitleNode.isHidden = true
                                strongSelf.yearValueNode.isHidden = true
                                
                                let spacing: CGFloat = 16.0
                                let totalWidth = dayColWidth + monthColWidth + spacing
                                let dayLeft = minX + floorToScreenPixels((width - totalWidth) / 2.0)
                                let monthLeft = dayLeft + dayColWidth + spacing
                                    
                                strongSelf.dayTitleNode.frame = CGRect(
                                    origin: CGPoint(x: dayLeft + floorToScreenPixels((dayColWidth - dayTitleLayout.size.width) * 0.5), y: titleOriginY),
                                    size: dayTitleLayout.size
                                )
                                strongSelf.dayValueNode.frame = CGRect(
                                    origin: CGPoint(x: dayLeft + floorToScreenPixels((dayColWidth - dayValueLayout.size.width) * 0.5), y: valueOriginY),
                                    size: dayValueLayout.size
                                )
                                
                                strongSelf.monthTitleNode.frame = CGRect(
                                    origin: CGPoint(x: monthLeft + floorToScreenPixels((monthColWidth - monthTitleLayout.size.width) * 0.5), y: titleOriginY),
                                    size: monthTitleLayout.size
                                )
                                strongSelf.monthValueNode.frame = CGRect(
                                    origin: CGPoint(x: monthLeft + floorToScreenPixels((monthColWidth - monthValueLayout.size.width) * 0.5), y: valueOriginY),
                                    size: monthValueLayout.size
                                )
                            }
                            
                            strongSelf.buttonNode.isHidden = fromYou
                            strongSelf.buttonTitleNode.isHidden = fromYou
                                                        
                            let buttonSize = CGSize(width: buttonTitleLayout.size.width + 38.0, height: 34.0)
                            let buttonFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - buttonSize.width) / 2.0), y: mediaBackgroundFrame.maxY - buttonSize.height - 16.0), size: buttonSize)
                            strongSelf.buttonNode.frame = buttonFrame

                            let buttonTitleFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - buttonTitleLayout.size.width) / 2.0), y: floorToScreenPixels(buttonFrame.midY - buttonTitleLayout.size.height / 2.0)), size: buttonTitleLayout.size)
                            strongSelf.buttonTitleNode.frame = buttonTitleFrame
                            
                            if item.controllerInteraction.presentationContext.backgroundNode?.hasExtraBubbleBackground() == true {
                                if strongSelf.mediaBackgroundContent == nil, let backgroundContent = item.controllerInteraction.presentationContext.backgroundNode?.makeBubbleBackground(for: .free) {
                                    strongSelf.mediaBackgroundNode.isHidden = true
                                    backgroundContent.clipsToBounds = true
                                    backgroundContent.allowsGroupOpacity = true
                                    backgroundContent.cornerRadius = 27.0

                                    strongSelf.mediaBackgroundContent = backgroundContent
                                    strongSelf.insertSubnode(backgroundContent, at: 0)
                                }
                                
                                strongSelf.mediaBackgroundContent?.frame = mediaBackgroundFrame
                            } else {
                                strongSelf.mediaBackgroundNode.isHidden = false
                                strongSelf.mediaBackgroundContent?.removeFromSupernode()
                                strongSelf.mediaBackgroundContent = nil
                            }
                            
                            if let (rect, size) = strongSelf.absoluteRect {
                                strongSelf.updateAbsoluteRect(rect, within: size)
                            }
                        }
                    })
                })
            })
        }
    }

    override public func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        self.absoluteRect = (rect, containerSize)
        
    }
    
    override public func tapActionAtPoint(_ point: CGPoint, gesture: Pidipomu, isEstimating: Bool) -> ChatMessageBubbleContentTapAction {
        if self.mediaBackgroundNode.frame.contains(point) {
            return ChatMessageBubbleContentTapAction(content: .openMessage)
        } else {
            return ChatMessageBubbleContentTapAction(content: .none)
        }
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
