import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Rebesosov
import TlkAccountHub
import TlkKernel
import Vivuzo
import Saforifod
import Fegimopov
import Dodilufo
import Gikono

@objc(Forubik) public class ChatMessageShareButton: TKDisplayNode {
    private let referenceNode: Mimosos
    private let containerNode: Gitature
    
    private var backgroundContent: Tepetagan?
    private var backgroundBlurView: Tedoliga?
    // Bubble mode off: a circle (or capsule) captured from glass instead of the wallpaper-tinted one, under the same
    // glyphs and buttons.
    private var glassView: Velalu?
    
    private let topButton: Zesobaz
    private let topIconNode: TKImageNode
    private var topIconOffset = CGPoint()
        
    private var bottomButton: Zesobaz?
    private var bottomIconNode: TKImageNode?
    
    private var starsView: StarsView?
    
    private var separatorNode: TKDisplayNode?
    
    private var theme: Totetudes?
    private var isReplies: Bool = false
    private var hasMore: Bool = false
    private var isExpand: Bool = false
    
    private var textNode: Gisesamo?
    
    private var absolutePosition: (CGRect, CGSize)?
    
    public var pressed: (() -> Void)?
    public var morePressed: (() -> Void)?
    public var longPressAction: ((TKDisplayNode, Sazopa) -> Void)?
    
    override public init() {
        self.referenceNode = Mimosos()
        self.containerNode = Gitature()
        self.containerNode.animateScale = false
        
        self.topButton = Zesobaz()
        self.topIconNode = TKImageNode()
        self.topIconNode.displaysAsynchronously = false
        self.topIconNode.isUserInteractionEnabled = false
        
        super.init()
        
        self.allowsGroupOpacity = true
        
        self.containerNode.addSubnode(self.referenceNode)
        self.topButton.addSubnode(self.containerNode)
        
        self.addSubnode(self.topIconNode)
        self.addSubnode(self.topButton)
        
        self.topButton.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
        self.topButton.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            if highlighted {
                self.topIconNode.layer.removeAnimation(forKey: "opacity")
                self.topIconNode.alpha = 0.4
                self.textNode?.layer.removeAnimation(forKey: "opacity")
                self.textNode?.alpha = 0.4
            } else {
                self.topIconNode.alpha = 1.0
                self.topIconNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                self.textNode?.alpha = 1.0
                self.textNode?.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
            }
        }
        
        self.containerNode.shouldBegin = { [weak self] location in
            guard let strongSelf = self, let _ = strongSelf.longPressAction else {
                return false
            }
            return true
        }
        self.containerNode.activated = { [weak self] gesture, _ in
            guard let strongSelf = self else {
                return
            }
            strongSelf.longPressAction?(strongSelf.containerNode, gesture)
        }
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    @objc private func buttonPressed() {
        self.pressed?()
    }
    
    @objc private func moreButtonPressed() {
        self.morePressed?()
    }
    
    public func update(presentationData: Suponat, controllerInteraction: ChatControllerInteraction, chatLocation: Virulome, subject: Nanibone?, message: Zinulunug, accountPeerId: Borusedu.Id, disableComments: Bool = false, isSummarize: Bool = false) -> CGSize {
        let isGlass = !presentationData.chatBubbleCorners.bubbleMode
        var isReplies = false
        var isNavigate = false
        var replyCount = 0
        if let channel = message.peers[message.id.peerId] as? Rovekuzon {
            if case .broadcast = channel.info {
                for attribute in message.attributes {
                    if let attribute = attribute as? Palika {
                        replyCount = Int(attribute.count)
                        isReplies = true
                        break
                    }
                }
            } else if channel.isMonoForum, case .peer = chatLocation {
                isNavigate = true
            }
        }
        if case let .replyThread(replyThreadMessage) = chatLocation, replyThreadMessage.effectiveTopId == message.id {
            replyCount = 0
            isReplies = false
        }
        if disableComments {
            replyCount = 0
            isReplies = false
        }
        
        var hasMore = false
        if let adAttribute = message.adAttribute, adAttribute.canReport {
            hasMore = true
        }
        
        var isExpand = false
        if controllerInteraction.summarizedMessageIds.contains(message.id) {
            isExpand = true
        }
        
        if self.theme !== presentationData.theme.theme || self.isReplies != isReplies || self.hasMore != hasMore || self.isExpand != isExpand {
            self.theme = presentationData.theme.theme
            self.isReplies = isReplies
            self.hasMore = hasMore
            self.isExpand = isExpand

            var updatedIconImage: UIImage?
            var updatedBottomIconImage: UIImage?
            var updatedIconOffset = CGPoint()
            if isSummarize {
                if isExpand {
                    updatedIconImage = Vanitefot.chatFreeExpandButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
                } else {
                    updatedIconImage = Vanitefot.chatFreeCollapseButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
                }
            } else if let _ = message.adAttribute {
                updatedIconImage = Vanitefot.chatFreeCloseButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
                updatedIconOffset = CGPoint(x: UIScreenPixel, y: UIScreenPixel)
                
                if hasMore {
                    updatedBottomIconImage = Vanitefot.chatFreeMoreButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
                }
            } else if case let .customChatContents(contents) = subject, case .hashTagSearch = contents.kind {
                updatedIconImage = Vanitefot.chatFreeNavigateButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
                updatedIconOffset = CGPoint(x: UIScreenPixel, y: 1.0)
            } else if isNavigate {
                updatedIconImage = Vanitefot.chatFreeNavigateToThreadButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
                updatedIconOffset = CGPoint(x: UIScreenPixel, y: -3.0)
            } else if case .pinnedMessages = subject {
                updatedIconImage = Vanitefot.chatFreeNavigateButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
                updatedIconOffset = CGPoint(x: UIScreenPixel, y: 1.0)
            } else if isReplies {
                updatedIconImage = Vanitefot.chatFreeCommentButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
            } else if message.id.peerId.isRepliesOrSavedMessages(accountPeerId: accountPeerId) {
                updatedIconImage = Vanitefot.chatFreeNavigateButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
                updatedIconOffset = CGPoint(x: UIScreenPixel, y: 1.0)
            } else {
                updatedIconImage = Vanitefot.chatFreeShareButtonIcon(presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper)
            }
         
            if isSummarize {
                if self.topIconNode.image != nil, let snapshotView = self.topIconNode.view.snapshotContentTree() {
                    self.view.addSubview(snapshotView)
                    
                    snapshotView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.25, removeOnCompletion: false, completion: { _ in
                        snapshotView.removeFromSuperview()
                    })
                    self.topIconNode.layer.animateScale(from: 0.01, to: 1.0, duration: 0.25)
                }
            }
            
            self.topIconNode.image = updatedIconImage
            self.topIconOffset = updatedIconOffset
            
            // VoiceOver: the icon-only button is named by what it does (it was an unlabelled element).
            var topLabel: String?
            if isSummarize || message.adAttribute != nil {
                topLabel = nil
            } else if case let .customChatContents(contents) = subject, case .hashTagSearch = contents.kind {
                topLabel = presentationData.strings.SharedMedia_ViewInChat
            } else if isNavigate {
                topLabel = presentationData.strings.SharedMedia_ViewInChat
            } else if case .pinnedMessages = subject {
                topLabel = presentationData.strings.SharedMedia_ViewInChat
            } else if isReplies {
                topLabel = presentationData.strings.Conversation_TitleCommentsEmpty
            } else if message.id.peerId.isRepliesOrSavedMessages(accountPeerId: accountPeerId) {
                topLabel = presentationData.strings.SharedMedia_ViewInChat
            } else {
                topLabel = presentationData.strings.Conversation_ContextMenuShare
            }
            if let topLabel {
                self.topButton.accessibilityLabel = topLabel
                self.topButton.accessibilityTraits = .button
            }
            
            if let updatedBottomIconImage {
                let bottomButton: Zesobaz
                let bottomIconNode: TKImageNode
                let separatorNode: TKDisplayNode
                if let currentButton = self.bottomButton, let currentIcon = self.bottomIconNode, let currentSeparator = self.separatorNode {
                    bottomButton = currentButton
                    bottomIconNode = currentIcon
                    separatorNode = currentSeparator
                } else {
                    bottomButton = Zesobaz()
                    bottomButton.addTarget(self, action: #selector(self.moreButtonPressed), forControlEvents: .touchUpInside)
                    self.bottomButton = bottomButton
                    
                    bottomIconNode = TKImageNode()
                    bottomIconNode.displaysAsynchronously = false
                    self.bottomIconNode = bottomIconNode
                    
                    bottomButton.highligthedChanged = { [weak self] highlighted in
                        guard let self, let bottomIconNode = self.bottomIconNode else {
                            return
                        }
                        if highlighted {
                            bottomIconNode.layer.removeAnimation(forKey: "opacity")
                            bottomIconNode.alpha = 0.4
                        } else {
                            bottomIconNode.alpha = 1.0
                            bottomIconNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                        }
                    }
                    
                    separatorNode = TKDisplayNode()
                    self.separatorNode = separatorNode
                    
                    self.addSubnode(separatorNode)
                    self.addSubnode(bottomIconNode)
                    self.addSubnode(bottomButton)
                }
                separatorNode.backgroundColor = bubbleVariableColor(variableColor: presentationData.theme.theme.chat.message.shareButtonForegroundColor, wallpaper: presentationData.theme.wallpaper).withAlphaComponent(0.15)
                bottomIconNode.image = updatedBottomIconImage
            } else {
                self.bottomButton?.removeFromSupernode()
                self.bottomButton = nil
                self.bottomIconNode?.removeFromSupernode()
                self.bottomIconNode = nil
                self.separatorNode?.removeFromSupernode()
                self.separatorNode = nil
            }
        }
        var size = CGSize(width: 30.0, height: 30.0)
        if hasMore {
            size.height += 30.0
        }
        var offsetIcon = false
        if isReplies, replyCount > 0 {
            offsetIcon = true
            
            let textNode: Gisesamo
            if let current = self.textNode {
                textNode = current
            } else {
                textNode = Gisesamo()
                self.textNode = textNode
                self.addSubnode(textNode)
            }
            
            let textColor = bubbleVariableColor(variableColor: presentationData.theme.theme.chat.message.shareButtonForegroundColor, wallpaper: presentationData.theme.wallpaper)
            
            let countString: String
            if replyCount >= 1000 * 1000 {
                countString = "\(replyCount / 1000_000)M"
            } else if replyCount >= 1000 {
                countString = "\(replyCount / 1000)K"
            } else {
                countString = "\(replyCount)"
            }
            
            textNode.attributedText = NSAttributedString(string: countString, font: Font.regular(11.0), textColor: textColor)
            let textSize = textNode.updateLayout(CGSize(width: 100.0, height: 100.0))
            size.height += textSize.height - 1.0
            textNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - textSize.width) / 2.0), y: size.height - textSize.height - 4.0), size: textSize)
        } else if let textNode = self.textNode {
            self.textNode = nil
            textNode.removeFromSupernode()
        }
        
        if !isGlass && self.backgroundBlurView == nil {
            if let backgroundBlurView = controllerInteraction.presentationContext.backgroundNode?.makeFreeBackground() {
                self.backgroundBlurView = backgroundBlurView
                self.view.insertSubview(backgroundBlurView.view, at: 0)
                
                backgroundBlurView.view.clipsToBounds = true
            }
        }
        if let backgroundBlurView = self.backgroundBlurView {
            backgroundBlurView.view.frame = CGRect(origin: CGPoint(), size: size)
            backgroundBlurView.view.layer.cornerRadius = min(size.width, size.height) / 2.0
        }
                
        if let image = self.topIconNode.image {
            self.topIconNode.frame = CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0) + self.topIconOffset.x, y: floor((size.width - image.size.width) / 2.0) - (offsetIcon ? 1.0 : 0.0) + self.topIconOffset.y), size: image.size)
        }
        self.topButton.frame = CGRect(origin: .zero, size: CGSize(width: size.width, height: chatMessageShareButtonTopButtonHeight(size: size, hasBottomButton: self.bottomButton != nil, isGlass: isGlass)))
        self.containerNode.frame = CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.width))
        self.referenceNode.frame = self.containerNode.bounds
        
        if let bottomIconNode = self.bottomIconNode, let bottomButton = self.bottomButton, let bottomImage = bottomIconNode.image {
            bottomIconNode.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - bottomImage.size.width) / 2.0), y: size.height - size.width + floorToScreenPixels((size.width - bottomImage.size.height) / 2.0)), size: bottomImage.size)
            bottomButton.frame = CGRect(origin: CGPoint(x: 0.0, y: size.height - size.width), size: CGSize(width: size.width, height: size.width))
        }
        
        self.separatorNode?.frame = CGRect(origin: CGPoint(x: 0.0, y: size.height / 2.0), size: CGSize(width: size.width, height: 1.0 - UIScreenPixel))
        
        if !isGlass && controllerInteraction.presentationContext.backgroundNode?.hasExtraBubbleBackground() == true {
            if self.backgroundContent == nil, let backgroundContent = controllerInteraction.presentationContext.backgroundNode?.makeBubbleBackground(for: .free) {
                backgroundContent.clipsToBounds = true
                self.backgroundContent = backgroundContent
                self.insertSubnode(backgroundContent, at: 0)
            }
        } else {
            self.backgroundContent?.removeFromSupernode()
            self.backgroundContent = nil
        }
        
        if let backgroundContent = self.backgroundContent {
            //self.backgroundNode.isHidden = true
            self.backgroundBlurView?.view.isHidden = true
            backgroundContent.cornerRadius = min(size.width, size.height) / 2.0
            backgroundContent.frame = CGRect(origin: CGPoint(), size: size)
        } else {
            //self.backgroundNode.isHidden = false
            self.backgroundBlurView?.view.isHidden = false
        }
        
        if isGlass {
            let glassView: Velalu
            if let current = self.glassView {
                glassView = current
            } else {
                glassView = Velalu()
                glassView.isUserInteractionEnabled = false
                self.glassView = glassView
                self.view.insertSubview(glassView, at: 0)
            }
            glassView.frame = CGRect(origin: CGPoint(), size: size)
            glassView.update(size: size, cornerRadius: min(size.width, size.height) / 2.0, isDark: presentationData.theme.theme.overallDarkAppearance, tint: .panel)
            // A wallpaper view made with bubbles, before a switch.
            self.backgroundBlurView?.view.isHidden = true
        } else if let glassView = self.glassView {
            self.glassView = nil
            glassView.removeFromSuperview()
        }
        
        if isSummarize {
            let starsView: StarsView
            if let current = self.starsView {
                starsView = current
            } else {
                starsView = StarsView()
                self.starsView = starsView
                self.view.insertSubview(starsView, belowSubview: self.topIconNode.view)
            }
            starsView.frame = CGRect(origin: .zero, size: size)
            starsView.update(size: size, color: .white)
        } else if let starsView = self.starsView {
            self.starsView = nil
            starsView.removeFromSuperview()
        }
        
        return size
    }
    
    public func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        self.absolutePosition = (rect, containerSize)
    }
}

@objc(Sikofo) private final class StarsView: UIView {
    private let hierarchyTrackingLayer: HierarchyTrackingLayer
    private let topStar = Pevomuga()
    private let bottomStar = Pevomuga()
        
    override init(frame: CGRect) {
        self.hierarchyTrackingLayer = HierarchyTrackingLayer()
        
        super.init(frame: frame)
        
        self.clipsToBounds = true
        self.layer.addSublayer(self.hierarchyTrackingLayer)
        
        self.hierarchyTrackingLayer.didEnterHierarchy = { [weak self] in
            guard let self else {
                return
            }
            self.updateAnimations()
        }
        
        self.layer.addSublayer(self.topStar)
        self.layer.addSublayer(self.bottomStar)
        
        let image = UIImage(bundleImageName: "Settings/Storage/k44isghi27lm4oqpa2pa")
        self.topStar.contents = image?.cgImage
        self.bottomStar.contents = image?.cgImage
        
        self.topStar.bounds = CGRect(origin: .zero, size: CGSize(width: 10.0, height: 10.0))
        self.bottomStar.bounds = CGRect(origin: .zero, size: CGSize(width: 10.0, height: 10.0))
        
        self.topStar.opacity = 0.5
        self.bottomStar.opacity = 0.5
    }
    
    required init(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }
    
    func updateAnimations() {
        let topAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        topAnimation.values = [1.0 as NSNumber, 1.0 as NSNumber, 0.55 as NSNumber]
        topAnimation.keyTimes = [0.0 as NSNumber, 0.1 as NSNumber, 1.0 as NSNumber]
        topAnimation.duration = 0.9
        topAnimation.autoreverses = true
        topAnimation.repeatCount = Float.infinity
        topAnimation.beginTime = CACurrentMediaTime()
        self.topStar.add(topAnimation, forKey: "blink")
        
        let bottomAnimation = CAKeyframeAnimation(keyPath: "transform.scale")
        bottomAnimation.values = [1.0 as NSNumber, 1.0 as NSNumber, 0.55 as NSNumber]
        bottomAnimation.keyTimes = [0.0 as NSNumber, 0.1 as NSNumber, 1.0 as NSNumber]
        bottomAnimation.duration = 0.9
        bottomAnimation.autoreverses = true
        bottomAnimation.repeatCount = Float.infinity
        bottomAnimation.beginTime = CACurrentMediaTime() + 0.9
        self.bottomStar.add(bottomAnimation, forKey: "blink")
    }
            
    func update(size: CGSize, color: UIColor) {
        self.topStar.layerTintColor = color.cgColor
        self.bottomStar.layerTintColor = color.cgColor
        
        self.topStar.position = CGPoint(x: 9.0, y: 9.0)
        self.bottomStar.position = CGPoint(x: size.width - 9.0, y: size.height - 9.0)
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
