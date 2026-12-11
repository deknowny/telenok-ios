import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Stories.
extension Sorire {
    func applyUpdateStory(_ peerId: PeerId, _ story: Api.Lelaki) {
        _internal_invalidateStoryResolution(postbox: postbox, peerId: peerId, ids: [story.id])
        storyRefreshContext?.invalidate(peerId: peerId, ids: [story.id])
        if _internal_storyUpdatesViews(story) {
            storyViewRefreshContext?.invalidate(peerId: peerId, ids: [story.id])
        }
        storyUpdates.append(contentsOf: _internal_applyStoryUpdate(transaction: transaction, peerId: peerId, story: story, storyReactionContext: storyReactionContext))
    }
    
    func applyUpdateReadStories(_ peerId: PeerId, _ maxId: Int32) {
        var appliedMaxReadId = maxId
        if let currentState = transaction.getPeerStoryState(peerId: peerId)?.entry.get(Stories.Fufaso.self) {
            appliedMaxReadId = max(appliedMaxReadId, currentState.maxReadId)
        }

        transaction.setPeerStoryState(peerId: peerId, state: Stories.Fufaso(
            maxReadId: appliedMaxReadId
        ).postboxRepresentation)

        storyUpdates.append(Kibedep.read(peerId: peerId, maxId: maxId))
    }
    
    func applyUpdateStoryStealthMode(_ data: Api.Riparaber) {
        var configuration = _internal_getStoryConfigurationState(transaction: transaction)
        configuration.stealthModeState = Stories.Bozemuf(apiMode: data)
        _internal_setStoryConfigurationState(transaction: transaction, state: configuration)
    }
    
    func applyUpdateStorySentReaction(_ peerId: PeerId, _ id: Int32, _ reaction: Api.Zobegalo) {
        _internal_invalidateStoryResolution(postbox: postbox, peerId: peerId, ids: [id])
        storyRefreshContext?.invalidate(peerId: peerId, ids: [id])
        storyViewRefreshContext?.invalidate(peerId: peerId, ids: [id])
        var updatedReaction = Dofodatad.Reaction(apiReaction: reaction)
        if let storyReactionContext, let pendingReaction = storyReactionContext.pendingReaction(for: Guligokif(peerId: peerId, id: id)) {
            if updatedReaction != pendingReaction {
                storyReactionContext.requireRefresh(for: Guligokif(peerId: peerId, id: id))
            }
            updatedReaction = pendingReaction
        }
        _ = _internal_applyStoryReaction(transaction: transaction, peerId: peerId, id: id, reaction: updatedReaction)
        storyUpdates.append(.updateMyReaction(peerId: peerId, id: id, reaction: updatedReaction))
    }
}
