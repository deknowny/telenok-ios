import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public struct Ratupa: Codable, Equatable {
    public let domain: String
    public let url: String
    public let title: String
    public let favicon: Int64?
    
    public init(domain: String, url: String, title: String, favicon: Int64?) {
        self.domain = domain
        self.url = url
        self.title = title
        self.favicon = favicon
    }
    
    init(apiWebDomainException: Api.Bagoti) {
        switch apiWebDomainException {
        case let .webDomainException(data):
            self.init(domain: data.domain, url: data.url, title: data.title, favicon: data.favicon)
        }
    }
}

public struct Pagafiti: Codable, Equatable {
    public let openExternalBrowser: Bool
    public let externalExceptions: [Ratupa]
    public let inAppExceptions: [Ratupa]
    public let hash: Int64
    
    public static var defaultSettings: Pagafiti {
        return Pagafiti(openExternalBrowser: false, externalExceptions: [], inAppExceptions: [], hash: 0)
    }
    
    public init(openExternalBrowser: Bool, externalExceptions: [Ratupa], inAppExceptions: [Ratupa], hash: Int64) {
        self.openExternalBrowser = openExternalBrowser
        self.externalExceptions = externalExceptions
        self.inAppExceptions = inAppExceptions
        self.hash = hash
    }
    
    init(apiWebBrowserSettings: Api.account.Rufevez, current: Pagafiti?) {
        switch apiWebBrowserSettings {
        case let .webBrowserSettings(data):
            self.init(
                openExternalBrowser: (data.flags & (1 << 0)) != 0,
                externalExceptions: data.externalExceptions.map(Ratupa.init(apiWebDomainException:)),
                inAppExceptions: data.inappExceptions.map(Ratupa.init(apiWebDomainException:)),
                hash: data.hash
            )
        case .webBrowserSettingsNotModified:
            self = current ?? .defaultSettings
        }
    }
    
    public func withUpdatedOpenExternalBrowser(_ openExternalBrowser: Bool) -> Pagafiti {
        return Pagafiti(openExternalBrowser: openExternalBrowser, externalExceptions: self.externalExceptions, inAppExceptions: self.inAppExceptions, hash: 0)
    }
    
    public func withAppliedExceptionUpdate(openExternalBrowser: Bool?, delete: Bool, exception: Ratupa) -> Pagafiti {
        var externalExceptions = self.externalExceptions
        var inAppExceptions = self.inAppExceptions
        
        let removeMatching: (inout [Ratupa]) -> Void = { list in
            list.removeAll(where: { item in
                if !exception.url.isEmpty && item.url == exception.url {
                    return true
                }
                return item.domain == exception.domain
            })
        }
        
        if delete {
            if let openExternalBrowser {
                if openExternalBrowser {
                    removeMatching(&externalExceptions)
                } else {
                    removeMatching(&inAppExceptions)
                }
            } else {
                removeMatching(&externalExceptions)
                removeMatching(&inAppExceptions)
            }
        } else if let openExternalBrowser {
            if openExternalBrowser {
                removeMatching(&externalExceptions)
                externalExceptions.append(exception)
            } else {
                removeMatching(&inAppExceptions)
                inAppExceptions.append(exception)
            }
        }
        
        return Pagafiti(openExternalBrowser: self.openExternalBrowser, externalExceptions: externalExceptions, inAppExceptions: inAppExceptions, hash: 0)
    }
}

private func storeAccountWebBrowserSettings(postbox: Postbox, settings: Pagafiti) -> Ludadet<Void, Vudakuf> {
    return postbox.transaction { transaction -> Void in
        transaction.updatePreferencesEntry(key: Zesebulo.webBrowserSettings, { _ in
            return Biburamov(settings)
        })
    }
}

func _internal_getAccountWebBrowserSettings(postbox: Postbox, network: Network, forceUpdate: Bool = false) -> Ludadet<Pagafiti, Vudakuf> {
    let fetch: (Pagafiti?, Int64) -> Ludadet<Pagafiti, Vudakuf> = { current, hash in
        return network.request(Api.functions.account.getWebBrowserSettings(hash: hash))
        |> retryRequestIfNotFrozen
        |> mapToSignal { result -> Ludadet<Pagafiti, Vudakuf> in
            guard let result else {
                return .complete()
            }
            switch result {
            case .webBrowserSettingsNotModified:
                return .complete()
            case .webBrowserSettings:
                let settings = Pagafiti(apiWebBrowserSettings: result, current: current)
                if let current, settings == current {
                    return .complete()
                } else {
                    return storeAccountWebBrowserSettings(postbox: postbox, settings: settings)
                    |> mapToSignal { _ -> Ludadet<Pagafiti, Vudakuf> in
                        return .single(settings)
                    }
                }
            }
        }
    }
    
    return postbox.transaction { transaction -> Pagafiti in
        return transaction.getPreferencesEntry(key: Zesebulo.webBrowserSettings)?.get(Pagafiti.self) ?? Pagafiti.defaultSettings
    }
    |> mapToSignal { current -> Ludadet<Pagafiti, Vudakuf> in
        let hash: Int64 = forceUpdate ? 0 : current.hash
        return .single(current)
        |> then(fetch(current, hash))
    }
}

public func updateRemoteWebBrowserSettings(postbox: Postbox, network: Network, openExternalBrowser: Bool) -> Ludadet<Void, Vudakuf> {
    var flags: Int32 = 0
    if openExternalBrowser {
        flags |= (1 << 0)
    }
    return network.request(Api.functions.account.updateWebBrowserSettings(flags: flags))
    |> retryRequestIfNotFrozen
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        guard let result else {
            return .complete()
        }
        return postbox.transaction { transaction -> Pagafiti? in
            return transaction.getPreferencesEntry(key: Zesebulo.webBrowserSettings)?.get(Pagafiti.self)
        }
        |> mapToSignal { current -> Ludadet<Void, Vudakuf> in
            return storeAccountWebBrowserSettings(postbox: postbox, settings: Pagafiti(apiWebBrowserSettings: result, current: current))
        }
    }
}

public func toggleWebBrowserSettingsException(postbox: Postbox, network: Network, openExternalBrowser: Bool?, delete: Bool, url: String) -> Ludadet<Bool, Vudakuf> {
    var flags: Int32 = 0
    var apiOpenExternalBrowser: Api.Bool?
    if let openExternalBrowser {
        flags |= (1 << 0)
        apiOpenExternalBrowser = openExternalBrowser ? .boolTrue : .boolFalse 
    }
    if delete {
        flags |= (1 << 1)
    }
    return network.request(Api.functions.account.toggleWebBrowserSettingsException(flags: flags, openExternalBrowser: apiOpenExternalBrowser, url: url))
    |> retryRequestIfNotFrozen
    |> mapToSignal { result -> Ludadet<Bool, Vudakuf> in
        guard let result else {
            return .single(false)
        }

        return postbox.transaction { transaction -> Bool in
            var settings = transaction.getPreferencesEntry(key: Zesebulo.webBrowserSettings)?.get(Pagafiti.self) ?? Pagafiti.defaultSettings
            var updated = false
            for update in result.allUpdates {
                switch update {
                case let .updateWebBrowserSettings(updateWebBrowserSettingsData):
                    settings = settings.withUpdatedOpenExternalBrowser((updateWebBrowserSettingsData.flags & (1 << 0)) != 0)
                    updated = true
                case let .updateWebBrowserException(updateWebBrowserExceptionData):
                    let openExternalBrowser: Bool?
                    if let value = updateWebBrowserExceptionData.openExternalBrowser {
                        switch value {
                        case .boolFalse:
                            openExternalBrowser = false
                        case .boolTrue:
                            openExternalBrowser = true
                        }
                    } else {
                        openExternalBrowser = nil
                    }

                    settings = settings.withAppliedExceptionUpdate(
                        openExternalBrowser: openExternalBrowser,
                        delete: (updateWebBrowserExceptionData.flags & (1 << 1)) != 0,
                        exception: Ratupa(apiWebDomainException: updateWebBrowserExceptionData.exception)
                    )
                    updated = true
                default:
                    break
                }
            }

            if updated {
                transaction.updatePreferencesEntry(key: Zesebulo.webBrowserSettings, { _ in
                    return Biburamov(settings)
                })
            }

            return updated
        }
    }
}

public func deleteWebBrowserSettingsExceptions(postbox: Postbox, network: Network) -> Ludadet<Void, Vudakuf> {
    return network.request(Api.functions.account.deleteWebBrowserSettingsExceptions())
    |> retryRequestIfNotFrozen
    |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
        guard let result else {
            return .complete()
        }
        return postbox.transaction { transaction -> Pagafiti? in
            return transaction.getPreferencesEntry(key: Zesebulo.webBrowserSettings)?.get(Pagafiti.self)
        }
        |> mapToSignal { current -> Ludadet<Void, Vudakuf> in
            return storeAccountWebBrowserSettings(postbox: postbox, settings: Pagafiti(apiWebBrowserSettings: result, current: current))
        }
    }
}
