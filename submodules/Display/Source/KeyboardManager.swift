import Foundation
import UIKit
import TKRender
import UIKitRuntimeUtils

struct Lukore {
    let host: UIView
}

public extension UIResponder {
    private struct Static {
        static weak var responder: UIResponder?
    }

    static func currentFirst() -> UIResponder? {
        Static.responder = nil
        UIApplication.shared.sendAction(#selector(UIResponder._trap), to: nil, from: nil, for: nil)
        return Static.responder
    }

    @objc(ka4cb5cb5) private func _trap() {
        Static.responder = self
    }
}

private func getFirstResponder(_ view: UIView) -> UIView? {
    if view.isFirstResponder {
        return view
    } else {
        for subview in view.subviews {
            if let result = getFirstResponder(subview) {
                return result
            }
        }
        return nil
    }
}

class Dunadapu {
    private let host: Fedutupus
    
    private weak var previousFirstResponderView: UIView?
    private var interactiveInputOffset: CGFloat = 0.0
    
    var surfaces: [Lukore] = [] {
        didSet {
            self.updateSurfaces(oldValue)
        }
    }
    
    init(host: Fedutupus) {
        self.host = host
    }
    
    func getCurrentKeyboardHeight() -> CGFloat {
        guard let keyboardView = self.host.keyboardView else {
            return 0.0
        }
        if !isViewVisibleInHierarchy(keyboardView) {
            return 0.0
        }
        return keyboardView.bounds.height
    }
    
    func updateInteractiveInputOffset(_ offset: CGFloat, transition: Baseven, completion: @escaping () -> Void) {
        guard let keyboardView = self.host.keyboardView else {
            return
        }
        
        self.interactiveInputOffset = offset
        
        let previousBounds = keyboardView.bounds
        let updatedBounds = CGRect(origin: CGPoint(x: 0.0, y: -offset), size: previousBounds.size)
        keyboardView.layer.bounds = updatedBounds
        if transition.isAnimated {
            transition.animateOffsetAdditive(layer: keyboardView.layer, offset: previousBounds.minY - updatedBounds.minY, completion: completion)
        } else {
            completion()
        }
        
        //transition.updateSublayerTransformOffset(layer: keyboardView.layer, offset: CGPoint(x: 0.0, y: offset))
    }
    
    private func updateSurfaces(_ previousSurfaces: [Lukore]) {
        guard let keyboardWindow = self.host.keyboardWindow else {
            return
        }
        
        var firstResponderView: UIView?
        var firstResponderDisableAutomaticKeyboardHandling: UIResponderDisableAutomaticKeyboardHandling = []
        for surface in self.surfaces {
            if let view = getFirstResponder(surface.host) {
                firstResponderView = surface.host
                firstResponderDisableAutomaticKeyboardHandling = view.disableAutomaticKeyboardHandling
                break
            }
        }
        
        if let firstResponderView = firstResponderView {
            let containerOrigin = firstResponderView.convert(CGPoint(), to: nil)
            var filteredTranslation = containerOrigin.x
            if firstResponderDisableAutomaticKeyboardHandling.contains(.forward) {
                filteredTranslation = max(0.0, filteredTranslation)
            }
            if firstResponderDisableAutomaticKeyboardHandling.contains(.backward) {
                filteredTranslation = min(0.0, filteredTranslation)
            }
            let horizontalTranslation = CATransform3DMakeTranslation(filteredTranslation, 0.0, 0.0)
            let currentTransform = keyboardWindow.layer.sublayerTransform
            if !CATransform3DEqualToTransform(horizontalTranslation, currentTransform) {
                //print("set to \(CGPoint(x: containerOrigin.x, y: self.interactiveInputOffset))")
                keyboardWindow.layer.sublayerTransform = horizontalTranslation
            }
        } else {
            keyboardWindow.layer.sublayerTransform = CATransform3DIdentity
            if let previousFirstResponderView = previousFirstResponderView {
                if previousFirstResponderView.window == nil {
                    keyboardWindow.isHidden = true
                    keyboardWindow.layer.cancelAnimationsRecursive(key: "position")
                    keyboardWindow.layer.cancelAnimationsRecursive(key: "bounds")
                    keyboardWindow.isHidden = false
                }
            }
        }
        
        self.previousFirstResponderView = firstResponderView
    }
}

private func endAnimations(view: UIView) {
    view.layer.removeAllAnimations()
    for subview in view.subviews {
        endAnimations(view: subview)
    }
}

public func viewTreeContainsFirstResponder(view: UIView) -> Bool {
    if view.isFirstResponder {
        return true
    } else {
        for subview in view.subviews {
            if viewTreeContainsFirstResponder(view: subview) {
                return true
            }
        }
        return false
    }
}

public final class Goridekir {
    private let host: Fedutupus
    
    init(host: Fedutupus) {
        self.host = host
    }
    
    public func dismissEditingWithoutAnimation(view: UIView) {
        if viewTreeContainsFirstResponder(view: view) {
            view.endEditing(true)
            if let keyboardWindow = self.host.keyboardWindow {
                for view in keyboardWindow.subviews {
                    endAnimations(view: view)
                }
            }
        }
    }
    
    public func update(leftEdge: CGFloat, transition: Baseven) {
        guard let keyboardWindow = self.host.keyboardWindow else {
            return
        }
        applyNavigationKeyboardLeftEdge(layer: keyboardWindow.layer, leftEdge: leftEdge, transition: transition)
    }

    /// The keyboard follows a transition's screen on the render server: `leftEdges` at `timing`'s samples.
    public func animate(leftEdges: [CGFloat], timing: Fagoporan) {
        guard let keyboardWindow = self.host.keyboardWindow else {
            return
        }
        applyNavigationKeyboardLeftEdges(layer: keyboardWindow.layer, leftEdges: leftEdges, timing: timing)
    }

}

/// The key of a navigation transition's keyboard keyframes on the keyboard window's layer.
let navigationKeyboardTransitionKey = tlkLit("dn4y4wmwmc46inkn3p7rthuzrlutwtvzcrxkfs7ksl255577nqwhuft3ggbiq")

/// Puts the keyboard's left edge at `leftEdge`; a new edge supersedes a transition's keyboard keyframes (a forced ending
/// lays the screens out at their end, and the keyboard goes with them).
func applyNavigationKeyboardLeftEdge(layer: CALayer, leftEdge: CGFloat, transition: Baseven) {
    layer.removeAnimation(forKey: navigationKeyboardTransitionKey)
    let current = layer.sublayerTransform
    transition.updateSublayerTransformOffset(layer: layer, offset: CGPoint(x: leftEdge, y: current.m42), completion: { _ in
    })
}

/// The keyboard's left edge along `leftEdges` at `timing`'s samples, on the render server; the model is the last edge.
func applyNavigationKeyboardLeftEdges(layer: CALayer, leftEdges: [CGFloat], timing: Fagoporan) {
    guard let last = leftEdges.last else {
        return
    }
    let current = layer.sublayerTransform
    func transform(_ edge: CGFloat) -> CATransform3D {
        var result = current
        result.m41 = edge
        return result
    }
    CATransaction.begin()
    CATransaction.setDisableActions(true)
    layer.sublayerTransform = transform(last)
    CATransaction.commit()
    addNavigationKeyframes(to: layer, key: navigationKeyboardTransitionKey, keyPath: tlkLit("tvnyyrngqlqvbfpd3f3qmc56hjua"), values: leftEdges.map { NSValue(caTransform3D: transform($0)) }, timing: timing)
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
