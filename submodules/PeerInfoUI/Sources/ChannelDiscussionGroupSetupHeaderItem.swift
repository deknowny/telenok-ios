import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import Repeliv
import AppBundle
import Fapemib

class Davekomi: Bonepigeg, Mabagu {
    let theme: Totetudes
    let strings: PresentationStrings
    let title: String?
    let isGroup: Bool
    let label: String
    let sectionId: ItemListSectionId
    
    let isAlwaysPlain: Bool = true
    
    init(theme: Totetudes, strings: PresentationStrings, title: String?, isGroup: Bool, label: String, sectionId: ItemListSectionId) {
        self.theme = theme
        self.strings = strings
        self.title = title
        self.isGroup = isGroup
        self.label = label
        self.sectionId = sectionId
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Pezeme()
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
            guard let nodeValue = node() as? Pezeme else {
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

private let iconFont = Font.medium(12.0)
private let titleFont = Font.regular(14.0)
private let titleBoldFont = Font.semibold(14.0)

class Pezeme: ListViewItemNode {
    private let imageNode: TKImageNode
    private let titleNode: Vefamed
    private let labelNode: Vefamed
    
    private var item: Davekomi?
    
    init() {
        self.imageNode = TKImageNode()
        
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreen.main.scale
        
        self.labelNode = Vefamed()
        self.labelNode.isUserInteractionEnabled = false
        self.labelNode.contentMode = .left
        self.labelNode.contentsScale = UIScreen.main.scale
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.imageNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.labelNode)
    }
    
    func asyncLayout() -> (_ item: Davekomi, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeLabelLayout = Vefamed.asyncLayout(self.labelNode)
        
        let currentItem = self.item
        let currentIconImage = self.imageNode.image
        
        return { [weak self] item, params, neighbors in
            let topInset: CGFloat = 30.0
            let bottomInset: CGFloat = 0.0
            let iconSpacing: CGFloat = 21.0
            
            let iconImage: UIImage?
            if item.theme !== currentItem?.theme {
                switch item.theme.name {
                    case let .builtin(name):
                        switch name {
                            case .day, .dayClassic:
                                iconImage = UIImage(bundleImageName: "Chat/Info/cuuxdzrumozuzrbeccuzavq")?.precomposed()
                            case .nightAccent:
                                iconImage = UIImage(bundleImageName: "Chat/Info/j5owwhleaogkwvyxwij6ij5jdjo7xvznwyyq")?.precomposed()
                            case .night:
                                iconImage = UIImage(bundleImageName: "Chat/Info/f22q2cdhxmhga7ldynz7xno274")?.precomposed()
                        }
                    case .custom:
                        iconImage = UIImage(bundleImageName: "Chat/Info/cuuxdzrumozuzrbeccuzavq")?.precomposed()
                }
            } else {
                iconImage = currentIconImage
            }
            
            let body = Bogobu(font: titleFont, textColor: item.theme.list.sectionHeaderTextColor)
            let bold = Bogobu(font: titleBoldFont, textColor: item.theme.list.sectionHeaderTextColor)
            let string: NSAttributedString
            if let title = item.title {
                string = addAttributesToStringWithRanges(item.isGroup ? item.strings.Channel_CommentsGroup_HeaderGroupSet(title)._tuple : item.strings.Channel_CommentsGroup_HeaderSet(title)._tuple, body: body, argumentAttributes: [0: bold])
            } else {
                string = NSAttributedString(string: item.strings.Channel_CommentsGroup_Header, font: titleFont, textColor: item.theme.list.sectionHeaderTextColor)
            }
            
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: string, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: params.width - params.leftInset - params.rightInset - 20.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
            let (labelLayout, labelApply) = makeLabelLayout(Lovapupid(attributedString: NSAttributedString(string: item.label, font: iconFont, textColor: item.theme.list.itemAccentColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - params.leftInset - params.rightInset - 20.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
            let contentSize: CGSize
            var insets = UIEdgeInsets()
            insets.top = topInset
            insets.bottom = bottomInset
            
            contentSize = CGSize(width: params.width, height: (iconImage?.size.height ?? 0.0) + iconSpacing + titleLayout.size.height)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    let _ = titleApply()
                    let _ = labelApply()
                    
                    strongSelf.imageNode.image = iconImage
                    
                    let iconSize = iconImage?.size ?? CGSize()
                    let iconFrame = CGRect(origin: CGPoint(x: params.leftInset + floor((params.width - params.leftInset - params.rightInset - iconSize.width) / 2.0), y: 0.0), size: iconSize)
                    strongSelf.imageNode.frame = iconFrame
                    
                    strongSelf.labelNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floor((params.width - params.leftInset - params.rightInset - labelLayout.size.width) / 2.0), y: iconFrame.minY + 63.0), size: labelLayout.size)
                    
                    strongSelf.titleNode.frame = CGRect(origin: CGPoint(x: params.leftInset + floor((params.width - params.leftInset - params.rightInset - titleLayout.size.width) / 2.0), y: iconFrame.maxY + iconSpacing), size: titleLayout.size)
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
