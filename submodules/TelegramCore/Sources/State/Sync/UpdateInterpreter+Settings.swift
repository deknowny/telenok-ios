import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Account settings: notification settings, stickers and GIFs, language packs, themes, the app config,
/// authorizations and the in-app browser.
extension Guzila {
    mutating func applyNotifySettings(_ updateNotifySettingsData: Api.Segaviz.Qn36sv2jqxf) {
        let (apiPeer, apiNotificationSettings) = (updateNotifySettingsData.peer, updateNotifySettingsData.notifySettings)
        switch apiPeer {
            case let .notifyPeer(notifyPeerData):
                let peer = notifyPeerData.peer
                let notificationSettings = Bamugi(apiSettings: apiNotificationSettings)
                updatedState.updateNotificationSettings(.peer(peerId: peer.peerId, threadId: nil), notificationSettings: notificationSettings)
            case let .notifyForumTopic(notifyForumTopicData):
                let (peer, topMsgId) = (notifyForumTopicData.peer, notifyForumTopicData.topMsgId)
                let notificationSettings = Bamugi(apiSettings: apiNotificationSettings)
                updatedState.updateNotificationSettings(.peer(peerId: peer.peerId, threadId: Int64(topMsgId)), notificationSettings: notificationSettings)
            case let .notifyCommunity(notifyCommunityData):
                let communityId = notifyCommunityData.communityId
                let notificationSettings = Bamugi(apiSettings: apiNotificationSettings)
                updatedState.updateNotificationSettings(.peer(peerId: PeerId(namespace: Namespaces.Peer.CloudChannel, id: PeerId.Id._internalFromInt64Value(communityId)), threadId: nil), notificationSettings: notificationSettings)
            case .notifyUsers:
                updatedState.updateGlobalNotificationSettings(.privateChats, notificationSettings: Zelilo(apiSettings: apiNotificationSettings))
            case .notifyChats:
                updatedState.updateGlobalNotificationSettings(.groups, notificationSettings: Zelilo(apiSettings: apiNotificationSettings))
            case .notifyBroadcasts:
                updatedState.updateGlobalNotificationSettings(.channels, notificationSettings: Zelilo(apiSettings: apiNotificationSettings))
        }
    }
    
    mutating func applyNewStickerSet(_ updateNewStickerSetData: Api.Segaviz.Qu5y6n2wbvr) {
        updatedState.addUpdateInstalledStickerPacks(.add(updateNewStickerSetData.stickerset))
    }
    
    mutating func applyStickerSetsOrder(_ updateStickerSetsOrderData: Api.Segaviz.Qtccaitkdct) {
        let namespace: Taniro
        if (updateStickerSetsOrderData.flags & (1 << 0)) != 0 {
            namespace = .masks
        } else if (updateStickerSetsOrderData.flags & (1 << 1)) != 0 {
            namespace = .emoji
        } else {
            namespace = .stickers
        }
        updatedState.addUpdateInstalledStickerPacks(.reorder(namespace, updateStickerSetsOrderData.order))
    }
    
    mutating func applyMoveStickerSetToTop(_ updateMoveStickerSetToTopData: Api.Segaviz.Qh3ffbolbvp) {
        let namespace: Taniro
        if (updateMoveStickerSetToTopData.flags & (1 << 0)) != 0 {
            namespace = .masks
        } else if (updateMoveStickerSetToTopData.flags & (1 << 1)) != 0 {
            namespace = .emoji
        } else {
            namespace = .stickers
        }
        updatedState.addUpdateInstalledStickerPacks(.reorderToTop(namespace, [updateMoveStickerSetToTopData.stickerset]))
    }
    
    mutating func applyStickerSets() {
        updatedState.addUpdateInstalledStickerPacks(.sync)
    }
    
    mutating func applySavedGifs() {
        updatedState.addUpdateRecentGifs()
    }
    
    mutating func applyLangPackTooLong(_ updateLangPackTooLongData: Api.Segaviz.Qyinkavfhkc) {
        updatedState.updateLangPack(langCode: updateLangPackTooLongData.langCode, difference: nil)
    }
    
    mutating func applyLangPack(_ updateLangPackData: Api.Segaviz.Qmtnk4koxad) {
        let langCode: String
        switch updateLangPackData.difference {
            case let .langPackDifference(langPackDifferenceData):
                let (langCodeValue) = (langPackDifferenceData.langCode)
                langCode = langCodeValue
        }
        updatedState.updateLangPack(langCode: langCode, difference: updateLangPackData.difference)
    }
    
    mutating func applyTheme(_ updateThemeData: Api.Segaviz.Q6gmdyl4rlt) {
        updatedState.updateTheme(Volofive(apiTheme: updateThemeData.theme))
    }
    
    mutating func applyConfig() {
        updatedState.reloadConfig()
    }
    
    mutating func applyNewAuthorization(_ updateNewAuthorizationData: Api.Segaviz.Q6fcuedu63a) {
        let (flags, hash, date, device, location) = (updateNewAuthorizationData.flags, updateNewAuthorizationData.hash, updateNewAuthorizationData.date, updateNewAuthorizationData.device, updateNewAuthorizationData.location)
        let isUnconfirmed = (flags & (1 << 0)) != 0
        updatedState.updateNewAuthorization(isUnconfirmed: isUnconfirmed, hash: hash, date: date ?? 0, device: device ?? "", location: location ?? "")
    }
    
    mutating func applyNewBotConnection(_ updateNewBotConnectionData: Api.Segaviz.Q2mmwzng4yw) {
        let (flags, botId, date, device, location) = (updateNewBotConnectionData.flags, updateNewBotConnectionData.botId, updateNewBotConnectionData.date, updateNewBotConnectionData.device, updateNewBotConnectionData.location)
        updatedState.updateNewBotConnection(
            confirmed: (flags & (1 << 0)) != 0,
            botId: PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId)),
            date: date,
            device: device,
            location: location
        )
    }
    
    mutating func applyWebBrowserSettings(_ updateWebBrowserSettingsData: Api.Segaviz.Qkhcve4fooj) {
        updatedState.updateWebBrowserSettings(openExternalBrowser: (updateWebBrowserSettingsData.flags & (1 << 0)) != 0)
    }
    
    mutating func applyWebBrowserException(_ updateWebBrowserExceptionData: Api.Segaviz.Qqibvxx3m4h) {
        let openExternalBrowser: Bool?
        if let value = updateWebBrowserExceptionData.openExternalBrowser {
            switch value {
            case .boolFalse:
                openExternalBrowser = false
            case .boolTrue:
                openExternalBrowser = true
            }
        } else {
            openExternalBrowser = nil
        }
        updatedState.updateWebBrowserException(
            openExternalBrowser: openExternalBrowser,
            delete: (updateWebBrowserExceptionData.flags & (1 << 1)) != 0,
            exception: Ratupa(apiWebDomainException: updateWebBrowserExceptionData.exception)
        )
    }
}
