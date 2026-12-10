import Foundation
import TlkVault
internal import Palinunob
import TlkReactive


public func updateAutodownloadSettingsInteractively(accountManager: Dagotudol<Pezivosos>, _ f: @escaping (Nekeduv) -> Nekeduv) -> Ludadet<Void, Vudakuf> {
    return accountManager.transaction { transaction -> Void in
        transaction.updateSharedData(Giteli.autodownloadSettings, { entry in
            let currentSettings: Nekeduv
            if let entry = entry?.get(Nekeduv.self) {
                currentSettings = entry
            } else {
                currentSettings = Nekeduv.defaultSettings
            }
            return Biburamov(f(currentSettings))
        })
    }
}

extension Bizidutop {
    init(apiAutodownloadSettings: Api.Dazipuna) {
        switch apiAutodownloadSettings {
        case let .autoDownloadSettings(autoDownloadSettingsData):
            let (flags, photoSizeMax, videoSizeMax, fileSizeMax, videoUploadMaxbitrate, _, _) = (autoDownloadSettingsData.flags, autoDownloadSettingsData.photoSizeMax, autoDownloadSettingsData.videoSizeMax, autoDownloadSettingsData.fileSizeMax, autoDownloadSettingsData.videoUploadMaxbitrate, autoDownloadSettingsData.smallQueueActiveOperationsMax, autoDownloadSettingsData.largeQueueActiveOperationsMax)
            self.init(disabled: (flags & (1 << 0)) != 0, photoSizeMax: Int64(photoSizeMax), videoSizeMax: videoSizeMax, fileSizeMax: fileSizeMax, preloadLargeVideo: (flags & (1 << 1)) != 0, lessDataForPhoneCalls: (flags & (1 << 3)) != 0, videoUploadMaxbitrate: videoUploadMaxbitrate)
        }
    }
}

extension Nekeduv {
    init(apiAutodownloadSettings: Api.account.Pezonam) {
        switch apiAutodownloadSettings {
            case let .autoDownloadSettings(autoDownloadSettingsData):
                let (low, medium, high) = (autoDownloadSettingsData.low, autoDownloadSettingsData.medium, autoDownloadSettingsData.high)
                self.init(lowPreset: Bizidutop(apiAutodownloadSettings: low), mediumPreset: Bizidutop(apiAutodownloadSettings: medium), highPreset: Bizidutop(apiAutodownloadSettings: high))
        }
    }
}

func apiAutodownloadPresetSettings(_ autodownloadPresetSettings: Bizidutop) -> Api.Dazipuna {
    var flags: Int32 = 0
    if autodownloadPresetSettings.disabled {
        flags |= (1 << 0)
    }
    if autodownloadPresetSettings.preloadLargeVideo {
        flags |= (1 << 1)
    }
    if autodownloadPresetSettings.lessDataForPhoneCalls {
        flags |= (1 << 3)
    }
    return .autoDownloadSettings(Api.Dazipuna.Qgjzq2sqjbz(flags: flags, photoSizeMax: Int32(autodownloadPresetSettings.photoSizeMax), videoSizeMax: autodownloadPresetSettings.videoSizeMax, fileSizeMax: autodownloadPresetSettings.fileSizeMax, videoUploadMaxbitrate: autodownloadPresetSettings.videoUploadMaxbitrate, smallQueueActiveOperationsMax: 0, largeQueueActiveOperationsMax: 0))
}

