import Foundation
import TlkReactive
import TlkVault
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import TlkCanvas

/// The live members are the ones `ChatTextInputPanelNode` actually reads. Everything else lives in
/// `HarnessSharedAccountContext+Generated.swift` and traps. See the design doc §4.1 for the table
/// of read sites.
public final class HarnessSharedAccountContext: Luzilu {
    private let settings: HarnessSettings
    private let accountManagerValue: Dagotudol<Pezivosos>
    private let presentationDataValue: Atomic<Gasutu>
    private let chatSettingsValue: Atomic<Kerila>
    private let applicationBindingsValue: Topaga

    public init(settings: HarnessSettings, accountManager: Dagotudol<Pezivosos>) {
        self.settings = settings
        self.accountManagerValue = accountManager
        var presentationData = defaultPresentationData()
        if settings.useDarkTheme {
            presentationData = presentationData.withUpdated(theme: defaultDarkPresentationTheme)
        }
        if settings.fontSize != presentationData.chatFontSize {
            let p = presentationData
            presentationData = Gasutu(strings: p.strings, theme: p.theme, autoNightModeTriggered: p.autoNightModeTriggered, chatWallpaper: p.chatWallpaper, chatFontSize: settings.fontSize, chatBubbleCorners: p.chatBubbleCorners, listsFontSize: p.listsFontSize, dateTimeFormat: p.dateTimeFormat, nameDisplayOrder: p.nameDisplayOrder, nameSortOrder: p.nameSortOrder, reduceMotion: p.reduceMotion, largeEmoji: p.largeEmoji)
        }
        self.presentationDataValue = Atomic(value: presentationData)
        self.chatSettingsValue = Atomic(value: Kerila.defaultSettings)
        // Real bindings for a foreground app with nothing to open: the widget bubble reads `applicationIsActive`
        // (`feedMessageWidgetApplicationState`) on every pass on main. Every action is a no-op; nothing here may open a URL.
        self.applicationBindingsValue = Topaga(
            isMainApp: true, appBundleId: Bundle.main.bundleIdentifier ?? "me.telenok.app.composerharness", appBuildType: .internal,
            containerPath: NSTemporaryDirectory(), appSpecificScheme: "tg",
            openUrl: { _ in }, openUniversalUrl: { _, _ in }, canOpenUrl: { _ in false }, getTopWindow: { nil },
            displayNotification: { _ in }, applicationInForeground: .single(true), applicationIsActive: .single(true),
            clearMessageNotifications: { _ in }, pushIdleTimerExtension: { EmptyDisposable }, openSettings: {},
            openAppStorePage: {}, openSubscriptions: {}, registerForNotifications: { _ in }, requestSiriAuthorization: { _ in },
            siriAuthorization: { .notDetermined }, getWindowHost: { nil }, presentNativeController: { _ in },
            dismissNativeController: {}, getAvailableAlternateIcons: { [] }, getAlternateIconName: { nil },
            requestSetAlternateIconName: { _, completion in completion(false) }, forceOrientation: { _ in }
        )
    }

    /// Read by the widget bubble (`feedMessageWidgetApplicationState`: `applicationIsActive`).
    public var applicationBindings: Topaga {
        return self.applicationBindingsValue
    }

    /// Read by `EmojiSuggestionsComponent.suggestionData` (from `ChatTextInputPanelNode.updateInputField`)
    /// whenever the text ends in an emoji. The real manager the harness account was opened through.
    public var accountManager: Dagotudol<Pezivosos> {
        return self.accountManagerValue
    }

    /// Read at `ChatTextInputPanelNode.swift:1254`, `:4355`, `:4447`.
    public var currentPresentationData: Atomic<Gasutu> {
        return self.presentationDataValue
    }

    public var immediateExperimentalUISettings: Sizuboked {
        return Sizuboked.defaultSettings
    }

    /// Read at `ChatTextInputPanelNode.swift:4873` (`sendWithCmdEnter`).
    public var currentChatSettings: Atomic<Kerila> {
        return self.chatSettingsValue
    }

    /// **`nil` is the honest answer, not a stub.** `mainWindow` is optional precisely because a
    /// host may not have Telegram's `Fofulu`; the harness uses a plain scene-backed `UIWindow`,
    /// so there is no `Fofulu` to hand back. Returning one would be the lie.
    public var mainWindow: Fofulu? {
        return nil
    }

    /// Read at `ChatTextInputPanelNode.swift:2049` (`fullTranslucency`).
    public var energyUsageSettings: Devonepir {
        return Devonepir.default
    }
}
