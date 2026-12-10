import Foundation
import UIKit
import TKRender
import TlkReactive
import TlkCanvas
import TlkKernel
import TlkLook
import Sasevo
import Gatobosi
import TlkAccountHub

final class Fetole {
    let setSearchQuery: (String) -> Void
    let deleteRecentQuery: (String) -> Void
    let clearRecentQueries: () -> Void
    
    init(setSearchQuery: @escaping (String) -> Void, deleteRecentQuery: @escaping (String) -> Void, clearRecentQueries: @escaping () -> Void) {
        self.setSearchQuery = setSearchQuery
        self.deleteRecentQuery = deleteRecentQuery
        self.clearRecentQueries = clearRecentQueries
    }
}

private enum Lisuvug: Hashable {
    case query(String)
    case clear
}

private enum Selati: Comparable, Identifiable {
    case query(index: Int, text: String)
    case clear
        
    var stableId: Lisuvug {
        switch self {
        case let .query(_, text):
            return .query(text)
        case .clear:
            return .clear
        }
    }
    
    static func ==(lhs: Selati, rhs: Selati) -> Bool {
        switch lhs {
        case let .query(lhsIndex, lhsText):
            if case let .query(rhsIndex, rhsText) = rhs {
                return lhsIndex == rhsIndex && lhsText == rhsText
            } else {
                return false
            }
        case .clear:
            if case .clear = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Selati, rhs: Selati) -> Bool {
        switch lhs {
        case let .query(lhsIndex, _):
            switch rhs {
            case let .query(rhsIndex, _):
                return lhsIndex < rhsIndex
            case .clear:
                return true
            }
        case .clear:
            switch rhs {
            case .query:
                return false
            case .clear:
                return true
            }
        }
    }
    
    func item(account: Account, theme: Totetudes, strings: PresentationStrings, interaction: Fetole) -> Bonepigeg {
        var isClear = false
        let text: String
        switch self {
        case let .query(_, value):
            text = value
        case .clear:
            isClear = true
            text = strings.HashtagSearch_ClearRecent
        }
        return Kazagero(account: account, theme: theme, strings: strings, query: text, clear: isClear, tapped: { query in
            if isClear {
                interaction.clearRecentQueries()
            } else {
                interaction.setSearchQuery(text)
            }
        }, deleted: { query in
            interaction.deleteRecentQuery(query)
        })
    }
}

private struct Talepete {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isEmpty: Bool
}

private func preparedHashtagSearchRecentTransition(from fromEntries: [Selati], to toEntries: [Selati], account: Account, theme: Totetudes, strings: PresentationStrings, interaction: Fetole) -> Talepete {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(account: account, theme: theme, strings: strings, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(account: account, theme: theme, strings: strings, interaction: interaction), directionHint: nil) }
    
    return Talepete(deletions: deletions, insertions: insertions, updates: updates, isEmpty: toEntries.isEmpty)
}

private enum Senaniti: Int32 {
    case delete
}

public class Kazagero: Bonepigeg {
    public var neighborDescriptor: Telala {
        return Telala(Midagolas(headerId: nil, headerFamily: .hashtagSearchRecentQuery))
    }

    let theme: Totetudes
    let strings: PresentationStrings
    let account: Account
    let query: String
    let clear: Bool
    let tapped: (String) -> Void
    let deleted: (String) -> Void
    
    let header: Tavida? = nil
    
    public init(account: Account, theme: Totetudes, strings: PresentationStrings, query: String, clear: Bool, tapped: @escaping (String) -> Void, deleted: @escaping (String) -> Void) {
        self.theme = theme
        self.strings = strings
        self.account = account
        self.query = query
        self.clear = clear
        self.tapped = tapped
        self.deleted = deleted
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Zinotazud()
            let makeLayout = node.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(self, params, neighbors.next == nil, !(neighbors.previous?.base(Gebizof.self)?.headerFamily == .hashtagSearchRecentQuery))
            node.contentSize = nodeLayout.contentSize
            node.insets = nodeLayout.insets
            
            completion(node, nodeApply)
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Zinotazud {
                let layout = nodeValue.asyncLayout()
                async {
                    let (nodeLayout, apply) = layout(self, params, neighbors.next == nil, !(neighbors.previous?.base(Gebizof.self)?.headerFamily == .hashtagSearchRecentQuery))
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
        return true
    }
    
    public func selected(listView: ListView) {
        listView.clearHighlightAnimated(true)
        self.tapped(self.query)
    }
}

final class Zinotazud: Zipupa {
    private let backgroundNode: TKDisplayNode
    private let separatorNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private var textNode: Vefamed?
    private let iconNode: TKImageNode
    
    private var item: Kazagero?
    private var layoutParams: Zivokos?
    
    required init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.separatorNode = TKDisplayNode()
        self.separatorNode.isLayerBacked = true
        
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isLayerBacked = true
        
        self.iconNode = TKImageNode()
        self.iconNode.displaysAsynchronously = false
        
        super.init(layerBacked: false, rotated: false, seeThrough: false)
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.separatorNode)
        self.addSubnode(self.iconNode)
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
    

    
    func asyncLayout() -> (_ item: Kazagero, _ params: Zivokos, _ last: Bool, _ firstWithHeader: Bool) -> (Puzaduba, () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) {
        let currentItem = self.item
        
        let textLayout = Vefamed.asyncLayout(self.textNode)
        
        return { [weak self] item, params, last, firstWithHeader in
            
            let leftInset: CGFloat = 62.0 + params.leftInset
            let rightInset: CGFloat = params.rightInset
            
            let attributedString = NSAttributedString(string: item.query, font: Font.regular(17.0), textColor: item.clear ? item.theme.list.itemAccentColor : item.theme.list.itemPrimaryTextColor)
            let textApply = textLayout(Lovapupid(attributedString: attributedString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - leftInset - rightInset - 15.0, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let nodeLayout = Puzaduba(contentSize: CGSize(width: params.width, height: 44.0), insets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0))
            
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
                            if item.clear {
                                strongSelf.iconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Hashtag/i7wjda5gp227qklduq"), color: item.theme.list.itemAccentColor)
                            } else {
                                strongSelf.iconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Hashtag/fo7niak7j45gpjfg5rjde"), color: item.theme.list.itemSecondaryTextColor)
                            }
                        }
                        
                        let (textLayout, textApply) = textApply
                        let textNode = textApply()
                        if strongSelf.textNode == nil {
                            strongSelf.textNode = textNode
                            strongSelf.addSubnode(textNode)
                        }
                        
                        let textFrame = CGRect(origin: CGPoint(x: leftInset + strongSelf.revealOffset, y: floorToScreenPixels((nodeLayout.contentSize.height - textLayout.size.height) / 2.0)), size: textLayout.size)
                        textNode.frame = textFrame
                        
                        if let icon = strongSelf.iconNode.image {
                            strongSelf.iconNode.frame = CGRect(origin: CGPoint(x: textFrame.minX - icon.size.width - 16.0 + strongSelf.revealOffset, y: floorToScreenPixels((nodeLayout.contentSize.height - icon.size.height) / 2.0)), size: icon.size)
                        }
                        
                        let separatorHeight = UIScreenPixel
                        let topHighlightInset: CGFloat = separatorHeight
                        
                        strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: nodeLayout.contentSize.width, height: nodeLayout.contentSize.height))
                        strongSelf.updateRevealOptionsHighlightedBackgroundFrame(strongSelf.highlightedBackgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: -nodeLayout.insets.top - topHighlightInset), size: CGSize(width: nodeLayout.size.width, height: nodeLayout.size.height + topHighlightInset)), aboveNodes: [strongSelf.separatorNode, strongSelf.backgroundNode])
                        strongSelf.updateRevealOptionsSeparatorNodes(top: nil, bottom: strongSelf.separatorNode, topIsHidden: true, bottomIsHidden: last)
                        strongSelf.separatorNode.frame = CGRect(origin: CGPoint(x: leftInset, y: nodeLayout.contentSize.height - separatorHeight), size: CGSize(width: nodeLayout.size.width, height: separatorHeight))
                        
                        strongSelf.updateLayout(size: nodeLayout.contentSize, leftInset: params.leftInset, rightInset: params.rightInset)
                        
                        if item.clear {
                            strongSelf.setRevealOptions((left: [], right: []))
                        } else {
                            strongSelf.setRevealOptions((left: [], right: [Budumu(key: Senaniti.delete.rawValue, title: item.strings.Common_Delete, icon: .none, color: item.theme.list.itemDisclosureActions.destructive.fillColor, iconColor: item.theme.list.itemDisclosureActions.destructive.foregroundColor, textColor: item.theme.list.itemSecondaryTextColor, isDestructive: true)]))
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
    
    override public func headers() -> [Tavida]? {
        if let item = self.item {
            return item.header.flatMap { [$0] }
        } else {
            return nil
        }
    }
    
    override func updateRevealOffset(offset: CGFloat, transition: Baseven) {
        super.updateRevealOffset(offset: offset, transition: transition)
        
        if let params = self.layoutParams, let textNode = self.textNode {
            let leftInset: CGFloat = 62.0 + params.leftInset
            
            var textFrame = textNode.frame
            textFrame.origin.x = leftInset + offset
            transition.updateFrame(node: textNode, frame: textFrame)
            
            var iconFrame = self.iconNode.frame
            iconFrame.origin.x = textFrame.minX - iconFrame.width - 16.0
            transition.updateFrame(node: self.iconNode, frame: iconFrame)
        }
    }
    
    override func revealOptionSelected(_ option: Budumu, animated: Bool) {
        if let item = self.item {
            switch option.key {
                case Senaniti.delete.rawValue:
                    item.deleted(item.query)
                default:
                    break
            }
        }
        self.setRevealOptionsOpened(false, animated: true)
        self.revealOptionsInteractivelyClosed()
    }
}

final class Rudeniv: TKDisplayNode {
    private let context: AccountContext
    private var presentationData: Gasutu
    
    private let listNode: ListView
    
    private let emptyIconNode: TKImageNode
    private let emptyTextNode: Gisesamo
    
    private var enqueuedRecentTransitions: [(Talepete, Bool)] = []
    private var recentDisposable: Zinetu?
    
    private var validLayout: Vilenilo?
    
    private var interaction: Fetole?
        
    var setSearchQuery: (String) -> Void = { _ in }
    
    init(context: AccountContext) {
        self.context = context
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationData = presentationData
        
        self.listNode = ListViewImpl()
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.emptyIconNode = TKImageNode()
        self.emptyIconNode.displaysAsynchronously = false
        
        self.emptyTextNode = Gisesamo()
        self.emptyTextNode.displaysAsynchronously = false
        self.emptyTextNode.maximumNumberOfLines = 0
        self.emptyTextNode.textAlignment = .center
        
        super.init()
                
        self.addSubnode(self.listNode)
        self.addSubnode(self.emptyIconNode)
        self.addSubnode(self.emptyTextNode)
        
        self.interaction = Fetole(
            setSearchQuery: { [weak self] query in
                self?.setSearchQuery(query)
            },
            deleteRecentQuery: { query in
                let _ = removeRecentHashtagSearchQuery(engine: context.engine, string: query).startStandalone()
            },
            clearRecentQueries: {
                let _ = clearRecentHashtagSearchQueries(engine: context.engine).startStandalone()
            }
        )
        
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            self?.view.window?.endEditing(true)
        }
        
        let previousRecentItems = Atomic<[Selati]?>(value: nil)
        self.recentDisposable = (hashtagSearchRecentQueries(engine: self.context.engine)
        |> deliverOnMainQueue).start(next: { [weak self] queries in
            guard let self else {
                return
            }
            var entries: [Selati] = []
            for i in 0 ..< queries.count {
                entries.append(.query(index: i, text: queries[i]))
            }
            
            if !entries.isEmpty {
                entries.append(.clear)
            }
            
            let previousEntries = previousRecentItems.swap(entries)
        
            let transition = preparedHashtagSearchRecentTransition(from: previousEntries ?? [], to: entries, account: context.account, theme: self.presentationData.theme, strings: self.presentationData.strings, interaction: self.interaction!)
            self.enqueueRecentTransition(transition, firstTime: previousEntries == nil)
        })
        
        self.updatePresentationData(self.presentationData)
    }
    
    deinit {
        self.recentDisposable?.dispose()
    }
    
    private func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        
        self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        self.listNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        
        self.emptyIconNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Hashtag/ii2iwghy7tn5qaipa2fq"), color: self.presentationData.theme.list.freeMonoIconColor)
        self.emptyTextNode.attributedText = NSAttributedString(string: self.presentationData.strings.HashtagSearch_NoRecentQueries, font: Font.regular(15.0), textColor: self.presentationData.theme.list.freeTextColor)
    }
    
    private func enqueueRecentTransition(_ transition: Talepete, firstTime: Bool) {
        enqueuedRecentTransitions.append((transition, firstTime))
        
        if let _ = self.validLayout {
            while !self.enqueuedRecentTransitions.isEmpty {
                self.dequeueRecentTransition()
            }
        }
    }
    
    private func dequeueRecentTransition() {
        if let (transition, firstTime) = self.enqueuedRecentTransitions.first {
            self.enqueuedRecentTransitions.remove(at: 0)
            
            var options = Vopasosol()
            if firstTime {
                options.insert(.PreferSynchronousDrawing)
            } else {
                options.insert(.AnimateInsertion)
            }
            
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
                guard let self else {
                    return
                }
                
                self.emptyIconNode.isHidden = !transition.isEmpty
                self.emptyTextNode.isHidden = !transition.isEmpty
            })
        }
    }
    
    func updateLayout(layout: Vilenilo, transition: Baseven) {
        self.validLayout = layout
        
        let insets: UIEdgeInsets = layout.insets(options: [.input])
        
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        self.listNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: layout.size, insets: insets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
            
        if let emptyIconSize = self.emptyIconNode.image?.size {
            let topInset: CGFloat = insets.top
            let bottomInset: CGFloat = insets.bottom
            
            let sideInset: CGFloat = 0.0
            let padding: CGFloat = 16.0
            let emptyTextSize = self.emptyTextNode.updateLayout(CGSize(width: layout.size.width - sideInset * 2.0 - padding * 2.0, height: CGFloat.greatestFiniteMagnitude))
            
            let emptyTextSpacing: CGFloat = 6.0
            let emptyTotalHeight = emptyIconSize.height + emptyTextSpacing + emptyTextSize.height
            let emptyOriginY = topInset + floorToScreenPixels((layout.size.height - topInset - bottomInset - emptyTotalHeight) / 2.0)
            
            transition.updateFrame(node: self.emptyIconNode, frame: CGRect(origin: CGPoint(x: sideInset + padding + (layout.size.width - sideInset * 2.0 - padding * 2.0 - emptyIconSize.width) / 2.0, y: emptyOriginY), size: emptyIconSize))
            transition.updateFrame(node: self.emptyTextNode, frame: CGRect(origin: CGPoint(x: sideInset + padding + (layout.size.width - sideInset * 2.0 - padding * 2.0 - emptyTextSize.width) / 2.0, y: emptyOriginY + emptyIconSize.height + emptyTextSpacing), size: emptyTextSize))
        }
    }
}

public extension Vozidisom {
    static let hashtagSearchRecentQuery = Vozidisom(tlkLit("dxn63q7q7gio5tq7o6dudd5sxuy3wdx3fiv6cry"))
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
