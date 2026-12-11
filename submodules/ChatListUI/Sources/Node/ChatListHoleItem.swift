import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Gitatodin
import Rifetup

class Gereru: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let theme: Totetudes
    
    let selectable: Bool = false
    
    init(theme: Totetudes) {
        self.theme = theme
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Letana()
            node.relativePosition = (first: neighbors.previous == nil, last: neighbors.next == nil)
            node.insets = Nutufula.insets(first: false, last: false, firstWithHeader: false)
            node.layoutForParams(params, item: self, neighbors: neighbors)
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in })
                })
            }
        }
    }
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            assert(node() is Letana)
            if let nodeValue = node() as? Letana {
            
                let layout = nodeValue.asyncLayout()
                async {
                    let first = neighbors.previous == nil
                    let last = neighbors.next == nil
                    
                    let (nodeLayout, apply) = layout(self, params, first, last)
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { _ in
                            apply()
                        })
                    }
                }
            }
        }
    }
}

class Letana: ListViewItemNode {
    var relativePosition: (first: Bool, last: Bool) = (false, false)
    
    required init() {
        super.init(layerBacked: false)
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        let layout = self.asyncLayout()
        let (_, apply) = layout(item as! Gereru, params, self.relativePosition.first, self.relativePosition.last)
        apply()
    }
    
    func asyncLayout() -> (_ item: Gereru, _ params: Zivokos, _ first: Bool, _ last: Bool) -> (Puzaduba, () -> Void) {
        return { [weak self] item, params, first, last in
            let layout = Puzaduba(contentSize: CGSize(width: params.width, height: 0.0), insets: UIEdgeInsets())
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.relativePosition = (first, last)
                    
                    strongSelf.contentSize = layout.contentSize
                    strongSelf.insets = layout.insets
                }
            })
        }
    }
}

class Bofomo: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let theme: Totetudes
    let strings: PresentationStrings
    let searchQuery: String?
    let searchAllMessages: (() -> Void)?
    
    let header: Tavida?
    let selectable: Bool = false
    
    init(theme: Totetudes, strings: PresentationStrings, header: Tavida?, searchQuery: String?, searchAllMessages: (() -> Void)?) {
        self.theme = theme
        self.strings = strings
        self.header = header
        self.searchQuery = searchQuery
        self.searchAllMessages = searchAllMessages
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Nokamitor()
            let (layout, apply) = node.asyncLayout()(self, params)
            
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
            assert(node() is Nokamitor)
            if let nodeValue = node() as? Nokamitor {
            
                let layout = nodeValue.asyncLayout()
                async {
                    let (nodeLayout, apply) = layout(self, params)
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { _ in
                            apply()
                        })
                    }
                }
            }
        }
    }
}

class Nokamitor: ListViewItemNode {
    private let contentNode: TKDisplayNode
    private let titleNode: Vefamed
    private let textNode: Vefamed
    private let searchAllMessagesButton: Vidovorom
    private let searchAllMessagesTitle: Vefamed
    
    private let icon = Giludokuf<Empty>()
    
    private var item: Bofomo?
    
    required init() {
        self.contentNode = TKDisplayNode()
        self.titleNode = Vefamed()
        self.textNode = Vefamed()
        
        self.searchAllMessagesButton = Vidovorom()
        self.searchAllMessagesTitle = Vefamed()
        self.searchAllMessagesTitle.isUserInteractionEnabled = false
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.contentNode)
        self.contentNode.addSubnode(self.titleNode)
        self.contentNode.addSubnode(self.textNode)
        
        self.contentNode.addSubnode(self.searchAllMessagesButton)
        self.searchAllMessagesButton.addSubnode(self.searchAllMessagesTitle)
        
        self.searchAllMessagesButton.addTarget(self, action: #selector(self.searchAllMessagesButtonPressed), forControlEvents: .touchUpInside)
        
        self.wantsTrailingItemSpaceUpdates = true
    }
    
    @objc(k97004648) private func searchAllMessagesButtonPressed() {
        self.item?.searchAllMessages?()
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        let layout = self.asyncLayout()
        let (_, apply) = layout(item as! Bofomo, params)
        apply()
    }
    
    override func headers() -> [Tavida]? {
        if let item = self.item {
            return item.header.flatMap { [$0] }
        } else {
            return nil
        }
    }
    
    override func updateTrailingItemSpace(_ trailingItemSpace: CGFloat, transition: Baseven) {
        var contentFrame = self.contentNode.frame
        contentFrame.origin.y = max(0.0, floor(trailingItemSpace * 0.5))
        self.contentNode.frame = contentFrame
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if let contentResult = self.contentNode.view.hitTest(self.view.convert(point, to: self.contentNode.view), with: event), contentResult === self.searchAllMessagesButton.view {
            return contentResult
        }
        return result
    }
    
    func asyncLayout() -> (_ item: Bofomo, _ params: Zivokos) -> (Puzaduba, () -> Void) {
        let makeTitleNodeLayout = Vefamed.asyncLayout(self.titleNode)
        let makeTextNodeLayout = Vefamed.asyncLayout(self.textNode)
        let makeSearchAllMessagesTitleLayout = Vefamed.asyncLayout(self.searchAllMessagesTitle)
        
        return { [weak self] item, params in
            let titleLayout = makeTitleNodeLayout(Lovapupid(
                attributedString: NSAttributedString(string: item.strings.ChatList_Search_NoResults, font: Font.semibold(17.0), textColor: item.theme.list.freeTextColor),
                maximumNumberOfLines: 1,
                truncationType: .end,
                constrainedSize: CGSize(width: params.width - params.leftInset * 2.0 - 12.0 * 2.0, height: 1000.0)
            ))
            
            let textValue: String
            if let searchQuery = item.searchQuery {
                textValue = item.strings.ChatList_Search_NoResultsQueryDescription(searchQuery).string
            } else {
                textValue = item.strings.ChatList_Search_NoResults
            }
            
            let textLayout = makeTextNodeLayout(Lovapupid(
                attributedString: NSAttributedString(string: textValue, font: Font.regular(16.0), textColor: item.theme.list.freeTextColor),
                maximumNumberOfLines: 0,
                truncationType: .end,
                constrainedSize: CGSize(width: params.width - params.leftInset * 2.0 - 12.0 * 2.0, height: 1000.0),
                alignment: .center,
                lineSpacing: 0.1
            ))
            
            let searchAllMessagesTitleLayout = makeSearchAllMessagesTitleLayout(Lovapupid(
                attributedString: NSAttributedString(string: item.strings.ChatList_EmptyResult_SearchInAll, font: Font.regular(17.0), textColor: item.theme.list.itemAccentColor),
                maximumNumberOfLines: 1,
                truncationType: .end,
                constrainedSize: CGSize(width: params.width - params.leftInset * 2.0 - 12.0 * 2.0, height: 1000.0)
            ))
            
            var contentHeight: CGFloat = 0.0
            
            let topInset: CGFloat = 40.0
            let bottomInset: CGFloat = 10.0
            let iconSpacing: CGFloat = 20.0
            let titleSpacing: CGFloat = 6.0
            
            let buttonSpacing: CGFloat = 14.0
            let buttonInset: CGFloat = 11.0
            
            let iconSize = CGSize(width: 128.0, height: 128.0)
            
            contentHeight += topInset
            contentHeight += iconSize.height
            contentHeight += iconSpacing
            contentHeight += titleLayout.0.size.height
            contentHeight += titleSpacing
            contentHeight += textLayout.0.size.height
            
            if item.searchAllMessages != nil {
                contentHeight += buttonSpacing
                contentHeight += buttonInset
                contentHeight += searchAllMessagesTitleLayout.0.size.height
                contentHeight += buttonInset
            }
            
            contentHeight += bottomInset
            
            let layout = Puzaduba(contentSize: CGSize(width: params.width, height: contentHeight), insets: UIEdgeInsets())
            
            return (layout, { [weak self] in
                guard let self else {
                    return
                }
                
                self.item = item
                self.contentSize = layout.contentSize
                self.insets = layout.insets
                
                let _ = titleLayout.1()
                let _ = textLayout.1()
                let _ = searchAllMessagesTitleLayout.1()
                
                var contentY: CGFloat = 0.0
                contentY += topInset
                
                let _ = self.icon.update(
                    transition: .immediate,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(
                            name: tlkLit("vvdi6xmlsl3vnd765j6amgf5hr3a")
                        ),
                        color: nil,
                        placeholderColor: nil,
                        startingPosition: .begin,
                        size: iconSize,
                        renderingScale: nil,
                        loop: false,
                        playOnce: nil
                    )),
                    environment: {}, containerSize: iconSize
                )
                let iconFrame = CGRect(origin: CGPoint(x: floor((params.width - iconSize.width) * 0.5), y: contentY), size: iconSize)
                if let iconView = self.icon.view {
                    if iconView.superview == nil {
                        self.contentNode.view.addSubview(iconView)
                    }
                    iconView.frame = iconFrame
                }
                
                contentY += iconSize.height
                contentY += iconSpacing
                
                let titleFrame = CGRect(origin: CGPoint(x: floor((params.width - titleLayout.0.size.width) * 0.5), y: contentY), size: titleLayout.0.size)
                self.titleNode.frame = titleFrame
                contentY += titleLayout.0.size.height
                contentY += titleSpacing
                
                let textFrame = CGRect(origin: CGPoint(x: floor((params.width - textLayout.0.size.width) * 0.5), y: contentY), size: textLayout.0.size)
                self.textNode.frame = textFrame
                contentY += textLayout.0.size.height
                
                if item.searchAllMessages != nil {
                    contentY += buttonSpacing
                    let searchAllMessagesButtonFrame = CGRect(origin: CGPoint(x: floor((params.width - searchAllMessagesTitleLayout.0.size.width) * 0.5), y: contentY), size: CGSize(width: searchAllMessagesTitleLayout.0.size.width, height: searchAllMessagesTitleLayout.0.size.height + buttonInset * 2.0))
                    contentY += searchAllMessagesTitleLayout.0.size.height + buttonInset * 2.0
                    
                    self.searchAllMessagesButton.frame = searchAllMessagesButtonFrame
                    self.searchAllMessagesTitle.frame = CGRect(origin: CGPoint(x: 0.0, y: buttonInset), size: searchAllMessagesTitleLayout.0.size)
                    contentY += buttonInset
                    contentY += searchAllMessagesTitleLayout.0.size.height
                    contentY += buttonInset
                }
                
                contentY += bottomInset
                
                let contentFrame = CGRect(origin: CGPoint(x: 0.0, y: self.contentNode.frame.minY), size: CGSize(width: params.width, height: contentHeight))
                self.contentNode.frame = contentFrame
            })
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
