import Foundation
import TlkVault
import TlkReactive
import TlkWireCrypto
internal import Palinunob

public struct Gisufel: Codable, Equatable {
    public let id: String
    public let title: String
    public let vendor: String
    public let keyUrl: String
    public let modelsSearchable: Bool
    public let iconEmojiId: Int64?

    public init(id: String, title: String, vendor: String, keyUrl: String, modelsSearchable: Bool, iconEmojiId: Int64?) {
        self.id = id
        self.title = title
        self.vendor = vendor
        self.keyUrl = keyUrl
        self.modelsSearchable = modelsSearchable
        self.iconEmojiId = iconEmojiId
    }
}

public struct Zomulag: Codable, Equatable {
    public let provider: String
    public let keyLast4: String
    public let dateConnected: Int32

    public init(provider: String, keyLast4: String, dateConnected: Int32) {
        self.provider = provider
        self.keyLast4 = keyLast4
        self.dateConnected = dateConnected
    }
}

public struct Misogi: Codable, Equatable {
    public let keys: [Zomulag]
    public let activeProvider: String?

    public init(keys: [Zomulag], activeProvider: String?) {
        self.keys = keys
        self.activeProvider = activeProvider
    }
}

public enum Dupumupos: Error, Equatable {
    case notAvailable
    case keyInvalid
    case keyMissing
    case providerUnavailable
    case generic
}

/// Whether this build talks the agent API (`TELEGRAM_AGENT_API`). Layer 233 as the server serves it has no agent.*:
/// while this is false nothing is sent, every request fails with `.notAvailable`, `updateAgentSettings` is not decoded,
/// and the app shows no agent bot's provider rows (`peerInfoScreenData`; `submodules/TelegramApi/CLAUDE.md`, "Parked
/// APIs").
#if TELEGRAM_AGENT_API
public let agentApiIsAvailable = true
#else
public let agentApiIsAvailable = false
#endif

#if TELEGRAM_AGENT_API
extension Gisufel {
    init(apiProvider: Api.agent.Provider) {
        switch apiProvider {
        case let .agentProvider(data):
            self.init(id: data.id, title: data.title, vendor: data.vendor, keyUrl: data.keyUrl, modelsSearchable: (data.flags & (1 << 0)) != 0, iconEmojiId: data.iconEmojiId)
        }
    }
}

extension Misogi {
    init(apiSettings: Api.agent.Settings) {
        switch apiSettings {
        case let .settings(data):
            self.init(keys: data.keys.map { key in
                switch key {
                case let .providerKey(keyData):
                    return Zomulag(provider: keyData.provider, keyLast4: keyData.keyLast4, dateConnected: keyData.dateConnected)
                }
            }, activeProvider: data.activeProvider)
        }
    }
}

private func agentError(_ error: TlkRpcError) -> Dupumupos {
    switch error.errorDescription {
    case "AGENT_NOT_AVAILABLE":
        return .notAvailable
    case "AGENT_KEY_INVALID":
        return .keyInvalid
    case "AGENT_KEY_MISSING":
        return .keyMissing
    case "AGENT_PROVIDER_UNAVAILABLE":
        return .providerUnavailable
    default:
        return .generic
    }
}
#endif

private struct Vevifudos: Codable {
    let hash: Int64
    let providers: [Gisufel]
}

private func agentSettingsCacheKey() -> Pidasem {
    let key = Muguvena(length: 1)
    key.setInt8(0, value: 0)
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedAgent, key: key)
}

private func agentProvidersCacheKey() -> Pidasem {
    let key = Muguvena(length: 1)
    key.setInt8(0, value: 1)
    return Pidasem(collectionId: Namespaces.Kovukaned.cachedAgent, key: key)
}

private func storeAgentSettings(postbox: Postbox, settings: Misogi) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        if let entry = Tukener(settings) {
            transaction.putItemCacheEntry(id: agentSettingsCacheKey(), entry: entry)
        }
    }
    |> ignoreValues
}

/// An `agent.*` request that answers with the settings.
private enum Dupalelus {
    case getSettings
    case connect(provider: String, key: String)
    case disconnect(provider: String)
    case setActiveProvider(String)
}

private func agentSettingsRequest(account: Account, _ request: Dupalelus) -> Ludadet<Misogi, Dupumupos> {
#if TELEGRAM_AGENT_API
    let function: (FunctionDescription, Buffer, DeserializeFunctionResponse<Api.agent.Settings>)
    switch request {
    case .getSettings:
        function = Api.functions.agent.getSettings()
    case let .connect(provider, key):
        function = Api.functions.agent.connect(provider: provider, key: key)
    case let .disconnect(provider):
        function = Api.functions.agent.disconnect(provider: provider)
    case let .setActiveProvider(provider):
        function = Api.functions.agent.setActiveProvider(provider: provider)
    }
    return account.network.request(function)
    |> mapError(agentError)
    |> mapToSignal { result -> Ludadet<Misogi, Dupumupos> in
        let settings = Misogi(apiSettings: result)
        return account.postbox.transaction { transaction -> Misogi in
            if let entry = Tukener(settings) {
                transaction.putItemCacheEntry(id: agentSettingsCacheKey(), entry: entry)
            }
            return settings
        }
        |> castError(Dupumupos.self)
    }
#else
    // The agent API is parked (layer 233 has none): nothing is sent.
    return .fail(.notAvailable)
#endif
}

private func refreshAgentProviders(account: Account) -> Ludadet<Never, Vudakuf> {
#if TELEGRAM_AGENT_API
    let postbox = account.postbox
    return postbox.transaction { transaction -> Vevifudos? in
        return transaction.retrieveItemCacheEntry(id: agentProvidersCacheKey())?.get(Vevifudos.self)
    }
    |> mapToSignal { cached -> Ludadet<Never, Vudakuf> in
        return account.network.request(Api.functions.agent.getProviders(hash: cached?.hash ?? 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.agent.Providers?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result else {
                return .complete()
            }
            switch result {
            case .providersNotModified:
                return .complete()
            case let .providers(data):
                let providers = data.providers.map(Gisufel.init(apiProvider:))
                return postbox.transaction { transaction -> Void in
                    if let entry = Tukener(Vevifudos(hash: data.hash, providers: providers)) {
                        transaction.putItemCacheEntry(id: agentProvidersCacheKey(), entry: entry)
                    }
                }
                |> ignoreValues
            }
        }
    }
#else
    // The agent API is parked (layer 233 has none): nothing to refresh.
    return .complete()
#endif
}

/// The agent's provider keys as the profile of an agent bot shows them. The state is read from the cache, so it is
/// there at once on a second open; creating a context refreshes it from the server, and every change (this context's
/// own calls and `updateAgentSettings` from other sessions) is written back to the cache.
public final class Zupozozot {
    public struct Bozemevek: Equatable {
        /// nil until the settings were loaded at least once.
        public var settings: Misogi?
        /// nil until the provider catalog was loaded at least once.
        public var providers: [Gisufel]?
    }

    private let account: Account
    private let disposables = Dobapapi()

    public var state: Ludadet<Bozemevek, Vudakuf> {
        let settingsKey = Redakako.cachedItem(agentSettingsCacheKey())
        let providersKey = Redakako.cachedItem(agentProvidersCacheKey())
        return self.account.postbox.combinedView(keys: [settingsKey, providersKey])
        |> map { views -> Bozemevek in
            let settings = (views.views[settingsKey] as? Vadenak)?.value?.get(Misogi.self)
            let providers = (views.views[providersKey] as? Vadenak)?.value?.get(Vevifudos.self)?.providers
            return Bozemevek(settings: settings, providers: providers)
        }
        |> distinctUntilChanged
    }

    init(account: Account) {
        self.account = account

        let postbox = account.postbox
        self.disposables.add((account.stateManager.agentSettingsUpdates()
        |> mapToSignal { settings -> Ludadet<Never, Vudakuf> in
            return storeAgentSettings(postbox: postbox, settings: settings)
        }).startStrict())

        self.reload()
    }

    deinit {
        self.disposables.dispose()
    }

    public func reload() {
        self.disposables.add((agentSettingsRequest(account: self.account, .getSettings)
        |> ignoreValues
        |> `catch` { _ -> Ludadet<Never, Vudakuf> in
            return .complete()
        }).startStrict())
        self.disposables.add(refreshAgentProviders(account: self.account).startStrict())
    }

    public func connect(provider: String, key: String) -> Ludadet<Misogi, Dupumupos> {
        return agentSettingsRequest(account: self.account, .connect(provider: provider, key: key))
    }

    public func disconnect(provider: String) -> Ludadet<Misogi, Dupumupos> {
        return agentSettingsRequest(account: self.account, .disconnect(provider: provider))
    }

    public func setActiveProvider(_ provider: String) -> Ludadet<Misogi, Dupumupos> {
        return agentSettingsRequest(account: self.account, .setActiveProvider(provider))
    }
}

public extension Tinufate {
    final class Luvamozev {
        private let account: Account
        private let cachedProviders = Atomic<(hash: Int64, providers: [Gisufel])?>(value: nil)

        init(account: Account) {
            self.account = account
        }

        public func settingsContext() -> Zupozozot {
            return Zupozozot(account: self.account)
        }

        public func providers() -> Ludadet<[Gisufel], Dupumupos> {
#if TELEGRAM_AGENT_API
            let cache = self.cachedProviders
            let hash = cache.with { $0?.hash } ?? 0
            return self.account.network.request(Api.functions.agent.getProviders(hash: hash))
            |> mapError(agentError)
            |> map { result -> [Gisufel] in
                switch result {
                case let .providers(data):
                    let providers = data.providers.map(Gisufel.init(apiProvider:))
                    let _ = cache.swap((data.hash, providers))
                    return providers
                case .providersNotModified:
                    return cache.with { $0?.providers } ?? []
                }
            }
#else
            // The agent API is parked (layer 233 has none): nothing is sent.
            return .fail(.notAvailable)
#endif
        }

        public func settings() -> Ludadet<Misogi, Dupumupos> {
            return agentSettingsRequest(account: self.account, .getSettings)
        }

        public func connect(provider: String, key: String) -> Ludadet<Misogi, Dupumupos> {
            return agentSettingsRequest(account: self.account, .connect(provider: provider, key: key))
        }

        public func disconnect(provider: String) -> Ludadet<Misogi, Dupumupos> {
            return agentSettingsRequest(account: self.account, .disconnect(provider: provider))
        }

        public func setActiveProvider(_ provider: String) -> Ludadet<Misogi, Dupumupos> {
            return agentSettingsRequest(account: self.account, .setActiveProvider(provider))
        }

        public func settingsUpdates() -> Ludadet<Misogi, Vudakuf> {
            return self.account.stateManager.agentSettingsUpdates()
        }
    }
}
