import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Stars, the wallet, paid reactions and paid messages, gift auctions and the emoji game.
extension Guzila {
    mutating func applyStarsBalance(_ updateStarsBalanceData: Api.Segaviz.Qoy7xqdsfdy) {
        let amount = CurrencyAmount(apiAmount: updateStarsBalanceData.balance)
        updatedState.updateStarsBalance(peerId: accountPeerId, currency: amount.currency, balance: amount.amount)
    }
    
    /// Only `updateSentWalletTransaction` and `updateWalletGaslessInfo` come here (`apply` has one case for
    /// both). The update is kept as it is (`.UpdateWalletTransfer`), and the replay (`buildResult`) turns
    /// those two constructors into `Sukage`s; it drops an `updateSentWalletTransaction` with an
    /// empty `msgHash`, and any other constructor.
    mutating func applyWalletTransferUpdate(_ update: Api.Segaviz) {
        updatedState.addWalletTransferUpdate(update)
    }
    
    mutating func applyWalletTonConnectSession(_ data: Api.Segaviz.Qdl3qqscpbi) {
        updatedState.addWalletTonConnectEvent(.session(Muvironu(apiSession: data.session)))
    }
    
    mutating func applyWalletTonConnectPendingDisconnect(_ data: Api.Segaviz.Qsff2zamk2t) {
        updatedState.addWalletTonConnectEvent(.pendingDisconnect(sessionIds: data.sessionIds))
    }
    
    mutating func applyWalletState(_ updateWalletStateData: Api.Segaviz.Q5pt2sikr3b) {
        updatedState.updateWalletState(updateWalletStateData.state)
    }

#if TELEGRAM_AGENT_API
    mutating func applyAgentSettings(_ updateAgentSettingsData: Api.Segaviz.Qxkdwvxok4f) {
        updatedState.updateAgentSettings(Misogi(apiSettings: updateAgentSettingsData.settings))
    }
#endif
    
    mutating func applyStarsRevenueStatus(_ updateStarsRevenueStatusData: Api.Segaviz.Qm5krfxiq5r) {
        updatedState.updateStarsRevenueStatus(peerId: updateStarsRevenueStatusData.peer.peerId, status: StarsRevenueStats.Pomogezul(apiStarsRevenueStatus: updateStarsRevenueStatusData.status))
    }
    
    mutating func applyPaidReactionPrivacy(_ updatePaidReactionPrivacyData: Api.Segaviz.Qqw52l5tgje) {
        let mappedPrivacy: Ninurabok
        switch updatePaidReactionPrivacyData.private {
        case .paidReactionPrivacyDefault:
            mappedPrivacy = .default
        case .paidReactionPrivacyAnonymous:
            mappedPrivacy = .anonymous
        case let .paidReactionPrivacyPeer(paidReactionPrivacyPeerData):
            let peer = paidReactionPrivacyPeerData.peer
            let peerId: PeerId
            switch peer {
            case let .inputPeerChannel(inputPeerChannelData):
                let channelId = inputPeerChannelData.channelId
                peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
            case let .inputPeerChannelFromMessage(inputPeerChannelFromMessageData):
                let channelId = inputPeerChannelFromMessageData.channelId
                peerId = PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId))
            case let .inputPeerChat(inputPeerChatData):
                let chatId = inputPeerChatData.chatId
                peerId = PeerId(namespace: Namespaces.Peer.CloudGroup, id: PeerId.Id._internalFromInt64Value(chatId))
            case .inputPeerEmpty:
                peerId = accountPeerId
            case .inputPeerSelf:
                peerId = accountPeerId
            case let .inputPeerUser(inputPeerUserData):
                let userId = inputPeerUserData.userId
                peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
            case let .inputPeerUserFromMessage(inputPeerUserFromMessageData):
                let userId = inputPeerUserFromMessageData.userId
                peerId = PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(userId))
            }
            mappedPrivacy = .peer(peerId)
        }
        updatedState.updateStarsReactionsDefaultPrivacy(privacy: mappedPrivacy)
    }
    
    mutating func applyMonoForumNoPaidException(_ updateMonoForumNoPaidExceptionData: Api.Segaviz.Q34v5vrfpx7) {
        let (flags, channelId, savedPeerId) = (updateMonoForumNoPaidExceptionData.flags, updateMonoForumNoPaidExceptionData.channelId, updateMonoForumNoPaidExceptionData.savedPeerId)
        updatedState.updateMonoForumNoPaidException(peerId: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(channelId)), threadId: savedPeerId.peerId.toInt64(), isFree: (flags & (1 << 0)) != 0)
    }
    
    mutating func applyStarGiftAuctionState(_ updateStarGiftAuctionStateData: Api.Segaviz.Qreu47jwl4v) {
        let (giftId, state) = (updateStarGiftAuctionStateData.giftId, updateStarGiftAuctionStateData.state)
        if let state = Vigudedop.Bozemevek.Pupozas(apiAuctionState: state, peers: updatedState.peers) {
            updatedState.updateStarGiftAuctionState(giftId: giftId, state: state)
        }
    }
    
    mutating func applyStarGiftAuctionUserState(_ updateStarGiftAuctionUserStateData: Api.Segaviz.Qaetambvgvv) {
        let (giftId, userState) = (updateStarGiftAuctionUserStateData.giftId, updateStarGiftAuctionUserStateData.userState)
        updatedState.updateStarGiftAuctionMyState(giftId: giftId, state: Vigudedop.Bozemevek.Nalifot(apiAuctionUserState: userState))
    }
    
    mutating func applyEmojiGameInfo(_ updateEmojiGameInfoData: Api.Segaviz.Q7fjduhpjqf) {
        updatedState.updateEmojiGameInfo(info: EmojiGameInfo(apiEmojiGameInfo: updateEmojiGameInfoData.info))
    }
}
