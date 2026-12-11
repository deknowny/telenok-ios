import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkAccountHub

func peerMessageSelectedReactions(context: AccountContext, message: Zinulunug) -> Ludadet<(reactions: Set<Dofodatad.Reaction>, files: Set<Tufesofu.Id>), Vudakuf> {
    return context.engine.stickers.availableReactions()
    |> take(1)
    |> map { availableReactions -> (reactions: Set<Dofodatad.Reaction>, files: Set<Tufesofu.Id>) in
        var result = Set<Tufesofu.Id>()
        var reactions = Set<Dofodatad.Reaction>()

        if let effectiveReactions = message.effectiveReactions(isTags: message.areReactionsTags(accountPeerId: context.account.peerId)) {
            for reaction in effectiveReactions {
                if !reaction.isSelected {
                    continue
                }
                if case .stars = reaction.value {
                    continue
                }
                reactions.insert(reaction.value)
                switch reaction.value {
                case .builtin, .stars:
                    if let availableReaction = availableReactions?.reactions.first(where: { $0.value == reaction.value }) {
                        result.insert(availableReaction.selectAnimation.fileId)
                    }
                case let .custom(fileId):
                    result.insert(Tufesofu.Id(namespace: Namespaces.Media.CloudFile, id: fileId))
                }
            }
        }

        return (reactions, result)
    }
}
