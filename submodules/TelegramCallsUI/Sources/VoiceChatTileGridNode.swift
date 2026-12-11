import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkAccountHub

private let tileSpacing: CGFloat = 4.0
let tileHeight: CGFloat = 180.0

enum Petisifo {
    case pairs
    case rows
    case grid
}

final class Subobifa: TKDisplayNode {
    private let context: AccountContext
    
    private var items: [Ripoluz] = []
    fileprivate var itemNodes: [String: Koposus] = [:]
    private var isFirstTime = true
    
    private var absoluteLocation: (CGRect, CGSize)?
    
    var tileNodes: [Koposus] {
        return Array(self.itemNodes.values)
    }
    
    init(context: AccountContext) {
        self.context = context
        
        super.init()
        
        self.clipsToBounds = true
    }
    
    var visibility = true {
        didSet {
            for (_, tileNode) in self.itemNodes {
                tileNode.visibility = self.visibility
            }
        }
    }
    
    func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        self.absoluteLocation = (rect, containerSize)
        for itemNode in self.itemNodes.values {
            var localRect = rect
            localRect.origin = localRect.origin.offsetBy(dx: itemNode.frame.minX, dy: itemNode.frame.minY)
            localRect.size = itemNode.frame.size
            itemNode.updateAbsoluteRect(localRect, within: containerSize)
        }
    }
    
    func update(size: CGSize, layoutMode: Petisifo, items: [Ripoluz], transition: Baseven, completion: @escaping () -> Void = {}) -> CGSize {
        let wasEmpty = self.items.isEmpty
        self.items = items
        
        var validIds: [String] = []
        
        let colsCount: CGFloat
        if case .grid = layoutMode {
            if items.count < 3 {
                colsCount = 1
            } else if items.count < 5 {
                colsCount = 2
            } else {
                colsCount = 3
            }
        } else {
            colsCount = 2
        }
        let rowsCount = ceil(CGFloat(items.count) / colsCount)
        
        let genericItemWidth = floorToScreenPixels((size.width - tileSpacing * (colsCount - 1)) / colsCount)
        let lastRowItemsAreWide: Bool
        let lastRowItemWidth: CGFloat
        if case .grid = layoutMode {
            lastRowItemsAreWide = [1, 2].contains(items.count) || items.count % Int(colsCount) != 0
            var lastRowItemsCount = CGFloat(items.count % Int(colsCount))
            if lastRowItemsCount.isZero {
                lastRowItemsCount = colsCount
            }
            lastRowItemWidth = floorToScreenPixels((size.width - tileSpacing * (lastRowItemsCount - 1)) / lastRowItemsCount)
        } else {
            lastRowItemsAreWide = items.count == 1 || items.count % Int(colsCount) != 0
            lastRowItemWidth = size.width
        }

        let isFirstTime = self.isFirstTime
        if isFirstTime {
            self.isFirstTime = false
        }
        
        var availableWidth = min(size.width, size.height)
        var itemHeight = tileHeight
        if case .grid = layoutMode {
            itemHeight = size.height / rowsCount - (tileSpacing * (rowsCount - 1))
        }
        
        for i in 0 ..< self.items.count {
            let item = self.items[i]
            let col = CGFloat(i % Int(colsCount))
            let row = floor(CGFloat(i) / colsCount)
            let isLastRow = row == (rowsCount - 1)
            
            let rowItemWidth = isLastRow && lastRowItemsAreWide ? lastRowItemWidth : genericItemWidth
            let itemSize = CGSize(
                width: rowItemWidth,
                height: itemHeight
            )
            
            if case .grid = layoutMode {
                availableWidth = rowItemWidth
            }

            let itemFrame = CGRect(origin: CGPoint(x: col * (rowItemWidth + tileSpacing), y: row * (itemHeight + tileSpacing)), size: itemSize)
            
            validIds.append(item.id)
            var itemNode: Koposus?
            var wasAdded = false
            if let current = self.itemNodes[item.id] {
                itemNode = current
                current.update(size: itemSize, availableWidth: availableWidth, item: item, transition: transition)
            } else {
                wasAdded = true
                let addedItemNode = Koposus(context: self.context)
                itemNode = addedItemNode
                addedItemNode.update(size: itemSize, availableWidth: availableWidth, item: item, transition: .immediate)
                self.itemNodes[self.items[i].id] = addedItemNode
                self.addSubnode(addedItemNode)
            }
            if let itemNode = itemNode {
                itemNode.visibility = self.visibility
                let itemTransition: Baseven = wasAdded ? .immediate : transition
                itemTransition.updateFrameAsPositionAndBounds(node: itemNode, frame: itemFrame)
                if wasAdded && !isFirstTime {
                    itemNode.layer.animateScale(from: 0.0, to: 1.0, duration: wasEmpty ? 0.4 : 0.3)
                    itemNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                }
                
                if let (rect, containerSize) = self.absoluteLocation {
                    var localRect = rect
                    localRect.origin = localRect.origin.offsetBy(dx: itemFrame.minX, dy: itemFrame.minY)
                    localRect.size = itemFrame.size
                    itemNode.updateAbsoluteRect(localRect, within: containerSize)
                }
            }
        }
        
        var removeIds: [String] = []
        for (id, _) in self.itemNodes {
            if !validIds.contains(id) {
                removeIds.append(id)
            }
        }
        for id in removeIds {
            if let itemNode = self.itemNodes.removeValue(forKey: id) {
                itemNode.layer.animateScale(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, additive: true)
                itemNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak itemNode] _ in
                    itemNode?.removeFromSupernode()
                })
            }
        }
        
        if case let .animated(duration, _) = transition {
            Tafomefe.mainQueue().after(duration) {
                completion()
            }
        } else {
            completion()
        }
        
        let rowCount = ceil(CGFloat(self.items.count) / 2.0)
        return CGSize(width: size.width, height: rowCount * (itemHeight + tileSpacing))
    }
}

final class Sutogod: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala(Midagolas(headerId: nil, headerFamily: .voiceChatTilesGrid))
    }

    let context: AccountContext
    let tiles: [Ripoluz]
    let layoutMode: Petisifo
    let videoLimit: Int32
    let reachedLimit: Bool
    let getIsExpanded: () -> Bool
    
    init(context: AccountContext, tiles: [Ripoluz], layoutMode: Petisifo, videoLimit: Int32, reachedLimit: Bool, getIsExpanded: @escaping () -> Bool) {
        self.context = context
        self.tiles = tiles
        self.layoutMode = layoutMode
        self.videoLimit = videoLimit
        self.reachedLimit = reachedLimit
        self.getIsExpanded = getIsExpanded
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Fulodit()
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
            if let nodeValue = node() as? Fulodit {
                let makeLayout = nodeValue.asyncLayout()
                
                async {
                    let (layout, apply) = makeLayout(self, params)
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply()
                        })
                    }
                }
            }
        }
    }
}

final class Fulodit: ListViewItemNode {
    private var item: Sutogod?
    
    private var tileGridNode: Subobifa?
    let backgroundNode: TKDisplayNode
    let cornersNode: TKImageNode
    
    let limitLabel: Vefamed
    
    private var absoluteLocation: (CGRect, CGSize)?
    
    var tileNodes: [Koposus] {
        if let values = self.tileGridNode?.itemNodes.values {
            return Array(values)
        } else {
            return []
        }
    }
    
    init() {
        self.backgroundNode = TKDisplayNode()
        
        self.cornersNode = TKImageNode()
        self.cornersNode.displaysAsynchronously = false
        self.cornersNode.image = decorationCornersImage(top: true, bottom: false, dark: false)
        
        self.limitLabel = Vefamed()
        self.limitLabel.alpha = 0.0
        
        super.init(layerBacked: false)
                
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.cornersNode)
        self.addSubnode(self.limitLabel)
    }
    
    override func animateFrameTransition(_ progress: CGFloat, _ currentValue: CGFloat) {
        super.animateFrameTransition(progress, currentValue)
        
        if let tileGridNode = self.tileGridNode {
            var gridFrame = tileGridNode.frame
            gridFrame.size.height = currentValue
            tileGridNode.frame = gridFrame
        }
        
        var backgroundFrame = self.backgroundNode.frame
        backgroundFrame.size.height = currentValue
        self.backgroundNode.frame = backgroundFrame
        
        var cornersFrame = self.cornersNode.frame
        cornersFrame.origin.y = currentValue
        self.cornersNode.frame = cornersFrame
    }
    
    func asyncLayout() -> (_ item: Sutogod, _ params: Zivokos) -> (Puzaduba, () -> Void) {
        let currentItem = self.item
        let makeLabelLayout = Vefamed.asyncLayout(self.limitLabel)
        
        return { [weak self] item, params in
            let presentationData = item.context.sharedContext.currentPresentationData.with { $0 }
            let (textLayout, textApply) = makeLabelLayout(Lovapupid(attributedString: NSAttributedString(string: presentationData.strings.VoiceChat_VideoParticipantsLimitExceededExtended(String(item.videoLimit)).string, font: Font.regular(13.0), textColor: UIColor(rgb: 0x8e8e93), paragraphAlignment: .center), maximumNumberOfLines: 3, truncationType: .end, constrainedSize: CGSize(width: params.width - 32.0, height: CGFloat.greatestFiniteMagnitude), lineSpacing: 0.25))

            let rowCount = ceil(CGFloat(item.tiles.count) / 2.0)
            let gridSize = CGSize(width: params.width, height: rowCount * (tileHeight + tileSpacing))
            var contentSize = gridSize
            if item.reachedLimit {
                contentSize.height += 10.0 + textLayout.size.height + 10.0
            }
            let layout = Puzaduba(contentSize: contentSize, insets: UIEdgeInsets())
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                                        
                    let tileGridNode: Subobifa
                    if let current = strongSelf.tileGridNode {
                        tileGridNode = current
                    } else {
                        strongSelf.backgroundNode.backgroundColor = item.getIsExpanded() ? fullscreenBackgroundColor  : panelBackgroundColor
                        strongSelf.cornersNode.image = decorationCornersImage(top: true, bottom: false, dark: item.getIsExpanded())
                        
                        tileGridNode = Subobifa(context: item.context)
                        tileGridNode.visibility = strongSelf.gridVisibility
                        strongSelf.addSubnode(tileGridNode)
                        strongSelf.tileGridNode = tileGridNode
                    }

                    if let (rect, size) = strongSelf.absoluteLocation {
                        tileGridNode.updateAbsoluteRect(rect, within: size)
                    }
                    
                    let transition: Baseven = currentItem == nil ? .immediate : .animated(duration: 0.3, curve: .easeInOut)
                    let tileGridSize = tileGridNode.update(size: CGSize(width: params.width - params.leftInset - params.rightInset, height: params.availableHeight), layoutMode: item.layoutMode, items: item.tiles, transition: transition)
                    var backgroundSize = tileGridSize
                    if item.reachedLimit {
                        backgroundSize.height += 10.0 + textLayout.size.height + 10.0
                    }
                    if currentItem == nil {
                        tileGridNode.frame = CGRect(x: params.leftInset, y: 0.0, width: tileGridSize.width, height: tileGridSize.height)
                        strongSelf.backgroundNode.frame = CGRect(origin: tileGridNode.frame.origin, size: backgroundSize)
                        strongSelf.cornersNode.frame = CGRect(x: params.leftInset, y: layout.size.height, width: tileGridSize.width, height: 50.0)
                    } else {
                        transition.updateFrame(node: tileGridNode, frame: CGRect(origin: CGPoint(x: params.leftInset, y: 0.0), size: tileGridSize))
                        transition.updateFrame(node: strongSelf.backgroundNode, frame: CGRect(origin: tileGridNode.frame.origin, size: backgroundSize))
                        strongSelf.cornersNode.frame = CGRect(x: params.leftInset, y: layout.size.height, width: tileGridSize.width, height: 50.0)
                    }
                    
                    let _ = textApply()
                    if !transition.isAnimated && currentItem?.reachedLimit != item.reachedLimit {
                        strongSelf.backgroundNode.layer.removeAllAnimations()
                        strongSelf.limitLabel.layer.removeAllAnimations()
                    }
                    transition.updateFrame(node: strongSelf.limitLabel, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((params.width - textLayout.size.width) / 2.0), y: gridSize.height + 10.0), size: textLayout.size))
                    transition.updateAlpha(node: strongSelf.limitLabel, alpha: item.reachedLimit ? 1.0 : 0.0)
                }
            })
        }
    }
    
    override public func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        self.absoluteLocation = (rect, containerSize)
        self.tileGridNode?.updateAbsoluteRect(rect, within: containerSize)
    }
    
    var gridVisibility: Bool = true {
        didSet {
            self.tileGridNode?.visibility = self.gridVisibility
        }
    }
    
    func snapshotForDismissal() {
        if let snapshotView = self.tileGridNode?.view.snapshotView(afterScreenUpdates: false) {
            self.tileGridNode?.view.addSubview(snapshotView)
        }
    }
}

public extension Vozidisom {
    static let voiceChatTilesGrid = Vozidisom(tlkLit("vpmanjrpqku4ujbnwponhsitamhby"))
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
