import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Sasevo
import AppBundle

enum Fadolefu: Equatable {
    case foursquare
    case google
}

class Posadoduf: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let presentationData: Vuretefa
    let attribution: Fadolefu
    
    public init(presentationData: Vuretefa, attribution: Fadolefu) {
        self.presentationData = presentationData
        self.attribution = attribution
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Vetumi()
            let makeLayout = node.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(self, params)
            node.contentSize = nodeLayout.contentSize
            node.insets = nodeLayout.insets
            
            completion(node, nodeApply)
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Vetumi {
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

private class Vetumi: ListViewItemNode {
    private var imageNode: TKImageNode
    
    private var item: Posadoduf?
    private var layoutParams: Zivokos?
    
    required init() {
        self.imageNode = TKImageNode()
        self.imageNode.displaysAsynchronously = false
        self.imageNode.displayWithoutProcessing = true
        
        super.init(layerBacked: false, rotated: false, seeThrough: false)
        
        self.addSubnode(self.imageNode)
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
    
    func asyncLayout() -> (_ item: Posadoduf, _ params: Zivokos) -> (Puzaduba, () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) {
        let currentItem = self.item
    
        return { [weak self] item, params in
            let contentSize = CGSize(width: params.width, height: 55.0)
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
                        
                        if let _ = updatedTheme {
                            switch item.attribution {
                                case .foursquare:
                                    strongSelf.imageNode.image = generateTintedImage(image: UIImage(bundleImageName: "Location/kkyv6bltso37ct224jy74f3zlmuhnzy7km"), color: item.presentationData.theme.list.itemSecondaryTextColor)
                                case .google:
                                    if item.presentationData.theme.overallDarkAppearance {
                                        strongSelf.imageNode.image = generateTintedImage(image: UIImage(bundleImageName: "Location/vfayctvlt3cvnnpd2f5qagnye5vq"), color: item.presentationData.theme.list.itemSecondaryTextColor)
                                    } else {
                                        strongSelf.imageNode.image = UIImage(bundleImageName: "Location/vfayctvlt3cvnnpd2f5qagnye5vq")
                                    }
                            }
                        }
                        
                        if let image = strongSelf.imageNode.image {
                            strongSelf.imageNode.frame = CGRect(x: floor((params.width - image.size.width) / 2.0), y: floor((contentSize.height - image.size.height) / 2.0), width: image.size.width, height: image.size.height)
                        }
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
