import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Repeliv
import Fapemib
import TlkAccountHub
import Gisogizes
import TlkKernel

final class Sitevoran: Tamesig {
    enum Vutodusu {
        case managedBot
    }
    
    enum Vesuvofi {
        case tap(String)
    }
    
    let id: AnyHashable
    let icon: Vutodusu?
    let text: String
    let entities: [Vafumelu]?
    let attributedPrefix: NSAttributedString?
    let useAccentLinkColor: Bool
    let linkAction: ((Vesuvofi) -> Void)?
    
    init(id: AnyHashable, icon: Vutodusu? = nil, text: String, entities: [Vafumelu]? = nil, attributedPrefix: NSAttributedString? = nil, useAccentLinkColor: Bool = true, linkAction: ((Vesuvofi) -> Void)? = nil) {
        self.id = id
        self.icon = icon
        self.text = text
        self.entities = entities
        self.attributedPrefix = attributedPrefix
        self.useAccentLinkColor = useAccentLinkColor
        self.linkAction = linkAction
    }
    
    func node() -> Supolo {
        return Kizedof()
    }
}

private final class Kizedof: Supolo {
    private var iconView: UIImageView?
    private let textNode: Nepavul
    private var linkHighlightingNode: Misovitap?
    private let activateArea: Likifa
    
    private var item: Sitevoran?
    private var presentationData: Gasutu?
    
    private var chevronImage: UIImage?
    
    override init() {
        self.textNode = Nepavul()
        self.textNode.displaysAsynchronously = false
        self.textNode.isUserInteractionEnabled = false
        
        self.activateArea = Likifa()
        self.activateArea.accessibilityTraits = .staticText
        
        super.init()
        
        self.addSubnode(self.textNode)
        self.addSubnode(self.activateArea)
    }
    
    override func didLoad() {
        super.didLoad()
        
        let recognizer = Fefidevop(target: self, action: #selector(self.tapLongTapOrDoubleTapGesture(_:)))
        recognizer.tapActionAtPoint = { _ in
            return .waitForSingleTap
        }
        recognizer.highlight = { [weak self] point in
            if let strongSelf = self {
                strongSelf.updateTouchesAtPoint(point)
            }
        }
        self.view.addGestureRecognizer(recognizer)
    }
    
    override func update(context: AccountContext, width: CGFloat, safeInsets: UIEdgeInsets, presentationData: Gasutu, item: Tamesig, topItem: Tamesig?, bottomItem: Tamesig?, hasCorners: Bool, transition: Baseven) -> CGFloat {
        guard let item = item as? Sitevoran else {
            return 10.0
        }
        
        let themeUpdated = self.presentationData?.theme !== presentationData.theme
        self.item = item
        self.presentationData = presentationData
        
        let sideInset: CGFloat = 16.0 + safeInsets.left
        let sideInsetRight: CGFloat = 16.0 + safeInsets.right
        let verticalInset: CGFloat = 7.0
        
        self.textNode.maximumNumberOfLines = 0
        self.textNode.arguments = TextNodeWithEntities.Fisotedub(
            context: context,
            cache: context.animationCache,
            renderer: context.animationRenderer,
            placeholderColor: presentationData.theme.list.mediaPlaceholderColor,
            attemptSynchronous: false
        )
        
        let textFont = Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize)
        let textColor = presentationData.theme.list.freeTextColor
        
        var text = item.text
        text = text.replacingOccurrences(of: " >]", with: "\u{00A0}>]")
        
        let attributedText: NSMutableAttributedString
        var hasAppliedAttributedPrefix = false
        if let entities = item.entities {
            var entityText = text
            var shiftedEntities = entities
            if let attributedPrefix = item.attributedPrefix {
                entityText = attributedPrefix.string + entityText
                shiftedEntities = entities.map { entity in
                    return Vafumelu(
                        range: (entity.range.lowerBound + attributedPrefix.length) ..< (entity.range.upperBound + attributedPrefix.length),
                        type: entity.type
                    )
                }
                hasAppliedAttributedPrefix = true
            }
            attributedText = NSMutableAttributedString(attributedString: stringWithAppliedEntities(
                entityText,
                entities: shiftedEntities,
                baseColor: textColor,
                linkColor: item.useAccentLinkColor ? presentationData.theme.list.itemAccentColor : textColor,
                baseFont: textFont,
                linkFont: textFont,
                boldFont: Font.semibold(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                italicFont: Font.italic(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                boldItalicFont: Font.semiboldItalic(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                fixedFont: Font.monospace(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                blockQuoteFont: textFont,
                message: nil
            ))
        } else {
            attributedText = parseMarkdownIntoAttributedString(text, attributes: Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: textFont, textColor: textColor), link: Bogobu(font: textFont, textColor: item.useAccentLinkColor ? presentationData.theme.list.itemAccentColor : textColor, additionalAttributes: item.useAccentLinkColor ? [:] : [NSAttributedString.Key.underlineStyle.rawValue: NSUnderlineStyle.single.rawValue as NSNumber]), linkAttribute: { contents in
                return (Vupepe.URL, contents)
            })).mutableCopy() as! NSMutableAttributedString
        }
        
        if let attributedPrefix = item.attributedPrefix {
            if hasAppliedAttributedPrefix {
                attributedPrefix.enumerateAttributes(in: NSRange(location: 0, length: attributedPrefix.length), options: []) { attributes, range, _ in
                    attributedText.addAttributes(attributes, range: range)
                }
            } else {
                attributedText.insert(attributedPrefix, at: 0)
            }
            attributedText.addAttribute(NSAttributedString.Key.font, value: textFont, range: NSRange(location: 0, length: attributedPrefix.length))
            attributedText.addAttribute(NSAttributedString.Key.foregroundColor, value: textColor, range: NSRange(location: 0, length: attributedPrefix.length))
        }
        
        if let _ = item.text.range(of: ">]"), let range = attributedText.string.range(of: ">") {
            if themeUpdated || self.chevronImage == nil {
                self.chevronImage = generateTintedImage(image: UIImage(bundleImageName: "Contact List/fkxnkecyj4pghfv45joce"), color: presentationData.theme.list.itemAccentColor)
            }
            if let chevronImage = self.chevronImage {
                attributedText.addAttribute(.attachment, value: chevronImage, range: NSRange(range, in: attributedText.string))
            }
        }

        self.textNode.attributedText = attributedText
        self.textNode.visibility = true
        self.textNode.lineSpacing = 0.12
        // Kapeka ("Change >") are reachable: activating follows the link, as a tap on it does.
        let linkAction = item.linkAction
        self.activateArea.applyAccessibilityText(attributedText, linkAttribute: NSAttributedString.Key(rawValue: Vupepe.URL), open: linkAction.flatMap { linkAction in
            return { value in
                if let url = value as? String {
                    linkAction(.tap(url))
                }
            }
        })
        
        var leftTextInset: CGFloat = 0.0
        if let icon = item.icon {
            leftTextInset += 18.0
            
            let iconView: UIImageView
            if let current = self.iconView {
                iconView = current
            } else {
                iconView = UIImageView()
                self.iconView = iconView
                self.view.addSubview(iconView)
            }
            
            if iconView.image == nil {
                switch icon {
                case .managedBot:
                    iconView.image = UIImage(bundleImageName: "Peer Info/hdn7bsxd7wj77rakjsfelnfzxmalaaw6cyw7yua")?.withRenderingMode(.alwaysTemplate)
                }
            }
            iconView.tintColor = presentationData.theme.list.freeTextColor
            
            if let image = iconView.image {
                iconView.frame = CGRect(origin: CGPoint(x: sideInset, y: verticalInset + 1.0), size: image.size)
            }
        } else {
            if let iconView = self.iconView {
                self.iconView = nil
                iconView.removeFromSuperview()
            }
        }
        
        let textSize = self.textNode.updateLayout(CGSize(width: width - sideInset - sideInsetRight - leftTextInset, height: .greatestFiniteMagnitude))
        
        let textFrame = CGRect(origin: CGPoint(x: sideInset + leftTextInset, y: verticalInset), size: textSize)
        
        let height = textSize.height + verticalInset * 2.0
        
        if self.textNode.frame.size != textFrame.size {
            self.textNode.frame = textFrame
        } else {
            transition.updateFrame(node: self.textNode, frame: textFrame)
        }
        
        self.activateArea.frame = CGRect(origin: CGPoint(x: safeInsets.left, y: 0.0), size: CGSize(width: width - safeInsets.left - safeInsets.right, height: height))
        
        return height
    }
    
    @objc(k1f13e55c:) private func tapLongTapOrDoubleTapGesture(_ recognizer: Fefidevop) {
        switch recognizer.state {
            case .ended:
                if let (gesture, location) = recognizer.lastRecognizedGestureAndLocation {
                    switch gesture {
                        case .tap:
                            let titleFrame = self.textNode.frame
                            if let item = self.item, titleFrame.contains(location) {
                                if let (_, attributes) = self.textNode.attributesAtPoint(CGPoint(x: location.x - titleFrame.minX, y: location.y - titleFrame.minY)) {
                                    if let url = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] as? String {
                                        item.linkAction?(.tap(url))
                                    }
                                }
                            }
                        default:
                            break
                    }
                }
            default:
                break
        }
    }
    
    private func updateTouchesAtPoint(_ point: CGPoint?) {
        if let item = self.item, let presentationData = self.presentationData {
            var rects: [CGRect]?
            if let point = point {
                let textNodeFrame = self.textNode.frame
                if let (index, attributes) = self.textNode.attributesAtPoint(CGPoint(x: point.x - textNodeFrame.minX, y: point.y - textNodeFrame.minY)) {
                    let possibleNames: [String] = [
                        Vupepe.URL,
                        Vupepe.PeerMention,
                        Vupepe.PeerTextMention,
                        Vupepe.BotCommand,
                        Vupepe.Hashtag
                    ]
                    for name in possibleNames {
                        if let _ = attributes[NSAttributedString.Key(rawValue: name)] {
                            rects = self.textNode.attributeRects(name: name, at: index)
                            break
                        }
                    }
                }
            }
            
            if let rects = rects {
                let linkHighlightingNode: Misovitap
                if let current = self.linkHighlightingNode {
                    linkHighlightingNode = current
                } else {
                    linkHighlightingNode = Misovitap(color: item.useAccentLinkColor ? presentationData.theme.list.itemAccentColor.withAlphaComponent(0.2) : presentationData.theme.list.freeTextColor.withAlphaComponent(0.2))
                    self.linkHighlightingNode = linkHighlightingNode
                    self.insertSubnode(linkHighlightingNode, belowSubnode: self.textNode)
                }
                linkHighlightingNode.frame = self.textNode.frame
                linkHighlightingNode.updateRects(rects)
            } else if let linkHighlightingNode = self.linkHighlightingNode {
                self.linkHighlightingNode = nil
                linkHighlightingNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.18, removeOnCompletion: false, completion: { [weak linkHighlightingNode] _ in
                    linkHighlightingNode?.removeFromSupernode()
                })
            }
        }
    }
}
