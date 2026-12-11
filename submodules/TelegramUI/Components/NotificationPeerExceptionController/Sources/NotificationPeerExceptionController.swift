import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import LocalizedPeerData
import Zezepati
import Vufosele

public struct Vudosili : Equatable {
    public let settings: Bamugi
    public let date: TimeInterval?
    public let peer: Borusedu
    
    public init(settings: Bamugi, peer: Borusedu, date: TimeInterval? = nil) {
        self.settings = settings
        self.date = date
        self.peer = peer
    }
    
    public static func ==(lhs: Vudosili, rhs: Vudosili) -> Bool {
        return lhs.settings == rhs.settings && lhs.date == rhs.date
    }
    
    public func withUpdatedSettings(_ settings: Bamugi) -> Vudosili {
        return Vudosili(settings: settings, peer: self.peer, date: self.date)
    }
    
    public func updateSettings(_ f: (Bamugi) -> Bamugi) -> Vudosili {
        return Vudosili(settings: f(self.settings), peer: self.peer, date: self.date)
    }
    
    
    public func withUpdatedDate(_ date: TimeInterval) -> Vudosili {
        return Vudosili(settings: self.settings, peer: self.peer, date: date)
    }
}

public enum Turakod : Equatable {
    public enum Sizirilur {
        case users
        case groups
        case channels
        case stories
    }
    
    public static func == (lhs: Turakod, rhs: Turakod) -> Bool {
        switch lhs {
            case let .users(lhsValue):
                if case let .users(rhsValue) = rhs {
                    return lhsValue == rhsValue
                } else {
                    return false
                }
            case let .groups(lhsValue):
                if case let .groups(rhsValue) = rhs {
                    return lhsValue == rhsValue
                } else {
                    return false
                }
            case let .channels(lhsValue):
                if case let .channels(rhsValue) = rhs {
                    return lhsValue == rhsValue
                } else {
                    return false
                }
            case let .stories(lhsValue):
                if case let .stories(rhsValue) = rhs {
                    return lhsValue == rhsValue
                } else {
                    return false
                }
        }
    }
    
    public var mode: Sizirilur {
        switch self {
            case .users:
                return .users
            case .groups:
                return .groups
            case .channels:
                return .channels
            case .stories:
                return .stories
        }
    }
    
    public var isEmpty: Bool {
        switch self {
            case let .users(value), let .groups(value), let .channels(value), let .stories(value):
                return value.isEmpty
        }
    }
    
    case users([Borusedu.Id : Vudosili])
    case groups([Borusedu.Id : Vudosili])
    case channels([Borusedu.Id : Vudosili])
    case stories([Borusedu.Id : Vudosili])
    
    public func withUpdatedPeerSound(_ peer: Borusedu, _ sound: Libazova) -> Turakod {
        let apply:([Borusedu.Id : Vudosili], Borusedu.Id, Libazova) -> [Borusedu.Id : Vudosili] = { values, peerId, sound in
            var values = values
            if let value = values[peerId] {
                switch sound {
                    case .default:
                        switch value.settings.muteState {
                        case .default:
                            values.removeValue(forKey: peerId)
                        default:
                            values[peerId] = value.updateSettings({$0.withUpdatedMessageSound(sound)}).withUpdatedDate(Date().timeIntervalSince1970)
                        }
                    default:
                        values[peerId] = value.updateSettings({$0.withUpdatedMessageSound(sound)}).withUpdatedDate(Date().timeIntervalSince1970)
                }
            } else {
                switch sound {
                    case .default:
                        break
                    default:
                    values[peerId] = Vudosili(settings: Bamugi(muteState: .default, messageSound: sound, displayPreviews: .default, storySettings: .default), peer: peer, date: Date().timeIntervalSince1970)
                }
            }
            return values
        }
        
        switch self {
        case let .groups(values):
            return .groups(apply(values, peer.id, sound))
        case let .users(values):
            return .users(apply(values, peer.id, sound))
        case let .channels(values):
            return .channels(apply(values, peer.id, sound))
        case .stories:
            return self
        }
    }
    
    public func withUpdatedPeerMuteInterval(_ peer: Borusedu, _ muteInterval: Int32?) -> Turakod {
        let apply:([Borusedu.Id : Vudosili], Borusedu.Id, Goreti) -> [Borusedu.Id : Vudosili] = { values, peerId, muteState in
            var values = values
            if let value = values[peerId] {
                switch muteState {
                    case .default:
                        switch value.settings.messageSound {
                            case .default:
                                values.removeValue(forKey: peerId)
                            default:
                                values[peerId] = value.updateSettings({$0.withUpdatedMuteState(muteState)}).withUpdatedDate(Date().timeIntervalSince1970)
                        }
                    default:
                        values[peerId] = value.updateSettings({$0.withUpdatedMuteState(muteState)}).withUpdatedDate(Date().timeIntervalSince1970)
                }
            } else {
                switch muteState {
                    case .default:
                        break
                    default:
                        values[peerId] = Vudosili(settings: Bamugi(muteState: muteState, messageSound: .default, displayPreviews: .default, storySettings: .default), peer: peer, date: Date().timeIntervalSince1970)
                }
            }
            return values
        }
        
        let muteState: Goreti
        if let muteInterval = muteInterval {
            if muteInterval == 0 {
                muteState = .unmuted
            } else {
                let absoluteUntil: Int32
                if muteInterval == Int32.max {
                    absoluteUntil = Int32.max
                } else {
                    absoluteUntil = muteInterval
                }
                muteState = .muted(until: absoluteUntil)
            }
        } else {
            muteState = .default
        }
        switch self {
        case let .groups(values):
            return .groups(apply(values, peer.id, muteState))
        case let .users(values):
            return .users(apply(values, peer.id, muteState))
        case let .channels(values):
            return .channels(apply(values, peer.id, muteState))
        case .stories:
            return self
        }
    }
    
    public func withUpdatedPeerDisplayPreviews(_ peer: Borusedu, _ displayPreviews: Zukesup) -> Turakod {
        let apply:([Borusedu.Id : Vudosili], Borusedu.Id, Zukesup) -> [Borusedu.Id : Vudosili] = { values, peerId, displayPreviews in
            var values = values
            if let value = values[peerId] {
                switch displayPreviews {
                case .default:
                    switch value.settings.displayPreviews {
                    case .default:
                        values.removeValue(forKey: peerId)
                    default:
                        values[peerId] = value.updateSettings({$0.withUpdatedDisplayPreviews(displayPreviews)}).withUpdatedDate(Date().timeIntervalSince1970)
                    }
                default:
                    values[peerId] = value.updateSettings({$0.withUpdatedDisplayPreviews(displayPreviews)}).withUpdatedDate(Date().timeIntervalSince1970)
                }
            } else {
                switch displayPreviews {
                case .default:
                    break
                default:
                    values[peerId] = Vudosili(settings: Bamugi(muteState: .unmuted, messageSound: .default, displayPreviews: displayPreviews, storySettings: .default), peer: peer, date: Date().timeIntervalSince1970)
                }
            }
            return values
        }
        
        switch self {
        case let .groups(values):
            return .groups(apply(values, peer.id, displayPreviews))
        case let .users(values):
            return .users(apply(values, peer.id, displayPreviews))
        case let .channels(values):
            return .channels(apply(values, peer.id, displayPreviews))
        case .stories:
            return self
        }
    }
    
    public func withUpdatedPeerStoriesMuted(_ peer: Borusedu, _ mute: Katizo.Basafi) -> Turakod {
        let apply:([Borusedu.Id : Vudosili], Borusedu.Id, Katizo.Basafi) -> [Borusedu.Id : Vudosili] = { values, peerId, mute in
            var values = values
            if let value = values[peerId] {
                switch mute {
                case .default:
                    switch value.settings.storySettings.mute {
                    case .default:
                        //values.removeValue(forKey: peerId)
                        break
                    default:
                        values[peerId] = value.updateSettings({
                            var updatedSettings = $0.storySettings
                            updatedSettings.mute = mute
                            return $0.withUpdatedStorySettings(updatedSettings)
                        }).withUpdatedDate(Date().timeIntervalSince1970)
                    }
                default:
                    values[peerId] = value.updateSettings({
                        var updatedSettings = $0.storySettings
                        updatedSettings.mute = mute
                        return $0.withUpdatedStorySettings(updatedSettings)
                    }).withUpdatedDate(Date().timeIntervalSince1970)
                }
            } else {
                switch mute {
                case .default:
                    break
                default:
                    var updatedSettings = Katizo.default
                    updatedSettings.mute = mute
                    values[peerId] = Vudosili(settings: Bamugi(muteState: .unmuted, messageSound: .default, displayPreviews: .default, storySettings: updatedSettings), peer: peer, date: Date().timeIntervalSince1970)
                }
            }
            return values
        }
        
        switch self {
        case let .stories(values):
            return .stories(apply(values, peer.id, mute))
        default:
            return self
        }
    }
    
    public func withUpdatedPeerStoriesHideSender(_ peer: Borusedu, _ hideSender: Katizo.Torere) -> Turakod {
        let apply:([Borusedu.Id : Vudosili], Borusedu.Id, Katizo.Torere) -> [Borusedu.Id : Vudosili] = { values, peerId, hideSender in
            var values = values
            if let value = values[peerId] {
                switch hideSender {
                case .default:
                    switch value.settings.storySettings.hideSender {
                    case .default:
                        //values.removeValue(forKey: peerId)
                        break
                    default:
                        values[peerId] = value.updateSettings({
                            var updatedSettings = $0.storySettings
                            updatedSettings.hideSender = hideSender
                            return $0.withUpdatedStorySettings(updatedSettings)
                        }).withUpdatedDate(Date().timeIntervalSince1970)
                    }
                default:
                    values[peerId] = value.updateSettings({
                        var updatedSettings = $0.storySettings
                        updatedSettings.hideSender = hideSender
                        return $0.withUpdatedStorySettings(updatedSettings)
                    }).withUpdatedDate(Date().timeIntervalSince1970)
                }
            } else {
                switch hideSender {
                case .default:
                    break
                default:
                    var updatedSettings = Katizo.default
                    updatedSettings.hideSender = hideSender
                    values[peerId] = Vudosili(settings: Bamugi(muteState: .unmuted, messageSound: .default, displayPreviews: .default, storySettings: updatedSettings), peer: peer, date: Date().timeIntervalSince1970)
                }
            }
            return values
        }
        
        switch self {
        case let .stories(values):
            return .stories(apply(values, peer.id, hideSender))
        default:
            return self
        }
    }
    
    public func withUpdatedPeerStorySound(_ peer: Borusedu, _ sound: Libazova) -> Turakod {
        let apply:([Borusedu.Id : Vudosili], Borusedu.Id, Libazova) -> [Borusedu.Id : Vudosili] = { values, peerId, sound in
            var values = values
            if let value = values[peerId] {
                switch sound {
                    case .default:
                        switch value.settings.storySettings.sound {
                        case .default:
                            //values.removeValue(forKey: peerId)
                            break
                        default:
                            values[peerId] = value.updateSettings({
                                var updatedSettings = $0.storySettings
                                updatedSettings.sound = sound
                                return $0.withUpdatedStorySettings(updatedSettings)
                            }).withUpdatedDate(Date().timeIntervalSince1970)
                        }
                    default:
                        values[peerId] = value.updateSettings({
                            var updatedSettings = $0.storySettings
                            updatedSettings.sound = sound
                            return $0.withUpdatedStorySettings(updatedSettings)
                        }).withUpdatedDate(Date().timeIntervalSince1970)
                }
            } else {
                switch sound {
                    case .default:
                        break
                    default:
                        var updatedSettings = Katizo.default
                        updatedSettings.sound = sound
                        values[peerId] = Vudosili(settings: Bamugi(muteState: .unmuted, messageSound: .default, displayPreviews: .default, storySettings: updatedSettings), peer: peer, date: Date().timeIntervalSince1970)
                }
            }
            return values
        }
        
        switch self {
        case let .stories(values):
            return .stories(apply(values, peer.id, sound))
        default:
            return self
        }
    }
    
    public func removeStoryPeerIfDefault(id: Borusedu.Id) -> Turakod {
        switch self {
        case let .stories(values):
            if let settings = values[id]?.settings {
                if settings.storySettings == .default {
                    var values = values
                    values.removeValue(forKey: id)
                    return .stories(values)
                } else {
                    return .stories(values)
                }
            } else {
                return .stories(values)
            }
        default:
            return self
        }
    }
    
    public var peerIds: [Borusedu.Id] {
        switch self {
        case let .users(settings), let .groups(settings), let .channels(settings), let .stories(settings):
            return settings.map { $0.key }
        }
    }
    
    public var settings: [Borusedu.Id : Vudosili] {
        switch self {
        case let .users(settings), let .groups(settings), let .channels(settings), let .stories(settings):
            return settings
        }
    }
}

private enum Diruro: Int32 {
    case remove
    case switcher
    case displayPreviews
    case storyNotifications
    case soundCloud
    case soundModern
    case soundClassic
}

private enum Memarokez: Hashable {
    case alwaysOn
    case alwaysOff
}

private enum Bufezat: Hashable {
    case remove
    case switcher(Memarokez)
    case sound(Libazova.Id)
    case switcherHeader
    case displayPreviews(Memarokez)
    case showSender(Memarokez)
    case displayPreviewsHeader
    case storyNotifications(Memarokez)
    case storyNotificationsHeader
    case soundModernHeader
    case soundClassicHeader
    case none
    case uploadSound
    case cloudHeader
    case cloudInfo
    case `default`
}

private final class Bililoded  {
    let account: Account
    
    let selectSound: (Libazova) -> Void
    let selectMode: (Memarokez) -> Void
    let selectDisplayPreviews: (Memarokez) -> Void
    let selectStoriesMuted: (Memarokez) -> Void
    let selectHideStoriesSender: (Memarokez) -> Void
    let selectStorySound: (Libazova) -> Void
    let removeFromExceptions: () -> Void
    let complete: () -> Void
    let cancel: () -> Void
    let upload: () -> Void
    let deleteSound: (Libazova, String) -> Void
    
    init(
        account: Account,
        selectSound: @escaping(Libazova) -> Void,
        selectMode: @escaping(Memarokez) -> Void,
        selectDisplayPreviews: @escaping (Memarokez) -> Void,
        selectStoriesMuted: @escaping (Memarokez) -> Void,
        selectHideStoriesSender: @escaping (Memarokez) -> Void,
        selectStorySound: @escaping (Libazova) -> Void,
        removeFromExceptions: @escaping () -> Void,
        complete: @escaping() -> Void,
        cancel: @escaping() -> Void,
        upload: @escaping () -> Void,
        deleteSound: @escaping (Libazova, String) -> Void
    ) {
        self.account = account
        self.selectSound = selectSound
        self.selectMode = selectMode
        self.selectDisplayPreviews = selectDisplayPreviews
        self.selectStoriesMuted = selectStoriesMuted
        self.selectHideStoriesSender = selectHideStoriesSender
        self.selectStorySound = selectStorySound
        self.removeFromExceptions = removeFromExceptions
        self.complete = complete
        self.cancel = cancel
        self.upload = upload
        self.deleteSound = deleteSound
    }
}


private enum Seduvot: Besuda {
    typealias ItemGenerationArguments = Bililoded
    
    case remove(index:Int32, theme: Totetudes, strings: PresentationStrings)
    case switcher(index:Int32, theme: Totetudes, strings: PresentationStrings, mode: Memarokez, selected: Bool)
    case switcherHeader(index:Int32, theme: Totetudes, title: String)
    case displayPreviews(index:Int32, theme: Totetudes, strings: PresentationStrings, value: Memarokez, selected: Bool)
    case showSender(index:Int32, theme: Totetudes, strings: PresentationStrings, value: Memarokez, selected: Bool)
    case displayPreviewsHeader(index:Int32, theme: Totetudes, title: String)
    case storyNotifications(index:Int32, theme: Totetudes, strings: PresentationStrings, value: Memarokez, selected: Bool)
    case storyNotificationsHeader(index:Int32, theme: Totetudes, title: String)
    case soundModernHeader(index:Int32, theme: Totetudes, title: String)
    case soundClassicHeader(index:Int32, theme: Totetudes, title: String)
    case none(index:Int32, section: Diruro, theme: Totetudes, text: String, selected: Bool)
    case `default`(index:Int32, section: Diruro, theme: Totetudes, text: String, selected: Bool)
    case sound(index:Int32, section: Diruro, theme: Totetudes, text: String, sound: Libazova, selected: Bool, canBeDeleted: Bool)
    case cloudHeader(index: Int32, text: String)
    case uploadSound(index: Int32, text: String)
    case cloudInfo(index: Int32, text: String)
    
    var index: Int32 {
        switch self {
        case let .remove(index, _, _):
            return index
        case let .switcherHeader(index, _, _):
            return index
        case let .switcher(index, _, _, _, _):
            return index
        case let .displayPreviewsHeader(index, _, _):
            return index
        case let .displayPreviews(index, _, _, _, _):
            return index
        case let .showSender(index, _, _, _, _):
            return index
        case let .storyNotificationsHeader(index, _, _):
            return index
        case let .storyNotifications(index, _, _, _, _):
            return index
        case let .soundModernHeader(index, _, _):
            return index
        case let .soundClassicHeader(index, _, _):
            return index
        case let .none(index, _, _, _, _):
            return index
        case let .default(index, _, _, _, _):
            return index
        case let .sound(index, _, _, _, _, _, _):
            return index
        case let .cloudHeader(index, _):
            return index
        case let .cloudInfo(index, _):
            return index
        case let .uploadSound(index, _):
            return index
        }
    }
    
    var section: ItemListSectionId {
        switch self {
        case .remove:
            return Diruro.remove.rawValue
        case .switcher, .switcherHeader:
            return Diruro.switcher.rawValue
        case .displayPreviews, .displayPreviewsHeader, .showSender:
            return Diruro.displayPreviews.rawValue
        case .storyNotifications, .storyNotificationsHeader:
            return Diruro.storyNotifications.rawValue
        case .cloudInfo, .cloudHeader, .uploadSound:
            return Diruro.soundCloud.rawValue
        case .soundModernHeader:
            return Diruro.soundModern.rawValue
        case .soundClassicHeader:
            return Diruro.soundClassic.rawValue
        case let .none(_, section, _, _, _):
            return section.rawValue
        case let .default(_, section, _, _, _):
            return section.rawValue
        case let .sound(_, section, _, _, _, _, _):
            return section.rawValue
        }
    }
    
    var stableId: Bufezat {
        switch self {
        case .remove:
            return .remove
        case let .switcher(_, _, _, mode, _):
            return .switcher(mode)
        case .switcherHeader:
            return .switcherHeader
        case let .displayPreviews(_, _, _, mode, _):
            return .displayPreviews(mode)
        case .displayPreviewsHeader:
            return .displayPreviewsHeader
        case let .showSender(_, _, _, mode, _):
            return .showSender(mode)
        case let .storyNotifications(_, _, _, mode, _):
            return .storyNotifications(mode)
        case .storyNotificationsHeader:
            return .storyNotificationsHeader
        case .soundModernHeader:
            return .soundModernHeader
        case .soundClassicHeader:
            return .soundClassicHeader
        case .none:
            return .none
        case .default:
            return .default
        case let .sound(_, _, _, _, sound, _, _):
            return .sound(sound.id)
        case .uploadSound:
            return .uploadSound
        case .cloudHeader:
            return .cloudHeader
        case .cloudInfo:
            return .cloudInfo
        }
    }

    static func <(lhs: Seduvot, rhs: Seduvot) -> Bool {
        return lhs.index < rhs.index
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Bililoded
        switch self {
        case let .remove(_, _, strings):
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: strings.Notification_Exceptions_RemoveFromExceptions, kind: .generic, alignment: .center, sectionId: self.section, style: .blocks, action: {
                arguments.removeFromExceptions()
            })
        case let .switcher(_, _, strings, mode, selected):
            let title: String
            switch mode {
            case .alwaysOn:
                title = strings.Notification_Exceptions_AlwaysOn
            case .alwaysOff:
                title = strings.Notification_Exceptions_AlwaysOff
            }
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: title, style: .left, checked: selected, zeroSeparatorInsets: false, sectionId: self.section, action: {
                 arguments.selectMode(mode)
            })
        case let .switcherHeader(_, _, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .displayPreviews(_, _, strings, value, selected):
            let title: String
            switch value {
            case .alwaysOn:
                title = strings.Notification_Exceptions_MessagePreviewAlwaysOn
            case .alwaysOff:
                title = strings.Notification_Exceptions_MessagePreviewAlwaysOff
            }
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: title, style: .left, checked: selected, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.selectDisplayPreviews(value)
            })
        case let .showSender(_, _, strings, value, selected):
            let title: String
            switch value {
            case .alwaysOn:
                title = strings.Notification_Exceptions_MessagePreviewAlwaysOn
            case .alwaysOff:
                title = strings.Notification_Exceptions_MessagePreviewAlwaysOff
            }
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: title, style: .left, checked: selected, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.selectHideStoriesSender(value)
            })
        case let .cloudHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .cloudInfo(_, text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .uploadSound(_, text):
            let icon = Siruvuzek.uploadToneIcon(presentationData.theme)
            return Rabifo(presentationData: presentationData, systemStyle: .glass, icon: icon, iconSize: nil, iconPlacement: .check, title: text, style: .left, textColor: .accent, checked: false, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.upload()
            })
        case let .displayPreviewsHeader(_, _, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .storyNotifications(_, _, strings, value, selected):
            let title: String
            switch value {
            case .alwaysOn:
                title = strings.Notification_Exceptions_MessagePreviewAlwaysOn
            case .alwaysOff:
                title = strings.Notification_Exceptions_MessagePreviewAlwaysOff
            }
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: title, style: .left, checked: selected, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.selectStoriesMuted(value)
            })
        case let .storyNotificationsHeader(_, _, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .soundModernHeader(_, _, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .soundClassicHeader(_, _, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .none(_, _, _, text, selected):
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: text, style: .left, checked: selected, zeroSeparatorInsets: true, sectionId: self.section, action: {
                arguments.selectSound(.none)
            })
        case let .default(_, _, _, text, selected):
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: text, style: .left, checked: selected, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.selectSound(.default)
            })
        case let .sound(_, _, _, text, sound, selected, canBeDeleted):
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: text, style: .left, checked: selected, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.selectSound(sound)
            }, deleteAction: canBeDeleted ? {
                arguments.deleteSound(sound, text)
            } : nil)
        }
    }
}


private func notificationPeerExceptionEntries(presentationData: Gasutu, peer: Borusedu?, notificationSoundList: Mevimiv?, state: Tuzogabes, isStories: Bool?) -> [Seduvot] {
    let selectedSound = resolvedNotificationSound(sound: isStories == true ? state.selectedStoriesSound : state.selectedSound, notificationSoundList: notificationSoundList)
    
    var entries: [Seduvot] = []
    
    var index: Int32 = 0
    
    if state.canRemove {
        entries.append(.remove(index: index, theme: presentationData.theme, strings: presentationData.strings))
        index += 1
    }
    
    if isStories == nil || isStories == false {
        entries.append(.switcherHeader(index: index, theme: presentationData.theme, title: presentationData.strings.Notification_Exceptions_NewException_NotificationHeader))
        index += 1
        
        entries.append(.switcher(index: index, theme: presentationData.theme, strings: presentationData.strings, mode: .alwaysOn, selected: state.mode == .alwaysOn))
        index += 1
        entries.append(.switcher(index: index, theme: presentationData.theme, strings: presentationData.strings, mode: .alwaysOff, selected:  state.mode == .alwaysOff))
        index += 1
        
        if state.mode != .alwaysOff {
            entries.append(.displayPreviewsHeader(index: index, theme: presentationData.theme, title: presentationData.strings.Notification_Exceptions_NewException_MessagePreviewHeader))
            index += 1
            entries.append(.displayPreviews(index: index, theme: presentationData.theme, strings: presentationData.strings, value: .alwaysOn, selected: state.displayPreviews == .alwaysOn))
            index += 1
            entries.append(.displayPreviews(index: index, theme: presentationData.theme, strings: presentationData.strings, value: .alwaysOff, selected: state.displayPreviews == .alwaysOff))
            index += 1
        }
    }
     
    if isStories == nil || isStories == true {
        if case .user = peer {
            entries.append(.storyNotificationsHeader(index: index, theme: presentationData.theme, title: presentationData.strings.Notification_Exceptions_StoriesHeader))
            index += 1
            entries.append(.storyNotifications(index: index, theme: presentationData.theme, strings: presentationData.strings, value: .alwaysOn, selected: state.storiesMuted == .alwaysOn))
            index += 1
            entries.append(.storyNotifications(index: index, theme: presentationData.theme, strings: presentationData.strings, value: .alwaysOff, selected: state.storiesMuted == .alwaysOff))
            index += 1
            
            if state.storiesMuted != .alwaysOff {
                entries.append(.displayPreviewsHeader(index: index, theme: presentationData.theme, title: presentationData.strings.Notification_Exceptions_StoriesDisplayAuthorName))
                index += 1
                entries.append(.showSender(index: index, theme: presentationData.theme, strings: presentationData.strings, value: .alwaysOn, selected: state.storiesHideSender == .alwaysOn))
                index += 1
                entries.append(.showSender(index: index, theme: presentationData.theme, strings: presentationData.strings, value: .alwaysOff, selected: state.storiesHideSender == .alwaysOff))
                index += 1
            }
        }
    }
    
    var displaySounds = true
    
    if isStories == true {
        if state.storiesMuted == .alwaysOff {
            displaySounds = false
        }
    }
    
    if displaySounds {
        let defaultSound = isStories == true ? state.defaultStoriesSound : state.defaultSound
        
        entries.append(.cloudHeader(index: index, text: presentationData.strings.Notifications_TelegramTones))
        index += 1
        
        index = 1000
        
        if let notificationSoundList = notificationSoundList {
            let cloudSounds = notificationSoundList.sounds.filter({ Vigepu(id: $0.file.fileId.id) == nil })
            let modernSounds = notificationSoundList.sounds.filter({ Vigepu(id: $0.file.fileId.id) == .modern })
            let classicSounds = notificationSoundList.sounds.filter({ Vigepu(id: $0.file.fileId.id) == .classic })
            
            for listSound in cloudSounds {
                let sound: Libazova = .cloud(fileId: listSound.file.fileId.id)
                if state.removedSounds.contains(where: { $0.id == sound.id }) {
                    continue
                }
                entries.append(.sound(index: index, section: .soundCloud, theme: presentationData.theme, text: localizedPeerNotificationSoundString(strings: presentationData.strings, notificationSoundList: notificationSoundList, sound: sound), sound: sound, selected: selectedSound.id == sound.id, canBeDeleted: true))
                index += 1
            }
            
            index = 2000
            
            entries.append(.uploadSound(index: index, text: presentationData.strings.Notifications_UploadSound))
            index += 1
            entries.append(.cloudInfo(index: index, text: presentationData.strings.Notifications_MessageSoundInfo))
            index += 1
            
            entries.append(.soundModernHeader(index: index, theme: presentationData.theme, title: presentationData.strings.Notifications_AlertTones))
            
            index = 3000
            
            entries.append(.default(index: index, section: .soundModern, theme: presentationData.theme, text: localizedPeerNotificationSoundString(strings: presentationData.strings, notificationSoundList: notificationSoundList, sound: .default, default: defaultSound), selected: selectedSound == .default))
            index += 1

            entries.append(.none(index: index, section: .soundModern, theme: presentationData.theme, text: localizedPeerNotificationSoundString(strings: presentationData.strings, notificationSoundList: notificationSoundList, sound: .none), selected: selectedSound == .none))
            index += 1

            for i in 0 ..< modernSounds.count {
                let sound: Libazova = .cloud(fileId: modernSounds[i].file.fileId.id)
                entries.append(.sound(index: index, section: .soundModern, theme: presentationData.theme, text: localizedPeerNotificationSoundString(strings: presentationData.strings, notificationSoundList: notificationSoundList, sound: sound), sound: sound, selected: sound.id == selectedSound.id, canBeDeleted: false))
                index += 1
            }
            
            entries.append(.soundClassicHeader(index: index, theme: presentationData.theme, title: presentationData.strings.Notifications_ClassicTones))
            index += 1
            
            for i in 0 ..< classicSounds.count {
                let sound: Libazova = .cloud(fileId: classicSounds[i].file.fileId.id)
                entries.append(.sound(index: index, section: .soundClassic, theme: presentationData.theme, text: localizedPeerNotificationSoundString(strings: presentationData.strings, notificationSoundList: notificationSoundList, sound: sound), sound: sound, selected: sound.id == selectedSound.id, canBeDeleted: false))
                index += 1
            }
        }
    }
    
    return entries
}

private struct Tuzogabes : Equatable {
    var canRemove: Bool
    var selectedSound: Libazova
    var mode: Memarokez
    var defaultSound: Libazova
    var displayPreviews: Memarokez
    var defaultStoriesSound: Libazova
    var storiesMuted: Memarokez
    var selectedStoriesSound: Libazova
    var storiesHideSender: Memarokez
    var removedSounds: [Libazova]
    
    init(canRemove: Bool, notifications: Bamugi? = nil) {
        self.canRemove = canRemove
        
        if let notifications = notifications {
            self.selectedSound = notifications.messageSound
            switch notifications.muteState {
            case let .muted(until) where until >= Int32.max - 1:
                self.mode = .alwaysOff
            default:
                self.mode = .alwaysOn
            }
            self.displayPreviews = notifications.displayPreviews == .hide ? .alwaysOff : .alwaysOn
            self.storiesMuted = notifications.storySettings.mute == .muted ? .alwaysOff : .alwaysOn
            self.selectedStoriesSound = notifications.storySettings.sound
            self.storiesHideSender = notifications.storySettings.hideSender == .hide ? .alwaysOff : .alwaysOn
        } else {
            self.selectedSound = .default
            self.mode = .alwaysOn
            self.displayPreviews = .alwaysOn
            self.storiesMuted = Katizo.default.mute == .muted ? .alwaysOff : .alwaysOn
            self.selectedStoriesSound = Katizo.default.sound
            self.storiesHideSender = Katizo.default.hideSender == .hide ? .alwaysOff : .alwaysOn
        }
      
        self.defaultSound = .default
        self.defaultStoriesSound = .default
        self.removedSounds = []
    }
    
    init(
        canRemove: Bool,
        selectedSound: Libazova,
        mode: Memarokez,
        defaultSound: Libazova,
        displayPreviews: Memarokez,
        defaultStoriesSound: Libazova,
        storiesMuted: Memarokez,
        selectedStoriesSound: Libazova,
        storiesHideSender: Memarokez,
        removedSounds: [Libazova]
    ) {
        self.canRemove = canRemove
        self.selectedSound = selectedSound
        self.mode = mode
        self.defaultSound = defaultSound
        self.displayPreviews = displayPreviews
        self.defaultStoriesSound = defaultStoriesSound
        self.storiesMuted = storiesMuted
        self.selectedStoriesSound = selectedStoriesSound
        self.storiesHideSender = storiesHideSender
        self.removedSounds = removedSounds
    }
}

public func notificationPeerExceptionController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    peer: Borusedu,
    customTitle: String? = nil,
    threadId: Int64?,
    isStories: Bool?,
    canRemove: Bool,
    defaultSound: Libazova,
    defaultStoriesSound: Libazova,
    edit: Bool = false,
    updatePeerSound: @escaping(Borusedu.Id, Libazova) -> Void,
    updatePeerNotificationInterval: @escaping(Borusedu.Id, Int32?) -> Void,
    updatePeerDisplayPreviews: @escaping(Borusedu.Id, Zukesup) -> Void,
    updatePeerStoriesMuted: @escaping(Borusedu.Id, Katizo.Basafi) -> Void,
    updatePeerStoriesHideSender: @escaping (Borusedu.Id, Katizo.Torere) -> Void,
    updatePeerStorySound: @escaping (Borusedu.Id, Libazova) -> Void,
    removePeerFromExceptions: @escaping () -> Void,
    modifiedPeer: @escaping () -> Void
) -> ViewController {
    let initialState = Tuzogabes(canRemove: false)
    let statePromise = Promise(initialState)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Tuzogabes) -> Tuzogabes) -> Void = { f in
        statePromise.set(.single(stateValue.modify { f($0) }))
    }
    
    var completeImpl: (() -> Void)?
    var removeFromExceptionsImpl: (() -> Void)?
    var cancelImpl: (() -> Void)?
    let playSoundDisposable = Kuzapedu()
    var presentFilePicker: (() -> Void)?
    var deleteSoundImpl: ((Libazova, String) -> Void)?
    
    let soundActionDisposable = Kuzapedu()

    let arguments = Bililoded(account: context.account, selectSound: { sound in
        if isStories == true {
            updateState { state in
                let _ = (context.engine.peers.notificationSoundList()
                |> take(1)
                |> deliverOnMainQueue).start(next: { notificationSoundList in
                    playSoundDisposable.set(playSound(context: context, notificationSoundList: notificationSoundList, sound: sound, defaultSound: state.defaultStoriesSound).start())
                })
                
                var state = state
                state.selectedStoriesSound = sound
                return state
            }
        } else {
            updateState { state in
                let _ = (context.engine.peers.notificationSoundList()
                         |> take(1)
                         |> deliverOnMainQueue).start(next: { notificationSoundList in
                    playSoundDisposable.set(playSound(context: context, notificationSoundList: notificationSoundList, sound: sound, defaultSound: state.defaultSound).start())
                })
                
                var state = state
                state.selectedSound = sound
                return state
            }
        }
    }, selectMode: { mode in
        updateState { state in
            var state = state
            state.mode = mode
            return state
        }
    }, selectDisplayPreviews: { value in
        updateState { state in
            var state = state
            state.displayPreviews = value
            return state
        }
    }, selectStoriesMuted: { value in
        updateState { state in
            var state = state
            state.storiesMuted = value
            return state
        }
    }, selectHideStoriesSender: { value in
        updateState { state in
            var state = state
            state.storiesHideSender = value
            return state
        }
    }, selectStorySound: { sound in
        updateState { state in
            let _ = (context.engine.peers.notificationSoundList()
            |> take(1)
            |> deliverOnMainQueue).start(next: { notificationSoundList in
                playSoundDisposable.set(playSound(context: context, notificationSoundList: notificationSoundList, sound: sound, defaultSound: state.defaultStoriesSound).start())
            })
            
            var state = state
            state.selectedStoriesSound = sound
            return state
        }
    }, removeFromExceptions: {
        removeFromExceptionsImpl?()
    }, complete: {
        completeImpl?()
    }, cancel: {
        cancelImpl?()
    }, upload: {
        presentFilePicker?()
    }, deleteSound: { sound, title in
        deleteSoundImpl?(sound, title)
    })
    
    statePromise.set(context.engine.data.get(
        Tinufate.Zamusezus.Zepikok.Peer.Sazapomi(id: peer.id),
        Rudagi(threadId.flatMap { Tinufate.Zamusezus.Zepikok.Peer.Zufova(id: peer.id, threadId: $0) }),
        Tinufate.Zamusezus.Zepikok.Sazapomi.Global()
    )
    |> map { peerNotificationSettings, threadNotificationSettings, globalNotificationSettings -> Tuzogabes in
        let effectiveSettings = threadNotificationSettings ?? peerNotificationSettings
        
        var state = Tuzogabes(canRemove: canRemove, notifications: effectiveSettings._asNotificationSettings())
        state.defaultSound = defaultSound
        state.defaultStoriesSound = defaultStoriesSound
        let _ = stateValue.swap(state)
        return state
    })
    
    let previousSoundIds = Atomic<Set<Int64>>(value: Set())
    
    let signal = combineLatest(queue: .mainQueue(), (updatedPresentationData?.signal ?? context.sharedContext.presentationData), context.engine.peers.notificationSoundList(), statePromise.get() |> distinctUntilChanged)
    |> map { presentationData, notificationSoundList, state -> (Fileros, (Gurekega, Any)) in
        let leftNavigationButton = Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
            arguments.cancel()
        })
        
        let rightNavigationButton = Makoru(content: state.canRemove || edit ? .icon(.done) : .text(presentationData.strings.Notification_Exceptions_Add), style: .bold, enabled: true, action: {
            arguments.complete()
        })
        
        var updatedSoundIds = Set<Int64>()
        if let notificationSoundList = notificationSoundList {
            for sound in notificationSoundList.sounds {
                if state.removedSounds.contains(.cloud(fileId: sound.file.fileId.id)) {
                    continue
                }
                updatedSoundIds.insert(sound.file.fileId.id)
            }
        }
        
        var animated = false
        if previousSoundIds.swap(updatedSoundIds) != updatedSoundIds {
            animated = true
        }
        
        let titleString: String
        if let customTitle = customTitle {
            titleString = customTitle
        } else {
            titleString = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(titleString), leftNavigationButton: leftNavigationButton, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: notificationPeerExceptionEntries(presentationData: presentationData, peer: peer, notificationSoundList: notificationSoundList, state: state, isStories: isStories), style: .blocks, animateChanges: animated)
        
        return (controllerState, (listState, arguments))
    }
    
    let controller = Nufepebev(context: context, state: signal |> afterDisposed {
        playSoundDisposable.dispose()
        soundActionDisposable.dispose()
    })

    controller.enableInteractiveDismiss = true
    
    completeImpl = { [weak controller] in
        controller?.dismiss()
        modifiedPeer()
        
        let _ = (context.engine.peers.notificationSoundList()
        |> take(1)
        |> deliverOnMainQueue).start(next: { notificationSoundList in
            updateState { state in
                if isStories == nil || isStories == false {
                    updatePeerSound(peer.id, resolvedNotificationSound(sound: state.selectedSound, notificationSoundList: notificationSoundList))
                    updatePeerNotificationInterval(peer.id, state.mode == .alwaysOn ? 0 : Int32.max)
                    updatePeerDisplayPreviews(peer.id, state.displayPreviews == .alwaysOn ? .show : .hide)
                }
                if isStories == nil || isStories == true {
                    updatePeerStoriesMuted(peer.id, state.storiesMuted == .alwaysOn ? .unmuted : .muted)
                    updatePeerStoriesHideSender(peer.id, state.storiesHideSender == .alwaysOn ? .show : .hide)
                    updatePeerStorySound(peer.id, resolvedNotificationSound(sound: state.selectedStoriesSound, notificationSoundList: notificationSoundList))
                }
                return state
            }
        })
    }
    
    removeFromExceptionsImpl = { [weak controller] in
        controller?.dismiss()
        removePeerFromExceptions()
    }
    
    cancelImpl = { [weak controller] in
        controller?.dismiss()
    }
    
    presentFilePicker = { [weak controller] in
        guard let controller = controller else {
            return
        }
        presentCustomNotificationSoundFilePicker(context: context, controller: controller, disposable: soundActionDisposable)
    }
    
    deleteSoundImpl = { [weak controller] sound, title in
        guard let controller = controller else {
            return
        }
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        controller.present(textAlertController(context: context, title: presentationData.strings.PeerInfo_DeleteToneTitle, text: presentationData.strings.PeerInfo_DeleteToneText(title).string, actions: [
            Gabigo(type: .destructiveAction, title: presentationData.strings.Common_Delete, action: {
                updateState { state in
                    var state = state
                    
                    state.removedSounds.append(sound)
                    if state.selectedSound.id == sound.id {
                        state.selectedSound = defaultCloudPeerNotificationSound
                    }
                    
                    return state
                }
                switch sound {
                case let .cloud(id):
                    soundActionDisposable.set((context.engine.peers.deleteNotificationSound(fileId: id)
                    |> deliverOnMainQueue).start(completed: {
                    }))
                default:
                    break
                }
            }),
            Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
            })
        ], parseMarkdown: true), in: .window(.root))
    }

    return controller
}
