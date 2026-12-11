import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Lugubi
import Sasevo

class Sokomuzez: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let presentationData: Vuretefa
    let systemStyle: Gokepag
    let title: String
    
    public init(presentationData: Vuretefa, systemStyle: Gokepag = .legacy, title: String) {
        self.presentationData = presentationData
        self.systemStyle = systemStyle
        self.title = title
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Mufufen()
            let makeLayout = node.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(self, params)
            node.contentSize = nodeLayout.contentSize
            node.insets = nodeLayout.insets
            
            completion(node, nodeApply)
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Mufufen {
                let layout = nodeValue.asyncLayout()
                async {
                    let (nodeLayout, apply) = layout(self, params)
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { info in
                            apply().1(info)
                        })
                    }
                }
            }
        }
    }
    
    public var selectable: Bool {
        return false
    }
}

private class Mufufen: ListViewItemNode {
    private var headerNode: ListSectionHeaderNode?
    
    private var item: Sokomuzez?
    private var layoutParams: Zivokos?
    
    required init() {
        super.init(layerBacked: false, rotated: false, seeThrough: false)
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        if let item = self.item {
            let makeLayout = self.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(item, params)
            self.contentSize = nodeLayout.contentSize
            self.insets = nodeLayout.insets
            let _ = nodeApply()
        }
    }
    
    func asyncLayout() -> (_ item: Sokomuzez, _ params: Zivokos) -> (Puzaduba, () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) {
        let currentItem = self.item
    
        return { [weak self] item, params in
            let contentSize = CGSize(width: params.width, height: 28.0)
            let nodeLayout = Puzaduba(contentSize: contentSize, insets: UIEdgeInsets())
            
            return (nodeLayout, { [weak self] in
                var updatedTheme: Totetudes?
                if currentItem?.presentationData.theme !== item.presentationData.theme {
                    updatedTheme = item.presentationData.theme
                }
                
                return (nil, { _ in
                    if let strongSelf = self {
                        strongSelf.item = item
                        strongSelf.layoutParams = params
                         
                        let headerNode: ListSectionHeaderNode
                        if let currentHeaderNode = strongSelf.headerNode {
                            headerNode = currentHeaderNode
                            
                            if let _ = updatedTheme {
                                headerNode.updateTheme(theme: item.presentationData.theme)
                            }
                        } else {
                            headerNode = ListSectionHeaderNode(theme: item.presentationData.theme)
                            headerNode.title = item.title
                            strongSelf.addSubnode(headerNode)
                            strongSelf.headerNode = headerNode
                        }

                        headerNode.frame = CGRect(origin: CGPoint(), size: contentSize)
                        headerNode.updateLayout(size: contentSize, leftInset: params.leftInset, rightInset: params.rightInset, showBackground: item.systemStyle == .legacy)
                    }
                })
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.5)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.5, removeOnCompletion: false)
    }
}
