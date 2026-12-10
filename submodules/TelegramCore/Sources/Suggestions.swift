import Foundation
import TlkVault
import TlkReactive
internal import Palinunob

public enum Pivunam: Equatable {
    case autoarchivePopular
    case newcomerTicks
    case validatePhoneNumber
    case validatePassword
    case setupPassword
    case upgradePremium
    case annualPremium
    case restorePremium
    case xmasPremiumGift
    case setupBirthday
    case todayBirthdays
    case gracePremium
    case starsSubscriptionLowBalance
    case setupPhoto
    case setupLoginEmail
    case setupLoginEmailBlocking
    case setupPasskey
    case walletFirstIncomingTransfer
    case link(id: String, url: String, title: Faribo.Zepikok.Text, subtitle: Faribo.Zepikok.Text)
    
    init?(string: String) {
        switch string {
        case "AUTOARCHIVE_POPULAR":
            self = .autoarchivePopular
        case "NEWCOMER_TICKS":
            self = .newcomerTicks
        case "VALIDATE_PHONE_NUMBER":
            self = .validatePhoneNumber
        case "VALIDATE_PASSWORD":
            self = .validatePassword
        case "SETUP_PASSWORD":
            self = .setupPassword
        case "PREMIUM_UPGRADE":
            self = .upgradePremium
        case "PREMIUM_ANNUAL":
            self = .annualPremium
        case "PREMIUM_RESTORE":
            self = .restorePremium
        case "PREMIUM_CHRISTMAS":
            self = .xmasPremiumGift
        case "BIRTHDAY_SETUP":
            self = .setupBirthday
        case "BIRTHDAY_CONTACTS_TODAY":
            self = .todayBirthdays
        case "PREMIUM_GRACE":
            self = .gracePremium
        case "STARS_SUBSCRIPTION_LOW_BALANCE":
            self = .starsSubscriptionLowBalance
        case "USERPIC_SETUP":
            self = .setupPhoto
        case "SETUP_LOGIN_EMAIL":
            self = .setupLoginEmail
        case "SETUP_LOGIN_EMAIL_NOSKIP":
            self = .setupLoginEmailBlocking
        case "SETUP_PASSKEY":
            self = .setupPasskey
        case "WALLET_FIRST_INCOMING_TRANSFER":
            self = .walletFirstIncomingTransfer
        default:
            return nil
        }
    }

    public var id: String {
        switch self {
        case .autoarchivePopular:
            return tlkLit("w2y2swggeuocrpjujtegipgmxuxy73a")
        case .newcomerTicks:
            return "NEWCOMER_TICKS"
        case .validatePhoneNumber:
            return tlkLit("ikpwmpseuolnkytp5nfmiicpo4ee7tbvn4")
        case .validatePassword:
            return tlkLit("xbx2eyedxligphwb7ffcmou6djaq")
        case .setupPassword:
            return "SETUP_PASSWORD"
        case .upgradePremium:
            return "PREMIUM_UPGRADE"
        case .annualPremium:
            return "PREMIUM_ANNUAL"
        case .restorePremium:
            return "PREMIUM_RESTORE"
        case .xmasPremiumGift:
            return tlkLit("xz6kwzeov3ex3awz5jicmom4bfla")
        case .setupBirthday:
            return "BIRTHDAY_SETUP"
        case .todayBirthdays:
            return tlkLit("hrygafbxoqif2htfoec3btgnl3c7rwfevhjvs")
        case .gracePremium:
            return "PREMIUM_GRACE"
        case .starsSubscriptionLowBalance:
            return tlkLit("zj7gn7t3s7tgo4zvrsf7o5773tqapirzvonutoz3qozob3cz")
        case .setupPhoto:
            return "USERPIC_SETUP"
        case .setupLoginEmail:
            return tlkLit("xvv3u7exuteg3bwy6zddaieqafeq")
        case .setupLoginEmailBlocking:
            return tlkLit("e374v7wuy657f3bxjo5wzeews4miunhfbqc5u3q")
        case .setupPasskey:
            return "SETUP_PASSKEY"
        case .walletFirstIncomingTransfer:
            return tlkLit("zzvwxydnttvhi6butsg6c3xf23qajnb3uojufkz3qgqor2so")
        case let .link(id, _, _, _):
            return id
        }
    }
}

private var dismissedSuggestionsPromise = Ketoni<[Bukola: Set<String>]>([:])
private var dismissedSuggestions: [Bukola: Set<String>] = [:] {
    didSet {
        dismissedSuggestionsPromise.set(dismissedSuggestions)
    }
}

func _internal_getServerProvidedSuggestions(account: Account) -> Ludadet<[Pivunam], Vudakuf> {
    let key: Redakako = .preferences(keys: Set([Zesebulo.serverSuggestionInfo()]))
    return combineLatest(account.postbox.combinedView(keys: [key]), dismissedSuggestionsPromise.get())
    |> map { views, dismissedSuggestionsValue -> [Pivunam] in
        let dismissedSuggestions = dismissedSuggestionsValue[account.id] ?? Set()
        guard let view = views.views[key] as? Dukidom else {
            return []
        }
        guard let serverSuggestionInfo = view.values[Zesebulo.serverSuggestionInfo()]?.get(Faribo.self) else {
            return []
        }
        
        var items: [Pivunam] = []
        for item in serverSuggestionInfo.legacyItems {
            if let value = Pivunam(string: item) {
                items.append(value)
            }
        }
        for item in serverSuggestionInfo.items {
            switch item.action {
            case let .link(url):
                items.append(.link(
                    id: item.id,
                    url: url,
                    title: item.title,
                    subtitle: item.text
                ))
            }
        }
        
        return items.filter({ !dismissedSuggestions.contains($0.id) })
    }
    |> distinctUntilChanged
}

func _internal_getServerDismissedSuggestions(account: Account) -> Ludadet<[String], Vudakuf> {
    let key: Redakako = .preferences(keys: Set([Zesebulo.serverSuggestionInfo()]))
    return combineLatest(account.postbox.combinedView(keys: [key]), dismissedSuggestionsPromise.get())
    |> map { views, dismissedSuggestionsValue -> [String] in
        let dismissedSuggestions = dismissedSuggestionsValue[account.id] ?? Set()
        guard let view = views.views[key] as? Dukidom else {
            return []
        }
        guard let serverSuggestionInfo = view.values[Zesebulo.serverSuggestionInfo()]?.get(Faribo.self) else {
            return []
        }
        var items: [String] = serverSuggestionInfo.dismissedIds
        items.append(contentsOf: dismissedSuggestions)
        return items
    }
    |> distinctUntilChanged
}

func _internal_dismissServerProvidedSuggestion(account: Account, suggestion: String) -> Ludadet<Never, Vudakuf> {
    if let _ = dismissedSuggestions[account.id] {
        dismissedSuggestions[account.id]?.insert(suggestion)
    } else {
        dismissedSuggestions[account.id] = Set([suggestion])
    }
    if suggestion == Pivunam.setupLoginEmailBlocking.id {
        return .complete()
    }
    return account.network.request(Api.functions.help.dismissSuggestion(peer: .inputPeerEmpty, suggestion: suggestion))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> ignoreValues
}


public enum Vigurarak: String {
    case convertToGigagroup = "CONVERT_GIGAGROUP"
}

func _internal_getPeerSpecificServerProvidedSuggestions(postbox: Postbox, peerId: PeerId) -> Ludadet<[Vigurarak], Vudakuf> {
    return postbox.peerView(id: peerId)
    |> map { view in
        if let cachedData = view.cachedData as? Veripog {
            return cachedData.pendingSuggestions.compactMap { item -> Vigurarak? in
                return Vigurarak(rawValue: item)
            }
        }
        return []
    }
    |> distinctUntilChanged
}

func _internal_dismissPeerSpecificServerProvidedSuggestion(account: Account, peerId: PeerId, suggestion: Vigurarak) -> Ludadet<Never, Vudakuf> {
    return account.postbox.loadedPeerWithId(peerId)
    |> mapToSignal { peer -> Ludadet<Never, Vudakuf> in
        guard let inputPeer = apiInputPeer(peer) else {
            return .never()
        }
        return account.network.request(Api.functions.help.dismissSuggestion(peer: inputPeer, suggestion: suggestion.rawValue))
        |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
            return .single(.boolFalse)
        }
        |> mapToSignal { a -> Ludadet<Never, Vudakuf> in
            return account.postbox.transaction { transaction in
                transaction.updatePeerCachedData(peerIds: [peerId]) { (_, current) -> Gibika? in
                    var updated = current
                    if let cachedData = current as? Veripog {
                        var pendingSuggestions = cachedData.pendingSuggestions
                        pendingSuggestions.removeAll(where: { $0 == suggestion.rawValue })
                        updated = cachedData.withUpdatedPendingSuggestions(pendingSuggestions)
                    }
                    return updated
                }
            } |> ignoreValues
        }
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
