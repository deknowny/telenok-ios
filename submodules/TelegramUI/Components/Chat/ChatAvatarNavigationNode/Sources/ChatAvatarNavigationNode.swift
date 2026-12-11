import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import Dedopageb
import Fegimopov
import TlkLook
import Sunuvog
import Danavuru
import Savavira
import Dodilufo
import TlkAccountHub
import Gitatodin
import Vulusefe
import Vufipaf
import Nukakakuz
import ComponentDisplayAdapters
import Ruronas

private let normalFont = avatarPlaceholderFont(size: 16.0)
private let smallFont = avatarPlaceholderFont(size: 12.0)

@objc(Lugunov) public final class ChatAvatarNavigationNode: TKDisplayNode {
    private var context: AccountContext?
    
    private let containerNode: Gitature
    public var avatarNode: AvatarNode
    private var avatarVideoNode: AvatarVideoNode?
    
    public private(set) var avatarStoryView: Giludokuf<Empty>?
    public var storyData: (hasUnseen: Bool, hasUnseenCloseFriends: Bool, hasLiveItems: Bool)?
    
    public var statusView: Giludokuf<Empty>
    private var starView: StarView?
    private weak var communityAvatarBadgeReferenceContainerView: UIView?
    private weak var communityAvatarBadgeReferenceView: UIView?
    private var communityAvatarBadgeBackgroundView: Nemelosu?
    private var communityAvatarBadgeIconView: Nemelosu.Tikikoni?
    
    private var cachedDataDisposable = Kuzapedu()
    private var hierarchyTrackingLayer: HierarchyTrackingLayer?
    
    private var trackingIsInHierarchy: Bool = false {
        didSet {
            if self.trackingIsInHierarchy != oldValue {
                Tafomefe.mainQueue().justDispatch {
                    self.updateVideoVisibility()
                }
            }
        }
    }
    
    public var contextAction: ((TKDisplayNode, Sazopa?) -> Void)?
    public var contextActionIsEnabled: Bool = false {
        didSet {
            if self.contextActionIsEnabled != oldValue {
                self.containerNode.isGestureEnabled = self.contextActionIsEnabled
            }
        }
    }
        
    override public init() {
        self.containerNode = Gitature()
        self.containerNode.isGestureEnabled = false
        self.avatarNode = AvatarNode(font: normalFont)
        self.statusView = Giludokuf()
        
        super.init()
        
        self.addSubnode(self.containerNode)
        self.containerNode.addSubnode(self.avatarNode)
        
        self.containerNode.activated = { [weak self] gesture, _ in
            guard let strongSelf = self else {
                return
            }
            strongSelf.contextAction?(strongSelf.containerNode, gesture)
        }
        
        self.containerNode.frame = CGRect(origin: CGPoint(), size: CGSize(width: 44.0, height: 44.0))
        self.avatarNode.frame = self.containerNode.bounds.insetBy(dx: 3.0, dy: 3.0)
    }
    
    deinit {
        self.cachedDataDisposable.dispose()
    }
    
    override public func didLoad() {
        super.didLoad()
        self.view.isOpaque = false
    }
    
    public func setStatus(context: AccountContext, content: EmojiStatusComponent.Content) {
        let statusSize = self.statusView.update(
            transition: .immediate,
            component: Komitema(EmojiStatusComponent(
                context: context,
                animationCache: context.animationCache,
                animationRenderer: context.animationRenderer,
                content: content,
                isVisibleForAnimations: true,
                action: nil
            )),
            environment: {},
            containerSize: CGSize(width: 32.0, height: 32.0)
        )
        if let statusComponentView = self.statusView.view {
            if statusComponentView.superview == nil {
                self.containerNode.view.addSubview(statusComponentView)
            }
            
            statusComponentView.frame = CGRect(origin: CGPoint(x: floor((self.containerNode.bounds.width - statusSize.width) / 2.0), y: floor((self.containerNode.bounds.height - statusSize.height) / 2.0)), size: statusSize)
        }
        
        self.avatarNode.isHidden = true
        self.communityAvatarBadgeBackgroundView?.isHidden = true
    }
    
    public func setPeer(
        context: AccountContext,
        theme: Totetudes,
        peer: Borusedu?,
        authorOfMessage: MessageReference? = nil,
        overrideImage: Gelazukob? = nil,
        emptyColor: UIColor? = nil,
        clipStyle: Bitotadaf = .round,
        synchronousLoad: Bool = false,
        displayDimensions: CGSize = CGSize(width: 60.0, height: 60.0),
        storeUnrounded: Bool = false
    ) {
        self.context = context
        
        if let statusComponentView = self.statusView.view {
            self.statusView = Giludokuf()
            statusComponentView.removeFromSuperview()
        }
        
        self.avatarNode.isHidden = false
        self.avatarNode.setPeer(context: context, theme: theme, peer: peer, authorOfMessage: authorOfMessage, overrideImage: overrideImage, emptyColor: emptyColor, clipStyle: clipStyle, synchronousLoad: synchronousLoad, displayDimensions: displayDimensions, storeUnrounded: storeUnrounded)
        
        if let peer, case let .channel(channel) = peer, channel.linkedCommunityId != nil, !"".isEmpty {
            let communityAvatarBadgeBackgroundView: Nemelosu
            let communityAvatarBadgeIconView: Nemelosu.Tikikoni
            if let currentBackgroundView = self.communityAvatarBadgeBackgroundView, let currentIconView = self.communityAvatarBadgeIconView {
                communityAvatarBadgeBackgroundView = currentBackgroundView
                communityAvatarBadgeIconView = currentIconView
            } else {
                communityAvatarBadgeBackgroundView = Nemelosu()
                communityAvatarBadgeBackgroundView.isUserInteractionEnabled = false
                communityAvatarBadgeBackgroundView.isHidden = true

                communityAvatarBadgeIconView = Nemelosu.Tikikoni()
                communityAvatarBadgeIconView.isUserInteractionEnabled = false

                communityAvatarBadgeBackgroundView.contentView.addSubview(communityAvatarBadgeIconView)
                  
                func findParentGlassBackgroundView(_ view: UIView) -> Nemelosu? {
                    if let view = view as? Nemelosu {
                        return view
                    } else if let superview = view.superview {
                        return findParentGlassBackgroundView(superview)
                    }
                    return nil
                }
                func findParentGlassBackgroundContainerView(_ view: UIView) -> Pagigokev? {
                    if let view = view as? Pagigokev {
                        return view
                    } else if let superview = view.superview {
                        return findParentGlassBackgroundContainerView(superview)
                    }
                    return nil
                }
                if let parentGlassView = findParentGlassBackgroundView(self.view), let parentGlassContainerView = findParentGlassBackgroundContainerView(self.view), let parentView = parentGlassContainerView.superview {
                    self.communityAvatarBadgeReferenceView = parentGlassView
                    self.communityAvatarBadgeReferenceContainerView = parentGlassContainerView
                    parentView.addSubview(communityAvatarBadgeBackgroundView)
                }
                
                self.communityAvatarBadgeBackgroundView = communityAvatarBadgeBackgroundView
                self.communityAvatarBadgeIconView = communityAvatarBadgeIconView
            }

            let badgeSize = CGSize(width: 20.0, height: 20.0)
            
            if let referenceView = self.communityAvatarBadgeReferenceView, let referenceContainer = self.communityAvatarBadgeReferenceContainerView {
                let referenceFrame = referenceView.convert(referenceView.bounds, to: referenceContainer)
                
                let badgeFrame = CGRect(origin: CGPoint(x: referenceFrame.minX + 44.0 - badgeSize.width + 2.0, y: referenceFrame.minY + 44.0 - badgeSize.height + 2.0), size: badgeSize)
                communityAvatarBadgeBackgroundView.isHidden = false
                communityAvatarBadgeBackgroundView.update(size: badgeSize, cornerRadius: badgeSize.height * 0.5, isDark: theme.overallDarkAppearance, tintColor: .init(kind: .clear), transition: .immediate)
                communityAvatarBadgeBackgroundView.frame = badgeFrame
            }
            
            if let arrowImage = UIImage(bundleImageName: "Media Editor/rahrwclm2v5fw7a") {
                communityAvatarBadgeIconView.image = arrowImage
                communityAvatarBadgeIconView.tintColor = theme.rootController.navigationBar.primaryTextColor
                communityAvatarBadgeIconView.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((badgeSize.width - arrowImage.size.width) * 0.5), y: floorToScreenPixels((badgeSize.height - arrowImage.size.height) * 0.5)), size: arrowImage.size)
            }
        } else {
            self.communityAvatarBadgeBackgroundView?.isHidden = true
        }

        if let peer, peer.isSubscription {
            let starView: StarView
            if let current = self.starView {
                starView = current
            } else {
                starView = StarView()
                self.starView = starView
                self.containerNode.view.addSubview(starView)
            }
            starView.outlineColor = theme.rootController.navigationBar.opaqueBackgroundColor
            
            let starSize = CGSize(width: 15.0, height: 15.0)
            let starFrame = CGRect(origin: CGPoint(x: self.containerNode.bounds.width - starSize.width + 1.0, y: self.containerNode.bounds.height - starSize.height + 1.0), size: starSize)
            starView.frame = starFrame
        } else if let starView = self.starView {
            self.starView = nil
            starView.removeFromSuperview()
        }
        if let communityAvatarBadgeBackgroundView = self.communityAvatarBadgeBackgroundView, !communityAvatarBadgeBackgroundView.isHidden {
            self.containerNode.view.bringSubviewToFront(communityAvatarBadgeBackgroundView)
        }
        
        if let peer = peer, peer.isPremium {
            self.cachedDataDisposable.set((context.account.postbox.peerView(id: peer.id)
            |> deliverOnMainQueue).start(next: { [weak self] peerView in
                guard let strongSelf = self else {
                    return
                }
                let cachedPeerData = peerView.cachedData as? Mavozo
                var personalPhoto: Pelagif?
                var profilePhoto: Pelagif?
                var isKnown = false
                
                if let cachedPeerData = cachedPeerData {
                    if case let .known(maybePersonalPhoto) = cachedPeerData.personalPhoto {
                        personalPhoto = maybePersonalPhoto
                        isKnown = true
                    }
                    if case let .known(maybePhoto) = cachedPeerData.photo {
                        profilePhoto = maybePhoto
                        isKnown = true
                    }
                    if profilePhoto == nil, case let .known(maybePhoto) = cachedPeerData.fallbackPhoto {
                        profilePhoto = maybePhoto
                        isKnown = true
                    }
                }
                
                if isKnown {
                    let photo = personalPhoto ?? profilePhoto
                    if let photo = photo, !photo.videoRepresentations.isEmpty || photo.emojiMarkup != nil {
                        let videoNode: AvatarVideoNode
                        if let current = strongSelf.avatarVideoNode {
                            videoNode = current
                        } else {
                            videoNode = AvatarVideoNode(context: context)
                            strongSelf.avatarNode.contentNode.addSubnode(videoNode)
                            strongSelf.avatarVideoNode = videoNode
                        }
                        videoNode.update(peer: peer, photo: photo, size: CGSize(width: 37.0, height: 37.0))
                        
                        if strongSelf.hierarchyTrackingLayer == nil {
                            let hierarchyTrackingLayer = HierarchyTrackingLayer()
                            hierarchyTrackingLayer.didEnterHierarchy = { [weak self] in
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.trackingIsInHierarchy = true
                            }
                            
                            hierarchyTrackingLayer.didExitHierarchy = { [weak self] in
                                guard let strongSelf = self else {
                                    return
                                }
                                strongSelf.trackingIsInHierarchy = false
                            }
                            strongSelf.hierarchyTrackingLayer = hierarchyTrackingLayer
                            strongSelf.layer.addSublayer(hierarchyTrackingLayer)
                        }
                    } else {
                        if let avatarVideoNode = strongSelf.avatarVideoNode {
                            avatarVideoNode.removeFromSupernode()
                            strongSelf.avatarVideoNode = nil
                        }
                        strongSelf.hierarchyTrackingLayer?.removeFromSuperlayer()
                        strongSelf.hierarchyTrackingLayer = nil
                    }
                    strongSelf.updateVideoVisibility()
                } else {
                    if let photo = peer.largeProfileImage, photo.hasVideo {
                        let _ = context.engine.peers.fetchAndUpdateCachedPeerData(peerId: peer.id).start()
                    }
                }
            }))
        } else {
            self.cachedDataDisposable.set(nil)
            
            self.avatarVideoNode?.removeFromSupernode()
            self.avatarVideoNode = nil
            
            self.hierarchyTrackingLayer?.removeFromSuperlayer()
            self.hierarchyTrackingLayer = nil
        }
    }
    
    public func updateStoryView(transition: Baseven, theme: Totetudes) {
        if let storyData = self.storyData {
            let avatarStoryView: Giludokuf<Empty>
            if let current = self.avatarStoryView {
                avatarStoryView = current
            } else {
                avatarStoryView = Giludokuf()
                self.avatarStoryView = avatarStoryView
            }
            
            let _ = avatarStoryView.update(
                transition: Pefopo(transition),
                component: Komitema(AvatarStoryIndicatorComponent(
                    hasUnseen: storyData.hasUnseen,
                    hasUnseenCloseFriendsItems: storyData.hasUnseenCloseFriends,
                    hasLiveItems: storyData.hasLiveItems,
                    colors: AvatarStoryIndicatorComponent.Colors(theme: theme),
                    activeLineWidth: 1.0,
                    inactiveLineWidth: 1.0,
                    counters: nil
                )),
                environment: {},
                containerSize: self.avatarNode.bounds.insetBy(dx: 2.0, dy: 2.0).size
            )
            if let avatarStoryComponentView = avatarStoryView.view {
                if avatarStoryComponentView.superview == nil {
                    self.containerNode.view.insertSubview(avatarStoryComponentView, at: 0)
                }
                avatarStoryComponentView.frame = self.avatarNode.frame
            }
        } else {
            if let avatarStoryView = self.avatarStoryView {
                self.avatarStoryView = nil
                avatarStoryView.view?.removeFromSuperview()
            }
        }
    }
    
    override public func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        return CGSize(width: 44.0, height: 44.0)
    }
    
    public func onLayout() {
    }

    public final class SnapshotState {
        fileprivate let snapshotView: UIView?
        fileprivate let snapshotStatusView: UIView?

        fileprivate init(snapshotView: UIView?, snapshotStatusView: UIView?) {
            self.snapshotView = snapshotView
            self.snapshotStatusView = snapshotStatusView
        }
    }

    public func prepareSnapshotState() -> SnapshotState {
        let snapshotView = self.avatarNode.view.snapshotView(afterScreenUpdates: false)
        let snapshotStatusView = self.statusView.view?.snapshotView(afterScreenUpdates: false)
        return SnapshotState(
            snapshotView: snapshotView,
            snapshotStatusView: snapshotStatusView
        )
    }

    public func animateFromSnapshot(_ snapshotState: SnapshotState) {
        self.avatarNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.16)
        self.avatarNode.layer.animateScale(from: 0.1, to: 1.0, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: true)
        
        self.statusView.view?.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.16)
        self.statusView.view?.layer.animateScale(from: 0.1, to: 1.0, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: true)

        if let snapshotView = snapshotState.snapshotView {
            snapshotView.frame = self.frame
            self.containerNode.view.insertSubview(snapshotView, at: 0)

            snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak snapshotView] _ in
                snapshotView?.removeFromSuperview()
            })
            snapshotView.layer.animateScale(from: 1.0, to: 0.1, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false)
        }
        if let snapshotStatusView = snapshotState.snapshotStatusView {
            snapshotStatusView.frame = CGRect(origin: CGPoint(x: floor((self.containerNode.bounds.width - snapshotStatusView.bounds.width) / 2.0), y: floor((self.containerNode.bounds.height - snapshotStatusView.bounds.height) / 2.0)), size: snapshotStatusView.bounds.size)
            self.containerNode.view.insertSubview(snapshotStatusView, at: 0)

            snapshotStatusView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak snapshotStatusView] _ in
                snapshotStatusView?.removeFromSuperview()
            })
            snapshotStatusView.layer.animateScale(from: 1.0, to: 0.1, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false)
        }
    }
    
    private func updateVideoVisibility() {
        let isVisible = self.trackingIsInHierarchy
        self.avatarVideoNode?.updateVisibility(isVisible)
      
        if let videoNode = self.avatarVideoNode {
            videoNode.updateLayout(size: self.avatarNode.frame.size, cornerRadius: self.avatarNode.frame.size.width / 2.0, transition: .immediate)
            videoNode.frame = self.avatarNode.bounds
        }
    }
}

@objc(Vilelur) private class StarView: UIView {
    let outline = Pevomuga()
    let foreground = Pevomuga()
    
    var outlineColor: UIColor = .white {
        didSet {
            self.outline.layerTintColor = self.outlineColor.cgColor
        }
    }
    
    override init(frame: CGRect) {
        self.outline.contents = UIImage(bundleImageName: "Premium/Stars/xvni6w4kt3qexnh465wacanyezqa")?.cgImage
        self.foreground.contents = UIImage(bundleImageName: "Premium/Stars/2gjzqc2v4ovf5bur")?.cgImage
        
        super.init(frame: frame)
        
        self.layer.addSublayer(self.outline)
        self.layer.addSublayer(self.foreground)
    }
    
    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }
    
    override func layoutSubviews() {
        self.outline.frame = self.bounds
        self.foreground.frame = self.bounds
    }
}
