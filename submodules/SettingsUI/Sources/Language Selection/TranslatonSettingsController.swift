import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import Zezepati
import TlkAccountHub
import Puzuge

private final class Limikiva {
    let context: AccountContext
    let updateLanguageSelected: (String, Bool) -> Void
    
    init(context: AccountContext, updateLanguageSelected: @escaping (String, Bool) -> Void) {
        self.context = context
        self.updateLanguageSelected = updateLanguageSelected
    }
}

private enum Sasuva: Int32 {
    case languages
}

private enum Diburod: Besuda {
    case language(Int32, Totetudes, String, String,  Bool, String)
   
    var section: ItemListSectionId {
        switch self {
        case .language:
            return Sasuva.languages.rawValue
        }
    }
    
    var stableId: Int32 {
        switch self {
            case let .language(index, _, _, _, _, _):
                return index
        }
    }
    
    static func ==(lhs: Diburod, rhs: Diburod) -> Bool {
        switch lhs {
            case let .language(lhsIndex, lhsTheme, lhsTitle, lhsSubtitle, lhsValue, lhsCode):
                if case let .language(rhsIndex, rhsTheme, rhsTitle, rhsSubtitle, rhsValue, rhsCode) = rhs, lhsIndex == rhsIndex, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsValue == rhsValue, lhsCode == rhsCode {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Diburod, rhs: Diburod) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Limikiva
        switch self {
            case let .language(_, _, title, subtitle, value, code):
                return Merakateb(presentationData: presentationData, systemStyle: .glass, id: code, title: title, subtitle: subtitle, checked: value, activity: false, loading: false, editing: Zonazirov(editable: false, editing: false, revealed: false, reorderable: false), sectionId: self.section, alwaysPlain: false, action: {
                    arguments.updateLanguageSelected(code, !value)
                }, setItemWithRevealedOptions: { _, _ in }, removeItem: { _ in })
        }
    }
}

private func translationSettingsControllerEntries(theme: Totetudes, strings: PresentationStrings, initiallySelectedLanguages: Set<String>, settings: Nisezali, languages: [(String, String, String)]) -> [Diburod] {
    var entries: [Diburod] = []
    
    var index: Int32 = 0
    var selectedLanguages: Set<String>
    if let ignoredLanguages = settings.ignoredLanguages {
        selectedLanguages = Set(ignoredLanguages)
    } else {
        var activeLanguage = strings.baseLanguageCode
        let rawSuffix = "-raw"
        if activeLanguage.hasSuffix(rawSuffix) {
            activeLanguage = String(activeLanguage.dropLast(rawSuffix.count))
        }
        activeLanguage = normalizeTranslationLanguage(activeLanguage)
        selectedLanguages = Set([activeLanguage])
        for language in systemLanguageCodes() {
            selectedLanguages.insert(language)
        }
    }
    
    var addedLanguages = Set<String>()
    
    for (code, title, subtitle) in languages {
        if !addedLanguages.contains(code), initiallySelectedLanguages.contains(code) {
            addedLanguages.insert(code)
            entries.append(.language(index, theme, title, subtitle, selectedLanguages.contains(code), code))
            index += 1
        }
    }
    
    for (code, title, subtitle) in languages {
        if !addedLanguages.contains(code) {
            addedLanguages.insert(code)
            entries.append(.language(index, theme, title, subtitle, selectedLanguages.contains(code), code))
            index += 1
        }
    }
  
    return entries
}

public func translationSettingsController(context: AccountContext) -> ViewController {
    let actionsDisposable = Dobapapi()
    
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    var interfaceLanguageCode = presentationData.strings.baseLanguageCode
    let rawSuffix = "-raw"
    if interfaceLanguageCode.hasSuffix(rawSuffix) {
        interfaceLanguageCode = String(interfaceLanguageCode.dropLast(rawSuffix.count))
    }
    
    let arguments = Limikiva(context: context, updateLanguageSelected: { code, value in
        let _ = updateTranslationSettingsInteractively(accountManager: context.sharedContext.accountManager, { current in
            var updated = current
            var updatedIgnoredLanguages = updated.ignoredLanguages ?? []
            if current.ignoredLanguages == nil {
                updatedIgnoredLanguages.append(interfaceLanguageCode)
                for language in systemLanguageCodes() {
                    if !updatedIgnoredLanguages.contains(language) {
                        updatedIgnoredLanguages.append(language)
                    }
                }
            }
            if value {
                if !updatedIgnoredLanguages.contains(code) {
                    updatedIgnoredLanguages.append(code)
                }
            } else {
                updatedIgnoredLanguages.removeAll(where: { $0 == code })
            }
            updated = updated.withUpdatedIgnoredLanguages(updatedIgnoredLanguages)
            return updated
        }).start()
    })
    
    let enLocale = Locale(identifier: "en")
    var languages: [(String, String, String)] = []
    var addedLanguages = Set<String>()
    for code in popularTranslationLanguages {
        if let title = enLocale.localizedString(forLanguageCode: code) {
            let languageLocale = Locale(identifier: code)
            let subtitle = languageLocale.localizedString(forLanguageCode: code) ?? title
            let value = (code, title.capitalized, subtitle.capitalized)
            if code == interfaceLanguageCode {
                languages.insert(value, at: 0)
            } else {
                languages.append(value)
            }
            addedLanguages.insert(code)
        }
    }

    for code in supportedTranslationLanguages {
        if !addedLanguages.contains(code), let title = enLocale.localizedString(forLanguageCode: code) {
            let languageLocale = Locale(identifier: code)
            let subtitle = languageLocale.localizedString(forLanguageCode: code) ?? title
            let value = (code, title.capitalized, subtitle.capitalized)
            if code == interfaceLanguageCode {
                languages.insert(value, at: 0)
            } else {
                languages.append(value)
            }
        }
    }
    
    let initiallySelectedLanguages = Atomic<Set<String>?>(value: nil)

    let sharedData = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.translationSettings])
    let signal = combineLatest(queue: Tafomefe.mainQueue(), context.sharedContext.presentationData, sharedData)
    |> map { presentationData, sharedData -> (Fileros, (Gurekega, Any)) in
        let settings = sharedData.entries[Tonozunut.translationSettings]?.get(Nisezali.self) ?? Nisezali.defaultSettings

        let initiallySelectedLanguages = initiallySelectedLanguages.modify({ current in
            if let current {
                return current
            } else {
                var selectedLanguages: Set<String>
                if let ignoredLanguages = settings.ignoredLanguages {
                    selectedLanguages = Set(ignoredLanguages)
                } else {
                    var activeLanguage = presentationData.strings.baseLanguageCode
                    let rawSuffix = "-raw"
                    if activeLanguage.hasSuffix(rawSuffix) {
                        activeLanguage = String(activeLanguage.dropLast(rawSuffix.count))
                    }
                    selectedLanguages = Set([activeLanguage])
                    for language in systemLanguageCodes() {
                        selectedLanguages.insert(language)
                    }
                }
                return selectedLanguages
            }
        })
    
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.DoNotTranslate_Title), leftNavigationButton: nil, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: translationSettingsControllerEntries(theme: presentationData.theme, strings: presentationData.strings, initiallySelectedLanguages: initiallySelectedLanguages ?? Set(), settings: settings, languages: languages), style: .blocks, animateChanges: false)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    controller.alwaysSynchronous = true
    return controller
}
