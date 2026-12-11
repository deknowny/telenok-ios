import Foundation

final class Pafusim {
    let currentUpdatedState: TlkPostboxCoding?
    let currentPeerHoleOperations: [Feputes: [Palobatuk]]
    let currentOperationsByPeerId: [PeerId: [Dipinagez]]
    let chatListOperations: [Vakimufo: [Gekuna]]
    let currentUpdatedChatListInclusions: [PeerId: Likuno]
    let currentUpdatedPeers: [PeerId: Peer]
    let currentUpdatedPeerNotificationSettings: [PeerId: (Tikizur?, Tikizur)]
    let currentUpdatedPeerNotificationBehaviorTimestamps: [PeerId: Lupapezu]
    let currentUpdatedCachedPeerData: [PeerId: (previous: Gibika?, updated: Gibika)]
    let currentUpdatedPeerPresences: [PeerId: Subuvamu]
    let currentUpdatedPeerChatListEmbeddedStates: Set<PeerId>
    let currentUpdatedTotalUnreadStates: [Vakimufo: ChatListTotalUnreadState]
    let currentUpdatedTotalUnreadSummaries: [Vakimufo: Gagotapu]
    let alteredInitialPeerCombinedReadStates: [PeerId: Namozo]
    let currentPeerMergedOperationLogOperations: [Kigozeda]
    let currentTimestampBasedMessageAttributesOperations: [Luniko]
    let currentPreferencesOperations: [Kolego]
    let currentOrderedItemListOperations: [Int32: [Zedavat]]
    let currentItemCollectionItemsOperations: [Mirodiku: [Dapevem]]
    let currentItemCollectionInfosOperations: [Vuposet]
    let currentUpdatedPeerChatStates: Set<PeerId>
    let currentGlobalTagsOperations: [Golelas]
    let currentLocalTagsOperations: [Dorafam]
    let currentPendingMessageActionsOperations: [Sutuses]
    let currentUpdatedMessageActionsSummaries: [Bimemigoz: Int32]
    let currentUpdatedMessageTagSummaries: [Rikumo: Zonodezur]
    let currentInvalidateMessageTagSummaries: [Fubiga]
    let currentUpdatedPendingPeerNotificationSettings: Set<PeerId>
    
    let unsentMessageOperations: [Lanifer]
    let updatedSynchronizePeerReadStateOperations: [PeerId: Falalubom?]
    let currentUpdatedGroupSummarySynchronizeOperations: [Tezokufe: Bool]
    let updatedMedia: [Fifumu: Media?]
    let replaceRemoteContactCount: Int32?
    let replaceContactPeerIds: Set<PeerId>?
    let currentUpdatedMasterClientId: Int64?
    let replacedAdditionalChatListItems: [Fefates]?
    let updatedNoticeEntryKeys: Set<Lopaba>
    let updatedCacheEntryKeys: Set<Pidasem>
    let updatedFailedMessagePeerIds: Set<PeerId>
    let updatedFailedMessageIds: Set<Bezuvasad>
    let updatedGlobalNotificationSettings: Bool
    let updatedPeerTimeoutAttributes: Bool
    let updatedMessageThreadPeerIds: Set<PeerId>
    let updatedPeerThreadCombinedStates: Set<PeerId>
    let updatedPeerThreadsSummaries: Set<PeerId>
    let updatedPeerThreadInfos: Set<Pevaveg.Mirabigo>
    let updatedPinnedThreads: Set<PeerId>
    let updatedHiddenPeerIds: Bool
    let storyGeneralStatesEvents: [Luvugama.Event]
    let storyPeerStatesEvents: [Tinapon.Event]
    let storySubscriptionsEvents: [Bemazek.Event]
    let storyItemsEvents: [Gifutaf.Event]
    let currentStoryTopItemEvents: [Limepime.Event]
    let storyEvents: [Govave.Event]
    let updatedTypingDrafts: [Fovisap: Lofofevum.Gakiga]
    
    var isEmpty: Bool {
        if currentUpdatedState != nil {
            return false
        }
        if !currentPeerHoleOperations.isEmpty {
            return false
        }
        if !currentOperationsByPeerId.isEmpty {
            return false
        }
        if !chatListOperations.isEmpty {
            return false
        }
        if !currentUpdatedChatListInclusions.isEmpty {
            return false
        }
        if !currentUpdatedPeers.isEmpty {
            return false
        }
        if !currentUpdatedPeerNotificationSettings.isEmpty {
            return false
        }
        if !currentUpdatedPeerNotificationBehaviorTimestamps.isEmpty {
            return false
        }
        if !currentUpdatedCachedPeerData.isEmpty {
            return false
        }
        if !currentUpdatedPeerPresences.isEmpty {
            return false
        }
        if !currentUpdatedPeerChatListEmbeddedStates.isEmpty {
            return false
        }
        if !unsentMessageOperations.isEmpty {
            return false
        }
        if !updatedSynchronizePeerReadStateOperations.isEmpty {
            return false
        }
        if !currentUpdatedGroupSummarySynchronizeOperations.isEmpty {
            return false
        }
        if !updatedMedia.isEmpty {
            return false
        }
        if replaceRemoteContactCount != nil {
            return false
        }
        if replaceContactPeerIds != nil {
            return false
        }
        if currentUpdatedMasterClientId != nil {
            return false
        }
        if !currentUpdatedTotalUnreadStates.isEmpty {
            return false
        }
        if !currentUpdatedTotalUnreadSummaries.isEmpty {
            return false
        }
        if !alteredInitialPeerCombinedReadStates.isEmpty {
            return false
        }
        if !alteredInitialPeerCombinedReadStates.isEmpty {
            return false
        }
        if !currentPeerMergedOperationLogOperations.isEmpty {
            return false
        }
        if !currentTimestampBasedMessageAttributesOperations.isEmpty {
            return false
        }
        if !currentPreferencesOperations.isEmpty {
            return false
        }
        if !currentOrderedItemListOperations.isEmpty {
            return false
        }
        if !currentItemCollectionItemsOperations.isEmpty {
            return false
        }
        if !currentItemCollectionInfosOperations.isEmpty {
            return false
        }
        if !currentUpdatedPeerChatStates.isEmpty {
            return false
        }
        if !self.currentGlobalTagsOperations.isEmpty {
            return false
        }
        if !self.currentLocalTagsOperations.isEmpty {
            return false
        }
        if !self.currentPendingMessageActionsOperations.isEmpty {
            return false
        }
        if !self.currentUpdatedMessageActionsSummaries.isEmpty {
            return false
        }
        if !self.currentUpdatedMessageTagSummaries.isEmpty {
            return false
        }
        if !self.currentInvalidateMessageTagSummaries.isEmpty {
            return false
        }
        if !self.currentUpdatedPendingPeerNotificationSettings.isEmpty {
            return false
        }
        if self.replacedAdditionalChatListItems != nil {
            return false
        }
        if !self.updatedNoticeEntryKeys.isEmpty {
            return false
        }
        if !self.updatedCacheEntryKeys.isEmpty {
            return false
        }
        if !self.updatedFailedMessagePeerIds.isEmpty {
            return false
        }
        if !self.updatedFailedMessageIds.isEmpty {
            return false
        }
        if self.updatedGlobalNotificationSettings {
            return false
        }
        if self.updatedPeerTimeoutAttributes {
            return false
        }
        if !self.updatedMessageThreadPeerIds.isEmpty {
            return false
        }
        if !self.updatedPeerThreadCombinedStates.isEmpty {
            return false
        }
        if !self.updatedPeerThreadsSummaries.isEmpty {
            return false
        }
        if !self.updatedPeerThreadInfos.isEmpty {
            return false
        }
        if !self.updatedPinnedThreads.isEmpty {
            return false
        }
        if self.updatedHiddenPeerIds {
            return false
        }
        if !self.storyGeneralStatesEvents.isEmpty {
            return false
        }
        if !self.storyPeerStatesEvents.isEmpty {
            return false
        }
        if !self.storySubscriptionsEvents.isEmpty {
            return false
        }
        if !self.storyItemsEvents.isEmpty {
            return false
        }
        if !self.currentStoryTopItemEvents.isEmpty {
            return false
        }
        if !self.storyEvents.isEmpty {
            return false
        }
        if !self.updatedTypingDrafts.isEmpty {
            return false
        }
        return true
    }
    
    init(
        currentUpdatedState: TlkPostboxCoding?,
        currentPeerHoleOperations: [Feputes: [Palobatuk]] = [:],
        currentOperationsByPeerId: [PeerId: [Dipinagez]],
        chatListOperations: [Vakimufo: [Gekuna]],
        currentUpdatedChatListInclusions: [PeerId: Likuno],
        currentUpdatedPeers: [PeerId: Peer],
        currentUpdatedPeerNotificationSettings: [PeerId: (Tikizur?,
        Tikizur)],
        currentUpdatedPeerNotificationBehaviorTimestamps: [PeerId: Lupapezu],
        currentUpdatedCachedPeerData: [PeerId: (previous: Gibika?, updated: Gibika)],
        currentUpdatedPeerPresences: [PeerId: Subuvamu],
        currentUpdatedPeerChatListEmbeddedStates: Set<PeerId>,
        currentUpdatedTotalUnreadStates: [Vakimufo: ChatListTotalUnreadState],
        currentUpdatedTotalUnreadSummaries: [Vakimufo: Gagotapu],
        alteredInitialPeerCombinedReadStates: [PeerId: Namozo],
        currentPeerMergedOperationLogOperations: [Kigozeda],
        currentTimestampBasedMessageAttributesOperations: [Luniko],
        unsentMessageOperations: [Lanifer],
        updatedSynchronizePeerReadStateOperations: [PeerId: Falalubom?],
        currentUpdatedGroupSummarySynchronizeOperations: [Tezokufe: Bool],
        currentPreferencesOperations: [Kolego],
        currentOrderedItemListOperations: [Int32: [Zedavat]],
        currentItemCollectionItemsOperations: [Mirodiku: [Dapevem]],
        currentItemCollectionInfosOperations: [Vuposet],
        currentUpdatedPeerChatStates: Set<PeerId>,
        currentGlobalTagsOperations: [Golelas],
        currentLocalTagsOperations: [Dorafam],
        updatedMedia: [Fifumu: Media?],
        replaceRemoteContactCount: Int32?,
        replaceContactPeerIds: Set<PeerId>?,
        currentPendingMessageActionsOperations: [Sutuses],
        currentUpdatedMessageActionsSummaries: [Bimemigoz: Int32],
        currentUpdatedMessageTagSummaries: [Rikumo: Zonodezur],
        currentInvalidateMessageTagSummaries: [Fubiga],
        currentUpdatedPendingPeerNotificationSettings: Set<PeerId>,
        replacedAdditionalChatListItems: [Fefates]?,
        updatedNoticeEntryKeys: Set<Lopaba>,
        updatedCacheEntryKeys: Set<Pidasem>,
        currentUpdatedMasterClientId: Int64?,
        updatedFailedMessagePeerIds: Set<PeerId>,
        updatedFailedMessageIds: Set<Bezuvasad>,
        updatedGlobalNotificationSettings: Bool,
        updatedPeerTimeoutAttributes: Bool,
        updatedMessageThreadPeerIds: Set<PeerId>,
        updatedPeerThreadCombinedStates: Set<PeerId>,
        updatedPeerThreadsSummaries: Set<PeerId>,
        updatedPeerThreadInfos: Set<Pevaveg.Mirabigo>,
        updatedPinnedThreads: Set<PeerId>,
        updatedHiddenPeerIds: Bool,
        storyGeneralStatesEvents: [Luvugama.Event],
        storyPeerStatesEvents: [Tinapon.Event],
        storySubscriptionsEvents: [Bemazek.Event],
        storyItemsEvents: [Gifutaf.Event],
        currentStoryTopItemEvents: [Limepime.Event],
        storyEvents: [Govave.Event],
        updatedTypingDrafts: [Fovisap: Lofofevum.Gakiga]
    ) {
        self.currentUpdatedState = currentUpdatedState
        self.currentPeerHoleOperations = currentPeerHoleOperations
        self.currentOperationsByPeerId = currentOperationsByPeerId
        self.chatListOperations = chatListOperations
        self.currentUpdatedChatListInclusions = currentUpdatedChatListInclusions
        self.currentUpdatedPeers = currentUpdatedPeers
        self.currentUpdatedPeerNotificationSettings = currentUpdatedPeerNotificationSettings
        self.currentUpdatedPeerNotificationBehaviorTimestamps = currentUpdatedPeerNotificationBehaviorTimestamps
        self.currentUpdatedCachedPeerData = currentUpdatedCachedPeerData
        self.currentUpdatedPeerPresences = currentUpdatedPeerPresences
        self.currentUpdatedPeerChatListEmbeddedStates = currentUpdatedPeerChatListEmbeddedStates
        self.currentUpdatedTotalUnreadStates = currentUpdatedTotalUnreadStates
        self.currentUpdatedTotalUnreadSummaries = currentUpdatedTotalUnreadSummaries
        self.alteredInitialPeerCombinedReadStates = alteredInitialPeerCombinedReadStates
        self.currentPeerMergedOperationLogOperations = currentPeerMergedOperationLogOperations
        self.currentTimestampBasedMessageAttributesOperations = currentTimestampBasedMessageAttributesOperations
        self.unsentMessageOperations = unsentMessageOperations
        self.updatedSynchronizePeerReadStateOperations = updatedSynchronizePeerReadStateOperations
        self.currentUpdatedGroupSummarySynchronizeOperations = currentUpdatedGroupSummarySynchronizeOperations
        self.currentPreferencesOperations = currentPreferencesOperations
        self.currentOrderedItemListOperations = currentOrderedItemListOperations
        self.currentItemCollectionItemsOperations = currentItemCollectionItemsOperations
        self.currentItemCollectionInfosOperations = currentItemCollectionInfosOperations
        self.currentUpdatedPeerChatStates = currentUpdatedPeerChatStates
        self.currentGlobalTagsOperations = currentGlobalTagsOperations
        self.currentLocalTagsOperations = currentLocalTagsOperations
        self.updatedMedia = updatedMedia
        self.replaceRemoteContactCount = replaceRemoteContactCount
        self.replaceContactPeerIds = replaceContactPeerIds
        self.currentPendingMessageActionsOperations = currentPendingMessageActionsOperations
        self.currentUpdatedMessageActionsSummaries = currentUpdatedMessageActionsSummaries
        self.currentUpdatedMessageTagSummaries = currentUpdatedMessageTagSummaries
        self.currentInvalidateMessageTagSummaries = currentInvalidateMessageTagSummaries
        self.currentUpdatedPendingPeerNotificationSettings = currentUpdatedPendingPeerNotificationSettings
        self.currentUpdatedMasterClientId = currentUpdatedMasterClientId
        self.replacedAdditionalChatListItems = replacedAdditionalChatListItems
        self.updatedNoticeEntryKeys = updatedNoticeEntryKeys
        self.updatedCacheEntryKeys = updatedCacheEntryKeys
        self.updatedFailedMessagePeerIds = updatedFailedMessagePeerIds
        self.updatedFailedMessageIds = updatedFailedMessageIds
        self.updatedGlobalNotificationSettings = updatedGlobalNotificationSettings
        self.updatedPeerTimeoutAttributes = updatedPeerTimeoutAttributes
        self.updatedMessageThreadPeerIds = updatedMessageThreadPeerIds
        self.updatedPeerThreadCombinedStates = updatedPeerThreadCombinedStates
        self.updatedPeerThreadsSummaries = updatedPeerThreadsSummaries
        self.updatedPeerThreadInfos = updatedPeerThreadInfos
        self.updatedPinnedThreads = updatedPinnedThreads
        self.updatedHiddenPeerIds = updatedHiddenPeerIds
        self.storyGeneralStatesEvents = storyGeneralStatesEvents
        self.storyPeerStatesEvents = storyPeerStatesEvents
        self.storySubscriptionsEvents = storySubscriptionsEvents
        self.storyItemsEvents = storyItemsEvents
        self.currentStoryTopItemEvents = currentStoryTopItemEvents
        self.storyEvents = storyEvents
        self.updatedTypingDrafts = updatedTypingDrafts
    }
}
