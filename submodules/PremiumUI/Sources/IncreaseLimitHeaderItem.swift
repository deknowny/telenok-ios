import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import Fapemib
import Gitatodin

public class Rakasigo: Bonepigeg, Mabagu {
    public enum Vutodusu {
        case group
        case link
    }
    
    let theme: Totetudes
    let strings: PresentationStrings
    let icon: Vutodusu
    let count: Int32
    let limit: Int32
    let premiumCount: Int32
    let text: String
    let isPremiumDisabled: Bool
    public let sectionId: ItemListSectionId
    
    public init(theme: Totetudes, strings: PresentationStrings, icon: Vutodusu, count: Int32, limit: Int32, premiumCount: Int32, text: String, isPremiumDisabled: Bool, sectionId: ItemListSectionId) {
        self.theme = theme
        self.strings = strings
        self.icon = icon
        self.count = count
        self.limit = limit
        self.premiumCount = premiumCount
        self.text = text
        self.isPremiumDisabled = isPremiumDisabled
        self.sectionId = sectionId
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Zedubekev()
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
            guard let nodeValue = node() as? Zedubekev else {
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
private let textFont = Font.regular(15.0)
private let boldTextFont = Font.semibold(15.0)

class Zedubekev: ListViewItemNode {
    private var hostView: Fusiri<Empty>?
    
    private var params: (Komitema<Empty>, CGSize, Puzaduba, CGSize, CGFloat, CGFloat)?
    
    private let titleNode: Vefamed
    private let textNode: Vefamed
    
    private var item: Rakasigo?
    
    init() {
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreen.main.scale
        
        self.textNode = Vefamed()
        self.textNode.isUserInteractionEnabled = false
        self.textNode.contentMode = .left
        self.textNode.contentsScale = UIScreen.main.scale
                                
        super.init(layerBacked: false)
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.textNode)
    }
    
    override func didLoad() {
        super.didLoad()
        
        let hostView = Fusiri<Empty>()
        self.hostView = hostView
        self.view.addSubview(hostView)
        
        if let (component, containerSize, layout, textSize, leftInset, rightInset) = self.params {
            var size = hostView.update(
                transition: .immediate,
                component: component,
                environment: {},
                containerSize: containerSize
            )
            hostView.frame = CGRect(origin: CGPoint(x: leftInset + floorToScreenPixels((layout.size.width - leftInset - rightInset - size.width) / 2.0), y: -30.0), size: size)
            
            if let item = self.item, item.isPremiumDisabled {
                size.height -= 54.0
            }
            
            let textSpacing: CGFloat = -6.0
            self.textNode.frame = CGRect(origin: CGPoint(x: leftInset + floorToScreenPixels((layout.size.width - leftInset - rightInset - textSize.width) / 2.0), y: size.height + textSpacing), size: textSize)
        }
    }
    
    func asyncLayout() -> (_ item: Rakasigo, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let makeTextLayout = Vefamed.asyncLayout(self.textNode)
        
        return { [weak self] item, params, neighbors in
            let topInset: CGFloat = 2.0
            
            let badgeHeight: CGFloat = 200.0
            let textSpacing: CGFloat = -6.0
            let bottomInset: CGFloat = -86.0
            
            let textColor = item.theme.list.freeTextColor
            let attributedText = parseMarkdownIntoAttributedString(item.text, attributes: Gugigu(body: Bogobu(font: textFont, textColor: textColor), bold: Bogobu(font: boldTextFont, textColor: textColor), link: Bogobu(font: titleFont, textColor: textColor), linkAttribute: { _ in
                return nil
            }))
            
            let (textLayout, textApply) = makeTextLayout(Lovapupid(attributedString: attributedText, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - params.leftInset - params.rightInset - 20.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, lineSpacing: 0.1, cutout: nil, insets: UIEdgeInsets()))
            
            var contentSize = CGSize(width: params.width, height: topInset + badgeHeight + textSpacing + textLayout.size.height + bottomInset)
            if item.isPremiumDisabled {
                contentSize.height -= 54.0
            }
            
            let insets = itemListNeighborsGroupedInsets(neighbors, params)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.accessibilityLabel = attributedText.string
                    
                    let badgeIconName: String
                    switch item.icon {
                    case .group:
                        badgeIconName = "Premium/getkiyul"
                    case .link:
                        badgeIconName = "Premium/lqzxpya"
                    }
                    
                    let gradientColors: [UIColor]
                    if item.isPremiumDisabled {
                        gradientColors = [
                            UIColor(rgb: 0x007afe),
                            UIColor(rgb: 0x5494ff)
                        ]
                    } else {
                        gradientColors = [
                            UIColor(rgb: 0x0077ff),
                            UIColor(rgb: 0x6b93ff),
                            UIColor(rgb: 0x8878ff),
                            UIColor(rgb: 0xe46ace)
                        ]
                    }
                    
                    let component = Komitema(Sizisaso(
                        inactiveColor: item.theme.list.itemBlocksSeparatorColor.withAlphaComponent(0.5),
                        activeColors: gradientColors,
                        inactiveTitle: item.strings.Premium_Free,
                        inactiveValue: item.count > item.limit ? "\(item.limit)" : "",
                        inactiveTitleColor: item.theme.list.itemPrimaryTextColor,
                        activeTitle: item.strings.Premium_Premium,
                        activeValue: item.count >= item.premiumCount ? "" : "\(item.premiumCount)",
                        activeTitleColor: .white,
                        badgeIconName: badgeIconName,
                        badgeText: "\(item.count)",
                        badgePosition: CGFloat(item.count) / CGFloat(item.premiumCount),
                        badgeGraphPosition: CGFloat(item.limit) / CGFloat(item.premiumCount),
                        isPremiumDisabled: item.isPremiumDisabled
                    ))
                    let containerSize = CGSize(width: layout.size.width - params.leftInset - params.rightInset, height: 200.0)
                    
                    let _ = textApply()
                    
                    if let hostView = strongSelf.hostView {
                        var size = hostView.update(
                            transition: .immediate,
                            component: component,
                            environment: {},
                            containerSize: containerSize
                        )
                        if item.isPremiumDisabled {
                            size.height -= 54.0
                        }
                        hostView.frame = CGRect(origin: CGPoint(x: params.leftInset + floorToScreenPixels((layout.size.width - params.leftInset - params.rightInset - size.width) / 2.0), y: -30.0), size: size)
                        strongSelf.textNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floorToScreenPixels((layout.size.width - params.leftInset - params.rightInset - textLayout.size.width) / 2.0), y: size.height + textSpacing), size: textLayout.size)
                    }
                    
                    strongSelf.params = (component, containerSize, layout, textLayout.size, params.leftInset, params.rightInset)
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
}
