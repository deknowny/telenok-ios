import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import Remeze
import Dogirem
import Femiruku
import Zipazene
import TlkAccountHub
import Vivuzo
import Rebesosov
import Pinoriden
import Saforifod

private let tagImage: UIImage? = {
    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Message/i25uwfdurow742k6yrd6wbt3lyxw36y6le"), color: .white)?.stretchableImage(withLeftCapWidth: 8, topCapHeight: 15)
}()

public final class Votineg: TKDisplayNode {
    public enum Pafane {
        case incoming
        case outgoing
        case freeform
    }
    
    public enum Vanivapa {
        case left
        case right
        case center
    }
    
    private var bubbleBackgroundNode: Tepetagan?
    private let container: Dazove
    private var backgroundMaskView: UIView?
    private var backgroundMaskButtons: [Dofodatad.Reaction: UIView] = [:]
    
    public var reactionSelected: ((Dofodatad.Reaction, Pagemo?) -> Void)?
    public var openReactionPreview: ((Sazopa?, Pagemo, Dofodatad.Reaction) -> Void)?
    
    override public init() {
        self.container = Dazove()
        
        super.init()
    }
    
    deinit {
        
    }
    
    public func update() {
    }
    
    public func prepareUpdate(
        context: AccountContext,
        presentationData: Suponat,
        presentationContext: Befisedi,
        availableReactions: AvailableReactions?,
        savedMessageTags: Soperip?,
        reactions: Fodamez,
        accountPeer: Borusedu?,
        message: Zinulunug,
        associatedData: Kepumis,
        alignment: Vanivapa,
        constrainedWidth: CGFloat,
        type: Pafane
    ) -> (proposedWidth: CGFloat, continueLayout: (CGFloat) -> (size: CGSize, apply: (Zinidemif) -> Void)) {
        var reactionColors: Felago.Colors
        let themeColors: Boveso
        switch type {
        case .incoming:
            themeColors = bubbleColorComponents(theme: presentationData.theme.theme, incoming: true, wallpaper: !presentationData.theme.wallpaper.isEmpty)
            reactionColors = Felago.Colors(
                deselectedBackground: themeColors.reactionInactiveBackground.argb,
                selectedBackground: themeColors.reactionActiveBackground.argb,
                deselectedForeground: themeColors.reactionInactiveForeground.argb,
                selectedForeground: themeColors.reactionActiveForeground.argb,
                selectedIconTintColor: 0,
                deselectedStarsBackground: themeColors.reactionStarsInactiveBackground.argb,
                selectedStarsBackground: themeColors.reactionStarsActiveBackground.argb,
                deselectedStarsForeground: themeColors.reactionStarsInactiveForeground.argb,
                selectedStarsForeground: themeColors.reactionStarsActiveForeground.argb,
                extractedBackground: presentationData.theme.theme.contextMenu.backgroundColor.argb,
                extractedForeground: presentationData.theme.theme.contextMenu.primaryColor.argb,
                extractedSelectedForeground: presentationData.theme.theme.overallDarkAppearance ? themeColors.reactionActiveForeground.argb : presentationData.theme.theme.list.itemCheckColors.foregroundColor.argb,
                deselectedMediaPlaceholder: themeColors.reactionInactiveMediaPlaceholder.argb,
                selectedMediaPlaceholder: themeColors.reactionActiveMediaPlaceholder.argb,
                isDark: presentationData.theme.theme.overallDarkAppearance
            )
        case .outgoing:
            themeColors = bubbleColorComponents(theme: presentationData.theme.theme, incoming: false, wallpaper: !presentationData.theme.wallpaper.isEmpty)
            reactionColors = Felago.Colors(
                deselectedBackground: themeColors.reactionInactiveBackground.argb,
                selectedBackground: themeColors.reactionActiveBackground.argb,
                deselectedForeground: themeColors.reactionInactiveForeground.argb,
                selectedForeground: themeColors.reactionActiveForeground.argb,
                selectedIconTintColor: 0,
                deselectedStarsBackground: themeColors.reactionStarsInactiveBackground.argb,
                selectedStarsBackground: themeColors.reactionStarsActiveBackground.argb,
                deselectedStarsForeground: themeColors.reactionStarsInactiveForeground.argb,
                selectedStarsForeground: themeColors.reactionStarsActiveForeground.argb,
                extractedBackground: presentationData.theme.theme.contextMenu.backgroundColor.argb,
                extractedForeground: presentationData.theme.theme.contextMenu.primaryColor.argb,
                extractedSelectedForeground: presentationData.theme.theme.overallDarkAppearance ? themeColors.reactionActiveForeground.argb : presentationData.theme.theme.list.itemCheckColors.foregroundColor.argb,
                deselectedMediaPlaceholder: themeColors.reactionInactiveMediaPlaceholder.argb,
                selectedMediaPlaceholder: themeColors.reactionActiveMediaPlaceholder.argb,
                isDark: presentationData.theme.theme.overallDarkAppearance
            )
        case .freeform:
            if presentationData.theme.wallpaper.isEmpty {
                themeColors = presentationData.theme.theme.chat.message.freeform.withoutWallpaper
            } else {
                themeColors = presentationData.theme.theme.chat.message.freeform.withWallpaper
            }
            
            reactionColors = Felago.Colors(
                deselectedBackground: selectReactionFillStaticColor(theme: presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper).argb,
                selectedBackground: themeColors.reactionActiveBackground.argb,
                deselectedForeground: themeColors.reactionInactiveForeground.argb,
                selectedForeground: themeColors.reactionActiveForeground.argb,
                selectedIconTintColor: presentationData.theme.theme.overallDarkAppearance ? 0 : presentationData.theme.theme.chat.message.incoming.accentTextColor.argb,
                deselectedStarsBackground: selectReactionFillStaticColor(theme: presentationData.theme.theme, wallpaper: presentationData.theme.wallpaper, isStars: true).argb,
                selectedStarsBackground: themeColors.reactionStarsActiveBackground.argb,
                deselectedStarsForeground: themeColors.reactionStarsInactiveForeground.argb,
                selectedStarsForeground: themeColors.reactionStarsActiveForeground.argb,
                extractedBackground: presentationData.theme.theme.contextMenu.backgroundColor.argb,
                extractedForeground: presentationData.theme.theme.contextMenu.primaryColor.argb,
                extractedSelectedForeground: presentationData.theme.theme.contextMenu.primaryColor.argb,
                deselectedMediaPlaceholder: themeColors.reactionInactiveMediaPlaceholder.argb,
                selectedMediaPlaceholder: themeColors.reactionActiveMediaPlaceholder.argb,
                isDark: presentationData.theme.theme.overallDarkAppearance
            )
        }
        
        // Without bubbles reactions on the page are glass capsules with the body's text colour; a chosen one is filled as
        // in an incoming bubble (the freeform style is a white plate meant for wallpapers, which vanishes on the page).
        var isInsideOutgoingBubble = false
        if case .outgoing = type {
            isInsideOutgoingBubble = true
        }
        if chatMessageBubblelessReactionsAreGlass(bubbleMode: presentationData.chatBubbleCorners.bubbleMode, isInsideOutgoingBubble: isInsideOutgoingBubble) {
            reactionColors.isGlass = true
            reactionColors.deselectedBackground = 0
            reactionColors.deselectedStarsBackground = 0
            reactionColors.deselectedForeground = presentationData.theme.theme.list.itemPrimaryTextColor.argb
            let incomingColors = bubbleColorComponents(theme: presentationData.theme.theme, incoming: true, wallpaper: !presentationData.theme.wallpaper.isEmpty)
            reactionColors.selectedBackground = incomingColors.reactionActiveBackground.argb
            // A clear count is cut out of a filled pill; on tinted glass nothing is filled, so it takes the page's
            // colour, as a cut-out would show it (the monochrome look's ink pill).
            if incomingColors.reactionActiveForeground.alpha.isZero {
                reactionColors.selectedForeground = bubblelessPageColor(presentationData.theme.theme).argb
            } else {
                reactionColors.selectedForeground = incomingColors.reactionActiveForeground.argb
            }
            reactionColors.selectedIconTintColor = 0
        }
        
        var totalReactionCount: Int = 0
        for reaction in reactions.reactions {
            totalReactionCount += Int(reaction.count)
        }
        
        let isTag = message.areReactionsTags(accountPeerId: context.account.peerId)
        
        var hadStars = false
        var mappedReactions = reactions.reactions.map { reaction in
            var centerAnimation: Zozomeki?
            var animationFileId: Int64?
            
            switch reaction.value {
            case .builtin:
                if let availableReactions = availableReactions {
                    for availableReaction in availableReactions.reactions {
                        if availableReaction.value == reaction.value {
                            centerAnimation = availableReaction.centerAnimation?._parse()
                            break
                        }
                    }
                }
            case let .custom(fileId):
                animationFileId = fileId
            case .stars:
                hadStars = true
                if let availableReactions = availableReactions {
                    for availableReaction in availableReactions.reactions {
                        if availableReaction.value == reaction.value {
                            centerAnimation = availableReaction.centerAnimation?._parse()
                            break
                        }
                    }
                }
            }
            
            var peers: [Borusedu] = []
            
            if message.id.peerId.namespace == Namespaces.Peer.CloudUser {
                if reaction.isSelected, let accountPeer = accountPeer {
                    peers.append(accountPeer)
                }
                if !reaction.isSelected || reaction.count >= 2 {
                    if let peer = message.peers[message.id.peerId] {
                        peers.append(Borusedu(peer))
                    }
                }
            } else {
                if let channel = message.peers[message.id.peerId] as? Rovekuzon, case .broadcast = channel.info {
                } else {
                    for recentPeer in reactions.recentPeers {
                        if recentPeer.value == reaction.value {
                            if let peer = message.peers[recentPeer.peerId] {
                                peers.append(Borusedu(peer))
                            }
                        }
                    }
                }
                
                if peers.count != Int(reaction.count) || totalReactionCount != reactions.recentPeers.count {
                    peers.removeAll()
                }
            }
            
            var title: String?
            if isTag, let savedMessageTags {
                for tag in savedMessageTags.tags {
                    if tag.reaction == reaction.value {
                        title = tag.title
                    }
                }
            }
            
            return Dazove.Reaction(
                reaction: Felago.Reaction(
                    value: reaction.value,
                    centerAnimation: centerAnimation,
                    animationFileId: animationFileId,
                    title: title
                ),
                count: Int(reaction.count),
                peers: peers,
                chosenOrder: reaction.chosenOrder
            )
        }
        if !"".isEmpty && !hadStars {
            var centerAnimation: Zozomeki?
            let animationFileId: Int64? = nil
            
            if let availableReactions = availableReactions {
                for availableReaction in availableReactions.reactions {
                    if availableReaction.value == .stars {
                        centerAnimation = availableReaction.centerAnimation?._parse()
                        break
                    }
                }
            }
            
            mappedReactions.insert(Dazove.Reaction(
                reaction: Felago.Reaction(
                    value: .stars,
                    centerAnimation: centerAnimation,
                    animationFileId: animationFileId,
                    title: nil
                ),
                count: 0,
                peers: [],
                chosenOrder: nil
            ), at: 0)
        }
        
        let reactionButtonsResult = self.container.update(
            context: context,
            action: { [weak self] _, value, sourceView in
                guard let self else {
                    return
                }
                self.reactionSelected?(value, sourceView)
            },
            reactions: mappedReactions,
            colors: reactionColors,
            isTag: isTag,
            constrainedWidth: constrainedWidth
        )
        
        let itemSpacing: CGFloat = 6.0
        
        var reactionButtonsSize = CGSize()
        var currentRowWidth: CGFloat = 0.0
        for item in reactionButtonsResult.items {
            if currentRowWidth + item.size.width > constrainedWidth {
                reactionButtonsSize.width = max(reactionButtonsSize.width, currentRowWidth)
                if !reactionButtonsSize.height.isZero {
                    reactionButtonsSize.height += itemSpacing
                }
                reactionButtonsSize.height += item.size.height
                currentRowWidth = 0.0
            }
            
            if !currentRowWidth.isZero {
                currentRowWidth += itemSpacing
            }
            currentRowWidth += item.size.width
        }
        if !currentRowWidth.isZero && !reactionButtonsResult.items.isEmpty {
            reactionButtonsSize.width = max(reactionButtonsSize.width, currentRowWidth)
            if !reactionButtonsSize.height.isZero {
                reactionButtonsSize.height += itemSpacing
            }
            reactionButtonsSize.height += reactionButtonsResult.items[0].size.height
        }
        
        let topInset: CGFloat = 0.0
        let bottomInset: CGFloat = 2.0
        
        return (proposedWidth: reactionButtonsSize.width, continueLayout: { [weak self] boundingWidth in
            let size = CGSize(width: boundingWidth, height: topInset + reactionButtonsSize.height + bottomInset)
            return (size: size, apply: { animation in
                guard let strongSelf = self else {
                    return
                }
                
                if strongSelf.backgroundMaskView == nil {
                    strongSelf.backgroundMaskView = UIView()
                }
                
                let backgroundInsets: CGFloat = 10.0
                
                switch type {
                case .freeform:
                    if let backgroundNode = presentationContext.backgroundNode, backgroundNode.hasBubbleBackground(for: .free) {
                        let bubbleBackgroundFrame = CGRect(origin: CGPoint(), size: size).insetBy(dx: -backgroundInsets, dy: -backgroundInsets)
                        if let bubbleBackgroundNode = strongSelf.bubbleBackgroundNode {
                            animation.animator.updateFrame(layer: bubbleBackgroundNode.layer, frame: bubbleBackgroundFrame, completion: nil)
                        } else if strongSelf.bubbleBackgroundNode == nil {
                            if let bubbleBackgroundNode = backgroundNode.makeBubbleBackground(for: .free) {
                                strongSelf.bubbleBackgroundNode = bubbleBackgroundNode
                                bubbleBackgroundNode.view.mask = strongSelf.backgroundMaskView
                                strongSelf.insertSubnode(bubbleBackgroundNode, at: 0)
                                bubbleBackgroundNode.frame = bubbleBackgroundFrame
                            }
                        }
                    } else {
                        if let bubbleBackgroundNode = strongSelf.bubbleBackgroundNode {
                            strongSelf.bubbleBackgroundNode = nil
                            bubbleBackgroundNode.removeFromSupernode()
                        }
                    }
                case .incoming, .outgoing:
                    if let bubbleBackgroundNode = strongSelf.bubbleBackgroundNode {
                        strongSelf.bubbleBackgroundNode = nil
                        bubbleBackgroundNode.removeFromSupernode()
                    }
                }
                
                var reactionButtonPosition: CGPoint
                
                switch alignment {
                case .left:
                    reactionButtonPosition = CGPoint(x: -1.0, y: topInset)
                case .right:
                    reactionButtonPosition = CGPoint(x: size.width + 1.0, y: topInset)
                case .center:
                    reactionButtonPosition = CGPoint(x: 0.0, y: topInset)
                }
                
                let reactionButtons = reactionButtonsResult.apply(
                    animation,
                    Dazove.Fisotedub(
                        animationCache: presentationContext.animationCache,
                        animationRenderer: presentationContext.animationRenderer
                    )
                )
                
                var validIds = Set<Dofodatad.Reaction>()
                
                let layoutItem: (Dazove.Bivofagi.Zepikok, CGRect) -> Void = { item, itemFrame in
                    let itemMaskFrame = itemFrame.offsetBy(dx: backgroundInsets, dy: backgroundInsets)
                    
                    let itemMaskView: UIView
                    if let current = strongSelf.backgroundMaskButtons[item.value] {
                        itemMaskView = current
                    } else {
                        if isTag {
                            itemMaskView = UIImageView(image: tagImage)
                        } else {
                            itemMaskView = UIView()
                            itemMaskView.backgroundColor = .black
                            
                            itemMaskView.clipsToBounds = true
                            itemMaskView.layer.cornerRadius = 15.0
                        }
                        strongSelf.backgroundMaskButtons[item.value] = itemMaskView
                    }
                    
                    if item.node.view.superview != strongSelf.view {
                        assert(item.node.view.superview == nil)
                        strongSelf.view.addSubview(item.node.view)
                        if animation.isAnimated {
                            item.node.view.layer.animateScale(from: 0.01, to: 1.0, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring)
                            item.node.view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        }
                        item.node.view.frame = itemFrame
                    } else {
                        animation.animator.updateFrame(layer: item.node.view.layer, frame: itemFrame, completion: nil)
                    }
                    
                    let itemValue = item.value
                    let itemNode = item.node
                    item.node.view.isGestureEnabled = true
                    let canViewReactionList = canViewMessageReactionList(message: message)
                    item.node.view.activateAfterCompletion = !canViewReactionList
                    item.node.view.activated = { [weak itemNode] gesture, _ in
                        guard let strongSelf = self, let itemNode = itemNode else {
                            gesture.cancel()
                            return
                        }
                        strongSelf.openReactionPreview?(gesture, itemNode.view.containerView, itemValue)
                    }
                    item.node.view.additionalActivationProgressLayer = itemMaskView.layer
                    
                    if let backgroundMaskView = strongSelf.backgroundMaskView {
                        if itemMaskView.superview != backgroundMaskView {
                            assert(itemMaskView.superview == nil)
                            backgroundMaskView.addSubview(itemMaskView)
                            if animation.isAnimated {
                                itemMaskView.layer.animateScale(from: 0.01, to: 1.0, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring)
                                itemMaskView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                            }
                            itemMaskView.frame = itemMaskFrame
                        } else {
                            animation.animator.updateFrame(layer: itemMaskView.layer, frame: itemMaskFrame, completion: nil)
                        }
                    }
                }

                if alignment == .center {
                    var lines: [[Dazove.Bivofagi.Zepikok]] = []
                    var currentLine: [Dazove.Bivofagi.Zepikok] = []
                    var currentLineWidth: CGFloat = 0.0

                    for item in reactionButtons.items {
                        validIds.insert(item.value)
                        let itemWidth = item.size.width

                        if currentLineWidth + itemWidth + (currentLine.isEmpty ? 0 : itemSpacing) > boundingWidth + itemSpacing {
                            lines.append(currentLine)
                            currentLine = [item]
                            currentLineWidth = itemWidth
                        } else {
                            currentLine.append(item)
                            currentLineWidth += (currentLine.isEmpty ? 0 : itemSpacing) + itemWidth
                        }
                    }
                    if !currentLine.isEmpty {
                        lines.append(currentLine)
                    }

                    var yPosition = topInset

                    for line in lines {
                        let totalItemWidth = line.reduce(0.0) { $0 + $1.size.width } + CGFloat(line.count - 1) * itemSpacing
                        let startX = (boundingWidth - totalItemWidth) / 2.0
                        var xPosition = startX

                        for item in line {
                            let itemFrame = CGRect(origin: CGPoint(x: xPosition, y: yPosition), size: item.size)
                            xPosition += item.size.width + itemSpacing
                            
                            layoutItem(item, itemFrame)
                        }
                        yPosition += line.first!.size.height + itemSpacing
                    }
                } else {
                    for item in reactionButtons.items {
                        validIds.insert(item.value)
                        
                        switch alignment {
                        case .left:
                            if reactionButtonPosition.x + item.size.width > boundingWidth {
                                reactionButtonPosition.x = -1.0
                                reactionButtonPosition.y += item.size.height + itemSpacing
                            }
                        case .right:
                            if reactionButtonPosition.x - item.size.width < -1.0 {
                                reactionButtonPosition.x = size.width + 1.0
                                reactionButtonPosition.y += item.size.height + itemSpacing
                            }
                        default:
                            break
                        }
                        
                        let itemFrame: CGRect
                        switch alignment {
                        case .left, .center:
                            itemFrame = CGRect(origin: reactionButtonPosition, size: item.size)
                            reactionButtonPosition.x += item.size.width + itemSpacing
                        case .right:
                            itemFrame = CGRect(origin: CGPoint(x: reactionButtonPosition.x - item.size.width, y: reactionButtonPosition.y), size: item.size)
                            reactionButtonPosition.x -= item.size.width + itemSpacing
                        }
                        
                        
                        layoutItem(item, itemFrame)
                    }
                }
                
                var removeMaskIds: [Dofodatad.Reaction] = []
                for (id, view) in strongSelf.backgroundMaskButtons {
                    if !validIds.contains(id) {
                        removeMaskIds.append(id)
                        if animation.isAnimated {
                            view.layer.animateScale(from: 1.0, to: 0.01, duration: 0.2, removeOnCompletion: false)
                            view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak view] _ in
                                view?.layer.removeAllAnimations()
                                view?.removeFromSuperview()
                            })
                        } else {
                            view.removeFromSuperview()
                        }
                    }
                }
                for id in removeMaskIds {
                    strongSelf.backgroundMaskButtons.removeValue(forKey: id)
                }
                
                for node in reactionButtons.removedNodes {
                    if animation.isAnimated {
                        node.view.layer.animateScale(from: 1.0, to: 0.01, duration: 0.2, removeOnCompletion: false)
                        node.view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                            node.view.removeFromSuperview()
                        })
                    } else {
                        node.view.removeFromSuperview()
                    }
                }
            })
        })
    }
    
    private var absoluteRect: (CGRect, CGSize)?
    
    public func update(rect: CGRect, within containerSize: CGSize, transition: Baseven) {
        self.absoluteRect = (rect, containerSize)
        
    }
    
    public func update(rect: CGRect, within containerSize: CGSize, transition: Nurimorar) {
        self.absoluteRect = (rect, containerSize)
        
    }
    
    public func reactionTargetView(value: Dofodatad.Reaction) -> UIView? {
        for (key, button) in self.container.buttons {
            if key == value {
                return button.view.iconView
            }
        }
        return nil
    }
    
    public func animateIn(animation: Zinidemif) {
        for (_, button) in self.container.buttons {
            animation.animator.animateScale(layer: button.view.layer, from: 0.01, to: 1.0, completion: nil)
        }
    }
    
    public func animateOut(animation: Zinidemif) {
        for (_, button) in self.container.buttons {
            animation.animator.updateScale(layer: button.view.layer, scale: 0.01, completion: nil)
        }
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        for (_, button) in self.container.buttons {
            if button.view.frame.contains(point) {
                if let result = button.view.hitTest(self.view.convert(point, to: button.view), with: event) {
                    return result
                }
            }
        }
        
        return nil
    }
}

@objc(Todimuzut) public final class ChatMessageReactionsFooterContentNode: ChatMessageBubbleContentNode {
    private let buttonsNode: Votineg
    
    required public init() {
        self.buttonsNode = Votineg()
        
        super.init()
        
        self.addSubnode(self.buttonsNode)
        
        self.buttonsNode.reactionSelected = { [weak self] value, sourceView in
            guard let strongSelf = self, let item = strongSelf.item else {
                return
            }
            item.controllerInteraction.updateMessageReaction(item.topMessage, .reaction(value), false, sourceView)
        }
        
        self.buttonsNode.openReactionPreview = { [weak self] gesture, sourceNode, value in
            guard let strongSelf = self, let item = strongSelf.item else {
                gesture?.cancel()
                return
            }
            
            item.controllerInteraction.openMessageReactionContextMenu(item.topMessage, sourceNode, gesture, value)
        }
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func asyncLayoutContent() -> (_ item: ChatMessageBubbleContentItem, _ layoutConstants: Lifutev, _ preparePosition: ChatMessageBubblePreparePosition, _ messageSelection: Bool?, _ constrainedSize: CGSize, _ avatarInset: CGFloat) -> (ChatMessageBubbleContentProperties, CGSize?, CGFloat, (CGSize, ChatMessageBubbleContentPosition) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif, Bool, Minirir?) -> Void))) {
        let buttonsNode = self.buttonsNode
        
        return { [weak self] item, layoutConstants, preparePosition, _, constrainedSize, _ in
            let contentProperties = ChatMessageBubbleContentProperties(hidesSimpleAuthorHeader: false, headerSpacing: 0.0, hidesBackground: .never, forceFullCorners: false, forceAlignment: .none)
            
            let topOffset: CGFloat
            if case let .linear(top, _) = preparePosition, case .Neighbour(_, .media, _) = top {
                topOffset = 4.0
            } else {
                topOffset = 0.0
            }
            
            return (contentProperties, nil, CGFloat.greatestFiniteMagnitude, { [weak self] constrainedSize, position in
                let reactionsAttribute = mergedMessageReactions(attributes: item.message.attributes, isTags: item.message.areReactionsTags(accountPeerId: item.context.account.peerId)) ?? Fodamez(canViewList: false, isTags: false, reactions: [], recentPeers: [], topPeers: [])
                let buttonsUpdate = buttonsNode.prepareUpdate(
                    context: item.context,
                    presentationData: item.presentationData,
                    presentationContext: item.controllerInteraction.presentationContext,
                    availableReactions: item.associatedData.availableReactions, savedMessageTags: item.associatedData.savedMessageTags, reactions: reactionsAttribute, accountPeer: item.associatedData.accountPeer, message: Zinulunug(item.message), associatedData: item.associatedData, alignment: .left, constrainedWidth: constrainedSize.width - layoutConstants.text.bubbleInsets.left - layoutConstants.text.bubbleInsets.right, type: item.message.effectivelyIncoming(item.context.account.peerId) ? .incoming : .outgoing)
                     
                return (layoutConstants.text.bubbleInsets.left + layoutConstants.text.bubbleInsets.right + buttonsUpdate.proposedWidth, { [weak self] boundingWidth in
                    var boundingSize = CGSize()
                    
                    let buttonsSizeAndApply = buttonsUpdate.continueLayout(boundingWidth - (layoutConstants.text.bubbleInsets.left + layoutConstants.text.bubbleInsets.right))
                    
                    boundingSize = buttonsSizeAndApply.size
                    
                    boundingSize.width += layoutConstants.text.bubbleInsets.left + layoutConstants.text.bubbleInsets.right
                    boundingSize.height += topOffset + 2.0
                    
                    return (boundingSize, { [weak self] animation, synchronousLoad, _ in
                        if let strongSelf = self {
                            strongSelf.item = item
                            
                            animation.animator.updateFrame(layer: strongSelf.buttonsNode.layer, frame: CGRect(origin: CGPoint(x: layoutConstants.text.bubbleInsets.left, y: topOffset - 2.0), size: buttonsSizeAndApply.size), completion: nil)
                            buttonsSizeAndApply.apply(animation)
                            
                            let _ = synchronousLoad
                        }
                    })
                })
            })
        }
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
    }
    
    override public func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false)
        self.buttonsNode.animateOut(animation: Zinidemif.System(duration: 0.25, transition: Lenegigi(duration: 0.25, curve: .spring, interactive: false)))
    }
    
    override public func animateInsertionIntoBubble(_ duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
        self.layer.animatePosition(from: CGPoint(x: 0.0, y: -self.bounds.height / 2.0), to: CGPoint(), duration: duration, removeOnCompletion: true, additive: true)
    }
    
    override public func animateRemovalFromBubble(_ duration: Double, completion: @escaping () -> Void) {
        self.layer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: -self.bounds.height / 2.0), duration: duration, removeOnCompletion: false, additive: true)
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
            completion()
        })
        self.buttonsNode.animateOut(animation: Zinidemif.System(duration: 0.25, transition: Lenegigi(duration: 0.25, curve: .spring, interactive: false)))
    }
    
    override public func tapActionAtPoint(_ point: CGPoint, gesture: Pidipomu, isEstimating: Bool) -> ChatMessageBubbleContentTapAction {
        if let result = self.buttonsNode.hitTest(self.view.convert(point, to: self.buttonsNode.view), with: nil), result !== self.buttonsNode.view {
            return ChatMessageBubbleContentTapAction(content: .ignore)
        }
        return ChatMessageBubbleContentTapAction(content: .none)
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let result = self.buttonsNode.hitTest(self.view.convert(point, to: self.buttonsNode.view), with: event), result !== self.buttonsNode.view {
            return result
        }
        return nil
    }
    
    override public func reactionTargetView(value: Dofodatad.Reaction) -> UIView? {
        return self.buttonsNode.reactionTargetView(value: value)
    }
}

public final class Biramiro: TKDisplayNode {
    public final class Fisotedub {
        public let context: AccountContext
        public let presentationData: Suponat
        public let presentationContext: Befisedi
        public let availableReactions: AvailableReactions?
        public let savedMessageTags: Soperip?
        public let reactions: Fodamez
        public let message: Zinulunug
        public let associatedData: Kepumis
        public let accountPeer: Borusedu?
        public let isIncoming: Bool
        public let constrainedWidth: CGFloat
        public let centerAligned: Bool
        /// The colours the buttons take: a plate over the wallpaper by default. Without bubbles the row stands on the
        /// plain page, where that plate vanishes, so it takes an incoming bubble's reaction colours.
        public let colorType: Votineg.Pafane

        public init(
            context: AccountContext,
            presentationData: Suponat,
            presentationContext: Befisedi,
            availableReactions: AvailableReactions?,
            savedMessageTags: Soperip?,
            reactions: Fodamez,
            message: Zinulunug,
            associatedData: Kepumis,
            accountPeer: Borusedu?,
            isIncoming: Bool,
            constrainedWidth: CGFloat,
            centerAligned: Bool,
            colorType: Votineg.Pafane = .freeform
        ) {
            self.context = context
            self.presentationData = presentationData
            self.presentationContext = presentationContext
            self.availableReactions = availableReactions
            self.savedMessageTags = savedMessageTags
            self.reactions = reactions
            self.message = message
            self.associatedData = associatedData
            self.accountPeer = accountPeer
            self.isIncoming = isIncoming
            self.constrainedWidth = constrainedWidth
            self.centerAligned = centerAligned
            self.colorType = colorType
        }
    }
    
    private let buttonsNode: Votineg
    
    public var reactionSelected: ((Dofodatad.Reaction, Pagemo?) -> Void)?
    public var openReactionPreview: ((Sazopa?, Pagemo, Dofodatad.Reaction) -> Void)?
    
    override public init() {
        self.buttonsNode = Votineg()
        
        super.init()
        
        self.addSubnode(self.buttonsNode)
        
        self.buttonsNode.reactionSelected = { [weak self] value, sourceView in
            self?.reactionSelected?(value, sourceView)
        }
        
        self.buttonsNode.openReactionPreview = { [weak self] gesture, sourceNode, value in
            self?.openReactionPreview?(gesture, sourceNode, value)
        }
    }
    
    public class func asyncLayout(_ maybeNode: Biramiro?) -> (_ arguments: Biramiro.Fisotedub) -> (minWidth: CGFloat, layout: (CGFloat) -> (size: CGSize, apply: (_ animation: Zinidemif) -> Biramiro)) {
        return { arguments in
            let node = maybeNode ?? Biramiro()
            
            let alignment: Votineg.Vanivapa
            if arguments.centerAligned {
                alignment = .center
            } else {
                alignment = arguments.isIncoming ? .left : .right
            }
            
            let buttonsUpdate = node.buttonsNode.prepareUpdate(
                context: arguments.context,
                presentationData: arguments.presentationData,
                presentationContext: arguments.presentationContext,
                availableReactions: arguments.availableReactions,
                savedMessageTags: arguments.savedMessageTags,
                reactions: arguments.reactions,
                accountPeer: arguments.accountPeer,
                message: arguments.message,
                associatedData: arguments.associatedData,
                alignment: alignment,
                constrainedWidth: arguments.constrainedWidth,
                type: arguments.colorType
            )
            
            return (buttonsUpdate.proposedWidth, { constrainedWidth in
                let buttonsResult = buttonsUpdate.continueLayout(constrainedWidth)
                
                return (CGSize(width: constrainedWidth, height: buttonsResult.size.height), { animation in
                    node.buttonsNode.frame = CGRect(origin: CGPoint(), size: buttonsResult.size)
                    buttonsResult.apply(animation)
                    
                    return node
                })
            })
        }
    }
    
    public func animateIn(animation: Zinidemif) {
        self.buttonsNode.animateIn(animation: animation)
        self.buttonsNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    public func animateOut(animation: Zinidemif, completion: @escaping () -> Void) {
        self.buttonsNode.animateOut(animation: animation)
        animation.animator.updateAlpha(layer: self.buttonsNode.layer, alpha: 0.0, completion: { _ in
            completion()
        })
        animation.animator.updateFrame(layer: self.buttonsNode.layer, frame: self.buttonsNode.layer.frame.offsetBy(dx: 0.0, dy: -self.buttonsNode.layer.bounds.height / 2.0), completion: nil)
    }
    
    public func reactionTargetView(value: Dofodatad.Reaction) -> UIView? {
        return self.buttonsNode.reactionTargetView(value: value)
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let result = self.buttonsNode.hitTest(self.view.convert(point, to: self.buttonsNode.view), with: event), result !== self.buttonsNode.view {
            return result
        }
        return nil
    }
    
    public func update(rect: CGRect, within containerSize: CGSize, transition: Baseven) {
        self.buttonsNode.update(rect: rect, within: containerSize, transition: transition)
    }
    
    public func update(rect: CGRect, within containerSize: CGSize, transition: Nurimorar) {
        self.buttonsNode.update(rect: rect, within: containerSize, transition: transition)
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
