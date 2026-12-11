import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Dedopageb
import Tatene
import Repeliv
import Zezepati
import Mulolumof
import Remeze
import Femiruku
import Zegisoper
import Demoku
import Simivi
import Lipinu
import Gifoti
import Dotobef
import Vivuzo
import Labutenu
import Parupot
import TelenokFeedProtocol

/// What a card asks the screen to do.
final class TelenokFeedInteraction {
    let openPost: (TelenokFeedPost) -> Void
    let openChannel: (TelenokFeedPost) -> Void
    let join: (TelenokFeedPost) -> Void
    let react: (TelenokFeedPost, Dofodatad.Reaction) -> Void
    let comments: (TelenokFeedPost) -> Void
    let openMedia: (TelenokFeedPost, Int, TKDisplayNode) -> Void
    let openUrl: (String) -> Void
    /// «Подробнее» under a cut text: the whole text in place.
    let expand: (TelenokFeedPost) -> Void
    /// A swipe to the left: the post goes to Telegram's own share sheet (as a swipe answers in a chat).
    let share: (TelenokFeedPost) -> Void
    /// A double tap: the reader's default reaction, as a double tap on a message.
    let doubleTap: (TelenokFeedPost, TelenokFeedReactionTarget) -> Void
    /// A tap on what Telegram's bubble draws in the card (a GIF, a voice message, a file, a place): the message opened
    /// as the chat opens it (TelenokFeedBubbleSlot).
    var openMessage: (TelenokFeedPost, Zinulunug, TKDisplayNode) -> Void = { _, _, _ in }
    /// A tap on one of the post's inline buttons (TelenokFeedPostButtons): what the chat does with it; the promise
    /// drives the button's spinner.
    var postButton: (TelenokFeedPost, Zinulunug, Dadabazim, Promise<Bool>) -> Void = { _, _, _, _ in }
    /// A post drawn by Telegram's message item (TelenokFeedChannelPostItem): a person or a channel the post names.
    var openPeer: (Borusedu) -> Void = { _ in }
    /// A tap on one of a post's reaction buttons (a card's or a bubble's): the reaction set, flying to its button as in
    /// a chat. Without a screen of its own it is `react`.
    var reactNative: (TelenokFeedPost, Dofodatad.Reaction, TelenokFeedReactionTarget) -> Void
    /// A double tap on it: the reader's default reaction.
    var reactDefaultNative: (TelenokFeedPost, TelenokFeedReactionTarget) -> Void = { _, _ in }
    /// A long press on a post (a card or a bubble): the chat's menu, the reactions over the lifted post.
    var postContextMenu: (TelenokFeedPost, TelenokFeedReactionTarget, UIGestureRecognizer?) -> Void = { _, _, _ in }

    init(openPost: @escaping (TelenokFeedPost) -> Void, openChannel: @escaping (TelenokFeedPost) -> Void, join: @escaping (TelenokFeedPost) -> Void, react: @escaping (TelenokFeedPost, Dofodatad.Reaction) -> Void, comments: @escaping (TelenokFeedPost) -> Void, openMedia: @escaping (TelenokFeedPost, Int, TKDisplayNode) -> Void, openUrl: @escaping (String) -> Void, expand: @escaping (TelenokFeedPost) -> Void = { _ in }, share: @escaping (TelenokFeedPost) -> Void = { _ in }, doubleTap: @escaping (TelenokFeedPost, TelenokFeedReactionTarget) -> Void = { _, _ in }) {
        self.reactNative = { post, reaction, _ in
            react(post, reaction)
        }
        self.expand = expand
        self.share = share
        self.doubleTap = doubleTap
        self.openPost = openPost
        self.openChannel = openChannel
        self.join = join
        self.react = react
        self.comments = comments
        self.openMedia = openMedia
        self.openUrl = openUrl
    }
}

/// A card is an incoming channel bubble without a tail: the bubble's fill and corners, its text insets (11 pt), the
/// chat's fonts at the reader's chat font size, the chat's status line (reaction buttons, views, time) and the chat's
/// comments footer. Only the arrangement of the media and the text follows the concept's adaptive layout.
enum TelenokFeedMetrics {
    /// Between the screen's edge and the card; between cards a little more air than between chat bubbles, so each
    /// post reads as one piece.
    static let side: CGFloat = 8.0
    static let gap: CGFloat = 12.0
    /// The bubble's text insets (Lifutev.text.bubbleInsets).
    static let inset: CGFloat = 11.0
    static let avatar: CGFloat = 36.0
    /// The header sits as far from the card's top as the text from its sides.
    static let headerTop: CGFloat = 11.0
    /// Rounding of pictures that sit in the text column (a link preview's, Telegram's merged media corner).
    static let innerRadius: CGFloat = 8.0
    static let tileSpacing: CGFloat = 2.0
}

final class TelenokFeedPostItem: Bonepigeg {
    enum Style {
        /// A card of the feed: the text cut by the layout, the best comments and the comments bar under it.
        case feed
        /// The post on top of its thread: the whole text, no comments bar.
        case thread
    }

    let context: AccountContext
    let presentationData: Gasutu
    let post: TelenokFeedPost
    let v: Double
    let isFirst: Bool
    let availableReactions: AvailableReactions?
    let interaction: TelenokFeedInteraction
    let style: Style
    /// The one standout comment the screen picked for this card (TelenokFeedCommentsRule), or none.
    let previews: [TelenokFeedComment]
    /// The thread's newest commenters when it is loaded (the post's own list names peers the feed may not have).
    let commenters: [Borusedu]
    /// The reader opened the whole text («Подробнее»).
    let expanded: Bool
    /// The screen's wallpaper: the post's inline buttons under the card are drawn from it, as in the chat.
    let backgroundNode: WallpaperBackgroundNode?

    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let selectable: Bool = false

    init(context: AccountContext, presentationData: Gasutu, post: TelenokFeedPost, v: Double, isFirst: Bool, availableReactions: AvailableReactions?, interaction: TelenokFeedInteraction, style: Style = .feed, previews: [TelenokFeedComment] = [], commenters: [Borusedu] = [], expanded: Bool = false, backgroundNode: WallpaperBackgroundNode? = nil) {
        self.backgroundNode = backgroundNode
        self.expanded = expanded
        self.style = style
        self.commenters = commenters
        self.previews = previews
        self.context = context
        self.presentationData = presentationData
        self.post = post
        self.v = v
        self.isFirst = isFirst
        self.availableReactions = availableReactions
        self.interaction = interaction
    }

    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        Tafomefe.mainQueue().async {
            let node = TelenokFeedPostItemNode()
            let height = node.update(item: self, width: params.width, leftInset: params.leftInset, rightInset: params.rightInset)
            node.contentSize = CGSize(width: params.width, height: height)
            node.insets = UIEdgeInsets()
            completion(node, {
                return (nil, { _ in })
            })
        }
    }

    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            guard let nodeValue = node() as? TelenokFeedPostItemNode else {
                return
            }
            // A new arrangement of the same post (the reader's visuality changed, or «Подробнее»): the card grows or
            // shrinks to its new size while the old content fades into the new one, in step with the list.
            var morph: (CGRect, UIView?, Double)?
            if case let .System(duration, _) = animation, let previous = nodeValue.currentItem, previous.v != self.v || previous.expanded != self.expanded {
                morph = (nodeValue.cardFrame, nodeValue.cardSnapshot(), duration)
            }
            let gainsComment = nodeValue.currentItem.map { $0.previews.isEmpty && !self.previews.isEmpty } ?? false
            let height = nodeValue.update(item: self, width: params.width, leftInset: params.leftInset, rightInset: params.rightInset)
            if let (frame, snapshot, duration) = morph {
                nodeValue.morph(from: frame, snapshot: snapshot, duration: duration)
            } else if gainsComment {
                // The thread came in after the card: its comment fades in as the card makes room.
                nodeValue.revealComment()
            }
            completion(Puzaduba(contentSize: CGSize(width: params.width, height: height), insets: UIEdgeInsets()), { _ in
                // The chat delivers `awaitingAppliedReaction` in its apply, once the list has placed the message.
                nodeValue.deliverAwaitedReaction()
            })
        }
    }
}

/// The channel's name colour, as a group shows its members' names (and Telegram's News its channels).
func telenokFeedNameColor(peer: Borusedu, context: AccountContext, theme: Totetudes) -> UIColor {
    switch peer._asPeer().nameColor {
    case let .preset(nameColor):
        return context.peerNameColors.get(nameColor, dark: theme.overallDarkAppearance).main
    case let .collectible(collectibleColor):
        return collectibleColor.peerNameColors(dark: theme.overallDarkAppearance).main
    default:
        return theme.chat.message.incoming.accentTextColor
    }
}

/// The card follows the list's apparent height (on by default; telenok.feed.clipToList = false brings back the overlap
/// for comparison).
let telenokFeedClipsToListHeight: Bool = UserDefaults.standard.object(forKey: "telenok.feed.clipToList") as? Bool ?? true

let telenokFeedProgressiveMedia: Bool = UserDefaults.standard.object(forKey: "telenok.feed.progressive") as? Bool ?? (ProcessInfo.processInfo.environment["TELENOK_FEED_PROGRESSIVE"] != "0")

/// One picture of a card: the photo or a video's poster, the chat's play button and duration badge on a video, «+N»
/// over the last tile of a cut album; an animation (a GIF) plays over its poster, muted and looped, with nothing over
/// it (hub 14830).
private final class TelenokFeedMediaNode: TKDisplayNode {
    let imageNode = Napesuz()
    private var gifLayer: GifVideoLayer?
    /// The decoder of its animation (as the GIF pane of a profile has), made when the picture is one.
    private var gifRendering: Ladugiv?
    /// The card is on screen: its animation plays.
    var isPlaying = false {
        didSet {
            self.gifLayer?.shouldBeAnimating = self.isPlaying
        }
    }
    let dimNode = TKDisplayNode()
    let moreNode = Gisesamo()
    var playNode: RadialStatusNode?
    var badgeNode: ChatMessageInteractiveMediaBadge?
    var picture: TelenokFeedPost.Picture?
    /// The picture is shown whole (aspect fit) rather than cropped to fill (`update(fit:)`).
    private var fits = false
    var linkImageId: Tufesofu.Id?
    private let fetchDisposable = Kuzapedu()
    /// Progressive appearance (an idea, on by default; telenok.feed.progressive = false turns it off): a picture
    /// that arrives from the network fades in after the tiles before it, its blurred preview sharpens with a
    /// crossfade; one already at hand shows at once.
    var appearDelay: Double = 0.0
    private var signalSetAt: Double = 0.0
    private var appeared = false

    deinit {
        self.fetchDisposable.dispose()
    }

    private func gifRenderingContext(_ context: AccountContext) -> Ladugiv {
        if let current = self.gifRendering {
            return current
        }
        let rendering = Ladugiv(context: context)
        self.gifRendering = rendering
        return rendering
    }

    override init() {
        super.init()
        self.clipsToBounds = true
        self.addSubnode(self.imageNode)
        if telenokFeedProgressiveMedia {
            self.imageNode.contentAnimations = [.subsequentUpdates]
            self.imageNode.imageUpdated = { [weak self] image in
                guard let self, image != nil, !self.appeared else {
                    return
                }
                self.appeared = true
                if CACurrentMediaTime() - self.signalSetAt > 0.08 {
                    self.imageNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.32, delay: self.appearDelay)
                    self.imageNode.layer.animateScale(from: 1.04, to: 1.0, duration: 0.45, delay: self.appearDelay)
                }
            }
        }
        self.dimNode.backgroundColor = UIColor(white: 0.0, alpha: 0.4)
        self.addSubnode(self.dimNode)
        self.moreNode.displaysAsynchronously = false
        self.addSubnode(self.moreNode)
    }

    /// `fit`: the whole picture inside `size` (owner 24.11: «если показываем полноэкранно — показываем фото целиком»),
    /// as a chat bubble shows a photo of another shape: the photo whole and its own blurred copy filling the rest
    /// (chatMessagePhoto draws that when the image is smaller than its box), a video's poster on the placeholder colour.
    func update(context: AccountContext, theme: Totetudes, post: TelenokFeedPost, picture: TelenokFeedPost.Picture?, linkImage: Pelagif?, size: CGSize, corners: Fuliki, more: Int, compact: Bool, fit: Bool = false) {
        let placeholder = theme.chat.message.incoming.mediaPlaceholderColor
        self.backgroundColor = placeholder
        let message = post.messages.first(where: { $0.id == picture?.messageId }) ?? post.messages[0]
        let reference = MessageReference(message._asMessage())
        if let picture, picture != self.picture || fit != self.fits {
            self.picture = picture
            self.fits = fit
            self.signalSetAt = CACurrentMediaTime()
            self.appeared = false
            switch picture {
            case let .photo(image, _):
                let photoReference: ImageMediaReference = .message(message: reference, media: image)
                if fit {
                    // The chat's own photo: full quality, the blurred sides where the photo does not reach.
                    self.imageNode.setSignal(chatMessagePhoto(account: context.account, userLocation: .peer(message.id.peerId), photoReference: photoReference))
                    self.fetchDisposable.set(chatMessagePhotoInteractiveFetched(context: context, userLocation: .peer(message.id.peerId), photoReference: photoReference, displayAtSize: nil, storeToDownloadsPeerId: nil).startStrict())
                } else {
                    self.imageNode.setSignal(mediaGridMessagePhoto(account: context.account, userLocation: .peer(message.id.peerId), photoReference: photoReference, fullRepresentationSize: CGSize(width: 1280.0, height: 1280.0), automaticFetch: true))
                }
            case let .video(file, _):
                self.gifLayer?.removeFromSuperlayer()
                self.gifLayer = nil
                if picture.drawing.playsInline && context.sharedContext.energyUsageSettings.autoplayGif {
                    let gifLayer = GifVideoLayer(context: context, batchVideoContext: self.gifRenderingContext(context), userLocation: .peer(message.id.peerId), file: .message(message: reference, media: file), synchronousLoad: false)
                    gifLayer.shouldBeAnimating = self.isPlaying
                    self.imageNode.layer.addSublayer(gifLayer)
                    self.gifLayer = gifLayer
                }
                self.imageNode.setSignal(chatMessageVideoThumbnail(account: context.account, userLocation: .peer(message.id.peerId), fileReference: .message(message: reference, media: file)))
                // A video without a server thumbnail shows its first frame, which needs the file (a feed video is short).
                if file.previewRepresentations.isEmpty {
                    self.fetchDisposable.set(freeMediaFileInteractiveFetched(account: context.account, userLocation: .peer(message.id.peerId), fileReference: .message(message: reference, media: file)).startStrict())
                }
            }
        } else if picture == nil, let linkImage, linkImage.imageId != self.linkImageId {
            self.linkImageId = linkImage.imageId
            self.signalSetAt = CACurrentMediaTime()
            self.appeared = false
            self.imageNode.setSignal(mediaGridMessagePhoto(account: context.account, userLocation: .peer(message.id.peerId), photoReference: .message(message: reference, media: linkImage), fullRepresentationSize: CGSize(width: 1280.0, height: 1280.0), automaticFetch: true))
        }
        var natural = CGSize(width: 1000.0, height: 1000.0)
        if let picture {
            natural = CGSize(width: 1000.0 * picture.aspect, height: 1000.0)
        } else if let linkImage, let dimensions = largestImageRepresentation(linkImage.representations)?.dimensions.cgSize {
            natural = dimensions
        }
        let bounds = CGRect(origin: .zero, size: size)
        self.imageNode.frame = bounds
        if let gifLayer = self.gifLayer {
            if case .video = picture {
                gifLayer.frame = bounds
                gifLayer.videoGravity = fit ? .resizeAspect : .resizeAspectFill
            } else {
                gifLayer.removeFromSuperlayer()
                self.gifLayer = nil
            }
        }
        let fitted = fit && picture != nil
        let imageSize = fitted ? natural.aspectFitted(size) : natural.aspectFilled(size)
        // chatMessagePhoto hands back its bare blurred preview, at the preview's own shape, while the photo loads;
        // filling the box with it (not stretching it) keeps it a soft backdrop. The finished drawing is the box's size.
        self.imageNode.contentMode = fitted ? .scaleAspectFill : .scaleToFill
        let apply = self.imageNode.asyncLayout()(Gusuzuli(corners: corners, imageSize: imageSize, boundingSize: size, intrinsicInsets: UIEdgeInsets(), emptyColor: placeholder))
        apply()

        // The node clips with the largest of its corners (the tiles' inner corners are square and covered by the image).
        let radius = max(corners.topLeft.radius, corners.topRight.radius, corners.bottomLeft.radius, corners.bottomRight.radius)
        self.cornerRadius = radius
        var mask: CACornerMask = []
        if corners.topLeft.radius > 0.0 { mask.insert(.layerMinXMinYCorner) }
        if corners.topRight.radius > 0.0 { mask.insert(.layerMaxXMinYCorner) }
        if corners.bottomLeft.radius > 0.0 { mask.insert(.layerMinXMaxYCorner) }
        if corners.bottomRight.radius > 0.0 { mask.insert(.layerMaxXMaxYCorner) }
        self.layer.maskedCorners = mask

        self.dimNode.isHidden = more <= 0
        self.moreNode.isHidden = more <= 0
        self.dimNode.frame = bounds
        if more > 0 {
            self.moreNode.attributedText = NSAttributedString(string: "+\(more)", font: Font.semibold(compact ? 17.0 : 22.0), textColor: .white)
            let moreSize = self.moreNode.updateLayout(size)
            self.moreNode.frame = CGRect(origin: CGPoint(x: floor((size.width - moreSize.width) / 2.0), y: floor((size.height - moreSize.height) / 2.0)), size: moreSize)
        }

        var duration: Double?
        var showsPlayButton = false
        if let picture, case let .video(file, _) = picture {
            // A video's play button and duration; an animation has nothing over it (TelenokFeedCardMediaDrawing).
            showsPlayButton = picture.drawing.showsPlayButton
            duration = file.duration
        }
        if showsPlayButton && more <= 0 {
            // The chat's media overlay: a 50 pt play button on a wide video, 32 pt on a small one, and the duration
            // badge 6 pt into the corner (ChatMessageInteractiveMediaNode).
            let playNode: RadialStatusNode
            if let current = self.playNode {
                playNode = current
            } else {
                playNode = RadialStatusNode(backgroundNodeColor: theme.chat.message.mediaOverlayControlColors.fillColor)
                self.playNode = playNode
                self.addSubnode(playNode)
            }
            let diameter: CGFloat = compact ? 32.0 : 50.0
            playNode.frame = CGRect(x: floor((size.width - diameter) / 2.0), y: floor((size.height - diameter) / 2.0), width: diameter, height: diameter)
            playNode.transitionToState(.play(theme.chat.message.mediaOverlayControlColors.foregroundColor), animated: false, completion: {})
            if let duration, duration >= 1.0, !compact {
                let badgeNode: ChatMessageInteractiveMediaBadge
                if let current = self.badgeNode {
                    badgeNode = current
                } else {
                    badgeNode = ChatMessageInteractiveMediaBadge()
                    badgeNode.durationNode.displaysAsynchronously = false
                    self.badgeNode = badgeNode
                    self.addSubnode(badgeNode)
                }
                badgeNode.frame = CGRect(origin: CGPoint(x: 6.0, y: 6.0), size: CGSize(width: 50.0, height: 50.0))
                badgeNode.update(theme: theme, content: .text(inset: 0.0, backgroundColor: theme.chat.message.mediaDateAndStatusFillColor, foregroundColor: theme.chat.message.mediaDateAndStatusTextColor, text: NSAttributedString(string: stringForDuration(Int32(duration))), iconName: nil), mediaDownloadState: nil, animated: false)
            } else {
                self.badgeNode?.removeFromSupernode()
                self.badgeNode = nil
            }
        } else {
            self.playNode?.removeFromSupernode()
            self.playNode = nil
            self.badgeNode?.removeFromSupernode()
            self.badgeNode = nil
        }
    }
}

final class TelenokFeedPostItemNode: ListViewItemNode, TelenokFeedReactionTarget {
    /// The chat's long press on a message (ChatMessageBubbleItemNode's `mainContainerNode` and `mainContextSourceNode`):
    /// the card shrinks under the finger, then lifts out of the feed into the menu with the reactions over it, the feed
    /// blurred and dimmed behind (owner 14744: «как у сообщения в чате»).
    private let contextContainerNode = Gitature()
    private let contextSource = Rupadil()
    private let cardNode = TKDisplayNode()
    private let avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 16.0))
    private let nameNode = Gisesamo()
    private let verifiedNode = TKImageNode()
    private let subtitleNode = Gisesamo()
    private let joinNode = Vidovorom()
    private let joinTextNode = Gisesamo()
    /// Header variant A: a small «+» on the avatar's corner.
    private let joinBadge = Vidovorom()
    /// Channels joined from this card: the offer goes at once, before the channel's state comes back.
    private var joinRequested = Set<Borusedu.Id>()
    /// The text is cut: a tap on it opens the rest in place.
    private var isTextCut = false
    private var badgeKey: (UIColor, UIColor)?
    private var textNode: Vefamed?
    private var textLayout: Tupeseti?
    private var mediaNodes: [TelenokFeedMediaNode] = []
    private var linkBackground: MessageInlineBlockBackgroundView?
    private let linkSiteNode = Gisesamo()
    private let linkTitleNode = Gisesamo()
    private let linkTextNode = Gisesamo()
    private var statusNode: ChatMessageDateAndStatusNode?
    /// The post's inline buttons, Telegram's rows under the reactions.
    private var buttonsNode: ChatMessageActionButtonsNode?
    /// Over the inline buttons: takes their touches so a scroll begun on a button scrolls the feed and drops the press
    /// (TelenokFeedButtonsTouchView).
    private let buttonsTouchView = TelenokFeedButtonsTouchView()
    private let commentsButton = Zesobaz()
    private let commentsSeparator = TKDisplayNode()
    private let commentsIcon = TKImageNode()
    private let commentsText = Gisesamo()
    private let commentsArrow = TKImageNode()
    private let commentsAvatarsContext = Kikusisi()
    private let commentsAvatars = AnimatedAvatarSetNode()
    private var previewNodes: [(avatar: AvatarNode, text: Gisesamo)] = []
    /// Telegram's own bubble for what the card does not lay out itself (TelenokFeedBubbleSlot).
    private let bubbleSlot = TelenokFeedBubbleSlot()
    /// «Открыть в Telegram» for what needs the chat.
    private let openButton = Zesobaz()
    private let openSeparator = TKDisplayNode()
    private let openText = Gisesamo()
    private let openArrow = TKImageNode()
    private let previewsButton = Zesobaz()
    private var commentsMode: TelenokFeedCommentsRule.Sizirilur = .none

    private var item: TelenokFeedPostItem?

    var currentItem: TelenokFeedPostItem? {
        return self.item
    }

    var cardFrame: CGRect {
        return self.fullCardFrame ?? self.cardNode.frame
    }

    /// The card as laid out; what shows of it follows the list's apparent height (below).
    private var fullCardFrame: CGRect?

    /// The list places the next card by this node's apparent height, which it animates on its own when a card is
    /// inserted, removed or changes height (a thread's comment, the counts coming in, «Подробнее», more posts loaded).
    /// The card itself is laid out at its final size at once, so without following that height a growing or newly
    /// inserted card was drawn over the cards under it until the list caught up (owner, build 100011: «посты с фото и
    /// текстом криво располагаются друг на друге»). The card is cut to the apparent height, as Telegram's list items
    /// cut their backgrounds in animateFrameTransition.
    override var apparentHeight: CGFloat {
        didSet {
            self.clipCardToApparentHeight()
        }
    }

    /// The bubble's media (a GIF, a sticker) play only while the card is on screen.
    override var visibility: Fidutok {
        didSet {
            if case .visible = self.visibility {
                self.bubbleSlot.isVisible = true
            } else {
                self.bubbleSlot.isVisible = false
            }
            self.updateMediaPlaying()
        }
    }

    /// The card's animations play while it is on screen.
    private func updateMediaPlaying() {
        var visible = false
        if case .visible = self.visibility {
            visible = true
        }
        for node in self.mediaNodes {
            node.isPlaying = visible && !node.isHidden
        }
    }

    private func clipCardToApparentHeight() {
        guard let full = self.fullCardFrame else {
            return
        }
        if !telenokFeedClipsToListHeight {
            // The old behaviour (for a before/after look): the card at its full size whatever the list shows.
            if self.cardNode.frame != full {
                self.cardNode.frame = full
            }
            return
        }
        var frame = full
        frame.size.height = max(0.0, min(full.height, self.apparentHeight - full.minY))
        if self.cardNode.frame != frame {
            self.cardNode.frame = frame
        }
    }

    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        super.animateInsertion(currentTimestamp, duration: duration, options: options)
        self.cardNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.6)
    }

    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        super.animateRemoved(currentTimestamp, duration: duration)
        self.cardNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.6, removeOnCompletion: false)
    }

    func cardSnapshot() -> UIView? {
        return self.cardNode.view.snapshotView(afterScreenUpdates: false)
    }

    func revealComment() {
        self.previewsButton.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3, delay: 0.1)
        self.commentsSeparator.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3, delay: 0.1)
    }

    func morph(from oldFrame: CGRect, snapshot: UIView?, duration: Double) {
        let newFrame = self.fullCardFrame ?? self.cardNode.frame
        if oldFrame != newFrame {
            self.cardNode.layer.animateFrame(from: oldFrame, to: newFrame, duration: duration, timingFunction: kCAMediaTimingFunctionSpring)
        }
        for node in self.cardNode.subnodes ?? [] where !node.isHidden {
            node.layer.animateAlpha(from: 0.0, to: node.alpha, duration: duration * 0.5)
        }
        for view in self.cardNode.view.subviews where view is MessageInlineBlockBackgroundView {
            view.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.5)
        }
        if let snapshot {
            snapshot.frame = CGRect(origin: CGPoint(), size: oldFrame.size)
            snapshot.isUserInteractionEnabled = false
            self.cardNode.view.addSubview(snapshot)
            // A short, even cross-dissolve: the old arrangement used to linger (0.9 of the move) and its text sat over
            // the new picture (a thumbnail turned wide) after the new content was already in.
            snapshot.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.5, removeOnCompletion: false, completion: { [weak snapshot] _ in
                snapshot?.removeFromSuperview()
            })
        }
    }

    init() {
        super.init(layerBacked: false, rotated: false)

        self.addSubnode(self.contextContainerNode)
        self.contextContainerNode.addSubnode(self.contextSource)
        self.contextContainerNode.targetNodeForActivationProgress = self.contextSource.contentNode
        self.contextSource.contentNode.addSubnode(self.cardNode)
        self.contextContainerNode.shouldBegin = { [weak self] point in
            guard let self, let item = self.item, item.style == .feed else {
                return false
            }
            return self.cardNode.frame.contains(point)
        }
        self.contextContainerNode.activated = { [weak self] gesture, _ in
            guard let self, let item = self.item else {
                gesture.cancel()
                return
            }
            item.interaction.postContextMenu(item.post, self, gesture)
        }
        self.cardNode.clipsToBounds = true
        self.cardNode.addSubnode(self.avatarNode)
        for node in [self.nameNode, self.subtitleNode, self.joinTextNode, self.linkSiteNode, self.linkTitleNode, self.linkTextNode, self.commentsText] {
            node.displaysAsynchronously = false
        }
        self.nameNode.maximumNumberOfLines = 2
        self.nameNode.lineSpacing = 0.05
        self.cardNode.addSubnode(self.nameNode)
        self.verifiedNode.displaysAsynchronously = false
        self.cardNode.addSubnode(self.verifiedNode)
        self.cardNode.addSubnode(self.subtitleNode)
        self.joinNode.addSubnode(self.joinTextNode)
        self.cardNode.addSubnode(self.joinNode)
        self.joinBadge.hitTestSlop = UIEdgeInsets(top: -10.0, left: -10.0, bottom: -10.0, right: -10.0)
        self.cardNode.addSubnode(self.joinBadge)
        self.joinBadge.addTarget(self, action: #selector(self.joinPressed), forControlEvents: .touchUpInside)
        self.linkSiteNode.maximumNumberOfLines = 1
        self.linkTitleNode.maximumNumberOfLines = 2
        self.linkTextNode.maximumNumberOfLines = 3
        for node in [self.linkSiteNode, self.linkTitleNode, self.linkTextNode] {
            node.lineSpacing = 0.12
            node.isUserInteractionEnabled = false
            self.cardNode.addSubnode(node)
        }

        self.commentsSeparator.isLayerBacked = true
        self.commentsButton.addSubnode(self.commentsSeparator)
        self.commentsIcon.displaysAsynchronously = false
        self.commentsButton.addSubnode(self.commentsIcon)
        self.commentsButton.addSubnode(self.commentsText)
        self.commentsArrow.displaysAsynchronously = false
        self.commentsButton.addSubnode(self.commentsArrow)
        self.commentsAvatars.isUserInteractionEnabled = false
        self.commentsButton.addSubnode(self.commentsAvatars)
        self.cardNode.addSubnode(self.commentsButton)
        self.commentsButton.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            for node in [self.commentsIcon, self.commentsText, self.commentsArrow, self.commentsAvatars] as [TKDisplayNode] {
                if highlighted {
                    node.layer.removeAnimation(forKey: "opacity")
                    node.alpha = 0.4
                } else {
                    node.alpha = 1.0
                    node.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                }
            }
        }
        self.commentsButton.addTarget(self, action: #selector(self.commentsPressed), forControlEvents: .touchUpInside)
        self.cardNode.addSubnode(self.previewsButton)
        self.previewsButton.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            for (avatar, text) in self.previewNodes {
                for node in [avatar, text] as [TKDisplayNode] {
                    if highlighted {
                        node.layer.removeAnimation(forKey: "opacity")
                        node.alpha = 0.5
                    } else {
                        node.alpha = 1.0
                        node.layer.animateAlpha(from: 0.5, to: 1.0, duration: 0.2)
                    }
                }
            }
        }
        self.previewsButton.addTarget(self, action: #selector(self.commentsPressed), forControlEvents: .touchUpInside)
        self.joinNode.addTarget(self, action: #selector(self.joinPressed), forControlEvents: .touchUpInside)

        self.cardNode.addSubnode(self.bubbleSlot.containerNode)
        self.openSeparator.isLayerBacked = true
        self.openButton.addSubnode(self.openSeparator)
        self.openText.displaysAsynchronously = false
        self.openText.isUserInteractionEnabled = false
        self.openButton.addSubnode(self.openText)
        self.openArrow.displaysAsynchronously = false
        self.openButton.addSubnode(self.openArrow)
        self.openButton.isHidden = true
        self.cardNode.addSubnode(self.openButton)
        self.openButton.highligthedChanged = { [weak self] highlighted in
            guard let self else {
                return
            }
            for node in [self.openText, self.openArrow] as [TKDisplayNode] {
                if highlighted {
                    node.layer.removeAnimation(forKey: "opacity")
                    node.alpha = 0.4
                } else {
                    node.alpha = 1.0
                    node.layer.animateAlpha(from: 0.4, to: 1.0, duration: 0.2)
                }
            }
        }
        self.openButton.addTarget(self, action: #selector(self.openInAppPressed), forControlEvents: .touchUpInside)
    }

    @objc private func openInAppPressed() {
        guard let item = self.item else {
            return
        }
        item.interaction.openPost(item.post)
    }

    override func didLoad() {
        super.didLoad()
        // The bubble's own recogniser (ChatMessageBubbleItemNode): a tap on something that acts acts at once, elsewhere
        // it waits a moment for a second tap, which is the reader's quick reaction. The long press is the context
        // gesture's, which fails this one when it takes the touch.
        let recognizer = Fefidevop(target: self, action: #selector(self.tapLongTapOrDoubleTapGesture(_:)))
        recognizer.tapActionAtPoint = { [weak self] point in
            guard let self else {
                return .fail
            }
            return self.tapAction(at: self.view.convert(point, to: self.cardNode.view))
        }
        self.view.addGestureRecognizer(recognizer)
        // The chat's swipe to answer, to the left only: the edge swipe back goes right and stays the navigation's.
        let swipe = ChatSwipeToReplyRecognizer(target: self, action: #selector(self.swipeGesture(_:)))
        swipe.allowBothDirections = false
        swipe.shouldBegin = { [weak self] in
            return self?.item?.style == .feed
        }
        self.view.addGestureRecognizer(swipe)
        self.buttonsTouchView.isHidden = true
        self.view.addSubview(self.buttonsTouchView)
    }

    /// A single tap's action held for a late second tap (TelenokFeedCardTaps): a slow double tap is the reaction, not
    /// the channel opened under the finger.
    private var lateSecondTap = TelenokFeedCardTaps.LateSecondTap()

    /// What a touch at `point` (the card's coordinates) waits for, as the bubble decides it.
    private func tapAction(at point: CGPoint) -> Vapoture {
        guard let item = self.item, self.cardNode.bounds.contains(point) else {
            return .fail
        }
        switch self.lateSecondTap.touch(area: self.tapArea(at: point), isFeed: item.style == .feed, now: CACurrentMediaTime()) {
        case .fail:
            return .fail
        case .singleTap:
            return .waitForSingleTap
        case .doubleTap:
            return .waitForDoubleTap
        }
    }

    /// Where on the card `point` (the card's coordinates) is, for its taps.
    private func tapArea(at point: CGPoint) -> TelenokFeedCardTaps.Area {
        // The card's own buttons take their touches.
        for node in [self.commentsButton, self.previewsButton, self.openButton, self.joinNode, self.joinBadge] as [TKDisplayNode] where !node.isHidden && node.supernode != nil {
            let frame = node.view.convert(node.bounds, to: self.cardNode.view).insetBy(dx: -4.0, dy: -4.0)
            if frame.contains(point) {
                return .button
            }
        }
        if self.avatarNode.frame.insetBy(dx: -4.0, dy: -4.0).contains(point) || self.nameNode.frame.insetBy(dx: -4.0, dy: -6.0).contains(point) || self.subtitleNode.frame.insetBy(dx: -4.0, dy: -4.0).contains(point) {
            return .header
        }
        if !self.bubbleSlot.containerNode.isHidden, self.bubbleSlot.placedContentFrame.contains(point) {
            return .bubble
        }
        if self.mediaIndex(at: point) != nil {
            return .media
        }
        if let linkBackground = self.linkBackground, linkBackground.frame.contains(point) {
            return .linkPreview
        }
        if let textNode = self.textNode, textNode.frame.contains(point) {
            if self.textLinkUrl(at: point) != nil {
                return .textLink
            }
            return self.isTextCut ? .cutText : .text
        }
        return .card
    }

    private func mediaIndex(at point: CGPoint) -> Int? {
        for (index, node) in self.mediaNodes.enumerated() where !node.isHidden && node.frame.contains(point) {
            return index
        }
        return nil
    }

    /// The link in the text under `point` (the card's coordinates).
    private func textLinkUrl(at point: CGPoint) -> String? {
        guard let textNode = self.textNode, textNode.frame.contains(point), let layout = self.textLayout else {
            return nil
        }
        let local = CGPoint(x: point.x - textNode.frame.minX, y: point.y - textNode.frame.minY)
        guard let (_, attributes) = layout.attributesAtPoint(local, orNearest: false) else {
            return nil
        }
        return attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] as? String
    }

    @objc(k1f13e55c:) private func tapLongTapOrDoubleTapGesture(_ recognizer: Fefidevop) {
        guard case .ended = recognizer.state, let (gesture, location) = recognizer.lastRecognizedGestureAndLocation, let item = self.item else {
            return
        }
        let cardGesture: TelenokFeedCardTaps.Gesture
        switch gesture {
        case .tap:
            cardGesture = .tap
        case .doubleTap:
            cardGesture = .doubleTap
        default:
            return
        }
        let point = self.view.convert(location, to: self.cardNode.view)
        let area = self.tapArea(at: point)
        let isFeed = item.style == .feed
        let action = self.lateSecondTap.action(cardGesture, area: area, isFeed: isFeed, now: CACurrentMediaTime())
        if case .react = action {
            // As the bubble: the second tap does not also begin the long press.
            self.contextContainerNode.cancelGesture()
            item.interaction.doubleTap(item.post, self)
            return
        }
        if TelenokFeedCardTaps.holds(action, area: area, isFeed: isFeed) {
            // A second tap may still come: what the single tap does waits a moment more (TelenokFeedCardTaps).
            let heldAt = self.lateSecondTap.hold(now: CACurrentMediaTime())
            let postId = item.post.id
            DispatchQueue.main.asyncAfter(deadline: .now() + TelenokFeedCardTaps.lateSecondTapWindow) { [weak self] in
                guard let self, self.lateSecondTap.release(heldAt: heldAt), self.item?.post.id == postId else {
                    return
                }
                self.performTap(action, at: point)
            }
            return
        }
        self.performTap(action, at: point)
    }

    /// What a single tap at `point` (the card's coordinates) does.
    private func performTap(_ action: TelenokFeedCardTaps.Action, at point: CGPoint) {
        guard let item = self.item else {
            return
        }
        switch action {
        case .none, .react:
            // Telegram's bubble answers its own taps (play, open the file, the place, a link); the reaction is the
            // double tap's.
            break
        case .openChannel:
            item.interaction.openChannel(item.post)
        case .openTextLink:
            if let url = self.textLinkUrl(at: point) {
                item.interaction.openUrl(url)
            } else {
                item.interaction.openPost(item.post)
            }
        case .openLinkPreview:
            if let link = item.post.link {
                item.interaction.openUrl(link.url)
            }
        case .openMedia:
            guard let index = self.mediaIndex(at: point) else {
                return
            }
            let node = self.mediaNodes[index]
            if node.picture != nil {
                item.interaction.openMedia(item.post, index, node)
            } else if let link = item.post.link {
                item.interaction.openUrl(link.url)
            }
        case .expandText:
            item.interaction.expand(item.post)
        case .openPost:
            item.interaction.openPost(item.post)
        }
    }

    // MARK: Reactions

    private let awaitedReaction = TelenokFeedAwaitedReaction()

    func awaitAppliedReaction(_ awaited: TelenokFeedAwaitedReaction.Awaited, apply: @escaping (UIView?) -> Void) {
        self.awaitedReaction.set(awaited, apply: apply)
    }

    func deliverAwaitedReaction() {
        self.awaitedReaction.deliver(post: self.item?.post, view: { [weak self] value in
            return self?.reactionTargetView(value)
        })
    }

    func reactionTargetView(_ value: Dofodatad.Reaction) -> UIView? {
        return self.statusNode?.reactionView(value: value)
    }

    var contextSourceNode: Rupadil? {
        return self.contextSource
    }

    private var swipeNode: ChatMessageSwipeToReplyNode?
    private var swipeFeedback: HapticFeedback?
    private var playedSwipeHaptic = false

    /// The chat's swipe to answer (ChatMessageBubbleItemNode.swipeToReplyGesture) on a card: the card follows the finger
    /// with the same rubber band, the round icon fills, a heavy tap at the threshold, and the share sheet on release.
    @objc(k70377229:) private func swipeGesture(_ recognizer: ChatSwipeToReplyRecognizer) {
        let swipeOffset: CGFloat = 60.0
        let iconOffset: CGFloat = 10.0
        switch recognizer.state {
        case .began:
            self.playedSwipeHaptic = false
            // The swipe takes the touch from the long press, as in a chat: no menu half way through a share.
            self.contextContainerNode.cancelGesture()
            if self.swipeFeedback == nil {
                self.swipeFeedback = HapticFeedback()
                self.swipeFeedback?.prepareImpact()
            }
        case .changed:
            var translation = recognizer.translation(in: self.view)
            func rubberBandingOffset(offset: CGFloat, bandingStart: CGFloat) -> CGFloat {
                let bandedOffset = offset - bandingStart
                if offset < bandingStart {
                    return offset
                }
                let range: CGFloat = 100.0
                let coefficient: CGFloat = 0.4
                return bandingStart + (1.0 - (1.0 / ((bandedOffset * coefficient / range) + 1.0))) * range
            }
            translation.x = translation.x < 0.0 ? max(-180.0, min(0.0, -rubberBandingOffset(offset: abs(translation.x), bandingStart: swipeOffset))) : 0.0
            if let item = self.item, self.swipeNode == nil {
                let theme = item.presentationData.theme
                let wallpaper = item.presentationData.chatWallpaper
                let swipeNode = ChatMessageSwipeToReplyNode(fillColor: selectDateFillStaticColor(theme: theme, wallpaper: wallpaper), enableBlur: dateFillNeedsBlur(theme: theme, wallpaper: wallpaper), foregroundColor: bubbleVariableColor(variableColor: theme.chat.message.shareButtonForegroundColor, wallpaper: wallpaper), backgroundNode: nil, action: .share)
                self.swipeNode = swipeNode
                self.insertSubnode(swipeNode, at: 0)
            }
            var bounds = self.bounds
            bounds.origin.x = -translation.x
            self.bounds = bounds
            if let swipeNode = self.swipeNode {
                let card = self.fullCardFrame ?? self.cardNode.frame
                swipeNode.bounds = CGRect(origin: .zero, size: CGSize(width: 33.0, height: 33.0))
                swipeNode.position = CGPoint(x: bounds.size.width + iconOffset + 33.0 * 0.5, y: card.midY)
                let progress = abs(translation.x) / swipeOffset
                swipeNode.updateProgress(progress)
                if progress > 1.0 - .ulpOfOne && !self.playedSwipeHaptic {
                    self.playedSwipeHaptic = true
                    self.swipeFeedback?.impact(.heavy)
                }
            }
        case .cancelled, .ended:
            self.swipeFeedback = nil
            let translation = recognizer.translation(in: self.view)
            if case .ended = recognizer.state, translation.x < -swipeOffset, let item = self.item {
                item.interaction.share(item.post)
            }
            var bounds = self.bounds
            let previousBounds = bounds
            bounds.origin.x = 0.0
            self.bounds = bounds
            self.layer.animateBounds(from: previousBounds, to: bounds, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring)
            if let swipeNode = self.swipeNode {
                self.swipeNode = nil
                swipeNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak swipeNode] _ in
                    swipeNode?.removeFromSupernode()
                })
                swipeNode.layer.animateScale(from: 1.0, to: 0.2, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false)
            }
        default:
            break
        }
    }

    @objc private func commentsPressed() {
        guard let item = self.item else {
            return
        }
        item.interaction.comments(item.post)
    }

    @objc(kc05c3250) private func joinPressed() {
        guard let item = self.item, !self.joinRequested.contains(item.post.peer.id) else {
            return
        }
        self.joinRequested.insert(item.post.peer.id)
        HapticFeedback().impact(.light)
        if !self.joinBadge.isHidden, let badgeKey = self.badgeKey {
            // The «+» turns into a tick and goes, as a follow does in Threads.
            let tick = UIImageView(image: telenokFeedJoinBadge(fill: badgeKey.0, ring: badgeKey.1, check: true))
            tick.frame = self.joinBadge.frame
            self.cardNode.view.addSubview(tick)
            self.joinBadge.isHidden = true
            tick.layer.animateScale(from: 0.6, to: 1.0, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring)
            tick.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, delay: 0.9, removeOnCompletion: false, completion: { [weak tick] _ in
                tick?.removeFromSuperview()
            })
        }
        if !self.joinNode.isHidden {
            // The word gives way to a quiet «Вы подписаны», then the line is the topic alone.
            let done = Gisesamo()
            done.displaysAsynchronously = false
            done.attributedText = NSAttributedString(string: item.presentationData.strings.baseLanguageCode.hasPrefix("ru") ? "Вы подписаны" : "Joined", font: Font.regular(floor(item.presentationData.chatFontSize.baseDisplaySize * 13.0 / 17.0)), textColor: item.presentationData.theme.chat.message.incoming.secondaryTextColor)
            let size = done.updateLayout(CGSize(width: 200.0, height: 30.0))
            done.frame = CGRect(origin: self.joinNode.view.convert(self.joinTextNode.frame.origin, to: self.cardNode.view), size: size)
            self.cardNode.addSubnode(done)
            self.joinNode.alpha = 0.0
            self.joinNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15)
            done.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
            done.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, delay: 1.2, removeOnCompletion: false, completion: { [weak done] _ in
                done?.removeFromSupernode()
            })
        }
        item.interaction.join(item.post)
    }

    /// A single tap at `point` (the card's coordinates).
    private func mediaNode(_ index: Int) -> TelenokFeedMediaNode {
        while self.mediaNodes.count <= index {
            let node = TelenokFeedMediaNode()
            self.cardNode.addSubnode(node)
            self.mediaNodes.append(node)
        }
        let node = self.mediaNodes[index]
        node.isHidden = false
        return node
    }

    func update(item: TelenokFeedPostItem, width: CGFloat, leftInset: CGFloat, rightInset: CGFloat) -> CGFloat {
        // The same post's reactions before this update: when they change, the buttons animate as in a chat.
        var previousReactions: [Dofodatad]?
        if let previous = self.item, previous.post.id == item.post.id {
            previousReactions = mergedMessageReactions(attributes: previous.post.reactionMessage.attributes, isTags: false)?.reactions ?? []
        }
        self.item = item
        let m = TelenokFeedMetrics.self
        let post = item.post
        let context = item.context
        let presentationData = item.presentationData
        let theme = presentationData.theme
        let messageTheme = theme.chat.message.incoming
        let hasWallpaper = !presentationData.chatWallpaper.isEmpty
        let bubbleColors = bubbleColorComponents(theme: theme, incoming: true, wallpaper: hasWallpaper)
        let baseSize = presentationData.chatFontSize.baseDisplaySize
        let scaled: (CGFloat) -> CGFloat = { floor(baseSize * $0 / 17.0) }
        let v = item.v

        var cardWidth = width - leftInset - rightInset - m.side * 2.0
        if item.style == .thread && cardWidth > 500.0 {
            // On top of its comments in a wide chat (an iPad's detail column) the post is a bubble as wide as
            // Telegram's (Gapazopa: above 500 pt, 0.85 of the width), not a band across the chat.
            cardWidth = floor(cardWidth * 0.85)
        }
        let column = cardWidth - m.inset * 2.0
        var layout = TelenokFeedAdaptiveLayout.of(post.shape, v: v)
        if item.style == .thread, case .album = post.shape {
            // On top of its thread the post shows all its pictures, as the channel does.
            layout = .grid
        }

        self.cardNode.backgroundColor = bubbleColors.fill.first ?? messageTheme.bubble.withoutWallpaper.fill.first
        self.cardNode.cornerRadius = presentationData.chatBubbleCorners.mainRadius
        // The bubble's hairline on a plain chat background; in the feed the grouped background sets the cards apart.
        self.cardNode.borderWidth = bubbleColors.stroke.alpha > 0.01 && !hasWallpaper && item.style == .thread ? UIScreenPixel : 0.0
        self.cardNode.borderColor = bubbleColors.stroke.cgColor

        let top = m.headerTop

        // Header: the avatar and beside it the channel's name in its colour (as a group's member in a bubble), always
        // whole — a long name goes on to a second line rather than end in «…» — with the topic under it. «Подписаться»
        // for a channel the reader is not in never takes the name's room: a «+» on the avatar's corner (variant A, as
        // Threads follows) or the word in the accent after the topic, on the quiet line (variant B). The card's long
        // press menu has it as well.
        self.avatarNode.setPeer(context: context, theme: theme, peer: post.peer, synchronousLoad: false, displayDimensions: CGSize(width: m.avatar, height: m.avatar))
        let avatarFrame = CGRect(x: m.inset, y: top, width: m.avatar, height: m.avatar)
        self.avatarNode.frame = avatarFrame
        let headerX = avatarFrame.maxX + 10.0
        let nameRight = cardWidth - m.inset
        let headerStyle = TelenokFeedSettings.headerStyle
        let offersJoin = !post.isJoined && item.style == .feed && !self.joinRequested.contains(post.peer.id)
        let cardColor = bubbleColors.fill.first ?? messageTheme.bubble.withoutWallpaper.fill.first ?? .white
        if offersJoin && headerStyle == .a {
            self.joinBadge.isHidden = false
            self.joinBadge.alpha = 1.0
            let accent = theme.chat.message.incoming.accentControlColor
            if self.badgeKey?.0 != accent || self.badgeKey?.1 != cardColor {
                self.badgeKey = (accent, cardColor)
                self.joinBadge.setImage(telenokFeedJoinBadge(fill: accent, ring: cardColor, check: false), for: .normal)
            }
            let side: CGFloat = 18.0
            self.joinBadge.frame = CGRect(x: avatarFrame.maxX - side + 3.0, y: avatarFrame.maxY - side + 3.0, width: side, height: side)
        } else {
            self.joinBadge.isHidden = true
        }
        let verified = post.isVerified ? Tanetarev.verifiedIcon(theme) : nil
        let verifiedWidth = verified.map { $0.size.width + 3.0 } ?? 0.0
        self.nameNode.attributedText = NSAttributedString(string: post.peer.compactDisplayTitle, font: Font.semibold(scaled(15.0)), textColor: telenokFeedNameColor(peer: post.peer, context: context, theme: theme))
        let nameLayout = self.nameNode.updateLayoutFullInfo(CGSize(width: max(10.0, nameRight - headerX - verifiedWidth), height: 100.0))
        let nameSize = nameLayout.size
        var subtitle = post.topic ?? ""
        if let from = post.forwardedFrom, !from.isEmpty {
            // Telegram's forward header, on the card's quiet line.
            subtitle = (presentationData.strings.baseLanguageCode.hasPrefix("ru") ? "Переслано из " : "Forwarded from ") + from
        }
        if subtitle.isEmpty, let username = post.peer.addressName {
            subtitle = "@\(username)"
        }
        let joinInLine = offersJoin && headerStyle == .b
        let subtitleFont = Font.regular(scaled(13.0))
        if joinInLine && !subtitle.isEmpty {
            subtitle += " ·"
        }
        self.subtitleNode.attributedText = NSAttributedString(string: subtitle, font: subtitleFont, textColor: messageTheme.secondaryTextColor)
        var subtitleSize = self.subtitleNode.updateLayout(CGSize(width: max(10.0, nameRight - headerX), height: 30.0))
        var joinSize = CGSize()
        if joinInLine {
            self.joinTextNode.attributedText = NSAttributedString(string: presentationData.strings.baseLanguageCode.hasPrefix("ru") ? "Подписаться" : "Join", font: subtitleFont, textColor: messageTheme.accentTextColor)
            joinSize = self.joinTextNode.updateLayout(CGSize(width: 160.0, height: 30.0))
            subtitleSize = self.subtitleNode.updateLayout(CGSize(width: max(10.0, nameRight - headerX - joinSize.width - 4.0), height: 30.0))
        }
        let hasSubtitleLine = !subtitle.isEmpty || joinInLine
        let lineHeight = hasSubtitleLine ? max(subtitleSize.height, joinSize.height) : 0.0
        let linesHeight = nameSize.height + (hasSubtitleLine ? 1.0 + lineHeight : 0.0)
        // Name and topic centred on the avatar while they fit beside it; a two-line name starts level with the
        // avatar's top and the header grows down.
        let nameY = linesHeight <= m.avatar + 4.0 ? floor(avatarFrame.midY - linesHeight / 2.0) : avatarFrame.minY - 1.0
        self.nameNode.frame = CGRect(origin: CGPoint(x: headerX, y: nameY), size: nameSize)
        if let verified {
            // After the name's last line.
            let lastLine = nameLayout.linesRects().last ?? CGRect(origin: CGPoint(), size: nameSize)
            self.verifiedNode.image = verified
            self.verifiedNode.isHidden = false
            self.verifiedNode.frame = CGRect(origin: CGPoint(x: headerX + lastLine.maxX + 3.0, y: floor(nameY + nameSize.height - lastLine.height / 2.0 - verified.size.height / 2.0)), size: verified.size)
        } else {
            self.verifiedNode.isHidden = true
        }
        let subtitleY = nameY + nameSize.height + 1.0
        self.subtitleNode.isHidden = subtitle.isEmpty
        self.subtitleNode.frame = CGRect(origin: CGPoint(x: headerX, y: subtitleY), size: subtitleSize)
        if joinInLine {
            self.joinNode.isHidden = false
            self.joinNode.alpha = 1.0
            let joinX = headerX + (subtitle.isEmpty ? 0.0 : subtitleSize.width + 4.0)
            // A finger-sized target around the word.
            self.joinNode.frame = CGRect(x: joinX - 6.0, y: subtitleY - 12.0, width: joinSize.width + 12.0, height: joinSize.height + 24.0)
            self.joinTextNode.frame = CGRect(origin: CGPoint(x: 6.0, y: 12.0), size: joinSize)
        } else {
            self.joinNode.isHidden = true
        }
        let headerBottom = max(avatarFrame.maxY, nameY + linesHeight)

        var y = headerBottom + 9.0

        // The text: the chat's fonts and entities (stringWithAppliedEntities, as the text bubble). A reader of text gets
        // more lines than a looker. A long text ends where a sentence or a paragraph does with «Подробнее» after it,
        // or, when none ends near the cut, with the chat's own «… Подробнее»; a tap opens the rest in place. The
        // closing hashtags are the card's topic already, so the card leaves them out.
        let fonts = Suponat.messageTextFonts(serif: presentationData.chatBubbleCorners.serifMessageText, baseFontSize: baseSize)
        let messageFont = fonts?.regular ?? Font.regular(baseSize)
        // Text with spoilers or custom emoji is Telegram's bubble's to draw (post.textInBubble).
        var shownText = post.textInBubble ? "" : post.text
        var shownEntities = post.textInBubble ? [] : post.entities
        if item.style == .feed, post.topic != nil, !post.textInBubble {
            (shownText, shownEntities) = telenokFeedDroppingClosingHashtags(text: post.text, entities: post.entities)
        }
        let attributedText = stringWithAppliedEntities(shownText, entities: shownEntities, strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, baseColor: messageTheme.primaryTextColor, linkColor: messageTheme.linkTextColor, baseFont: messageFont, linkFont: messageFont, boldFont: fonts?.bold ?? Font.bold(baseSize), italicFont: fonts?.italic ?? Font.italic(baseSize), boldItalicFont: fonts?.boldItalic ?? Font.semiboldItalic(baseSize), fixedFont: Font.monospace(baseSize), blockQuoteFont: Font.regular(baseSize - 1.0), message: nil)
        var maxLines: Int
        switch post.shape {
        case .textOnly:
            maxLines = Int((14.0 - 6.0 * v).rounded())
        case .photoTextLead:
            maxLines = Int((10.0 - 6.0 * v).rounded())
        default:
            maxLines = Int((8.0 - 3.0 * v).rounded())
        }
        if item.style == .thread || item.expanded {
            maxLines = 0
        }
        let truncationToken = NSMutableAttributedString()
        truncationToken.append(NSAttributedString(string: "\u{2026} ", font: messageFont, textColor: messageTheme.primaryTextColor))
        truncationToken.append(NSAttributedString(string: presentationData.strings.Conversation_ReadMore, font: messageFont, textColor: messageTheme.accentTextColor))
        let readMore = NSAttributedString(string: presentationData.strings.Conversation_ReadMore, font: messageFont, textColor: messageTheme.accentTextColor)

        // What sits beside the text, top right (Telegram's link preview wraps its text around a small picture the
        // same way).
        var besideSize: CGSize?
        switch layout {
        case let .thumbnail(size):
            besideSize = CGSize(width: size, height: size)
        case let .videoCompact(widthValue):
            besideSize = CGSize(width: widthValue, height: floor(widthValue * 9.0 / 16.0))
        default:
            break
        }

        var mediaIndex = 0
        var lastIsText = false
        var textTrailingWidth: CGFloat = 0.0

        self.isTextCut = false
        func placeText() {
            guard !shownText.isEmpty else {
                self.textNode?.removeFromSupernode()
                self.textNode = nil
                self.textLayout = nil
                return
            }
            var cutout: Davuge?
            if let besideSize {
                cutout = Davuge(topRight: CGSize(width: besideSize.width + 10.0, height: besideSize.height + 2.0))
            }
            let constrained = CGSize(width: column, height: .greatestFiniteMagnitude)
            var arguments = Lovapupid(attributedString: attributedText, maximumNumberOfLines: maxLines, truncationType: .end, constrainedSize: constrained, cutout: cutout, customTruncationToken: truncationToken)
            if maxLines > 0 {
                let full = Vefamed.asyncLayout(nil)(arguments).0
                if full.truncated {
                    self.isTextCut = true
                    if let cut = telenokFeedCutAtSentence(attributedText, maxLines: maxLines, constrainedSize: constrained, cutout: cutout, more: readMore) {
                        arguments = Lovapupid(attributedString: cut, maximumNumberOfLines: maxLines, truncationType: .end, constrainedSize: constrained, cutout: cutout, customTruncationToken: truncationToken)
                    }
                }
            }
            let makeLayout = Vefamed.asyncLayout(self.textNode)
            let (textLayout, apply) = makeLayout(arguments)
            let node = apply()
            if node !== self.textNode {
                self.textNode?.removeFromSupernode()
                node.displaysAsynchronously = false
                node.isUserInteractionEnabled = false
                self.cardNode.addSubnode(node)
                self.textNode = node
            }
            self.textLayout = textLayout
            node.frame = CGRect(origin: CGPoint(x: m.inset, y: y), size: textLayout.size)
            textTrailingWidth = textLayout.trailingLineWidth
            var bottom = node.frame.maxY
            if let besideSize {
                let besideFrame = CGRect(x: cardWidth - m.inset - besideSize.width, y: y + 3.0, width: besideSize.width, height: besideSize.height)
                let media = self.mediaNode(mediaIndex)
                mediaIndex += 1
                let corners = Fuliki(radius: m.innerRadius)
                media.update(context: context, theme: theme, post: post, picture: post.pictures.first, linkImage: nil, size: besideFrame.size, corners: corners, more: 0, compact: true)
                media.frame = besideFrame
                if besideFrame.maxY > bottom {
                    bottom = besideFrame.maxY
                    textTrailingWidth = column
                }
            }
            y = bottom
            lastIsText = true
        }

        // The wide picture is shown whole (owner 24.11: a tall photo was cut at the top and bottom and nobody could
        // tell what was on it): the box takes the picture's own shape, at most `max(maxTall, 1)` × the width tall and
        // no flatter than 0.3; a picture of another shape than its box sits in it whole over its blurred copy.
        func placeWide(maxTall: CGFloat) {
            guard let picture = post.pictures.first else {
                return
            }
            let natural = cardWidth / max(0.1, picture.aspect)
            let height = floor(max(cardWidth * 0.3, min(cardWidth * max(maxTall, 1.0), natural)))
            let media = self.mediaNode(mediaIndex)
            mediaIndex += 1
            let frame = CGRect(x: 0.0, y: y, width: cardWidth, height: height)
            media.update(context: context, theme: theme, post: post, picture: picture, linkImage: nil, size: frame.size, corners: Fuliki(), more: 0, compact: false, fit: true)
            media.frame = frame
            y = frame.maxY
            lastIsText = false
        }

        func placeMosaic() {
            let shown = Array(post.pictures.prefix(item.style == .thread ? 10 : 6))
            let sizes = shown.map { CGSize(width: 1000.0 * $0.aspect, height: 1000.0) }
            let (items, size) = chatMessageBubbleMosaicLayout(maxSize: CGSize(width: cardWidth, height: cardWidth), itemSizes: sizes, spacing: m.tileSpacing, fillWidth: true)
            let scale = size.width > 0.0 ? cardWidth / size.width : 1.0
            for (index, entry) in items.enumerated() {
                let rect = entry.0
                let frame = CGRect(x: floor(rect.minX * scale), y: y + floor(rect.minY * scale), width: ceil(rect.width * scale), height: ceil(rect.height * scale))
                let media = self.mediaNode(mediaIndex)
                mediaIndex += 1
                let more = index == items.count - 1 ? post.pictures.count - shown.count : 0
                media.appearDelay = 0.07 * Double(index)
                media.update(context: context, theme: theme, post: post, picture: shown[index], linkImage: nil, size: frame.size, corners: Fuliki(), more: more, compact: false)
                media.frame = frame
            }
            y += floor(size.height * scale)
            lastIsText = false
        }

        func placeStrip() {
            let shown = min(post.pictures.count, 4)
            let tile = floor((column - m.tileSpacing * 3.0) / 4.0)
            for index in 0 ..< shown {
                let frame = CGRect(x: m.inset + CGFloat(index) * (tile + m.tileSpacing), y: y, width: tile, height: tile)
                let media = self.mediaNode(mediaIndex)
                mediaIndex += 1
                let r = m.innerRadius
                let corners = Fuliki(topLeft: .Corner(index == 0 ? r : 0.0), topRight: .Corner(index == shown - 1 ? r : 0.0), bottomLeft: .Corner(index == 0 ? r : 0.0), bottomRight: .Corner(index == shown - 1 ? r : 0.0))
                let more = index == shown - 1 ? post.pictures.count - shown : 0
                media.appearDelay = 0.07 * Double(index)
                media.update(context: context, theme: theme, post: post, picture: post.pictures[index], linkImage: nil, size: frame.size, corners: corners, more: more, compact: true)
                media.frame = frame
            }
            y += tile
            lastIsText = false
        }

        func placeLink(wide: Bool) {
            guard let link = post.link else {
                return
            }
            // Telegram's link preview: the inline block in the channel's colour, site, title and text at 14/17 of the
            // chat font, a 54 pt picture top right or a large one under the text.
            let blockColor = telenokFeedNameColor(peer: post.peer, context: context, theme: theme)
            let blockFrameX = m.inset
            let blockWidth = column
            let innerLeft = blockFrameX + 10.0
            let innerWidth = blockWidth - 10.0 - 8.0
            let small = scaled(14.0)
            var inner = y + 6.0
            let inline = !wide && link.image != nil
            let inlineSize = CGSize(width: 54.0, height: 54.0)
            let textWidth = inline ? innerWidth - inlineSize.width - 8.0 : innerWidth
            self.linkSiteNode.attributedText = NSAttributedString(string: link.site, font: Font.semibold(small), textColor: blockColor)
            let siteSize = self.linkSiteNode.updateLayout(CGSize(width: textWidth, height: 40.0))
            self.linkSiteNode.frame = CGRect(origin: CGPoint(x: innerLeft, y: inner), size: siteSize)
            self.linkSiteNode.isHidden = false
            inner += siteSize.height
            self.linkTitleNode.attributedText = link.title.isEmpty ? nil : NSAttributedString(string: link.title, font: Font.semibold(small), textColor: messageTheme.primaryTextColor)
            let titleSize = self.linkTitleNode.updateLayout(CGSize(width: textWidth, height: 100.0))
            self.linkTitleNode.frame = CGRect(origin: CGPoint(x: innerLeft, y: inner), size: titleSize)
            self.linkTitleNode.isHidden = link.title.isEmpty
            inner += link.title.isEmpty ? 0.0 : titleSize.height
            self.linkTextNode.attributedText = link.text.isEmpty ? nil : NSAttributedString(string: link.text, font: Font.regular(small), textColor: messageTheme.primaryTextColor)
            let linkTextSize = self.linkTextNode.updateLayout(CGSize(width: textWidth, height: 100.0))
            self.linkTextNode.frame = CGRect(origin: CGPoint(x: innerLeft, y: inner), size: linkTextSize)
            self.linkTextNode.isHidden = link.text.isEmpty
            inner += link.text.isEmpty ? 0.0 : linkTextSize.height
            if let image = link.image {
                let media = self.mediaNode(mediaIndex)
                mediaIndex += 1
                if inline {
                    let frame = CGRect(x: blockFrameX + blockWidth - 6.0 - inlineSize.width, y: y + 6.0, width: inlineSize.width, height: inlineSize.height)
                    media.update(context: context, theme: theme, post: post, picture: nil, linkImage: image, size: frame.size, corners: Fuliki(radius: 4.0), more: 0, compact: true)
                    media.frame = frame
                    inner = max(inner, frame.maxY)
                } else {
                    var aspect: CGFloat = 1.6
                    if let dimensions = largestImageRepresentation(image.representations)?.dimensions.cgSize, dimensions.height > 0.0 {
                        aspect = dimensions.width / dimensions.height
                    }
                    inner += 6.0
                    let frame = CGRect(x: innerLeft, y: inner, width: innerWidth, height: min(floor(innerWidth / max(0.5, aspect)), floor(innerWidth * 0.75)))
                    media.update(context: context, theme: theme, post: post, picture: nil, linkImage: image, size: frame.size, corners: Fuliki(radius: 6.0), more: 0, compact: false)
                    media.frame = frame
                    inner = frame.maxY
                }
            }
            let blockFrame = CGRect(x: blockFrameX, y: y, width: blockWidth, height: inner + 7.0 - y)
            let background: MessageInlineBlockBackgroundView
            if let current = self.linkBackground {
                background = current
            } else {
                background = MessageInlineBlockBackgroundView()
                self.linkBackground = background
                self.cardNode.view.insertSubview(background, at: 0)
            }
            background.frame = blockFrame
            background.update(size: blockFrame.size, isTransparent: false, primaryColor: blockColor, secondaryColor: nil, thirdColor: nil, backgroundColor: nil, pattern: nil, animation: .None)
            y = blockFrame.maxY
            lastIsText = false
        }

        var hasLink = false
        switch layout {
        case .textOnly:
            placeText()
        case .thumbnail, .videoCompact:
            placeText()
            if shownText.isEmpty, let besideSize {
                // No text to sit beside: the picture alone, at its small size.
                let media = self.mediaNode(mediaIndex)
                mediaIndex += 1
                media.update(context: context, theme: theme, post: post, picture: post.pictures.first, linkImage: nil, size: besideSize, corners: Fuliki(radius: m.innerRadius), more: 0, compact: true)
                media.frame = CGRect(origin: CGPoint(x: m.inset, y: y), size: besideSize)
                y += besideSize.height
            }
        case let .wide(maxTall):
            if TelenokFeedAdaptiveLayout.bleeds(v: v) || post.shape == .photoLead {
                placeWide(maxTall: maxTall)
                y += shownText.isEmpty ? 0.0 : 7.0
                placeText()
            } else {
                placeText()
                y += 8.0
                placeWide(maxTall: maxTall)
            }
        case let .videoWide(maxTall):
            placeWide(maxTall: maxTall)
            y += shownText.isEmpty ? 0.0 : 7.0
            placeText()
        case .grid:
            placeMosaic()
            y += shownText.isEmpty ? 0.0 : 7.0
            placeText()
        case .strip:
            placeText()
            y += shownText.isEmpty ? 0.0 : 8.0
            placeStrip()
        case .linkThumbnail, .linkWide:
            hasLink = true
            placeText()
            y += shownText.isEmpty ? 0.0 : 6.0
            if case .linkWide = layout {
                placeLink(wide: true)
            } else {
                placeLink(wide: false)
            }
        }
        if !hasLink {
            self.linkBackground?.removeFromSuperview()
            self.linkBackground = nil
            for node in [self.linkSiteNode, self.linkTitleNode, self.linkTextNode] {
                node.isHidden = true
            }
        }
        for index in mediaIndex ..< self.mediaNodes.count {
            self.mediaNodes[index].isHidden = true
        }
        self.updateMediaPlaying()

        // What the card does not lay out itself, as Telegram's chat bubble draws it (TelenokFeedBubbleSlot).
        if !post.bubbleMessages.isEmpty {
            let interaction = item.interaction
            let slot = self.bubbleSlot
            let actions = Nodogeka(openUrl: { url in
                interaction.openUrl(url)
            }, openMessage: { [weak slot] message in
                guard let slot, let original = post.messages.first(where: { $0.id == message.id }) else {
                    return false
                }
                interaction.openMessage(post, original, slot.containerNode)
                return true
            }, openPeer: { _ in
                interaction.openChannel(post)
            }, openInstantPage: { message in
                if let original = post.messages.first(where: { $0.id == message.id }) {
                    interaction.openMessage(post, original, slot.containerNode)
                }
            }, navigateToMessage: { _ in
                interaction.openPost(post)
            })
            let _ = slot.update(context: context, presentationData: presentationData, messages: post.bubbleMessages, columnWidth: column, actions: actions)
            y += (y > headerBottom + 9.0) ? 6.0 : 0.0
            y = slot.place(textOrigin: CGPoint(x: m.inset, y: y))
            if case .visible = self.visibility {
                slot.isVisible = true
            }
            lastIsText = false
        } else {
            self.bubbleSlot.hide()
        }

        let commentsMode: TelenokFeedCommentsRule.Sizirilur = item.style == .feed ? TelenokFeedCommentsRule.mode(post: post, spotlight: item.previews.first) : .none
        self.commentsMode = commentsMode

        // The chat's status line: the reaction buttons, the views and the time, after the last line of text when it
        // fits there, as under a channel post.
        let message = post.messages.first(where: { !$0.text.isEmpty }) ?? post.messages[0]
        let reactionsAndPeers = mergedMessageReactionsAndPeers(accountPeerId: context.account.peerId, accountPeer: nil, message: post.reactionMessage._asMessage())
        let edited = message.attributes.contains(where: { $0 is Gupofod })
        // The views of the message the chat's status line reads (an album's captioned one), as the channel shows them.
        var views = post.views
        for attribute in message.attributes {
            if let attribute = attribute as? Fenutur {
                views = attribute.count
            }
        }
        let chatPresentationData = Suponat(theme: Gitafonu(theme: theme, wallpaper: presentationData.chatWallpaper), fontSize: presentationData.chatFontSize, strings: presentationData.strings, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, disableAnimations: true, largeEmoji: presentationData.largeEmoji, chatBubbleCorners: presentationData.chatBubbleCorners)
        let dateText = stringForMessageTimestamp(timestamp: post.date, dateTimeFormat: presentationData.dateTimeFormat)
        let statusLayout = ChatMessageDateAndStatusNode.asyncLayout(self.statusNode)
        let (_, statusContinue) = statusLayout(ChatMessageDateAndStatusNode.Fisotedub(
            context: context,
            presentationData: chatPresentationData,
            edited: edited,
            impressionCount: views,
            dateText: dateText,
            type: .BubbleIncoming,
            layoutInput: .trailingContent(contentWidth: lastIsText ? textTrailingWidth : column, reactionSettings: ChatMessageDateAndStatusNode.Zalada(displayInline: false, preferAdditionalInset: false)),
            constrainedSize: CGSize(width: column, height: .greatestFiniteMagnitude),
            availableReactions: item.availableReactions,
            savedMessageTags: nil,
            reactions: reactionsAndPeers.reactions,
            reactionPeers: reactionsAndPeers.peers,
            displayAllReactionPeers: false,
            areReactionsTags: false,
            areStarReactionsEnabled: false,
            messageEffect: nil,
            replyCount: 0,
            starsCount: nil,
            isPinned: false,
            hasAutoremove: false,
            canViewReactionList: false,
            animationCache: context.animationCache,
            animationRenderer: context.animationRenderer
        ))
        let (statusSize, statusApply) = statusContinue(column)
        // A reaction put on or taken off: the chat's buttons grow, count and go with its animation (a chat message
        // applies its reactions with the list's update animation).
        let currentReactions = mergedMessageReactions(attributes: post.reactionMessage.attributes, isTags: false)?.reactions ?? []
        let reactionsChanged = previousReactions != nil && previousReactions != currentReactions
        let statusNode = statusApply(reactionsChanged ? .System(duration: 0.3, transition: Lenegigi(duration: 0.3, curve: .spring, interactive: false)) : .None)
        if statusNode !== self.statusNode {
            self.statusNode?.removeFromSupernode()
            self.statusNode = statusNode
            self.cardNode.addSubnode(statusNode)
            statusNode.reactionSelected = { [weak self] _, value, _ in
                guard let self, let item = self.item else {
                    return
                }
                item.interaction.reactNative(item.post, value, self)
            }
        }
        if !lastIsText {
            y += 4.0
        }
        statusNode.frame = CGRect(origin: CGPoint(x: m.inset, y: y), size: statusSize)
        y += statusSize.height + 6.0

        // «Открыть в Telegram»: what the feed cannot act on (a purchase, a game, a story, paid media, the post's
        // buttons, a type unknown to the app) opens in the channel, in the shape of Telegram's comments footer.
        if post.needsChat && item.style == .feed {
            self.openButton.isHidden = false
            self.openSeparator.backgroundColor = messageTheme.polls.separator
            self.openSeparator.frame = CGRect(x: 0.0, y: 0.0, width: cardWidth, height: UIScreenPixel)
            let title = presentationData.strings.baseLanguageCode.hasPrefix("ru") ? "Открыть в канале" : "Open in channel"
            self.openText.attributedText = NSAttributedString(string: title, font: Font.regular(17.0), textColor: messageTheme.accentTextColor)
            let textSize = self.openText.updateLayout(CGSize(width: cardWidth - 60.0, height: 40.0))
            self.openText.frame = CGRect(origin: CGPoint(x: m.inset + 4.0, y: floor((42.0 - textSize.height) / 2.0)), size: textSize)
            if let arrow = Vanitefot.chatMessageCommentsArrowIcon(theme, incoming: true) {
                self.openArrow.image = arrow
                self.openArrow.frame = CGRect(origin: CGPoint(x: cardWidth - 33.0, y: floor((42.0 - arrow.size.height) / 2.0)), size: arrow.size)
            }
            self.openButton.frame = CGRect(x: 0.0, y: y, width: cardWidth, height: 42.0)
            y += 42.0
        } else {
            self.openButton.isHidden = true
        }

        // Comments (owner 24.11): an interesting comment, whole, when the thread has one (TelenokFeedCommentsRule, by
        // the feed server's comment score, chosen by the screen); under it, or alone, Telegram's comments footer of a
        // channel post: the last commenters' faces, «N комментариев» and the arrow.
        let spotlight = commentsMode == .spotlight ? item.previews.first : nil
        if let comment = spotlight {
            // The comment under a hairline: a small avatar, the name in its colour («автор» when the channel answers)
            // and the words, two lines at most. The footer under it opens the thread.
            self.previewsButton.isHidden = false
            self.commentsSeparator.backgroundColor = messageTheme.polls.separator
            let rowsTop = y
            let small = scaled(14.0)
            let avatarSide: CGFloat = 20.0
            let textX = m.inset + avatarSide + 8.0
            while self.previewNodes.isEmpty {
                let avatar = AvatarNode(font: avatarPlaceholderFont(size: 8.0))
                avatar.isUserInteractionEnabled = false
                let text = Gisesamo()
                text.displaysAsynchronously = false
                // Whole: a comment worth showing is shown to its end (owner 24.11), never cut with «…».
                text.maximumNumberOfLines = 0
                text.lineSpacing = 0.1
                text.isUserInteractionEnabled = false
                self.previewsButton.addSubnode(avatar)
                self.previewsButton.addSubnode(text)
                self.previewNodes.append((avatar, text))
            }
            let (avatar, textNode) = self.previewNodes[0]
            avatar.isHidden = false
            textNode.isHidden = false
            let attributed = NSMutableAttributedString()
            let nameColor: UIColor
            if let author = comment.author {
                nameColor = telenokFeedNameColor(peer: author, context: context, theme: theme)
                avatar.setPeer(context: context, theme: theme, peer: author, synchronousLoad: false, displayDimensions: CGSize(width: avatarSide, height: avatarSide))
            } else {
                nameColor = messageTheme.accentTextColor
            }
            attributed.append(NSAttributedString(string: comment.authorName, font: Font.semibold(small), textColor: nameColor))
            // Why this one, in a word, when the name alone does not say it.
            let isRussian = presentationData.strings.baseLanguageCode.hasPrefix("ru")
            var note: String?
            switch comment.standoutReason {
            case .author:
                note = isRussian ? "автор" : "author"
            default:
                break
            }
            if let note {
                attributed.append(NSAttributedString(string: " · " + note, font: Font.regular(small), textColor: messageTheme.secondaryTextColor))
            }
            let words = comment.text.trimmingCharacters(in: .whitespacesAndNewlines)
            attributed.append(NSAttributedString(string: "  " + words, font: Font.regular(small), textColor: messageTheme.primaryTextColor))
            textNode.attributedText = attributed
            let textSize = textNode.updateLayout(CGSize(width: cardWidth - textX - m.inset, height: .greatestFiniteMagnitude))
            let rowTop: CGFloat = 9.0
            avatar.frame = CGRect(x: m.inset, y: rowTop, width: avatarSide, height: avatarSide)
            textNode.frame = CGRect(origin: CGPoint(x: textX, y: rowTop + floor((avatarSide - small * 1.2) / 2.0)), size: textSize)
            let rowHeight = max(avatarSide, textNode.frame.maxY - rowTop) + rowTop + 1.0
            for index in 1 ..< self.previewNodes.count {
                self.previewNodes[index].avatar.isHidden = true
                self.previewNodes[index].text.isHidden = true
            }
            self.previewsButton.frame = CGRect(x: 0.0, y: rowsTop, width: cardWidth, height: rowHeight)
            // The hairline sits over the comment; the footer under it goes without its own.
            self.commentsSeparator.removeFromSupernode()
            self.cardNode.addSubnode(self.commentsSeparator)
            self.commentsSeparator.frame = CGRect(x: 0.0, y: rowsTop, width: cardWidth, height: UIScreenPixel)
            y = rowsTop + rowHeight - 1.0
        } else {
            self.previewsButton.isHidden = true
            for (avatar, text) in self.previewNodes {
                avatar.isHidden = true
                text.isHidden = true
            }
        }
        if commentsMode == .spotlight || commentsMode == .footer {
            self.commentsButton.isHidden = false
            let topOffset: CGFloat = 2.0
            let footerHeight: CGFloat = 40.0 + topOffset
            let textFont = Font.regular(17.0)
            let text: String
            if post.comments > 0 {
                var commentsPart = presentationData.strings.Conversation_MessageViewComments(Int32(post.comments))
                if commentsPart.contains("[") && commentsPart.contains("]") {
                    if let startIndex = commentsPart.firstIndex(of: "["), let endIndex = commentsPart.firstIndex(of: "]") {
                        commentsPart.removeSubrange(startIndex ... endIndex)
                    }
                } else {
                    commentsPart = commentsPart.trimmingCharacters(in: CharacterSet(charactersIn: "0123456789-,. "))
                }
                text = presentationData.strings.baseLanguageCode.hasPrefix("ru") ? telenokCommentsCount(post.comments) : presentationData.strings.Conversation_MessageViewCommentsFormat("\(post.comments)", commentsPart).string
            } else {
                text = presentationData.strings.Conversation_MessageLeaveComment
            }
            let peers = item.commenters.isEmpty ? post.commenters : item.commenters
            let imageSize: CGFloat = 30.0
            let imageSpacing: CGFloat = 20.0
            let textLeftInset: CGFloat = peers.isEmpty ? 41.0 : 15.0 + imageSize + imageSpacing * max(0.0, min(2.0, CGFloat(peers.count - 1)))
            let footerText = NSMutableAttributedString(attributedString: NSAttributedString(string: text, font: textFont, textColor: messageTheme.accentTextColor))
            if spotlight?.standoutReason == .authorAnswered {
                // The comment above drew the channel's answer: the thread says so, quietly.
                footerText.append(NSAttributedString(string: presentationData.strings.baseLanguageCode.hasPrefix("ru") ? " · ответ автора" : " · author replied", font: Font.regular(15.0), textColor: messageTheme.secondaryTextColor))
            }
            self.commentsText.attributedText = footerText
            let textSize = self.commentsText.updateLayout(CGSize(width: cardWidth - textLeftInset - 24.0 - m.inset * 2.0, height: 40.0))
            self.commentsText.frame = CGRect(origin: CGPoint(x: textLeftInset - 2.0 + m.inset, y: 5.0 + topOffset + 6.0 + UIScreenPixel - 5.0), size: textSize)
            if let icon = Vanitefot.chatMessageCommentsIcon(theme, incoming: true) {
                self.commentsIcon.image = icon
                self.commentsIcon.frame = CGRect(origin: CGPoint(x: 15.0, y: 6.0 - 1.0 + topOffset), size: icon.size)
            }
            self.commentsIcon.isHidden = !peers.isEmpty
            if let arrow = Vanitefot.chatMessageCommentsArrowIcon(theme, incoming: true) {
                self.commentsArrow.image = arrow
                self.commentsArrow.frame = CGRect(origin: CGPoint(x: cardWidth - 33.0, y: 6.0 + topOffset), size: arrow.size)
            }
            let avatarsContent = self.commentsAvatarsContext.update(peers: peers, animated: false)
            let avatarsSize = self.commentsAvatars.update(context: context, content: avatarsContent, animated: false, synchronousLoad: false)
            self.commentsAvatars.frame = CGRect(origin: CGPoint(x: 13.0, y: 3.0 + topOffset), size: avatarsSize)
            self.commentsSeparator.backgroundColor = messageTheme.polls.separator
            if spotlight == nil {
                if self.commentsSeparator.supernode !== self.commentsButton {
                    self.commentsSeparator.removeFromSupernode()
                    self.commentsButton.addSubnode(self.commentsSeparator)
                }
                self.commentsSeparator.frame = CGRect(x: 0.0, y: -3.0 + topOffset, width: cardWidth, height: UIScreenPixel)
            }
            y += 1.0
            self.commentsButton.frame = CGRect(x: 0.0, y: y, width: cardWidth, height: footerHeight)
            y += footerHeight - 2.0
        } else {
            self.commentsButton.isHidden = true
            self.commentsSeparator.removeFromSupernode()
        }

        let cardFrame = CGRect(x: leftInset + m.side, y: item.isFirst ? 0.0 : m.gap, width: cardWidth, height: y)
        // The long press's nodes span the item down to the card's bottom, so the card keeps the item's coordinates; the
        // card is what lifts (the bubble's `contentRect`) and what shrinks under the finger.
        let contextBounds = CGRect(origin: CGPoint(), size: CGSize(width: width, height: cardFrame.maxY))
        self.contextContainerNode.frame = contextBounds
        self.contextSource.frame = contextBounds
        self.contextSource.contentNode.frame = contextBounds
        self.contextSource.contentRect = cardFrame
        self.contextContainerNode.targetNodeForActivationProgressContentRect = cardFrame
        self.contextContainerNode.isGestureEnabled = item.style == .feed
        // Laid out whole; the list's apparent height then says how much of it shows (clipCardToApparentHeight).
        self.fullCardFrame = cardFrame
        self.clipCardToApparentHeight()

        // The post's inline buttons (owner 26.11, build 100024: «Участвую!» lay over the reactions). Telegram's own
        // button rows where Telegram puts them under a channel post: under the bubble — here the card — on the
        // wallpaper they are drawn from, the card's width, in rows of their own; a tap does what it does in the chat
        // (TelenokFeedPostButtons).
        var bottom = cardFrame.maxY
        if let (buttonsMessage, markup) = post.inlineButtons {
            let chatTheme = Gitafonu(theme: theme, wallpaper: presentationData.chatWallpaper)
            let makeButtons = ChatMessageActionButtonsNode.asyncLayout(self.buttonsNode)
            let (_, finishButtons) = makeButtons(context, chatTheme, presentationData.chatBubbleCorners, presentationData.strings, item.backgroundNode, markup, [:], buttonsMessage, cardWidth)
            let (buttonsSize, applyButtons) = finishButtons(cardWidth)
            let buttonsNode = applyButtons(.None)
            if buttonsNode !== self.buttonsNode {
                self.buttonsNode?.removeFromSupernode()
                self.buttonsNode = buttonsNode
                self.addSubnode(buttonsNode)
                buttonsNode.buttonPressed = { [weak self] button, progress in
                    guard let self, let item = self.item, let (message, _) = item.post.inlineButtons else {
                        return
                    }
                    item.interaction.postButton(item.post, message, button, progress)
                }
            }
            buttonsNode.isHidden = false
            buttonsNode.frame = CGRect(origin: CGPoint(x: cardFrame.minX, y: cardFrame.maxY), size: buttonsSize)
            bottom = buttonsNode.frame.maxY
            self.buttonsTouchView.buttonsView = buttonsNode.view
            self.buttonsTouchView.frame = buttonsNode.frame
            self.buttonsTouchView.isHidden = false
            self.view.bringSubviewToFront(self.buttonsTouchView)
        } else {
            self.buttonsNode?.isHidden = true
            self.buttonsTouchView.isHidden = true
        }
        return bottom
    }
}

/// The card's «+» of header variant A: the accent circle with a white plus, ringed in the card's colour so it sits on
/// the avatar's corner as Telegram's online dot does.
private func telenokFeedJoinBadge(fill: UIColor, ring: UIColor, check: Bool) -> UIImage? {
    return generateImage(CGSize(width: 18.0, height: 18.0), rotatedContext: { size, context in
        context.clear(CGRect(origin: .zero, size: size))
        context.setFillColor(ring.cgColor)
        context.fillEllipse(in: CGRect(origin: .zero, size: size))
        context.setFillColor(fill.cgColor)
        context.fillEllipse(in: CGRect(origin: .zero, size: size).insetBy(dx: 2.0, dy: 2.0))
        context.setStrokeColor(UIColor.white.cgColor)
        context.setLineWidth(1.66)
        context.setLineCap(.round)
        let c = size.width / 2.0
        if check {
            context.setLineJoin(.round)
            context.move(to: CGPoint(x: c - 3.8, y: c + 0.2))
            context.addLine(to: CGPoint(x: c - 1.1, y: c + 2.8))
            context.addLine(to: CGPoint(x: c + 3.9, y: c - 2.6))
        } else {
            context.move(to: CGPoint(x: c, y: c - 3.6))
            context.addLine(to: CGPoint(x: c, y: c + 3.6))
            context.move(to: CGPoint(x: c - 3.6, y: c))
            context.addLine(to: CGPoint(x: c + 3.6, y: c))
        }
        context.strokePath()
    })
}

/// A post's text without the hashtags that close it («…\n\n#путешествия»): the card shows them as its topic.
func telenokFeedDroppingClosingHashtags(text: String, entities: [Vafumelu]) -> (String, [Vafumelu]) {
    let ns = text as NSString
    var end = ns.length
    // Walk back over the closing paragraphs made of hashtags only.
    while end > 0 {
        let paragraph = ns.lineRange(for: NSRange(location: end - 1, length: 0))
        let line = ns.substring(with: paragraph).trimmingCharacters(in: .whitespacesAndNewlines)
        if line.isEmpty {
            end = paragraph.location
            continue
        }
        let words = line.split(whereSeparator: { $0 == " " })
        if !words.isEmpty && words.allSatisfy({ $0.hasPrefix("#") && $0.count > 1 }) {
            end = paragraph.location
            continue
        }
        break
    }
    if end == ns.length {
        return (text, entities)
    }
    let kept = ns.substring(to: end).trimmingCharacters(in: .whitespacesAndNewlines)
    if kept.isEmpty {
        return (text, entities)
    }
    let length = (kept as NSString).length
    return (kept, entities.filter { $0.range.upperBound <= length })
}

/// The text cut where a sentence or a paragraph ends, followed by «Подробнее», when that end falls within the last
/// lines the card shows (a cut far earlier would hide too much: nil, and the chat's own truncation does).
func telenokFeedCutAtSentence(_ text: NSAttributedString, maxLines: Int, constrainedSize: CGSize, cutout: Davuge?, more: NSAttributedString) -> NSAttributedString? {
    let string = text.string as NSString
    var ends: [Int] = []
    let enders = CharacterSet(charactersIn: ".!?…»)")
    var index = 0
    while index < string.length {
        let c = string.character(at: index)
        if c == 0x0A {
            ends.append(index)
        } else if let scalar = Unicode.Scalar(c), enders.contains(scalar), index + 1 < string.length {
            let next = string.character(at: index + 1)
            if next == 0x20 || next == 0x0A {
                ends.append(index + 1)
            }
        }
        index += 1
    }
    let minLines = max(2, Int((Double(maxLines) * 0.6).rounded()))
    var tries = 0
    for end in Set(ends).sorted(by: >) {
        let prefix = (string.substring(to: end) as String).trimmingCharacters(in: .whitespacesAndNewlines)
        if prefix.isEmpty {
            continue
        }
        let prefixLength = (prefix as NSString).length
        let cut = NSMutableAttributedString(attributedString: text.attributedSubstring(from: NSRange(location: 0, length: prefixLength)))
        cut.append(NSAttributedString(string: " ", attributes: more.attributes(at: 0, effectiveRange: nil)))
        cut.append(more)
        let layout = Vefamed.asyncLayout(nil)(Lovapupid(attributedString: cut, maximumNumberOfLines: 0, truncationType: .end, constrainedSize: constrainedSize, cutout: cutout)).0
        if layout.numberOfLines <= maxLines {
            return layout.numberOfLines >= minLines ? cut : nil
        }
        tries += 1
        if tries > 24 {
            return nil
        }
    }
    return nil
}

/// The touches of a post's inline buttons (owner 27.11: «скролля по ленте через кнопку, она прожимается»). Telegram's
/// buttons are UIControls, and the list's pan does not begin over a UIControl that is tracking
/// (Rolemob.gestureRecognizerShouldBegin), so a drag begun on a button never scrolled and its lift pressed it.
/// This plain view lies over the rows instead: a touch lights the button under it as the button itself does; moving
/// more than a tap's slop, or the list's pan taking the touch (cancel), puts the light out; only a lift without a move,
/// still on the button, presses it (its own touchUpInside, so the chat's handling runs).
final class TelenokFeedButtonsTouchView: UIView {
    weak var buttonsView: UIView?
    private weak var current: Gumival?
    private var startLocation = CGPoint()

    override init(frame: CGRect) {
        super.init(frame: frame)
        self.isAccessibilityElement = false
        self.backgroundColor = .clear
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return self.button(at: point) != nil
    }

    private func button(at point: CGPoint) -> Gumival? {
        guard let buttonsView = self.buttonsView else {
            return nil
        }
        var stack: [UIView] = [buttonsView]
        while let view = stack.popLast() {
            if let button = view as? Gumival, !button.isHidden, button.isUserInteractionEnabled, button.bounds.contains(self.convert(point, to: button)) {
                return button
            }
            stack.append(contentsOf: view.subviews)
        }
        return nil
    }

    private func release(press: Bool) {
        guard let button = self.current else {
            return
        }
        self.current = nil
        button.highligthedChanged(false)
        if press {
            button.sendActions(for: .touchUpInside)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else {
            return
        }
        self.release(press: false)
        self.startLocation = touch.location(in: self)
        if let button = self.button(at: self.startLocation) {
            self.current = button
            button.highligthedChanged(true)
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, self.current != nil else {
            return
        }
        let location = touch.location(in: self)
        if abs(location.x - self.startLocation.x) > 8.0 || abs(location.y - self.startLocation.y) > 8.0 {
            self.release(press: false)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, let button = self.current else {
            return
        }
        self.release(press: button.bounds.contains(touch.location(in: button)))
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.release(press: false)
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
