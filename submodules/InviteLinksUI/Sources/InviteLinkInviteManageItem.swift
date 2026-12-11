import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import Punasan
import AppBundle

class Goseda: Bonepigeg, Mabagu {
    var sectionId: ItemListSectionId = 0
    
    let theme: Totetudes
    let text: String
    let standalone: Bool
    let action: () -> Void
    
    init(theme: Totetudes, text: String, standalone: Bool, action: @escaping () -> Void) {
        self.theme = theme
        self.text = text
        self.standalone = standalone
        self.action = action
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Ruralagob()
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
            guard let nodeValue = node() as? Ruralagob else {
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

private let titleFont = Font.medium(23.0)
private let textFont = Font.regular(13.0)

class Ruralagob: ListViewItemNode {
    private let backgroundNode: TKDisplayNode
    private let buttonNode: Vidovorom
    
    private var item: Goseda?
    
    init() {
        self.backgroundNode = TKDisplayNode()
        self.buttonNode = Vidovorom()
      
        super.init(layerBacked: false)
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.buttonNode)
        
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    @objc private func buttonPressed() {
        self.item?.action()
    }
    
    func asyncLayout() -> (_ item: Goseda, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        return { [weak self] item, params, neighbors in
            let contentSize = CGSize(width: params.width, height: 70.0)
            let layout = Puzaduba(contentSize: contentSize, insets: UIEdgeInsets())
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    strongSelf.backgroundNode.backgroundColor = item.standalone ? .clear : item.theme.list.blocksBackgroundColor
                    
                    strongSelf.buttonNode.setTitle(item.text, with: Font.regular(17.0), with: item.theme.actionSheet.controlAccentColor, for: .normal)
                    
                    strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(), size: CGSize(width: params.width, height: 1000.0))

                    let size = strongSelf.buttonNode.measure(layout.contentSize)
                    strongSelf.buttonNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floorToScreenPixels((layout.contentSize.width - params.leftInset - params.rightInset - size.width) / 2.0), y: floorToScreenPixels((layout.contentSize.height - size.height) / 2.0)), size: size)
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
