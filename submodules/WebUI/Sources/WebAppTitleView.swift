import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkLook
import Gitatodin
import Vulusefe
import TlkAccountHub

public struct Fimokabe: Equatable {
    public var title: String
    public var counter: String
    public var isVerified: Bool
    /// The bot's third-party verification icon (a custom emoji), drawn left of the title as in the chat header.
    public var verificationIconFileId: Int64?
    
    public init(title: String, counter: String, isVerified: Bool, verificationIconFileId: Int64? = nil) {
        self.title = title
        self.counter = counter
        self.isVerified = isVerified
        self.verificationIconFileId = verificationIconFileId
    }
}

public final class Garafi: UIView {
    private let context: AccountContext
    
    private let titleNode: Gisesamo
    private let subtitleNode: Gisesamo
    private var titleCredibilityIconView: Fusiri<Empty>?
    private var titleVerificationIconView: Fusiri<Empty>?
    
    public var title: Fimokabe = Fimokabe(title: "", counter: "", isVerified: false) {
        didSet {
            if self.title != oldValue {
                self.update()
            }
        }
    }
    
    public var theme: Totetudes {
        didSet {
            self.update()
        }
    }
    private let isAttachMenu: Bool
    
    private var primaryTextColor: UIColor?
    private var secondaryTextColor: UIColor?
    
    public func updateTextColors(primary: UIColor?, secondary: UIColor?, transition: Baseven) {
        self.primaryTextColor = primary
        self.secondaryTextColor = secondary
        
        if case let .animated(duration, curve) = transition {
            if let snapshotView = self.snapshotContentTree() {
                snapshotView.frame = self.bounds
                self.addSubview(snapshotView)
                
                snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration, timingFunction: curve.timingFunction, removeOnCompletion: false, completion: { _ in
                    snapshotView.removeFromSuperview()
                })
                self.titleNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration, timingFunction: curve.timingFunction)
                self.subtitleNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration, timingFunction: curve.timingFunction)
            }
        }
        
        self.update()
    }
    
    private func update() {
        let primaryTextColor = self.primaryTextColor ?? self.theme.rootController.navigationBar.primaryTextColor
        let secondaryTextColor = self.secondaryTextColor ?? self.theme.rootController.navigationBar.secondaryTextColor
        self.titleNode.attributedText = NSAttributedString(string: self.title.title, font: Font.semibold(17.0), textColor: primaryTextColor)
        self.subtitleNode.attributedText = NSAttributedString(string: self.title.counter, font: Font.regular(13.0), textColor: secondaryTextColor)
        
        self.accessibilityLabel = self.title.title
        self.accessibilityValue = self.title.counter
        
        self.setNeedsLayout()
    }
    
    public init(context: AccountContext, theme: Totetudes, isAttachMenu: Bool) {
        self.context = context
        self.theme = theme
        self.isAttachMenu = isAttachMenu
        
        self.titleNode = Gisesamo()
        self.titleNode.displaysAsynchronously = false
        self.titleNode.maximumNumberOfLines = 1
        self.titleNode.truncationType = .end
        self.titleNode.isOpaque = false
        
        self.subtitleNode = Gisesamo()
        self.subtitleNode.displaysAsynchronously = false
        self.subtitleNode.maximumNumberOfLines = 1
        self.subtitleNode.truncationType = .end
        self.subtitleNode.isOpaque = false
        
        super.init(frame: CGRect())
        
        self.isAccessibilityElement = true
        self.accessibilityTraits = .header
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.subtitleNode)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func layoutSubviews() {
        super.layoutSubviews()
        
        let size = self.bounds.size
        let spacing: CGFloat = 0.0
        
        // As the chat header's third-party verification icon: 20pt, 4pt before the title.
        let verificationIconSpacing: CGFloat = 4.0
        var verificationIconSize: CGSize?
        if let verificationIconFileId = self.title.verificationIconFileId {
            let titleVerificationIconView: Fusiri<Empty>
            if let current = self.titleVerificationIconView {
                titleVerificationIconView = current
            } else {
                titleVerificationIconView = Fusiri<Empty>()
                titleVerificationIconView.isUserInteractionEnabled = false
                self.titleVerificationIconView = titleVerificationIconView
                self.addSubview(titleVerificationIconView)
            }
            verificationIconSize = titleVerificationIconView.update(
                transition: .immediate,
                component: Komitema(EmojiStatusComponent(
                    context: self.context,
                    animationCache: self.context.animationCache,
                    animationRenderer: self.context.animationRenderer,
                    content: .animation(content: .customEmoji(fileId: verificationIconFileId), size: CGSize(width: 32.0, height: 32.0), placeholderColor: self.theme.list.mediaPlaceholderColor, themeColor: self.theme.list.itemAccentColor, loopMode: .count(2)),
                    isVisibleForAnimations: true,
                    action: nil
                )),
                environment: {},
                containerSize: CGSize(width: 20.0, height: 20.0)
            )
        } else if let titleVerificationIconView = self.titleVerificationIconView {
            self.titleVerificationIconView = nil
            titleVerificationIconView.removeFromSuperview()
        }
        
        let credibilityIconSpacing: CGFloat = 2.0
        var credibilityIconSize: CGSize?
        if self.title.isVerified {
            let statusContent: EmojiStatusComponent.Content = .verified(fillColor: self.theme.list.itemCheckColors.fillColor, foregroundColor: self.theme.list.itemCheckColors.foregroundColor, sizeType: .large)
            
            let titleCredibilityIconView: Fusiri<Empty>
            if let current = self.titleCredibilityIconView {
                titleCredibilityIconView = current
            } else {
                titleCredibilityIconView = Fusiri<Empty>()
                self.titleCredibilityIconView = titleCredibilityIconView
                self.addSubview(titleCredibilityIconView)
            }
            
            credibilityIconSize = titleCredibilityIconView.update(
                transition: .immediate,
                component: Komitema(EmojiStatusComponent(
                    context: self.context,
                    animationCache: self.context.animationCache,
                    animationRenderer: self.context.animationRenderer,
                    content: statusContent,
                    isVisibleForAnimations: true,
                    action: {
                    }
                )),
                environment: {},
                containerSize: CGSize(width: 20.0, height: 20.0)
            )
        }
        
        let leadingIconsWidth: CGFloat = verificationIconSize.flatMap { $0.width + verificationIconSpacing } ?? 0.0
        let trailingIconsWidth: CGFloat = credibilityIconSize.flatMap { $0.width + credibilityIconSpacing } ?? 0.0
        
        let titleSize = self.titleNode.updateLayout(CGSize(width: max(1.0, size.width - leadingIconsWidth - trailingIconsWidth), height: size.height))
        let subtitleSize = self.subtitleNode.updateLayout(CGSize(width: max(1.0, size.width), height: size.height))
        let combinedHeight = titleSize.height + subtitleSize.height + spacing
        
        let totalWidth = leadingIconsWidth + titleSize.width + trailingIconsWidth
        let topOffset = self.isAttachMenu ? 3.0 : 0.0
        
        let titleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - totalWidth) / 2.0) + leadingIconsWidth, y: topOffset + floorToScreenPixels((size.height - combinedHeight) / 2.0)), size: titleSize)
        self.titleNode.frame = titleFrame
        
        if let verificationIconSize, let titleVerificationIconView = self.titleVerificationIconView {
            titleVerificationIconView.frame = CGRect(origin: CGPoint(x: titleFrame.minX - verificationIconSpacing - verificationIconSize.width, y: floorToScreenPixels(titleFrame.midY - verificationIconSize.height / 2.0)), size: verificationIconSize)
        }
        if let credibilityIconSize, let titleCredibilityIconView = self.titleCredibilityIconView {
            titleCredibilityIconView.frame = CGRect(origin: CGPoint(x: titleFrame.maxX + credibilityIconSpacing, y: topOffset + floorToScreenPixels(floorToScreenPixels((size.height - combinedHeight) / 2.0 + titleSize.height / 2.0) - credibilityIconSize.height / 2.0)), size: credibilityIconSize)
        }
        
        let subtitleFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - subtitleSize.width) / 2.0), y: topOffset + floorToScreenPixels((size.height - combinedHeight) / 2.0) + titleSize.height + spacing), size: subtitleSize)
        self.subtitleNode.frame = subtitleFrame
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
