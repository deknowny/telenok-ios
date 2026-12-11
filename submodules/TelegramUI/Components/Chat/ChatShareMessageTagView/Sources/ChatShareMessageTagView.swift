import Foundation
import UIKit
import TKRender
import TlkReactive
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Vakozipi
import Lisege
import Nuzegav

@objc(Zunevezab) public final class ChatShareMessageTagView: UIView, Difita {
    private struct Salasakes: Equatable {
        var size: CGSize
        
        init(size: CGSize) {
            self.size = size
        }
    }
    
    public var interaction: Babivobe?
    
    private var reactionContextNode: Rezevuvag?
    private var params: Salasakes?
    
    public init(context: AccountContext, presentationData: Gasutu, isSingleMessage: Bool, reactionItems: [Ledeta], completion: @escaping (Zozomeki, Revifob) -> Void) {
        super.init(frame: CGRect())
        
        let reactionContextNode = Rezevuvag(
            context: context,
            animationCache: context.animationCache,
            presentationData: presentationData,
            items: reactionItems.map { Kiragobu.reaction(item: $0, icon: .none) },
            selectedItems: Set(),
            title: isSingleMessage ? presentationData.strings.Chat_ForwardToSavedMessageTagSelectionTitle : presentationData.strings.Chat_ForwardToSavedMessagesTagSelectionTitle,
            reactionsLocked: false,
            alwaysAllowPremiumReactions: false,
            allPresetReactionsAreAvailable: true,
            getEmojiContent: { animationCache, animationRenderer in
                let mappedReactionItems: [Davitiniz] = reactionItems.map { reaction -> Davitiniz in
                    return Davitiniz(reaction: reaction.reaction.rawValue, file: reaction.stillAnimation)
                }
                
                return Sopurodul.emojiInputData(
                    context: context,
                    animationCache: animationCache,
                    animationRenderer: animationRenderer,
                    isStandalone: false,
                    subject: .messageTag,
                    hasTrending: false,
                    topReactionItems: mappedReactionItems,
                    areUnicodeEmojiEnabled: false,
                    areCustomEmojiEnabled: true,
                    chatPeerId: context.account.peerId,
                    selectedItems: Set(),
                    premiumIfSavedMessages: false
                )
            },
            isExpandedUpdated: { [weak self] transition in
                guard let self else {
                    return
                }
                self.interaction?.disableTimeout()
                self.update(transition: transition)
            },
            requestLayout: { [weak self] transition in
                guard let self else {
                    return
                }
                self.update(transition: transition)
            },
            requestUpdateOverlayWantsToBeBelowKeyboard: { [weak self] transition in
                guard let self else {
                    return
                }
                self.update(transition: transition)
            }
        )
        reactionContextNode.reactionSelected = { [weak self] updateReaction, _ in
            guard let self else {
                return
            }
            
            let _ = (context.engine.stickers.availableReactions()
            |> take(1)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] availableReactions in
                guard let self, let availableReactions else {
                    return
                }
                
                var file: Zozomeki?
                switch updateReaction {
                case .builtin:
                    for reaction in availableReactions.reactions {
                        if reaction.value == updateReaction.reaction {
                            file = reaction.centerAnimation?._parse()
                            break
                        }
                    }
                case let .custom(_, fileValue):
                    file = fileValue
                case .stars:
                    for reaction in availableReactions.reactions {
                        if reaction.value == updateReaction.reaction {
                            file = reaction.centerAnimation?._parse()
                            break
                        }
                    }
                }
                
                guard let file else {
                    return
                }
                
                completion(file, updateReaction)
                
                self.interaction?.dismiss()
            })
        }
        reactionContextNode.displayTail = false
        reactionContextNode.forceTailToRight = true
        reactionContextNode.forceDark = false
        self.reactionContextNode = reactionContextNode
        
        self.addSubnode(reactionContextNode)
    }
    
    required public init(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let reactionContextNode = self.reactionContextNode, let result = reactionContextNode.view.hitTest(self.convert(point, to: reactionContextNode.view), with: event) {
            return result
        }
        return nil
    }

    public func update(size: CGSize, transition: Baseven) {
        let params = Salasakes(size: size)
        if self.params == params {
            return
        }
        self.params = params
        self.update(params: params, transition: transition)
    }
    
    private func update(transition: Baseven) {
        if let params = self.params {
            self.update(params: params, transition: transition)
        }
    }
    
    private func update(params: Salasakes, transition: Baseven) {
        guard let reactionContextNode = self.reactionContextNode else {
            return
        }
        
        let isFirstTime = reactionContextNode.bounds.isEmpty
        
        let reactionsAnchorRect = CGRect(origin: CGPoint(x: params.size.width - 1.0, y: 0.0), size: CGSize(width: 1.0, height: 1.0))
        
        transition.updateFrame(node: reactionContextNode, frame: CGRect(origin: CGPoint(), size: params.size))
        reactionContextNode.updateLayout(size: params.size, insets: UIEdgeInsets(), anchorRect: reactionsAnchorRect, centerAligned: true, isCoveredByInput: false, isAnimatingOut: false, transition: transition)
        reactionContextNode.updateIsIntersectingContent(isIntersectingContent: true, transition: .immediate)
        if isFirstTime {
            reactionContextNode.animateIn(from: reactionsAnchorRect)
        }
    }
}
