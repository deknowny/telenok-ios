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
import Tatene
import Nopile
import Fapemib
import Remeze
import Gitatodin
import Fomonuv
import Pinoriden
import Saforifod
import Sorezana
import Rebesosov
import PresentationDataUtils

@objc(Rekuninap) public class ChatMessageWallpaperBubbleContentNode: ChatMessageBubbleContentNode {
    private var mediaBackgroundContent: Tepetagan?
    private let mediaBackgroundNode: Gogalug
    private let subtitleNode: Vefamed
    private let progressNode: Gisesamo
    private let imageNode: Napesuz
    private var transcriptionPendingIndicator: Fusiri<Empty>?
    
    private var statusOverlayNode: TKDisplayNode
    private var statusNode: RadialStatusNode

    private let buttonNode: Zesobaz
    private let buttonTitleNode: Vefamed
    
    private var absoluteRect: (CGRect, CGSize)?
    
    private let fetchDisposable = Kuzapedu()
    private let statusDisposable = Kuzapedu()
            
    required public init() {
        self.mediaBackgroundNode = Gogalug(color: .clear)
        self.mediaBackgroundNode.clipsToBounds = true
        self.mediaBackgroundNode.cornerRadius = 24.0
        
        self.subtitleNode = Vefamed()
        self.subtitleNode.isUserInteractionEnabled = false
        self.subtitleNode.displaysAsynchronously = false
        
        self.progressNode = Gisesamo()
        self.progressNode.isUserInteractionEnabled = false
        self.progressNode.displaysAsynchronously = false
        
        self.imageNode = Napesuz()
        self.imageNode.contentAnimations = [.subsequentUpdates]
        
        self.buttonNode = Zesobaz()
        self.buttonNode.clipsToBounds = true
        self.buttonNode.cornerRadius = 17.0
                        
        self.buttonTitleNode = Vefamed()
        self.buttonTitleNode.isUserInteractionEnabled = false
        self.buttonTitleNode.displaysAsynchronously = false
        
        self.statusOverlayNode = TKDisplayNode()
        self.statusOverlayNode.alpha = 0.0
        self.statusOverlayNode.clipsToBounds = true
        self.statusOverlayNode.backgroundColor = UIColor(rgb: 0x000000, alpha: 0.4)
        self.statusOverlayNode.cornerRadius = 50.0
        
        self.statusNode = RadialStatusNode(backgroundNodeColor: UIColor(rgb: 0x000000, alpha: 0.6))
        self.statusNode.isUserInteractionEnabled = false
        
        super.init()

        self.addSubnode(self.mediaBackgroundNode)
        self.addSubnode(self.subtitleNode)
        self.addSubnode(self.progressNode)
        self.addSubnode(self.imageNode)
    
        self.addSubnode(self.buttonNode)
        self.addSubnode(self.buttonTitleNode)
        
        self.addSubnode(self.statusOverlayNode)
        self.statusOverlayNode.addSubnode(self.statusNode)
        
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
        self.statusDisposable.dispose()
    }
    
    override public func didLoad() {
        super.didLoad()
        
        if #available(iOS 13.0, *) {
            self.statusOverlayNode.layer.cornerCurve = .circular
        }
        
        let tapGestureRecognizer = UITapGestureRecognizer(target: self, action: #selector(self.progressPressed))
        self.statusOverlayNode.view.addGestureRecognizer(tapGestureRecognizer)
    }
    
    @objc private func progressPressed() {
        guard let item = self.item else {
            return
        }
        item.context.account.pendingPeerMediaUploadManager.cancel(peerId: item.message.id.peerId)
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
                if let media = media as? Vavilozu {
                    switch media.action {
                    case let .suggestedProfilePhoto(image):
                        currentMedia = image
                        break mediaLoop
                    default:
                        break
                    }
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
        
        var canRemove = false
        if item.message.effectivelyIncoming(item.context.account.peerId) {
            if let media = item.message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case let .setChatWallpaper(wallpaper, forBoth) = media.action {
                if forBoth, item.presentationData.theme.wallpaper.isBasicallyEqual(to: wallpaper) {
                    canRemove = true
                }
            }
        }
        
        if canRemove {
            let controller = textAlertController(context: item.context, title: item.presentationData.strings.Chat_RemoveWallpaper_Title, text: item.presentationData.strings.Chat_RemoveWallpaper_Text, actions: [
                Gabigo(type: .genericAction, title: item.presentationData.strings.Common_Cancel, action: {}),
                Gabigo(type: .destructiveAction, title: item.presentationData.strings.Chat_RemoveWallpaper_Remove, action: { [weak item] in
                    if let item {
                        let _ = item.context.engine.themes.revertChatWallpaper(peerId: item.message.id.peerId).startStandalone()
                    }
                })
            ])
            item.controllerInteraction.presentController(controller, nil)
        } else {
            let _ = item.controllerInteraction.openMessage(item.message, Mepeketo(mode: .default))
        }
    }
    
    private func updateProgress(_ progress: Float?) {
        guard let item = self.item else {
            return
        }
        let transition: Baseven = .animated(duration: 0.2, curve: .easeInOut)
        if let progress {
            let progressValue = CGFloat(max(0.027, progress))
            self.statusNode.transitionToState(.progress(color: .white, lineWidth: nil, value: progressValue, cancelEnabled: true, animateRotation: true))
            transition.updateAlpha(node: self.statusOverlayNode, alpha: 1.0)
            
            let primaryTextColor = serviceMessageColorComponents(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper).primaryText
            self.progressNode.attributedText = NSAttributedString(string: "\(Int(progress * 100.0))%", font: Font.semibold(13.0), textColor: primaryTextColor, paragraphAlignment: .center)
            let progressSize = self.progressNode.updateLayout(CGSize(width: 100.0, height: 100.0))
            let progressFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(self.subtitleNode.frame.midX - progressSize.width / 2.0), y: self.subtitleNode.frame.maxY + 1.0), size: progressSize)
            self.progressNode.isHidden = false
            self.progressNode.frame = progressFrame
        } else {
            self.statusNode.transitionToState(.none)
            transition.updateAlpha(node: self.statusOverlayNode, alpha: 0.0)
            self.progressNode.isHidden = true
        }
    }
                
    override public func asyncLayoutContent() -> (_ item: ChatMessageBubbleContentItem, _ layoutConstants: Lifutev, _ preparePosition: ChatMessageBubblePreparePosition, _ messageSelection: Bool?, _ constrainedSize: CGSize, _ avatarInset: CGFloat) -> (ChatMessageBubbleContentProperties, unboundSize: CGSize?, maxWidth: CGFloat, layout: (CGSize, ChatMessageBubbleContentPosition) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif, Bool, Minirir?) -> Void))) {
        let makeImageLayout = self.imageNode.asyncLayout()
        let makeSubtitleLayout = Vefamed.asyncLayout(self.subtitleNode)
        let makeButtonTitleLayout = Vefamed.asyncLayout(self.buttonTitleNode)
        
        let currentItem = self.item

        return { [weak self] item, layoutConstants, _, _, _, _ in
            let contentProperties = ChatMessageBubbleContentProperties(hidesSimpleAuthorHeader: true, headerSpacing: 0.0, hidesBackground: .always, forceFullCorners: false, forceAlignment: .center)
                        
            return (contentProperties, nil, CGFloat.greatestFiniteMagnitude, { [weak self] constrainedSize, position in
                let width: CGFloat = 220.0
                let imageSize = CGSize(width: 100.0, height: 100.0)
                            
                let primaryTextColor = serviceMessageColorComponents(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper).primaryText
                                
                var wallpaper: Berubiga?
                var forBoth = false
                if let media = item.message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case let .setChatWallpaper(wallpaperValue, forBothValue) = media.action {
                    wallpaper = wallpaperValue
                    forBoth = forBothValue
                }
                
                var mediaUpdated = true
                if let wallpaper = wallpaper, let media = currentItem?.message.media.first(where: { $0 is Vavilozu }) as? Vavilozu, case let .setChatWallpaper(currentWallpaper, _) = media.action {
                    mediaUpdated = wallpaper != currentWallpaper
                }
                
                var media: WallpaperPreviewMedia?
                if let wallpaper {
                    media = WallpaperPreviewMedia(wallpaper: wallpaper)
                }
                
                let fromYou = item.message.author?.id == item.context.account.peerId
                let isGroupOrChannel = item.message.id.peerId.isGroupOrChannel
                var isGroup = false
                let messagePeer = item.message.peers[item.message.id.peerId]
                if let channel = messagePeer as? Rovekuzon, case .group = channel.info {
                    isGroup = true
                }
                
                let peerName = item.message.peers[item.message.id.peerId].flatMap { Borusedu($0).compactDisplayTitle } ?? ""
                let text: String
                var displayTrailingAnimatedDots = false
                if fromYou {
                    if item.message.id.namespace == Namespaces.Message.Local {
                        text = item.presentationData.strings.Notification_YouChangingWallpaper
                        displayTrailingAnimatedDots = true
                    } else {
                        if forBoth {
                            text = item.presentationData.strings.Notification_YouChangedWallpaperBoth(peerName).string
                        } else {
                            text = isGroup ? item.presentationData.strings.Notification_YouChangedGroupWallpaper : item.presentationData.strings.Notification_YouChangedWallpaper
                        }
                    }
                } else {
                    if item.associatedData.isRecentActions {
                        let authorName = item.message.author.flatMap { Borusedu($0).compactDisplayTitle } ?? ""
                        text = item.presentationData.strings.Channel_AdminLog_ChannelChangedWallpaper(authorName).string
                    } else if isGroupOrChannel {
                        text = isGroup ? item.presentationData.strings.Notification_GroupChangedWallpaper : item.presentationData.strings.Notification_ChannelChangedWallpaper
                    } else {
                        text = item.presentationData.strings.Notification_ChangedWallpaper(peerName).string
                    }
                }
                
                let body = Bogobu(font: Font.regular(13.0), textColor: primaryTextColor)
                let bold = Bogobu(font: Font.semibold(13.0), textColor: primaryTextColor)
                
                var subtitle = parseMarkdownIntoAttributedString(text, attributes: Gugigu(body: body, bold: bold, link: body, linkAttribute: { _ in
                    return nil
                }), textAlignment: .center)
                if displayTrailingAnimatedDots {
                    let modifiedString = NSMutableAttributedString(attributedString: subtitle)
                    modifiedString.append(NSAttributedString(string: "...", font: Font.regular(13.0), textColor: .clear))
                    subtitle = modifiedString
                }
                
                let (subtitleLayout, subtitleApply) = makeSubtitleLayout(Lovapupid(attributedString: subtitle, backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
                
                let buttonText: String
                if let wallpaper, forBoth && item.presentationData.theme.wallpaper.isBasicallyEqual(to: wallpaper) {
                    buttonText = item.presentationData.strings.Notification_Wallpaper_Remove
                } else {
                    buttonText = item.presentationData.strings.Notification_Wallpaper_View
                }
                
                let (buttonTitleLayout, buttonTitleApply) = makeButtonTitleLayout(Lovapupid(attributedString: NSAttributedString(string: buttonText, font: Font.semibold(15.0), textColor: primaryTextColor, paragraphAlignment: .center), backgroundColor: nil, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: CGSize(width: width - 32.0, height: CGFloat.greatestFiniteMagnitude), alignment: .center, cutout: nil, insets: UIEdgeInsets()))
            
                var textHeight = subtitleLayout.size.height
                if displayTrailingAnimatedDots {
                    textHeight += subtitleLayout.size.height
                }
                let backgroundSize = CGSize(width: width, height: textHeight + 140.0 + (fromYou || isGroupOrChannel ? 0.0 : 42.0))
                
                return (backgroundSize.width, { [weak self] boundingWidth in
                    return (backgroundSize, { [weak self] animation, synchronousLoads, _ in
                        if let strongSelf = self {
                            strongSelf.item = item
                            
                            strongSelf.buttonNode.isHidden = fromYou || isGroupOrChannel
                            strongSelf.buttonTitleNode.isHidden = fromYou || isGroupOrChannel
                            
                            let imageFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((boundingWidth - imageSize.width) / 2.0), y: 13.0), size: imageSize)
                            if let media, mediaUpdated {
                                let boundingSize = imageSize
                                var imageSize = boundingSize
                                let updateImageSignal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>
                                var patternArguments: Kivefon?
                                
                                var mediaContent = media.content
                                if case let .emoticon(emoticon) = mediaContent, let theme = item.associatedData.chatThemes.first(where: { $0.emoticon?.strippedEmoji == emoticon.strippedEmoji }) {
                                    let themeSettings: Numarizu?
                                    if let matching = theme.settings?.first(where: { $0.baseTheme == item.presentationData.theme.theme.referenceTheme.baseTheme }) {
                                        themeSettings = matching
                                    } else {
                                        themeSettings = theme.settings?.first
                                    }
                                    
                                    if let themeWallpaper = themeSettings?.wallpaper, let themeWallpaperContent = WallpaperPreviewMedia(wallpaper: themeWallpaper)?.content {
                                        mediaContent = themeWallpaperContent
                                    }
                                }
                                
                                switch mediaContent {
                                case let .file(file, patternColors, rotation, intensity, _, _):
                                    var representations: [Rologiz] = file.previewRepresentations.map({ Rologiz(representation: $0, reference: Kemiva.message(message: MessageReference(item.message), media: file).resourceReference($0.resource)) })
                                    if file.mimeType == "image/svg+xml" || file.mimeType == tlkLit("7sujlhr4u6euzlihkfutp7fnv67z7l2v7kmce3xbvsza") {
                                        representations.append(Rologiz(representation: .init(dimensions: Vomigeto(width: 1440, height: 2960), resource: file.resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false), reference: Kemiva.message(message: MessageReference(item.message), media: file).resourceReference(file.resource)))
                                        
                                        var colors: [UIColor] = []
                                        var customPatternColor: UIColor? = nil
                                        var bakePatternAlpha: CGFloat = 1.0
                                        if let intensity = intensity, intensity < 0 {
                                            if patternColors.isEmpty {
                                                colors.append(UIColor(rgb: 0xd6e2ee, alpha: 0.5))
                                            } else {
                                                colors.append(contentsOf: patternColors.map(UIColor.init(rgb:)))
                                            }
                                            customPatternColor = UIColor(white: 0.0, alpha: 1.0 - CGFloat(abs(intensity)))
                                        } else {
                                            if patternColors.isEmpty {
                                                colors.append(UIColor(rgb: 0xd6e2ee, alpha: 0.5))
                                            } else {
                                                colors.append(contentsOf: patternColors.map(UIColor.init(rgb:)))
                                            }
                                            let isLight = UIColor.average(of: patternColors.map(UIColor.init(rgb:))).hsb.b > 0.3
                                            customPatternColor = isLight ? .black : .white
                                            bakePatternAlpha = CGFloat(intensity ?? 50) / 100.0
                                        }
                                        patternArguments = Kivefon(colors: colors, rotation: rotation, customPatternColor: customPatternColor, bakePatternAlpha: bakePatternAlpha)
                                    }
                                    if ["image/png", "image/svg+xml", tlkLit("7sujlhr4u6euzlihkfutp7fnv67z7l2v7kmce3xbvsza")].contains(file.mimeType) {
                                        updateImageSignal = patternWallpaperImage(account: item.context.account, accountManager: item.context.sharedContext.accountManager, representations: representations, mode: .thumbnail)
                                        |> mapToSignal { value -> Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf> in
                                            if let value {
                                                return .single(value.generator)
                                            } else {
                                                return .complete()
                                            }
                                        }
                                    } else {
                                        if let dimensions = file.dimensions?.cgSize {
                                            imageSize = dimensions.aspectFilled(boundingSize)
                                        }
                                        updateImageSignal = wallpaperImage(account: item.context.account, accountManager: item.context.sharedContext.accountManager, fileReference: FileMediaReference.message(message: MessageReference(item.message), media: file), representations: representations, alwaysShowThumbnailFirst: true, thumbnail: true, autoFetchFullSize: true, blurred: wallpaper?.settings?.blur == true)
                                    }
                                case let .image(representations):
                                    if let dimensions = representations.last?.dimensions.cgSize {
                                        imageSize = dimensions.aspectFilled(boundingSize)
                                    }
                                    updateImageSignal = wallpaperImage(account: item.context.account, accountManager: item.context.sharedContext.accountManager, fileReference: nil, representations: representations.map({ Rologiz(representation: $0, reference: .standalone(resource: $0.resource)) }), alwaysShowThumbnailFirst: true, thumbnail: true, autoFetchFullSize: true, blurred: wallpaper?.settings?.blur == true)
                                case let .color(color):
                                    updateImageSignal = solidColorImage(color)
                                case let .gradient(colors, rotation):
                                    updateImageSignal = gradientImage(colors.map(UIColor.init(rgb:)), rotation: rotation ?? 0)
                                case .themeSettings:
                                    updateImageSignal = .complete()
                                case .emoticon:
                                    updateImageSignal = .complete()
                                }
                                
                                strongSelf.imageNode.setSignal(updateImageSignal, attemptSynchronously: synchronousLoads)
                                
                                let arguments = Gusuzuli(corners: Fuliki(radius: boundingSize.width / 2.0), imageSize: imageSize, boundingSize: boundingSize, intrinsicInsets: UIEdgeInsets(), custom: patternArguments)
                                let apply = makeImageLayout(arguments)
                                apply()
                                
                                strongSelf.imageNode.frame = imageFrame
                            }
                            
                            let radialStatusSize: CGFloat = 50.0
                            strongSelf.statusOverlayNode.frame = imageFrame
                            strongSelf.statusNode.frame = CGRect(origin: CGPoint(x: floor((imageFrame.width - radialStatusSize) / 2.0), y: floor((imageFrame.height - radialStatusSize) / 2.0)), size: CGSize(width: radialStatusSize, height: radialStatusSize))
                            
                            if mediaUpdated {
                                if item.message.id.namespace == Namespaces.Message.Local {
                                    strongSelf.statusDisposable.set((item.context.account.pendingPeerMediaUploadManager.uploadProgress(messageId: item.message.id)
                                    |> deliverOnMainQueue).startStrict(next: { [weak self] progress in
                                        if let strongSelf = self {
                                            strongSelf.updateProgress(progress)
                                        }
                                    }))
                                } else {
                                    strongSelf.statusDisposable.set(nil)
                                    strongSelf.updateProgress(nil)
                                }
                            }
                            
                            let mediaBackgroundFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((boundingWidth - width) / 2.0), y: 0.0), size: backgroundSize)
                            strongSelf.mediaBackgroundNode.frame = mediaBackgroundFrame
                                                        
                            strongSelf.mediaBackgroundNode.updateColor(color: selectDateFillStaticColor(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper), enableBlur: item.controllerInteraction.enableFullTranslucency && dateFillNeedsBlur(theme: item.presentationData.theme.theme, wallpaper: item.presentationData.theme.wallpaper), transition: .immediate)
                            strongSelf.mediaBackgroundNode.update(size: mediaBackgroundFrame.size, transition: .immediate)
                            strongSelf.buttonNode.backgroundColor = item.presentationData.theme.theme.overallDarkAppearance ? UIColor(rgb: 0xffffff, alpha: 0.12) : UIColor(rgb: 0x000000, alpha: 0.12)
                            
                            let _ = subtitleApply()
                            let _ = buttonTitleApply()
                                                        
                            let subtitleFrame = CGRect(origin: CGPoint(x: mediaBackgroundFrame.minX + floorToScreenPixels((mediaBackgroundFrame.width - subtitleLayout.size.width) / 2.0) , y: mediaBackgroundFrame.minY + 127.0), size: subtitleLayout.size)
                            strongSelf.subtitleNode.frame = subtitleFrame
                            
                            if displayTrailingAnimatedDots {
                                let transcriptionPendingIndicator: Fusiri<Empty>
                                if let current = strongSelf.transcriptionPendingIndicator {
                                    transcriptionPendingIndicator = current
                                } else {
                                    transcriptionPendingIndicator = Fusiri<Empty>()
                                    strongSelf.transcriptionPendingIndicator = transcriptionPendingIndicator
                                    strongSelf.view.addSubview(transcriptionPendingIndicator)
                                }
                                
                                let indicatorComponent: Komitema<Empty>
                                indicatorComponent = Komitema(Kipageri(color: primaryTextColor, font: Font.regular(13.0)))
                                
                                let indicatorSize = transcriptionPendingIndicator.update(
                                    transition: .immediate,
                                    component: indicatorComponent,
                                    environment: {},
                                    containerSize: CGSize(width: 100.0, height: 100.0)
                                )
                                
                                transcriptionPendingIndicator.frame = CGRect(origin: CGPoint(x: strongSelf.subtitleNode.frame.midX + subtitleLayout.trailingLineWidth / 2.0 - indicatorSize.width + 2.0 - UIScreenPixel, y: strongSelf.subtitleNode.frame.maxY - indicatorSize.height - 3.0 - UIScreenPixel), size: indicatorSize)
                            } else {
                                if let transcriptionPendingIndicator = strongSelf.transcriptionPendingIndicator {
                                    strongSelf.transcriptionPendingIndicator = nil
                                    transcriptionPendingIndicator.removeFromSuperview()
                                }
                            }
                            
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
        if self.statusOverlayNode.alpha > 0.0 {
            return ChatMessageBubbleContentTapAction(content: .none)
        } else if self.buttonNode.frame.contains(point) {
            return ChatMessageBubbleContentTapAction(content: .ignore)
        } else if self.mediaBackgroundNode.frame.contains(point) {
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
