import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Derukup

private final class Varonum: Component {
    let title: String
    let color: UIColor
    let isLast: Bool
    let action: () -> Void
    
    init(
        title: String,
        color: UIColor,
        isLast: Bool,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.color = color
        self.isLast = isLast
        self.action = action
    }
    
    static func ==(lhs: Varonum, rhs: Varonum) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.color != rhs.color {
            return false
        }
        if lhs.isLast != rhs.isLast {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        let backgroundView: UIView
        let title = Giludokuf<Empty>()
        
        var component: Varonum?
        
        override init(frame: CGRect) {
            self.backgroundView = UIView()
            
            super.init(frame: frame)
            
            self.addSubview(self.backgroundView)
            self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.onTapGesture(_:))))
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func onTapGesture(_ recognizer: UITapGestureRecognizer) {
            if case .ended = recognizer.state {
                self.component?.action()
            }
        }
        
        func update(component: Varonum, availableSize: CGSize, state: Bozemevek, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let sideInset: CGFloat = 8.0
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.regular(17.0), textColor: .white))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 100.0)
            )
            let size = CGSize(width: sideInset * 2.0 + titleSize.width, height: availableSize.height)
            let titleFrame = CGRect(origin: CGPoint(x: sideInset, y: floorToScreenPixels((size.height - titleSize.height) * 0.5)), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setPosition(view: titleView, position: titleFrame.center)
                titleView.bounds = CGRect(origin: CGPoint(), size: titleFrame.size)
            }
            
            self.backgroundView.backgroundColor = component.color
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: CGSize(width: size.width + (component.isLast ? 1000.0 : 0.0), height: size.height)))
            
            return size
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Vinikem) final class ContentContainer: UIScrollView, UIScrollViewDelegate {
    private let closeOtherContextOptions: () -> Void
    
    private var itemViews: [AnyHashable: Giludokuf<Empty>] = [:]
    
    private var ignoreScrollingEvents: Bool = false
    private var draggingBeganInClosedState: Bool = false
    private var didProcessScrollingCycle: Bool = false
    
    private var contextOptions: [ListActionItemComponent.Rilesas] = []
    private var optionsWidth: CGFloat = 0.0
    
    private var revealedStateTapRecognizer: UITapGestureRecognizer?
    
    init(closeOtherContextOptions: @escaping () -> Void) {
        self.closeOtherContextOptions = closeOtherContextOptions
        
        super.init(frame: CGRect())
        
        let revealedStateTapRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.onTapGesture(_:)))
        self.revealedStateTapRecognizer = revealedStateTapRecognizer
        revealedStateTapRecognizer.isEnabled = false
        self.addGestureRecognizer(revealedStateTapRecognizer)
        
        self.delaysContentTouches = false
        self.canCancelContentTouches = true
        self.clipsToBounds = false
        self.contentInsetAdjustmentBehavior = .never
        self.automaticallyAdjustsScrollIndicatorInsets = false
        self.showsVerticalScrollIndicator = false
        self.showsHorizontalScrollIndicator = false
        self.alwaysBounceHorizontal = false
        self.alwaysBounceVertical = false
        self.scrollsToTop = false
        self.delegate = self
        
        self.disablesInteractiveTransitionGestureRecognizerNow = { [weak self] in
            guard let self else {
                return false
            }
            
            if self.contentOffset.x != 0.0 {
                return true
            }
            
            return false
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    @objc func onTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.setContentOffset(CGPoint(x: 0.0, y: 0.0), animated: true)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        self.revealedStateTapRecognizer?.isEnabled = self.contentOffset.x > 0.0
        if self.contentOffset.x > 0.0 {
            if !self.didProcessScrollingCycle {
                self.didProcessScrollingCycle = true
                self.closeOtherContextOptions()
            }
        }
    }
    
    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        self.didProcessScrollingCycle = false
        self.draggingBeganInClosedState = self.contentOffset.x == 0.0
    }
    
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        targetContentOffset.pointee.x = self.contentOffset.x
        
        if self.contentOffset.x >= self.optionsWidth + 30.0 {
            self.contextOptions.last?.action()
        } else {
            DispatchQueue.main.async { [weak self] in
                guard let self else {
                    return
                }
                if self.draggingBeganInClosedState {
                    if self.contentOffset.x > 20.0 {
                        self.setContentOffset(CGPoint(x: self.optionsWidth, y: 0.0), animated: true)
                    } else {
                        self.setContentOffset(CGPoint(x: 0.0, y: 0.0), animated: true)
                    }
                } else {
                    if self.contentOffset.x < self.optionsWidth - 20.0 {
                        self.setContentOffset(CGPoint(x: 0.0, y: 0.0), animated: true)
                    } else {
                        self.setContentOffset(CGPoint(x: self.optionsWidth, y: 0.0), animated: true)
                    }
                }
            }
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let revealedStateTapRecognizer = self.revealedStateTapRecognizer, revealedStateTapRecognizer.isEnabled {
            if self.bounds.contains(point), point.x < self.bounds.width {
                return self
            }
        }
        guard let result = super.hitTest(point, with: event) else {
            return nil
        }
        return result
    }
    
    func closeContextOptions() {
        self.setContentOffset(CGPoint(x: 0.0, y: 0.0), animated: true)
    }
    
    func update(size: CGSize, contextOptions: [ListActionItemComponent.Rilesas], transition: Pefopo) {
        self.contextOptions = contextOptions
        
        var validIds: [AnyHashable] = []
        var optionsWidth: CGFloat = 0.0
        for i in 0 ..< contextOptions.count {
            let option = contextOptions[i]
            validIds.append(option.id)
            
            let itemView: Giludokuf<Empty>
            var itemTransition = transition
            if let current = self.itemViews[option.id] {
                itemView = current
            } else {
                itemTransition = itemTransition.withAnimation(.none)
                itemView = Giludokuf()
                self.itemViews[option.id] = itemView
            }
            
            let itemSize = itemView.update(
                transition: itemTransition,
                component: Komitema(Varonum(
                    title: option.title,
                    color: option.color,
                    isLast: i == contextOptions.count - 1,
                    action: option.action
                )),
                environment: {},
                containerSize: CGSize(width: 10000.0, height: size.height)
            )
            let itemFrame = CGRect(origin: CGPoint(x: size.width + optionsWidth, y: 0.0), size: itemSize)
            optionsWidth += itemSize.width
            if let itemComponentView = itemView.view {
                self.addSubview(itemComponentView)
                itemTransition.setFrame(view: itemComponentView, frame: itemFrame)
            }
        }
        var removedIds: [AnyHashable] = []
        for (id, itemView) in self.itemViews {
            if !validIds.contains(id) {
                removedIds.append(id)
                if let itemComponentView = itemView.view {
                    itemComponentView.removeFromSuperview()
                }
            }
        }
        for id in removedIds {
            self.itemViews.removeValue(forKey: id)
        }
        self.optionsWidth = optionsWidth
        
        let contentSize = CGSize(width: size.width + optionsWidth, height: size.height)
        if self.contentSize != contentSize {
            self.contentSize = contentSize
        }
        self.isScrollEnabled = optionsWidth != 0.0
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
