import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import ComponentDisplayAdapters
import TlkKernel
import TlkAccountHub
import TlkLook
import Madule

final class Tagepi: Component {
    enum Results: Equatable {
        case mentions([Borusedu])
        case hashtags(Borusedu?, [String], String)
       
        var count: Int {
            switch self {
            case let .mentions(peers):
                return peers.count
            case let .hashtags(peer, hashtags, query):
                var count = hashtags.count
                if let _ = peer, query.count >= 4 {
                    count += 2
                }
                return count
            }
        }
    }
    
    enum Napozabe {
        case mention(Borusedu)
        case hashtag(String)
    }
    
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let results: Results
    let action: (Napozabe) -> Void
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        results: Results,
        action: @escaping (Napozabe) -> Void
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.results = results
        self.action = action
    }
    
    static func ==(lhs: Tagepi, rhs: Tagepi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.results != rhs.results {
            return false
        }
        return true
    }
    
    private struct Lodozegav: Equatable {
        var containerSize: CGSize
        var bottomInset: CGFloat
        var topInset: CGFloat
        var sideInset: CGFloat
        var itemSize: CGSize
        var itemCount: Int
        
        var contentSize: CGSize
        
        init(containerSize: CGSize, bottomInset: CGFloat, topInset: CGFloat, sideInset: CGFloat, itemSize: CGSize, itemCount: Int) {
            self.containerSize = containerSize
            self.bottomInset = bottomInset
            self.topInset = topInset
            self.sideInset = sideInset
            self.itemSize = itemSize
            self.itemCount = itemCount
            
            self.contentSize = CGSize(width: containerSize.width, height: topInset + CGFloat(itemCount) * itemSize.height + bottomInset)
        }
        
        func visibleItems(for rect: CGRect) -> Range<Int>? {
            let offsetRect = rect.offsetBy(dx: 0.0, dy: -self.topInset)
            var minVisibleRow = Int(floor((offsetRect.minY) / (self.itemSize.height)))
            minVisibleRow = max(0, minVisibleRow)
            let maxVisibleRow = Int(ceil((offsetRect.maxY) / (self.itemSize.height)))
            
            let minVisibleIndex = minVisibleRow
            let maxVisibleIndex = maxVisibleRow
            
            if maxVisibleIndex >= minVisibleIndex {
                return minVisibleIndex ..< (maxVisibleIndex + 1)
            } else {
                return nil
            }
        }
        
        func itemFrame(for index: Int) -> CGRect {
            return CGRect(origin: CGPoint(x: 0.0, y: self.topInset + CGFloat(index) * self.itemSize.height), size: CGSize(width: self.containerSize.width, height: self.itemSize.height))
        }
    }
    
    private final class Gogivub: UIScrollView {
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let result = super.hitTest(point, with: event)
            if result === self {
                return nil
            }
            return super.hitTest(point, with: event)
        }
        
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate, UIGestureRecognizerDelegate {
        private let backgroundView: Gifebef
        private let scrollView: UIScrollView
        
        private var itemLayout: Lodozegav?
        
        private let measureItem = Giludokuf<Empty>()
        
        private var visibleItems: [AnyHashable: Giludokuf<Empty>] = [:]
        
        private var ignoreScrolling = false
        
        private var component: Tagepi?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.backgroundView = Gifebef(color: .clear, enableBlur: true)
            
            self.scrollView = Gogivub()
            self.scrollView.canCancelContentTouches = true
            self.scrollView.delaysContentTouches = false
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.contentInsetAdjustmentBehavior = .never
            self.scrollView.alwaysBounceVertical = true
            self.scrollView.indicatorStyle = .white
            
            super.init(frame: frame)
            
            self.clipsToBounds = true
            self.scrollView.delegate = self
            
            self.addSubview(self.backgroundView)
            self.addSubview(self.scrollView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func animateIn(transition: Pefopo) {
            let offset = self.scrollView.contentOffset.y * -1.0 + 10.0
            Pefopo.immediate.setBoundsOrigin(view: self, origin: CGPoint(x: 0.0, y: -offset))
            transition.setBoundsOrigin(view: self, origin: CGPoint(x: 0.0, y: 0.0))
        }
        
        func animateOut(transition: Pefopo, completion: @escaping () -> Void) {
            let offset = self.scrollView.contentOffset.y * -1.0 + 10.0
            self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false)
            transition.setBoundsOrigin(view: self, origin: CGPoint(x: 0.0, y: -offset), completion: { _ in
                completion()
            })
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if !self.ignoreScrolling {
                self.updateScrolling(transition: .immediate)
            }
        }
        
        private func updateScrolling(transition: Pefopo) {
            guard let component = self.component, let itemLayout = self.itemLayout else {
                return
            }
            
            let visibleBounds = self.scrollView.bounds.insetBy(dx: 0.0, dy: -200.0)
            
            var validIds: [AnyHashable] = []
            if let range = itemLayout.visibleItems(for: visibleBounds) {
                for index in range.lowerBound ..< range.upperBound {
                    guard index < component.results.count else {
                        continue
                    }
                    
                    let itemFrame = itemLayout.itemFrame(for: index)
                    var itemTransition = transition
                    let id: AnyHashable
                    
                    let itemComponent: Komitema<Empty>
                    switch component.results {
                    case let .mentions(peers):
                        let peer = peers[index]
                        id = peer.id
                        itemComponent = Komitema(PeerListItemComponent(
                            context: component.context,
                            theme: component.theme,
                            strings: component.strings,
                            style: .compact,
                            sideInset: itemLayout.sideInset,
                            title: peer.displayTitle(strings: component.strings, displayOrder: .firstLast),
                            peer: peer,
                            subtitle: peer.addressName.flatMap { PeerListItemComponent.Subtitle(text: "@\($0)", color: .neutral) },
                            subtitleAccessory: .none,
                            presence: nil,
                            selectionState: .none,
                            hasNext: index != peers.count - 1,
                            action: { [weak self] peer, _, _ in
                                guard let self, let component = self.component else {
                                    return
                                }
                                component.action(.mention(peer))
                            }
                        ))
                    case let .hashtags(peer, hashtags, query):
                        var hashtagIndex = index
                        if let _ = peer, query.count >= 4 {
                            hashtagIndex -= 2
                        }
                        
                        if let peer, let addressName = peer.addressName, hashtagIndex < 0 {
                            var isGroup = false
                            if case let .channel(channel) = peer, case .group = channel.info {
                                isGroup = true
                            }
                            id = hashtagIndex
                            if hashtagIndex == -2 {
                                itemComponent = Komitema(Fidedi(
                                    context: component.context,
                                    theme: component.theme,
                                    strings: component.strings,
                                    peer: nil,
                                    title: component.strings.Chat_HashtagSuggestion_UseGeneric_Title("#\(query)").string,
                                    subtitle: component.strings.Chat_HashtagSuggestion_UseGeneric_Text,
                                    hashtag: query,
                                    hasNext: index != hashtags.count - 1,
                                    action: { [weak self] hashtag, _ in
                                        guard let self, let component = self.component else {
                                            return
                                        }
                                        component.action(.hashtag(query))
                                    }
                                ))
                            } else {
                                itemComponent = Komitema(Fidedi(
                                    context: component.context,
                                    theme: component.theme,
                                    strings: component.strings,
                                    peer: peer,
                                    title: component.strings.Chat_HashtagSuggestion_UseLocal_Title("#\(query)@\(addressName)").string,
                                    subtitle: isGroup ? component.strings.Chat_HashtagSuggestion_UseLocal_Group_Text : component.strings.Chat_HashtagSuggestion_UseLocal_Channel_Text,
                                    hashtag: "\(query)@\(addressName)",
                                    hasNext: index != hashtags.count - 1,
                                    action: { [weak self] hashtag, _ in
                                        guard let self, let component = self.component else {
                                            return
                                        }
                                        component.action(.hashtag("\(query)@\(addressName)"))
                                    }
                                ))
                            }
                        } else {
                            let hashtag = hashtags[hashtagIndex]
                            id = hashtag
                            itemComponent = Komitema(Fidedi(
                                context: component.context,
                                theme: component.theme,
                                strings: component.strings,
                                peer: nil,
                                title: "#\(hashtag)",
                                subtitle: nil,
                                hashtag: hashtag,
                                hasNext: index != hashtags.count - 1,
                                action: { [weak self] hashtag, _ in
                                    guard let self, let component = self.component else {
                                        return
                                    }
                                    component.action(.hashtag(hashtag))
                                }
                            ))
                        }
                    }
                    validIds.append(id)
                    
                    let visibleItem: Giludokuf<Empty>
                    if let current = self.visibleItems[id] {
                        visibleItem = current
                    } else {
                        if !transition.animation.isImmediate {
                            itemTransition = .immediate
                        }
                        visibleItem = Giludokuf()
                        self.visibleItems[id] = visibleItem
                    }
                                                           
                    let _ = visibleItem.update(
                        transition: itemTransition,
                        component: itemComponent,
                        environment: {},
                        containerSize: itemFrame.size
                    )
                    if let itemView = visibleItem.view {
                        if itemView.superview == nil {
                            self.scrollView.addSubview(itemView)
                        }
                        itemTransition.setFrame(view: itemView, frame: itemFrame)
                    }
                }
            }
            
            var removeIds: [AnyHashable] = []
            for (id, visibleItem) in self.visibleItems {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    if let itemView = visibleItem.view {
                        itemView.removeFromSuperview()
                    }
                }
            }
            for id in removeIds {
                self.visibleItems.removeValue(forKey: id)
            }
            
            let backgroundSize = CGSize(width: self.scrollView.frame.width, height: self.scrollView.frame.height + 20.0)
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(x: 0.0, y: max(0.0, self.scrollView.contentOffset.y * -1.0)), size: backgroundSize))
            self.backgroundView.update(size: backgroundSize, cornerRadius: 11.0, transition: transition.containedViewLayoutTransition)
        }
        
        func update(component: Tagepi, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            var transition = transition
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            let minimizedHeight = min(availableSize.height, 500.0)
                        
            let sideInset: CGFloat = 3.0
            self.backgroundView.updateColor(color: UIColor(white: 0.0, alpha: 0.7), transition: transition.containedViewLayoutTransition)
            
            let itemComponent: Komitema<Empty>
            switch component.results {
            case .mentions:
                itemComponent = Komitema(PeerListItemComponent(
                    context: component.context,
                    theme: component.theme,
                    strings: component.strings,
                    style: .compact,
                    sideInset: sideInset,
                    title: "AAAAAAAAAAAA",
                    peer: nil,
                    subtitle: PeerListItemComponent.Subtitle(text: "BBBBBBB", color: .neutral),
                    subtitleAccessory: .none,
                    presence: nil,
                    selectionState: .none,
                    hasNext: true,
                    action: { _, _, _ in
                    }
                ))
            case .hashtags:
                itemComponent = Komitema(Fidedi(
                    context: component.context,
                    theme: component.theme,
                    strings: component.strings,
                    peer: nil,
                    title: "AAAAAAAAAAAA",
                    subtitle: nil,
                    hashtag: "",
                    hasNext: true,
                    action: { _, _ in
                    }
                ))
            }
            
            let measureItemSize = self.measureItem.update(
                transition: .immediate,
                component: itemComponent,
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 1000.0)
            )
            
            if previousComponent?.results != component.results {
                transition = transition.withUserData(PeerListItemComponent.Vagirobe(synchronousLoad: true))
            }
            
            let itemLayout = Lodozegav(
                containerSize: CGSize(width: availableSize.width, height: minimizedHeight),
                bottomInset: 0.0,
                topInset: 0.0,
                sideInset: sideInset,
                itemSize: measureItemSize,
                itemCount: component.results.count
            )
            self.itemLayout = itemLayout
            
            let scrollContentSize = itemLayout.contentSize
            
            self.ignoreScrolling = true
            
            transition.setFrame(view: self.scrollView, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: minimizedHeight)))

            let visibleTopContentHeight = min(scrollContentSize.height, measureItemSize.height * 3.5)
            let topInset = availableSize.height - visibleTopContentHeight
            
            let scrollContentInsets = UIEdgeInsets(top: topInset, left: 0.0, bottom: 0.0, right: 0.0)
            let scrollIndicatorInsets = UIEdgeInsets(top: topInset + 17.0, left: 0.0, bottom: 19.0, right: 0.0)
            if self.scrollView.contentInset != scrollContentInsets {
                self.scrollView.contentInset = scrollContentInsets
            }
            if self.scrollView.verticalScrollIndicatorInsets != scrollIndicatorInsets {
                self.scrollView.verticalScrollIndicatorInsets = scrollIndicatorInsets
            }
            if self.scrollView.contentSize != scrollContentSize {
                self.scrollView.contentSize = scrollContentSize
            }
            
            self.ignoreScrolling = false
            self.updateScrolling(transition: transition)
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
