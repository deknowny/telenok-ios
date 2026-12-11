import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Vibotez
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Tasemeka
import Vufosele
import Zezepati
import Selutitog
import Tebomoza

private struct Lilipusip: OptionSet {
    var rawValue: Int32
    
    init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    init(summaryTags: EnginePeerSummaryCounterTags) {
        var result = Lilipusip()
        if summaryTags.contains(.contact) {
            result.insert(.regularChatsAndGroups)
        }
        if summaryTags.contains(.channel) {
            result.insert(.channels)
        }
        self = result
    }
    
    func toSumaryTags() -> EnginePeerSummaryCounterTags {
        var result = EnginePeerSummaryCounterTags()
        if self.contains(.regularChatsAndGroups) {
            result.insert(.contact)
            result.insert(.nonContact)
            result.insert(.bot)
            result.insert(.group)
        }
        if self.contains(.channels) {
            result.insert(.channel)
        }
        return result
    }
    
    static let regularChatsAndGroups = Lilipusip(rawValue: 1 << 0)
    static let channels = Lilipusip(rawValue: 1 << 1)
}

private final class Noguganum {
    let context: AccountContext
    let presentController: (ViewController, Fefirob?) -> Void
    let pushController: (ViewController) -> Void
    let soundSelectionDisposable: Kuzapedu
    
    let authorizeNotifications: () -> Void
    let suppressWarning: () -> Void
    
    let openPeerCategory: (Vasotode) -> Void
    let openReactions: () -> Void
        
    let updateInAppSounds: (Bool) -> Void
    let updateInAppVibration: (Bool) -> Void
    let updateInAppPreviews: (Bool) -> Void
    
    let updateDisplayNameOnLockscreen: (Bool) -> Void
    let updateIncludeTag: (Lilipusip, Bool) -> Void
    let updateTotalUnreadCountCategory: (Bool) -> Void
    
    let updateJoinedNotifications: (Bool) -> Void
    
    let resetNotifications: () -> Void
        
    let openAppSettings: () -> Void
    
    let updateNotificationsFromAllAccounts: (Bool) -> Void
    
    init(context: AccountContext, presentController: @escaping (ViewController, Fefirob?) -> Void, pushController: @escaping(ViewController)->Void, soundSelectionDisposable: Kuzapedu, authorizeNotifications: @escaping () -> Void, suppressWarning: @escaping () -> Void, openPeerCategory: @escaping (Vasotode) -> Void, openReactions: @escaping () -> Void, updateInAppSounds: @escaping (Bool) -> Void, updateInAppVibration: @escaping (Bool) -> Void, updateInAppPreviews: @escaping (Bool) -> Void, updateDisplayNameOnLockscreen: @escaping (Bool) -> Void, updateIncludeTag: @escaping (Lilipusip, Bool) -> Void, updateTotalUnreadCountCategory: @escaping (Bool) -> Void, resetNotifications: @escaping () -> Void, openAppSettings: @escaping () -> Void, updateJoinedNotifications: @escaping (Bool) -> Void, updateNotificationsFromAllAccounts: @escaping (Bool) -> Void) {
        self.context = context
        self.presentController = presentController
        self.pushController = pushController
        self.soundSelectionDisposable = soundSelectionDisposable
        self.authorizeNotifications = authorizeNotifications
        self.suppressWarning = suppressWarning
        self.openPeerCategory = openPeerCategory
        self.openReactions = openReactions
        self.updateInAppSounds = updateInAppSounds
        self.updateInAppVibration = updateInAppVibration
        self.updateInAppPreviews = updateInAppPreviews
        self.updateDisplayNameOnLockscreen = updateDisplayNameOnLockscreen
        self.updateIncludeTag = updateIncludeTag
        self.updateTotalUnreadCountCategory = updateTotalUnreadCountCategory
        self.resetNotifications = resetNotifications
        self.openAppSettings = openAppSettings
        self.updateJoinedNotifications = updateJoinedNotifications
        self.updateNotificationsFromAllAccounts = updateNotificationsFromAllAccounts
    }
}

private enum Gitopug: Int32 {
    case accounts
    case permission
    case categories
    case inApp
    case displayNamesOnLockscreen
    case badge
    case joinedNotifications
    case reset
}

public enum Lasunato: Fikevos {
    case allAccounts
    case inAppSounds
    case inAppVibrate
    case inAppPreviews
    case displayNamesOnLockscreen
    case includeChannels
    case unreadCountCategory
    case joinedNotifications
    case reset
    
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Lasunato, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Gigego: Besuda {
    case accountsHeader(Totetudes, String)
    case allAccounts(Totetudes, String, Bool)
    case accountsInfo(Totetudes, String)
    
    case permissionInfo(Totetudes, String, String, Bool)
    case permissionEnable(Totetudes, String)
    
    case categoriesHeader(Totetudes, String)
    case privateChats(Totetudes, String, String, String)
    case groupChats(Totetudes, String, String, String)
    case channels(Totetudes, String, String, String)
    case stories(Totetudes, String, String, String)
    case reactions(Totetudes, String, String, String)
    
    case inAppHeader(Totetudes, String)
    case inAppSounds(Totetudes, String, Bool)
    case inAppVibrate(Totetudes, String, Bool)
    case inAppPreviews(Totetudes, String, Bool)
    
    case displayNamesOnLockscreen(Totetudes, String, Bool)
    case displayNamesOnLockscreenInfo(Totetudes, String)
    
    case badgeHeader(Totetudes, String)
    case includeChannels(Totetudes, String, Bool)
    case unreadCountCategory(Totetudes, String, Bool)
    case unreadCountCategoryInfo(Totetudes, String)
    
    case joinedNotifications(Totetudes, String, Bool)
    case joinedNotificationsInfo(Totetudes, String)
    
    case reset(Totetudes, String)
    case resetNotice(Totetudes, String)
    
    var section: ItemListSectionId {
        switch self {
            case .accountsHeader, .allAccounts, .accountsInfo:
                return Gitopug.accounts.rawValue
            case .permissionInfo, .permissionEnable:
                return Gitopug.permission.rawValue
            case .categoriesHeader, .privateChats, .groupChats, .channels, .stories, .reactions:
                return Gitopug.categories.rawValue
            case .inAppHeader, .inAppSounds, .inAppVibrate, .inAppPreviews:
                return Gitopug.inApp.rawValue
            case .displayNamesOnLockscreen, .displayNamesOnLockscreenInfo:
                return Gitopug.displayNamesOnLockscreen.rawValue
            case .badgeHeader, .includeChannels, .unreadCountCategory, .unreadCountCategoryInfo:
                return Gitopug.badge.rawValue
            case .joinedNotifications, .joinedNotificationsInfo:
                return Gitopug.joinedNotifications.rawValue
            case .reset, .resetNotice:
                return Gitopug.reset.rawValue
        }
    }
    
    var stableId: Int32 {
        switch self {
            case .accountsHeader:
                return 0
            case .allAccounts:
                return 1
            case .accountsInfo:
                return 2
            case .permissionInfo:
                return 3
            case .permissionEnable:
                return 4
            case .categoriesHeader:
                return 5
            case .privateChats:
                return 6
            case .groupChats:
                return 7
            case .channels:
                return 8
            case .stories:
                return 9
            case .reactions:
                return 10
            case .inAppHeader:
                return 14
            case .inAppSounds:
                return 15
            case .inAppVibrate:
                return 16
            case .inAppPreviews:
                return 17
            case .displayNamesOnLockscreen:
                return 18
            case .displayNamesOnLockscreenInfo:
                return 19
            case .badgeHeader:
                return 20
            case .includeChannels:
                return 21
            case .unreadCountCategory:
                return 22
            case .unreadCountCategoryInfo:
                return 23
            case .joinedNotifications:
                return 24
            case .joinedNotificationsInfo:
                return 25
            case .reset:
                return 26
            case .resetNotice:
                return 27
        }
    }
    
    var tag: Fikevos? {
        switch self {
            case .allAccounts:
                return Lasunato.allAccounts
            case .inAppSounds:
                return Lasunato.inAppSounds
            case .inAppVibrate:
                return Lasunato.inAppVibrate
            case .inAppPreviews:
                return Lasunato.inAppPreviews
            case .displayNamesOnLockscreen:
                return Lasunato.displayNamesOnLockscreen
            case .includeChannels:
                return Lasunato.includeChannels
            case .unreadCountCategory:
                return Lasunato.unreadCountCategory
            case .joinedNotifications:
                return Lasunato.joinedNotifications
            case .reset:
                return Lasunato.reset
            default:
                return nil
        }
    }
    
    static func ==(lhs: Gigego, rhs: Gigego) -> Bool {
        switch lhs {
            case let .accountsHeader(lhsTheme, lhsText):
                if case let .accountsHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .allAccounts(lhsTheme, lhsText, lhsValue):
                if case let .allAccounts(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .accountsInfo(lhsTheme, lhsText):
                if case let .accountsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .permissionInfo(lhsTheme, lhsTitle, lhsText, lhsSuppressed):
                if case let .permissionInfo(rhsTheme, rhsTitle, rhsText, rhsSuppressed) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsText == rhsText, lhsSuppressed == rhsSuppressed {
                    return true
                } else {
                    return false
            }
            case let .permissionEnable(lhsTheme, lhsText):
                if case let .permissionEnable(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .categoriesHeader(lhsTheme, lhsText):
                if case let .categoriesHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .privateChats(lhsTheme, lhsTitle, lhsSubtitle, lhsLabel):
                if case let .privateChats(rhsTheme, rhsTitle, rhsSubtitle, rhsLabel) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsLabel == rhsLabel {
                    return true
                } else {
                    return false
                }
            case let .groupChats(lhsTheme, lhsTitle, lhsSubtitle, lhsLabel):
                if case let .groupChats(rhsTheme, rhsTitle, rhsSubtitle, rhsLabel) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsLabel == rhsLabel {
                    return true
                } else {
                    return false
                }
            case let .channels(lhsTheme, lhsTitle, lhsSubtitle, lhsLabel):
                if case let .channels(rhsTheme, rhsTitle, rhsSubtitle, rhsLabel) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsLabel == rhsLabel {
                    return true
                } else {
                    return false
                }
            case let .stories(lhsTheme, lhsTitle, lhsSubtitle, lhsLabel):
                if case let .stories(rhsTheme, rhsTitle, rhsSubtitle, rhsLabel) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsLabel == rhsLabel {
                    return true
                } else {
                    return false
                }
            case let .reactions(lhsTheme, lhsTitle, lhsSubtitle, lhsLabel):
                if case let .reactions(rhsTheme, rhsTitle, rhsSubtitle, rhsLabel) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsLabel == rhsLabel {
                    return true
                } else {
                    return false
                }
            case let .inAppHeader(lhsTheme, lhsText):
                if case let .inAppHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .inAppSounds(lhsTheme, lhsText, lhsValue):
                if case let .inAppSounds(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .inAppVibrate(lhsTheme, lhsText, lhsValue):
                if case let .inAppVibrate(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .inAppPreviews(lhsTheme, lhsText, lhsValue):
                if case let .inAppPreviews(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .displayNamesOnLockscreen(lhsTheme, lhsText, lhsValue):
                if case let .displayNamesOnLockscreen(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .displayNamesOnLockscreenInfo(lhsTheme, lhsText):
                if case let .displayNamesOnLockscreenInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .badgeHeader(lhsTheme, lhsText):
                if case let .badgeHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .includeChannels(lhsTheme, lhsText, lhsValue):
                if case let .includeChannels(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .unreadCountCategory(lhsTheme, lhsText, lhsValue):
                if case let .unreadCountCategory(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .unreadCountCategoryInfo(lhsTheme, lhsText):
                if case let .unreadCountCategoryInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .joinedNotifications(lhsTheme, lhsText, lhsValue):
                if case let .joinedNotifications(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .joinedNotificationsInfo(lhsTheme, lhsText):
                if case let .joinedNotificationsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .reset(lhsTheme, lhsText):
                if case let .reset(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .resetNotice(lhsTheme, lhsText):
                if case let .resetNotice(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Gigego, rhs: Gigego) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Noguganum
        switch self {
            case let .accountsHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .allAccounts(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                    arguments.updateNotificationsFromAllAccounts(updatedValue)
                }, tag: self.tag)
            case let .accountsInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .permissionInfo(_, title, text, suppressed):
                return Melutugob(presentationData: presentationData, systemStyle: .glass, title: title, text: .plain(text), style: .blocks, sectionId: self.section, closeAction: suppressed ? nil : {
                    arguments.suppressWarning()
                })
            case let .permissionEnable(_, text):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                    arguments.authorizeNotifications()
                })
            case let .categoriesHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .privateChats(_, title, subtitle, label):
                return Zovopon(presentationData: presentationData, systemStyle: .glass, icon: Fekote.privateChats, title: title, subtitle: subtitle, label: label, sectionId: self.section, style: .blocks, action: {
                    arguments.openPeerCategory(.privateChat)
                })
            case let .groupChats(_, title, subtitle, label):
                return Zovopon(presentationData: presentationData, systemStyle: .glass, icon: Fekote.groups, title: title, subtitle: subtitle, label: label, sectionId: self.section, style: .blocks, action: {
                    arguments.openPeerCategory(.group)
                })
            case let .channels(_, title, subtitle, label):
                return Zovopon(presentationData: presentationData, systemStyle: .glass, icon: Fekote.channels, title: title, subtitle: subtitle, label: label, sectionId: self.section, style: .blocks, action: {
                    arguments.openPeerCategory(.channel)
                })
            case let .stories(_, title, subtitle, label):
                return Zovopon(presentationData: presentationData, systemStyle: .glass, icon: Fekote.stories, title: title, subtitle: subtitle, label: label, sectionId: self.section, style: .blocks, action: {
                    arguments.openPeerCategory(.stories)
                })
            case let .reactions(_, title, subtitle, label):
                return Zovopon(presentationData: presentationData, systemStyle: .glass, icon: Fekote.reactions, title: title, subtitle: subtitle, label: label, sectionId: self.section, style: .blocks, action: {
                    arguments.openReactions()
                })
            case let .inAppHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .inAppSounds(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                    arguments.updateInAppSounds(updatedValue)
                }, tag: self.tag)
            case let .inAppVibrate(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                    arguments.updateInAppVibration(updatedValue)
                }, tag: self.tag)
            case let .inAppPreviews(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                    arguments.updateInAppPreviews(updatedValue)
                }, tag: self.tag)
            case let .displayNamesOnLockscreen(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                    arguments.updateDisplayNameOnLockscreen(updatedValue)
                }, tag: self.tag)
            case let .displayNamesOnLockscreenInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .markdown(text.replacingOccurrences(of: "]", with: "]()")), sectionId: self.section, linkAction: { _ in
                    arguments.openAppSettings()
                })
            case let .badgeHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .includeChannels(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                    arguments.updateIncludeTag(.channels, updatedValue)
                }, tag: self.tag)
            case let .unreadCountCategory(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                    arguments.updateTotalUnreadCountCategory(updatedValue)
                }, tag: self.tag)
            case let .unreadCountCategoryInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .joinedNotifications(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                    arguments.updateJoinedNotifications(updatedValue)
                }, tag: self.tag)
            case let .joinedNotificationsInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .reset(_, text):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                    arguments.resetNotifications()
                }, tag: self.tag)
            case let .resetNotice(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private func filteredGlobalSound(_ sound: Libazova) -> Libazova {
    if case .default = sound {
        return defaultCloudPeerNotificationSound
    } else {
        return sound
    }
}

private func notificationsAndSoundsEntries(authorizationStatus: Tunaba, warningSuppressed: Bool, globalSettings: Sisazi, inAppSettings: Sadovaso, exceptions: (users: Turakod, groups: Turakod, channels: Turakod, stories: Turakod), presentationData: Gasutu, hasMoreThanOneAccount: Bool) -> [Gigego] {
    var entries: [Gigego] = []
    
    if hasMoreThanOneAccount {
        entries.append(.accountsHeader(presentationData.theme, presentationData.strings.NotificationSettings_ShowNotificationsFromAccountsSection))
        entries.append(.allAccounts(presentationData.theme, presentationData.strings.NotificationSettings_ShowNotificationsAllAccounts, inAppSettings.displayNotificationsFromAllAccounts))
        entries.append(.accountsInfo(presentationData.theme, inAppSettings.displayNotificationsFromAllAccounts ? presentationData.strings.NotificationSettings_ShowNotificationsAllAccountsInfoOn : presentationData.strings.NotificationSettings_ShowNotificationsAllAccountsInfoOff))
    }
    
    let title: String
    let text: String
    if case .unreachable = authorizationStatus {
        title = presentationData.strings.Notifications_PermissionsUnreachableTitle
        text = presentationData.strings.Notifications_PermissionsUnreachableText
    } else {
        title = presentationData.strings.Notifications_PermissionsTitle
        text = presentationData.strings.Notifications_PermissionsText
    }

    switch (authorizationStatus, warningSuppressed) {
        case (.denied, _):
            entries.append(.permissionInfo(presentationData.theme, title, text, true))
            entries.append(.permissionEnable(presentationData.theme, presentationData.strings.Notifications_PermissionsAllowInSettings))
        case (.unreachable, false):
            entries.append(.permissionInfo(presentationData.theme, title, text, false))
            entries.append(.permissionEnable(presentationData.theme, presentationData.strings.Notifications_PermissionsOpenSettings))
        case (.notDetermined, _):
            entries.append(.permissionInfo(presentationData.theme, title, text, true))
            entries.append(.permissionEnable(presentationData.theme, presentationData.strings.Notifications_PermissionsAllow))
        default:
            break
    }
    
    entries.append(.categoriesHeader(presentationData.theme, presentationData.strings.Notifications_MessageNotifications.uppercased()))
    entries.append(.privateChats(presentationData.theme, presentationData.strings.Notifications_PrivateChats, !exceptions.users.isEmpty ? presentationData.strings.Notifications_CategoryExceptions(Int32(exceptions.users.peerIds.count)) : "", globalSettings.privateChats.enabled ? presentationData.strings.Notifications_On : presentationData.strings.Notifications_Off))
    entries.append(.groupChats(presentationData.theme, presentationData.strings.Notifications_GroupChats, !exceptions.groups.isEmpty ? presentationData.strings.Notifications_CategoryExceptions(Int32(exceptions.groups.peerIds.count)) : "", globalSettings.groupChats.enabled ? presentationData.strings.Notifications_On : presentationData.strings.Notifications_Off))
    entries.append(.channels(presentationData.theme, presentationData.strings.Notifications_Channels, !exceptions.channels.isEmpty ? presentationData.strings.Notifications_CategoryExceptions(Int32(exceptions.channels.peerIds.count)) : "", globalSettings.channels.enabled ? presentationData.strings.Notifications_On : presentationData.strings.Notifications_Off))
    
    let storiesValue: String
    switch globalSettings.privateChats.storySettings.mute {
    case .default:
        storiesValue = presentationData.strings.Notifications_TopChats
    case .muted:
        storiesValue = presentationData.strings.Notifications_Off
    case .unmuted:
        storiesValue = presentationData.strings.Notifications_On
    }
    
    entries.append(.stories(presentationData.theme, presentationData.strings.Notifications_Stories, !exceptions.stories.isEmpty ? presentationData.strings.Notifications_CategoryExceptions(Int32(exceptions.stories.peerIds.count)) : "", storiesValue))
    
    var reactionsValue: String = ""
    var hasReactionNotifications = false
    switch globalSettings.reactionSettings.messages {
    case .nobody:
        break
    default:
        if !reactionsValue.isEmpty {
            reactionsValue.append(", ")
        }
        hasReactionNotifications = true
        reactionsValue.append(presentationData.strings.Notifications_Reactions_SubtitleMessages)
    }
    switch globalSettings.reactionSettings.stories {
    case .nobody:
        break
    default:
        if !reactionsValue.isEmpty {
            reactionsValue.append(", ")
        }
        hasReactionNotifications = true
        reactionsValue.append(presentationData.strings.Notifications_Reactions_SubtitleStories)
    }
    entries.append(.reactions(presentationData.theme, presentationData.strings.Notifications_Reactions, reactionsValue, hasReactionNotifications ? presentationData.strings.Notifications_On : presentationData.strings.Notifications_Off))
    
    entries.append(.inAppHeader(presentationData.theme, presentationData.strings.Notifications_InAppNotifications.uppercased()))
    entries.append(.inAppSounds(presentationData.theme, presentationData.strings.Notifications_InAppNotificationsSounds, inAppSettings.playSounds))
    entries.append(.inAppVibrate(presentationData.theme, presentationData.strings.Notifications_InAppNotificationsVibrate, inAppSettings.vibrate))
    entries.append(.inAppPreviews(presentationData.theme, presentationData.strings.Notifications_InAppNotificationsPreview, inAppSettings.displayPreviews))
    
    entries.append(.displayNamesOnLockscreen(presentationData.theme, presentationData.strings.Notifications_DisplayNamesOnLockScreen, inAppSettings.displayNameOnLockscreen))
    entries.append(.displayNamesOnLockscreenInfo(presentationData.theme, presentationData.strings.Notifications_DisplayNamesOnLockScreenInfoWithLink))
    
    entries.append(.badgeHeader(presentationData.theme, presentationData.strings.Notifications_Badge.uppercased()))
    
    let counterTagSettings = Lilipusip(summaryTags: inAppSettings.totalUnreadCountIncludeTags)
    
    entries.append(.includeChannels(presentationData.theme, presentationData.strings.Notifications_Badge_IncludeChannels, counterTagSettings.contains(.channels)))
    entries.append(.unreadCountCategory(presentationData.theme, presentationData.strings.Notifications_Badge_CountUnreadMessages, inAppSettings.totalUnreadCountDisplayCategory == .messages))
    entries.append(.unreadCountCategoryInfo(presentationData.theme, inAppSettings.totalUnreadCountDisplayCategory == .chats ? presentationData.strings.Notifications_Badge_CountUnreadMessages_InfoOff : presentationData.strings.Notifications_Badge_CountUnreadMessages_InfoOn))
    entries.append(.joinedNotifications(presentationData.theme, presentationData.strings.NotificationSettings_ContactJoined, globalSettings.contactsJoined))
    entries.append(.joinedNotificationsInfo(presentationData.theme, presentationData.strings.NotificationSettings_ContactJoinedInfo))
    
    entries.append(.reset(presentationData.theme, presentationData.strings.Notifications_ResetAllNotifications))
    entries.append(.resetNotice(presentationData.theme, presentationData.strings.Notifications_ResetAllNotificationsHelp))
    
    return entries
}

public func notificationsAndSoundsController(context: AccountContext, exceptionsList: Favede?, focusOnItemTag: Lasunato? = nil) -> ViewController {
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    
    let notificationExceptions: Promise<(users: Turakod, groups: Turakod, channels: Turakod, stories: Turakod)> = Promise()
    
    let updateNotificationExceptions:((users: Turakod, groups: Turakod, channels: Turakod, stories: Turakod)) -> Void = { value in
        notificationExceptions.set(.single(value))
    }
    
    let arguments = Noguganum(context: context, presentController: { controller, arguments in
        presentControllerImpl?(controller, arguments)
    }, pushController: { controller in
        pushControllerImpl?(controller)
    }, soundSelectionDisposable: Kuzapedu(), authorizeNotifications: {
        let _ = (DeviceAccess.authorizationStatus(applicationInForeground: context.sharedContext.applicationBindings.applicationInForeground, subject: .notifications)
        |> take(1)
        |> deliverOnMainQueue).start(next: { status in
            switch status {
                case .notDetermined:
                    DeviceAccess.authorizeAccess(to: .notifications, registerForNotifications: { result in
                        context.sharedContext.applicationBindings.registerForNotifications(result)
                    })
                case .denied, .restricted:
                    context.sharedContext.applicationBindings.openSettings()
                case .unreachable:
                    Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .notifications, value: Int32(Date().timeIntervalSince1970))
                    context.sharedContext.applicationBindings.openSettings()
                default:
                    break
            }
        })
    }, suppressWarning: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        presentControllerImpl?(textAlertController(context: context, title: presentationData.strings.Notifications_PermissionsSuppressWarningTitle, text: presentationData.strings.Notifications_PermissionsSuppressWarningText, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Notifications_PermissionsKeepDisabled, action: {
            Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .notifications, value: Int32(Date().timeIntervalSince1970))
        }), Gabigo(type: .defaultAction, title: presentationData.strings.Notifications_PermissionsEnable, action: {
            context.sharedContext.applicationBindings.openSettings()
        })]), nil)
    }, openPeerCategory: { category in
        _ = (notificationExceptions.get() |> take(1) |> deliverOnMainQueue).start(next: { (users, groups, channels, stories) in
            let mode: Turakod
            switch category {
                case .privateChat:
                    mode = users
                case .group:
                    mode = groups
                case .channel:
                    mode = channels
                case .stories:
                    mode = stories
            }
            pushControllerImpl?(notificationsPeerCategoryController(context: context, category: category, mode: mode, updatedMode: { mode in
                _ = (notificationExceptions.get() |> take(1) |> deliverOnMainQueue).start(next: { (users, groups, channels, stories) in
                    switch mode {
                        case .users:
                            updateNotificationExceptions((mode, groups, channels, stories))
                        case .groups:
                            updateNotificationExceptions((users, mode, channels, stories))
                        case .channels:
                            updateNotificationExceptions((users, groups, mode, stories))
                        case .stories:
                            updateNotificationExceptions((users, groups, channels, mode))
                    }
                })
            }, focusOnItemTag: nil))
        })
    }, openReactions: {
        pushControllerImpl?(reactionNotificationSettingsController(
            context: context
        ))
    }, updateInAppSounds: { value in
        let _ = updateInAppNotificationSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            settings.playSounds = value
            return settings
        }).start()
    }, updateInAppVibration: { value in
        let _ = updateInAppNotificationSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            settings.vibrate = value
            return settings
        }).start()
    }, updateInAppPreviews: { value in
        let _ = updateInAppNotificationSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            settings.displayPreviews = value
            return settings
        }).start()
    }, updateDisplayNameOnLockscreen: { value in
        let _ = updateInAppNotificationSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            settings.displayNameOnLockscreen = value
            return settings
        }).start()
    }, updateIncludeTag: { tag, value in
        let _ = updateInAppNotificationSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var currentSettings = Lilipusip(summaryTags: settings.totalUnreadCountIncludeTags)
            if !value {
                currentSettings.remove(tag)
            } else {
                currentSettings.insert(tag)
            }
            var settings = settings
            settings.totalUnreadCountIncludeTags = currentSettings.toSumaryTags()
            return settings
        }).start()
    }, updateTotalUnreadCountCategory: { value in
        let _ = updateInAppNotificationSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            settings.totalUnreadCountDisplayCategory = value ? .messages : .chats
            return settings
        }).start()
    }, resetNotifications: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = Fipabumam(
            context: context,
            configuration: Fipabumam.Configuration(actionAlignment: .vertical),
            text: presentationData.strings.Notifications_ResetAllNotificationsText,
            actions: [
                .init(title: presentationData.strings.Notifications_Reset, type: .defaultDestructive, action: {
                    let modifyPeers = context.engine.peers.resetAllPeerNotificationSettings()
                    let updateGlobal = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { _ in
                        return Sisazi.defaultSettings
                    })
                    let reset = resetPeerNotificationSettings(network: context.account.network)
                    let signal = combineLatest(modifyPeers, updateGlobal, reset)
                    let _ = signal.start()
                }),
                .init(title: presentationData.strings.Common_Cancel)
            ]
        )
        presentControllerImpl?(controller, nil)
    }, openAppSettings: {
        context.sharedContext.applicationBindings.openSettings()
    }, updateJoinedNotifications: { value in
        let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
            var settings = settings
            settings.contactsJoined = value
            return settings
        }).start()
    }, updateNotificationsFromAllAccounts: { value in
        let _ = updateInAppNotificationSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            settings.displayNotificationsFromAllAccounts = value
            return settings
        }).start()
    })
    
    let sharedData = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.inAppNotificationSettings])
    let preferences = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.globalNotifications))
    
    let exceptionsSignal = Ludadet<Favede?, Vudakuf>.single(exceptionsList) |> then(context.engine.peers.notificationExceptionsList() |> map(Optional.init))
    
    let defaultStorySettings = Katizo.default
    
    notificationExceptions.set(exceptionsSignal |> map { list -> (Turakod, Turakod, Turakod, Turakod) in
        var users:[Borusedu.Id : Vudosili] = [:]
        var groups: [Borusedu.Id : Vudosili] = [:]
        var channels: [Borusedu.Id : Vudosili] = [:]
        var stories: [Borusedu.Id : Vudosili] = [:]
        if let list = list {
            for (key, value) in list.settings {
                if let peer = list.peers[key], !peer.debugDisplayTitle.isEmpty, peer.id != context.account.peerId {
                    if value.storySettings != defaultStorySettings {
                        stories[key] = Vudosili(settings: value, peer: peer)
                    }
                    
                    switch value.muteState {
                    case .default:
                        switch value.messageSound {
                        case .default:
                            break
                        default:
                            switch key.namespace {
                            case Namespaces.Peer.CloudUser:
                                users[key] = Vudosili(settings: value, peer: peer)
                            default:
                                if case let .channel(peer) = peer, case .broadcast = peer.info {
                                    channels[key] = Vudosili(settings: value, peer: .channel(peer))
                                } else {
                                    groups[key] = Vudosili(settings: value, peer: peer)
                                }
                            }
                        }
                    default:
                        switch key.namespace {
                        case Namespaces.Peer.CloudUser:
                            users[key] = Vudosili(settings: value, peer: peer)
                        default:
                            if case let .channel(peer) = peer, case .broadcast = peer.info {
                                channels[key] = Vudosili(settings: value, peer: .channel(peer))
                            } else {
                                groups[key] = Vudosili(settings: value, peer: peer)
                            }
                        }
                    }
                }
            }
        }
        
        return (.users(users), .groups(groups), .channels(channels), .stories(stories))
    })
    
    let notificationsWarningSuppressed = Promise<Bool>(true)
    if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
        notificationsWarningSuppressed.set(.single(true)
        |> then(
            context.sharedContext.accountManager.noticeEntry(key: Dazosotig.permissionWarningKey(permission: .notifications)!)
            |> map { noticeView -> Bool in
                let timestamp = noticeView.value.flatMap({ Dazosotig.getTimestampValue($0) })
                if let timestamp = timestamp, timestamp > 0 {
                    return true
                } else {
                    return false
                }
            }))
    }
    
    let hasMoreThanOneAccount = context.sharedContext.activeAccountContexts
    |> map { _, contexts, _ -> Bool in
        return contexts.count > 1
    }
    |> distinctUntilChanged
    
    let signal = combineLatest(context.sharedContext.presentationData, sharedData, preferences, notificationExceptions.get(), DeviceAccess.authorizationStatus(applicationInForeground: context.sharedContext.applicationBindings.applicationInForeground, subject: .notifications), notificationsWarningSuppressed.get(), hasMoreThanOneAccount)
        |> map { presentationData, sharedData, view, exceptions, authorizationStatus, warningSuppressed, hasMoreThanOneAccount -> (Fileros, (Gurekega, Any)) in
            
            let viewSettings: Sisazi
            if let settings = view?.get(Lonoras.self) {
                viewSettings = settings.effective
            } else {
                viewSettings = Sisazi.defaultSettings
            }
            
            let inAppSettings: Sadovaso
            if let settings = sharedData.entries[Tonozunut.inAppNotificationSettings]?.get(Sadovaso.self) {
                inAppSettings = settings
            } else {
                inAppSettings = Sadovaso.defaultSettings
            }
            
            let entries = notificationsAndSoundsEntries(authorizationStatus: authorizationStatus, warningSuppressed: warningSuppressed, globalSettings: viewSettings, inAppSettings: inAppSettings, exceptions: exceptions, presentationData: presentationData, hasMoreThanOneAccount: hasMoreThanOneAccount)
            
            var index = 0
            var scrollToItem: Gevubuf?
            if let focusOnItemTag = focusOnItemTag {
                for entry in entries {
                    if entry.tag?.isEqual(to: focusOnItemTag) ?? false {
                        scrollToItem = Gevubuf(index: index, position: .top(0.0), animated: false, curve: .Default(duration: 0.0), directionHint: .Up)
                    }
                    index += 1
                }
            }
            
            let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.Notifications_Title), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
            let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: entries, style: .blocks, ensureVisibleItemTag: focusOnItemTag, initialScrollToItem: scrollToItem)
            
            return (controllerState, (listState, arguments))
    }
    
    let controller = Nufepebev(context: context, state: signal)
    presentControllerImpl = { [weak controller] c, a in
        controller?.present(c, in: .window(.root), with: a)
    }
    pushControllerImpl = { [weak controller] c in
        (controller?.navigationController as? NavigationController)?.pushViewController(c)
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
