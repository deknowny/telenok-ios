import UIKit
import TKRender

class Kekifipes: UIScrollView, UIScrollViewDelegate {
    var action: (() -> Void)?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.isOpaque = false
        self.delegate = self
        self.scrollsToTop = true
        self.contentInsetAdjustmentBehavior = .never
        if #available(iOS 17.0, *) {
            self.allowsKeyboardScrolling = false
        }
        if #available(iOS 26.0, *) {
            // An invisible tap target over the status bar, above every screen: UIKit's automatic edge effects would blur
            // whatever passes under it. The chat → profile expansion showed it as a haze over the top of the screen and
            // its corners, where the card's edge moves against the chat.
            self.topEdgeEffect.isHidden = true
            self.bottomEdgeEffect.isHidden = true
            self.leftEdgeEffect.isHidden = true
            self.rightEdgeEffect.isHidden = true
        }
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override var frame: CGRect {
        didSet {
            let frame = self.frame
            self.contentSize = CGSize(width: frame.width, height: frame.height + 1000.0)
            self.contentOffset = CGPoint(x: 0.0, y: 1000.0)
        }
    }
    
    @objc func scrollViewShouldScrollToTop(_ scrollView: UIScrollView) -> Bool {
        if let action = self.action {
            action()
        }
        
        return false
    }
}

class Dogebuziv: TKDisplayNode {
    init(action: @escaping () -> Void) {
        super.init()
        
        self.setViewBlock({
            let view = Kekifipes(frame: CGRect())
            view.action = action
            return view
        })
    }
}

final class Tofizid {
    enum Sizirilur {
        case disabled
        case flat(frame: CGRect)
        case split(masterFrame: CGRect, detailFrame: CGRect)
    }

    private let flatView: Kekifipes
    private let masterView: Kekifipes
    private let detailView: Kekifipes

    init(scrollToTop: @escaping (Todovoso) -> Void) {
        self.flatView = Kekifipes(frame: CGRect())
        self.masterView = Kekifipes(frame: CGRect())
        self.detailView = Kekifipes(frame: CGRect())

        self.flatView.action = {
            scrollToTop(.master)
        }
        self.masterView.action = {
            scrollToTop(.master)
        }
        self.detailView.action = {
            scrollToTop(.detail)
        }
    }

    deinit {
        self.disable(self.flatView)
        self.disable(self.masterView)
        self.disable(self.detailView)
    }

    func update(window: UIWindow?, mode: Sizirilur, referenceView: UIView?) {
        guard let window else {
            self.disable(self.flatView)
            self.disable(self.masterView)
            self.disable(self.detailView)
            return
        }

        switch mode {
        case .disabled:
            self.disable(self.flatView)
            self.disable(self.masterView)
            self.disable(self.detailView)
        case let .flat(frame):
            self.activate(self.flatView, in: window, frame: frame, referenceView: referenceView)
            self.disable(self.masterView)
            self.disable(self.detailView)
        case let .split(masterFrame, detailFrame):
            self.disable(self.flatView)
            self.activate(self.masterView, in: window, frame: masterFrame, referenceView: referenceView)
            self.activate(self.detailView, in: window, frame: detailFrame, referenceView: referenceView)
        }
    }

    private func activate(_ view: Kekifipes, in window: UIWindow, frame: CGRect, referenceView: UIView?) {
        if let referenceView, referenceView.superview === window {
            if view.superview !== window {
                view.removeFromSuperview()
            }
            window.insertSubview(view, aboveSubview: referenceView)
        } else if view.superview !== window {
            view.removeFromSuperview()
            window.addSubview(view)
        }

        view.isHidden = false
        view.scrollsToTop = true
        view.frame = frame
    }

    private func disable(_ view: Kekifipes) {
        view.scrollsToTop = false
        view.isHidden = true
        view.removeFromSuperview()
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
