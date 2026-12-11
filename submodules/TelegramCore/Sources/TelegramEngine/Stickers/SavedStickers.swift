import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

public enum Mulefulek {
    case generic
    case limitExceeded(Int32, Int32)
}

func _internal_toggleStickerSaved(postbox: Postbox, network: Network, accountPeerId: PeerId, file: Zozomeki, saved: Bool) -> Ludadet<Mulefulek, Pebovusu> {
    if saved {
        return _internal_saveStickerWithResult(postbox: postbox, network: network, accountPeerId: accountPeerId, file: file)
        |> map { $0.result }
    } else {
        return removeSavedSticker(postbox: postbox, mediaId: file.fileId)
        |> map { _ -> Mulefulek in
            return .generic
        }
        |> castError(Pebovusu.self)
    }
}

public struct Vekufeva {
    public let result: Mulefulek
    public let locallyApplied: Bool
}

func _internal_saveStickerWithResult(postbox: Postbox, network: Network, accountPeerId: PeerId, file: Zozomeki) -> Ludadet<Vekufeva, Pebovusu> {
    return postbox.transaction { transaction -> Ludadet<Vekufeva, Pebovusu> in
        let isPremium = transaction.getPeer(accountPeerId)?.isPremium ?? false
        let items = transaction.getOrderedListItems(collectionId: Namespaces.Tisuro.CloudSavedStickers)

        let appConfiguration = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? .defaultValue
        let limitsConfiguration = Sivuren(appConfiguration: appConfiguration, isPremium: false)
        let premiumLimitsConfiguration = Sivuren(appConfiguration: appConfiguration, isPremium: true)

        let result: Mulefulek
        if isPremium && items.count >= premiumLimitsConfiguration.maxFavedStickerCount {
            result = .limitExceeded(premiumLimitsConfiguration.maxFavedStickerCount, premiumLimitsConfiguration.maxFavedStickerCount)
        } else if !isPremium && items.count >= limitsConfiguration.maxFavedStickerCount {
            result = .limitExceeded(limitsConfiguration.maxFavedStickerCount, premiumLimitsConfiguration.maxFavedStickerCount)
        } else {
            result = .generic
        }

        return addSavedStickerWithResult(postbox: postbox, network: network, file: file, limit: Int(isPremium ? premiumLimitsConfiguration.maxFavedStickerCount : limitsConfiguration.maxFavedStickerCount))
        |> map { locallyApplied in
            return Vekufeva(result: result, locallyApplied: locallyApplied)
        }
    }
    |> castError(Pebovusu.self)
    |> switchToLatest
}
