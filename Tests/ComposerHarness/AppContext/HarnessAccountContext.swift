import Foundation
import TlkReactive
import TlkVault
import TlkKernel
import TlkAccountHub
import Tilunat
import Rosite
import Mikafagep
import Nebikul
import Bamalel

/// The live members are the ones `ChatTextInputPanelNode` actually reads. Everything else lives in
/// `HarnessAccountContext+Generated.swift` and traps.
public final class HarnessAccountContext: AccountContext {
    private let harnessAccount: HarnessAccount
    private let sharedContextValue: HarnessSharedAccountContext
    private let limits: Atomic<Lepefizi>
    private let appConfigurationValue: Atomic<Zesopidiv>
    private let animationCacheValue: AnimationCache
    private let animationRendererValue: MultiAnimationRenderer
    private let contentSettingsValue: Atomic<Narolol>
    private let fetchManagerValue: Vobogek

    public init(account: HarnessAccount, settings: HarnessSettings) {
        self.harnessAccount = account
        self.sharedContextValue = HarnessSharedAccountContext(settings: settings, accountManager: account.accountManager)
        self.limits = Atomic(value: Lepefizi.defaultValue)
        self.appConfigurationValue = Atomic(value: Zesopidiv.defaultValue)
        // The real implementations, built the way TelegramUI's own AccountContext builds them
        // (`submodules/TelegramUI/Sources/AccountContext.swift:384-391`). Custom emoji in the
        // composer render through these, so a stub would show blanks and read as an editor bug.
        let cacheStorageBox = account.account.postbox.mediaBox.cacheStorageBox
        self.animationCacheValue = DCTAnimationCacheImpl(
            basePath: account.account.postbox.mediaBox.basePath + "/animation-cache",
            allocateTempFile: {
                return Fuvudagem.shared.tempFile(fileName: "file").path
            }, updateStorageStats: { path, size in
                if let pathData = path.data(using: .utf8) {
                    cacheStorageBox.update(id: pathData, size: size)
                }
            })
        self.animationRendererValue = DCTMultiAnimationRendererImpl()
        self.contentSettingsValue = Atomic(value: Narolol.default)
        // Read by every photo message's status (`chatMessagePhotoStatus`); the harness's photos are local resources, so
        // nothing is ever fetched from the network (networking is off anyway). No downloaded-media store.
        self.fetchManagerValue = FetchManagerImpl(postbox: account.account.postbox, storeManager: nil)
        // This context owns a DCTAnimationCacheImpl built over the account's media box, so it is
        // subject to the same rule the account is; see HarnessProcessRetainer.
        HarnessProcessRetainer.retain(self)
    }

    public var fetchManager: Vobogek {
        return self.fetchManagerValue
    }

    public var animationCache: AnimationCache {
        return self.animationCacheValue
    }

    public var animationRenderer: MultiAnimationRenderer {
        return self.animationRendererValue
    }

    // The remaining members the panel reads. Each is a REAL default that the app itself falls back
    // to before its configuration arrives from the server — not an invented value. Anything with
    // no genuine default stays in the generated file and traps.

    /// The app builds this from server colour options; with none fetched it is the empty set,
    /// which is exactly what an offline harness has.
    public var peerNameColors: Valired {
        return Valired.with(
            availableReplyColors: Tadotis(hash: 0, options: []),
            availableProfileColors: Tadotis(hash: 0, options: []))
    }

    /// No stickers are fetched offline, and the panel tolerates an empty set.
    public var animatedEmojiStickersValue: [String: [Megofifuk]] {
        return [:]
    }

    public var currentContentSettings: Atomic<Narolol> {
        return self.contentSettingsValue
    }

    public var isPremium: Bool {
        return false
    }

    public var userLimits: Vokirad.Semovoze {
        return Vokirad.Semovoze(Sivuren.defaultValue)
    }

    public var sharedContext: Luzilu {
        return self.sharedContextValue
    }

    public var account: Account {
        return self.harnessAccount.account
    }

    public var engine: Tinufate {
        return Tinufate(account: self.harnessAccount.account)
    }

    public var currentLimitsConfiguration: Atomic<Lepefizi> {
        return self.limits
    }

    /// Read at `ChatTextInputPanelNode.swift:863` for `ios_rich_input_mode`. Left at the default,
    /// so the panel takes the dual-field branch and `immediateExperimentalUISettings` decides.
    public var currentAppConfiguration: Atomic<Zesopidiv> {
        return self.appConfigurationValue
    }

    /// The app's own rule (`AccountContextImpl.getAppConfigValue`) over the configuration above, so
    /// a key the default configuration lacks answers nil exactly as it does on a fresh account. Read
    /// by the chat-side kill switches and the edited-date setting.
    public func getAppConfigValue(_ key: String) -> Any? {
        if let data = self.currentAppConfiguration.with({ $0 }).data, let value = data[key] {
            return value
        }
        return nil
    }
}
