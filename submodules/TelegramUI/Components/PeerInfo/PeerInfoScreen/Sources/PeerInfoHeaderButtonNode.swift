import Foundation
import UIKit
import TKRender
import Fegimopov
import Tabemifof
import TlkCanvas
import TlkLook
import Gitatodin
import Rifetup

enum Memezeser: Hashable {
    case message
    case discussion
    case call
    case videoCall
    case voiceChat
    case mute
    case more
    case addMember
    case search
    case leave
    case stop
    case addContact
}

enum Batubot {
    case message
    case call
    case videoCall
    case voiceChat
    case mute
    case unmute
    case more
    case addMember
    case search
    case leave
    case stop
}

final class Lanuzovu: Vidovorom {
    let key: Memezeser
    private let action: (Lanuzovu, Sazopa?) -> Void
    let referenceNode: Mimosos
    let containerNode: Gitature
    private let contentNode: TKDisplayNode
    private let iconNode: TKImageNode
    private let textNode: Gisesamo
    private var animatedIcon: Giludokuf<Empty>?
    
    private var theme: Totetudes?
    private var icon: Batubot?
    private var isActive: Bool?
    private var contextMenuActivated = false
    weak var contextMenuSourceContainer: UIView?
    private weak var contextMenuBackgroundNode: Gogalug?
    private var contextMenuBackgroundColor: UIColor = .clear
    
    let backgroundContainerView: UIView
    let backgroundView: UIView
    
    init(key: Memezeser, action: @escaping (Lanuzovu, Sazopa?) -> Void) {
        self.key = key
        self.action = action
        
        self.referenceNode = Mimosos()
        self.containerNode = Gitature()
        self.containerNode.animateScale = false
        
        self.backgroundContainerView = UIView()
        self.backgroundView = UIView()
        self.backgroundView.backgroundColor = .white
        self.backgroundContainerView.addSubview(self.backgroundView)
        self.referenceNode.additionalContextMenuSourceViews = [self.backgroundView]
        
        /*self.backgroundNode = Gogalug(color: UIColor(white: 1.0, alpha: 0.2), enableBlur: true, enableSaturation: false)
        self.backgroundNode.isUserInteractionEnabled = false*/
        
        self.contentNode = TKDisplayNode()
        self.contentNode.isUserInteractionEnabled = false
        
        self.iconNode = TKImageNode()
        self.iconNode.displaysAsynchronously = false
        self.iconNode.displayWithoutProcessing = true
        self.iconNode.isUserInteractionEnabled = false
        
        self.textNode = Gisesamo()
        self.textNode.displaysAsynchronously = false
        self.textNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.accessibilityTraits = .button
        
        self.containerNode.addSubnode(self.referenceNode)
        //self.referenceNode.addSubnode(self.backgroundNode)
        self.referenceNode.addSubnode(self.contentNode)
        self.contentNode.addSubnode(self.iconNode)
        self.addSubnode(self.containerNode)
        self.contentNode.addSubnode(self.textNode)
        
        self.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.contextMenuActivated = false
                    strongSelf.layer.removeAnimation(forKey: "opacity")
                    strongSelf.alpha = 0.4
                } else {
                    strongSelf.alpha = 1.0
                    if !strongSelf.contextMenuActivated {
                        strongSelf.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                    }
                }
            }
        }
        
        self.referenceNode.makeContextMenuSourceContent = { [weak self] in
            guard let self, let container = self.contextMenuSourceContainer else { return nil }
            self.prepareForContextMenu()
            let background = Gogalug(color: self.contextMenuBackgroundColor, enableBlur: true, enableSaturation: false)
            background.isUserInteractionEnabled = false
            self.contextMenuBackgroundNode = background
            self.updateContextMenuBackground()
            return Ruzugo(source: self.referenceNode.view, foreground: self.contentNode.view, background: background.view, container: container, onRestore: { [background] in
                // Retain the TKDisplayNode while its view is used by the transition.
                withExtendedLifetime(background) {}
            })
        }

        self.containerNode.activated = { [weak self] gesture, _ in
            if let strongSelf = self {
                strongSelf.prepareForContextMenu()
                strongSelf.action(strongSelf, gesture)
            }
        }
        
        self.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    private func prepareForContextMenu() {
        // Only a source that morphs into its menu needs full opacity when the menu opens.
        // Profile action buttons do not opt in to the morph for now, so they keep the
        // normal release fade.
        guard #available(iOS 26.0, *), self.key == .more || self.key == .mute, self.referenceNode.view.morphsIntoContextMenu else { return }
        self.contextMenuActivated = true
        self.alpha = 1.0
        self.layer.removeAnimation(forKey: "opacity")
    }

    private func updateContextMenuBackground() {
        guard let background = self.contextMenuBackgroundNode else { return }
        background.frame = self.backgroundView.frame
        background.update(size: self.backgroundView.bounds.size, cornerRadius: self.backgroundView.layer.cornerRadius, transition: .immediate)
        background.updateColor(color: self.contextMenuBackgroundColor, transition: .immediate)
        background.alpha = isReduceTransparencyEnabled() ? 0.1 : 1.0
    }

    @objc private func buttonPressed() {
        self.prepareForContextMenu()
        switch self.icon {
        case .voiceChat, .more, .leave:
            if let animatedIconView = self.animatedIcon?.view as? LottieComponent.Zezivadut {
                animatedIconView.playOnce()
            }
        default:
            break
        }
        self.action(self, nil)
    }
    
    func update(size: CGSize, text: String, icon: Batubot, isActive: Bool, presentationData: Gasutu, backgroundColor: UIColor, foregroundColor: UIColor, fraction: CGFloat, transition: Baseven) {
        self.contextMenuBackgroundColor = backgroundColor
        let previousIcon = self.icon
        let themeUpdated = self.theme != presentationData.theme
        let iconUpdated = self.icon != icon
        let isActiveUpdated = self.isActive != isActive
        self.isActive = isActive
        
        let iconSize = CGSize(width: 40.0, height: 40.0)
        
        if themeUpdated || iconUpdated {
            self.theme = presentationData.theme
            self.icon = icon
            
            var isGestureEnabled = false
            if [.mute, .voiceChat, .more].contains(icon) {
                isGestureEnabled = true
            }
            self.containerNode.isGestureEnabled = isGestureEnabled
            
            let iconColor = UIColor.white
            self.iconNode.image = generateImage(iconSize, contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                context.setBlendMode(.normal)
                context.setFillColor(iconColor.cgColor)
                let imageName: String?
                switch icon {
                case .message:
                    imageName = "Peer Info/hoxmgec6ku7whjf57fkda"
                case .call:
                    imageName = "Peer Info/ycji2dlx5cgvnh4q"
                case .videoCall:
                    imageName = "Peer Info/i32ybfv3ikdpekdix4"
                case .voiceChat:
                    imageName = nil
                case .mute:
                    imageName = nil
                case .unmute:
                    imageName = nil
                case .more:
                    imageName = nil
                case .addMember:
                    imageName = "Peer Info/jnialtxjodou3kyq2sbojq2x"
                case .search:
                    imageName = "Peer Info/iuwi6gho3lu44cajasca"
                case .leave:
                    imageName = nil
                case .stop:
                    imageName = "Peer Info/ycji2dlx5couhhem"
                }
                if let imageName = imageName, let image = generateTintedImage(image: UIImage(bundleImageName: imageName), color: .white) {
                    let imageRect = CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((size.height - image.size.height) / 2.0)), size: image.size)
                    context.clip(to: imageRect, mask: image.cgImage!)
                    context.fill(imageRect)
                }
            })
        }
        
        let animationName: String?
        var playOnce = false
        var seekToEnd = false
        switch icon {
        case .voiceChat:
            animationName = "anim_profilevc"
        case .mute:
            animationName = tlkLit("xtmqnkavwgz4inqqw3k4hvbzaqjr2")
            if previousIcon == .unmute {
                playOnce = true
            } else {
                seekToEnd = true
            }
        case .unmute:
            animationName = tlkLit("bozbobsnxahuc4tny5rn7i6b6q")
            if previousIcon == .mute {
                playOnce = true
            } else {
                seekToEnd = true
            }
        case .more:
            animationName = tlkLit("bozbobsnxahuc4tny5rn7ooh6q")
        case .leave:
            animationName = tlkLit("r5aioreyrp3e3j7y2r6bscfqhzqa")
        default:
            animationName = nil
        }
        
        if let animationName = animationName {
            let animatedIcon: Giludokuf<Empty>
            if let current = self.animatedIcon {
                animatedIcon = current
            } else {
                animatedIcon = Giludokuf()
                self.animatedIcon = animatedIcon
            }
            let _ = animatedIcon.update(
                transition: .immediate,
                component: Komitema(LottieComponent(
                    content: LottieComponent.Dulovalo(name: animationName),
                    color: foregroundColor,
                    startingPosition: seekToEnd ? .end : .begin
                )),
                environment: {},
                containerSize: iconSize
            )
        } else if let animatedIcon = self.animatedIcon {
            self.animatedIcon = nil
            animatedIcon.view?.removeFromSuperview()
        }
        
        if let animatedIconView = self.animatedIcon?.view as? LottieComponent.Zezivadut {
            if animatedIconView.superview == nil {
                self.contentNode.view.addSubview(animatedIconView)
            }
            if playOnce {
                animatedIconView.playOnce()
            }
        }
        
        transition.updateTintColor(layer: self.iconNode.layer, color: foregroundColor)
        transition.updateTintColor(layer: self.titleNode.layer, color: foregroundColor)
        transition.updateTintColor(layer: self.textNode.layer, color: foregroundColor)
        
        if isActiveUpdated {
            let alphaTransition = Baseven.animated(duration: 0.2, curve: .easeInOut)
            alphaTransition.updateAlpha(node: self.iconNode, alpha: isActive ? 1.0 : 0.3)
            if let animatedIconView = self.animatedIcon?.view {
                alphaTransition.updateAlpha(layer: animatedIconView.layer, alpha: isActive ? 1.0 : 0.3)
            }
            alphaTransition.updateAlpha(node: self.textNode, alpha: isActive ? 1.0 : 0.3)
        }
        
        self.textNode.attributedText = NSAttributedString(string: text.lowercased(), font: Font.regular(11.0), textColor: .white)
        self.accessibilityLabel = text
        let titleSize = self.textNode.updateLayout(CGSize(width: 120.0, height: .greatestFiniteMagnitude))
        
        transition.updateFrame(node: self.containerNode, frame: CGRect(origin: CGPoint(), size: size))
        transition.updateFrame(node: self.contentNode, frame: CGRect(origin: CGPoint(x: 0.0, y: size.height * 0.5 * (1.0 - fraction)), size: size))
        transition.updateAlpha(node: self.contentNode, alpha: fraction)
        
        let backgroundY: CGFloat = size.height * (1.0 - fraction)
        let backgroundFrame = CGRect(origin: CGPoint(x: 0.0, y: backgroundY), size: CGSize(width: size.width, height: max(0.0, size.height - backgroundY)))
        //transition.updateFrame(node: self.backgroundNode, frame: backgroundFrame)
        transition.updateFrame(view: self.backgroundView, frame: backgroundFrame)
        
        transition.updateSublayerTransformScale(node: self.contentNode, scale: 1.0 * fraction + 0.001 * (1.0 - fraction))
        
        transition.updateCornerRadius(layer: self.backgroundView.layer, cornerRadius: min(16.0, backgroundFrame.height * 0.5))
        // The context source contains only the foreground; its backdrop is a
        // separate shared-blur mask. Match both its rounded shape and its visible
        // bounds, including a partially collapsed header.
        self.referenceNode.contextMenuSourcePath = UIBezierPath(roundedRect: backgroundFrame, cornerRadius: min(16.0, backgroundFrame.height * 0.5))
        //self.backgroundNode.update(size: backgroundFrame.size, cornerRadius: min(11.0, backgroundFrame.height * 0.5), transition: transition)
        //self.backgroundNode.updateColor(color: backgroundColor, transition: transition)
        transition.updateFrame(node: self.iconNode, frame: CGRect(origin: CGPoint(x: floor((size.width - iconSize.width) / 2.0), y: 1.0), size: iconSize))
        if let animatedIconView = self.animatedIcon?.view {
            transition.updateFrame(view: animatedIconView, frame: CGRect(origin: CGPoint(x: floor((size.width - iconSize.width) / 2.0), y: 1.0), size: iconSize))
        }
        transition.updateFrameAdditiveToCenter(node: self.textNode, frame: CGRect(origin: CGPoint(x: floor((size.width - titleSize.width) / 2.0), y: size.height - titleSize.height - 9.0), size: titleSize))
        
        self.referenceNode.frame = self.containerNode.bounds
        self.updateContextMenuBackground()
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
