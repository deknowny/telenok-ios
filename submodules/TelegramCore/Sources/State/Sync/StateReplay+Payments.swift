import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Stars and TON balances, the wallet, stars revenue, the paid-reaction default privacy, gift auctions and the emoji
/// game.
extension Sorire {
    func applyUpdateStarsBalance(_ peerId: PeerId, _ currency: CurrencyAmount.Kezosis, _ balance: StarsAmount) {
        switch currency {
        case .ton:
            updatedTonBalance[peerId] = balance
        case .stars:
            updatedStarsBalance[peerId] = balance
        }
    }
    
    func applyUpdateWalletTransfer(_ update: Api.Segaviz) {
        walletTransferApiUpdates.append(update)
    }
    
    func applyUpdateWalletState(_ state: Api.Gifakuf) {
        updatedWalletState = state
    }

    func applyUpdateAgentSettings(_ settings: Misogi) {
        updatedAgentSettings = settings
    }
    
    func applyUpdateStarsRevenueStatus(_ peerId: PeerId, _ status: StarsRevenueStats.Pomogezul) {
        updatedStarsRevenueStatus[peerId] = status
    }
    
    func applyUpdateStarsReactionsDefaultPrivacy(_ value: Ninurabok) {
        updatedStarsReactionsDefaultPrivacy = value
    }
    
    func applyUpdateStarGiftAuctionState(_ giftId: Int64, _ state: Vigudedop.Bozemevek.Pupozas) {
        updatedStarGiftAuctionState[giftId] = state
    }
    
    func applyUpdateStarGiftAuctionMyState(_ giftId: Int64, _ state: Vigudedop.Bozemevek.Nalifot) {
        updatedStarGiftAuctionMyState[giftId] = state
    }
    
    func applyUpdateEmojiGameInfo(_ info: EmojiGameInfo) {
        updatedEmojiGameInfo = info
    }
}
