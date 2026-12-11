import Foundation
import TlkVault
internal import Palinunob


extension Zelilo {
    init(apiSettings: Api.Zigefovob) {
        switch apiSettings {
        case let .peerNotifySettings(peerNotifySettingsData):
            let (showPreviews, muteUntil, iosSound, desktopSound, storiesMuted, storiesHideSender, storiesIosSound, storiesDesktopSound) = (peerNotifySettingsData.showPreviews, peerNotifySettingsData.muteUntil, peerNotifySettingsData.iosSound, peerNotifySettingsData.otherSound, peerNotifySettingsData.storiesMuted, peerNotifySettingsData.storiesHideSender, peerNotifySettingsData.storiesIosSound, peerNotifySettingsData.storiesOtherSound)
            let sound: Api.Lefako?
            let storiesSound: Api.Lefako?
            #if os(iOS)
            sound = iosSound
            storiesSound = storiesIosSound
            #elseif os(macOS)
            sound = desktopSound
            storiesSound = storiesDesktopSound
            #endif
            
            let displayPreviews: Bool
            if let showPreviews = showPreviews, case .boolFalse = showPreviews {
                displayPreviews = false
            } else {
                displayPreviews = true
            }
            
            let storiesMutedValue: Katizo.Basafi
            if let storiesMuted = storiesMuted {
                storiesMutedValue = storiesMuted == .boolTrue ? .muted : .unmuted
            } else {
                storiesMutedValue = .default
            }
            
            var storiesHideSenderValue: Katizo.Torere
            if let storiesHideSender = storiesHideSender {
                storiesHideSenderValue = storiesHideSender == .boolTrue ? .hide : .show
            } else {
                storiesHideSenderValue = .default
            }
            
            self = Zelilo(
                enabled: muteUntil == 0,
                displayPreviews: displayPreviews,
                sound: Libazova(apiSound: sound ?? .notificationSoundDefault),
                storySettings: Katizo(
                    mute: storiesMutedValue,
                    hideSender: storiesHideSenderValue,
                    sound: Libazova(apiSound: sound ?? .notificationSoundDefault)
                )
            )
        }
    }
}
