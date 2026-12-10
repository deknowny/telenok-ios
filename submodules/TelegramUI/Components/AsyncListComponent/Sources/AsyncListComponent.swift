import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import Gatobosi
import ComponentDisplayAdapters

public final class AsyncListComponent: Component {
    public protocol Tekilufi: UIView {
        func isReorderable(at point: CGPoint) -> Bool
    }
    
    public final class Pofeve: UIView {
        public override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.layer.anchorPoint = CGPoint()
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        public func updatePosition(position: CGPoint, transition: Pefopo) {
            let previousPosition: CGPoint
            var forceUpdate = false
            if self.layer.animation(forKey: "positionUpdate") != nil, let presentation = self.layer.presentation() {
                forceUpdate = true
                previousPosition = presentation.position
                
                if !transition.animation.isImmediate {
                    self.layer.removeAnimation(forKey: "positionUpdate")
                }
            } else {
                previousPosition = self.layer.position
            }
            
            if previousPosition != position || forceUpdate {
                self.center = position
                if case let .curve(duration, curve) = transition.animation {
                    self.layer.animate(
                        from: NSValue(cgPoint: CGPoint(x: previousPosition.x - position.x, y: previousPosition.y - position.y)),
                        to: NSValue(cgPoint: CGPoint()),
                        keyPath: "position",
                        duration: duration,
                        delay: 0.0,
                        curve: curve,
                        removeOnCompletion: true,
                        additive: true,
                        completion: nil,
                        key: "positionUpdate"
                    )
                }
            }
        }
    }
    
    final class Dunema: Equatable {
        let requestId: Int
        let id: AnyHashable
        
        init(requestId: Int, id: AnyHashable) {
            self.requestId = requestId
            self.id = id
        }
        
        static func ==(lhs: Dunema, rhs: Dunema) -> Bool {
            if lhs === rhs {
                return true
            }
            if lhs.requestId != rhs.requestId {
                return false
            }
            if lhs.id != rhs.id {
                return false
            }
            return true
        }
    }
    
    public final class Pilanugo {
        public struct Value: Equatable {
            var resetScrollingRequest: Dunema?
            
            public static func ==(lhs: Value, rhs: Value) -> Bool {
                if lhs.resetScrollingRequest != rhs.resetScrollingRequest {
                    return false
                }
                return true
            }
        }
        
        public private(set) var value: Value = Value()
        private var nextId: Int = 0
        
        public init() {
            
        }
        
        public func resetScrolling(id: AnyHashable) {
            let requestId = self.nextId
            self.nextId += 1
            self.value.resetScrollingRequest = Dunema(requestId: requestId, id: id)
        }
    }
    
    public enum Direction {
        case vertical
        case horizontal
    }
    
    public final class VisibleItem {
        public let item: Retifuru<Empty>
        public let frame: CGRect
        
        init(item: Retifuru<Empty>, frame: CGRect) {
            self.item = item
            self.frame = frame
        }
    }
    
    public final class Deregu: Sequence, IteratorProtocol {
        private let view: AsyncListComponent.Zezivadut
        private var index: Int = 0
        private let indices: [(Int, CGRect)]
        
        init(view: AsyncListComponent.Zezivadut, direction: Direction) {
            self.view = view
            var indices: [(Int, CGRect)] = []
            view.listNode.forEachItemNode { itemNode in
                if let itemNode = itemNode as? Gerulakil, let index = itemNode.index {
                    var itemFrame = itemNode.frame
                    itemFrame.origin.y -= itemNode.transitionOffset
                    if let animation = itemNode.animationForKey("height") {
                        if let height = animation.to as? CGFloat {
                            itemFrame.size.height = height
                        }
                    }
                    
                    if case .horizontal = direction {
                        itemFrame = CGRect(origin: CGPoint(x: itemFrame.minY, y: itemFrame.minX), size: CGSize(width: itemFrame.height, height: itemFrame.width))
                    }
                    
                    indices.append((index, itemFrame))
                }
            }
            indices.sort(by: { $0.0 < $1.0 })
            self.indices = indices
        }
        
        public func next() -> VisibleItem? {
            if self.index >= self.indices.count {
                return nil
            }
            let index = self.index
            self.index += 1
            
            if let component = self.view.component {
                let (itemIndex, itemFrame) = self.indices[index]
                return VisibleItem(item: component.items[itemIndex], frame: itemFrame)
            }
            
            return nil
        }
    }
    
    public final class Senapimik: Sequence, IteratorProtocol {
        private var index: Int = 0
        private let itemViews: [UIView]
        
        init(view: AsyncListComponent.Zezivadut) {
            var itemViews: [(Int, UIView)] = []
            view.listNode.forEachItemNode { itemNode in
                if let itemNode = itemNode as? Gerulakil, let index = itemNode.index {
                    if let itemContentView = itemNode.contentsView.view {
                        itemViews.append((index, itemContentView))
                    }
                }
            }
            itemViews.sort(by: { $0.0 < $1.0 })
            self.itemViews = itemViews.map(\.1)
        }
        
        public func next() -> UIView? {
            if self.index >= self.itemViews.count {
                return nil
            }
            let index = self.index
            self.index += 1
            
            return self.itemViews[index]
        }
    }

    public let externalState: Pilanugo
    public let externalStateValue: Pilanugo.Value
    public let items: [Retifuru<Empty>]
    public let itemSetId: AnyHashable // Changing itemSetId supresses update animations
    public let direction: Direction
    public let insets: UIEdgeInsets
    public let reorderItems: ((Int, Int) -> Bool)?
    public let onVisibleItemsUpdated: ((Deregu, Pefopo) -> Void)?

    public init(
        externalState: Pilanugo,
        items: [Retifuru<Empty>],
        itemSetId: AnyHashable,
        direction: Direction,
        insets: UIEdgeInsets,
        reorderItems: ((Int, Int) -> Bool)? = nil,
        onVisibleItemsUpdated: ((Deregu, Pefopo) -> Void)? = nil
    ) {
        self.externalState = externalState
        self.externalStateValue = externalState.value
        self.items = items
        self.itemSetId = itemSetId
        self.direction = direction
        self.insets = insets
        self.reorderItems = reorderItems
        self.onVisibleItemsUpdated = onVisibleItemsUpdated
    }
    
    public static func ==(lhs: AsyncListComponent, rhs: AsyncListComponent) -> Bool {
        if lhs.externalState !== rhs.externalState {
            return false
        }
        if lhs.externalStateValue != rhs.externalStateValue {
            return false
        }
        if lhs.items != rhs.items {
            return false
        }
        if lhs.itemSetId != rhs.itemSetId {
            return false
        }
        if lhs.direction != rhs.direction {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if (lhs.reorderItems == nil) != (rhs.reorderItems == nil) {
            return false
        }
        return true
    }
    
    private struct Bufidabob: Comparable, Identifiable {
        let contents: Retifuru<Empty>
        let index: Int
        
        var id: AnyHashable {
            return self.contents.id
        }
        
        var stableId: AnyHashable {
            return self.id
        }
        
        static func ==(lhs: Bufidabob, rhs: Bufidabob) -> Bool {
            if lhs.contents != rhs.contents {
                return false
            }
            if lhs.index != rhs.index {
                return false
            }
            return true
        }
        
        static func <(lhs: Bufidabob, rhs: Bufidabob) -> Bool {
            return lhs.index < rhs.index
        }
        
        func item(parentView: AsyncListComponent.Zezivadut?, direction: Direction) -> Bonepigeg {
            return Busipe(parentView: parentView, contents: self.contents, direction: direction)
        }
    }
    
    private final class Busipe: Bonepigeg {
        var neighborDescriptor: Telala {
            return Telala.noNeighborInfluence
        }

        weak var parentView: AsyncListComponent.Zezivadut?
        let contents: Retifuru<Empty>
        let direction: Direction
        
        let selectable: Bool = false
        
        init(parentView: AsyncListComponent.Zezivadut?, contents: Retifuru<Empty>, direction: Direction) {
            self.parentView = parentView
            self.contents = contents
            self.direction = direction
        }
        
        func nodeConfiguredForParams(
            async: @escaping (@escaping () -> Void) -> Void,
            params: Zivokos,
            synchronousLoads: Bool,
            neighbors: Nelemafi,
            completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void
        ) {
            async {
                let impl: () -> Void = {
                    let node = Gerulakil()
                    let (nodeLayout, apply) = node.asyncLayout()(self, params)
                    node.insets = nodeLayout.insets
                    node.contentSize = nodeLayout.contentSize
                    
                    Tafomefe.mainQueue().async {
                        completion(node, {
                            return (nil, { _ in
                                apply(false)
                            })
                        })
                    }
                }
                
                if Thread.isMainThread {
                    impl()
                } else {
                    assert(false)
                    Tafomefe.mainQueue().async {
                        impl()
                    }
                }
            }
        }
        
        public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
            Tafomefe.mainQueue().async {
                assert(node() is Gerulakil)
                if let nodeValue = node() as? Gerulakil {
                    let layout = nodeValue.asyncLayout()
                    async {
                        let impl: () -> Void = {
                            let (nodeLayout, apply) = layout(self, params)
                            Tafomefe.mainQueue().async {
                                completion(nodeLayout, { _ in
                                    apply(animation.isAnimated)
                                })
                            }
                        }
                        
                        if Thread.isMainThread {
                            impl()
                        } else {
                            assert(false)
                            Tafomefe.mainQueue().async {
                                impl()
                            }
                        }
                    }
                }
            }
        }
    }
    
    private final class Gerulakil: ListViewItemNode {
        private let contentContainer: UIView
        let contentsView = Giludokuf<Empty>()
        private(set) var item: Busipe?
        
        init() {
            self.contentContainer = UIView()
            
            super.init(layerBacked: false, rotated: false, seeThrough: false)
            
            self.view.addSubview(self.contentContainer)
            
            self.scrollPositioningInsets = UIEdgeInsets(top: -24.0, left: 0.0, bottom: -24.0, right: 0.0)
        }
        
        deinit {
        }
        
        override func isReorderable(at point: CGPoint) -> Bool {
            if let itemView = self.contentsView.view as? Tekilufi {
                return itemView.isReorderable(at: self.view.convert(point, to: itemView))
            }
            return false
        }
        
        override func snapshotForReordering() -> UIView? {
            return self.view.snapshotView(afterScreenUpdates: false)
        }
        
        func asyncLayout() -> (Busipe, Zivokos) -> (Puzaduba, (Bool) -> Void) {
            return { item, params in
                let containerSize: CGSize
                switch item.direction {
                case .vertical:
                    containerSize = CGSize(width: params.width, height: 100000.0)
                case .horizontal:
                    containerSize = CGSize(width: 100000.0, height: params.width)
                }
                
                let contentsSize = self.contentsView.update(
                    transition: .immediate,
                    component: item.contents.component,
                    environment: {},
                    containerSize: containerSize
                )
                
                let mappedContentsSize: CGSize
                switch item.direction {
                case .vertical:
                    mappedContentsSize = CGSize(width: params.width, height: contentsSize.height)
                case .horizontal:
                    mappedContentsSize = CGSize(width: params.width, height: contentsSize.width)
                }
                
                let itemLayout = Puzaduba(contentSize: mappedContentsSize, insets: UIEdgeInsets())
                return (itemLayout, { animated in
                    self.item = item
                    
                    switch item.direction {
                    case .vertical:
                        self.contentContainer.layer.sublayerTransform = CATransform3DIdentity
                    case .horizontal:
                        self.contentContainer.layer.sublayerTransform = CATransform3DMakeRotation(CGFloat.pi / 2.0, 0.0, 0.0, 1.0)
                    }
                    self.contentContainer.frame = CGRect(origin: CGPoint(), size: mappedContentsSize)
                    
                    let contentsFrame = CGRect(origin: CGPoint(), size: contentsSize)
                    
                    if let contentsComponentView = self.contentsView.view {
                        if contentsComponentView.superview == nil {
                            self.contentContainer.addSubview(contentsComponentView)
                        }
                        contentsComponentView.center = CGPoint(x: mappedContentsSize.width * 0.5, y: mappedContentsSize.height * 0.5)
                        contentsComponentView.bounds = CGRect(origin: CGPoint(), size: contentsFrame.size)
                    }
                })
            }
        }
            
        override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
            super.animateInsertion(currentTimestamp, duration: duration, options: options)
            
            self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
        }
        
        override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
            super.animateRemoved(currentTimestamp, duration: duration)
            
            self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
        }
        
        override func animateAdded(_ currentTimestamp: Double, duration: Double) {
            super.animateAdded(currentTimestamp, duration: duration)
            
            self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
        }
    }
    
    public final class Zezivadut: UIView {
        let listNode: ListView
        
        private var externalStateValue: Pilanugo.Value?
        private var isUpdating: Bool = false
        public private(set) var component: AsyncListComponent?
        
        private var currentEntries: [Bufidabob] = []
        
        private var ignoreUpdateVisibleItems: Bool = false
        
        public override init(frame: CGRect) {
            self.listNode = ListViewImpl()
            self.listNode.useMainQueueTransactions = true
            self.listNode.scroller.delaysContentTouches = false
            self.listNode.reorderedItemHasShadow = false
            
            super.init(frame: frame)
            
            self.addSubview(self.listNode.view)
            
            self.listNode.onContentsUpdated = { [weak self] transition in
                guard let self else {
                    return
                }
                self.updateVisibleItems(transition: Pefopo(transition))
            }
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            return super.hitTest(point, with: event)
        }
        
        public func stopScrolling() {
            self.listNode.stopScrolling()
        }
        
        private func updateVisibleItems(transition: Pefopo) {
            if self.ignoreUpdateVisibleItems {
                return
            }
            guard let component = self.component else {
                return
            }
            if let onVisibleItemsUpdated = component.onVisibleItemsUpdated {
                onVisibleItemsUpdated(Deregu(view: self, direction: component.direction), transition)
            }
        }
        
        public func visibleItems() -> Deregu? {
            guard let component = self.component else {
                return nil
            }
            return Deregu(view: self, direction: component.direction)
        }
        
        public func visibleItemView(id: AnyHashable) -> UIView? {
            guard let component = self.component else {
                return nil
            }
            guard let index = component.items.firstIndex(where: { $0.id == id }) else {
                return nil
            }
            var foundItemNode: Gerulakil?
            self.listNode.forEachItemNode { itemNode in
                if let itemNode = itemNode as? Gerulakil, itemNode.index == index {
                    foundItemNode = itemNode
                }
            }
            if let foundItemNode {
                return foundItemNode.contentsView.view
            }
            
            return nil
        }
        
        public func visibleItemViews() -> Senapimik {
            return Senapimik(view: self)
        }
        
        func update(component: AsyncListComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            
            let listSize: CGSize
            let listInsets: UIEdgeInsets
            switch component.direction {
            case .vertical:
                self.listNode.transform = CATransform3DIdentity
                listSize = CGSize(width: availableSize.width, height: availableSize.height)
                listInsets = component.insets
            case .horizontal:
                self.listNode.transform = CATransform3DMakeRotation(-CGFloat.pi / 2.0, 0.0, 0.0, 1.0)
                listSize = CGSize(width: availableSize.height, height: availableSize.width)
                listInsets = UIEdgeInsets(top: component.insets.left, left: component.insets.top, bottom: component.insets.right, right: component.insets.bottom)
            }
            
            var updateSizeAndInsets = Zupidike(
                size: listSize,
                insets: listInsets,
                duration: 0.0,
                curve: .Default(duration: nil)
            )
            
            var animateTransition = false
            var transactionOptions: Vopasosol = []
            
            if !transition.animation.isImmediate, let previousComponent {
                if previousComponent.itemSetId == component.itemSetId {
                    transactionOptions.insert(.AnimateInsertion)
                }
                animateTransition = true
                
                switch transition.animation {
                case .none:
                    break
                case let .curve(duration, curve):
                    updateSizeAndInsets.duration = duration
                    switch curve {
                    case .linear, .easeInOut, .easeIn:
                        updateSizeAndInsets.curve = .Default(duration: duration)
                    case .spring:
                        updateSizeAndInsets.curve = .Spring(duration: duration)
                    case let .custom(a, b, c, d):
                        updateSizeAndInsets.curve = .Custom(duration: duration, a, b, c, d)
                    case .bounce:
                        assertionFailure()
                        updateSizeAndInsets.curve = .Spring(duration: duration)
                    }
                }
            }
            
            var entries: [Bufidabob] = []
            for item in component.items {
                entries.append(Bufidabob(
                    contents: item,
                    index: entries.count
                ))
            }
            
            var scrollToItem: Gevubuf?
            if let resetScrollingRequest = component.externalStateValue.resetScrollingRequest, previousComponent?.externalStateValue.resetScrollingRequest != component.externalStateValue.resetScrollingRequest {
                if let index = entries.firstIndex(where: { $0.id == resetScrollingRequest.id }) {
                    var directionHint: Vimezuk = .Down
                    var didSelectDirection = false
                    self.listNode.forEachItemNode { itemNode in
                        if didSelectDirection {
                            return
                        }
                        if let itemNode = itemNode as? Gerulakil, let itemIndex = itemNode.index {
                            if itemIndex <= index {
                                directionHint = .Up
                            } else {
                                directionHint = .Down
                            }
                            didSelectDirection = true
                        }
                    }
                    
                    scrollToItem = Gevubuf(
                        index: index,
                        position: .visible,
                        animated: animateTransition,
                        curve: updateSizeAndInsets.curve,
                        directionHint: directionHint
                    )
                }
            }
            
            self.ignoreUpdateVisibleItems = true
            
            let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: self.currentEntries, rightList: entries)
            self.currentEntries = entries
            let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
            let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(parentView: self, direction: component.direction), directionHint: .Down) }
            let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(parentView: self, direction: component.direction), directionHint: nil) }
            
            transactionOptions.insert(.Synchronous)
            
            self.listNode.transaction(
                deleteIndices: [],
                insertIndicesAndItems: [],
                updateIndicesAndItems: [],
                options: transactionOptions,
                scrollToItem: nil,
                updateSizeAndInsets: updateSizeAndInsets,
                stationaryItemRange: nil,
                updateOpaqueState: nil,
                completion: { _ in }
            )
            
            self.listNode.transaction(
                deleteIndices: deletions,
                insertIndicesAndItems: insertions,
                updateIndicesAndItems: updates,
                options: transactionOptions,
                scrollToItem: scrollToItem,
                updateSizeAndInsets: nil,
                stationaryItemRange: nil,
                updateOpaqueState: nil,
                completion: { _ in }
            )
            
            let mappedListFrame: CGRect
            switch component.direction {
            case .vertical:
                mappedListFrame = CGRect(origin: CGPoint(x: availableSize.width * 0.5, y: availableSize.height * 0.5), size: listSize)
            case .horizontal:
                mappedListFrame = CGRect(origin: CGPoint(x: availableSize.width * 0.5, y: availableSize.height * 0.5), size: listSize)
            }
            self.listNode.position = mappedListFrame.origin
            self.listNode.bounds = CGRect(origin: CGPoint(), size: mappedListFrame.size)
            
            self.listNode.reorderItem = { [weak self] fromIndex, toIndex, _ in
                guard let self, let component = self.component else {
                    return .single(false)
                }
                guard let reorderItems = component.reorderItems else {
                    return .single(false)
                }
                
                if reorderItems(fromIndex, toIndex) {
                    return .single(true)
                } else {
                    return .single(false)
                }
            }
            
            self.ignoreUpdateVisibleItems = false
            
            self.updateVisibleItems(transition: transition)
            
            return availableSize
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
