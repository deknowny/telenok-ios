import Foundation
import UIKit
import Gitatodin
import TlkCanvas
import TlkLook
import Ludamepim
import Pebivizot
import TlkAccountHub

final class Dupana: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    public final class Zepikok: Equatable {
        let id: AnyHashable
        let subject: GiftViewScreen.Subject
        
        public init(id: AnyHashable, subject: GiftViewScreen.Subject) {
            self.id = id
            self.subject = subject
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.id != rhs.id {
                return false
            }
            if lhs.subject != rhs.subject {
                return false
            }
            
            return true
        }
    }
    
    let context: AccountContext
    let items: [Zepikok]
    let index: Int
    let itemSpacing: CGFloat
    let isSwitching: Bool
    let updated: (CGFloat, Int) -> Void
    
    public init(
        context: AccountContext,
        items: [Zepikok],
        index: Int = 0,
        itemSpacing: CGFloat = 0.0,
        isSwitching: Bool = false,
        updated: @escaping (CGFloat, Int) -> Void
    ) {
        self.context = context
        self.items = items
        self.index = index
        self.itemSpacing = itemSpacing
        self.isSwitching = isSwitching
        self.updated = updated
    }
    
    public static func ==(lhs: Dupana, rhs: Dupana) -> Bool {
        if lhs.items != rhs.items {
            return false
        }
        if lhs.index != rhs.index {
            return false
        }
        if lhs.itemSpacing != rhs.itemSpacing {
            return false
        }
        if lhs.isSwitching != rhs.isSwitching {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate {
        private let dimView: UIView
        private let scrollView: UIScrollView
        private var itemViews: [AnyHashable: Fusiri<EnvironmentType>] = [:]
        
        private var component: Dupana?
        private var environment: Environment<EnvironmentType>?
        
        override init(frame: CGRect) {
            self.dimView = UIView()
            self.dimView.backgroundColor = UIColor(white: 0.0, alpha: 0.4)
            
            self.scrollView = UIScrollView(frame: frame)
            self.scrollView.clipsToBounds = true
            self.scrollView.isPagingEnabled = true
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.alwaysBounceHorizontal = false
            self.scrollView.bounces = false
            self.scrollView.layer.cornerRadius = 10.0
            if #available(iOSApplicationExtension 11.0, iOS 11.0, *) {
                self.scrollView.contentInsetAdjustmentBehavior = .never
            }
            
            super.init(frame: frame)
            
            self.addSubview(self.dimView)
            
            self.scrollView.delegate = self
            self.addSubview(self.scrollView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private func animateIn() {
            self.dimView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
            
        }
        
        private func animateOut() {
            self.dimView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false)
        }
        
        private var isSwiping: Bool = false
        private var lastScrollTime: TimeInterval = 0
        private let swipeInactiveThreshold: TimeInterval = 0.5
            
        public func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
            self.isSwiping = true
            self.lastScrollTime = CACurrentMediaTime()
        }
        
        public func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
            if !decelerate {
                self.isSwiping = false
                self.scheduleInactiveItemsCleanup()
            }
        }
        
        public func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
            self.isSwiping = false
            self.scheduleInactiveItemsCleanup()
        }
        
        private func scheduleInactiveItemsCleanup() {
            DispatchQueue.main.asyncAfter(deadline: .now() + self.swipeInactiveThreshold + 0.05, execute: { [weak self] in
                guard let self, let component = self.component, let environment = self.environment, !self.isUpdating, !self.isSwiping else {
                    return
                }
                guard CACurrentMediaTime() - self.lastScrollTime >= self.swipeInactiveThreshold else {
                    return
                }
                let _ = self.update(component: component, availableSize: self.bounds.size, environment: environment, transition: .immediate)
            })
        }
        
        var centeredItemView: Fusiri<EnvironmentType>? {
            guard let component = self.component, !component.items.isEmpty else {
                return nil
            }
            let pageWidth = self.bounds.width + component.itemSpacing * 2.0
            guard pageWidth > 0.0 else {
                return nil
            }
            let index = max(0, min(component.items.count - 1, Int(round(self.scrollView.contentOffset.x / pageWidth))))
            return self.itemViews[component.items[index].id]
        }
        
        private var currentItemWidth: CGFloat?
        
        private var ignoreContentOffsetChange = false
        public func scrollViewDidScroll(_ scrollView: UIScrollView) {
            guard let component = self.component, let environment = self.environment, !self.ignoreContentOffsetChange && !self.isUpdating else {
                return
            }
            
            if self.isSwiping {
                self.lastScrollTime = CACurrentMediaTime()
            }

            self.ignoreContentOffsetChange = true
            let _ = self.update(component: component, availableSize: self.bounds.size, environment: environment, transition: .immediate)
            component.updated(self.scrollView.contentOffset.x / (self.scrollView.contentSize.width - self.scrollView.frame.width), component.items.count)
            self.ignoreContentOffsetChange = false
        }
        
        private var previousIsDisplaying: Bool = false
        
        private var isUpdating = true
        func update(component: Dupana, availableSize: CGSize, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            transition.setFrame(view: self.dimView, frame: CGRect(origin: CGPoint(), size: availableSize), completion: nil)
            
            var validIds: [AnyHashable] = []
            
            let previousComponent = self.component
            self.component = component
            self.environment = environment
            
            var countDecreased = false
            if let previousComponent, previousComponent.items.count != component.items.count {
                countDecreased = true
            }
            let firstTime = self.itemViews.isEmpty || countDecreased
            
            let itemWidth = availableSize.width
            
            var preservedPageIndex: Int?
            if !firstTime, let currentItemWidth = self.currentItemWidth, currentItemWidth != itemWidth, currentItemWidth > 0.0 {
                let pageIndex = Int(round(self.scrollView.contentOffset.x / (currentItemWidth + component.itemSpacing * 2.0)))
                preservedPageIndex = max(0, min(component.items.count - 1, pageIndex))
            }
            self.currentItemWidth = itemWidth
            
            let totalWidth = itemWidth * CGFloat(component.items.count) + component.itemSpacing * 2.0 * CGFloat(max(0, component.items.count))
                    
            let contentSize = CGSize(width: totalWidth, height: availableSize.height)
            if self.scrollView.contentSize != contentSize {
                self.scrollView.contentSize = contentSize
            }
            let scrollFrame = CGRect(origin: CGPoint(x: -component.itemSpacing / 2.0, y: 0.0), size: CGSize(width: availableSize.width + component.itemSpacing * 2.0, height: availableSize.height))
            if self.scrollView.frame != scrollFrame {
                self.scrollView.frame = scrollFrame
            }
            
            if let preservedPageIndex {
                self.scrollView.contentOffset = CGPoint(x: CGFloat(preservedPageIndex) * (itemWidth + component.itemSpacing * 2.0), y: 0.0)
            }
            
            if firstTime {
                let initialOffset = CGFloat(component.index) * (itemWidth + component.itemSpacing * 2.0)
                self.scrollView.contentOffset = CGPoint(x: initialOffset, y: 0.0)
                
                var position: CGFloat
                if self.scrollView.contentSize.width > self.scrollView.frame.width {
                    position = self.scrollView.contentOffset.x / (self.scrollView.contentSize.width - self.scrollView.frame.width)
                } else {
                    position = 0.0
                }
                component.updated(position, component.items.count)
            }
            let viewportCenter = self.scrollView.contentOffset.x + availableSize.width * 0.5
            
            let currentTime = CACurrentMediaTime()
            let isSwipingActive = self.isSwiping || (currentTime - self.lastScrollTime < self.swipeInactiveThreshold)
            
            var i = 0
            for item in component.items {
                let itemOriginX = component.itemSpacing * 0.5 + (itemWidth + component.itemSpacing * 2.0) * CGFloat(i)
                let itemFrame = CGRect(origin: CGPoint(x: itemOriginX, y: 0.0), size: CGSize(width: itemWidth, height: availableSize.height))
                
                let centerDelta = itemFrame.midX - viewportCenter
                let position = centerDelta / (availableSize.width * 0.75)
                
                i += 1
                
                if !isSwipingActive && abs(position) > 0.5 {
                    continue
                } else if isSwipingActive && abs(position) > 1.5 {
                    continue
                }
                
                validIds.append(item.id)
                
                let itemView: Fusiri<EnvironmentType>
                var itemTransition = transition
                
                if let current = self.itemViews[item.id] {
                    itemView = current
                } else {
                    itemTransition = transition.withAnimation(.none)
                    itemView = Fusiri<EnvironmentType>()
                    self.itemViews[item.id] = itemView
                    
                    self.scrollView.addSubview(itemView)
                }
                                
                let environment = environment[EnvironmentType.self]
                
                let _ = itemView.update(
                    transition: itemTransition,
                    component: Komitema(Pafogi(
                        context: component.context,
                        subject: item.subject
                    )),
                    environment: { environment },
                    containerSize: availableSize
                )
                
                itemView.frame = itemFrame
            }
            
            var animateTransitionMovement = false
            var removeIds: [AnyHashable] = []
            for (id, itemView) in self.itemViews {
                if !validIds.contains(id) {
                    removeIds.append(id)
                    if countDecreased && !transition.animation.isImmediate {
                        self.addSubview(itemView)
                        itemView.center = CGPoint(x: self.scrollView.frame.width / 2.0 - component.itemSpacing, y: self.scrollView.frame.height / 2.0)
                        transition.setPosition(view: itemView, position: CGPoint(x: itemView.center.x - itemView.frame.width, y: itemView.center.y), completion: { _ in
                            itemView.removeFromSuperview()
                        })
                        animateTransitionMovement = true
                    } else {
                        itemView.removeFromSuperview()
                    }
                }
            }
            for id in removeIds {
                self.itemViews.removeValue(forKey: id)
            }
            
            if animateTransitionMovement {
                transition.animatePosition(view: self.scrollView, from: CGPoint(x: self.scrollView.frame.width, y: 0.0), to: .zero, additive: true)
            }
            
            let viewEnvironment = environment[Sadubeg.Environment.self].value
            if let _ = transition.userData(Sadubeg.Lovelugi.self) {
                self.animateIn()
            } else if self.previousIsDisplaying, let _ = transition.userData(Sadubeg.Pelatem.self) {
                self.animateOut()
            }
            self.previousIsDisplaying = viewEnvironment.isVisible
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, environment: environment, transition: transition)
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
