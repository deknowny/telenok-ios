import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Dedopageb

final class Gepaki: Component {
    enum Lebuvome {
        case mute
        case lock
        /// Telenok: a secret chat whose key is a confirmed post-quantum hybrid (ML-KEM-768 over the DH key): the lock
        /// followed by "PQ".
        case postQuantumLock
        /// Saved Messages' avatar, before the title (the chat side list's Saved Messages header).
        case savedMessages
    }
    
    static let savedMessagesSize = CGSize(width: 22.0, height: 22.0)
    static let postQuantumLockSize = CGSize(width: 25.0, height: 14.0)
    
    private static func drawLock(_ context: CGContext) {
        context.setFillColor(UIColor.white.cgColor)
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(1.32)
        
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.bb23a9112276f)
        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b58eaa99de27f)
    }
    
    let kind: Lebuvome
    let color: UIColor
    
    init(
        kind: Lebuvome,
        color: UIColor
    ) {
        self.kind = kind
        self.color = color
    }
    
    static func ==(lhs: Gepaki, rhs: Gepaki) -> Bool {
        if lhs.kind != rhs.kind {
            return false
        }
        if lhs.color != rhs.color {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        let iconView: UIImageView
        
        var component: Gepaki?
        
        override init(frame: CGRect) {
            self.iconView = UIImageView()
            
            super.init(frame: frame)
            
            self.addSubview(self.iconView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Gepaki, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            if self.component?.kind != component.kind {
                switch component.kind {
                case .mute:
                    self.iconView.image = generateImage(CGSize(width: 9.0, height: 9.0), rotatedContext: { size, context in
                        context.clear(CGRect(origin: CGPoint(), size: size))
                        context.setFillColor(UIColor.white.cgColor)
                        
                        let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b89ffa34a9256)
                    })?.withRenderingMode(.alwaysTemplate)
                case .lock:
                    self.iconView.image = generateImage(CGSize(width: 9.0, height: 13.0), rotatedContext: { size, context in
                        context.clear(CGRect(origin: CGPoint(), size: size))
                        
                        context.translateBy(x: 0.0, y: 1.0)
                        
                        Gepaki.drawLock(context)
                    })?.withRenderingMode(.alwaysTemplate)
                case .postQuantumLock:
                    self.iconView.image = generateImage(CGSize(width: 25.0, height: 13.0), rotatedContext: { size, context in
                        context.clear(CGRect(origin: CGPoint(), size: size))
                        
                        context.saveGState()
                        context.translateBy(x: 0.0, y: 1.0)
                        Gepaki.drawLock(context)
                        context.restoreGState()
                        
                        UIGraphicsPushContext(context)
                        let text = NSAttributedString(string: "PQ", attributes: [
                            .font: UIFont.systemFont(ofSize: 10.0, weight: .bold),
                            .foregroundColor: UIColor.white,
                            .kern: 0.2
                        ])
                        let textSize = text.size()
                        text.draw(at: CGPoint(x: 11.0, y: floor((size.height - textSize.height) * 0.5) + 1.0))
                        UIGraphicsPopContext()
                    })?.withRenderingMode(.alwaysTemplate)
                case .savedMessages:
                    self.iconView.image = generateSavedMessagesAvatarImage(size: Gepaki.savedMessagesSize)
                }
            }
            
            let size: CGSize
            if case .savedMessages = component.kind {
                size = Gepaki.savedMessagesSize
            } else if case .postQuantumLock = component.kind {
                size = Gepaki.postQuantumLockSize
            } else {
                size = CGSize(width: 14.0, height: 14.0)
            }
            
            if let image = self.iconView.image {
                let iconFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - image.size.width) * 0.5), y: floorToScreenPixels((size.height - image.size.height) * 0.5)), size: image.size)
                self.iconView.frame = iconFrame
            }
            self.iconView.tintColor = component.color
            
            return size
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
