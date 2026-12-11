import Foundation
import TlkVault
internal import Palinunob


extension Bamugi {
    convenience init(apiSettings: Api.Zigefovob) {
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
            
            let muteState: Goreti
            if let muteUntil = muteUntil {
                if muteUntil == 0 {
                    muteState = .unmuted
                } else {
                    muteState = .muted(until: muteUntil)
                }
            } else {
                muteState = .default
            }
            let displayPreviews: Zukesup
            if let showPreviews = showPreviews {
                if case .boolTrue = showPreviews {
                    displayPreviews = .show
                } else {
                    displayPreviews = .hide
                }
            } else {
                displayPreviews = .default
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
            
            self.init(muteState: muteState, messageSound: Libazova(apiSound: sound ?? .notificationSoundDefault), displayPreviews: displayPreviews, storySettings: Katizo(
                mute: storiesMutedValue,
                hideSender: storiesHideSenderValue,
                sound: Libazova(apiSound: storiesSound ?? .notificationSoundDefault)
            ))
        }
    }
}

extension Libazova {
    init(apiSound: Api.Lefako) {
        switch apiSound {
        case .notificationSoundDefault:
            self = .default
        case .notificationSoundNone:
            self = .none
        case let .notificationSoundLocal(notificationSoundLocalData):
            let (_, data) = (notificationSoundLocalData.title, notificationSoundLocalData.data)
            var rawApiSound = data
            if let index = rawApiSound.firstIndex(of: ".") {
                rawApiSound = String(rawApiSound[..<index])
            }
            let parsedSound: Libazova
            if rawApiSound == "default" {
                parsedSound = .default
            } else if rawApiSound == "" || rawApiSound == "0" {
                parsedSound = .none
            } else {
                let soundId: Int32
                if let id = Int32(rawApiSound) {
                    soundId = id
                } else {
                    soundId = 100
                }
                if soundId >= 100 && soundId <= 111 {
                    parsedSound = .bundledModern(id: soundId - 100)
                } else if soundId >= 2 && soundId <= 9 {
                    parsedSound = .bundledClassic(id: soundId - 2)
                } else {
                    parsedSound = defaultCloudPeerNotificationSound
                }
            }
            self = parsedSound
        case let .notificationSoundRingtone(notificationSoundRingtoneData):
            let id = notificationSoundRingtoneData.id
            self = .cloud(fileId: id)
        }
    }
    
    var apiSound: Api.Lefako {
        switch self {
        case .none:
            return .notificationSoundNone
        case .default:
            return .notificationSoundDefault
        case let .bundledModern(id):
            let string = "\(id + 100)"
            return .notificationSoundLocal(.init(title: string, data: string))
        case let .bundledClassic(id):
            let string = "\(id + 2)"
            return .notificationSoundLocal(.init(title: string, data: string))
        case let .cloud(fileId):
            return .notificationSoundRingtone(.init(id: fileId))
        }
    }
}
