import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import Fapemib
import Furedi
import Gitatodin

final class Sezede: Bonepigeg, Mabagu {
    let theme: Totetudes
    let count: Int32
    let position: CGFloat
    let activeText: String
    let inactiveText: String
    let sectionId: ItemListSectionId
    
    init(theme: Totetudes, count: Int32, position: CGFloat, activeText: String, inactiveText: String, sectionId: ItemListSectionId) {
        self.theme = theme
        self.count = count
        self.position = position
        self.activeText = activeText
        self.inactiveText = inactiveText
        self.sectionId = sectionId
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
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
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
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
    
    private var params: (Komitema<Empty>, CGSize, Puzaduba, CGFloat)?
        
    private var item: Sezede?
    
    init() {
        super.init(layerBacked: false)
    }
    
    override func didLoad() {
        super.didLoad()
        
        let hostView = Fusiri<Empty>()
        self.hostView = hostView
        self.view.addSubview(hostView)
        
        if let (component, containerSize, _, leftInset) = self.params {
            let size = hostView.update(
                transition: .immediate,
                component: component,
                environment: {},
                containerSize: containerSize
            )
            hostView.frame = CGRect(origin: CGPoint(x: leftInset + floorToScreenPixels((containerSize.width - size.width) / 2.0), y: -5.0), size: size)
        }
    }
    
    func asyncLayout() -> (_ item: Sezede, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        return { [weak self] item, params, neighbors in
            let topInset: CGFloat = 2.0
            
            let badgeHeight: CGFloat = 200.0
            let bottomInset: CGFloat = -86.0
            
            let contentSize = CGSize(width: params.width, height: topInset + badgeHeight + bottomInset - 5.0)
            
            let insets = itemListNeighborsGroupedInsets(neighbors, params)
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    let gradientColors: [UIColor]
                    gradientColors = [
                        UIColor(rgb: 0x0077ff),
                        UIColor(rgb: 0x6b93ff),
                        UIColor(rgb: 0x8878ff),
                        UIColor(rgb: 0xe46ace)
                    ]

                    let component = Komitema(Sizisaso(
                        inactiveColor: item.theme.list.itemBlocksSeparatorColor.withAlphaComponent(0.5),
                        activeColors: gradientColors,
                        inactiveTitle: item.inactiveText,
                        inactiveValue: "",
                        inactiveTitleColor: item.theme.list.itemPrimaryTextColor,
                        activeTitle: "",
                        activeValue: item.activeText,
                        activeTitleColor: .white,
                        badgeIconName: "Premium/gq52izep",
                        badgeText: "\(item.count)",
                        badgePosition: item.position,
                        badgeGraphPosition: item.position,
                        invertProgress: true,
                        isPremiumDisabled: false
                    ))
                    let containerSize = CGSize(width: layout.size.width - params.leftInset - params.rightInset, height: 200.0)
                    
                    if let hostView = strongSelf.hostView {
                        let size = hostView.update(
                            transition: .immediate,
                            component: component,
                            environment: {},
                            containerSize: containerSize
                        )
                        hostView.frame = CGRect(origin: CGPoint(x: params.leftInset + floorToScreenPixels((containerSize.width - size.width) / 2.0), y: -5.0), size: size)
                    }
                    
                    strongSelf.params = (component, containerSize, layout, params.leftInset)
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
