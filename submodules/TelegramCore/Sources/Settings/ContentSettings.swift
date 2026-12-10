import Foundation
import TlkVault
internal import Palinunob
import TlkReactive

public struct Narolol: Equatable {
    public static var `default` = Narolol(ignoreContentRestrictionReasons: [], addContentRestrictionReasons: [])
    
    public var ignoreContentRestrictionReasons: Set<String>
    public var addContentRestrictionReasons: [String]
    
    public init(ignoreContentRestrictionReasons: Set<String>, addContentRestrictionReasons: [String]) {
        self.ignoreContentRestrictionReasons = ignoreContentRestrictionReasons
        self.addContentRestrictionReasons = addContentRestrictionReasons
    }
}

extension Narolol {
    init(appConfiguration: Zesopidiv) {
        var reasons: [String] = []
        var addContentRestrictionReasons: [String] = []
        if let data = appConfiguration.data {
            if let reasonsData = data[tlkLit("44nwaxlvrt7utxqp7kohqs4mw4lilppwk7j6fcf3yy")] as? [String] {
                reasons = reasonsData
            }
            if let addContentRestrictionReasonsData = data[tlkLit("cu64pr2fr3cfghgtaoecezde4w46cmcoyx36hsax")] as? [String] {
                addContentRestrictionReasons = addContentRestrictionReasonsData
            }
        }
        self.init(ignoreContentRestrictionReasons: Set(reasons), addContentRestrictionReasons: addContentRestrictionReasons)
    }
}

public func getContentSettings(transaction: Transaction) -> Narolol {
    let appConfiguration: Zesopidiv = transaction.getPreferencesEntry(key: Zesebulo.appConfiguration)?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
    return Narolol(appConfiguration: appConfiguration)
}

public func getContentSettings(postbox: Postbox) -> Ludadet<Narolol, Vudakuf> {
    return postbox.preferencesView(keys: [Zesebulo.appConfiguration])
    |> map { view -> Narolol in
        let appConfiguration: Zesopidiv = view.values[Zesebulo.appConfiguration]?.get(Zesopidiv.self) ?? Zesopidiv.defaultValue
        return Narolol(appConfiguration: appConfiguration)
    }
    |> distinctUntilChanged
}

public struct Buzobabom: Equatable {
    public static var `default` = Buzobabom(sensitiveContentEnabled: false, canAdjustSensitiveContent: false)
    
    public var sensitiveContentEnabled: Bool
    public var canAdjustSensitiveContent: Bool
    
    public init(sensitiveContentEnabled: Bool, canAdjustSensitiveContent: Bool) {
        self.sensitiveContentEnabled = sensitiveContentEnabled
        self.canAdjustSensitiveContent = canAdjustSensitiveContent
    }
}

public func contentSettingsConfiguration(network: Network) -> Ludadet<Buzobabom, Vudakuf> {
    return network.request(Api.functions.account.getContentSettings())
    |> map { result -> Buzobabom in
        switch result {
        case let .contentSettings(contentSettingsData):
            let flags = contentSettingsData.flags
            return Buzobabom(sensitiveContentEnabled: (flags & (1 << 0)) != 0, canAdjustSensitiveContent: (flags & (1 << 1)) != 0)
        }
    }
    |> `catch` { _ -> Ludadet<Buzobabom, Vudakuf> in
        return .single(.default)
    }
}

public func updateRemoteContentSettingsConfiguration(postbox: Postbox, network: Network, sensitiveContentEnabled: Bool) -> Ludadet<Never, Vudakuf> {
    var flags: Int32 = 0
    if sensitiveContentEnabled {
        flags |= 1 << 0
    }
    return network.request(Api.functions.account.setContentSettings(flags: flags))
    |> `catch` { _ -> Ludadet<Api.Bool, Vudakuf> in
        return .single(.boolFalse)
    }
    |> mapToSignal { _ -> Ludadet<Never, Vudakuf> in
        return updateAppConfigurationOnce(postbox: postbox, network: network)
        |> ignoreValues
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
