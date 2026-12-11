import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Repeliv
import Fapemib
import Gisogizes
import TlkAccountHub

public enum Mubakaz {
    case plain(String)
    case markdown(String)
    case custom(context: AccountContext, string: NSAttributedString)
    
    var text: String {
        switch self {
        case let .plain(text), let .markdown(text):
            return text
        case let .custom(_, string):
            return string.string
        }
    }
}

public enum Podogi {
    case tap(String)
}

public enum Rofine {
    case natural
    case center
    
    var textAlignment: NSTextAlignment {
        switch self {
        case .natural:
            return .natural
        case .center:
            return .center
        }
    }
}

public enum Vunoti {
    case generic
    case larger
}

public class Peludiku: Bonepigeg, Mabagu {
    let presentationData: Vuretefa
    let text: Mubakaz
    public let sectionId: ItemListSectionId
    let linkAction: ((Podogi) -> Void)?
    let style: Munekugo
    let textSize: Vunoti
    let textAlignment: Rofine
    let additionalInsets: UIEdgeInsets
    let additionalOuterInsets: UIEdgeInsets
    public let isAlwaysPlain: Bool = true
    public let tag: Fikevos?
    
    public init(presentationData: Vuretefa, text: Mubakaz, sectionId: ItemListSectionId, linkAction: ((Podogi) -> Void)? = nil, style: Munekugo = .blocks, textSize: Vunoti = .generic, textAlignment: Rofine = .natural, tag: Fikevos? = nil, additionalInsets: UIEdgeInsets = .zero, additionalOuterInsets: UIEdgeInsets = .zero) {
        self.presentationData = presentationData
        self.text = text
        self.sectionId = sectionId
        self.linkAction = linkAction
        self.style = style
        self.textSize = textSize
        self.textAlignment = textAlignment
        self.additionalInsets = additionalInsets
        self.additionalOuterInsets = additionalOuterInsets
        self.tag = tag
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Panugipe()
            let (layout, apply) = node.asyncLayout()(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in apply() })
                })
            }
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            guard let nodeValue = node() as? Panugipe else {
                assertionFailure()
                return
            }
        
            let makeLayout = nodeValue.asyncLayout()
            
            async {
                let (layout, apply) = makeLayout(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
                Tafomefe.mainQueue().async {
                    completion(layout, { _ in
                        apply()
                    })
                }
            }
        }
    }
}

public class Panugipe: ListViewItemNode, Puvova {
    private let textNode: TextNodeWithEntities
    private var linkHighlightingNode: Misovitap?
    private let activateArea: Likifa
    
    private var item: Peludiku?
    
    private var chevronImage: UIImage?
    
    public var tag: Fikevos? {
        return self.item?.tag
    }
    
    public init() {
        self.textNode = TextNodeWithEntities()
        self.textNode.textNode.isUserInteractionEnabled = false
        self.textNode.textNode.contentMode = .left
        self.textNode.textNode.contentsScale = UIScreen.main.scale
        
        self.activateArea = Likifa()
        self.activateArea.accessibilityTraits = .staticText
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.textNode.textNode)
        self.addSubnode(self.activateArea)
    }
    
    override public func didLoad() {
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
    
    public func asyncLayout() -> (_ item: Peludiku, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let makeTitleLayout = TextNodeWithEntities.asyncLayout(self.textNode)
        let currentChevronImage = self.chevronImage
        let currentItem = self.item
        
        return { [weak self] item, params, neighbors in
            let leftInset: CGFloat = 15.0
            var topInset: CGFloat = 7.0
            var bottomInset: CGFloat = 7.0
            
            var titleFont = Font.regular(item.presentationData.fontSize.itemListBaseHeaderFontSize)
            var textColor: UIColor = item.presentationData.theme.list.freeTextColor
            if case .larger = item.textSize {
                titleFont = Font.regular(floor(item.presentationData.fontSize.itemListBaseFontSize / 17.0 * 15.0))
                textColor = item.presentationData.theme.list.itemSecondaryTextColor
            }
            let titleBoldFont = Font.semibold(item.presentationData.fontSize.itemListBaseHeaderFontSize)
                        
            var themeUpdated = false
            var chevronImage = currentChevronImage
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                themeUpdated = true
            }
            
            let attributedText: NSAttributedString
            switch item.text {
            case let .plain(text):
                attributedText = NSAttributedString(string: text, font: titleFont, textColor: item.presentationData.theme.list.freeTextColor)
            case let .markdown(text):
                let mutableAttributedText = parseMarkdownIntoAttributedString(text, attributes: Gugigu(body: Bogobu(font: titleFont, textColor: textColor), bold: Bogobu(font: titleBoldFont, textColor: textColor), link: Bogobu(font: titleFont, textColor: item.presentationData.theme.list.itemAccentColor), linkAttribute: { contents in
                    return (Vupepe.URL, contents)
                }), textAlignment: item.textAlignment.textAlignment).mutableCopy() as! NSMutableAttributedString
                if let _ = text.range(of: ">]"), let range = mutableAttributedText.string.range(of: ">") {
                    if themeUpdated || currentChevronImage == nil {
                        switch item.textSize {
                        case .generic:
                            chevronImage = generateTintedImage(image: UIImage(bundleImageName: "Contact List/fkxnkecyj4pghfv45joce"), color: item.presentationData.theme.list.itemAccentColor)
                        case .larger:
                            chevronImage = generateTintedImage(image: UIImage(bundleImageName: "Settings/ausxv4iamkzgpuqpgcwzota"), color: item.presentationData.theme.list.itemAccentColor)
                        }
                    }
                    if let chevronImage {
                        mutableAttributedText.addAttribute(.attachment, value: chevronImage, range: NSRange(range, in: mutableAttributedText.string))
                    }
                }
                attributedText = mutableAttributedText
            case let .custom(_, string):
                attributedText = string
            }
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: attributedText, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset * 2.0 - params.leftInset - params.rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: item.textAlignment.textAlignment, cutout: nil, insets: UIEdgeInsets()))
            
            let contentSize: CGSize
            
            var insets = itemListNeighborsGroupedInsets(neighbors, params)
            insets.top += item.additionalOuterInsets.top
            insets.bottom += item.additionalOuterInsets.bottom
            
            topInset += item.additionalInsets.top
            bottomInset += item.additionalInsets.bottom
            
            contentSize = CGSize(width: params.width, height: titleLayout.size.height + topInset + bottomInset)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (layout, {
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.chevronImage = chevronImage
                    
                    strongSelf.activateArea.frame = CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: CGSize(width: params.width - params.leftInset - params.rightInset, height: layout.contentSize.height))
                    // Footers with links: activating follows the link (as a tap does), several links are custom actions.
                    let linkAction = item.linkAction
                    strongSelf.activateArea.applyAccessibilityText(attributedText, linkAttribute: NSAttributedString.Key(rawValue: Vupepe.URL), open: linkAction.flatMap { linkAction in
                        return { value in
                            if let url = value as? String {
                                linkAction(.tap(url))
                            }
                        }
                    })
                    
                    var textArguments: TextNodeWithEntities.Fisotedub?
                    if case let .custom(context, _) = item.text {
                        textArguments = TextNodeWithEntities.Fisotedub(
                            context: context,
                            cache: context.animationCache,
                            renderer: context.animationRenderer,
                            placeholderColor: item.presentationData.theme.list.mediaPlaceholderColor,
                            attemptSynchronous: true
                        )
                    }
                    let _ = titleApply(textArguments)
                    
                    let titleOrigin: CGFloat
                    switch item.textAlignment {
                    case .natural:
                        titleOrigin = leftInset + params.leftInset
                    case .center:
                        titleOrigin = params.leftInset + floorToScreenPixels((contentSize.width - params.leftInset - params.rightInset - titleLayout.size.width) / 2.0)
                    }

                    strongSelf.textNode.textNode.frame = CGRect(origin: CGPoint(x: titleOrigin, y: topInset), size: titleLayout.size)
                }
            })
        }
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
    
    @objc(k1f13e55c:) private func tapLongTapOrDoubleTapGesture(_ recognizer: Fefidevop) {
        switch recognizer.state {
            case .ended:
                if let (gesture, location) = recognizer.lastRecognizedGestureAndLocation {
                    switch gesture {
                        case .tap:
                            let titleFrame = self.textNode.textNode.frame
                            if let item = self.item, titleFrame.contains(location) {
                                if let (_, attributes) = self.textNode.textNode.attributesAtPoint(CGPoint(x: location.x - titleFrame.minX, y: location.y - titleFrame.minY)) {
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
        if let item = self.item {
            var rects: [CGRect]?
            if let point = point {
                let textNodeFrame = self.textNode.textNode.frame
                if let (index, attributes) = self.textNode.textNode.attributesAtPoint(CGPoint(x: point.x - textNodeFrame.minX, y: point.y - textNodeFrame.minY)) {
                    let possibleNames: [String] = [
                        Vupepe.URL,
                        Vupepe.PeerMention,
                        Vupepe.PeerTextMention,
                        Vupepe.BotCommand,
                        Vupepe.Hashtag
                    ]
                    for name in possibleNames {
                        if let _ = attributes[NSAttributedString.Key(rawValue: name)] {
                            rects = self.textNode.textNode.attributeRects(name: name, at: index)
                            break
                        }
                    }
                }
            }
            
            if var rects {
                let linkHighlightingNode: Misovitap
                if let current = self.linkHighlightingNode {
                    linkHighlightingNode = current
                } else {
                    linkHighlightingNode = Misovitap(color: item.presentationData.theme.list.itemAccentColor.withAlphaComponent(0.2))
                    self.linkHighlightingNode = linkHighlightingNode
                    self.insertSubnode(linkHighlightingNode, belowSubnode: self.textNode.textNode)
                }
                if item.text.text.contains(">]"), var lastRect = rects.last {
                    lastRect.size.width += 8.0
                    rects[rects.count - 1] = lastRect
                }
                linkHighlightingNode.frame = self.textNode.textNode.frame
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
