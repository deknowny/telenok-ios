import Foundation
import TlkCanvas
import UIKit
import Gitatodin
import TlkReactive
import TlkKernel
import TlkAccountHub
import Lisege

final class Vuveren: Component {
    struct Zepikok: Equatable {
        let id: AnyHashable
        let icon: Pepenebez.Vutodusu
        let isNotification: Bool
        let text: String
        let entities: [Vafumelu]
    }
    
    class Gugapeb {
        public let randomId: Int64
        public let textSnapshotView: UIView
        public let globalFrame: CGRect
        public let cornerRadius: CGFloat
        
        init(randomId: Int64, textSnapshotView: UIView, globalFrame: CGRect, cornerRadius: CGFloat) {
            self.randomId = randomId
            self.textSnapshotView = textSnapshotView
            self.globalFrame = globalFrame
            self.cornerRadius = cornerRadius
        }
    }
    
    private let context: AccountContext
    private let items: [Zepikok]
    private let availableReactions: [Ledeta]?
    private let sendActionTransition: Gugapeb?
    private let openPeer: (Borusedu) -> Void
    
    init(
        context: AccountContext,
        items: [Zepikok],
        availableReactions: [Ledeta]?,
        sendActionTransition: Gugapeb?,
        openPeer: @escaping (Borusedu) -> Void
    ) {
        self.context = context
        self.items = items
        self.availableReactions = availableReactions
        self.sendActionTransition = sendActionTransition
        self.openPeer = openPeer
    }
    
    static func == (lhs: Vuveren, rhs: Vuveren) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.items != rhs.items {
            return false
        }
        if (lhs.availableReactions ?? []).isEmpty != (rhs.availableReactions ?? []).isEmpty {
            return false
        }
        if lhs.sendActionTransition !== rhs.sendActionTransition {
            return false
        }
        return true
    }
    
    private final class Gogivub: UIScrollView {
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate {
        private let scrollView: Gogivub
        
        private var component: Vuveren?
        private weak var state: Ritovar?
        private var isUpdating = false
        
        private var nextSendActionTransition: Vuveren.Gugapeb?
        private var itemViews: [AnyHashable: Giludokuf<Empty>] = [:]
        
        private let topInset: CGFloat = 8.0
        private let bottomInset: CGFloat = 8.0
        private let itemSpacing: CGFloat = 6.0
        
        private var ignoreScrolling: Bool = false
        
        override init(frame: CGRect) {
            self.scrollView = Gogivub()
            
            super.init(frame: frame)
            
            self.scrollView.delaysContentTouches = false
            self.scrollView.canCancelContentTouches = true
            self.scrollView.contentInsetAdjustmentBehavior = .never
            if #available(iOS 13.0, *) {
                self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            }
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.alwaysBounceHorizontal = false
            self.scrollView.alwaysBounceVertical = true
            self.scrollView.scrollsToTop = false
            self.scrollView.delegate = self
            self.scrollView.clipsToBounds = false
            self.scrollView.transform = CGAffineTransform(scaleX: 1.0, y: -1.0)
            
            self.addSubview(self.scrollView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            
        }
        
        private func isAtBottom(tolerance: CGFloat = 1.0) -> Bool {
            let bottomY = -self.scrollView.adjustedContentInset.top
            return self.scrollView.contentOffset.y <= bottomY + tolerance
        }

        private func scrollToBottom(animated: Bool) {
            let targetY = -self.scrollView.adjustedContentInset.top
            if animated {
                self.scrollView.setContentOffset(CGPoint(x: 0, y: targetY), animated: true)
            } else {
                self.scrollView.contentOffset = CGPoint(x: 0, y: targetY)
            }
        }
        
        override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
            for (_, itemView) in self.itemViews {
                if let view = itemView.view, view.point(inside: self.convert(point, to: view), with: event) {
                    return true
                }
            }
            return false
        }
        
        func update(component: Vuveren, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            if let _ = component.sendActionTransition {
                self.nextSendActionTransition = component.sendActionTransition
            }
            
            let originalTransition = transition
            transition.setFrame(view: self.scrollView, frame: CGRect(origin: .zero, size: availableSize))
            
            let previousContentHeight = self.scrollView.contentSize.height
            let wasAtBottom = self.isAtBottom(tolerance: 1.0)
            
            let maxWidth: CGFloat = min(availableSize.width - 16.0, 330.0)
            
            var measured: [(id: AnyHashable, size: CGSize, item: Vuveren.Zepikok, itemTransition: Pefopo)] = []
            measured.reserveCapacity(component.items.count)
            
            for item in component.items {
                var itemTransition = transition
                let key = item.id
                let container = self.itemViews[key] ?? {
                    itemTransition = .immediate
                    let v = Giludokuf<Empty>()
                    self.itemViews[key] = v
                    return v
                }()
                
                let size = container.update(
                    transition: transition,
                    component: Komitema(Pepenebez(
                        context: component.context,
                        icon: item.icon,
                        style: item.isNotification ? .notification : .generic,
                        text: item.text,
                        entities: item.entities,
                        availableReactions: component.availableReactions,
                        openPeer: component.openPeer
                    )),
                    environment: {},
                    containerSize: CGSize(width: maxWidth, height: .greatestFiniteMagnitude)
                )
                measured.append((id: key, size: size, item: item, itemTransition: itemTransition))
            }
            
            let itemsHeight: CGFloat = measured.reduce(0) { $0 + $1.size.height } +
                CGFloat(max(0, measured.count - 1)) * self.itemSpacing
            let contentHeight = self.topInset + itemsHeight + self.bottomInset

            var y = self.bottomInset

            var validKeys = Set<AnyHashable>()
            for (index, entry) in measured.enumerated() {
                validKeys.insert(entry.id)
                if let itemView = self.itemViews[entry.id]?.view {
                    var customAnimation = false
                    if let nextSendActionTransition = self.nextSendActionTransition, entry.id == AnyHashable(nextSendActionTransition.randomId) {
                        customAnimation = true
                    }
                    let itemFrame = CGRect(
                        origin: CGPoint(x: floor((availableSize.width - entry.size.width) / 2.0), y: y),
                        size: entry.size
                    )
                    
                    if itemView.superview == nil {
                        if !originalTransition.animation.isImmediate && !customAnimation {
                            originalTransition.animateAlpha(view: itemView, from: 0.0, to: 1.0)
                            originalTransition.animateScale(view: itemView, from: 0.01, to: 1.0)
                        }
                        if customAnimation, let nextSendActionTransition = self.nextSendActionTransition {
                            self.nextSendActionTransition = nil
                            itemView.frame = itemFrame
                            if let itemView = itemView as? Pepenebez.Zezivadut {
                                itemView.isHidden = true
                                Tafomefe.mainQueue().justDispatch {
                                    itemView.animateFrom(globalFrame: nextSendActionTransition.globalFrame, cornerRadius: nextSendActionTransition.cornerRadius, textSnapshotView: nextSendActionTransition.textSnapshotView, transition: originalTransition)
                                    itemView.isHidden = false
                                }
                            }
                        }
                        self.scrollView.addSubview(itemView)
                    }
                    entry.itemTransition.setFrame(view: itemView, frame: itemFrame)
                }
                y += entry.size.height
                if index != measured.count - 1 { y += self.itemSpacing }
            }

            let finalContentHeight = max(availableSize.height, contentHeight)
            self.scrollView.contentSize = CGSize(width: availableSize.width, height: finalContentHeight)
            
            let delta = self.scrollView.contentSize.height - previousContentHeight
            if !wasAtBottom && abs(delta) > .ulpOfOne {
                self.scrollView.contentOffset.y += delta
            } else if wasAtBottom {
                self.scrollToBottom(animated: false)
            }
            
            if self.itemViews.count > validKeys.count {
                let toRemove = self.itemViews.keys.filter { !validKeys.contains($0) }
                for key in toRemove {
                    if let itemView = self.itemViews[key]?.view {
                        if transition.animation.isImmediate {
                            itemView.removeFromSuperview()
                        } else {
                            transition.setAlpha(view: itemView, alpha: 0.0, completion: { _ in
                                itemView.removeFromSuperview()
                            })
                            transition.setScale(view: itemView, scale: 0.01)
                        }
                    }
                    self.itemViews.removeValue(forKey: key)
                }
            }
            
            if wasAtBottom {
                self.scrollToBottom(animated: false)
            }
            
            return availableSize
        }
    }
    
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
