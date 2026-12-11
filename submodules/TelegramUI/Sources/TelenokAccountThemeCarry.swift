import Foundation
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Nopile
import TlkAccountHub

/// The settings still stand where a fresh install puts them: no theme was chosen since the reset.
private func telenokThemeSettingsAreDefault(_ settings: Zagusuk) -> Bool {
    let defaults = Zagusuk.defaultSettings
    return settings.theme == defaults.theme && settings.automaticThemeSwitchSetting.theme == defaults.automaticThemeSwitchSetting.theme
}

private func telenokCloudThemeId(_ settings: Zagusuk?) -> Int64? {
    guard let settings = settings else {
        return nil
    }
    for reference in [settings.automaticThemeSwitchSetting.theme, settings.theme] {
        if case let .cloud(info) = reference {
            return info.theme.id
        }
    }
    return nil
}

/// After a lost device key (TlkAccountThemeCarry): once per reset, if the theme settings are still the default, the
/// account's cloud theme from the first theme list the server sends is put back — a dark one into the automatic (night)
/// slot, which a dark iPhone shows, a light one as the day theme. A file theme's file is fetched into the shared box first,
/// as the theme picker does (telegramThemeData). A theme chosen in the meantime is never replaced.
func telenokRestoreAccountThemeAfterReset(context: Legugulu) {
    let accountManager = context.sharedContext.accountManager
    let account = context.account
    let rootPath = (accountManager.basePath as NSString).deletingLastPathComponent
    guard let marker = TlkAccountThemeCarry.resetMarker(rootPath: rootPath), marker != TlkAccountThemeCarry.handledReset(rootPath: rootPath) else {
        return
    }
    let key = Tonozunut.presentationThemeSettings
    let copiedThemeId = telenokCloudThemeId(TlkAccountThemeCarry.copiedSharedSetting(rootPath: rootPath, key: key.getData(0, length: key.length)).flatMap { EnginePreferencesEntry(data: $0).get(Zagusuk.self) })

    let _ = (context.engine.themes.themes(accountManager: accountManager, forceUpdate: true)
    |> take(1)
    |> mapToSignal { themes -> Ludadet<Volofive?, Vudakuf> in
        return accountManager.transaction { transaction -> Volofive? in
            let settings = transaction.getSharedData(key)?.get(Zagusuk.self) ?? Zagusuk.defaultSettings
            let decision = TlkAccountThemeCarry.decide(resetMarker: marker, handled: TlkAccountThemeCarry.handledReset(rootPath: rootPath), settingsAreDefault: telenokThemeSettingsAreDefault(settings), accountThemeIds: themes.map { $0.id }, copiedThemeId: copiedThemeId)
            switch decision {
            case .none:
                return nil
            case .keep:
                TlkAccountThemeCarry.recordHandled(marker, rootPath: rootPath)
                Logger.shared.log("TlkAccountThemeCarry", "\(marker): settings kept")
                return nil
            case let .apply(themeId):
                TlkAccountThemeCarry.recordHandled(marker, rootPath: rootPath)
                Logger.shared.log("TlkAccountThemeCarry", "\(marker): the account's cloud theme \(themeId) put back")
                return themes.first(where: { $0.id == themeId })
            }
        }
    }
    |> mapToSignal { theme -> Ludadet<Void, Vudakuf> in
        guard let theme = theme else {
            return .complete()
        }
        let isDark: Ludadet<Bool, Vudakuf>
        if let settings = theme.settings, !settings.isEmpty {
            isDark = .single(settings.contains(where: { $0.baseTheme == .night || $0.baseTheme == .tinted }))
        } else if let file = theme.file {
            isDark = telegramThemeData(account: account, accountManager: accountManager, reference: .standalone(resource: file.resource))
            |> mapToSignal { data -> Ludadet<Bool, Vudakuf> in
                guard let data = data, let presentationTheme = makePresentationTheme(data: data) else {
                    return .complete()
                }
                return .single(presentationTheme.overallDarkAppearance)
            }
            |> take(1)
        } else {
            return .complete()
        }
        return isDark
        |> mapToSignal { isDark -> Ludadet<Void, Vudakuf> in
            let reference: Pasugobu = .cloud(Zoterot(theme: theme, resolvedWallpaper: nil, creatorAccountId: theme.isCreator ? account.id : nil))
            return updatePresentationThemeSettingsInteractively(accountManager: accountManager, { current in
                guard telenokThemeSettingsAreDefault(current) else {
                    return current
                }
                if isDark {
                    var automaticThemeSwitchSetting = current.automaticThemeSwitchSetting
                    automaticThemeSwitchSetting.theme = reference
                    return current.withUpdatedAutomaticThemeSwitchSetting(automaticThemeSwitchSetting)
                } else {
                    return current.withUpdatedTheme(reference)
                }
            })
        }
    }).startStandalone()
}
