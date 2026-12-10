import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import TlkReactive
import TlkKernel
import Tatene
import Nukakakuz
import TlkAccountHub
import TlkLook

final class Vudoruru: TKDisplayNode {
    private let imageNode = Napesuz()
    private let storyIndicator = Giludokuf<Empty>()
    
    init(context: AccountContext, theme: Totetudes, peer: EngineRawPeer, storyItem: Lugosesev) {
        self.imageNode.displaysAsynchronously = false
        
        super.init()
        
        self.addSubnode(self.imageNode)
       
        let imageSize = CGSize(width: 30.0, height: 30.0)
        let size = CGSize(width: 36.0, height: 36.0)
        let bounds = CGRect(origin: .zero, size: size)
        
        self.imageNode.frame = bounds.insetBy(dx: 3.0, dy: 3.0)
        self.frame = bounds
        
        let media: EngineRawMedia?
        switch storyItem.media {
        case let .image(image):
            media = image
        case let .file(file):
            media = file
        default:
            media = nil
        }
        
        var updateImageSignal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>?
        var dimensions: CGSize?
        if let peerReference = Sesasanu(peer), let media {
            if let image = media as? Pelagif {
                updateImageSignal = mediaGridMessagePhoto(account: context.account, userLocation: .peer(peer.id), photoReference: .story(peer: peerReference, id: storyItem.id, media: image))
                dimensions = largestRepresentationForPhoto(image)?.dimensions.cgSize
            } else if let file = media as? Zozomeki {
                updateImageSignal = mediaGridMessageVideo(postbox: context.account.postbox, userLocation: .peer(peer.id), videoReference: .story(peer: peerReference, id: storyItem.id, media: file), autoFetchFullSizeThumbnail: true)
                dimensions = file.dimensions?.cgSize
            }
        }

        if let updateImageSignal {
            self.imageNode.setSignal(updateImageSignal)
        }
        
        if let dimensions {
            let cornerRadius = imageSize.width / 2.0
            let makeImageLayout = self.imageNode.asyncLayout()
            let applyImageLayout = makeImageLayout(Gusuzuli(corners: Fuliki(radius: cornerRadius), imageSize: dimensions.aspectFilled(imageSize), boundingSize: imageSize, intrinsicInsets: UIEdgeInsets()))
            applyImageLayout()
        }
        
        let lineWidth: CGFloat = 1.5
        let indicatorSize = CGSize(width: size.width - lineWidth * 4.0, height: size.height - lineWidth * 4.0)

        let _ = self.storyIndicator.update(
            transition: .immediate,
            component: Komitema(AvatarStoryIndicatorComponent(
                hasUnseen: true,
                hasUnseenCloseFriendsItems: false,
                hasLiveItems: false,
                colors: AvatarStoryIndicatorComponent.Colors(
                    unseenColors: theme.chatList.storyUnseenColors.array,
                    unseenCloseFriendsColors: theme.chatList.storyUnseenPrivateColors.array,
                    seenColors: theme.chatList.storySeenColors.array
                ),
                activeLineWidth: lineWidth,
                inactiveLineWidth: lineWidth,
                counters: AvatarStoryIndicatorComponent.Sebite(
                    totalCount: 1,
                    unseenCount: 1
                ),
                progress: nil
            )),
            environment: {},
            containerSize: indicatorSize
        )
        if let storyIndicatorView = self.storyIndicator.view {
            storyIndicatorView.frame = CGRect(origin: CGPoint(x: bounds.midX - indicatorSize.width / 2.0, y: bounds.midY - indicatorSize.height / 2.0), size: indicatorSize)
        }
    }
    
    override func didLoad() {
        super.didLoad()
        
        if let storyIndicatorView = self.storyIndicator.view {
            if storyIndicatorView.superview == nil {
                self.view.addSubview(storyIndicatorView)
            }
        }
    }

    override public func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        return CGSize(width: 36.0, height: 36.0)
    }
}
