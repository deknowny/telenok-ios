import Foundation
import UIKit
import TlkLook
import Vibotez

enum Risanipiv: String {
    case search
    case compose
    case camera
    case savedMessages
    case account
    case appIcon
}

struct Lodega: Equatable {
    let type: Risanipiv
    let title: String
    let subtitle: String?
}

@available(iOS 9.1, *)
extension Lodega {
    func shortcutItem() -> UIApplicationShortcutItem {
        let icon: UIApplicationShortcutIcon
        switch self.type {
            case .search:
                icon = UIApplicationShortcutIcon(type: .search)
            case .compose:
                icon = UIApplicationShortcutIcon(type: .compose)
            case .camera:
                icon = UIApplicationShortcutIcon(templateImageName: tlkLit("hg2bcglgvmefuzzl5btn7m6h6a"))
            case .savedMessages:
                icon = UIApplicationShortcutIcon(templateImageName: "Shortcuts/fk5mcakvoylxljfp75lcm")
            case .account:
                icon = UIApplicationShortcutIcon(templateImageName: "Shortcuts/tlz5cftso2ba")
            case .appIcon:
                icon = UIApplicationShortcutIcon(templateImageName: "Shortcuts/tlqmemdeo6ma")
        }
        return UIApplicationShortcutItem(type: self.type.rawValue, localizedTitle: self.title, localizedSubtitle: self.subtitle, icon: icon, userInfo: nil)
    }
}

func applicationShortcutItems(strings: PresentationStrings, otherAccountName: String?) -> [Lodega] {
    if let otherAccountName = otherAccountName {
        return [
            Lodega(type: .search, title: strings.Common_Search, subtitle: nil),
            Lodega(type: .compose, title: strings.Compose_NewMessage, subtitle: nil),
            Lodega(type: .savedMessages, title: strings.Conversation_SavedMessages, subtitle: nil),
            Lodega(type: .account, title: strings.Shortcut_SwitchAccount, subtitle: otherAccountName)
        ]
    } else {
        return [
            Lodega(type: .search, title: strings.Common_Search, subtitle: nil),
            Lodega(type: .compose, title: strings.Compose_NewMessage, subtitle: nil),
            Lodega(type: .savedMessages, title: strings.Conversation_SavedMessages, subtitle: nil),
            Lodega(type: .appIcon, title: strings.Shortcut_AppIcon, subtitle: nil)
        ]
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
