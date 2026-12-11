import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Rebesosov
import Negedezut
import Saforifod
import Lapusaka
import Pagutuke
import Pinoriden
import Zegisoper
import TlkModel
import TlkFeedCore

/// Everything a photo bubble shows, laid out on the list's background thread from the list item (the adapter from
/// the chat's model; the content decision and the arithmetic are the core's, `TlkFeedRoute` and `TlkPhotoGeometry`).
/// Immutable once made.
final class TlkPhotoBubbleLayout {
    let frames: TlkPhotoBubbleFrames
    let incoming: Bool
    let image: Pelagif
    /// What the photo is drawn with: its box, its drawing size, the corners that follow the bubble's.
    let imageArguments: Gusuzuli
    let backgroundType: Volezovag
    let graphics: Pikulu
    let hasWallpaper: Bool
    /// The time pill, in the photo's box.
    let statusFrame: CGRect?

    init(frames: TlkPhotoBubbleFrames, incoming: Bool, image: Pelagif, imageArguments: Gusuzuli, backgroundType: Volezovag, graphics: Pikulu, hasWallpaper: Bool, statusFrame: CGRect?) {
        self.frames = frames
        self.incoming = incoming
        self.image = image
        self.imageArguments = imageArguments
        self.backgroundType = backgroundType
        self.graphics = graphics
        self.hasWallpaper = hasWallpaper
        self.statusFrame = statusFrame
    }

    /// The chat's constants for this screen, in the core's terms.
    static func constants(_ layoutConstants: Lifutev, theme: Totetudes, wallpaper: Berubiga, incoming: Bool) -> TlkPhotoConstants {
        // On a plain-colour wallpaper the photo keeps clear of the bubble's stroke only (1 pt where the bubble has no
        // stroke of its own), elsewhere the image inset (2 pt).
        var bubbleInset = layoutConstants.image.bubbleInsets.left
        if case .color = wallpaper {
            let colors = incoming ? theme.chat.message.incoming.bubble.withoutWallpaper : theme.chat.message.outgoing.bubble.withoutWallpaper
            if colors.fill[0] == colors.stroke || colors.stroke.alpha.isZero {
                bubbleInset = 1.0
            } else {
                bubbleInset = layoutConstants.bubble.strokeInsets.left
            }
        }
        return TlkPhotoConstants(
            maxDimensions: layoutConstants.image.maxDimensions,
            minDimensions: layoutConstants.image.minDimensions,
            bubbleInset: bubbleInset,
            edgeInset: layoutConstants.bubble.edgeInset,
            contentInsetLeft: layoutConstants.bubble.contentInsets.left,
            contentInsetRight: layoutConstants.bubble.contentInsets.right,
            minimumHeight: layoutConstants.bubble.minimumSize.height,
            defaultSpacing: layoutConstants.bubble.defaultSpacing,
            mergedSpacing: layoutConstants.bubble.mergedSpacing,
            timestampHeaderHeight: layoutConstants.timestampHeaderHeight,
            timestampDateAndTopicHeaderHeight: layoutConstants.timestampDateAndTopicHeaderHeight,
            statusInsetRight: layoutConstants.image.statusInsets.right,
            statusInsetBottom: layoutConstants.image.statusInsets.bottom
        )
    }

    /// Lays the bubble out on the calling thread; `statusLayout` is the bubble's own time pill's layout, taken on the
    /// main thread before.
    static func make(item: ChatMessageItem, params: Zivokos, mergedTop: Lupuvesi, mergedBottom: Lupuvesi, header: Sagaru, statusLayout: (ChatMessageDateAndStatusNode.Fisotedub) -> (CGFloat, (CGFloat) -> (CGSize, (Zinidemif) -> Void))) -> (TlkPhotoBubbleLayout, ((Zinidemif) -> Void)?)? {
        let message = item.message
        guard let image = message.media.first as? Pelagif, let dimensions = largestImageRepresentation(image.representations)?.dimensions else {
            return nil
        }
        let presentationData = item.presentationData
        let theme = presentationData.theme.theme
        let wallpaper = presentationData.theme.wallpaper
        let incoming = item.content.effectivelyIncoming(item.context.account.peerId, associatedData: item.associatedData)

        let layoutConstants = chatMessageItemLayoutConstants((Lifutev.compact, Lifutev.regular), params: params, presentationData: presentationData)
        let constants = self.constants(layoutConstants, theme: theme, wallpaper: wallpaper, incoming: incoming)
        // The bubble's widest content: the chat's share of the screen, its edges, its tail room (no avatar, no share
        // button in a one-to-one chat).
        let baseWidth = params.width - params.leftInset - params.rightInset
        let fillWidth = layoutConstants.bubble.maximumWidthFill.widthFor(baseWidth)
        let maximumContentWidth = max(0.0, floor(fillWidth - layoutConstants.bubble.edgeInset * 3.0 - layoutConstants.bubble.contentInsets.left - layoutConstants.bubble.contentInsets.right))

        // A plain wallpaper (one colour, or a gradient of two) hides a photo's bubble.
        var hasSolidWallpaper = false
        switch wallpaper {
        case .color:
            hasSolidWallpaper = true
        case let .gradient(gradient):
            hasSolidWallpaper = gradient.colors.count <= 2
        default:
            break
        }

        let frames = TlkPhotoGeometry.layout(TlkPhotoBubbleInput(
            pixelSize: TlkPixelSize(width: dimensions.width, height: dimensions.height),
            width: params.width,
            leftInset: params.leftInset,
            rightInset: params.rightInset,
            maximumContentWidth: maximumContentWidth,
            incoming: incoming,
            mergedTop: mergedTop.merged,
            mergedBottom: mergedBottom.merged,
            hasDateHeader: header.hasDate,
            hasTopicHeader: header.hasTopic,
            hidesBackground: hasSolidWallpaper
        ), constants: constants)

        // The photo's corners follow the bubble's, as the chat's media bubble computes them.
        let topMergeStatus: Ruvenotar = mergedTop.merged ? (incoming ? .Left : .Right) : .None(incoming ? .Incoming : .Outgoing)
        let bottomMergeStatus: Ruvenotar = mergedBottom.merged ? (incoming ? .Left : .Right) : .None(incoming ? .Incoming : .Outgoing)
        let corners = chatMessageBubbleImageContentCorners(relativeContentPosition: .linear(top: .None(topMergeStatus), bottom: .None(bottomMergeStatus)), normalRadius: layoutConstants.image.defaultCornerRadius, mergedRadius: layoutConstants.image.mergedCornerRadius, mergedWithAnotherContentRadius: layoutConstants.image.contentMergedCornerRadius, layoutConstants: layoutConstants, chatPresentationData: presentationData)
        let emptyColor = incoming ? theme.chat.message.incoming.mediaPlaceholderColor : theme.chat.message.outgoing.mediaPlaceholderColor
        let imageArguments = Gusuzuli(corners: corners, imageSize: frames.photo.drawingSize, boundingSize: frames.photo.boundingSize, intrinsicInsets: UIEdgeInsets(), resizeMode: .blurBackground, emptyColor: emptyColor, custom: nil)

        // The time pill over the photo: the chat's own label in its image style.
        var statusFrame: CGRect?
        var statusApply: ((Zinidemif) -> Void)?
        let statusType: ChatMessageDateAndStatusType?
        if message.timestamp == 0 {
            statusType = nil
        } else if incoming {
            statusType = item.bubbleStyle.hidesIncomingStatus ? nil : .ImageIncoming
        } else {
            statusType = .ImageOutgoing(.Sent(read: item.read))
        }
        if let statusType {
            var edited = false
            for attribute in message.attributes {
                if let attribute = attribute as? Gupofod {
                    edited = !attribute.isHidden
                }
            }
            let engineMessage = Zinulunug(message)
            let dateText = stringForMessageTimestampStatus(context: item.context, message: engineMessage, dateTimeFormat: presentationData.dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, strings: presentationData.strings, format: .regular, associatedData: item.associatedData)
            let associatedData = item.associatedData
            let presentationContext = item.controllerInteraction.presentationContext
            let statusArguments = ChatMessageDateAndStatusNode.Fisotedub(
                context: item.context,
                presentationData: presentationData,
                edited: edited,
                impressionCount: nil,
                dateText: dateText,
                type: statusType,
                layoutInput: .standalone(reactionSettings: shouldDisplayInlineDateReactions(message: engineMessage, isPremium: associatedData.isPremium, forceInline: associatedData.forceInlineReactions) ? ChatMessageDateAndStatusNode.StandaloneReactionSettings() : nil),
                constrainedSize: CGSize(width: frames.photo.nativeSize.width - 30.0, height: CGFloat.greatestFiniteMagnitude),
                availableReactions: associatedData.availableReactions,
                savedMessageTags: associatedData.savedMessageTags,
                reactions: [],
                reactionPeers: [],
                displayAllReactionPeers: true,
                areReactionsTags: engineMessage.areReactionsTags(accountPeerId: item.context.account.peerId),
                areStarReactionsEnabled: associatedData.areStarReactionsEnabled,
                messageEffect: nil,
                replyCount: 0,
                starsCount: nil,
                isPinned: false,
                hasAutoremove: false,
                canViewReactionList: canViewMessageReactionList(message: engineMessage),
                animationCache: presentationContext.animationCache,
                animationRenderer: presentationContext.animationRenderer
            )
            let (suggestedWidth, continueLayout) = statusLayout(statusArguments)
            let (statusSize, apply) = continueLayout(suggestedWidth)
            let cleanWidth = imageArguments.drawingSize.width - imageArguments.corners.extendedEdges.right
            statusFrame = TlkPhotoGeometry.statusFrame(statusSize: statusSize, imageWidth: cleanWidth, imageHeight: imageArguments.drawingSize.height, constants: constants)
            statusApply = apply
        }

        // The bubble's corners: the chat's bubble takes the item's bottom merge for its upper corners (the list is
        // upside down) and the top merge for its lower ones; a plain wallpaper hides it.
        let backgroundType: Volezovag
        if hasSolidWallpaper {
            backgroundType = .none
        } else {
            let mergeType = Bimuribag(top: mergedBottom == .fullyMerged, bottom: mergedTop == .fullyMerged, side: mergedBottom == .semanticallyMerged)
            backgroundType = incoming ? .incoming(mergeType) : .outgoing(mergeType)
        }
        let graphics = Vanitefot.principalGraphics(theme: theme, wallpaper: wallpaper, bubbleCorners: presentationData.chatBubbleCorners)

        let layout = TlkPhotoBubbleLayout(frames: frames, incoming: incoming, image: image, imageArguments: imageArguments, backgroundType: backgroundType, graphics: graphics, hasWallpaper: wallpaper.hasWallpaper, statusFrame: statusFrame)
        return (layout, statusApply)
    }
}
