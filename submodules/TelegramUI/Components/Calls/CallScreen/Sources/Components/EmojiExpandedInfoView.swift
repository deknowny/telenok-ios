import Foundation
import UIKit
import TlkCanvas
import Gitatodin

final class Fagekorom: Dediput {
    private struct Salasakes: Equatable {
        var width: CGFloat
        
        init(width: CGFloat) {
            self.width = width
        }
    }
    
    private struct Sopokagir: Equatable {
        var params: Salasakes
        var size: CGSize
        
        init(params: Salasakes, size: CGSize) {
            self.params = params
            self.size = size
        }
    }
    
    private let title: String
    private let text: String
    
    private let backgroundView: UIImageView
    private let separatorLayer: Pevomuga
    
    private let titleView: Zuzenomu
    private let textView: Zuzenomu
    
    private let actionButton: Gumival
    private let actionTitleView: Zuzenomu
    
    private var currentLayout: Sopokagir?
    
    var closeAction: (() -> Void)?
    
    init(title: String, text: String) {
        self.title = title
        self.text = text
        
        self.backgroundView = UIImageView()
        let cornerRadius: CGFloat = 18.0
        let buttonHeight: CGFloat = 56.0
        self.backgroundView.image = generateImage(CGSize(width: cornerRadius * 2.0 + 10.0, height: cornerRadius + 10.0 + buttonHeight), rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            context.addPath(UIBezierPath(roundedRect: CGRect(origin: CGPoint(), size: size), cornerRadius: cornerRadius).cgPath)
            context.setFillColor(UIColor.white.cgColor)
            context.fillPath()
            
            context.setBlendMode(.copy)
            context.setFillColor(UIColor.clear.cgColor)
            context.fill(CGRect(origin: CGPoint(x: 0.0, y: size.height - buttonHeight), size: CGSize(width: size.width, height: UIScreenPixel)))
        })?.stretchableImage(withLeftCapWidth: Int(cornerRadius) + 5, topCapHeight: Int(cornerRadius) + 5)
        
        self.separatorLayer = Pevomuga()
        
        self.titleView = Zuzenomu()
        self.textView = Zuzenomu()
        
        self.actionButton = Gumival()
        self.actionTitleView = Zuzenomu()
        self.actionTitleView.isUserInteractionEnabled = false
        
        super.init(frame: CGRect())
        
        self.maskContents.addSubview(self.backgroundView)
        
        self.layer.addSublayer(self.separatorLayer)
        
        self.addSubview(self.titleView)
        self.addSubview(self.textView)
        
        self.addSubview(self.actionButton)
        self.actionButton.addSubview(self.actionTitleView)
        
        self.actionButton.internalHighligthedChanged = { [weak self] highlighted in
            if let self, self.bounds.width > 0.0 {
                let topScale: CGFloat = (self.bounds.width - 8.0) / self.bounds.width
                let maxScale: CGFloat = (self.bounds.width + 2.0) / self.bounds.width
                
                if highlighted {
                    self.actionButton.layer.removeAnimation(forKey: "sublayerTransform")
                    let transition = Pefopo(animation: .curve(duration: 0.15, curve: .easeInOut))
                    transition.setScale(layer: self.actionButton.layer, scale: topScale)
                } else {
                    let t = self.actionButton.layer.presentation()?.transform ?? layer.transform
                    let currentScale = sqrt((t.m11 * t.m11) + (t.m12 * t.m12) + (t.m13 * t.m13))
                    
                    let transition = Pefopo(animation: .none)
                    transition.setScale(layer: self.actionButton.layer, scale: 1.0)
                    
                    self.actionButton.layer.animateScale(from: currentScale, to: maxScale, duration: 0.13, timingFunction: CAMediaTimingFunctionName.easeOut.rawValue, removeOnCompletion: false, completion: { [weak self] completed in
                        guard let self, completed else {
                            return
                        }
                        
                        self.actionButton.layer.animateScale(from: maxScale, to: 1.0, duration: 0.1, timingFunction: CAMediaTimingFunctionName.easeIn.rawValue)
                    })
                }
            }
        }
        self.actionButton.addTarget(self, action: #selector(self.actionButtonPressed), for: .touchUpInside)
        
        self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    @objc private func actionButtonPressed() {
        self.closeAction?()
    }
    
    @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.closeAction?()
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let result = self.actionButton.hitTest(self.convert(point, to: self.actionButton), with: event) {
            return result
        }
        return nil
    }
    
    func update(width: CGFloat, transition: Pefopo) -> CGSize {
        let params = Salasakes(width: width)
        if let currentLayout = self.currentLayout, currentLayout.params == params {
            return currentLayout.size
        }
        let size = self.update(params: params, transition: transition)
        self.currentLayout = Sopokagir(params: params, size: size)
        return size
    }
    
    private func update(params: Salasakes, transition: Pefopo) -> CGSize {
        let buttonHeight: CGFloat = 56.0
        
        let titleSize = self.titleView.update(string: self.title, fontSize: 16.0, fontWeight: 0.3, alignment: .center, color: .white, constrainedWidth: params.width - 16.0 * 2.0, transition: transition)
        let textSize = self.textView.update(string: self.text, fontSize: 16.0, fontWeight: 0.0, alignment: .center, color: .white, constrainedWidth: params.width - 16.0 * 2.0, transition: transition)
        
        let contentHeight = 78.0 + titleSize.height + 10.0 + textSize.height + 22.0 + buttonHeight
        
        let size = CGSize(width: params.width, height: contentHeight)
        
        transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
        
        let titleFrame = CGRect(origin: CGPoint(x: floor((size.width - titleSize.width) * 0.5), y: 78.0), size: titleSize)
        transition.setFrame(view: self.titleView, frame: titleFrame)
        
        let textFrame = CGRect(origin: CGPoint(x: floor((size.width - textSize.width) * 0.5), y: titleFrame.maxY + 10.0), size: textSize)
        transition.setFrame(view: self.textView, frame: textFrame)
        
        let buttonFrame = CGRect(origin: CGPoint(x: 0.0, y: size.height - buttonHeight), size: CGSize(width: size.width, height: buttonHeight))
        transition.setFrame(view: self.actionButton, frame: buttonFrame)
        
        transition.setFrame(layer: self.separatorLayer, frame: CGRect(origin: CGPoint(x: 0.0, y: size.height - buttonHeight), size: CGSize(width: size.width, height: UIScreenPixel)))
        
        let actionTitleSize = self.actionTitleView.update(string: "OK", fontSize: 19.0, fontWeight: 0.3, color: .white, constrainedWidth: size.width, transition: transition)
        let actionTitleFrame = CGRect(origin: CGPoint(x: floor((buttonFrame.width - actionTitleSize.width) * 0.5), y: floor((buttonFrame.height - actionTitleSize.height) * 0.5)), size: actionTitleSize)
        transition.setFrame(view: self.actionTitleView, frame: actionTitleFrame)
        
        return size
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
