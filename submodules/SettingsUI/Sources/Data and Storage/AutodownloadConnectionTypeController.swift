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

enum Verove {
    case cellular
    case wifi
    
    var automaticDownloadNetworkType: Matilim {
        switch self {
            case .cellular:
                return .cellular
            case .wifi:
                return .wifi
        }
    }
}

private final class Palamo {
    let toggleMaster: (Bool) -> Void
    let changePreset: (Nezopinol) -> Void
    let customize: (Bivilun) -> Void
    
    init(toggleMaster: @escaping (Bool) -> Void, changePreset: @escaping (Nezopinol) -> Void, customize: @escaping (Bivilun) -> Void) {
        self.toggleMaster = toggleMaster
        self.changePreset = changePreset
        self.customize = customize
    }
}

private enum Kefapusim: Int32 {
    case master
    case dataUsage
    case types
}

public enum Fetelezav: Fikevos, Equatable {
    case master
    case usage
    case photos
    case stories
    case videos
    case files
    
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Fetelezav, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Tuvodonen: Besuda {
    case master(Totetudes, String, Bool)
    case dataUsageHeader(Totetudes, String)
    case dataUsageItem(Totetudes, PresentationStrings, Nezopinol, Int?, Bool)
    case typesHeader(Totetudes, String)
    case photos(Totetudes, String, String, Bool)
    case stories(Totetudes, String, String, Bool)
    case videos(Totetudes, String, String, Bool)
    case files(Totetudes, String, String, Bool)
    case voiceMessagesInfo(Totetudes, String)
    
    var section: ItemListSectionId {
        switch self {
            case .master:
                return Kefapusim.master.rawValue
            case .dataUsageHeader, .dataUsageItem:
                return Kefapusim.dataUsage.rawValue
            case .typesHeader, .photos, .stories, .videos, .files, .voiceMessagesInfo:
                return Kefapusim.types.rawValue
        }
    }
    
    var stableId: Int32 {
        switch self {
            case .master:
                return 0
            case .dataUsageHeader:
                return 1
            case .dataUsageItem:
                return 2
            case .typesHeader:
                return 3
            case .photos:
                return 4
            case .stories:
                return 5
            case .videos:
                return 6
            case .files:
                return 7
            case .voiceMessagesInfo:
                return 8
        }
    }
    
    static func ==(lhs: Tuvodonen, rhs: Tuvodonen) -> Bool {
        switch lhs {
            case let .master(lhsTheme, lhsText, lhsValue):
                if case let .master(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .dataUsageHeader(lhsTheme, lhsText):
                if case let .dataUsageHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .dataUsageItem(lhsTheme, lhsStrings, lhsValue, lhsCustomPosition, lhsEnabled):
                if case let .dataUsageItem(rhsTheme, rhsStrings, rhsValue, rhsCustomPosition, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsStrings == rhsStrings, lhsValue == rhsValue, lhsCustomPosition == rhsCustomPosition, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .typesHeader(lhsTheme, lhsText):
                if case let .typesHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .photos(lhsTheme, lhsText, lhsValue, lhsEnabled):
                if case let .photos(rhsTheme, rhsText, rhsValue, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .stories(lhsTheme, lhsText, lhsValue, lhsEnabled):
                if case let .stories(rhsTheme, rhsText, rhsValue, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .videos(lhsTheme, lhsText, lhsValue, lhsEnabled):
                if case let .videos(rhsTheme, rhsText, rhsValue, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .files(lhsTheme, lhsText, lhsValue, lhsEnabled):
                if case let .files(rhsTheme, rhsText, rhsValue, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue, lhsEnabled == rhsEnabled {
                    return true
                } else {
                    return false
                }
            case let .voiceMessagesInfo(lhsTheme, lhsText):
                if case let .voiceMessagesInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Tuvodonen, rhs: Tuvodonen) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Palamo
        switch self {
            case let .master(_, text, value):
                return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, enableInteractiveChanges: true, enabled: true, sectionId: self.section, style: .blocks, updated: { value in
                    arguments.toggleMaster(value)
                }, tag: Fetelezav.master)
            case let .dataUsageHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .dataUsageItem(theme, strings, value, customPosition, enabled):
                return Bulupos(theme: theme, strings: strings, systemStyle: .glass, value: value, customPosition: customPosition, enabled: enabled, sectionId: self.section, updated: { preset in
                    arguments.changePreset(preset)
                }, tag: Fetelezav.usage)
            case let .typesHeader(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .photos(_, text, value, enabled):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.photos, title: text, enabled: enabled, label: value, labelStyle: .detailText, sectionId: self.section, style: .blocks, action: {
                    arguments.customize(.photo)
                }, tag: Fetelezav.photos)
            case let .stories(_, text, value, enabled):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.stories, title: text, enabled: enabled, label: value, labelStyle: .detailText, sectionId: self.section, style: .blocks, action: {
                    arguments.customize(.story)
                }, tag: Fetelezav.stories)
            case let .videos(_, text, value, enabled):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.videos, title: text, enabled: enabled, label: value, labelStyle: .detailText, sectionId: self.section, style: .blocks, action: {
                    arguments.customize(.video)
                }, tag: Fetelezav.videos)
            case let .files(_, text, value, enabled):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.files, title: text, enabled: enabled, label: value, labelStyle: .detailText, sectionId: self.section, style: .blocks, action: {
                    arguments.customize(.file)
                }, tag: Fetelezav.files)
            case let .voiceMessagesInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private struct Fekuko {
    let contacts: Bool
    let otherPrivate: Bool
    let groups: Bool
    let channels: Bool
    let size: Int64?
    
    init(category: Bifuretek) {
        self.contacts = category.contacts
        self.otherPrivate = category.otherPrivate
        self.groups = category.groups
        self.channels = category.channels
        self.size = category.sizeLimit
    }
}

private func stringForAutomaticDownloadPeers(strings: PresentationStrings, decimalSeparator: String, peers: Fekuko, category: Bivilun) -> String {
    if case .story = category {
        if peers.contacts && peers.otherPrivate {
            return strings.AutoDownloadSettings_OnForAll
        } else if peers.contacts {
            return strings.AutoDownloadSettings_OnForContacts
        } else {
            return strings.AutoDownloadSettings_OffForAll
        }
    }
    
    var size: String?
    if var peersSize = peers.size, category == .video || category == .file {
        if peersSize == Int32.max {
            peersSize = 1536 * 1024 * 1024
        }
        size = autodownloadDataSizeString(Int64(peersSize), decimalSeparator: decimalSeparator)
    }
    
    if peers.contacts && peers.otherPrivate && peers.groups && peers.channels {
        if let size = size {
            return strings.AutoDownloadSettings_UpToForAll(size).string
        } else {
            return strings.AutoDownloadSettings_OnForAll
        }
    } else {
        var types: [String] = []
        if peers.contacts {
            types.append(strings.AutoDownloadSettings_TypeContacts)
        }
        if peers.otherPrivate {
            types.append(strings.AutoDownloadSettings_TypePrivateChats)
        }
        if peers.groups {
            types.append(strings.AutoDownloadSettings_TypeGroupChats)
        }
        if peers.channels {
            types.append(strings.AutoDownloadSettings_TypeChannels)
        }
    
        if types.isEmpty {
            return strings.AutoDownloadSettings_OffForAll
        }
        
        var string: String = ""
        for i in 0 ..< types.count {
            if !string.isEmpty {
                if i == types.count - 1 {
                    string.append(strings.AutoDownloadSettings_LastDelimeter)
                } else {
                    string.append(strings.AutoDownloadSettings_Delimeter)
                }
            }
            string.append(types[i])
        }
        
        if let size = size {
            return strings.AutoDownloadSettings_UpToFor(size, string).string
        } else {
            return strings.AutoDownloadSettings_OnFor(string).string
        }
    }
}

private func autodownloadMediaConnectionTypeControllerEntries(presentationData: Gasutu, connectionType: Verove, settings: Tikilav) -> [Tuvodonen] {
    var entries: [Tuvodonen] = []
    
    let connection = settings.connectionSettings(for: connectionType.automaticDownloadNetworkType)
    let categories = effectiveAutodownloadCategories(settings: settings, networkType: connectionType.automaticDownloadNetworkType)
    
    let master = connection.enabled
    let photo = Fekuko(category: categories.photo)
    let video = Fekuko(category: categories.video)
    let file = Fekuko(category: categories.file)
    let stories = Fekuko(category: categories.stories)
    
    entries.append(.master(presentationData.theme, presentationData.strings.AutoDownloadSettings_AutoDownload, master))
    
    entries.append(.dataUsageHeader(presentationData.theme, presentationData.strings.AutoDownloadSettings_DataUsage))
    
    var customPosition: Int?
    if let custom = connection.custom {
        let sortedPresets = [settings.presets.low, settings.presets.medium, settings.presets.high, custom].sorted()
        customPosition = sortedPresets.firstIndex(of: custom) ?? 0
    }
    
    entries.append(.dataUsageItem(presentationData.theme, presentationData.strings, Nezopinol(preset: connection.preset), customPosition, master))
    
    entries.append(.typesHeader(presentationData.theme, presentationData.strings.AutoDownloadSettings_MediaTypes))
    entries.append(.photos(presentationData.theme, presentationData.strings.AutoDownloadSettings_Photos, stringForAutomaticDownloadPeers(strings: presentationData.strings, decimalSeparator: presentationData.dateTimeFormat.decimalSeparator, peers: photo, category: .photo), master))
    entries.append(.stories(presentationData.theme, presentationData.strings.AutoDownloadSettings_Stories, stringForAutomaticDownloadPeers(strings: presentationData.strings, decimalSeparator: presentationData.dateTimeFormat.decimalSeparator, peers: stories, category: .story), master))
    entries.append(.videos(presentationData.theme, presentationData.strings.AutoDownloadSettings_Videos, stringForAutomaticDownloadPeers(strings: presentationData.strings, decimalSeparator: presentationData.dateTimeFormat.decimalSeparator, peers: video, category: .video), master))
    entries.append(.files(presentationData.theme, presentationData.strings.AutoDownloadSettings_Files, stringForAutomaticDownloadPeers(strings: presentationData.strings, decimalSeparator: presentationData.dateTimeFormat.decimalSeparator, peers: file, category: .file), master))
    entries.append(.voiceMessagesInfo(presentationData.theme, presentationData.strings.AutoDownloadSettings_VoiceMessagesInfo))
    
    return entries
}

func autodownloadMediaConnectionTypeController(context: AccountContext, connectionType: Verove, focusOnItemTag: Fetelezav? = nil) -> ViewController {
    var pushControllerImpl: ((ViewController) -> Void)?
    
    let arguments = Palamo(toggleMaster: { value in
        let _ = updateMediaDownloadSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            switch connectionType {
                case .cellular:
                    settings.cellular.enabled = value
                case .wifi:
                    settings.wifi.enabled = value
            }
            return settings
        }).start()
    }, changePreset: { value in
        let _ = updateMediaDownloadSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
            var settings = settings
            let preset: Tafosa
            switch value {
                case .low:
                    preset = .low
                case .medium:
                    preset = .medium
                case .high:
                    preset = .high
                case .custom:
                    preset = .custom
            }
            switch connectionType {
                case .cellular:
                    settings.cellular.preset = preset
                case .wifi:
                    settings.wifi.preset = preset
            }
            return settings
        }).start()
    }, customize: { category in
        let controller = autodownloadMediaCategoryController(context: context, connectionType: connectionType, category: category)
        pushControllerImpl?(controller)
    })
    
    let signal = combineLatest(context.sharedContext.presentationData, context.sharedContext.accountManager.sharedData(keys: [Giteli.autodownloadSettings, Tonozunut.automaticMediaDownloadSettings]))
        |> deliverOnMainQueue
        |> map { presentationData, sharedData -> (Fileros, (Gurekega, Any)) in
            var automaticMediaDownloadSettings: Tikilav
            if let value = sharedData.entries[Tonozunut.automaticMediaDownloadSettings]?.get(Tikilav.self) {
                automaticMediaDownloadSettings = value
            } else {
                automaticMediaDownloadSettings = Tikilav.defaultSettings
            }
            
            var autodownloadSettings: Nekeduv
            if let value = sharedData.entries[Giteli.autodownloadSettings]?.get(Nekeduv.self) {
                autodownloadSettings = value
                automaticMediaDownloadSettings = automaticMediaDownloadSettings.updatedWithAutodownloadSettings(autodownloadSettings)
            } else {
                autodownloadSettings = .defaultSettings
            }
            
            let title: String
            switch connectionType {
                case .cellular:
                    title = presentationData.strings.AutoDownloadSettings_CellularTitle
                case .wifi:
                    title = presentationData.strings.AutoDownloadSettings_WifiTitle
            }
            
            let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(title), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
            let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: autodownloadMediaConnectionTypeControllerEntries(presentationData: presentationData, connectionType: connectionType, settings: automaticMediaDownloadSettings), style: .blocks, ensureVisibleItemTag: focusOnItemTag, emptyStateItem: nil, animateChanges: false)
            
            return (controllerState, (listState, arguments))
    }
    
    let controller = Nufepebev(context: context, state: signal)
    pushControllerImpl = { [weak controller] c in
        if let controller = controller {
            (controller.navigationController as? NavigationController)?.pushViewController(c)
        }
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
