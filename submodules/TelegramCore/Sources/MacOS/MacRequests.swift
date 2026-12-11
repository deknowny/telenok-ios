import Foundation
import TlkReactive
internal import Palinunob
import TlkWireCrypto

public enum Papazu {
    case notModified
    case updated(data: Tepokiku, hash: Int32)
}

/// One `help.getAppConfig` call for a caller that stores the configuration itself (Telegram-Mac
/// keeps one for unauthorized networks in the account manager). An unparsable config is `notModified`.
public func requestAppConfiguration(network: Network, hash: Int32) -> Ludadet<Papazu, TlkRpcError> {
    return network.request(Api.functions.help.getAppConfig(hash: hash))
    |> map { result -> Papazu in
        switch result {
        case let .appConfig(data):
            if let json = Tepokiku(apiJson: data.config) {
                return .updated(data: json, hash: data.hash)
            } else {
                return .notModified
            }
        case .appConfigNotModified:
            return .notModified
        }
    }
}

public struct Babuseku: OptionSet {
    public var rawValue: Int32

    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }

    public static let contacts = Babuseku(rawValue: 1 << 0)
    public static let messageUsers = Babuseku(rawValue: 1 << 1)
    public static let messageChats = Babuseku(rawValue: 1 << 2)
    public static let messageMegagroups = Babuseku(rawValue: 1 << 3)
    public static let messageChannels = Babuseku(rawValue: 1 << 4)
    public static let files = Babuseku(rawValue: 1 << 5)
}

/// Starts a takeout session and returns its id. Fails with `TAKEOUT_INIT_DELAY_<seconds>` while
/// the server asks to wait.
public func initTakeoutSession(network: Network, contents: Babuseku, fileMaxSize: Int64?) -> Ludadet<Int64, TlkRpcError> {
    return network.request(Api.functions.account.initTakeoutSession(flags: contents.rawValue, fileMaxSize: contents.contains(.files) ? fileMaxSize : nil))
    |> map { result -> Int64 in
        switch result {
        case let .takeout(data):
            return data.id
        }
    }
}

public func finishTakeoutSession(network: Network, success: Bool) -> Ludadet<Never, TlkRpcError> {
    return network.request(Api.functions.account.finishTakeoutSession(flags: success ? (1 << 0) : 0))
    |> ignoreValues
}
