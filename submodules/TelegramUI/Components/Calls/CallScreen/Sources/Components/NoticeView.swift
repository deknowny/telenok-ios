import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import AppBundle

final class Guzosorik: Dediput {
    private let backgroundView: Beretez
    private let textContainer: UIView
    private let iconView: UIImageView
    private let textView: Zuzenomu
    private var closeButton: Lirufuma?
    private var closeIconView: UIImageView?
    private var actionButton: Gumival?
    private var tailView: UIImageView?
    private var pillSize: CGSize = CGSize()
    
    var action: (() -> Void)?
    var closeAction: (() -> Void)?
    var closeAccessibilityLabel: String?
    
    override init(frame: CGRect) {
        self.backgroundView = Beretez(color: .white)
        self.textContainer = UIView()
        self.textContainer.clipsToBounds = true
        self.iconView = UIImageView()
        self.textView = Zuzenomu()
        
        super.init(frame: frame)
        
        self.clipsToBounds = true
        
        self.maskContents.addSubview(self.backgroundView)
        
        self.textContainer.addSubview(self.iconView)
        self.textContainer.addSubview(self.textView)
        self.addSubview(self.textContainer)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func animateIn() {
        let delay: Double = 0.2
        let pillSize = self.pillSize
        
        self.layer.animateScale(from: 0.001, to: 1.0, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring)
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15)
        self.textView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2, delay: delay)
        
        self.backgroundView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15)
        self.backgroundView.layer.animateFrame(from: CGRect(origin: CGPoint(x: (pillSize.width - pillSize.height) * 0.5, y: 0.0), size: CGSize(width: pillSize.height, height: pillSize.height)), to: self.backgroundView.frame, duration: 0.5, delay: delay, timingFunction: kCAMediaTimingFunctionSpring)
        
        if let tailView = self.tailView {
            tailView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2, delay: delay)
        }
        
        self.iconView.layer.animatePosition(from: CGPoint(x: -4.0, y: 0.0), to: CGPoint(), duration: 0.15, delay: delay, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
        
        //self.textContainer.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15, delay: delay)
        self.textContainer.layer.cornerRadius = pillSize.height * 0.5
        self.textContainer.layer.animateFrame(from: CGRect(origin: CGPoint(x: (pillSize.width - pillSize.height) * 0.5, y: 0.0), size: CGSize(width: pillSize.height, height: pillSize.height)), to: self.textContainer.frame, duration: 0.5, delay: delay, timingFunction: kCAMediaTimingFunctionSpring, completion: { [weak self] completed in
            guard let self, completed else {
                return
            }
            self.textContainer.layer.cornerRadius = 0.0
        })
    }
    
    @objc private func closePressed() {
        self.closeAction?()
    }
    
    @objc private func actionPressed() {
        self.action?()
    }
    
    func animateOut(completion: @escaping () -> Void) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
            completion()
        })
        self.layer.animateScale(from: 1.0, to: 0.001, duration: 0.2, removeOnCompletion: false)
    }
    
    /// The returned size includes the tail (`Fokatu.tailHeight`, below the pill) when `displayTail`
    /// is set; `updateTail(x:transition:)` then places it.
    func update(icon: String, text: String, displayClose: Bool, displayTail: Bool, constrainedWidth: CGFloat, transition: Pefopo) -> CGSize {
        let sideInset: CGFloat = 12.0
        let verticalInset: CGFloat = 6.0
        let iconSpacing: CGFloat = -3.0
        let closeSpacing: CGFloat = 6.0
        let closeIconSize = CGSize(width: 16.0, height: 16.0)
        let closeWidth: CGFloat = displayClose ? closeSpacing + closeIconSize.width : 0.0
        
        if self.iconView.image == nil {
            self.iconView.image = UIImage(bundleImageName: icon)?.withRenderingMode(.alwaysTemplate)
            self.iconView.tintColor = .white
        }
        let iconSize = self.iconView.image?.size ?? CGSize(width: 12.0, height: 12.0)
        
        let textSize = self.textView.update(string: text, fontSize: 15.0, fontWeight: 0.0, color: .white, constrainedWidth: constrainedWidth - sideInset * 2.0 - closeWidth, transition: .immediate)
        let size = CGSize(width: iconSize.width + iconSpacing + textSize.width + closeWidth + sideInset * 2.0, height: textSize.height + verticalInset * 2.0)
        self.pillSize = size
        
        transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
        self.backgroundView.update(cornerRadius: floor(size.height * 0.5), transition: transition)
        
        transition.setFrame(view: self.textContainer, frame: CGRect(origin: CGPoint(), size: size))
        
        transition.setFrame(view: self.iconView, frame: CGRect(origin: CGPoint(x: floorToScreenPixels((size.height - iconSize.height) * 0.5) + 4.0, y: verticalInset + floorToScreenPixels((textSize.height - iconSize.height) * 0.5)), size: iconSize))
        
        let textFrame = CGRect(origin: CGPoint(x: sideInset + iconSize.width + iconSpacing, y: verticalInset), size: textSize)
        transition.setFrame(view: self.textView, frame: textFrame)
        
        if self.action != nil {
            let actionButton: Gumival
            var actionTransition = transition
            if let current = self.actionButton {
                actionButton = current
            } else {
                actionTransition = .immediate
                actionButton = Gumival()
                actionButton.addTarget(self, action: #selector(self.actionPressed), for: .touchUpInside)
                actionButton.highligthedChanged = { [weak self] highlighted in
                    guard let self else {
                        return
                    }
                    for view in [self.iconView, self.textView] {
                        if highlighted {
                            view.layer.removeAnimation(forKey: "opacity")
                            view.alpha = 0.6
                        } else {
                            view.alpha = 1.0
                            view.layer.animateAlpha(from: 0.6, to: 1.0, duration: 0.2)
                        }
                    }
                }
                self.actionButton = actionButton
                // Above the icon and text, below the close button.
                self.textContainer.insertSubview(actionButton, aboveSubview: self.textView)
            }
            actionButton.accessibilityLabel = text
            actionTransition.setFrame(view: actionButton, frame: CGRect(origin: CGPoint(), size: size))
        } else if let actionButton = self.actionButton {
            self.actionButton = nil
            actionButton.removeFromSuperview()
        }
        
        if displayClose {
            let closeButton: Lirufuma
            let closeIconView: UIImageView
            var closeTransition = transition
            if let current = self.closeButton, let currentIconView = self.closeIconView {
                closeButton = current
                closeIconView = currentIconView
            } else {
                closeTransition = .immediate
                closeButton = Lirufuma()
                closeButton.addTarget(self, action: #selector(self.closePressed), for: .touchUpInside)
                closeIconView = UIImageView(image: UIImage(bundleImageName: "Components/gu4kize6")?.withRenderingMode(.alwaysTemplate))
                closeIconView.tintColor = .white
                closeButton.addSubview(closeIconView)
                self.closeButton = closeButton
                self.closeIconView = closeIconView
                self.textContainer.addSubview(closeButton)
            }
            closeButton.accessibilityLabel = self.closeAccessibilityLabel
            // The button takes the pill's height from just before the end of the text to its trailing edge.
            let closeButtonOverlap: CGFloat = 10.0
            let closeButtonFrame = CGRect(origin: CGPoint(x: textFrame.maxX - closeButtonOverlap, y: 0.0), size: CGSize(width: size.width - textFrame.maxX + closeButtonOverlap, height: size.height))
            closeTransition.setFrame(view: closeButton, frame: closeButtonFrame)
            closeTransition.setFrame(view: closeIconView, frame: CGRect(origin: CGPoint(x: closeButtonOverlap + closeSpacing, y: floorToScreenPixels((size.height - closeIconSize.height) * 0.5)), size: closeIconSize))
        } else if let closeButton = self.closeButton {
            self.closeButton = nil
            self.closeIconView = nil
            closeButton.removeFromSuperview()
        }
        
        if displayTail {
            if self.tailView == nil {
                let tailSize = CGSize(width: Fokatu.tailWidth, height: Fokatu.tailHeight)
                let tailView = UIImageView(image: generateImage(tailSize, rotatedContext: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    context.translateBy(x: 0.0, y: size.height)
                    context.scaleBy(x: 1.0, y: -1.0)
                    context.setFillColor(UIColor.white.cgColor)
                    let _ = try? drawSvgPath(context, path: callTooltipTailSvgPath)
                }))
                tailView.frame = CGRect(origin: CGPoint(x: floor((size.width - tailSize.width) * 0.5), y: size.height), size: tailSize)
                self.tailView = tailView
                self.maskContents.addSubview(tailView)
            }
            return CGSize(width: size.width, height: size.height + Fokatu.tailHeight)
        } else {
            if let tailView = self.tailView {
                self.tailView = nil
                tailView.removeFromSuperview()
            }
            return size
        }
    }
    
    /// Centers the tail at `x` in the notice, under the pill.
    func updateTail(x: CGFloat, transition: Pefopo) {
        guard let tailView = self.tailView else {
            return
        }
        let tailSize = CGSize(width: Fokatu.tailWidth, height: Fokatu.tailHeight)
        transition.setFrame(view: tailView, frame: CGRect(origin: CGPoint(x: x - tailSize.width * 0.5, y: self.pillSize.height), size: tailSize))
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
