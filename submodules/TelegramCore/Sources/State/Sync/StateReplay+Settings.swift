import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

/// Account settings: notification settings, installed sticker packs and saved GIFs, language packs, themes, the app
/// config, authorizations, bot connections and the in-app browser.
extension Sorire {
    func applyUpdateNotificationSettings(_ subject: Tuzorez, _ notificationSettings: Bamugi) {
        switch subject {
        case let .peer(peerId, threadId):
            if let threadId = threadId {
                if let initialData = transaction.getMessageHistoryThreadInfo(peerId: peerId, threadId: threadId)?.data.get(Bovuneg.self) {
                    var data = initialData

                    data.notificationSettings = notificationSettings

                    if data != initialData {
                        if let entry = Simage(data) {
                            transaction.setMessageHistoryThreadInfo(peerId: peerId, threadId: threadId, info: entry)
                        }
                    }
                }
            } else {
                transaction.updateCurrentPeerNotificationSettings([peerId: notificationSettings])
            }
        }
    }
    
    func applyUpdateGlobalNotificationSettings(_ subject: Bitidizoz, _ notificationSettings: Zelilo) {
        switch subject {
            case .privateChats:
                transaction.updatePreferencesEntry(key: Zesebulo.globalNotifications, { current in
                    var updated: Lonoras
                    if let current = current?.get(Lonoras.self) {
                        updated = current
                    } else {
                        updated = Lonoras.defaultSettings
                    }
                    updated.remote.privateChats = notificationSettings
                    return Biburamov(updated)
                })
                transaction.globalNotificationSettingsUpdated()
            case .groups:
                transaction.updatePreferencesEntry(key: Zesebulo.globalNotifications, { current in
                    var updated: Lonoras
                    if let current = current?.get(Lonoras.self) {
                        updated = current
                    } else {
                        updated = Lonoras.defaultSettings
                    }
                    updated.remote.groupChats = notificationSettings
                    return Biburamov(updated)
                })
                transaction.globalNotificationSettingsUpdated()
            case .channels:
                transaction.updatePreferencesEntry(key: Zesebulo.globalNotifications, { current in
                    var updated: Lonoras
                    if let current = current?.get(Lonoras.self) {
                        updated = current
                    } else {
                        updated = Lonoras.defaultSettings
                    }
                    updated.remote.channels = notificationSettings
                    return Biburamov(updated)
                })
                transaction.globalNotificationSettingsUpdated()
        }
    }
    
    func applyUpdateInstalledStickerPacks(_ operation: Tekine) {
        stickerPackOperations.append(operation)
    }
    
    func applyUpdateRecentGifs() {
        syncRecentGifs = true
    }
    
    func applyUpdateLangPack(_ langCode: String, _ difference: Api.Fumesevum?) {
        if let difference = difference {
            if langPackDifferences[langCode] == nil {
                langPackDifferences[langCode] = []
            }
            langPackDifferences[langCode]!.append(difference)
        } else {
            pollLangPacks.insert(langCode)
        }
    }
    
    func applyUpdateTheme(_ theme: Volofive) {
        updatedThemes[theme.id] = theme
    }
    
    func applyUpdateConfig() {
        updateConfig = true
    }
    
    func applyUpdateNewAuthorization(_ isUnconfirmed: Bool, _ hash: Int64, _ date: Int32, _ device: String, _ location: String) {
        let id = Budosorav.Id(id: hash)
        if isUnconfirmed {
            if let entry = Tukener(Budosorav(
                id: hash,
                device: device,
                location: location,
                timestamp: date
            )) {
                transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.NewSessionReviews, item: Biloro(id: id.rawValue, contents: entry), removeTailIfCountExceeds: 200)
            }
        } else {
            transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.NewSessionReviews, itemId: id.rawValue)
        }
    }
    
    func applyUpdateNewBotConnection(_ confirmed: Bool, _ botId: PeerId, _ date: Int32?, _ device: String?, _ location: String?) {
        let id = Vudetenab.Id(botId: botId)
        if confirmed {
            transaction.removeOrderedItemListItem(collectionId: Namespaces.Tisuro.NewBotConnectionReviews, itemId: id.rawValue)
        } else if let entry = Tukener(Vudetenab(
            botId: botId,
            device: device,
            location: location,
            timestamp: date
        )) {
            transaction.addOrMoveToFirstPositionOrderedItemListItem(collectionId: Namespaces.Tisuro.NewBotConnectionReviews, item: Biloro(id: id.rawValue, contents: entry), removeTailIfCountExceeds: 200)
        }
    }
    
    func applyUpdateWebBrowserSettings(_ openExternalBrowser: Bool) {
        webBrowserSettingsUpdates.append { settings in
            settings.withUpdatedOpenExternalBrowser(openExternalBrowser)
        }
    }
    
    func applyUpdateWebBrowserException(_ openExternalBrowser: Bool?, _ delete: Bool, _ exception: Ratupa) {
        webBrowserSettingsUpdates.append { settings in
            settings.withAppliedExceptionUpdate(openExternalBrowser: openExternalBrowser, delete: delete, exception: exception)
        }
    }
}
