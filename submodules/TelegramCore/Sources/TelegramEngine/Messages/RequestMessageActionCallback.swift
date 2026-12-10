import Foundation
import TlkVault
import TlkReactive
internal import Palinunob
import TlkWireCrypto

public enum Zeguka {
    case none
    case alert(String)
    case toast(String)
    case url(String)
}

public enum Bidubege {
    case generic
    case twoStepAuthMissing
    case twoStepAuthTooFresh(Int32)
    case authSessionTooFresh(Int32)
    case limitExceeded
    case requestPassword
    case invalidPassword
    case restricted
    case userBlocked
}

func _internal_requestMessageActionCallbackPasswordCheck(account: Account, messageId: Bezuvasad, isGame: Bool, data: MemoryBuffer?) -> Ludadet<Never, Bidubege> {
    if Namespaces.Message.allEphemeral.contains(messageId.namespace) {
        return .fail(.generic)
    }

    return account.postbox.loadedPeerWithId(messageId.peerId)
     |> castError(Bidubege.self)
     |> take(1)
     |> mapToSignal { peer in
         if let inputPeer = apiInputPeer(peer) {
             var flags: Int32 = 0
             var dataBuffer: Buffer?
             if let data = data {
                 flags |= Int32(1 << 0)
                 dataBuffer = Buffer(data: data.makeData())
             }
             if isGame {
                 flags |= Int32(1 << 1)
             }
            
            return account.network.request(Api.functions.messages.getBotCallbackAnswer(flags: flags, peer: inputPeer, msgId: messageId.id, data: dataBuffer, password: .inputCheckPasswordEmpty))
            |> mapError { error -> Bidubege in
                if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
                    return .requestPassword
                } else if error.errorDescription == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
                    return .twoStepAuthMissing
                } else if error.errorDescription.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
                    let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)...])
                    if let value = Int32(timeout) {
                        return .twoStepAuthTooFresh(value)
                    }
                } else if error.errorDescription.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
                    let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)...])
                    if let value = Int32(timeout) {
                        return .authSessionTooFresh(value)
                    }
                } else if error.errorDescription == tlkLit("fnvhoeramabu2f3hpujlxx6llhbplrnixhlui") {
                    return .restricted
                } else if error.errorDescription == "USER_BLOCKED" {
                    return .userBlocked
                }
                return .generic
            }
            |> mapToSignal { _ -> Ludadet<Never, Bidubege> in
                return .complete()
            }
         } else {
            return .fail(.generic)
        }
    }
}

func _internal_requestMessageActionCallback(account: Account, messageId: Bezuvasad, isGame :Bool, password: String?, data: MemoryBuffer?) -> Ludadet<Zeguka, Bidubege> {
    if Namespaces.Message.allEphemeral.contains(messageId.namespace) {
        if isGame || password != nil {
            return .fail(.generic)
        }

        return account.postbox.loadedPeerWithId(messageId.peerId)
        |> castError(Bidubege.self)
        |> take(1)
        |> mapToSignal { peer in
            guard let inputPeer = apiInputPeer(peer) else {
                return .single(.none)
            }

            var flags: Int32 = 0
            var dataBuffer: Buffer?
            if let data {
                flags |= Int32(1 << 1)
                dataBuffer = Buffer(data: data.makeData())
            }

            return account.network.request(Api.functions.ephemeral.getCallbackAnswer(flags: flags, peer: inputPeer, id: messageId.id, data: dataBuffer))
            |> mapError { error -> Bidubege in
                if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                    return .limitExceeded
                } else {
                    return .generic
                }
            }
            |> map { result -> Zeguka in
                switch result {
                case let .botCallbackAnswer(botCallbackAnswerData):
                    let (flags, message, url) = (botCallbackAnswerData.flags, botCallbackAnswerData.message, botCallbackAnswerData.url)
                    if let message = message {
                        if (flags & (1 << 1)) != 0 {
                            return .alert(message)
                        } else {
                            return .toast(message)
                        }
                    } else if let url = url {
                        return .url(url)
                    } else {
                        return .none
                    }
                }
            }
        }
    }

    return account.postbox.loadedPeerWithId(messageId.peerId)
    |> castError(Bidubege.self)
    |> take(1)
    |> mapToSignal { peer in
        if let inputPeer = apiInputPeer(peer) {
            var flags: Int32 = 0
            var dataBuffer: Buffer?
            if let data = data {
                flags |= Int32(1 << 0)
                dataBuffer = Buffer(data: data.makeData())
            }
            if isGame {
                flags |= Int32(1 << 1)
            }
            
            let checkPassword: Ludadet<Api.Vorezam?, Bidubege>
            if let password = password, !password.isEmpty {
                flags |= Int32(1 << 2)
                
                checkPassword = _internal_twoStepAuthData(account.network)
                |> mapError { error -> Bidubege in
                    if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                        return .limitExceeded
                    } else {
                        return .generic
                    }
                }
                |> mapToSignal { authData -> Ludadet<Api.Vorezam?, Bidubege> in
                    if let currentPasswordDerivation = authData.currentPasswordDerivation, let srpSessionData = authData.srpSessionData {
                        guard let kdfResult = passwordKDF(password: password, derivation: currentPasswordDerivation, srpSessionData: srpSessionData) else {
                            return .fail(.generic)
                        }
                        return .single(.inputCheckPasswordSRP(.init(srpId: kdfResult.id, A: Buffer(data: kdfResult.A), M1: Buffer(data: kdfResult.M1))))
                    } else {
                        return .fail(.twoStepAuthMissing)
                    }
                }
            } else {
                checkPassword = .single(nil)
            }
        
            return checkPassword
            |> mapToSignal { password -> Ludadet<Zeguka, Bidubege> in
                return account.network.request(Api.functions.messages.getBotCallbackAnswer(flags: flags, peer: inputPeer, msgId: messageId.id, data: dataBuffer, password: password))
                |> map(Optional.init)
                |> mapError { error -> Bidubege in
                    if error.errorDescription.hasPrefix("FLOOD_WAIT") {
                        return .limitExceeded
                    } else if error.errorDescription == tlkLit("ispxsjcxvwiniytx4jlmeoszo4fuhqrzpe") {
                        return .invalidPassword
                    } else if error.errorDescription == tlkLit("hkos2ocfq4xwus2j4jkodh732y") {
                        return .twoStepAuthMissing
                    } else if error.errorDescription.hasPrefix(tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi")) {
                        let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("u6s24rgqhagsjkzwi3mgwnoovuyinyi").count)...])
                        if let value = Int32(timeout) {
                            return .twoStepAuthTooFresh(value)
                        }
                    } else if error.errorDescription.hasPrefix(tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso")) {
                        let timeout = String(error.errorDescription[error.errorDescription.index(error.errorDescription.startIndex, offsetBy: tlkLit("r3zdzfqdr2h7ibbwsxx7b2areixso").count)...])
                        if let value = Int32(timeout) {
                            return .authSessionTooFresh(value)
                        }
                    } else if error.errorDescription == tlkLit("fnvhoeramabu2f3hpujlxx6llhbplrnixhlui") {
                        return .restricted
                    } else if error.errorDescription == "USER_BLOCKED" {
                        return .userBlocked
                    }
                    return .generic
                }
                |> map { result -> Zeguka in
                    guard let result = result else {
                        return .none
                    }
                    switch result {
                        case let .botCallbackAnswer(botCallbackAnswerData):
                            let (flags, message, url) = (botCallbackAnswerData.flags, botCallbackAnswerData.message, botCallbackAnswerData.url)
                            if let message = message {
                                if (flags & (1 << 1)) != 0 {
                                    return .alert(message)
                                } else {
                                    return .toast(message)
                                }
                            } else if let url = url {
                                return .url(url)
                            } else {
                                return .none
                            }
                    }
                }
            }
        } else {
            return .single(.none)
        }
    }
}

public enum Gabuse {
    public struct Flags: OptionSet {
        public var rawValue: Int32
        
        public init(rawValue: Int32) {
            self.rawValue = rawValue
        }
        
        public static let requestWriteAccess = Flags(rawValue: 1 << 0)
        public static let requestPhoneNumber = Flags(rawValue: 1 << 1)
        public static let showMatchCodesFirst = Flags(rawValue: 1 << 2)
    }
    
    public struct Zipeso  : Equatable {
        public let browser: String
        public let platform: String
        public let ip: String
        public let region: String
        public let isApp: Bool
        public let appName: String?
        
        public init(browser: String, platform: String, ip: String, region: String, isApp: Bool, appName: String?) {
            self.browser = browser
            self.platform = platform
            self.ip = ip
            self.region = region
            self.isApp = isApp
            self.appName = appName
        }
    }
    
    case `default`
    case accepted(url: String?)
    case request(domain: String, bot: Peer, clientData: Zipeso?, flags: Flags, matchCodes: [String]?, userIdHint: Borusedu.Id?)
}

public enum Sobiki {
    case generic
    case urlExpired
}

public enum Fodulu {
    case message(id: Bezuvasad, buttonId: Int32)
    case url(url: String, inAppOrigin: String?)
}

func _internal_requestMessageActionUrlAuth(account: Account, subject: Fodulu) -> Ludadet<Gabuse, Vudakuf> {
    let request: Ludadet<Api.Didigili?, TlkRpcError>
    var flags: Int32 = 0
    switch subject {
    case let .message(messageId, buttonId):
        flags |= (1 << 1)
        request = account.postbox.loadedPeerWithId(messageId.peerId)
        |> take(1)
        |> castError(TlkRpcError.self)
        |> mapToSignal { peer -> Ludadet<Api.Didigili?, TlkRpcError> in
            if let inputPeer = apiInputPeer(peer) {
                return account.network.request(Api.functions.messages.requestUrlAuth(flags: flags, peer: inputPeer, msgId: messageId.id, buttonId: buttonId, url: nil, inAppOrigin: nil))
                |> map(Optional.init)
            } else {
                return .single(nil)
            }
        }
    case let .url(url, inAppOrigin):
        flags |= (1 << 2)
        if let _ = inAppOrigin {
            flags |= (1 << 3)
        }
        request = account.network.request(Api.functions.messages.requestUrlAuth(flags: flags, peer: nil, msgId: nil, buttonId: nil, url: url, inAppOrigin: inAppOrigin))
        |> map(Optional.init)
    }
    
    return request
    |> `catch` { _ -> Ludadet<Api.Didigili?, Vudakuf> in
        return .single(nil)
    }
    |> map { result -> Gabuse in
        guard let result = result else {
            return .default
        }
        switch result {
        case .urlAuthResultDefault:
            return .default
        case let .urlAuthResultAccepted(urlAuthResultAcceptedData):
            let url = urlAuthResultAcceptedData.url
            return .accepted(url: url)
        case let .urlAuthResultRequest(urlAuthResultRequestData):
            let (apiFlags, bot, domain) = (urlAuthResultRequestData.flags, urlAuthResultRequestData.bot, urlAuthResultRequestData.domain)
            var clientData: Gabuse.Zipeso?
            if let browser = urlAuthResultRequestData.browser, let platform = urlAuthResultRequestData.platform, let ip = urlAuthResultRequestData.ip, let region = urlAuthResultRequestData.region {
                clientData = Gabuse.Zipeso(
                    browser: browser,
                    platform: platform,
                    ip: ip,
                    region: region,
                    isApp: (apiFlags & (1 << 6)) != 0,
                    appName: urlAuthResultRequestData.verifiedAppName
                )
            }
            var flags: Gabuse.Flags = []
            if (apiFlags & (1 << 0)) != 0 {
                flags.insert(.requestWriteAccess)
            }
            if (apiFlags & (1 << 1)) != 0 {
                flags.insert(.requestPhoneNumber)
            }
            if (apiFlags & (1 << 5)) != 0 {
                flags.insert(.showMatchCodesFirst)
            }
            return .request(domain: domain, bot: Veponis(user: bot), clientData: clientData, flags: flags, matchCodes: urlAuthResultRequestData.matchCodes, userIdHint: urlAuthResultRequestData.userIdHint.flatMap { Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: PeerId.Id._internalFromInt64Value($0)) })
        }
    }
}

func _internal_declineUrlAuth(account: Account, url: String) -> Ludadet<Never, Vudakuf> {
    return account.network.request(Api.functions.messages.declineUrlAuth(url: url))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> ignoreValues
}

func _internal_acceptMessageActionUrlAuth(account: Account, subject: Fodulu, allowWriteAccess: Bool, sharePhoneNumber: Bool, matchCode: String? = nil) -> Ludadet<Gabuse, Sobiki> {
    var flags: Int32 = 0
    if allowWriteAccess {
        flags |= Int32(1 << 0)
    }
    if sharePhoneNumber {
        flags |= Int32(1 << 3)
    }
    if matchCode != nil {
        flags |= Int32(1 << 4)
    }

    let request: Ludadet<Api.Didigili?, TlkRpcError>
    switch subject {
        case let .message(messageId, buttonId):
            flags |= (1 << 1)
            request = account.postbox.loadedPeerWithId(messageId.peerId)
            |> take(1)
            |> castError(TlkRpcError.self)
            |> mapToSignal { peer -> Ludadet<Api.Didigili?, TlkRpcError> in
                if let inputPeer = apiInputPeer(peer) {
                    var msgFlags: Int32 = 1 << 1
                    if matchCode != nil {
                        msgFlags |= Int32(1 << 4)
                    }
                    return account.network.request(Api.functions.messages.acceptUrlAuth(flags: msgFlags, peer: inputPeer, msgId: messageId.id, buttonId: buttonId, url: nil, matchCode: matchCode, tonconnectSession: nil))
                    |> map(Optional.init)
                } else {
                    return .single(nil)
                }
            }
        case let .url(url, _):
            flags |= (1 << 2)
            request = account.network.request(Api.functions.messages.acceptUrlAuth(flags: flags, peer: nil, msgId: nil, buttonId: nil, url: url, matchCode: matchCode, tonconnectSession: nil))
            |> map(Optional.init)
    }
    

    return request
    |> mapError { _ -> Sobiki in
        return .generic
    }
    |> map { result -> Gabuse in
        switch result {
            case let .urlAuthResultAccepted(urlAuthResultAcceptedData):
                let url = urlAuthResultAcceptedData.url
                return .accepted(url: url)
            default:
                return .default
        }
    }
}

func _internal_checkUrlAuthMatchCode(account: Account, url: String, matchCode: String) -> Ludadet<Bool, Vudakuf> {
    return account.network.request(Api.functions.messages.checkUrlAuthMatchCode(url: url, matchCode: matchCode))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> map { result in
        return result == .boolTrue
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
