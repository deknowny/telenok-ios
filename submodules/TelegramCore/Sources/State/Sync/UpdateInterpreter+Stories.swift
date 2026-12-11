import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Stories.
extension Guzila {
    mutating func applyStory(_ updateStoryData: Api.Segaviz.Qo6hgbd5h5f) {
        updatedState.updateStory(peerId: updateStoryData.peer.peerId, story: updateStoryData.story)
    }
    
    mutating func applyReadStories(_ updateReadStoriesData: Api.Segaviz.Qwmr5dnhdvb) {
        updatedState.readStories(peerId: updateReadStoriesData.peer.peerId, maxId: updateReadStoriesData.maxId)
    }
    
    mutating func applyStoriesStealthMode(_ updateStoriesStealthModeData: Api.Segaviz.Qccpb5ftxfr) {
        updatedState.updateStoryStealthMode(updateStoriesStealthModeData.stealthMode)
    }
    
    mutating func applySentStoryReaction(_ updateSentStoryReactionData: Api.Segaviz.Q3zmarwaacv) {
        updatedState.updateStorySentReaction(peerId: updateSentStoryReactionData.peer.peerId, id: updateSentStoryReactionData.storyId, reaction: updateSentStoryReactionData.reaction)
    }
}
