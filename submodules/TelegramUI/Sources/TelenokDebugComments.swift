import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TlkKernel
import TlkAccountHub
import AppBundle
import Mesebu
import TelenokFeedScreen

#if targetEnvironment(simulator)
/// Simulator only: a post's comments screen without signing in, on the test discussion of TelenokDebugDiscussion
/// (an offline account over a throwaway postbox; nothing is sent to or read from a server). Launch arguments:
/// `-telenok.debug.comments YES`; `-telenok.debug.language ru|en` downloads and applies Telegram's language pack (no
/// account needed) and picks the discussion's language; `-telenok.debug.reply 5` answers comment 5 at once, as a swipe
/// does.
func telenokDebugCommentsIfRequested(sharedContext: Zuvigo, unauthorizedAccount: Nefisul, navigationController: NavigationController) {
    let defaults = UserDefaults.standard
    guard defaults.bool(forKey: "telenok.debug.comments") else {
        return
    }
    let language = defaults.string(forKey: "telenok.debug.language")
    let replyTo = defaults.string(forKey: "telenok.debug.reply").flatMap { Int32($0) }
    let russian = language == "ru"

    let applyLanguage: Ludadet<Void, Vudakuf>
    if let language {
        applyLanguage = Sosurelo(account: unauthorizedAccount).localization.downloadAndApplyLocalization(accountManager: sharedContext.accountManager, languageCode: language)
        |> `catch` { _ -> Ludadet<Void, Vudakuf> in
            return .complete()
        }
        |> then(.single(Void()))
        |> take(1)
        |> timeout(20.0, queue: Tafomefe.mainQueue(), alternate: .single(Void()))
    } else {
        applyLanguage = .single(Void())
    }

    let rootPath = NSTemporaryDirectory() + "telenok-debug-comments-" + UUID().uuidString
    try? FileManager.default.createDirectory(atPath: rootPath, withIntermediateDirectories: true, attributes: nil)
    let accountManager: Dagotudol<Pezivosos> = setupAccountManager(basePath: rootPath + tlkLit("6llazjrfwsx56i2uw7k4fwzqcajrs"), isTemporary: true, isReadOnly: false, useCaches: false, removeDatabaseOnError: true)
    telenokDebugRetained.append(accountManager)
    // Every connection of the offline account goes to a closed loopback port.
    let hermetic = accountManager.transaction { transaction -> Void in
        let _ = updateProxySettingsInteractively(transaction: transaction, { _ in
            let loopback = Visobe(host: "127.0.0.1", port: 1, connection: .socks5(username: nil, password: nil))
            return TlkProxyPrefs(enabled: true, servers: [loopback], activeServer: loopback, useForCalls: false)
        })
    }

    let stickerData = getAppBundle().url(forResource: "HandWaveEmoji", withExtension: "tgs").flatMap { try? Data(contentsOf: $0) }
    let photo = telenokDebugPhoto()

    let _ = (applyLanguage
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return hermetic
    }
    |> take(1)
    |> mapToSignal { _ -> Ludadet<TelenokDebugDiscussion?, Vudakuf> in
        return telenokDebugDiscussion(accountManager: accountManager, networkArguments: sharedContext.networkArguments, rootPath: rootPath, russian: russian, stickerData: stickerData, photo: photo)
    }
    |> deliverOnMainQueue).startStandalone(next: { [weak navigationController] discussion in
        guard let discussion, let navigationController else {
            return
        }
        let context = Legugulu(sharedContext: sharedContext, account: discussion.account, limitsConfiguration: .defaultValue, contentSettings: .default, appConfiguration: .defaultValue, availableReplyColors: Tadotis(hash: 0, options: []), availableProfileColors: Tadotis(hash: 0, options: []), temp: true)
        telenokDebugRetained.append(context)
        telenokFeedOpenDebugComments(context: context, navigationController: navigationController, postId: discussion.postId, thread: discussion.thread, admins: discussion.admins, replyTo: replyTo)
    })
}

private var telenokDebugRetained: [AnyObject] = []

/// A photo for the test discussion: a misty forest drawn in place (no picture of anyone's).
private func telenokDebugPhoto() -> (data: Data, width: Int32, height: Int32)? {
    let size = CGSize(width: 1280.0, height: 960.0)
    let image = generateImage(size, opaque: true, scale: 1.0, rotatedContext: { size, context in
        let colors = [UIColor(rgb: 0xC9D6CF).cgColor, UIColor(rgb: 0x5E7F6E).cgColor, UIColor(rgb: 0x23382E).cgColor] as CFArray
        var locations: [CGFloat] = [0.0, 0.55, 1.0]
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: &locations) {
            context.drawLinearGradient(gradient, start: CGPoint(), end: CGPoint(x: 0.0, y: size.height), options: [])
        }
        // Trunks, darker the nearer they are.
        let trunks: [(CGFloat, CGFloat, CGFloat)] = [(120.0, 70.0, 0.35), (330.0, 46.0, 0.25), (520.0, 90.0, 0.55), (760.0, 38.0, 0.2), (930.0, 110.0, 0.65), (1150.0, 60.0, 0.4)]
        for (x, width, alpha) in trunks {
            context.setFillColor(UIColor(rgb: 0x1B120C).withAlphaComponent(alpha).cgColor)
            context.fill(CGRect(x: x, y: 0.0, width: width, height: size.height))
        }
        // The fog over them.
        let fog = [UIColor.white.withAlphaComponent(0.0).cgColor, UIColor.white.withAlphaComponent(0.45).cgColor, UIColor.white.withAlphaComponent(0.0).cgColor] as CFArray
        var fogLocations: [CGFloat] = [0.0, 0.5, 1.0]
        if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: fog, locations: &fogLocations) {
            context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: size.height * 0.35), end: CGPoint(x: 0.0, y: size.height * 0.8), options: [])
        }
    })
    guard let data = image?.jpegData(compressionQuality: 0.85) else {
        return nil
    }
    return (data, 1280, 960)
}
#endif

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
