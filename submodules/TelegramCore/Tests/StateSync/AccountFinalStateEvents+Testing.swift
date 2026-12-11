import Foundation
import TlkVault
import Palinunob
@testable import TlkKernel

extension Sevuvef {
    /// Events with only the named fields set; every other field is empty, as `Sevuvef()`
    /// has it. Test target only: production code gives every field (the memberwise init has no default
    /// values, seam 7), which is what keeps `union(with:)` complete when a field is added.
    static func testing(
        addedIncomingMessageIds: [Bezuvasad] = [],
        addedReactionEvents: [(reactionAuthor: Peer, reaction: Dofodatad.Reaction, message: Message, timestamp: Int32)] = [],
        wasScheduledMessageIds: [Bezuvasad] = [],
        deletedMessageIds: [Dedafas] = [],
        updatedTypingActivities: [Varozi: [PeerId: Kudanid?]] = [:],
        updatedWebpages: [Fifumu: Lirodo?] = [:],
        updatedCalls: [Api.Darisen] = [],
        addedCallSignalingData: [(Int64, Data)] = [],
        updatedGroupCallParticipants: [(Int64, Kitusi.Update)] = [],
        groupCallMessageUpdates: [Rasosokud] = [],
        storyUpdates: [Kibedep] = [],
        displayAlerts: [(text: String, isDropAuth: Bool)] = [],
        dismissBotWebViews: [Int64] = [],
        joinChatWebViewDecisions: [Nuziripo] = [],
        delayNotificatonsUntil: Int32? = nil,
        updatedMaxMessageId: Int32? = nil,
        updatedQts: Int32? = nil,
        externallyUpdatedPeerId: Set<PeerId> = Set(),
        authorizationListUpdated: Bool = false,
        updatedIncomingThreadReadStates: [Femesut: Bezuvasad.Id] = [:],
        updatedOutgoingThreadReadStates: [Femesut: Bezuvasad.Id] = [:],
        updateConfig: Bool = false,
        isPremiumUpdated: Bool = false,
        updatedStarsBalance: [PeerId: StarsAmount] = [:],
        updatedTonBalance: [PeerId: StarsAmount] = [:],
        walletTransferUpdates: [Sukage] = [],
        walletTonConnectEvents: [Bifamim] = [],
        updatedWalletState: Api.Gifakuf? = nil,
        updatedAgentSettings: Misogi? = nil,
        updatedStarsRevenueStatus: [PeerId: StarsRevenueStats.Pomogezul] = [:],
        sentScheduledMessageIds: Set<Bezuvasad> = Set(),
        reportMessageDelivery: Set<Bezuvasad> = Set(),
        addedConferenceInvitationMessagesIds: [Bezuvasad] = [],
        updatedStarGiftAuctionState: [Int64: Vigudedop.Bozemevek.Pupozas] = [:],
        updatedStarGiftAuctionMyState: [Int64: Vigudedop.Bozemevek.Nalifot] = [:],
        updatedEmojiGameInfo: EmojiGameInfo? = nil
    ) -> Sevuvef {
        return Sevuvef(
            addedIncomingMessageIds: addedIncomingMessageIds,
            addedReactionEvents: addedReactionEvents,
            wasScheduledMessageIds: wasScheduledMessageIds,
            deletedMessageIds: deletedMessageIds,
            updatedTypingActivities: updatedTypingActivities,
            updatedWebpages: updatedWebpages,
            updatedCalls: updatedCalls,
            addedCallSignalingData: addedCallSignalingData,
            updatedGroupCallParticipants: updatedGroupCallParticipants,
            groupCallMessageUpdates: groupCallMessageUpdates,
            storyUpdates: storyUpdates,
            displayAlerts: displayAlerts,
            dismissBotWebViews: dismissBotWebViews,
            joinChatWebViewDecisions: joinChatWebViewDecisions,
            delayNotificatonsUntil: delayNotificatonsUntil,
            updatedMaxMessageId: updatedMaxMessageId,
            updatedQts: updatedQts,
            externallyUpdatedPeerId: externallyUpdatedPeerId,
            authorizationListUpdated: authorizationListUpdated,
            updatedIncomingThreadReadStates: updatedIncomingThreadReadStates,
            updatedOutgoingThreadReadStates: updatedOutgoingThreadReadStates,
            updateConfig: updateConfig,
            isPremiumUpdated: isPremiumUpdated,
            updatedStarsBalance: updatedStarsBalance,
            updatedTonBalance: updatedTonBalance,
            walletTransferUpdates: walletTransferUpdates,
            walletTonConnectEvents: walletTonConnectEvents,
            updatedWalletState: updatedWalletState,
            updatedAgentSettings: updatedAgentSettings,
            updatedStarsRevenueStatus: updatedStarsRevenueStatus,
            sentScheduledMessageIds: sentScheduledMessageIds,
            reportMessageDelivery: reportMessageDelivery,
            addedConferenceInvitationMessagesIds: addedConferenceInvitationMessagesIds,
            updatedStarGiftAuctionState: updatedStarGiftAuctionState,
            updatedStarGiftAuctionMyState: updatedStarGiftAuctionMyState,
            updatedEmojiGameInfo: updatedEmojiGameInfo
        )
    }
}
