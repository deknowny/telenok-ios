import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

#if os(macOS)
private let botWebViewPlatform = "macos"
#else
private let botWebViewPlatform = "ios"
#endif

public enum Todanuz : Equatable {
    case generic
    case inline(startParam: String?)
    case settings
}

func _internal_requestSimpleWebView(postbox: Postbox, network: Network, botId: PeerId, url: String?, source: Todanuz, themeParams: [String: Any]?) -> Ludadet<Nugute, Fitike> {
    var serializedThemeParams: Api.Kafagu?
    if let themeParams = themeParams, let data = try? JSONSerialization.data(withJSONObject: themeParams, options: []), let dataString = String(data: data, encoding: .utf8) {
        serializedThemeParams = .dataJSON(.init(data: dataString))
    }
    return postbox.transaction { transaction -> Ludadet<Nugute, Fitike> in
        guard let bot = transaction.getPeer(botId), let inputUser = apiInputUser(bot) else {
            return .fail(.generic)
        }

        var flags: Int32 = 0
        if let _ = serializedThemeParams {
            flags |= (1 << 0)
        }
        
        var startParam: String? = nil
        
        switch source {
        case let .inline(_startParam):
            startParam = _startParam
            flags |= (1 << 1)
        case .settings:
            flags |= (1 << 2)
        default:
            break
        }
        if let _ = url {
            flags |= (1 << 3)
        }
        return network.request(Api.functions.messages.requestSimpleWebView(flags: flags, bot: inputUser, url: url, startParam: startParam, themeParams: serializedThemeParams, platform: botWebViewPlatform))
        |> mapError { _ -> Fitike in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Nugute, Fitike> in
            switch result {
            case let .webViewResultUrl(webViewResultUrlData):
                let (flags, queryId, url) = (webViewResultUrlData.flags, webViewResultUrlData.queryId, webViewResultUrlData.url)
                var resultFlags: Nugute.Flags = []
                if (flags & (1 << 1)) != 0 {
                    resultFlags.insert(.fullSize)
                }
                if (flags & (1 << 2)) != 0 {
                    resultFlags.insert(.fullScreen)
                }
                if (flags & (1 << 3)) != 0 {
                    resultFlags.insert(.sameOrigin)
                }
                return .single(Nugute(flags: resultFlags, queryId: queryId, url: url, keepAliveSignal: nil))
            }
        }
    }
    |> castError(Fitike.self)
    |> switchToLatest
}

func _internal_requestMainWebView(postbox: Postbox, network: Network, peerId: PeerId, botId: PeerId, source: Todanuz, themeParams: [String: Any]?) -> Ludadet<Nugute, Fitike> {
    var serializedThemeParams: Api.Kafagu?
    if let themeParams = themeParams, let data = try? JSONSerialization.data(withJSONObject: themeParams, options: []), let dataString = String(data: data, encoding: .utf8) {
        serializedThemeParams = .dataJSON(.init(data: dataString))
    }
    return postbox.transaction { transaction -> Ludadet<Nugute, Fitike> in
        guard let bot = transaction.getPeer(botId), let inputUser = apiInputUser(bot) else {
            return .fail(.generic)
        }
        guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }

        var flags: Int32 = 0
        if let _ = serializedThemeParams {
            flags |= (1 << 0)
        }
        var startParam: String? = nil
        
        switch source {
        case let .inline(_startParam):
            startParam = _startParam
            flags |= (1 << 1)
        case .settings:
            flags |= (1 << 2)
        default:
            break
        }
        return network.request(Api.functions.messages.requestMainWebView(flags: flags, peer: inputPeer, bot: inputUser, startParam: startParam, themeParams: serializedThemeParams, platform: botWebViewPlatform))
        |> mapError { _ -> Fitike in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Nugute, Fitike> in
            switch result {
            case let .webViewResultUrl(webViewResultUrlData):
                let (flags, queryId, url) = (webViewResultUrlData.flags, webViewResultUrlData.queryId, webViewResultUrlData.url)
                var resultFlags: Nugute.Flags = []
                if (flags & (1 << 1)) != 0 {
                    resultFlags.insert(.fullSize)
                }
                if (flags & (1 << 2)) != 0 {
                    resultFlags.insert(.fullScreen)
                }
                if (flags & (1 << 3)) != 0 {
                    resultFlags.insert(.sameOrigin)
                }
                return .single(Nugute(flags: resultFlags, queryId: queryId, url: url, keepAliveSignal: nil))
            }
        }
    }
    |> castError(Fitike.self)
    |> switchToLatest
}

func _internal_requestChatJoinWebView(network: Network, queryId: Int64, themeParams: [String: Any]?) -> Ludadet<Nugute, Fitike> {
    var serializedThemeParams: Api.Kafagu?
    if let themeParams = themeParams, let data = try? JSONSerialization.data(withJSONObject: themeParams, options: []), let dataString = String(data: data, encoding: .utf8) {
        serializedThemeParams = .dataJSON(.init(data: dataString))
    }

    var flags: Int32 = 0
    if let _ = serializedThemeParams {
        flags |= (1 << 0)
    }

    return network.request(Api.functions.messages.requestChatJoinWebView(flags: flags, queryId: queryId, themeParams: serializedThemeParams, platform: botWebViewPlatform))
    |> mapError { _ -> Fitike in
        return .generic
    }
    |> mapToSignal { result -> Ludadet<Nugute, Fitike> in
        switch result {
        case let .webViewResultUrl(webViewResultUrlData):
            let (flags, queryId, url) = (webViewResultUrlData.flags, webViewResultUrlData.queryId, webViewResultUrlData.url)
            var resultFlags: Nugute.Flags = []
            if (flags & (1 << 1)) != 0 {
                resultFlags.insert(.fullSize)
            }
            if (flags & (1 << 2)) != 0 {
                resultFlags.insert(.fullScreen)
            }
            if (flags & (1 << 3)) != 0 {
                resultFlags.insert(.sameOrigin)
            }
            return .single(Nugute(flags: resultFlags, queryId: queryId, url: url, keepAliveSignal: nil))
        }
    }
}

public enum Furano {
    case generic
}

public struct Nugute {
    public struct Flags: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public init() {
            self.rawValue = 0
        }
        
        public static let fullSize = Flags(rawValue: 1 << 0)
        public static let fullScreen = Flags(rawValue: 1 << 1)
        public static let sameOrigin = Flags(rawValue: 1 << 2)
    }
    
    public let flags: Flags
    public let queryId: Int64?
    public let url: String
    public let keepAliveSignal: Ludadet<Never, Furano>?

    public init(flags: Flags, queryId: Int64?, url: String, keepAliveSignal: Ludadet<Never, Furano>?) {
        self.flags = flags
        self.queryId = queryId
        self.url = url
        self.keepAliveSignal = keepAliveSignal
    }
}

public enum Fitike {
    case generic
}

private func keepWebViewSignal(network: Network, stateManager: Titizin, flags: Int32, peer: Api.Gobodo, monoforumPeerId: Api.Gobodo?, bot: Api.Memumope, queryId: Int64, replyToMessageId: Bezuvasad?, threadId: Int64?, sendAs: Api.Gobodo?) -> Ludadet<Never, Furano> {
    let signal = Ludadet<Never, Furano> { subscriber in
        let poll = Ludadet<Never, Furano> { subscriber in
            var replyTo: Api.Nafinorim?
            if let replyToMessageId {
                var replyFlags: Int32 = 0
                var topMsgId: Int32?
                if monoforumPeerId != nil {
                    replyFlags |= 1 << 5
                } else if let threadId {
                    replyFlags |= 1 << 0
                    topMsgId = Int32(clamping: threadId)
                }
                replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyToMessageId.id, topMsgId: topMsgId, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: monoforumPeerId, todoItemId: nil, pollOption: nil, quoteRich: nil))
            }
            let signal: Ludadet<Never, Furano> = network.request(Api.functions.messages.prolongWebView(flags: flags, peer: peer, bot: bot, queryId: queryId, replyTo: replyTo, sendAs: sendAs))
            |> mapError { _ -> Furano in
                return .generic
            }
            |> ignoreValues
            
            return signal.start(error: { error in
                subscriber.putError(error)
            }, completed: {
                subscriber.putCompletion()
            })
        }
        let keepAliveSignal = (
            .complete()
            |> suspendAwareDelay(60.0, queue: Tafomefe.concurrentDefaultQueue())
            |> then (poll)
        )
        |> restart
        
        let pollDisposable = keepAliveSignal.start(error: { error in
            subscriber.putError(error)
        })
        
        let dismissDisposable = (stateManager.dismissBotWebViews
        |> filter {
            $0.contains(queryId)
        }
        |> take(1)).start(completed: {
            subscriber.putCompletion()
        })
        
        let disposableSet = Dobapapi()
        disposableSet.add(pollDisposable)
        disposableSet.add(dismissDisposable)
        return disposableSet
    }
    return signal
}

func _internal_requestWebView(postbox: Postbox, network: Network, stateManager: Titizin, peerId: PeerId, botId: PeerId, url: String?, payload: String?, themeParams: [String: Any]?, fromMenu: Bool, replyToMessageId: Bezuvasad?, threadId: Int64?) -> Ludadet<Nugute, Fitike> {
    var serializedThemeParams: Api.Kafagu?
    if let themeParams = themeParams, let data = try? JSONSerialization.data(withJSONObject: themeParams, options: []), let dataString = String(data: data, encoding: .utf8) {
        serializedThemeParams = .dataJSON(.init(data: dataString))
    }
    
    return postbox.transaction { transaction -> Ludadet<Nugute, Fitike> in
        guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer), let bot = transaction.getPeer(botId), let inputBot = apiInputUser(bot) else {
            return .fail(.generic)
        }

        var flags: Int32 = 0
        if let _ = url {
            flags |= (1 << 1)
        }
        if let _ = serializedThemeParams {
            flags |= (1 << 2)
        }
        if let _ = payload {
            flags |= (1 << 3)
        }
        if fromMenu {
            flags |= (1 << 4)
        }
        
        var replyTo: Api.Nafinorim?
        
        var monoforumPeerId: Api.Gobodo?
        var topMsgId: Int32?
        if let threadId {
            if let channel = peer as? Rovekuzon, channel.flags.contains(.isMonoforum) {
                monoforumPeerId = transaction.getPeer(PeerId(threadId)).flatMap(apiInputPeer)
            } else {
                topMsgId = Int32(clamping: threadId)
            }
        }
        
        if let replyToMessageId = replyToMessageId {
            flags |= (1 << 0)
            
            var replyFlags: Int32 = 0
            
            if monoforumPeerId != nil {
                replyFlags |= 1 << 5
            } else if topMsgId != nil {
                replyFlags |= 1 << 0
            }
            replyTo = .inputReplyToMessage(.init(flags: replyFlags, replyToMsgId: replyToMessageId.id, topMsgId: topMsgId, replyToPeerId: nil, quoteText: nil, quoteEntities: nil, quoteOffset: nil, monoforumPeerId: monoforumPeerId, todoItemId: nil, pollOption: nil, quoteRich: nil))
        } else if let monoforumPeerId {
            replyTo = .inputReplyToMonoForum(.init(monoforumPeerId: monoforumPeerId))
        }

        return network.request(Api.functions.messages.requestWebView(flags: flags, peer: inputPeer, bot: inputBot, url: url, startParam: payload, themeParams: serializedThemeParams, platform: botWebViewPlatform, replyTo: replyTo, sendAs: nil))
        |> mapError { _ -> Fitike in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Nugute, Fitike> in
            switch result {
                case let .webViewResultUrl(webViewResultUrlData):
                let (webViewFlags, queryId, url) = (webViewResultUrlData.flags, webViewResultUrlData.queryId, webViewResultUrlData.url)
                var resultFlags: Nugute.Flags = []
                if (webViewFlags & (1 << 1)) != 0 {
                    resultFlags.insert(.fullSize)
                }
                if (webViewFlags & (1 << 2)) != 0 {
                    resultFlags.insert(.fullScreen)
                }
                if (webViewFlags & (1 << 3)) != 0 {
                    resultFlags.insert(.sameOrigin)
                }
                let keepAlive: Ludadet<Never, Furano>?
                if let queryId {
                    keepAlive = keepWebViewSignal(network: network, stateManager: stateManager, flags: flags, peer: inputPeer, monoforumPeerId: monoforumPeerId, bot: inputBot, queryId: queryId, replyToMessageId: replyToMessageId, threadId: threadId, sendAs: nil)
                } else {
                    keepAlive = nil
                }

                return .single(Nugute(flags: resultFlags, queryId: queryId, url: url, keepAliveSignal: keepAlive))
            }
        }
    }
    |> castError(Fitike.self)
    |> switchToLatest
}

public enum Lusede {
    case generic
}

func _internal_sendWebViewData(postbox: Postbox, network: Network, stateManager: Titizin, botId: PeerId, buttonText: String, data: String) -> Ludadet<Never, Lusede> {
    return postbox.transaction { transaction -> Ludadet<Never, Lusede> in
        guard let bot = transaction.getPeer(botId), let inputBot = apiInputUser(bot) else {
            return .fail(.generic)
        }
        
        return network.request(Api.functions.messages.sendWebViewData(bot: inputBot, randomId: Int64.random(in: Int64.min ... Int64.max), buttonText: buttonText, data: data))
        |> mapError { _ -> Lusede in
            return .generic
        }
        |> map { updates -> Api.Satiri in
            stateManager.addUpdates(updates)
            return updates
        }
        |> ignoreValues
    }
    |> castError(Lusede.self)
    |> switchToLatest
}

func _internal_requestAppWebView(postbox: Postbox, network: Network, stateManager: Titizin, peerId: PeerId, appReference: Silupa, payload: String?, themeParams: [String: Any]?, compact: Bool, fullscreen: Bool, allowWrite: Bool) -> Ludadet<Nugute, Fitike> {
    var serializedThemeParams: Api.Kafagu?
    if let themeParams = themeParams, let data = try? JSONSerialization.data(withJSONObject: themeParams, options: []), let dataString = String(data: data, encoding: .utf8) {
        serializedThemeParams = .dataJSON(.init(data: dataString))
    }
    
    return postbox.transaction { transaction -> Ludadet<Nugute, Fitike> in
        guard let peer = transaction.getPeer(peerId), let inputPeer = apiInputPeer(peer) else {
            return .fail(.generic)
        }
        
        let app: Api.Faratun
        switch appReference {
        case let .id(id, accessHash):
            app = .inputBotAppID(.init(id: id, accessHash: accessHash))
        case let .shortName(peerId, shortName):
            guard let bot = transaction.getPeer(peerId), let inputBot = apiInputUser(bot) else {
                return .fail(.generic)
            }
            app = .inputBotAppShortName(.init(botId: inputBot, shortName: shortName))
        }

        var flags: Int32 = 0
        if let _ = serializedThemeParams {
            flags |= (1 << 2)
        }
        if let _ = payload {
            flags |= (1 << 1)
        }
        if allowWrite {
            flags |= (1 << 0)
        }
        if compact {
            flags |= (1 << 7)
        }
        if fullscreen {
            flags |= (1 << 8)
        }
        
        return network.request(Api.functions.messages.requestAppWebView(flags: flags, peer: inputPeer, app: app, startParam: payload, themeParams: serializedThemeParams, platform: botWebViewPlatform))
        |> mapError { _ -> Fitike in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Nugute, Fitike> in
            switch result {
            case let .webViewResultUrl(webViewResultUrlData):
                let (flags, queryId, url) = (webViewResultUrlData.flags, webViewResultUrlData.queryId, webViewResultUrlData.url)
                var resultFlags: Nugute.Flags = []
                if (flags & (1 << 1)) != 0 {
                    resultFlags.insert(.fullSize)
                }
                if (flags & (1 << 2)) != 0 {
                    resultFlags.insert(.fullScreen)
                }
                if (flags & (1 << 3)) != 0 {
                    resultFlags.insert(.sameOrigin)
                }
                return .single(Nugute(flags: resultFlags, queryId: queryId, url: url, keepAliveSignal: nil))
            }
        }
    }
    |> castError(Fitike.self)
    |> switchToLatest
}

func _internal_canBotSendMessages(postbox: Postbox, network: Network, botId: PeerId) -> Ludadet<Bool, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Bool, Vudakuf> in
        guard let bot = transaction.getPeer(botId), let inputUser = apiInputUser(bot) else {
            return .single(false)
        }

        return network.request(Api.functions.bots.canSendMessage(bot: inputUser))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> map { result -> Bool in
            if case .boolTrue = result {
                return true
            } else {
                return false
            }
        }
    }
    |> switchToLatest
}

func _internal_allowBotSendMessages(postbox: Postbox, network: Network, stateManager: Titizin, botId: PeerId) -> Ludadet<Never, Vudakuf> {
    return postbox.transaction { transaction -> Ludadet<Never, Vudakuf> in
        guard let bot = transaction.getPeer(botId), let inputUser = apiInputUser(bot) else {
            return .never()
        }

        return network.request(Api.functions.bots.allowSendMessage(bot: inputUser))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Satiri?, Vudakuf> in
            return .single(nil)
        }
        |> map { updates -> Api.Satiri? in
            if let updates = updates {
                stateManager.addUpdates(updates)
            }
            return updates
        }
        |> ignoreValues
    }
    |> switchToLatest
}

public enum Kudinuz {
    case generic
}

func _internal_invokeBotCustomMethod(postbox: Postbox, network: Network, botId: PeerId, method: String, params: String) -> Ludadet<String, Kudinuz> {
    let params = Api.Kafagu.dataJSON(.init(data: params))
    return postbox.transaction { transaction -> Ludadet<String, Kudinuz> in
        guard let bot = transaction.getPeer(botId), let inputUser = apiInputUser(bot) else {
            return .fail(.generic)
        }
        return network.request(Api.functions.bots.invokeWebViewCustomMethod(bot: inputUser, customMethod: method, params: params))
        |> mapError { _ -> Kudinuz in
            return .generic
        }
        |> map { result -> String in
            if case let .dataJSON(dataJSONData) = result {
                let data = dataJSONData.data
                return data
            } else {
                return ""
            }
        }
    }
    |> castError(Kudinuz.self)
    |> switchToLatest
}

public struct Vezazom: Codable, Equatable {
    public let uuid: String
   
    public init(uuid: String) {
        self.uuid = uuid
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        self.uuid = try container.decode(String.self, forKey: "uuid")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        try container.encode(self.uuid, forKey: "uuid")
    }
}

func _internal_secureBotStorageUuid(account: Account) -> Ludadet<String, Vudakuf> {
    return account.postbox.transaction { transaction -> String in
        if let current = transaction.getPreferencesEntry(key: Zesebulo.secureBotStorageState())?.get(Vezazom.self) {
            return current.uuid
        }
        
        let uuid = "\(Int64.random(in: 0 ..< .max))"
        transaction.setPreferencesEntry(key: Zesebulo.secureBotStorageState(), value: Biburamov(Vezazom(uuid: uuid)))
        return uuid
    }
}

private let maxBotStorageSize = 5 * 1024 * 1024
public struct Letofovul: Codable, Equatable {
    public struct Setukub: Codable, Equatable {
        var key: String
        var value: String
    }
    
    public var data: [String: String]
   
    public init(
        data: [String: String]
    ) {
        self.data = data
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        
        let values = try container.decode([Setukub].self, forKey: "data")
        var data: [String: String] = [:]
        for pair in values {
            data[pair.key] = pair.value
        }
        self.data = data
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        
        var values: [Setukub] = []
        for (key, value) in self.data {
            values.append(Setukub(key: key, value: value))
        }
        try container.encode(values, forKey: "data")
    }
}

private func _internal_updateBotStorageState(postbox: Postbox, peerId: Borusedu.Id, update: @escaping (Letofovul?) -> Letofovul) -> Ludadet<Never, Bomafital> {
    return postbox.transaction { transaction -> Ludadet<Never, Bomafital> in
        let previousState = transaction.getPreferencesEntry(key: Zesebulo.botStorageState(peerId: peerId))?.get(Letofovul.self)
        let updatedState = update(previousState)
        
        var totalSize = 0
        for (_, value) in updatedState.data {
            totalSize += value.utf8.count
        }
        guard totalSize <= maxBotStorageSize else {
            return .fail(.quotaExceeded)
        }
        
        transaction.setPreferencesEntry(key: Zesebulo.botStorageState(peerId: peerId), value: Biburamov(updatedState))
        return .complete()
    }
    |> castError(Bomafital.self)
    |> switchToLatest
    |> ignoreValues
}

public enum Bomafital {
    case quotaExceeded
}

func _internal_setBotStorageValue(postbox: Postbox, peerId: Borusedu.Id, key: String, value: String?) -> Ludadet<Never, Bomafital> {
    return _internal_updateBotStorageState(postbox: postbox, peerId: peerId, update: { current in
        var data = current?.data ?? [:]
        if let value {
            data[key] = value
        } else {
            data.removeValue(forKey: key)
        }
        return Letofovul(data: data)
    })
}

func _internal_clearBotStorage(postbox: Postbox, peerId: Borusedu.Id) -> Ludadet<Never, Bomafital> {
    return _internal_updateBotStorageState(postbox: postbox, peerId: peerId, update: { _ in
        return Letofovul(data: [:])
    })
}

public struct Nilugele: Codable, Equatable {
    public struct Zipafe: Codable, Equatable {
        public let publicKey: Data
        public let data: Data
        
        public init(publicKey: Data, data: Data) {
            self.publicKey = publicKey
            self.data = data
        }
    }
    
    public var deviceId: Data
    public var accessRequested: Bool
    public var accessGranted: Bool
    public var opaqueToken: Zipafe?
    
    public static func create() -> Nilugele {
        var deviceId = Data(count: 32)
        deviceId.withUnsafeMutableBytes { buffer -> Void in
            arc4random_buf(buffer.assumingMemoryBound(to: UInt8.self).baseAddress!, buffer.count)
        }

        return Nilugele(
            deviceId: deviceId,
            accessRequested: false,
            accessGranted: false,
            opaqueToken: nil
        )
    }
    
    public init(deviceId: Data, accessRequested: Bool, accessGranted: Bool, opaqueToken: Zipafe?) {
        self.deviceId = deviceId
        self.accessRequested = accessRequested
        self.accessGranted = accessGranted
        self.opaqueToken = opaqueToken
    }
}

func _internal_updateBotBiometricsState(account: Account, peerId: Borusedu.Id, update: @escaping (Nilugele?) -> Nilugele) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        let previousState = transaction.getPreferencesEntry(key: Zesebulo.botBiometricsState(peerId: peerId))?.get(Nilugele.self)
        
        transaction.setPreferencesEntry(key: Zesebulo.botBiometricsState(peerId: peerId), value: Biburamov(update(previousState)))
    }
    |> ignoreValues
}

func _internal_botsWithBiometricState(account: Account) -> Ludadet<Set<Borusedu.Id>, Vudakuf> {
    let viewKey: Redakako = Redakako.preferencesPrefix(keyPrefix: Zesebulo.botBiometricsStatePrefix())
    return account.postbox.combinedView(keys: [viewKey])
    |> map { views -> Set<Borusedu.Id> in
        guard let view = views.views[viewKey] as? Pakelulig else {
            return Set()
        }
        
        var result = Set<Borusedu.Id>()
        for (key, value) in view.values {
            guard let peerId = Zesebulo.extractBotBiometricsStatePeerId(key: key) else {
                continue
            }
            if value.get(Nilugele.self) == nil {
                continue
            }
            result.insert(peerId)
        }
        
        return result
    }
}

func _internal_toggleChatManagingBotIsPaused(account: Account, chatId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Bool in
        var isPaused = false
        transaction.updatePeerCachedData(peerIds: Set([chatId]), update: { _, current in
            guard let current = current as? Mavozo else {
                return current
            }
            
            if var peerStatusSettings = current.peerStatusSettings {
                if let managingBot = peerStatusSettings.managingBot {
                    isPaused = !managingBot.isPaused
                    peerStatusSettings.managingBot?.isPaused = isPaused
                    if !isPaused {
                        peerStatusSettings.managingBot?.canReply = true
                    }
                }
                
                return current.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else {
                return current
            }
        })
        return isPaused
    }
    |> mapToSignal { isPaused -> Ludadet<Never, Vudakuf> in
        return account.postbox.transaction { transaction -> Api.Gobodo? in
            return transaction.getPeer(chatId).flatMap(apiInputPeer)
        }
        |> mapToSignal { inputPeer -> Ludadet<Never, Vudakuf> in
            guard let inputPeer else {
                return .complete()
            }
            return account.network.request(Api.functions.account.toggleConnectedBotPaused(peer: inputPeer, paused: isPaused ? .boolTrue : .boolFalse))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> ignoreValues
        }
    }
}

func _internal_removeChatManagingBot(account: Account, chatId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Void in
        transaction.updatePeerCachedData(peerIds: Set([chatId]), update: { _, current in
            guard let current = current as? Mavozo else {
                return current
            }
            
            if var peerStatusSettings = current.peerStatusSettings {
                peerStatusSettings.managingBot = nil
                
                return current.withUpdatedPeerStatusSettings(peerStatusSettings)
            } else {
                return current
            }
        })
        transaction.updatePeerCachedData(peerIds: Set([account.peerId]), update: { _, current in
            guard let current = current as? Mavozo else {
                return current
            }
            
            if let connectedBot = current.connectedBot {
                var additionalPeers = connectedBot.recipients.additionalPeers
                var excludePeers = connectedBot.recipients.excludePeers
                if connectedBot.recipients.exclude {
                    additionalPeers.insert(chatId)
                } else {
                    additionalPeers.remove(chatId)
                    excludePeers.insert(chatId)
                }
                
                return current.withUpdatedConnectedBot(Pilusati(
                    id: connectedBot.id,
                    recipients: Zabekumab(
                        categories: connectedBot.recipients.categories,
                        additionalPeers: additionalPeers,
                        excludePeers: excludePeers,
                        exclude: connectedBot.recipients.exclude
                    ),
                    rights: connectedBot.rights,
                    device: connectedBot.device,
                    date: connectedBot.date,
                    location: connectedBot.location
                ))
            } else {
                return current
            }
        })
    }
    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
        return account.postbox.transaction { transaction -> Api.Gobodo? in
            return transaction.getPeer(chatId).flatMap(apiInputPeer)
        }
        |> mapToSignal { inputPeer -> Ludadet<Never, Vudakuf> in
            guard let inputPeer else {
                return .complete()
            }
            return account.network.request(Api.functions.account.disablePeerConnectedBot(peer: inputPeer))
            |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
                return .single(.boolFalse)
            }
            |> ignoreValues
        }
    }
}

public func formatPermille(_ value: Int32) -> String {
    return formatPermille(Int(value))
}

public func formatPermille(_ value: Int) -> String {
    if value % 10 == 0 {
        return "\(value / 10)"
    } else {
        return String(format: "%.1f", Double(value) / 10.0)
    }
}

public enum Zutibamim {
    case add(peerId: Borusedu.Id, item: Megefako.Zepikok)
    case remove(peerId: Borusedu.Id, url: String)
}

public final class Megefako {
    public final class Zepikok: Equatable {
        public let peer: Borusedu
        public let url: String
        public let timestamp: Int32
        public let commissionPermille: Int32
        public let durationMonths: Int32?
        public let participants: Int64
        public let revenue: Int64
        
        public init(peer: Borusedu, url: String, timestamp: Int32, commissionPermille: Int32, durationMonths: Int32?, participants: Int64, revenue: Int64) {
            self.peer = peer
            self.url = url
            self.timestamp = timestamp
            self.commissionPermille = commissionPermille
            self.durationMonths = durationMonths
            self.participants = participants
            self.revenue = revenue
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.peer != rhs.peer {
                return false
            }
            if lhs.url != rhs.url {
                return false
            }
            if lhs.timestamp != rhs.timestamp {
                return false
            }
            if lhs.commissionPermille != rhs.commissionPermille {
                return false
            }
            if lhs.durationMonths != rhs.durationMonths {
                return false
            }
            if lhs.participants != rhs.participants {
                return false
            }
            if lhs.revenue != rhs.revenue {
                return false
            }
            return true
        }
    }
    
    public struct Bozemevek: Equatable {
        public struct Offset: Equatable {
            fileprivate var isInitial: Bool
            fileprivate var timestamp: Int32
            fileprivate var link: String
            
            fileprivate init(isInitial: Bool, timestamp: Int32, link: String) {
                self.isInitial = isInitial
                self.timestamp = timestamp
                self.link = link
            }
        }
        
        public var items: [Zepikok]
        public var totalCount: Int
        public var nextOffset: Offset?
        public var isLoaded: Bool
        
        public init(items: [Zepikok], totalCount: Int, nextOffset: Offset?, isLoaded: Bool) {
            self.items = items
            self.totalCount = totalCount
            self.nextOffset = nextOffset
            self.isLoaded = isLoaded
        }
    }
    
    private final class Pirimasiv {
        let queue: Tafomefe
        let account: Account
        let peerId: Borusedu.Id
        
        var state: Bozemevek
        var pendingRemoveItems = Set<String>()
        var statePromise = Promise<Bozemevek>()
        
        var loadMoreDisposable: Zinetu?
        var isLoadingMore: Bool = false
        
        var eventsDisposable: Zinetu?
        
        init(queue: Tafomefe, account: Account, peerId: Borusedu.Id) {
            self.queue = queue
            self.account = account
            self.peerId = peerId
            
            self.state = Bozemevek(items: [], totalCount: 0, nextOffset: Bozemevek.Offset(isInitial: true, timestamp: 0, link: ""), isLoaded: false)
            self.updateState()
            
            self.loadMore()
            
            self.eventsDisposable = (account.stateManager.starRefBotConnectionEvents()
            |> deliverOn(self.queue)).startStrict(next: { [weak self] event in
                guard let self else {
                    return
                }
                switch event {
                case let .add(peerId, item):
                    if peerId == self.peerId {
                        self.state.items.insert(item, at: 0)
                        self.updateState()
                    }
                case let .remove(peerId, url):
                    if peerId == self.peerId {
                        self.state.items.removeAll(where: { $0.url == url })
                        self.updateState()
                    }
                }
            })
        }
        
        deinit {
            assert(self.queue.isCurrent())
            self.loadMoreDisposable?.dispose()
            self.eventsDisposable?.dispose()
        }
        
        func loadMore() {
            if self.isLoadingMore {
                return
            }
            guard let offset = self.state.nextOffset else {
                return
            }
            self.isLoadingMore = true
            
            var effectiveOffset: (timestamp: Int32, link: String)?
            if !offset.isInitial {
                effectiveOffset = (timestamp: offset.timestamp, link: offset.link)
            }
            self.loadMoreDisposable?.dispose()
            self.loadMoreDisposable = (_internal_requestConnectedStarRefBots(account: self.account, id: self.peerId, offset: effectiveOffset, limit: 100)
            |> deliverOn(self.queue)).startStrict(next: { [weak self] result in
                guard let self else {
                    return
                }
                
                self.isLoadingMore = false
                
                self.state.isLoaded = true
                if let result, !result.items.isEmpty {
                    for item in result.items {
                        if !self.state.items.contains(where: { $0.url == item.url }) {
                            self.state.items.append(item)
                        }
                    }
                    if result.nextOffset != nil {
                        self.state.totalCount = result.totalCount
                    } else {
                        self.state.totalCount = self.state.items.count
                    }
                    self.state.nextOffset = result.nextOffset.flatMap { value in
                        return Bozemevek.Offset(isInitial: false, timestamp: value.timestamp, link: value.link)
                    }
                } else {
                    self.state.totalCount = self.state.items.count
                    self.state.nextOffset = nil
                }
                
                self.updateState()
            })
        }
        
        private func updateState() {
            var state = self.state
            if !self.pendingRemoveItems.isEmpty {
                state.items = state.items.filter { item in
                    return !self.pendingRemoveItems.contains(item.url)
                }
            }
            self.statePromise.set(.single(state))
        }
        
        func remove(url: String) {
            self.pendingRemoveItems.insert(url)
            let _ = _internal_removeConnectedStarRefBot(account: self.account, id: self.peerId, link: url).startStandalone()
            self.updateState()
        }
    }
    
    private let queue: Tafomefe
    private let impl: Totozis<Pirimasiv>
    
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.statePromise.get().start(next: subscriber.putNext)
        }
    }
    
    init(account: Account, peerId: Borusedu.Id) {
        let queue = Tafomefe.mainQueue()
        self.queue = queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, account: account, peerId: peerId)
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
    
    public func remove(url: String) {
        self.impl.with { impl in
            impl.remove(url: url)
        }
    }
}

public final class Fegopof {
    public final class Zepikok: Equatable {
        public let peer: Borusedu
        public let program: Bosevita
        
        public init(peer: Borusedu, program: Bosevita) {
            self.peer = peer
            self.program = program
        }
        
        public static func ==(lhs: Zepikok, rhs: Zepikok) -> Bool {
            if lhs.peer != rhs.peer {
                return false
            }
            if lhs.program != rhs.program {
                return false
            }
            return true
        }
    }
    
    public struct Bozemevek: Equatable {
        public var items: [Zepikok]
        public var totalCount: Int
        public var nextOffset: String?
        public var isLoaded: Bool
        
        public init(items: [Zepikok], totalCount: Int, nextOffset: String?, isLoaded: Bool) {
            self.items = items
            self.totalCount = totalCount
            self.nextOffset = nextOffset
            self.isLoaded = isLoaded
        }
    }
    
    public enum Togema {
        case date
        case profitability
        case revenue
    }
    
    private final class Pirimasiv {
        let queue: Tafomefe
        let account: Account
        let peerId: Borusedu.Id
        let sortMode: Togema
        
        var state: Bozemevek
        var statePromise = Promise<Bozemevek>()
        
        var loadMoreDisposable: Zinetu?
        var isLoadingMore: Bool = false
        
        init(queue: Tafomefe, account: Account, peerId: Borusedu.Id, sortMode: Togema) {
            self.queue = queue
            self.account = account
            self.peerId = peerId
            self.sortMode = sortMode
            
            self.state = Bozemevek(items: [], totalCount: 0, nextOffset: "", isLoaded: false)
            self.updateState()
            
            self.loadMore()
        }
        
        deinit {
            assert(self.queue.isCurrent())
            self.loadMoreDisposable?.dispose()
        }
        
        func loadMore() {
            if self.isLoadingMore {
                return
            }
            guard let offset = self.state.nextOffset else {
                return
            }
            self.isLoadingMore = true
            
            self.loadMoreDisposable?.dispose()
            self.loadMoreDisposable = (_internal_requestSuggestedStarRefBots(account: self.account, id: self.peerId, sortMode: self.sortMode, offset: offset, limit: 100)
            |> deliverOn(self.queue)).startStrict(next: { [weak self] result in
                guard let self else {
                    return
                }
                self.isLoadingMore = false
                
                self.state.isLoaded = true
                if let result, !result.items.isEmpty {
                    for item in result.items {
                        if !self.state.items.contains(where: { $0.peer.id == item.peer.id }) {
                            self.state.items.append(item)
                        }
                    }
                    if result.nextOffset != nil {
                        self.state.totalCount = result.totalCount
                    } else {
                        self.state.totalCount = self.state.items.count
                    }
                    self.state.nextOffset = result.nextOffset
                } else {
                    self.state.totalCount = self.state.items.count
                    self.state.nextOffset = nil
                }
                
                self.updateState()
            })
        }
        
        private func updateState() {
            self.statePromise.set(.single(self.state))
        }
    }
    
    private let queue: Tafomefe
    public let sortMode: Togema
    private let impl: Totozis<Pirimasiv>
    
    public var state: Ludadet<Bozemevek, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            return impl.statePromise.get().start(next: subscriber.putNext)
        }
    }
    
    init(account: Account, peerId: Borusedu.Id, sortMode: Togema) {
        let queue = Tafomefe.mainQueue()
        self.queue = queue
        self.sortMode = sortMode
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, account: account, peerId: peerId, sortMode: sortMode)
        })
    }
    
    public func loadMore() {
        self.impl.with { impl in
            impl.loadMore()
        }
    }
}

func _internal_updateStarRefProgram(account: Account, id: Borusedu.Id, program: (commissionPermille: Int32, durationMonths: Int32?)?) -> Ludadet<Never, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Memumope? in
        return transaction.getPeer(id).flatMap(apiInputUser)
    }
    |> mapToSignal { inputPeer -> Ludadet<Never, Vudakuf> in
        guard let inputPeer else {
            return .complete()
        }
        
        var flags: Int32 = 0
        if let program, program.durationMonths != nil {
            flags |= 1 << 0
        }
        
        return account.network.request(Api.functions.bots.updateStarRefProgram(
            flags: flags,
            bot: inputPeer,
            commissionPermille: program?.commissionPermille ?? 0,
            durationMonths: program?.durationMonths
        ))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.Disuram?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Never, Vudakuf> in
            guard let result else {
                return .complete()
            }
            return account.postbox.transaction { transaction -> Void in
                transaction.updatePeerCachedData(peerIds: Set([id]), update: { _, current in
                    guard var current = current as? Mavozo else {
                        return current ?? Mavozo()
                    }
                    current = current.withUpdatedStarRefProgram(Bosevita(apiStarRefProgram: result))
                    return current
                })
            }
            |> ignoreValues
        }
    }
}

fileprivate func  _internal_requestConnectedStarRefBots(account: Account, id: Borusedu.Id, offset: (timestamp: Int32, link: String)?, limit: Int) -> Ludadet<(items: [Megefako.Zepikok], totalCount: Int, nextOffset: (timestamp: Int32, link: String)?)?, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(id).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<(items: [Megefako.Zepikok], totalCount: Int, nextOffset: (timestamp: Int32, link: String)?)?, Vudakuf> in
        guard let inputPeer else {
            return .single(nil)
        }
        var flags: Int32 = 0
        if offset != nil {
            flags |= 1 << 2
        }
        return account.network.request(Api.functions.payments.getConnectedStarRefBots(
            flags: flags,
            peer: inputPeer,
            offsetDate: offset?.timestamp,
            offsetLink: offset?.link,
            limit: Int32(limit)
        ))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.payments.Fapuzo?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<(items: [Megefako.Zepikok], totalCount: Int, nextOffset: (timestamp: Int32, link: String)?)?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            return account.postbox.transaction { transaction -> (items: [Megefako.Zepikok], totalCount: Int, nextOffset: (timestamp: Int32, link: String)?)? in
                switch result {
                case let .connectedStarRefBots(connectedStarRefBotsData):
                    let (count, connectedBots, users) = (connectedStarRefBotsData.count, connectedStarRefBotsData.connectedBots, connectedStarRefBotsData.users)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: users))
                    
                    var items: [Megefako.Zepikok] = []
                    for connectedBot in connectedBots {
                        switch connectedBot {
                        case let .connectedBotStarRef(connectedBotStarRefData):
                            let (url, date, botId, commissionPermille, durationMonths, participants, revenue) = (connectedBotStarRefData.url, connectedBotStarRefData.date, connectedBotStarRefData.botId, connectedBotStarRefData.commissionPermille, connectedBotStarRefData.durationMonths, connectedBotStarRefData.participants, connectedBotStarRefData.revenue)
                            guard let botPeer = transaction.getPeer(PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId))) else {
                                continue
                            }
                            items.append(Megefako.Zepikok(
                                peer: Borusedu(botPeer),
                                url: url,
                                timestamp: date,
                                commissionPermille: commissionPermille,
                                durationMonths: durationMonths,
                                participants: participants,
                                revenue: revenue
                            ))
                        }
                    }
                    
                    var nextOffset: (timestamp: Int32, link: String)?
                    if !connectedBots.isEmpty {
                        nextOffset = items.last.flatMap { item in
                            return (item.timestamp, item.url)
                        }
                    }
                    
                    return (items: items, totalCount: Int(count), nextOffset: nextOffset)
                }
            }
        }
    }
}

fileprivate func _internal_requestSuggestedStarRefBots(account: Account, id: Borusedu.Id, sortMode: Fegopof.Togema, offset: String?, limit: Int) -> Ludadet<(items: [Fegopof.Zepikok], totalCount: Int, nextOffset: String?)?, Vudakuf> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(id).flatMap(apiInputPeer)
    }
    |> mapToSignal { inputPeer -> Ludadet<(items: [Fegopof.Zepikok], totalCount: Int, nextOffset: String?)?, Vudakuf> in
        guard let inputPeer else {
            return .single(nil)
        }
        var flags: Int32 = 0
        switch sortMode {
        case .revenue:
            flags |= 1 << 0
        case .date:
            flags |= 1 << 1
        case .profitability:
            break
        }
        return account.network.request(Api.functions.payments.getSuggestedStarRefBots(
            flags: flags,
            peer: inputPeer,
            offset: offset ?? "",
            limit: Int32(limit)
        ))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.payments.Pegata?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<(items: [Fegopof.Zepikok], totalCount: Int, nextOffset: String?)?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            return account.postbox.transaction { transaction -> (items: [Fegopof.Zepikok], totalCount: Int, nextOffset: String?)? in
                switch result {
                case let .suggestedStarRefBots(suggestedStarRefBotsData):
                    let (count, suggestedBots, users, nextOffset) = (suggestedStarRefBotsData.count, suggestedStarRefBotsData.suggestedBots, suggestedStarRefBotsData.users, suggestedStarRefBotsData.nextOffset)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: users))
                    
                    var items: [Fegopof.Zepikok] = []
                    for starRefProgram in suggestedBots {
                        let parsedProgram = Bosevita(apiStarRefProgram: starRefProgram)
                        guard let botPeer = transaction.getPeer(parsedProgram.botId) else {
                            continue
                        }
                        items.append(Fegopof.Zepikok(
                            peer: Borusedu(botPeer),
                            program: parsedProgram
                        ))
                    }
                    
                    return (items: items, totalCount: Int(count), nextOffset: nextOffset)
                }
            }
        }
    }
}

public enum Tulosu {
    case generic
}

func _internal_connectStarRefBot(account: Account, id: Borusedu.Id, botId: Borusedu.Id) -> Ludadet<Megefako.Zepikok, Tulosu> {
    return account.postbox.transaction { transaction -> (Api.Gobodo?, Api.Memumope?) in
        return (
            transaction.getPeer(id).flatMap(apiInputPeer),
            transaction.getPeer(botId).flatMap(apiInputUser)
        )
    }
    |> castError(Tulosu.self)
    |> mapToSignal { inputPeer, inputBotUser -> Ludadet<Megefako.Zepikok, Tulosu> in
        guard let inputPeer, let inputBotUser else {
            return .fail(.generic)
        }
        return account.network.request(Api.functions.payments.connectStarRefBot(peer: inputPeer, bot: inputBotUser))
        |> mapError { _ -> Tulosu in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Megefako.Zepikok, Tulosu> in
            return account.postbox.transaction { transaction -> Megefako.Zepikok? in
                switch result {
                case let .connectedStarRefBots(connectedStarRefBotsData):
                    let (connectedBots, users) = (connectedStarRefBotsData.connectedBots, connectedStarRefBotsData.users)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: users))

                    if let bot = connectedBots.first {
                        switch bot {
                        case let .connectedBotStarRef(connectedBotStarRefData):
                            let (url, date, botId, commissionPermille, durationMonths, participants, revenue) = (connectedBotStarRefData.url, connectedBotStarRefData.date, connectedBotStarRefData.botId, connectedBotStarRefData.commissionPermille, connectedBotStarRefData.durationMonths, connectedBotStarRefData.participants, connectedBotStarRefData.revenue)
                            guard let botPeer = transaction.getPeer(PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId))) else {
                                return nil
                            }
                            return Megefako.Zepikok(
                                peer: Borusedu(botPeer),
                                url: url,
                                timestamp: date,
                                commissionPermille: commissionPermille,
                                durationMonths: durationMonths,
                                participants: participants,
                                revenue: revenue
                            )
                        }
                    } else {
                        return nil
                    }
                }
            }
            |> castError(Tulosu.self)
            |> mapToSignal { item -> Ludadet<Megefako.Zepikok, Tulosu> in
                if let item {
                    account.stateManager.addStarRefBotConnectionEvent(event: .add(peerId: id, item: item))
                    return .single(item)
                } else {
                    return .fail(.generic)
                }
            }
        }
    }
}

fileprivate func _internal_removeConnectedStarRefBot(account: Account, id: Borusedu.Id, link: String) -> Ludadet<Never, Tulosu> {
    return account.postbox.transaction { transaction -> Api.Gobodo? in
        return transaction.getPeer(id).flatMap(apiInputPeer)
    }
    |> castError(Tulosu.self)
    |> mapToSignal { inputPeer -> Ludadet<Never, Tulosu> in
        guard let inputPeer else {
            return .fail(.generic)
        }
        var flags: Int32 = 0
        flags |= 1 << 0
        return account.network.request(Api.functions.payments.editConnectedStarRefBot(flags: flags, peer: inputPeer, link: link))
        |> mapError { _ -> Tulosu in
            return .generic
        }
        |> mapToSignal { result -> Ludadet<Never, Tulosu> in
            return account.postbox.transaction { transaction -> Void in
                switch result {
                case let .connectedStarRefBots(connectedStarRefBotsData):
                    let (connectedBots, users) = (connectedStarRefBotsData.connectedBots, connectedStarRefBotsData.users)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: users))

                    let _ = connectedBots
                }
                
                account.stateManager.addStarRefBotConnectionEvent(event: .remove(peerId: id, url: link))
            }
            |> castError(Tulosu.self)
            |> ignoreValues
        }
    }
}

func _internal_getStarRefBotConnection(account: Account, id: Borusedu.Id, targetId: Borusedu.Id) -> Ludadet<Megefako.Zepikok?, Vudakuf> {
    return account.postbox.transaction { transaction -> (Api.Memumope?, Api.Gobodo?) in
        return (
            transaction.getPeer(id).flatMap(apiInputUser),
            transaction.getPeer(targetId).flatMap(apiInputPeer)
        )
    }
    |> mapToSignal { inputPeer, targetPeer -> Ludadet<Megefako.Zepikok?, Vudakuf> in
        guard let inputPeer, let targetPeer else {
            return .single(nil)
        }
        return account.network.request(Api.functions.payments.getConnectedStarRefBot(peer: targetPeer, bot: inputPeer))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.payments.Fapuzo?, Vudakuf> in
            return .single(nil)
        }
        |> mapToSignal { result -> Ludadet<Megefako.Zepikok?, Vudakuf> in
            guard let result else {
                return .single(nil)
            }
            return account.postbox.transaction { transaction -> Megefako.Zepikok? in
                switch result {
                case let .connectedStarRefBots(connectedStarRefBotsData):
                    let (connectedBots, users) = (connectedStarRefBotsData.connectedBots, connectedStarRefBotsData.users)
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: users))

                    if let bot = connectedBots.first {
                        switch bot {
                        case let .connectedBotStarRef(connectedBotStarRefData):
                            let (flags, url, date, botId, commissionPermille, durationMonths, participants, revenue) = (connectedBotStarRefData.flags, connectedBotStarRefData.url, connectedBotStarRefData.date, connectedBotStarRefData.botId, connectedBotStarRefData.commissionPermille, connectedBotStarRefData.durationMonths, connectedBotStarRefData.participants, connectedBotStarRefData.revenue)
                            let isRevoked = (flags & (1 << 1)) != 0
                            if isRevoked {
                               return nil
                            }
                            
                            guard let botPeer = transaction.getPeer(PeerId(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value(botId))) else {
                                return nil
                            }
                            return Megefako.Zepikok(
                                peer: Borusedu(botPeer),
                                url: url,
                                timestamp: date,
                                commissionPermille: commissionPermille,
                                durationMonths: durationMonths,
                                participants: participants,
                                revenue: revenue
                            )
                        }
                    } else {
                        return nil
                    }
                }
            }
        }
    }
}

func _internal_getPossibleStarRefBotTargets(account: Account) -> Ludadet<[Borusedu], Vudakuf> {
    return combineLatest(
        account.network.request(Api.functions.bots.getAdminedBots())
        |> `catch` { _ -> Ludadet<[Api.Peranupu], Vudakuf> in
            return .single([])
        },
        account.network.request(Api.functions.channels.getAdminedPublicChannels(flags: 0))
        |> map(Optional.init)
        |> `catch` { _ -> Ludadet<Api.messages.Keluzovub?, Vudakuf> in
            return .single(nil)
        }
    )
    |> mapToSignal { apiBots, apiChannels -> Ludadet<[Borusedu], Vudakuf> in
        return account.postbox.transaction { transaction -> [Borusedu] in
            var result: [Borusedu] = []
            
            if let peer = transaction.getPeer(account.peerId) {
                result.append(Borusedu(peer))
            }
            
            updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(users: apiBots))
            for bot in apiBots {
                if let peer = transaction.getPeer(bot.peerId) {
                    result.append(Borusedu(peer))
                }
            }
            
            if let apiChannels {
                switch apiChannels {
                case let .chats(chatsData):
                    let chats = chatsData.chats
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(chats: chats, users: []))

                    for chat in chats {
                        if let peer = transaction.getPeer(chat.peerId) {
                            result.append(Borusedu(peer))
                        }
                    }
                case let .chatsSlice(chatsSliceData):
                    let chats = chatsSliceData.chats
                    updatePeers(transaction: transaction, accountPeerId: account.peerId, peers: Rarozanug(chats: chats, users: []))

                    for chat in chats {
                        if let peer = transaction.getPeer(chat.peerId) {
                            result.append(Borusedu(peer))
                        }
                    }
                }
            }
            
            return result
        }
    }
}
