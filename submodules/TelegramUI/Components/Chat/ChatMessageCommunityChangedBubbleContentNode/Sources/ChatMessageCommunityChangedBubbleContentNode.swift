import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkAccountHub
import TlkLook
import TlkPrefs
import Repeliv
import Vivuzo
import Dedopageb
import Pinoriden
import Saforifod
import Rebesosov
import Fapemib

private func communityChangedPeer(message: EngineRawMessage) -> (Borusedu.Id, Likigi)? {
    for media in message.media {
        guard let action = media as? Vavilozu else {
            continue
        }
        if case let .communityChanged(communityId) = action.action, let communityId, let community = message.peers[communityId] as? Likigi {
            return (communityId, community)
        }
    }
    return nil
}

@objc(Fofimugeb) public class ChatMessageCommunityChangedBubbleContentNode: ChatMessageBubbleContentNode {
    private var mediaBackgroundContent: Tepetagan?
    private let mediaBackgroundNode: Gogalug
    private let avatarShadowNode: TKImageNode
    private let avatarNode: AvatarNode
    private let subtitleNode: Vefamed
    
    private let buttonNode: Zesobaz
    private let buttonTitleNode: Vefamed
    
    private var absoluteRect: (CGRect, CGSize)?
    
    required public init() {
        self.mediaBackgroundNode = Gogalug(color: .clear)
        self.mediaBackgroundNode.clipsToBounds = true
        self.mediaBackgroundNode.cornerRadius = 24.0
        
        self.avatarShadowNode = TKImageNode()
        self.avatarShadowNode.displaysAsynchronously = false
        self.avatarShadowNode.displayWithoutProcessing = true
        self.avatarShadowNode.isHidden = true

        self.avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 28.0))
        self.avatarNode.isUserInteractionEnabled = false
        
        self.subtitleNode = Vefamed()
        self.subtitleNode.isUserInteractionEnabled = false
        self.subtitleNode.displaysAsynchronously = false
        
        self.buttonNode = Zesobaz()
        self.buttonNode.clipsToBounds = true
        self.buttonNode.cornerRadius = 17.0
        
        self.buttonTitleNode = Vefamed()
        self.buttonTitleNode.isUserInteractionEnabled = false
        self.buttonTitleNode.displaysAsynchronously = false
        
        super.init()
        
        self.addSubnode(self.mediaBackgroundNode)
        self.addSubnode(self.avatarShadowNode)
        self.addSubnode(self.avatarNode)
        self.addSubnode(self.subtitleNode)
        self.addSubnode(self.buttonNode)
        self.addSubnode(self.buttonTitleNode)
        
        self.buttonNode.highligthedChanged = { [weak self] highlighted in
            guard let strongSelf = self else {
                return
            }
            if highlighted {
                strongSelf.buttonNode.layer.removeAnimation(forKey: "opacity")
                strongSelf.buttonNode.alpha = 0.4
                strongSelf.buttonTitleNode.layer.removeAnimation(forKey: "opacity")
                strongSelf.buttonTitleNode.alpha = 0.4
            } else {
                strongSelf.buttonNode.alpha = 1.0
                strongSelf.buttonNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                strongSelf.buttonTitleNode.alpha = 1.0
                strongSelf.buttonTitleNode.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
            }
        }
        
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    @objc private func buttonPressed() {
        guard let item = self.item, let (communityId, _) = communityChangedPeer(message: item.message) else {
            return
        }
        let controller = item.context.sharedContext.makeCommunityViewScreen(context: item.context, communityId: communityId, mode: .sheet)
        if let navigationController = item.controllerInteraction.navigationController() {
            navigationController.pushViewController(controller)
        } else {
            item.controllerInteraction.presentControllerInCurrent(controller, nil)
        }
    }
    
    override public func asyncLayoutContent() -> (_ item: ChatMessageBubbleContentItem, _ layoutConstants: Lifutev, _ preparePosition: ChatMessageBubblePreparePosition, _ messageSelection: Bool?, _ constrainedSize: CGSize, _ avatarInset: CGFloat) -> (ChatMessageBubbleContentProperties, unboundSize: CGSize?, maxWidth: CGFloat, layout: (CGSize, ChatMessageBubbleContentPosition) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif, Bool, Minirir?) -> Void))) {
        let makeSubtitleLayout = Vefamed.asyncLayout(self.subtitleNode)
        let makeButtonTitleLayout = Vefamed.asyncLayout(self.buttonTitleNode)
        
        return { [weak self] item, _, _, _, _, _ in
            let contentProperties = ChatMessageBubbleContentProperties(hidesSimpleAuthorHeader: true, headerSpacing: 0.0, hidesBackground: .always, forceFullCorners: false, forceAlignment: .center)
            
            return (contentProperties, nil, CGFloat.greatestFiniteMagnitude, { [weak self] constrainedSize, _ in
                let width: CGFloat = 180.0
                let imageSize = CGSize(width: 80.0, height: 80.0)
                let primaryTextColor = serviceMessageColorComponents(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper).primaryText
                
                let community = communityChangedPeer(message: item.message)?.1
                let authorName = item.message.author.flatMap { peer -> String? in
                    let title = Borusedu(peer).compactDisplayTitle
                    return title.isEmpty ? nil : title
                } ?? ""
                
                var isGroup = false
                let messagePeer = item.message.peers[item.message.id.peerId]
                let isBot = messagePeer is Veponis
                if let channel = messagePeer as? Rovekuzon, case .group = channel.info {
                    isGroup = true
                }
                
                let text: String
                if isBot {
                    text = item.presentationData.strings.Notification_CommunityAddedBot("**\(community?.title ?? "")**").string
                } else if isGroup {
                    if item.message.author?.id == item.context.account.peerId {
                        text = item.presentationData.strings.Notification_CommunityAddedGroupYou("**\(community?.title ?? "")**").string
                    } else {
                        if item.message.author?.id.namespace != Namespaces.Peer.CloudUser {
                            text = item.presentationData.strings.Notification_CommunityAddedGroupUnknown("**\(community?.title ?? "")**").string
                        } else {
                            text = item.presentationData.strings.Notification_CommunityAddedGroup("**\(authorName)**", "**\(community?.title ?? "")**").string
                        }
                    }
                } else {
                    text = item.presentationData.strings.Notification_CommunityAddedChannel("**\(community?.title ?? "")**").string
                }
                
                let attributedText = parseMarkdownIntoAttributedString(text, attributes: Gugigu(
                    body: Bogobu(font: Font.regular(13.0), textColor: primaryTextColor),
                    bold: Bogobu(font: Font.semibold(13.0), textColor: primaryTextColor),
                    link: Bogobu(font: Font.regular(13.0), textColor: primaryTextColor),
                    linkAttribute: { url in
                        return ("URL", url)
                    }
                ), textAlignment: .center)
                
                let (subtitleLayout, subtitleApply) = makeSubtitleLayout(Lovapupid(attributedString: attributedText, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let (buttonTitleLayout, buttonTitleApply) = makeButtonTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Community_CommunityAdded_View, font: Font.semibold(15.0), textColor: primaryTextColor, paragraphAlignment: .center), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let backgroundSize = CGSize(width: width, height: subtitleLayout.size.height + 165.0)
                
                return (backgroundSize.width, { [weak self] boundingWidth in
                    return (backgroundSize, { [weak self] _, synchronousLoads, _ in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.item = item
                        
                        let mediaBackgroundFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((boundingWidth - width) / 2.0), y: 0.0), size: backgroundSize)
                        strongSelf.mediaBackgroundNode.frame = mediaBackgroundFrame
                        strongSelf.mediaBackgroundNode.updateColor(color: selectDateFillStaticColor(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper), enableBlur: item.controllerInteraction.enableFullTranslucency && dateFillNeedsBlur(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper), transition: .immediate)
                        strongSelf.mediaBackgroundNode.update(size: mediaBackgroundFrame.size, transition: .immediate)
                        let buttonColor = item.presentationData.theme.theme.overallDarkAppearance ? UIColor(rgb: 0xffffff, alpha: 0.12) : UIColor(rgb: 0x000000, alpha: 0.12)
                        strongSelf.buttonNode.backgroundColor = buttonColor
                        
                        let avatarFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - imageSize.width) / 2.0), y: 15.0), size: imageSize)
                        if let shadowImage = UIImage(bundleImageName: "Components/jjfbzv7tod2v3nqo3ghofsks"), community != nil {
                            strongSelf.avatarShadowNode.isHidden = false
                            strongSelf.avatarShadowNode.image = generateTintedImage(image: shadowImage, color: buttonColor.withMultipliedAlpha(4.0))

                            let aspectRatio = shadowImage.size.width / shadowImage.size.height
                            let shadowSize = CGSize(width: imageSize.width * aspectRatio, height: imageSize.width)
                            strongSelf.avatarShadowNode.frame = shadowSize.centered(around: avatarFrame.center).offsetBy(dx: -11.0, dy: 0.0)
                        } else {
                            strongSelf.avatarShadowNode.isHidden = true
                        }
                        strongSelf.avatarNode.frame = avatarFrame
                        if let community {
                            strongSelf.avatarNode.setPeer(context: item.context, theme: item.presentationData.theme.theme, peer: Borusedu(community), clipStyle: .roundedRect, synchronousLoad: synchronousLoads, displayDimensions: imageSize)
                        }
                        
                        let _ = subtitleApply()
                        let _ = buttonTitleApply()
                        
                        let subtitleFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - subtitleLayout.size.width) / 2.0), y: mediaBackgroundFrame.minY + 108.0), size: subtitleLayout.size)
                        strongSelf.subtitleNode.frame = subtitleFrame
                        
                        let buttonTitleFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - buttonTitleLayout.size.width) / 2.0), y: subtitleFrame.maxY + 18.0), size: buttonTitleLayout.size)
                        strongSelf.buttonTitleNode.frame = buttonTitleFrame
                        
                        let buttonSize = CGSize(width: buttonTitleLayout.size.width + 38.0, height: 34.0)
                        strongSelf.buttonNode.frame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - buttonSize.width) / 2.0), y: subtitleFrame.maxY + 10.0), size: buttonSize)
                        
                        if item.controllerInteraction.presentationContext.backgroundNode?.hasExtraBubbleBackground() == true {
                            if strongSelf.mediaBackgroundContent == nil, let backgroundContent = item.controllerInteraction.presentationContext.backgroundNode?.makeBubbleBackground(for: .free) {
                                strongSelf.mediaBackgroundNode.isHidden = true
                                backgroundContent.clipsToBounds = true
                                backgroundContent.allowsGroupOpacity = true
                                backgroundContent.cornerRadius = 24.0
                                
                                strongSelf.mediaBackgroundContent = backgroundContent
                                strongSelf.insertSubnode(backgroundContent, at: 0)
                            }
                            
                            strongSelf.mediaBackgroundContent?.frame = mediaBackgroundFrame
                        } else {
                            strongSelf.mediaBackgroundNode.isHidden = false
                            strongSelf.mediaBackgroundContent?.removeFromSupernode()
                            strongSelf.mediaBackgroundContent = nil
                        }
                        
                        if let (rect, size) = strongSelf.absoluteRect {
                            strongSelf.updateAbsoluteRect(rect, within: size)
                        }
                    })
                })
            })
        }
    }
    
    override public func updateAbsoluteRect(_ rect: CGRect, within containerSize: CGSize) {
        self.absoluteRect = (rect, containerSize)
        
    }
    
    override public func tapActionAtPoint(_ point: CGPoint, gesture: Pidipomu, isEstimating: Bool) -> ChatMessageBubbleContentTapAction {
        if self.mediaBackgroundNode.frame.contains(point) {
            return ChatMessageBubbleContentTapAction(content: .custom({ [weak self] in
                self?.buttonPressed()
            }))
        } else {
            return ChatMessageBubbleContentTapAction(content: .none)
        }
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
