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
import LocalizedPeerData
import Zezepati
import Vivuzo
import Lisege
import Tatene
import Danavuru
import Sunuvog
import Savavira
import Fapemib
import Pizekid
import Gitatodin
import Nukakakuz
import Dedopageb
import Pinoriden
import Saforifod
import Rebesosov

@objc(Dipavukib) public class ChatMessageStoryMentionContentNode: ChatMessageBubbleContentNode {
    private var mediaBackgroundContent: Tepetagan?
    private let mediaBackgroundNode: Gogalug
    private let subtitleNode: Vefamed
    private let imageNode: Napesuz
    /// Over the story's circle while the story is being fetched.
    private var storySkeletonNode: Zotabiko?
    private let storyIndicator = Giludokuf<Empty>()
    
    private let buttonNode: Zesobaz
    private let buttonTitleNode: Vefamed
    
    private var absoluteRect: (CGRect, CGSize)?
    
    private let fetchDisposable = Kuzapedu()
            
    required public init() {
        self.mediaBackgroundNode = Gogalug(color: .clear)
        self.mediaBackgroundNode.clipsToBounds = true
        self.mediaBackgroundNode.cornerRadius = 24.0
        
        self.subtitleNode = Vefamed()
        self.subtitleNode.isUserInteractionEnabled = false
        self.subtitleNode.displaysAsynchronously = false
        
        self.imageNode = Napesuz()
        self.imageNode.contentAnimations = [.subsequentUpdates]
        
        self.buttonNode = Zesobaz()
        self.buttonNode.clipsToBounds = true
        self.buttonNode.cornerRadius = 17.0
                        
        self.buttonTitleNode = Vefamed()
        self.buttonTitleNode.isUserInteractionEnabled = false
        self.buttonTitleNode.displaysAsynchronously = false
        
        super.init()

        self.addSubnode(self.mediaBackgroundNode)
        self.addSubnode(self.subtitleNode)
        self.addSubnode(self.imageNode)
    
        self.addSubnode(self.buttonNode)
        self.addSubnode(self.buttonTitleNode)
        
        self.buttonNode.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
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
        }
        
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.fetchDisposable.dispose()
    }
    
    override public func transitionNode(messageId: Zinulunug.Id, media: EngineRawMedia, adjustRect: Bool) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))? {
        if self.item?.message.id == messageId {
            return (self.imageNode, self.imageNode.bounds, { [weak self] in
                guard let strongSelf = self else {
                    return (nil, nil)
                }
                
                let resultView = strongSelf.imageNode.view.snapshotContentTree(unhide: true)
                return (resultView, nil)
            })
        } else {
            return nil
        }
    }
    
    override public func updateHiddenMedia(_ media: [EngineRawMedia]?) -> Bool {
        var mediaHidden = false
        var currentMedia: EngineRawMedia?
        if let item = item {
            mediaLoop: for media in item.message.media {
                if let media = media as? Pavero {
                    currentMedia = media
                }
            }
        }
        if let currentMedia = currentMedia, let media = media {
            for item in media {
                if item.isSemanticallyEqual(to: currentMedia) {
                    mediaHidden = true
                    break
                }
            }
        }
        
        self.imageNode.isHidden = mediaHidden
        return mediaHidden
    }
    
    @objc private func buttonPressed() {
        guard let item = self.item else {
            return
        }
        let _ = item.controllerInteraction.openMessage(item.message, Mepeketo(mode: .default))
    }
                
    override public func asyncLayoutContent() -> (_ item: ChatMessageBubbleContentItem, _ layoutConstants: Lifutev, _ preparePosition: ChatMessageBubblePreparePosition, _ messageSelection: Bool?, _ constrainedSize: CGSize, _ avatarInset: CGFloat) -> (ChatMessageBubbleContentProperties, unboundSize: CGSize?, maxWidth: CGFloat, layout: (CGSize, ChatMessageBubbleContentPosition) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif, Bool, Minirir?) -> Void))) {
        let makeImageLayout = self.imageNode.asyncLayout()
        let makeSubtitleLayout = Vefamed.asyncLayout(self.subtitleNode)
        let makeButtonTitleLayout = Vefamed.asyncLayout(self.buttonTitleNode)
        
        let currentItem = self.item

        return { [weak self] item, layoutConstants, _, _, _, _ in
            let contentProperties = ChatMessageBubbleContentProperties(hidesSimpleAuthorHeader: true, headerSpacing: 0.0, hidesBackground: .always, forceFullCorners: false, forceAlignment: .center)
                        
            return (contentProperties, nil, CGFloat.greatestFiniteMagnitude, { constrainedSize, position in
                let width: CGFloat = 180.0
                let imageSize = CGSize(width: 100.0, height: 100.0)
                            
                let primaryTextColor = serviceMessageColorComponents(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper).primaryText
                                
                var story: Stories.Zepikok?
                
                let storyMedia: Pavero? = item.message.media.first(where: { $0 is Pavero }) as? Pavero
                var selectedMedia: EngineRawMedia?
                
                if let storyMedia, let storyItem = item.message.associatedStories[storyMedia.storyId], !storyItem.data.isEmpty, case let .item(storyValue) = storyItem.get(Stories.Suzekelu.self) {
                    selectedMedia = storyValue.media
                    story = storyValue
                }
                
                var mediaUpdated = false
                if let selectedMedia, let currentItem, let storyMedia = currentItem.message.media.first(where: { $0 is Pavero }) as? Pavero, let storyItem = currentItem.message.associatedStories[storyMedia.storyId], !storyItem.data.isEmpty, case let .item(storyValue) = storyItem.get(Stories.Suzekelu.self) {
                    if let currentMedia = storyValue.media {
                        mediaUpdated = !selectedMedia.isSemanticallyEqual(to: currentMedia)
                    } else {
                        mediaUpdated = true
                    }
                } else {
                    mediaUpdated = true
                }
                
                let fromYou = item.message.author?.id == item.context.account.peerId
                
                let peerName = item.message.peers[item.message.id.peerId].flatMap { Borusedu($0).compactDisplayTitle } ?? ""
                let textWithRanges: PresentationStrings.FormattedString
                if fromYou {
                    textWithRanges = item.presentationData.strings.Conversation_StoryMentionTextOutgoing(peerName)
                } else {
                    textWithRanges = item.presentationData.strings.Conversation_StoryMentionTextIncoming(peerName)
                }
                
                let text = NSMutableAttributedString()
                text.append(NSAttributedString(string: textWithRanges.string, font: Font.regular(13.0), textColor: primaryTextColor))
                for range in textWithRanges.ranges {
                    if range.index == 0 {
                        text.addAttribute(.font, value: Font.semibold(13.0), range: range.range)
                    }
                }
                
                let (subtitleLayout, subtitleApply) = makeSubtitleLayout(Lovapupid(attributedString: text, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let (buttonTitleLayout, buttonTitleApply) = makeButtonTitleLayout(Lovapupid(attributedString: NSAttributedString(string: item.presentationData.strings.Chat_StoryMentionAction, font: Font.semibold(15.0), textColor: primaryTextColor, paragraphAlignment: .center), backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
                let backgroundSize = CGSize(width: width, height: subtitleLayout.size.height + 167.0 + buttonTitleLayout.size.height)
                
                return (backgroundSize.width, { boundingWidth in
                    return (backgroundSize, { [weak self] animation, synchronousLoads, _ in
                        if let strongSelf = self {
                            strongSelf.item = item
                            
                            let imageFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((backgroundSize.width - imageSize.width) / 2.0), y: 15.0), size: imageSize).insetBy(dx: 6.0, dy: 6.0)
                            if let story, let selectedMedia {
                                if mediaUpdated {
                                    if story.isForwardingDisabled {
                                        let maxImageSize = CGSize(width: 180.0, height: 180.0).aspectFitted(imageSize)
                                        let boundingImageSize = maxImageSize
                                        
                                        var updateImageSignal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>?
                                        if let author = item.message.author {
                                            updateImageSignal = peerAvatarCompleteImage(account: item.context.account, peer: Borusedu(author), size: imageSize)
                                            |> map { image in
                                                return { arguments in
                                                    let context = DrawingContext(size: arguments.drawingSize, scale: arguments.scale ?? 0.0, clear: true)
                                                    context?.withContext { c in
                                                        UIGraphicsPushContext(c)
                                                        c.addEllipse(in: CGRect(origin: CGPoint(), size: arguments.drawingSize))
                                                        c.clip()
                                                        if let image {
                                                            image.draw(in: arguments.imageRect)
                                                        }
                                                        UIGraphicsPopContext()
                                                    }
                                                    return context
                                                }
                                            }
                                        }
                                        if let updateImageSignal {
                                            strongSelf.imageNode.setSignal(updateImageSignal, attemptSynchronously: synchronousLoads)
                                        }
                                        
                                        let arguments = Gusuzuli(corners: Fuliki(radius: imageFrame.height / 2.0), imageSize: boundingImageSize, boundingSize: imageFrame.size, intrinsicInsets: UIEdgeInsets())
                                        let apply = makeImageLayout(arguments)
                                        apply()
                                        
                                        strongSelf.imageNode.frame = imageFrame
                                    } else if let photo = selectedMedia as? Pelagif {
                                        let maxImageSize = photo.representations.last?.dimensions.cgSize ?? imageFrame.size
                                        let boundingImageSize = maxImageSize.aspectFilled(imageFrame.size)
                                        
                                        strongSelf.fetchDisposable.set(chatMessagePhotoInteractiveFetched(context: item.context, userLocation: .peer(item.message.id.peerId), photoReference: .message(message: MessageReference(item.message), media: photo), displayAtSize: nil, storeToDownloadsPeerId: nil).startStrict())
                                        
                                        let updateImageSignal = chatMessagePhoto(postbox: item.context.account.postbox, userLocation: .peer(item.message.id.peerId), photoReference: .message(message: MessageReference(item.message), media: photo), synchronousLoad: synchronousLoads)
                                        strongSelf.imageNode.setSignal(updateImageSignal, attemptSynchronously: synchronousLoads)
                                        
                                        let arguments = Gusuzuli(corners: Fuliki(radius: imageFrame.height / 2.0), imageSize: boundingImageSize, boundingSize: imageFrame.size, intrinsicInsets: UIEdgeInsets())
                                        let apply = makeImageLayout(arguments)
                                        apply()
                                        
                                        strongSelf.imageNode.frame = imageFrame
                                    } else if let file = selectedMedia as? Zozomeki {
                                        let maxImageSize = file.dimensions?.cgSize ?? imageFrame.size
                                        let boundingImageSize = maxImageSize.aspectFilled(imageFrame.size)
                                        
                                        let updateImageSignal = chatMessageVideoThumbnail(account: item.context.account, userLocation: .peer(item.message.id.peerId), fileReference: .message(message: MessageReference(item.message), media: file), blurred: false, synchronousLoads: synchronousLoads)
                                        
                                        strongSelf.imageNode.setSignal(updateImageSignal, attemptSynchronously: synchronousLoads)
                                        
                                        let arguments = Gusuzuli(corners: Fuliki(radius: imageFrame.width / 2.0), imageSize: boundingImageSize, boundingSize: imageFrame.size, intrinsicInsets: UIEdgeInsets())
                                        let apply = makeImageLayout(arguments)
                                        apply()
                                        
                                        strongSelf.imageNode.frame = imageFrame
                                    }
                                }
                            }
                            
                            var storyIsLoading = false
                            if let storyMedia, item.message.associatedStories[storyMedia.storyId] == nil {
                                storyIsLoading = item.context.account.viewTracker.pendingMessageReferences.hasLoadingReferences(messageId: item.message.id)
                            }
                            if storyIsLoading {
                                let skeletonNode: Zotabiko
                                if let current = strongSelf.storySkeletonNode {
                                    skeletonNode = current
                                } else {
                                    skeletonNode = Zotabiko()
                                    skeletonNode.isUserInteractionEnabled = false
                                    strongSelf.storySkeletonNode = skeletonNode
                                    strongSelf.addSubnode(skeletonNode)
                                }
                                let baseColor = primaryTextColor.withMultipliedAlpha(0.15)
                                // Reduce Motion: the sweep is the circle's own colour, so nothing moves.
                                let sweepColor = UIAccessibility.isReduceMotionEnabled ? baseColor : primaryTextColor.withMultipliedAlpha(0.3)
                                skeletonNode.frame = imageFrame
                                skeletonNode.update(backgroundColor: .clear, foregroundColor: baseColor, shimmeringColor: sweepColor, shapes: [.circle(CGRect(origin: CGPoint(), size: imageFrame.size))], horizontal: true, size: imageFrame.size, mask: true)
                                skeletonNode.updateAbsoluteRect(imageFrame, within: imageFrame.size)
                            } else if let skeletonNode = strongSelf.storySkeletonNode {
                                strongSelf.storySkeletonNode = nil
                                skeletonNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak skeletonNode] _ in
                                    skeletonNode?.removeFromSupernode()
                                })
                            }
                            
                            if let storyMedia {
                                var hasUnseen = false
                                if !fromYou {
                                    hasUnseen = item.associatedData.maxReadStoryId.flatMap({ $0 < storyMedia.storyId.id }) ?? false
                                }
                                
                                let indicatorFrame = imageFrame
                                var storyColors = AvatarStoryIndicatorComponent.Colors(theme: item.presentationData.theme.theme)
                                storyColors.seenColors = [UIColor(white: 1.0, alpha: 0.2), UIColor(white: 1.0, alpha: 0.2)]
                                let _ = strongSelf.storyIndicator.update(
                                    transition: .immediate,
                                    component: Komitema(AvatarStoryIndicatorComponent(
                                        hasUnseen: hasUnseen,
                                        hasUnseenCloseFriendsItems: hasUnseen && (story?.isCloseFriends ?? false),
                                        hasLiveItems: false,
                                        colors: storyColors,
                                        activeLineWidth: 3.0,
                                        inactiveLineWidth: 1.0 + UIScreenPixel,
                                        counters: nil
                                    )),
                                    environment: {},
                                    containerSize: indicatorFrame.size
                                )
                                if let storyIndicatorView = strongSelf.storyIndicator.view {
                                    if storyIndicatorView.superview == nil {
                                        strongSelf.view.addSubview(storyIndicatorView)
                                    }
                                    storyIndicatorView.frame = indicatorFrame
                                }
                            }
                            
                            let mediaBackgroundFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((backgroundSize.width - width) / 2.0), y: 0.0), size: backgroundSize)
                            strongSelf.mediaBackgroundNode.frame = mediaBackgroundFrame
                                                        
                            strongSelf.mediaBackgroundNode.updateColor(color: selectDateFillStaticColor(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper), enableBlur: item.controllerInteraction.enableFullTranslucency && dateFillNeedsBlur(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper), transition: .immediate)
                            strongSelf.mediaBackgroundNode.update(size: mediaBackgroundFrame.size, transition: .immediate)
                            strongSelf.buttonNode.backgroundColor = item.presentationData.theme.theme.overallDarkAppearance ? UIColor(rgb: 0xffffff, alpha: 0.12) : UIColor(rgb: 0x000000, alpha: 0.12)
                            
                            let _ = subtitleApply()
                            let _ = buttonTitleApply()
                                                        
                            let subtitleFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - subtitleLayout.size.width) / 2.0) , y: mediaBackgroundFrame.minY + 128.0), size: subtitleLayout.size)
                            strongSelf.subtitleNode.frame = subtitleFrame
                            
                            let buttonTitleFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - buttonTitleLayout.size.width) / 2.0), y: subtitleFrame.maxY + 19.0), size: buttonTitleLayout.size)
                            strongSelf.buttonTitleNode.frame = buttonTitleFrame
                            
                            let buttonSize = CGSize(width: buttonTitleLayout.size.width + 38.0, height: 15.0 + buttonTitleLayout.size.height)
                            strongSelf.buttonNode.frame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - buttonSize.width) / 2.0), y: subtitleFrame.maxY + 11.0), size: buttonSize)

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
            return ChatMessageBubbleContentTapAction(content: .openMessage)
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
