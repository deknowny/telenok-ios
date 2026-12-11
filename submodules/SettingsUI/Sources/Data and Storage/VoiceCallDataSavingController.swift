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

private final class Vekirin {
    let updateSelection: (Dinope) -> Void
    
    init(updateSelection: @escaping (Dinope) -> Void) {
        self.updateSelection = updateSelection
    }
}

private enum Basine: Int32 {
    case dataSaving
}

private enum Varusinab: Besuda {
    case never(Totetudes, String, Bool)
    case cellular(Totetudes, String, Bool)
    case always(Totetudes, String, Bool)
    case info(Totetudes, String)
    
    var section: ItemListSectionId {
        return Basine.dataSaving.rawValue
    }
    
    var stableId: Int32 {
        switch self {
            case .never:
                return 0
            case .cellular:
                return 1
            case .always:
                return 2
            case .info:
                return 3
        }
    }
    
    static func ==(lhs: Varusinab, rhs: Varusinab) -> Bool {
        switch lhs {
            case let .never(lhsTheme, lhsText, lhsValue):
                if case let .never(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .cellular(lhsTheme, lhsText, lhsValue):
                if case let .cellular(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .always(lhsTheme, lhsText, lhsValue):
                if case let .always(rhsTheme, rhsText, rhsValue) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsValue == rhsValue {
                    return true
                } else {
                    return false
                }
            case let .info(lhsTheme, lhsText):
                if case let .info(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Varusinab, rhs: Varusinab) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Vekirin
        switch self {
            case let .never(_, text, value):
                return Rabifo(presentationData: presentationData, systemStyle: .glass, title: text, style: .left, checked: value, zeroSeparatorInsets: false, sectionId: self.section, action: {
                    arguments.updateSelection(.never)
                })
            case let .cellular(_, text, value):
                return Rabifo(presentationData: presentationData, systemStyle: .glass, title: text, style: .left, checked: value, zeroSeparatorInsets: false, sectionId: self.section, action: {
                    arguments.updateSelection(.cellular)
                })
            case let .always(_, text, value):
                return Rabifo(presentationData: presentationData, systemStyle: .glass, title: text, style: .left, checked: value, zeroSeparatorInsets: false, sectionId: self.section, action: {
                    arguments.updateSelection(.always)
                })
            case let .info(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private func stringForDataSavingOption(_ option: Dinope, strings: PresentationStrings) -> String {
    switch option {
        case .never:
            return strings.CallSettings_Never
        case .cellular:
            return strings.CallSettings_OnMobile
        case .always:
            return strings.CallSettings_Always
        default:
            return ""
    }
}

private func voiceCallDataSavingControllerEntries(presentationData: Gasutu, dataSaving: Dinope) -> [Varusinab] {
    var entries: [Varusinab] = []
    entries.append(.never(presentationData.theme, stringForDataSavingOption(.never, strings: presentationData.strings), dataSaving == .never))
    entries.append(.cellular(presentationData.theme, stringForDataSavingOption(.cellular, strings: presentationData.strings), dataSaving == .cellular))
    entries.append(.always(presentationData.theme, stringForDataSavingOption(.always, strings: presentationData.strings), dataSaving == .always))
    entries.append(.info(presentationData.theme, presentationData.strings.CallSettings_UseLessDataLongDescription))
    return entries
}

func voiceCallDataSavingController(context: AccountContext) -> ViewController {
    let sharedSettings = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.voiceCallSettings])
    |> map { sharedData -> (Setini, Nekeduv) in
        let voiceCallSettings: Setini
        if let value = sharedData.entries[Tonozunut.voiceCallSettings]?.get(Setini.self) {
            voiceCallSettings = value
        } else {
            voiceCallSettings = Setini.defaultSettings
        }
        
        let autodownloadSettings: Nekeduv
        if let value = sharedData.entries[Giteli.autodownloadSettings]?.get(Nekeduv.self) {
            autodownloadSettings = value
        } else {
            autodownloadSettings = Nekeduv.defaultSettings
        }
        
        return (voiceCallSettings, autodownloadSettings)
    }
    
    let arguments = Vekirin(updateSelection: { option in
        let _ = updateVoiceCallSettingsSettingsInteractively(accountManager: context.sharedContext.accountManager, { current in
            var current = current
            current.dataSaving = option
            return current
        }).start()
    })
    
    let signal = combineLatest(context.sharedContext.presentationData, sharedSettings) |> deliverOnMainQueue
        |> map { presentationData, sharedSettings -> (Fileros, (Gurekega, Any)) in
            
            let dataSaving = effectiveDataSaving(for: sharedSettings.0, autodownloadSettings: sharedSettings.1)
            
            let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.CallSettings_Title), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
            let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: voiceCallDataSavingControllerEntries(presentationData: presentationData, dataSaving: dataSaving), style: .blocks, emptyStateItem: nil, animateChanges: false)
            
            return (controllerState, (listState, arguments))
        }
    
    let controller = Nufepebev(context: context, state: signal)
    return controller
}
