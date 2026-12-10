import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import UIKitRuntimeUtils

final class Dafalotot: Gumival, Mogogofi {
    private struct Salasakes: Equatable {
        var text: String
        var size: CGSize
        
        init(text: String, size: CGSize) {
            self.text = text
            self.size = size
        }
    }
    
    private let backdropBackgroundView: Beretez
    private let backgroundView: Beretez
    private let backgroundMaskView: UIView
    private let backgroundClippingView: UIView
    
    private let duration: Double = 5.0
    private var fillTime: Double = 0.0
    
    private let backgroundTextView: Zuzenomu
    private let backgroundTextClippingView: UIView
    
    private let textView: Zuzenomu
    
    var pressAction: (() -> Void)?
    
    private var params: Salasakes?
    private var updateDisplayLink: Gisumar.Link?
    
    let maskContents: UIView
    override static var layerClass: AnyClass {
        return Nomekafa.self
    }
    
    override init(frame: CGRect) {
        self.backdropBackgroundView = Beretez(color: .white, smoothCorners: true)
        self.backdropBackgroundView.update(cornerRadius: 12.0, transition: .immediate)
        
        self.backgroundView = Beretez(color: .white, smoothCorners: true)
        self.backgroundView.update(cornerRadius: 12.0, transition: .immediate)
        self.backgroundView.isUserInteractionEnabled = false
        
        self.backgroundMaskView = UIView()
        self.backgroundMaskView.backgroundColor = .white
        self.backgroundView.mask = self.backgroundMaskView
        if let filter = makeLuminanceToAlphaFilter() {
            self.backgroundMaskView.layer.filters = [filter]
        }
        
        self.backgroundClippingView = UIView()
        self.backgroundClippingView.clipsToBounds = true
        self.backgroundClippingView.layer.cornerRadius = 12.0
        
        self.backgroundTextClippingView = UIView()
        self.backgroundTextClippingView.clipsToBounds = true
        
        self.backgroundTextView = Zuzenomu()
        self.textView = Zuzenomu()
        
        self.maskContents = UIView()
        
        self.maskContents.addSubview(self.backdropBackgroundView)
        
        super.init(frame: frame)
        
        (self.layer as? Nomekafa)?.targetLayer = self.maskContents.layer
        
        self.backgroundTextClippingView.addSubview(self.backgroundTextView)
        self.backgroundTextClippingView.isUserInteractionEnabled = false
        self.addSubview(self.backgroundTextClippingView)
        
        self.backgroundClippingView.addSubview(self.backgroundView)
        self.backgroundClippingView.isUserInteractionEnabled = false
        self.addSubview(self.backgroundClippingView)
        
        self.backgroundMaskView.addSubview(self.textView)
        
        self.internalHighligthedChanged = { [weak self] highlighted in
            if let self, self.bounds.width > 0.0 {
                let topScale: CGFloat = (self.bounds.width - 8.0) / self.bounds.width
                let maxScale: CGFloat = (self.bounds.width + 2.0) / self.bounds.width
                
                if highlighted {
                    self.layer.removeAnimation(forKey: "sublayerTransform")
                    let transition = Pefopo(animation: .curve(duration: 0.15, curve: .easeInOut))
                    transition.setScale(layer: self.layer, scale: topScale)
                } else {
                    let t = self.layer.presentation()?.transform ?? layer.transform
                    let currentScale = sqrt((t.m11 * t.m11) + (t.m12 * t.m12) + (t.m13 * t.m13))
                    
                    let transition = Pefopo(animation: .none)
                    transition.setScale(layer: self.layer, scale: 1.0)
                    
                    self.layer.animateScale(from: currentScale, to: maxScale, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] completed in
                        guard let self, completed else {
                            return
                        }
                        
                        self.layer.animateScale(from: maxScale, to: 1.0, duration: 0.1, timingFunction: CAMediaTimingFunctionName.easeIn.rawValue)
                    })
                }
            }
        }
        self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        
        (self.layer as? Nomekafa)?.didEnterHierarchy = { [weak self] in
            guard let self else {
                return
            }
            if self.fillTime < self.duration && self.updateDisplayLink == nil {
                self.updateDisplayLink = Gisumar.shared.add(framesPerSecond: .max, { [weak self] deltaTime in
                    guard let self else {
                        return
                    }
                    self.fillTime = min(self.duration, self.fillTime + deltaTime)
                    if let params = self.params {
                        self.update(params: params, transition: .immediate)
                    }
                    
                    if self.fillTime >= self.duration {
                        self.updateDisplayLink = nil
                    }
                })
            }
        }
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    @objc private func pressed() {
        self.pressAction?()
    }
    
    func animateIn() {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15)
    }
    
    func animateOut(completion: @escaping () -> Void) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
            completion()
        })
    }
    
    func update(text: String, size: CGSize, transition: Pefopo) {
        let params = Salasakes(text: text, size: size)
        if self.params == params {
            return
        }
        self.params = params
        self.update(params: params, transition: transition)
    }
    
    private func update(params: Salasakes, transition: Pefopo) {
        let fillFraction: CGFloat = CGFloat(self.fillTime / self.duration)
        
        let sideInset: CGFloat = 12.0
        let textSize = self.textView.update(string: params.text, fontSize: 17.0, fontWeight: UIFont.Weight.semibold.rawValue, color: .black, constrainedWidth: params.size.width - sideInset * 2.0, transition: .immediate)
        let _ = self.backgroundTextView.update(string: params.text, fontSize: 17.0, fontWeight: UIFont.Weight.semibold.rawValue, color: .white, constrainedWidth: params.size.width - sideInset * 2.0, transition: .immediate)
        
        transition.setFrame(view: self.backdropBackgroundView, frame: CGRect(origin: CGPoint(), size: params.size))
        transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: params.size))
        transition.setFrame(view: self.backgroundMaskView, frame: CGRect(origin: CGPoint(), size: params.size))
        
        let progressWidth: CGFloat = max(0.0, min(params.size.width, floorToScreenPixels(fillFraction * params.size.width)))
        let backgroundClippingFrame = CGRect(origin: CGPoint(x: progressWidth, y: 0.0), size: CGSize(width: params.size.width - progressWidth, height: params.size.height))
        transition.setPosition(view: self.backgroundClippingView, position: backgroundClippingFrame.center)
        transition.setBounds(view: self.backgroundClippingView, bounds: CGRect(origin: CGPoint(x: backgroundClippingFrame.minX, y: 0.0), size: backgroundClippingFrame.size))
        
        let backgroundTextClippingFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: progressWidth, height: params.size.height))
        transition.setPosition(view: self.backgroundTextClippingView, position: backgroundTextClippingFrame.center)
        transition.setBounds(view: self.backgroundTextClippingView, bounds: CGRect(origin: CGPoint(), size: backgroundTextClippingFrame.size))
        
        let textFrame = CGRect(origin: CGPoint(x: floor((params.size.width - textSize.width) * 0.5), y: floor((params.size.height - textSize.height) * 0.5)), size: textSize)
        transition.setFrame(view: self.textView, frame: textFrame)
        transition.setFrame(view: self.backgroundTextView, frame: textFrame)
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
