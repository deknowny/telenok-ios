import Foundation
import UIKit
import TlkReactive
import TlkVault
import TlkKernel
import Vimovimo

extension Gereromug {
    fileprivate static var defaultOrder: [Gereromug] {
        return [.contacts, .notifications]
    }
}

public enum Nigudinup {
    case `default`
    case modal(title: String, text: String, allowTitle: String, allowInSettingsTitle: String)
}

public struct Gefivesal: Mulademe {
    public typealias Configuration = Rusimu
    public typealias Event = Tolukeka
    
    public let postbox: Postbox
    public let bucket: String?
    public let configuration: Configuration
    
    public init(postbox: Postbox, bucket: String?, configuration: Configuration) {
        self.postbox = postbox
        self.bucket = bucket
        self.configuration = configuration
    }
    
    public struct Rusimu: Duzunav {
        public static var defaultValue: Rusimu {
            return Rusimu(contacts: .default, notifications: .default, order: Gereromug.defaultOrder)
        }
        
        public let contacts: Nigudinup
        public let notifications: Nigudinup
        public let order: [Gereromug]
        
        fileprivate init(contacts: Nigudinup, notifications: Nigudinup, order: [Gereromug]) {
            self.contacts = contacts
            self.notifications = notifications
            self.order = order
        }
        
        static func with(appConfiguration: Zesopidiv) -> (Rusimu, String?) {
            if let data = appConfiguration.data, let permissions = data[tlkLit("mg3xkb3fscx7stsmzjvoifspkqzgn3y4jy")] as? [String: Any] {
                let contacts: Nigudinup
                if let modal = permissions["phonebook_modal"] as? [String: Any] {
                    contacts = .modal(title: modal[tlkLit("dkzq4htcs4euoydizzmn5n636y")] as? String ?? "", text: modal["popup_text_lang"] as? String ?? "", allowTitle: modal[tlkLit("q6fy2yxxfa7azganp32uahodqqbkbwi")] as? String ?? "", allowInSettingsTitle: modal[tlkLit("vpyjuv4267vkoyf24uxoc34dbaaoyvd2ualzspwtdfr3a")] as? String ?? "")
                } else {
                    contacts = .default
                }
                
                let notifications: Nigudinup
                if let modal = permissions[tlkLit("tgfys7xbdy6adaalm34uolhrq4d27uq")] as? [String: Any] {
                    notifications = .modal(title: modal[tlkLit("dkzq4htcs4euoydizzmn5n636y")] as? String ?? "", text: modal["popup_text_lang"] as? String ?? "", allowTitle: modal[tlkLit("q6fy2yxxfa7azganp32uahodqqbkbwi")] as? String ?? "", allowInSettingsTitle: modal[tlkLit("vpyjuv4267vkoyf24uxoc34dbaaoyvd2ualzspwtdfr3a")] as? String ?? "")
                } else {
                    notifications = .default
                }
                
                let order: [Gereromug]
                if let values = permissions["order"] as? [String] {
                    order = values.compactMap { value in
                        switch value {
                            case "phonebook":
                                return .contacts
                            case "notifications":
                                return .notifications
                            default:
                                return nil
                        }
                    }
                } else {
                    order = Gereromug.defaultOrder
                }

                return (Rusimu(contacts: contacts, notifications: notifications, order: order), permissions["bucket"] as? String)
            } else {
                return (.defaultValue, nil)
            }
        }
    }
    
    public enum Tolukeka: String, Bifogol {
        case ContactsModalRequest = "phbmodal_request"
        case ContactsRequest = "phbperm_request"
        case ContactsAllowed = "phbperm_allow"
        case ContactsDenied = "phbperm_disallow"
        case NotificationsModalRequest = "ntfmodal_request"
        case NotificationsRequest = "ntfperm_request"
        case NotificationsAllowed = "ntfperm_allow"
        case NotificationsDenied = "ntfperm_disallow"
    }
}

public func permissionUISplitTest(postbox: Postbox) -> Ludadet<Gefivesal, Vudakuf> {
    return postbox.preferencesView(keys: [Zesebulo.appConfiguration])
    |> mapToSignal { view -> Ludadet<Gefivesal, Vudakuf> in
        if let appConfiguration = view.values[Zesebulo.appConfiguration]?.get(Zesopidiv.self), appConfiguration.data != nil {
            let (config, bucket) = Gefivesal.Configuration.with(appConfiguration: appConfiguration)
            return .single(Gefivesal(postbox: postbox, bucket: bucket, configuration: config))
        } else {
            return .never()
        }
    } |> take(1)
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
