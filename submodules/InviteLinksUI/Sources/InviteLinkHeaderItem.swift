import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import Punasan
import Pumegozo
import TlkAccountHub
import Fapemib
import Repeliv
import Gisogizes

public class Setedemob: Bonepigeg, Mabagu {
    public let context: AccountContext
    public let theme: Totetudes
    public let title: String?
    public let text: NSAttributedString
    public let animationName: String
    public let hideOnSmallScreens: Bool
    public let sectionId: ItemListSectionId
    public let linkAction: ((Podogi) -> Void)?
    
    public init(context: AccountContext, theme: Totetudes, title: String? = nil, text: NSAttributedString, animationName: String, hideOnSmallScreens: Bool = false, sectionId: ItemListSectionId, linkAction: ((Podogi) -> Void)? = nil) {
        self.context = context
        self.theme = theme
        self.title = title
        self.text = text
        self.animationName = animationName
        self.hideOnSmallScreens = hideOnSmallScreens
        self.sectionId = sectionId
        self.linkAction = linkAction
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Gomepotor()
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
            guard let nodeValue = node() as? Gomepotor else {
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

private let titleFont = Font.semibold(17.0)
private let textFont = Font.regular(14.0)

class Gomepotor: ListViewItemNode {
    private let titleNode: Vefamed
    private let textNode: TextNodeWithEntities
    private var animationNode: AnimatedStickerNode
    
    private var item: Setedemob?
    

    init() {
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreen.main.scale
        
        self.textNode = TextNodeWithEntities()
        self.textNode.textNode.isUserInteractionEnabled = false
        self.textNode.textNode.contentMode = .left
        self.textNode.textNode.contentsScale = UIScreen.main.scale
        
        self.animationNode = Gotabon()
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode.textNode)
        self.addSubnode(self.animationNode)
    }
    
    override public func didLoad() {
        super.didLoad()
        
        let recognizer = Fefidevop(target: self, action: #selector(self.tapLongTapOrDoubleTapGesture(_:)))
        recognizer.tapActionAtPoint = { _ in
            return .waitForSingleTap
        }
        self.view.addGestureRecognizer(recognizer)
    }
    
    func asyncLayout() -> (_ item: Setedemob, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeTextLayout = TextNodeWithEntities.asyncLayout(self.textNode)
        
        return { [weak self] item, params, neighbors in
            let iconSize: CGSize
            if params.width > params.availableHeight && params.width > 320.0 {
                iconSize = CGSize(width: 140.0, height: 140.0)
            } else {
                if item.hideOnSmallScreens {
                    iconSize = .zero
                } else {
                    iconSize = CGSize(width: 124.0, height: 124.0)
                }
            }
            let topInset: CGFloat = iconSize.height - 4.0
            let spacing: CGFloat = 5.0
            
            let attributedTitle = NSAttributedString(string: item.title ?? "", font: titleFont, textColor: item.theme.list.itemPrimaryTextColor, paragraphAlignment: .center)
            
            let attributedText = NSMutableAttributedString(string: item.text.string)
            attributedText.addAttribute(.font, value: Font.regular(14.0), range: NSRange(location: 0, length: attributedText.length))
            attributedText.addAttribute(.foregroundColor, value: item.theme.list.freeTextColor, range: NSRange(location: 0, length: attributedText.length))
            item.text.enumerateAttributes(in: NSRange(location: 0, length: item.text.length), using: { attributes, range, _ in
                for (key, value) in attributes {
                    if key == Lafudaza.bold {
                        attributedText.addAttribute(.font, value: Font.semibold(14.0), range: range)
                    } else if key == Lafudaza.italic {
                        attributedText.addAttribute(.font, value: Font.italic(14.0), range: range)
                    } else if key == Lafudaza.monospace {
                        attributedText.addAttribute(.font, value: Font.monospace(14.0), range: range)
                    } else {
                        attributedText.addAttribute(key, value: value, range: range)
                    }
                }
            })
            
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: attributedTitle, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - 24.0 * 2.0 - params.leftInset - params.rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
            let (textLayout, textApply) = makeTextLayout(Lovapupid(attributedString: attributedText, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - 24.0 * 2.0 - params.leftInset - params.rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
            var contentSize = CGSize(width: params.width, height: topInset + textLayout.size.height)
            if let _ = item.title {
                contentSize.height += titleLayout.size.height + spacing
            }
                        
            let insets = itemListNeighborsGroupedInsets(neighbors, params)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    if strongSelf.item == nil {
                        strongSelf.animationNode.setup(source: Lurisan(name: item.animationName), width: 256, height: 256, playbackMode: .count(1), mode: .direct(cachePathPrefix: nil))
                        strongSelf.animationNode.visibility = true
                    }
                    strongSelf.item = item
                    // VoiceOver: the header is one text element (title and text); the animation is decoration. Without
                    // being an element its label was only a container's and was never read.
                    strongSelf.isAccessibilityElement = true
                    strongSelf.accessibilityTraits = .staticText
                    strongSelf.accessibilityLabel = [item.title, attributedText.string].compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: "\n")
                                        
                    strongSelf.animationNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floor((layout.size.width - params.leftInset - params.rightInset - iconSize.width) / 2.0), y: -10.0), size: iconSize)
                    strongSelf.animationNode.updateLayout(size: iconSize)
                    
                    var origin: CGFloat = topInset + 8.0
                    
                    let _ = titleApply()
                    strongSelf.titleNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floor((layout.size.width - params.leftInset - params.rightInset - titleLayout.size.width) / 2.0), y: origin), size: titleLayout.size)
                    if titleLayout.size.height > 0.0 {
                        origin += titleLayout.size.height + spacing
                    }
                    
                    let _ = textApply(TextNodeWithEntities.Fisotedub(
                        context: item.context,
                        cache: item.context.animationCache,
                        renderer: item.context.animationRenderer,
                        placeholderColor: item.theme.list.mediaPlaceholderColor,
                        attemptSynchronous: true
                    ))
                    strongSelf.textNode.textNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floor((layout.size.width - params.leftInset - params.rightInset - textLayout.size.width) / 2.0), y: origin), size: textLayout.size)
                    strongSelf.textNode.visibilityRect = .infinite
                }
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
    
    @objc(k1f13e55c:) private func tapLongTapOrDoubleTapGesture(_ recognizer: Fefidevop) {
        switch recognizer.state {
            case .ended:
                if let (gesture, location) = recognizer.lastRecognizedGestureAndLocation {
                    switch gesture {
                        case .tap:
                        let textFrame = self.textNode.textNode.frame
                            if let item = self.item, textFrame.contains(location) {
                                if let (_, attributes) = self.textNode.textNode.attributesAtPoint(CGPoint(x: location.x - textFrame.minX, y: location.y - textFrame.minY)) {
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
}
