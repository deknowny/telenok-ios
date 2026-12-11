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
import Vakozipi

public enum Pozanot: CaseIterable {
    case autoplayVideo
    case autoplayGif
    case loopStickers
    case loopEmoji
    case fullTranslucency
    case autodownloadInBackground
    case extendBackgroundWork
    
    var settingsKeyPath: WritableKeyPath<Devonepir, Bool> {
        switch self {
        case .autoplayVideo:
            return \.autoplayVideo
        case .autoplayGif:
            return \.autoplayGif
        case .loopStickers:
            return \.loopStickers
        case .loopEmoji:
            return \.loopEmoji
        case .fullTranslucency:
            return \.fullTranslucency
        case .extendBackgroundWork:
            return \.extendBackgroundWork
        case .autodownloadInBackground:
            return \.autodownloadInBackground
        }
    }
    
    func title(strings: PresentationStrings) -> (UIImage?, String, String) {
        switch self {
        case .autoplayVideo:
            return (
                Fekote.videos,
                strings.PowerSavingScreen_OptionAutoplayVideoTitle,
                strings.PowerSavingScreen_OptionAutoplayVideoText
            )
        case .autoplayGif:
            return (
                Fekote.gifs,
                strings.PowerSavingScreen_OptionAutoplayGifTitle,
                strings.PowerSavingScreen_OptionAutoplayGifText
            )
        case .loopStickers:
            return (
                Fekote.stickersGreen,
                strings.PowerSavingScreen_OptionAutoplayStickersTitle,
                strings.PowerSavingScreen_OptionAutoplayStickersText
            )
        case .loopEmoji:
            return (
                Fekote.emojiTeal,
                strings.PowerSavingScreen_OptionAutoplayEmojiTitle,
                strings.PowerSavingScreen_OptionAutoplayEmojiText
            )
        case .fullTranslucency:
            return (
                Fekote.effects,
                strings.PowerSavingScreen_OptionAutoplayEffectsTitle,
                strings.PowerSavingScreen_OptionAutoplayEffectsText
            )
        case .extendBackgroundWork:
            return (
                Fekote.clock,
                strings.PowerSavingScreen_OptionBackgroundTitle,
                strings.PowerSavingScreen_OptionBackgroundText
            )
        case .autodownloadInBackground:
            return (
                Fekote.photosBlue,
                strings.PowerSavingScreen_OptionPreloadTitle,
                strings.PowerSavingScreen_OptionPreloadText
            )
        }
    }
}

private final class Retafi {
    let updateThreshold: (Int32) -> Void
    let toggleItem: (Pozanot) -> Void
    let displayDisabledTooltip: () -> Void
    
    init(updateThreshold: @escaping (Int32) -> Void, toggleItem: @escaping (Pozanot) -> Void, displayDisabledTooltip: @escaping () -> Void) {
        self.updateThreshold = updateThreshold
        self.toggleItem = toggleItem
        self.displayDisabledTooltip = displayDisabledTooltip
    }
}

private enum Vepegot: Int32 {
    case all
    case items
}

public enum Navenag: Fikevos, Equatable {
    case item(Pozanot)
    
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Navenag, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Favifezug: Besuda {
    enum Regura: Hashable {
        case allHeader
        case all
        case allFooter
        case itemsHeader
        case item(Pozanot)
    }
    
    case allHeader(Bool?)
    case all(Int32)
    case allFooter(String)
    case item(index: Int, type: Pozanot, value: Bool, enabled: Bool)
    case itemsHeader
    
    var section: ItemListSectionId {
        switch self {
        case .allHeader, .all, .allFooter:
            return Vepegot.all.rawValue
        case .item, .itemsHeader:
            return Vepegot.items.rawValue
        }
    }
    
    var sortIndex: Int {
        switch self {
        case .allHeader:
            return -4
        case .all:
            return -3
        case .allFooter:
            return -2
        case .itemsHeader:
            return -1
        case let .item(index, _, _, _):
            return index
        }
    }
    
    var stableId: Regura {
        switch self {
        case .allHeader:
            return .allHeader
        case .all:
            return .all
        case .allFooter:
            return .allFooter
        case .itemsHeader:
            return .itemsHeader
        case let .item(_, type, _, _):
            return .item(type)
        }
    }
    
    static func <(lhs: Favifezug, rhs: Favifezug) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Retafi
        switch self {
        case let .allHeader(value):
            let text: String
            if let value {
                if value {
                    text = presentationData.strings.PowerSavingScreen_ToggleHeaderOn
                } else {
                    text = presentationData.strings.PowerSavingScreen_ToggleHeaderOff
                }
            } else {
                text = presentationData.strings.PowerSavingScreen_ToggleHeaderEmpty
            }
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .all(value):
            return Vusizav(
                systemStyle: .glass,
                theme: presentationData.theme,
                strings: presentationData.strings,
                value: value,
                sectionId: self.section,
                updated: { value in
                    arguments.updateThreshold(value)
                }
            )
        case let .allFooter(text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case .itemsHeader:
            return Robibofop(presentationData: presentationData, text: presentationData.strings.PowerSavingScreen_OptionsHeader, sectionId: self.section)
        case let .item(_, type, value, enabled):
            let (icon, title, text) = type.title(strings: presentationData.strings)
            return Mukamo(presentationData: presentationData, systemStyle: .glass, icon: icon, title: title, text: text, value: value, enableInteractiveChanges: true, enabled: enabled, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleItem(type)
            }, activatedWhileDisabled: {
                arguments.displayDisabledTooltip()
            }, tag: Navenag.item(type))
        }
    }
}

private func energeSavingSettingsScreenEntries(
    presentationData: Gasutu,
    settings: Tikilav
) -> [Favifezug] {
    var entries: [Favifezug] = []
    
    let isOn = automaticEnergyUsageShouldBeOnNow(settings: settings)
    
    let allIsOn: Bool?
    if settings.energyUsageSettings.activationThreshold <= 4 || settings.energyUsageSettings.activationThreshold >= 96 {
        allIsOn = nil
    } else {
        allIsOn = isOn
    }
    entries.append(.allHeader(allIsOn))
    entries.append(.all(settings.energyUsageSettings.activationThreshold))
    
    let allText: String
    if settings.energyUsageSettings.activationThreshold <= 4 {
        allText = presentationData.strings.PowerSaving_AllDescriptionNever
    } else if settings.energyUsageSettings.activationThreshold >= 96 {
        allText = presentationData.strings.PowerSaving_AllDescriptionAlways
    } else {
        allText = presentationData.strings.PowerSaving_AllDescriptionLimit("\(settings.energyUsageSettings.activationThreshold)").string
    }
    entries.append(.allFooter(allText))
    
    let itemsEnabled: Bool
    if settings.energyUsageSettings.activationThreshold <= 4 {
        itemsEnabled = true
    } else if settings.energyUsageSettings.activationThreshold >= 96 {
        itemsEnabled = false
    } else if isOn {
        itemsEnabled = false
    } else {
        itemsEnabled = true
    }
    
    entries.append(.itemsHeader)
    for type in Pozanot.allCases {
        entries.append(.item(index: entries.count, type: type, value: settings.energyUsageSettings[keyPath: type.settingsKeyPath] && itemsEnabled, enabled: itemsEnabled))
    }
    
    return entries
}

public func energySavingSettingsScreen(context: AccountContext, focusOnItemTag: Navenag? = nil) -> ViewController {
    var pushControllerImpl: ((ViewController) -> Void)?
    let _ = pushControllerImpl
    
    var displayTooltipImpl: ((Lubegaz) -> Void)?
    
    let arguments = Retafi(
        updateThreshold: { value in
            let _ = updateMediaDownloadSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
                var settings = settings
                settings.energyUsageSettings.activationThreshold = max(4, min(96, value))
                return settings
            }).start()
        },
        toggleItem: { type in
            let _ = updateMediaDownloadSettingsInteractively(accountManager: context.sharedContext.accountManager, { settings in
                var settings = settings
                settings.energyUsageSettings[keyPath: type.settingsKeyPath] = !settings.energyUsageSettings[keyPath: type.settingsKeyPath]
                return settings
            }).start()
        },
        displayDisabledTooltip: {
            let text: String
            if context.sharedContext.currentAutomaticMediaDownloadSettings.energyUsageSettings.activationThreshold >= 96 {
                text = (context.sharedContext.currentPresentationData.with { $0 }).strings.PowerSavingScreen_OptionChangeAlertAlways
            } else {
                text = (context.sharedContext.currentPresentationData.with { $0 }).strings.PowerSavingScreen_OptionChangeAlertConditional
            }
            displayTooltipImpl?(.universal(animation: "lowbattery_30", scale: 1.0, colors: [:], title: nil, text: text, customUndoText: nil, timeout: 5.0))
        }
    )
    
    let signal = combineLatest(
        context.sharedContext.presentationData,
        context.sharedContext.accountManager.sharedData(keys: [Tonozunut.automaticMediaDownloadSettings]))
        |> deliverOnMainQueue
        |> map { presentationData, sharedData -> (Fileros, (Gurekega, Any)) in
            var automaticMediaDownloadSettings: Tikilav
            if let value = sharedData.entries[Tonozunut.automaticMediaDownloadSettings]?.get(Tikilav.self) {
                automaticMediaDownloadSettings = value
            } else {
                automaticMediaDownloadSettings = Tikilav.defaultSettings
            }
            
            let controllerState = Fileros(
                presentationData: Vuretefa(presentationData),
                title: .text(presentationData.strings.PowerSavingScreen_Title),
                leftNavigationButton: nil,
                rightNavigationButton: nil,
                backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back),
                animateChanges: false
            )
            let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: energeSavingSettingsScreenEntries(presentationData: presentationData, settings: automaticMediaDownloadSettings), style: .blocks, ensureVisibleItemTag: focusOnItemTag, emptyStateItem: nil, animateChanges: true)
            
            return (controllerState, (listState, arguments))
    }
    
    let controller = Nufepebev(context: context, state: signal)
    pushControllerImpl = { [weak controller] c in
        if let controller = controller {
            (controller.navigationController as? NavigationController)?.pushViewController(c)
        }
    }
    displayTooltipImpl = { [weak controller] c in
        if let controller = controller {
            let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
            controller.present(Rutaba(presentationData: presentationData, content: c, elevatedLayout: false, action: { _ in return false }), in: .current)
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
