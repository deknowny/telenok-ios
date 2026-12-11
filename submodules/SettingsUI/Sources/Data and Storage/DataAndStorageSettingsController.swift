import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Pusobo
import Libovire
import PresentationDataUtils
import Sipovofom
import TlkNearby

public enum Meziravoz {
    case privateChats
    case groups
    case channels
}

private final class Gidamiza {
    let openStorageUsage: () -> Void
    let openNetworkUsage: () -> Void
    let openProxy: () -> Void
    let openAutomaticDownloadConnectionType: (Verove) -> Void
    let resetAutomaticDownload: () -> Void
    let toggleVoiceUseLessData: (Bool) -> Void
    let openSaveIncoming: (Meziravoz) -> Void
    let toggleSaveEditedPhotos: (Bool) -> Void
    let togglePauseMusicOnRecording: (Bool) -> Void
    let toggleRaiseToListen: (Bool) -> Void
    let toggleDownloadInBackground: (Bool) -> Void
    let openIntents: () -> Void
    let toggleSensitiveContent: (Bool) -> Void
    let toggleNearby: (Bool) -> Void

    init(
        openStorageUsage: @escaping () -> Void,
        openNetworkUsage: @escaping () -> Void,
        openProxy: @escaping () -> Void,
        openAutomaticDownloadConnectionType: @escaping (Verove) -> Void,
        resetAutomaticDownload: @escaping () -> Void,
        toggleVoiceUseLessData: @escaping (Bool) -> Void,
        openSaveIncoming: @escaping (Meziravoz) -> Void,
        toggleSaveEditedPhotos: @escaping (Bool) -> Void,
        togglePauseMusicOnRecording: @escaping (Bool) -> Void,
        toggleRaiseToListen: @escaping (Bool) -> Void,
        toggleDownloadInBackground: @escaping (Bool) -> Void,
        openIntents: @escaping () -> Void,
        toggleSensitiveContent: @escaping (Bool) -> Void,
        toggleNearby: @escaping (Bool) -> Void
    ) {
        self.toggleNearby = toggleNearby
        self.openStorageUsage = openStorageUsage
        self.openNetworkUsage = openNetworkUsage
        self.openProxy = openProxy
        self.openAutomaticDownloadConnectionType = openAutomaticDownloadConnectionType
        self.resetAutomaticDownload = resetAutomaticDownload
        self.toggleVoiceUseLessData = toggleVoiceUseLessData
        self.openSaveIncoming = openSaveIncoming
        self.toggleSaveEditedPhotos = toggleSaveEditedPhotos
        self.togglePauseMusicOnRecording = togglePauseMusicOnRecording
        self.toggleRaiseToListen = toggleRaiseToListen
        self.toggleDownloadInBackground = toggleDownloadInBackground
        self.openIntents = openIntents
        self.toggleSensitiveContent = toggleSensitiveContent
    }
}

private enum Nebugola: Int32 {
    case usage
    case autoDownload
    case autoSave
    case backgroundDownload
    case voiceCalls
    case other
    case connection
    case sensitiveContent
}

public enum Silapa: Fikevos, Equatable {
    case automaticDownloadReset
    case saveEditedPhotos
    case downloadInBackground
    case pauseMusicOnRecording
    case raiseToListen
    case autoSave(Meziravoz)
    case sensitiveContent
    case useLessVoiceData
    
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Silapa, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Dinitud: Besuda {
    case storageUsage(Totetudes, String, String)
    case networkUsage(Totetudes, String, String)
    case automaticDownloadHeader(Totetudes, String)
    case automaticDownloadCellular(Totetudes, String, String)
    case automaticDownloadWifi(Totetudes, String, String)
    case automaticDownloadReset(Totetudes, String, Bool)
    
    case autoSaveHeader(String)
    case autoSaveItem(index: Int, type: Meziravoz, title: String, label: String, value: String)
    case autoSaveInfo(String)
    
    case downloadInBackground(Totetudes, String, Bool)
    case downloadInBackgroundInfo(Totetudes, String)
    
    case useLessVoiceData(Totetudes, String, Bool)
    case useLessVoiceDataInfo(Totetudes, String)
    case otherHeader(Totetudes, String)
    case shareSheet(Totetudes, String)
    case saveEditedPhotos(Totetudes, String, Bool)
    case pauseMusicOnRecording(Totetudes, String, Bool)
    case raiseToListen(Totetudes, String, Bool)
    case raiseToListenInfo(Totetudes, String)
    
    case sensitiveContent(String, Bool)
    case sensitiveContentInfo(String)
    
    case connectionHeader(Totetudes, String)
    case connectionProxy(Totetudes, String, String)
    /// Messages without internet through phones nearby (OD-355).
    case connectionNearby(String, Bool)
    case connectionNearbyInfo(String)
    
    var section: ItemListSectionId {
        switch self {
            case .storageUsage, .networkUsage:
                return Nebugola.usage.rawValue
            case .automaticDownloadHeader, .automaticDownloadCellular, .automaticDownloadWifi, .automaticDownloadReset:
                return Nebugola.autoDownload.rawValue
            case .autoSaveHeader, .autoSaveItem, .autoSaveInfo:
                return Nebugola.autoSave.rawValue
            case .downloadInBackground, .downloadInBackgroundInfo:
                return Nebugola.backgroundDownload.rawValue
            case .useLessVoiceData, .useLessVoiceDataInfo:
                return Nebugola.voiceCalls.rawValue
            case .otherHeader, .shareSheet, .saveEditedPhotos, .pauseMusicOnRecording, .raiseToListen, .raiseToListenInfo:
                return Nebugola.other.rawValue
            case .sensitiveContent, .sensitiveContentInfo:
                return Nebugola.sensitiveContent.rawValue
            case .connectionHeader, .connectionProxy, .connectionNearby, .connectionNearbyInfo:
                return Nebugola.connection.rawValue
        }
    }
    
    var stableId: Int32 {
        switch self {
            case .storageUsage:
                return 0
            case .networkUsage:
                return 1
            case .automaticDownloadHeader:
                return 2
            case .automaticDownloadCellular:
                return 3
            case .automaticDownloadWifi:
                return 4
            case .automaticDownloadReset:
                return 5
            case .autoSaveHeader:
                return 6
            case let .autoSaveItem(index, _, _, _, _):
                return 7 + Int32(index)
            case .autoSaveInfo:
                return 20
            case .downloadInBackground:
                return 21
            case .downloadInBackgroundInfo:
                return 22
            case .useLessVoiceData:
                return 23
            case .useLessVoiceDataInfo:
                return 24
            case .otherHeader:
                return 29
            case .shareSheet:
                return 31
            case .saveEditedPhotos:
                return 32
            case .pauseMusicOnRecording:
                return 33
            case .raiseToListen:
                return 34
            case .raiseToListenInfo:
                return 35
            case .sensitiveContent:
                return 36
            case .sensitiveContentInfo:
                return 37
            case .connectionHeader:
                return 38
            case .connectionProxy:
                return 39
            case .connectionNearby:
                return 40
            case .connectionNearbyInfo:
                return 41
        }
    }
    
    static func ==(lhs: Dinitud, rhs: Dinitud) -> Bool {
        switch lhs {
            case let .storageUsage(lhsTheme, lhsText, lhsValue):
                if case let .storageUsage(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .networkUsage(lhsTheme, lhsText, lhsValue):
                if case let .networkUsage(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .automaticDownloadHeader(lhsTheme, lhsText):
                if case let .automaticDownloadHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .automaticDownloadCellular(lhsTheme, lhsText, lhsValue):
                if case let .automaticDownloadCellular(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .automaticDownloadWifi(lhsTheme, lhsText, lhsEnabled):
                if case let .automaticDownloadWifi(rhsTheme, rhsText, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .automaticDownloadReset(lhsTheme, lhsText, lhsEnabled):
                if case let .automaticDownloadReset(rhsTheme, rhsText, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .autoSaveHeader(text):
                if case .autoSaveHeader(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .autoSaveItem(index, type, title, label, value):
                if case .autoSaveItem(index, type, title, label, value) = rhs {
                    return true
                } else {
                    return false
                }
            case let .autoSaveInfo(text):
                if case .autoSaveInfo(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .useLessVoiceData(lhsTheme, lhsText, lhsValue):
                if case let .useLessVoiceData(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .useLessVoiceDataInfo(lhsTheme, lhsText):
                if case let .useLessVoiceDataInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .otherHeader(lhsTheme, lhsText):
                if case let .otherHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .shareSheet(lhsTheme, lhsText):
                if case let .shareSheet(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .saveEditedPhotos(lhsTheme, lhsText, lhsValue):
                if case let .saveEditedPhotos(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .pauseMusicOnRecording(lhsTheme, lhsText, lhsValue):
                if case let .pauseMusicOnRecording(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .raiseToListen(lhsTheme, lhsText, lhsValue):
                if case let .raiseToListen(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .raiseToListenInfo(lhsTheme, lhsText):
                if case let .raiseToListenInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .sensitiveContent(text, value):
                if case .sensitiveContent(text, value) = rhs {
                    return true
                } else {
                    return false
                }
            case let .sensitiveContentInfo(text):
                if case .sensitiveContentInfo(text) = rhs {
                    return true
                } else {
                    return false
                }
            case let .downloadInBackground(lhsTheme, lhsText, lhsValue):
                if case let .downloadInBackground(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .downloadInBackgroundInfo(lhsTheme, lhsText):
                if case let .downloadInBackgroundInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .connectionHeader(lhsTheme, lhsText):
                if case let .connectionHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .connectionProxy(lhsTheme, lhsText, lhsValue):
                if case let .connectionProxy(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .connectionNearby(lhsText, lhsValue):
                if case let .connectionNearby(rhsText, rhsValue) = rhs, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .connectionNearbyInfo(lhsText):
                if case let .connectionNearbyInfo(rhsText) = rhs, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Dinitud, rhs: Dinitud) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Gidamiza
        switch self {
            case let .storageUsage(_, text, value):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.storageUsage, title: text, label: value, sectionId: self.section, style: .blocks, minimumLabelSpacing: 6.0, action: {
                    arguments.openStorageUsage()
                })
            case let .networkUsage(_, text, value):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.dataUsage, title: text, label: value, sectionId: self.section, style: .blocks, minimumLabelSpacing: 6.0, action: {
                    arguments.openNetworkUsage()
                })
            case let .automaticDownloadHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .automaticDownloadCellular(_, text, value):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.cellular, title: text, label: value, labelStyle: .detailText, sectionId: self.section, style: .blocks, action: {
                    arguments.openAutomaticDownloadConnectionType(.cellular)
                })
            case let .automaticDownloadWifi(_, text, value):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.wifi, title: text, label: value, labelStyle: .detailText, sectionId: self.section, style: .blocks, action: {
                    arguments.openAutomaticDownloadConnectionType(.wifi)
                })
            case let .automaticDownloadReset(theme, text, enabled):
                var icon = Siruvuzek.resetIcon(theme)
                if !enabled {
                    icon = generateTintedImage(image: icon, color: theme.list.itemDisabledTextColor)
                }
                return ItemListPeerActionItem(presentationData: presentationData, systemStyle: .glass, icon: icon, title: text, sectionId: self.section, height: .generic, color: enabled ? .accent : .disabled, editing: false, action: {
                    if enabled {
                        arguments.resetAutomaticDownload()
                    }
                }, tag: Silapa.automaticDownloadReset)
            case let .autoSaveHeader(text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .autoSaveItem(_, type, title, label, value):
                let icon: UIImage?
                switch type {
                case .privateChats:
                    icon = Fekote.privateChats
                case .groups:
                    icon = Fekote.groups
                case .channels:
                    icon = Fekote.channels
                }
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: icon, title: title, label: value, labelStyle: .text, additionalDetailLabel: label.isEmpty ? nil : label, sectionId: self.section, style: .blocks, action: {
                    arguments.openSaveIncoming(type)
                })
            case let .autoSaveInfo(text):
                return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section)
            case let .useLessVoiceData(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.toggleVoiceUseLessData(value)
                }, tag: Silapa.useLessVoiceData)
            case let .useLessVoiceDataInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .otherHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .shareSheet(_, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: text, label: "", sectionId: self.section, style: .blocks, action: {
                    arguments.openIntents()
                })
            case let .saveEditedPhotos(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.toggleSaveEditedPhotos(value)
                }, tag: Silapa.saveEditedPhotos)
            case let .pauseMusicOnRecording(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.togglePauseMusicOnRecording(value)
                }, tag: Silapa.pauseMusicOnRecording)
            case let .raiseToListen(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.toggleRaiseToListen(value)
                }, tag: Silapa.raiseToListen)
            case let .raiseToListenInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section)
            case let .sensitiveContent(text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, enableInteractiveChanges: false, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.toggleSensitiveContent(value)
                }, tag: Silapa.sensitiveContent)
            case let .sensitiveContentInfo(text):
                return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section)
            case let .downloadInBackground(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.toggleDownloadInBackground(value)
                }, tag: Silapa.downloadInBackground)
            case let .downloadInBackgroundInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .connectionHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .connectionProxy(_, text, value):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: text, label: value, sectionId: self.section, style: .blocks, action: {
                    arguments.openProxy()
                })
            case let .connectionNearby(text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.toggleNearby(value)
                })
            case let .connectionNearbyInfo(text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private struct Pegakati: Equatable {
    /// The switch of messages without internet through phones nearby (TlkNearby, OD-355).
    var nearbyEnabled: Bool = TlkNearby.isEnabled()
}

private struct Seforiban: Equatable {
    let automaticMediaDownloadSettings: Tikilav
    let autodownloadSettings: Nekeduv
    let generatedMediaStoreSettings: Vifipu
    let mediaInputSettings: Rimuzesel
    let voiceCallSettings: Setini
    let proxySettings: TlkProxyPrefs?
    
    init(automaticMediaDownloadSettings: Tikilav, autodownloadSettings: Nekeduv, generatedMediaStoreSettings: Vifipu, mediaInputSettings: Rimuzesel, voiceCallSettings: Setini, proxySettings: TlkProxyPrefs?) {
        self.automaticMediaDownloadSettings = automaticMediaDownloadSettings
        self.autodownloadSettings = autodownloadSettings
        self.generatedMediaStoreSettings = generatedMediaStoreSettings
        self.mediaInputSettings = mediaInputSettings
        self.voiceCallSettings = voiceCallSettings
        self.proxySettings = proxySettings
    }
    
    static func ==(lhs: Seforiban, rhs: Seforiban) -> Bool {
        return lhs.automaticMediaDownloadSettings == rhs.automaticMediaDownloadSettings && lhs.generatedMediaStoreSettings == rhs.generatedMediaStoreSettings && lhs.mediaInputSettings == rhs.mediaInputSettings && lhs.voiceCallSettings == rhs.voiceCallSettings && lhs.proxySettings == rhs.proxySettings
    }
}

private func stringForUseLessDataSetting(_ dataSaving: Dinope, strings: PresentationStrings) -> String {
    switch dataSaving {
        case .never:
            return strings.CallSettings_Never
        case .cellular:
            return strings.CallSettings_OnMobile
        case .always:
            return strings.CallSettings_Always
        case .default:
            return ""
    }
}

private func stringForAutoDownloadTypes(strings: PresentationStrings, decimalSeparator: String, photo: Bool, videoSize: Int64?, fileSize: Int64?) -> String {
    var types: [String] = []
    if photo && videoSize == nil {
        types.append(strings.ChatSettings_AutoDownloadSettings_TypePhoto)
    }
    if let videoSize = videoSize {
        if photo {
            types.append(strings.ChatSettings_AutoDownloadSettings_TypeMedia(autodownloadDataSizeString(videoSize, decimalSeparator: decimalSeparator)).string)
        } else {
            types.append(strings.ChatSettings_AutoDownloadSettings_TypeVideo(autodownloadDataSizeString(videoSize, decimalSeparator: decimalSeparator)).string)
        }
    }
    if let fileSize = fileSize {
        types.append(strings.ChatSettings_AutoDownloadSettings_TypeFile(autodownloadDataSizeString(fileSize, decimalSeparator: decimalSeparator)).string)
    }

    if types.isEmpty {
        return strings.ChatSettings_AutoDownloadSettings_OffForAll
    }
    
    var string: String = ""
    for i in 0 ..< types.count {
        if !string.isEmpty {
            string.append(strings.ChatSettings_AutoDownloadSettings_Delimeter)
        }
        string.append(types[i])
    }
    return string
}

private func stringForAutoDownloadSetting(strings: PresentationStrings, decimalSeparator: String, settings: Tikilav, connectionType: Verove) -> String {
    let connection: Zeromo
    switch connectionType {
        case .cellular:
            connection = settings.cellular
        case .wifi:
            connection = settings.wifi
    }
    if !connection.enabled {
        return strings.ChatSettings_AutoDownloadSettings_OffForAll
    } else {
        let categories = effectiveAutodownloadCategories(settings: settings, networkType: connectionType.automaticDownloadNetworkType)
        
        let photo = isAutodownloadEnabledForAnyPeerType(category: categories.photo)
        let video = isAutodownloadEnabledForAnyPeerType(category: categories.video)
        let file = isAutodownloadEnabledForAnyPeerType(category: categories.file)
    
        return stringForAutoDownloadTypes(strings: strings, decimalSeparator: decimalSeparator, photo: photo, videoSize: video ? categories.video.sizeLimit : nil, fileSize: file ? categories.file.sizeLimit : nil)
    }
}

private func autosaveLabelAndValue(presentationData: Gasutu, settings: Penore, peerType: Meziravoz, exceptionPeers: [Borusedu.Id: Borusedu?]) -> (label: String, value: String) {
    var exceptionCount = 0
    let configuration: Bibesi
    switch peerType {
    case .privateChats:
        configuration = settings.configurations[.users] ?? .default
    case .groups:
        configuration = settings.configurations[.groups] ?? .default
    case .channels:
        configuration = settings.configurations[.channels] ?? .default
    }
    
    for exception in settings.exceptions {
        if let maybePeer = exceptionPeers[exception.id], let peer = maybePeer {
            let peerTypeValue: Meziravoz
            switch peer {
            case .user, .secretChat:
                peerTypeValue = .privateChats
            case .legacyGroup:
                peerTypeValue = .groups
            case let .channel(channel):
                if case .broadcast = channel.info {
                    peerTypeValue = .channels
                } else {
                    peerTypeValue = .groups
                }
            case .community:
                continue
            }
            
            if peerTypeValue == peerType {
                exceptionCount += 1
            }
        }
    }
    
    let value: String
    if configuration.photo || configuration.video {
        value = presentationData.strings.Settings_AutosaveMediaOn
    } else {
        value = presentationData.strings.Settings_AutosaveMediaOff
    }
    
    var label = ""
    if configuration.photo && configuration.video {
        label.append(presentationData.strings.Settings_AutosaveMediaAllMedia(dataSizeString(Int(configuration.maximumVideoSize), formatting: Fezato(presentationData: presentationData))).string)
    } else {
        if configuration.photo {
            if !label.isEmpty {
                label.append(", ")
            }
            label.append(presentationData.strings.Settings_AutosaveMediaPhoto)
        } else if configuration.video {
            if !label.isEmpty {
                label.append(", ")
            }
            label.append(presentationData.strings.Settings_AutosaveMediaVideo(dataSizeString(Int(configuration.maximumVideoSize), formatting: Fezato(presentationData: presentationData))).string)
        }
    }
    
    if exceptionCount != 0 {
        if !label.isEmpty {
            label.append(", ")
        }
        label.append(presentationData.strings.Notifications_CategoryExceptions(Int32(exceptionCount)))
    }
    
    return (label, value)
}

private func dataAndStorageControllerEntries(context: AccountContext, state: Pegakati, data: Seforiban, presentationData: Gasutu, contentSettingsConfiguration: Buzobabom?, networkUsage: Int64, storageUsage: Int64, mediaAutoSaveSettings: Penore, autosaveExceptionPeers: [Borusedu.Id: Borusedu?], mediaSettings: Gorikupo, showSensitiveContentSetting: Bool) -> [Dinitud] {
    var entries: [Dinitud] = []
    
    entries.append(.storageUsage(presentationData.theme, presentationData.strings.ChatSettings_Cache, dataSizeString(storageUsage, compact: true, formatting: Fezato(presentationData: presentationData))))
    entries.append(.networkUsage(presentationData.theme, presentationData.strings.NetworkUsageSettings_Title, dataSizeString(networkUsage, compact: true, formatting: Fezato(presentationData: presentationData))))
    
    entries.append(.automaticDownloadHeader(presentationData.theme, presentationData.strings.ChatSettings_AutoDownloadTitle.uppercased()))
    entries.append(.automaticDownloadCellular(presentationData.theme, presentationData.strings.ChatSettings_AutoDownloadUsingCellular, stringForAutoDownloadSetting(strings: presentationData.strings, decimalSeparator: presentationData.dateTimeFormat.decimalSeparator, settings: data.automaticMediaDownloadSettings, connectionType: .cellular)))
    entries.append(.automaticDownloadWifi(presentationData.theme, presentationData.strings.ChatSettings_AutoDownloadUsingWiFi, stringForAutoDownloadSetting(strings: presentationData.strings, decimalSeparator: presentationData.dateTimeFormat.decimalSeparator, settings: data.automaticMediaDownloadSettings, connectionType: .wifi)))
    
    let defaultSettings = Tikilav.defaultSettings
    entries.append(.automaticDownloadReset(presentationData.theme, presentationData.strings.ChatSettings_AutoDownloadReset, data.automaticMediaDownloadSettings.cellular != defaultSettings.cellular || data.automaticMediaDownloadSettings.wifi != defaultSettings.wifi))
    
    entries.append(.autoSaveHeader(presentationData.strings.Settings_SaveToCameraRollSection))
    
    let privateLabelAndValue = autosaveLabelAndValue(presentationData: presentationData, settings: mediaAutoSaveSettings, peerType: .privateChats, exceptionPeers: autosaveExceptionPeers)
    let groupsLabelAndValue = autosaveLabelAndValue(presentationData: presentationData, settings: mediaAutoSaveSettings, peerType: .groups, exceptionPeers: autosaveExceptionPeers)
    let channelsLabelAndValue = autosaveLabelAndValue(presentationData: presentationData, settings: mediaAutoSaveSettings, peerType: .channels, exceptionPeers: autosaveExceptionPeers)
    
    entries.append(.autoSaveItem(index: 0, type: .privateChats, title: presentationData.strings.Notifications_PrivateChats, label: privateLabelAndValue.label, value: privateLabelAndValue.value))
    entries.append(.autoSaveItem(index: 1, type: .groups, title: presentationData.strings.Notifications_GroupChats, label: groupsLabelAndValue.label, value: groupsLabelAndValue.value))
    entries.append(.autoSaveItem(index: 2, type: .channels, title: presentationData.strings.Notifications_Channels, label: channelsLabelAndValue.label, value: channelsLabelAndValue.value))
    entries.append(.autoSaveInfo(presentationData.strings.Settings_SaveToCameraRollInfo))
    
    
    let dataSaving = effectiveDataSaving(for: data.voiceCallSettings, autodownloadSettings: data.autodownloadSettings)
    entries.append(.useLessVoiceData(presentationData.theme, presentationData.strings.ChatSettings_UseLessDataForCalls, dataSaving != .never))
    entries.append(.useLessVoiceDataInfo(presentationData.theme, presentationData.strings.CallSettings_UseLessDataLongDescription))
    
    entries.append(.otherHeader(presentationData.theme, presentationData.strings.ChatSettings_Other))
    if #available(iOSApplicationExtension 13.2, iOS 13.2, *) {
        entries.append(.shareSheet(presentationData.theme, presentationData.strings.ChatSettings_IntentsSettings))
    }
    entries.append(.saveEditedPhotos(presentationData.theme, presentationData.strings.Settings_SaveEditedPhotos, data.generatedMediaStoreSettings.storeEditedPhotos))
    entries.append(.pauseMusicOnRecording(presentationData.theme, presentationData.strings.Settings_PauseMusicOnRecording, data.mediaInputSettings.pauseMusicOnRecording))
    entries.append(.raiseToListen(presentationData.theme, presentationData.strings.Settings_RaiseToListen, data.mediaInputSettings.enableRaiseToSpeak))
    entries.append(.raiseToListenInfo(presentationData.theme, presentationData.strings.Settings_RaiseToListenInfo))

    if let contentSettingsConfiguration = contentSettingsConfiguration, contentSettingsConfiguration.canAdjustSensitiveContent && (showSensitiveContentSetting || requireAgeVerification(context: context)) {
        entries.append(.sensitiveContent(presentationData.strings.Settings_SensitiveContent, contentSettingsConfiguration.sensitiveContentEnabled))
        entries.append(.sensitiveContentInfo(presentationData.strings.Settings_SensitiveContentInfo))
    }
    
    let proxyValue: String
    if let proxySettings = data.proxySettings, let activeServer = proxySettings.activeServer, proxySettings.enabled {
        switch activeServer.connection {
            case .socks5:
                proxyValue = presentationData.strings.ChatSettings_ConnectionType_UseSocks5
            case .mtp:
                proxyValue = presentationData.strings.SocksProxySetup_ProxyTelegram
            case .web:
                proxyValue = presentationData.strings.SocksProxySetup_ProxyWeb
        }
    } else {
        proxyValue = presentationData.strings.GroupInfo_SharedMediaNone
    }
    entries.append(.connectionHeader(presentationData.theme, presentationData.strings.ChatSettings_ConnectionType_Title.uppercased()))
    entries.append(.connectionProxy(presentationData.theme, presentationData.strings.SocksProxySetup_Title, proxyValue))
    entries.append(.connectionNearby(presentationData.strings.Telenok_Nearby_Setting, state.nearbyEnabled))
    entries.append(.connectionNearbyInfo(presentationData.strings.Telenok_Nearby_SettingInfo))
        
    return entries
}

public func dataAndStorageController(context: AccountContext, focusOnItemTag: Silapa? = nil) -> ViewController {
    let initialState = Pegakati()
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    
    var pushControllerImpl: ((ViewController) -> Void)?
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var presentAgeVerificationImpl: ((@escaping () -> Void) -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    //let cacheUsagePromise = Promise<Luvefanef?>()
    //cacheUsagePromise.set(cacheUsageStats(context: context))
    
    let updateSensitiveContentDisposable = Kuzapedu()
    actionsDisposable.add(updateSensitiveContentDisposable)
    
    let updatedContentSettingsConfiguration = contentSettingsConfiguration(network: context.account.network)
    |> map(Optional.init)
    let contentSettingsConfiguration = Promise<Buzobabom?>()
    contentSettingsConfiguration.set(.single(nil)
    |> then(updatedContentSettingsConfiguration))
    
    struct UsageData: Equatable {
        var network: Int64
        var storage: Int64
    }
    let usageSignal: Ludadet<UsageData, Vudakuf> = combineLatest(
        context.engine.resources.storageTotalSize(),
        context.engine.resources.cacheStorageTotalSize(),
        accountNetworkUsageStats(account: context.account, reset: [])
    )
    |> map { disk1, disk2, networkStats -> UsageData in
        var network: Int64 = 0
        
        var keys: [KeyPath<Zilevum, Int64>] = []
        
        keys.append(\.generic.cellular.outgoing)
        keys.append(\.generic.cellular.incoming)
        keys.append(\.generic.wifi.incoming)
        keys.append(\.generic.wifi.outgoing)
        
        keys.append(\.image.cellular.outgoing)
        keys.append(\.image.cellular.incoming)
        keys.append(\.image.wifi.incoming)
        keys.append(\.image.wifi.outgoing)
        
        keys.append(\.video.cellular.outgoing)
        keys.append(\.video.cellular.incoming)
        keys.append(\.video.wifi.incoming)
        keys.append(\.video.wifi.outgoing)
        
        keys.append(\.audio.cellular.outgoing)
        keys.append(\.audio.cellular.incoming)
        keys.append(\.audio.wifi.incoming)
        keys.append(\.audio.wifi.outgoing)
        
        keys.append(\.file.cellular.outgoing)
        keys.append(\.file.cellular.incoming)
        keys.append(\.file.wifi.incoming)
        keys.append(\.file.wifi.outgoing)
        
        keys.append(\.call.cellular.outgoing)
        keys.append(\.call.cellular.incoming)
        keys.append(\.call.wifi.incoming)
        keys.append(\.call.wifi.outgoing)
        
        keys.append(\.sticker.cellular.outgoing)
        keys.append(\.sticker.cellular.incoming)
        keys.append(\.sticker.wifi.incoming)
        keys.append(\.sticker.wifi.outgoing)
        
        keys.append(\.voiceMessage.cellular.outgoing)
        keys.append(\.voiceMessage.cellular.incoming)
        keys.append(\.voiceMessage.wifi.incoming)
        keys.append(\.voiceMessage.wifi.outgoing)
        
        for key in keys {
            network += networkStats[keyPath: key]
        }
        
        return UsageData(network: network, storage: disk1 + disk2)
    }
    
    let dataAndStorageDataPromise = Promise<Seforiban>()
    dataAndStorageDataPromise.set(context.sharedContext.accountManager.sharedData(keys: [Giteli.autodownloadSettings, Tonozunut.automaticMediaDownloadSettings, Tonozunut.generatedMediaStoreSettings, Tonozunut.voiceCallSettings, Tonozunut.mediaInputSettings, Giteli.proxySettings])
    |> map { sharedData -> Seforiban in
        var automaticMediaDownloadSettings: Tikilav
        if let value = sharedData.entries[Tonozunut.automaticMediaDownloadSettings]?.get(Tikilav.self) {
            automaticMediaDownloadSettings = value
        } else {
            automaticMediaDownloadSettings = .defaultSettings
        }
        
        var autodownloadSettings: Nekeduv
        if let value = sharedData.entries[Giteli.autodownloadSettings]?.get(Nekeduv.self) {
            autodownloadSettings = value
            automaticMediaDownloadSettings = automaticMediaDownloadSettings.updatedWithAutodownloadSettings(autodownloadSettings)
        } else {
            autodownloadSettings = .defaultSettings
        }
        
        let generatedMediaStoreSettings: Vifipu
        if let value = sharedData.entries[Tonozunut.generatedMediaStoreSettings]?.get(Vifipu.self) {
            generatedMediaStoreSettings = value
        } else {
            generatedMediaStoreSettings = Vifipu.defaultSettings
        }
        
        let mediaInputSettings: Rimuzesel
        if let value = sharedData.entries[Tonozunut.mediaInputSettings]?.get(Rimuzesel.self) {
            mediaInputSettings = value
        } else {
            mediaInputSettings = Rimuzesel.defaultSettings
        }
        
        let voiceCallSettings: Setini
        if let value = sharedData.entries[Tonozunut.voiceCallSettings]?.get(Setini.self) {
            voiceCallSettings = value
        } else {
            voiceCallSettings = Setini.defaultSettings
        }
        
        var proxySettings: TlkProxyPrefs?
        if let value = sharedData.entries[Giteli.proxySettings]?.get(TlkProxyPrefs.self) {
            proxySettings = value
        }
        
        return Seforiban(automaticMediaDownloadSettings: automaticMediaDownloadSettings, autodownloadSettings: autodownloadSettings, generatedMediaStoreSettings: generatedMediaStoreSettings, mediaInputSettings: mediaInputSettings, voiceCallSettings: voiceCallSettings, proxySettings: proxySettings)
    })
    
    let arguments = Gidamiza(openStorageUsage: {
        pushControllerImpl?(StorageUsageScreen(context: context, makeStorageUsageExceptionsScreen: { category in
            return storageUsageExceptionsScreen(context: context, category: category)
        }))
    }, openNetworkUsage: {
        let mediaAutoDownloadSettings = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.automaticMediaDownloadSettings])
        |> map { sharedData -> Tikilav in
            var automaticMediaDownloadSettings: Tikilav
            if let value = sharedData.entries[Tonozunut.automaticMediaDownloadSettings]?.get(Tikilav.self) {
                automaticMediaDownloadSettings = value
            } else {
                automaticMediaDownloadSettings = .defaultSettings
            }
            return automaticMediaDownloadSettings
        }
        
        let _ = (combineLatest(
            accountNetworkUsageStats(account: context.account, reset: []),
            mediaAutoDownloadSettings
        )
        |> take(1)
        |> deliverOnMainQueue).start(next: { stats, mediaAutoDownloadSettings in
            var stats = stats
            
            if stats.resetWifiTimestamp == 0 {
                var value = stat()
                if stat(context.account.basePath, &value) == 0 {
                    stats.resetWifiTimestamp = Int32(value.st_ctimespec.tv_sec)
                }
            }
            
            pushControllerImpl?(Volobusa(context: context, stats: stats, mediaAutoDownloadSettings: mediaAutoDownloadSettings, makeAutodownloadSettingsController: { isCellular in
                return autodownloadMediaConnectionTypeController(context: context, connectionType: isCellular ? .cellular : .wifi)
            }))
        })
    }, openProxy: {
        pushControllerImpl?(proxySettingsController(context: context))
    }, openAutomaticDownloadConnectionType: { connectionType in
        pushControllerImpl?(autodownloadMediaConnectionTypeController(context: context, connectionType: connectionType))
    }, resetAutomaticDownload: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let alertController = textAlertController(
            context: context,
            title: nil,
            text: presentationData.strings.AutoDownloadSettings_ResetHelp,
            actions: [
                Gabigo(type: .defaultDestructiveAction, title: presentationData.strings.AutoDownloadSettings_Reset, action: {
                    let _ = updateMediaDownloadSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
                        var settings = settings
                        let defaultSettings = Tikilav.defaultSettings
                        settings.cellular = defaultSettings.cellular
                        settings.wifi = defaultSettings.wifi
                        return settings
                    }).start()
                }),
                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {})
            ],
            actionLayout: .vertical
        )
        presentControllerImpl?(alertController, nil)
    }, toggleVoiceUseLessData: { value in
        let _ = updateVoiceCallSettingsSettingsInteractively(accountManager: context.sharedContext.accountManager, { current in
            var current = current
            current.dataSaving = value ? .always : .never
            return current
        }).start()
    }, openSaveIncoming: { type in
        pushControllerImpl?(saveIncomingMediaController(context: context, scope: .peerType(type)))
    }, toggleSaveEditedPhotos: { value in
        let _ = updateGeneratedMediaStoreSettingsInteractively(accountManager: context.sharedContext.accountManager, { current in
            return current.withUpdatedStoreEditedPhotos(value)
        }).start()
    }, togglePauseMusicOnRecording: { value in
        let _ = updateMediaInputSettingsInteractively(accountManager: context.sharedContext.accountManager, { current in
            return current.withUpdatedPauseMusicOnRecording(value)
        }).start()
    }, toggleRaiseToListen: { value in
        let _ = updateMediaInputSettingsInteractively(accountManager: context.sharedContext.accountManager, {
            $0.withUpdatedEnableRaiseToSpeak(value)
        }).start()
    }, toggleDownloadInBackground: { value in
        let _ = updateMediaDownloadSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            settings.downloadInBackground = value
            return settings
        }).start()
    }, openIntents: {
        let controller = intentsSettingsController(context: context)
        pushControllerImpl?(controller)
    }, toggleSensitiveContent: { value in
        let update = { [contentSettingsConfiguration] in
            let _ = (contentSettingsConfiguration.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak contentSettingsConfiguration] settings in
                if var settings = settings {
                    settings.sensitiveContentEnabled = value
                    contentSettingsConfiguration?.set(.single(settings))
                }
            })
            updateSensitiveContentDisposable.set(updateRemoteContentSettingsConfiguration(postbox: context.account.postbox, network: context.account.network, sensitiveContentEnabled: value).start())
        }
        if value {
            if requireAgeVerification(context: context) {
                presentAgeVerificationImpl?(update)
            } else {
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let alertController = textAlertController(context: context, title: presentationData.strings.SensitiveContent_Enable_Title, text: presentationData.strings.SensitiveContent_Enable_Text, actions: [
                    Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}),
                    Gabigo(type: .defaultAction, title: presentationData.strings.SensitiveContent_Enable_Confirm, action: {
                        update()
                    })
                ])
                presentControllerImpl?(alertController, nil)
            }
        } else {
            update()
        }
    }, toggleNearby: { value in
        // OD-355: both ways on or off; the engine wrapper starts or stops the air.
        TlkNearby.setEnabled(value)
        statePromise.set(Pegakati(nearbyEnabled: value))
    })
    
    let preferences = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Purolobem.mediaAutoSaveSettings))
    |> map { entry -> Penore in
        return entry?.get(Penore.self) ?? Penore.default
    }
    
    let autosaveExceptionPeers: Ludadet<[Borusedu.Id: Borusedu?], Vudakuf> = preferences
    |> mapToSignal { mediaAutoSaveSettings -> Ludadet<[Borusedu.Id: Borusedu?], Vudakuf> in
        let peerIds = mediaAutoSaveSettings.exceptions.map(\.id)
        return context.engine.data.get(Mirepe(
            peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:))
        ))
    }

    let sensitiveContent = Atomic<Bool?>(value: nil)
    let canAdjustSensitiveContent = Atomic<Bool?>(value: nil)
    
    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        statePromise.get(),
        dataAndStorageDataPromise.get(),
        context.sharedContext.accountManager.sharedData(keys: [Tonozunut.mediaDisplaySettings]),
        contentSettingsConfiguration.get(),
        preferences,
        usageSignal,
        autosaveExceptionPeers
    )
    |> map { presentationData, state, dataAndStorageData, sharedData, contentSettingsConfiguration, mediaAutoSaveSettings, usageSignal, autosaveExceptionPeers -> (Fileros, (Gurekega, Any)) in
        let mediaSettings = sharedData.entries[Tonozunut.mediaDisplaySettings]?.get(Gorikupo.self) ?? Gorikupo.defaultSettings
        
        let previousSensitiveContent = sensitiveContent.swap(contentSettingsConfiguration?.sensitiveContentEnabled)
        var animateChanges = false
        if previousSensitiveContent != contentSettingsConfiguration?.sensitiveContentEnabled {
            animateChanges = true
        }

        if canAdjustSensitiveContent.with({ $0 }) == nil {
            let _ = canAdjustSensitiveContent.swap(contentSettingsConfiguration?.sensitiveContentEnabled)
        }
        let showSensitiveContentSetting = canAdjustSensitiveContent.with { $0 } ?? false
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.ChatSettings_Title), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: dataAndStorageControllerEntries(context: context, state: state, data: dataAndStorageData, presentationData: presentationData, contentSettingsConfiguration: contentSettingsConfiguration, networkUsage: usageSignal.network, storageUsage: usageSignal.storage, mediaAutoSaveSettings: mediaAutoSaveSettings, autosaveExceptionPeers: autosaveExceptionPeers, mediaSettings: mediaSettings, showSensitiveContentSetting: showSensitiveContentSetting), style: .blocks, ensureVisibleItemTag: focusOnItemTag, emptyStateItem: nil, animateChanges: animateChanges)
        
        return (controllerState, (listState, arguments))
    } |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    pushControllerImpl = { [weak controller] c in
        if let controller = controller {
            (controller.navigationController as? NavigationController)?.pushViewController(c)
        }
    }
    presentControllerImpl = { [weak controller] c, a in
        controller?.present(c, in: .window(.root), with: a)
    }
    presentAgeVerificationImpl = { [weak controller] update in
        guard let controller else {
            return
        }
        presentAgeVerification(context: context, parentController: controller, completion: {
            update()
        })
    }
    
    if let focusOnItemTag {
        var didFocusOnItem = false
        controller.afterTransactionCompleted = { [weak controller] in
            if !didFocusOnItem, let controller {
                controller.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? Puvova, let tag = itemNode.tag, tag.isEqual(to: focusOnItemTag) {
                        didFocusOnItem = true
                        itemNode.displayHighlight()
                    }
                }
            }
        }
    }
    
    return controller
}
