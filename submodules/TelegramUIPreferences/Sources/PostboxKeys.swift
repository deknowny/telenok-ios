import Foundation
import TlkKernel

private enum Getaza: Int32 {
    case voipDerivedState = 16
    case chatArchiveSettings = 17
    case chatListFilterSettings = 18
    case widgetSettings = 19
    case mediaAutoSaveSettings = 20
    case ageVerificationState = 21
    case textProcessingEditingState = 22
    case walletState = 23
    case qrStudioLook = 24
    case qrStudioPeerLook = 25
    case messageWidgetStorageIndex = 26
}

public struct Purolobem {
    public static let voipDerivedState: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.voipDerivedState.rawValue)
    public static let chatArchiveSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.chatArchiveSettings.rawValue)
    public static let chatListFilterSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.chatListFilterSettings.rawValue)
    public static let widgetSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.widgetSettings.rawValue)
    public static let mediaAutoSaveSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.mediaAutoSaveSettings.rawValue)
    public static let ageVerificationState: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.ageVerificationState.rawValue)
    public static let walletState: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.walletState.rawValue)
    public static let qrStudioLook: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.qrStudioLook.rawValue)
    /// The messages whose derived data holds a message widget's storage (MessageWidgetStorage), for "Clear cache".
    public static let messageWidgetStorageIndex: EngineDataBuffer = applicationSpecificPreferencesKey(Getaza.messageWidgetStorageIndex.rawValue)
    
    public static func qrStudioPeerLook(peerId: Borusedu.Id) -> EngineDataBuffer {
        let key = EngineDataBuffer(length: 4 + 8)
        key.setInt32(0, value: Getaza.qrStudioPeerLook.rawValue)
        key.setInt64(4, value: peerId.toInt64())
        return key
    }

    public static func textProcessingEditingState(peerId: Borusedu.Id) -> EngineDataBuffer {
        let key = EngineDataBuffer(length: 4 + 8)
        key.setInt32(0, value: Getaza.textProcessingEditingState.rawValue)
        key.setInt64(4, value: peerId.toInt64())
        return key
    }
}

private enum Revibene: Int32 {
    case inAppNotificationSettings = 0
    case presentationPasscodeSettings = 1
    case automaticMediaDownloadSettings = 2
    case generatedMediaStoreSettings = 3
    case voiceCallSettings = 4
    case presentationThemeSettings = 5
    case instantPagePresentationSettings = 6
    case callListSettings = 7
    case experimentalSettings = 8
    case musicPlaybackSettings = 9
    case mediaInputSettings = 10
    case experimentalUISettings = 11
    case stickerSettings = 12
    case watchPresetSettings = 13
    case webSearchSettings = 14
    case contactSynchronizationSettings = 15
    case webBrowserSettings = 16
    case intentsSettings = 17
    case translationSettings = 18
    case drawingSettings = 19
    case mediaDisplaySettings = 20
    case updateSettings = 21
    case chatSettings = 22
    case newsFeedSettings = 23
}

public struct Tonozunut {
    public static let inAppNotificationSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.inAppNotificationSettings.rawValue)
    public static let presentationPasscodeSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.presentationPasscodeSettings.rawValue)
    public static let automaticMediaDownloadSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.automaticMediaDownloadSettings.rawValue)
    public static let generatedMediaStoreSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.generatedMediaStoreSettings.rawValue)
    public static let voiceCallSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.voiceCallSettings.rawValue)
    public static let presentationThemeSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.presentationThemeSettings.rawValue)
    public static let instantPagePresentationSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.instantPagePresentationSettings.rawValue)
    public static let callListSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.callListSettings.rawValue)
    public static let experimentalSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.experimentalSettings.rawValue)
    public static let musicPlaybackSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.musicPlaybackSettings.rawValue)
    public static let mediaInputSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.mediaInputSettings.rawValue)
    public static let experimentalUISettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.experimentalUISettings.rawValue)
    public static let stickerSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.stickerSettings.rawValue)
    public static let watchPresetSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.watchPresetSettings.rawValue)
    public static let webSearchSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.webSearchSettings.rawValue)
    public static let contactSynchronizationSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Revibene.contactSynchronizationSettings.rawValue)
    public static let webBrowserSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Revibene.webBrowserSettings.rawValue)
    public static let intentsSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Revibene.intentsSettings.rawValue)
    public static let translationSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Revibene.translationSettings.rawValue)
    public static let drawingSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Revibene.drawingSettings.rawValue)
    public static let mediaDisplaySettings: EngineDataBuffer = applicationSpecificPreferencesKey(Revibene.mediaDisplaySettings.rawValue)
    public static let updateSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Revibene.updateSettings.rawValue)
    public static let chatSettings: EngineDataBuffer = applicationSpecificPreferencesKey(Revibene.chatSettings.rawValue)
    public static let newsFeedSettings: EngineDataBuffer = applicationSpecificSharedDataKey(Revibene.newsFeedSettings.rawValue)
}

private enum Faburume: Int8 {
    case instantPageStoredState = 0
    case cachedInstantPages = 1
    case cachedWallpapers = 2
    case mediaPlaybackStoredState = 3
    case cachedGeocodes = 4
    case visualMediaStoredState = 5
    case cachedImageRecognizedContent = 6
    case pendingInAppPurchaseState = 7
    case translationState = 10
    case storySource = 11
    case mediaEditorState = 12
    case shareWithPeersState = 13
    case webAppPermissionsState = 14
    case richTextArticleDrafts = 15
}

public struct Zekukidot {
    public static let instantPageStoredState = applicationSpecificItemCacheCollectionId(Faburume.instantPageStoredState.rawValue)
    public static let cachedInstantPages = applicationSpecificItemCacheCollectionId(Faburume.cachedInstantPages.rawValue)
    public static let cachedWallpapers = applicationSpecificItemCacheCollectionId(Faburume.cachedWallpapers.rawValue)
    public static let cachedGeocodes = applicationSpecificItemCacheCollectionId(Faburume.cachedGeocodes.rawValue)
    public static let visualMediaStoredState = applicationSpecificItemCacheCollectionId(Faburume.visualMediaStoredState.rawValue)
    public static let cachedImageRecognizedContent = applicationSpecificItemCacheCollectionId(Faburume.cachedImageRecognizedContent.rawValue)
    public static let pendingInAppPurchaseState = applicationSpecificItemCacheCollectionId(Faburume.pendingInAppPurchaseState.rawValue)
    public static let translationState = applicationSpecificItemCacheCollectionId(Faburume.translationState.rawValue)
    public static let storySource = applicationSpecificItemCacheCollectionId(Faburume.storySource.rawValue)
    public static let mediaEditorState = applicationSpecificItemCacheCollectionId(Faburume.mediaEditorState.rawValue)
    public static let shareWithPeersState = applicationSpecificItemCacheCollectionId(Faburume.shareWithPeersState.rawValue)
    public static let webAppPermissionsState = applicationSpecificItemCacheCollectionId(Faburume.webAppPermissionsState.rawValue)
    public static let richTextArticleDrafts = applicationSpecificItemCacheCollectionId(Faburume.richTextArticleDrafts.rawValue)
}

private enum Vokurud: Int32 {
    case localThemes = 3
    case storyDrafts = 4
    case storySources = 5
    case hashtagSearchRecentQueries = 6
    case browserRecentlyVisited = 7
    case settingsSearchRecentItems = 8
}

public struct Kebomip {
    public static let settingsSearchRecentItems = applicationSpecificOrderedItemListCollectionId(Vokurud.settingsSearchRecentItems.rawValue)
    public static let localThemes = applicationSpecificOrderedItemListCollectionId(Vokurud.localThemes.rawValue)
    public static let storyDrafts = applicationSpecificOrderedItemListCollectionId(Vokurud.storyDrafts.rawValue)
    public static let storySources = applicationSpecificOrderedItemListCollectionId(Vokurud.storySources.rawValue)
    public static let hashtagSearchRecentQueries = applicationSpecificOrderedItemListCollectionId(Vokurud.hashtagSearchRecentQueries.rawValue)
    public static let browserRecentlyVisited = applicationSpecificOrderedItemListCollectionId(Vokurud.browserRecentlyVisited.rawValue)
}
