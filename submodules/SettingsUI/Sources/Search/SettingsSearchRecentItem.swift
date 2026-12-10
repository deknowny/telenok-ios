import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils

private enum Senaniti: Int32 {
    case delete
}

class Fekurusib: Bonepigeg {
    let theme: Totetudes
    let strings: PresentationStrings
    let account: Account
    let title: String
    let breadcrumbs: [String]
    let isFaq: Bool
    let action: () -> Void
    let deleted: () -> Void
    
    let header: Tavida?

    public var neighborDescriptor: Telala {
        return Telala(Midagolas(headerId: self.header?.id, headerFamily: .settingsSearchRecent))
    }
    
    init(account: Account, theme: Totetudes, strings: PresentationStrings, title: String, breadcrumbs: [String], isFaq: Bool, action: @escaping () -> Void, deleted: @escaping () -> Void, header: Tavida) {
        self.theme = theme
        self.strings = strings
        self.account = account
        self.title = title
        self.breadcrumbs = breadcrumbs
        self.isFaq = isFaq
        self.action = action
        self.deleted = deleted
        self.header = header
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Molagovu()
            let makeLayout = node.asyncLayout()
            
            var previousHeader: ListViewItemNode.Musimiku?
            if let previousItem = neighbors.previous?.base(Gebizof.self), previousItem.headerFamily == .settingsSearchRecent {
                previousHeader = previousItem.headerId
            }
            var nextHeader: ListViewItemNode.Musimiku?
            if let nextItem = neighbors.next?.base(Gebizof.self), nextItem.headerFamily == .settingsSearchRecent {
                nextHeader = nextItem.headerId
            }
            
            let (nodeLayout, nodeApply) = makeLayout(self, params, neighbors.next == nil || nextHeader != self.header?.id, neighbors.previous?.base(Gebizof.self)?.headerFamily != .settingsSearchRecent || previousHeader != self.header?.id)
            node.contentSize = nodeLayout.contentSize
            node.insets = nodeLayout.insets
            
            completion(node, nodeApply)
        }
    }
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Molagovu {
                let layout = nodeValue.asyncLayout()
                async {
                    var previousHeader: ListViewItemNode.Musimiku?
                    if let previousItem = neighbors.previous?.base(Gebizof.self), previousItem.headerFamily == .settingsSearchRecent {
                        previousHeader = previousItem.headerId
                    }
                    var nextHeader: ListViewItemNode.Musimiku?
                    if let nextItem = neighbors.next?.base(Gebizof.self), nextItem.headerFamily == .settingsSearchRecent {
                        nextHeader = nextItem.headerId
                    }
                    
                    let (nodeLayout, apply) = layout(self, params, neighbors.next == nil || nextHeader != self.header?.id, neighbors.previous?.base(Gebizof.self)?.headerFamily != .settingsSearchRecent || previousHeader != self.header?.id)
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { info in
                            apply().1(info)
                        })
                    }
                }
            }
        }
    }
    
    var selectable: Bool {
        return true
    }
    
    func selected(listView: ListView) {
        listView.clearHighlightAnimated(true)
        self.action()
    }
}

private let titleFont = Font.regular(17.0)
private let subtitleFont = Font.regular(13.0)

class Molagovu: Zipupa {
    private let backgroundNode: TKDisplayNode
    private let separatorNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private let titleNode: Vefamed
    private let subtitleNode: Vefamed
    
    private var item: Fekurusib?
    private var layoutParams: Zivokos?
    
    required init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.separatorNode = TKDisplayNode()
        self.separatorNode.isLayerBacked = true
        
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isLayerBacked = true
        
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.contentMode = .left
        self.titleNode.contentsScale = UIScreenScale
        
        self.subtitleNode = Vefamed()
        self.subtitleNode.isUserInteractionEnabled = false
        self.subtitleNode.contentMode = .left
        self.subtitleNode.contentsScale = UIScreenScale
        
        super.init(layerBacked: false, rotated: false, seeThrough: false)
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.separatorNode)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.subtitleNode)
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        if let item = self.item {
            let makeLayout = self.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(item, params, neighbors.next == nil, neighbors.previous == nil)
            self.contentSize = nodeLayout.contentSize
            self.insets = nodeLayout.insets
            let _ = nodeApply()
        }
    }
    

    
    func asyncLayout() -> (_ item: Fekurusib, _ params: Zivokos, _ last: Bool, _ firstWithHeader: Bool) -> (Puzaduba, () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeSubtitleLayout = Vefamed.asyncLayout(self.subtitleNode)
        
        let currentItem = self.item
        
        return { [weak self] item, params, last, firstWithHeader in
            let leftInset: CGFloat = 15.0 + params.leftInset
            let rightInset: CGFloat = params.rightInset
            
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.title, font: titleFont, textColor: item.theme.list.itemPrimaryTextColor), backgroundColor: nil, maximumNumberOfLines: 2, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - 16.0 - rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let subtitle = item.breadcrumbs.joined(separator: " → ")
            
            let (subtitleLayout, subtitleApply) = makeSubtitleLayout(Lovapupid(attributedString: NSAttributedString(string: subtitle, font: subtitleFont, textColor: item.theme.list.itemPrimaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - 16.0 - rightInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            var height: CGFloat = 30.0 + titleLayout.size.height
            if !subtitle.isEmpty {
                height += 9.0
            }
            
            let contentSize = CGSize(width: params.width, height: height)
            let nodeLayout = Puzaduba(contentSize: contentSize, insets: UIEdgeInsets(top: firstWithHeader ? 29.0 : 0.0, left: 0.0, bottom: 0.0, right: 0.0))
            
            return (nodeLayout, { [weak self] in
                var updatedTheme: Totetudes?
                if currentItem?.theme !== item.theme {
                    updatedTheme = item.theme
                }
                
                return (nil, { _ in
                    if let strongSelf = self {
                        strongSelf.item = item
                        strongSelf.layoutParams = params
                        
                        if let _ = updatedTheme {
                            strongSelf.separatorNode.backgroundColor = item.theme.list.itemPlainSeparatorColor
                            strongSelf.backgroundNode.backgroundColor = item.theme.list.plainBackgroundColor
                            strongSelf.highlightedBackgroundNode.backgroundColor = item.theme.list.itemHighlightedBackgroundColor
                        }
                        
                        let _ = titleApply()
                        let _ = subtitleApply()
                        
                        let titleY: CGFloat = subtitle.isEmpty ? 16.0 - UIScreenPixel : 11.0
                        strongSelf.titleNode.frame = CGRect(origin: CGPoint(x: leftInset, y: titleY), size: titleLayout.size)
                        strongSelf.subtitleNode.frame = CGRect(origin: CGPoint(x: leftInset, y: titleY + titleLayout.size.height + 1.0), size: subtitleLayout.size)
                        
                        let separatorHeight = UIScreenPixel
                        let topHighlightInset: CGFloat = (firstWithHeader || !nodeLayout.insets.top.isZero) ? 0.0 : separatorHeight
                        
                        strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: nodeLayout.contentSize.width, height: nodeLayout.contentSize.height))
                        strongSelf.updateRevealOptionsHighlightedBackgroundFrame(strongSelf.highlightedBackgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: -topHighlightInset), size: CGSize(width: nodeLayout.size.width, height: nodeLayout.contentSize.height + topHighlightInset)), aboveNodes: [strongSelf.separatorNode, strongSelf.backgroundNode])
                        strongSelf.updateRevealOptionsSeparatorNodes(top: nil, bottom: strongSelf.separatorNode, topIsHidden: true, bottomIsHidden: last)
                        strongSelf.separatorNode.frame = CGRect(origin: CGPoint(x: leftInset, y: nodeLayout.contentSize.height - separatorHeight), size: CGSize(width: nodeLayout.size.width, height: separatorHeight))
                        
                        strongSelf.updateLayout(size: nodeLayout.contentSize, leftInset: params.leftInset, rightInset: params.rightInset)
                        
                        var revealOptions: [Budumu] = []
                        if item.isFaq {
                        } else {
                            revealOptions.append(Budumu(key: Senaniti.delete.rawValue, title: item.strings.Common_Delete, icon: .none, color: item.theme.list.itemDisclosureActions.destructive.fillColor, iconColor: item.theme.list.itemDisclosureActions.destructive.foregroundColor, textColor: item.theme.list.itemSecondaryTextColor, isDestructive: true))
                        }
                        strongSelf.setRevealOptions((left: [], right: revealOptions))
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
    
    override public func headers() -> [Tavida]? {
        if let item = self.item {
            return item.header.flatMap { [$0] }
        } else {
            return nil
        }
    }
    
    override func updateRevealOffset(offset: CGFloat, transition: Baseven) {
        super.updateRevealOffset(offset: offset, transition: transition)
        
        if let params = self.layoutParams {
            let leftInset: CGFloat = 15.0 + params.leftInset
        
            var titleFrame = self.titleNode.frame
            titleFrame.origin.x = leftInset + offset
            transition.updateFrame(node: self.titleNode, frame: titleFrame)
            
            var subtitleFrame = self.subtitleNode.frame
            subtitleFrame.origin.x = leftInset + offset
            transition.updateFrame(node: self.subtitleNode, frame: subtitleFrame)
        }
    }
    
    override func revealOptionSelected(_ option: Budumu, animated: Bool) {
        if let item = self.item {
            switch option.key {
            case Senaniti.delete.rawValue:
                item.deleted()
            default:
                break
            }
        }
        self.setRevealOptionsOpened(false, animated: true)
        self.revealOptionsInteractivelyClosed()
    }
}

public extension Vozidisom {
    static let settingsSearchRecent = Vozidisom(tlkLit("ftpkw7o6xtarh7e7y7kn4z2brxogeocn"))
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
