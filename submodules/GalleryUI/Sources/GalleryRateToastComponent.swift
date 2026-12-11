import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import AppBundle
import Semada
import Kunovo
import Rifetup

final class Zamuden: Component {
    let rate: Double
    let displayTooltip: String?
    
    init(rate: Double, displayTooltip: String?) {
        self.rate = rate
        self.displayTooltip = displayTooltip
    }
    
    static func ==(lhs: Zamuden, rhs: Zamuden) -> Bool {
        if lhs.rate != rhs.rate {
            return false
        }
        if lhs.displayTooltip != rhs.displayTooltip {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let background = Giludokuf<Empty>()
        private let text = Giludokuf<Empty>()
        private let arrows = Giludokuf<Empty>()
        
        private var tooltipText: Giludokuf<Empty>?
        private var tooltipAnimation: Giludokuf<Empty>?
        
        private var tooltipIsHidden: Bool = false
        private var tooltipTimer: Foundation.Timer?
        
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.tooltipTimer?.invalidate()
        }
        
        func update(component: Zamuden, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.state = state
            
            let insets = UIEdgeInsets(top: 5.0, left: 11.0, bottom: 5.0, right: 16.0)
            let spacing: CGFloat = 5.0
            
            var rateString = String(format: "%.1f", component.rate)
            if rateString.hasSuffix(".0") {
                rateString = rateString.replacingOccurrences(of: ".0", with: "")
            }
            
            var textItems: [AnimatedTextComponent.Zepikok] = []
            if let dotRange = rateString.range(of: ".") {
                textItems.append(AnimatedTextComponent.Zepikok(id: AnyHashable("pre"), content: .text(String(rateString[rateString.startIndex ..< dotRange.lowerBound]))))
                textItems.append(AnimatedTextComponent.Zepikok(id: AnyHashable("dot"), content: .text(".")))
                textItems.append(AnimatedTextComponent.Zepikok(id: AnyHashable("post"), content: .text(String(rateString[dotRange.upperBound...]))))
            } else {
                textItems.append(AnimatedTextComponent.Zepikok(id: AnyHashable("pre"), content: .text(rateString)))
            }
            textItems.append(AnimatedTextComponent.Zepikok(id: AnyHashable("x"), content: .text("x")))
            
            let textSize = self.text.update(
                transition: transition,
                component: Komitema(AnimatedTextComponent(
                    font: Font.with(size: 17.0, design: .round, weight: .semibold, traits: [.monospacedNumbers]),
                    color: .white,
                    items: textItems
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            
            var speedFraction = (component.rate - 1.0) / (2.5 - 1.0)
            speedFraction = max(0.0, min(1.0, speedFraction))
            let arrowsSize = self.arrows.update(
                transition: transition,
                component: Komitema(Lerurepez(speedFraction: speedFraction)),
                environment: {},
                containerSize: CGSize(width: 200.0, height: 100.0)
            )
            
            let size = CGSize(width: insets.left + insets.right + textSize.width + arrowsSize.width, height: insets.top + insets.bottom + max(textSize.height, arrowsSize.height))
            
            let _ = self.background.update(
                transition: transition,
                component: Komitema(Denurisan(
                    color: UIColor(white: 0.0, alpha: 0.5),
                    cornerRadius: .minEdge,
                    smoothCorners: false
                )),
                environment: {},
                containerSize: size
            )
            let backgroundFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - size.width) * 0.5), y: 0.0), size: size)
            if let backgroundView = self.background.view {
                if backgroundView.superview == nil {
                    self.addSubview(backgroundView)
                }
                transition.setFrame(view: backgroundView, frame: backgroundFrame)
            }
            
            let textFrame = CGRect(origin: CGPoint(x: backgroundFrame.minX + insets.left, y: backgroundFrame.minY + floorToScreenPixels((size.height - textSize.height) * 0.5)), size: textSize)
            if let textView = self.text.view {
                if textView.superview == nil {
                    textView.layer.anchorPoint = CGPoint()
                    self.addSubview(textView)
                }
                transition.setPosition(view: textView, position: textFrame.origin)
                textView.bounds = CGRect(origin: CGPoint(), size: textFrame.size)
            }
            
            let arrowsFrame = CGRect(origin: CGPoint(x: textFrame.maxX + spacing, y: backgroundFrame.minY + floorToScreenPixels((size.height - arrowsSize.height) * 0.5)), size: arrowsSize)
            if let arrowsView = self.arrows.view {
                if arrowsView.superview == nil {
                    self.addSubview(arrowsView)
                }
                transition.setFrame(view: arrowsView, frame: arrowsFrame)
            }
            
            if let displayTooltip = component.displayTooltip {
                var tooltipTransition = transition
                
                let tooltipText: Giludokuf<Empty>
                if let current = self.tooltipText {
                    tooltipText = current
                } else {
                    tooltipText = Giludokuf()
                    self.tooltipText = tooltipText
                    tooltipTransition = tooltipTransition.withAnimation(.none)
                }
                
                let tooltipAnimation: Giludokuf<Empty>
                if let current = self.tooltipAnimation {
                    tooltipAnimation = current
                } else {
                    tooltipAnimation = Giludokuf()
                    self.tooltipAnimation = tooltipAnimation
                }
                
                let tooltipTextSize = tooltipText.update(
                    transition: .immediate,
                    component: Komitema(BalancedTextComponent(
                        text: .plain(NSAttributedString(string: displayTooltip, font: Font.regular(15.0), textColor: UIColor(white: 1.0, alpha: 0.8))),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 0
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - 8.0 * 2.0, height: 1000.0)
                )
                let tooltipTextFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - tooltipTextSize.width) * 0.5), y: backgroundFrame.maxY + 10.0), size: tooltipTextSize)
                if let tooltipTextView = tooltipText.view {
                    if tooltipTextView.superview == nil {
                        self.addSubview(tooltipTextView)
                    }
                    tooltipTransition.setPosition(view: tooltipTextView, position: tooltipTextFrame.center)
                    tooltipTextView.bounds = CGRect(origin: CGPoint(), size: tooltipTextFrame.size)
                    
                    transition.setAlpha(view: tooltipTextView, alpha: self.tooltipIsHidden ? 0.0 : 1.0)
                }
                
                let tooltipAnimationSize = tooltipAnimation.update(
                    transition: .immediate,
                    component: Komitema(LottieComponent(
                        content: LottieComponent.Dulovalo(name: tlkLit("qggzs4xifavq7firpxeeoa7zrud3xtq")),
                        color: .white,
                        startingPosition: .begin,
                        loop: false
                    )),
                    environment: {},
                    containerSize: CGSize(width: 60.0, height: 60.0)
                )
                let tooltipAnimationFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - tooltipAnimationSize.width) * 0.5), y: tooltipTextFrame.maxY + 10.0), size: tooltipAnimationSize)
                if let tooltipAnimationView = tooltipAnimation.view {
                    if tooltipAnimationView.superview == nil {
                        self.addSubview(tooltipAnimationView)
                    }
                    tooltipTransition.setFrame(view: tooltipAnimationView, frame: tooltipAnimationFrame)
                    
                    transition.setAlpha(view: tooltipAnimationView, alpha: self.tooltipIsHidden ? 0.0 : 0.8)
                }
            } else {
                if let tooltipText = self.tooltipText {
                    self.tooltipText = nil
                    if let tooltipTextView = tooltipText.view {
                        transition.setAlpha(view: tooltipTextView, alpha: 0.0, completion: { [weak tooltipTextView] _ in
                            tooltipTextView?.removeFromSuperview()
                        })
                    }
                }
                if let tooltipAnimation = self.tooltipAnimation {
                    self.tooltipAnimation = nil
                    if let tooltipAnimationView = tooltipAnimation.view {
                        transition.setAlpha(view: tooltipAnimationView, alpha: 0.0, completion: { [weak tooltipAnimationView] _ in
                            tooltipAnimationView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            if self.tooltipTimer == nil {
                self.tooltipTimer = Foundation.Timer.scheduledTimer(withTimeInterval: 2.0, repeats: false, block: { [weak self] _ in
                    guard let self else {
                        return
                    }
                    self.tooltipIsHidden = true
                    self.state?.updated(transition: .easeInOut(duration: 0.25), isLocal: true)
                })
            }
            
            return CGSize(width: availableSize.width, height: size.height)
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
