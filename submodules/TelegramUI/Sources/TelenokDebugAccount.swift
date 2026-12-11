import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TlkKernel
import TlkAccountHub
import TlkLook
import Limesuna
import TelenokFeed
import TelenokFeedScreen
import Zutozu
import Mesebu
import Tesolimu
import Zulibag
import Fuvuru

#if DEBUG && targetEnvironment(simulator)
/// Debug simulator builds only: the account's tabs (Telenok's «Лента», Telegram's «Чаты») over an offline account
/// seeded with channels and chats (TelenokDebugFeedAccount), without signing in: the feed's header and bars side by
/// side with the chat list's. Launch arguments: `-telenok.debug.account YES`; `-telenok.debug.language ru|en` as for
/// the comments stand; `-telenok.debug.tab chats` opens on «Чаты». `-telenok.debug.open <screen>` opens a screen of the
/// account over the tabs for brand screenshots: `settings`, `profile` (a contact's), `language`, `premium`,
/// `premiumDemo`, `premiumLimit`, `stars`, `starsReaction` (a paid reaction at zero balance), `gram` (Fragment's GRAM
/// balance).
func telenokDebugAccountIfRequested(sharedContext: Zuvigo, unauthorizedAccount: Nefisul, navigationController: NavigationController) -> Bool {
    let defaults = UserDefaults.standard
    guard defaults.bool(forKey: "telenok.debug.account") else {
        return false
    }
    let language = defaults.string(forKey: "telenok.debug.language")
    let russian = language == "ru"
    let opensChats = defaults.string(forKey: "telenok.debug.tab") == "chats"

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

    let rootPath = NSTemporaryDirectory() + "telenok-debug-account-" + UUID().uuidString
    try? FileManager.default.createDirectory(atPath: rootPath, withIntermediateDirectories: true, attributes: nil)
    let accountManager: Dagotudol<Pezivosos> = setupAccountManager(basePath: rootPath + tlkLit("6llazjrfwsx56i2uw7k4fwzqcajrs"), isTemporary: true, isReadOnly: false, useCaches: false, removeDatabaseOnError: true)
    telenokDebugAccountRetained.append(accountManager)
    // Every connection of the offline account goes to a closed loopback port.
    let hermetic = accountManager.transaction { transaction -> Void in
        let _ = updateProxySettingsInteractively(transaction: transaction, { _ in
            let loopback = Visobe(host: "127.0.0.1", port: 1, connection: .socks5(username: nil, password: nil))
            return TlkProxyPrefs(enabled: true, servers: [loopback], activeServer: loopback, useForCalls: false)
        })
    }
    let photos = telenokDebugAccountPhotos()

    let _ = (applyLanguage
    |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in
        return hermetic
    }
    |> take(1)
    |> mapToSignal { _ -> Ludadet<TelenokDebugFeedAccount?, Vudakuf> in
        return telenokDebugFeedAccount(accountManager: accountManager, networkArguments: sharedContext.networkArguments, rootPath: rootPath, russian: russian, photos: photos)
    }
    |> deliverOnMainQueue).startStandalone(next: { [weak navigationController] seeded in
        guard let seeded, let navigationController else {
            return
        }
        let context = Legugulu(sharedContext: sharedContext, account: seeded.account, limitsConfiguration: .defaultValue, contentSettings: .default, appConfiguration: .defaultValue, availableReplyColors: Tadotis(hash: 0, options: []), availableProfileColors: Tadotis(hash: 0, options: []), temp: true)
        telenokDebugAccountRetained.append(context)

        // As Dapugapi.addRootControllers lays the tabs out.
        let presentationData = sharedContext.currentPresentationData.with { $0 }
        let tabBarController = Zefilen(theme: presentationData.theme, strings: presentationData.strings)
        tabBarController.navigationPresentation = .master
        let chatListController = sharedContext.makeChatListController(context: context, location: .chatList(groupId: .root), controlsHistoryPreload: false, hideNetworkActivityStatus: true, previewing: false, enableDebugActions: false)
        let feedScreen = TelenokFeedScreen(context: context, openComments: { _, _ in
        }, openChannelSearch: { [weak tabBarController, weak chatListController] in
            tabBarController?.selectedIndex = 1
            chatListController?.activateSearch(filter: .channels, query: nil)
        }, hidesConnectionStatus: true)
        // Settings (PeerInfoScreen) is left out: on the offline account it updates its tab item while the bar
        // enumerates its items.
        tabBarController.setControllers([feedScreen, chatListController], selectedIndex: opensChats ? 1 : 0)
        telenokDebugAccountRetained.append(tabBarController)
        navigationController.setViewControllers([tabBarController], animated: false)
        if let screen = defaults.string(forKey: "telenok.debug.open") {
            Tafomefe.mainQueue().after(1.0, {
                telenokDebugOpen(screen: screen, context: context, contactId: seeded.account.peerId, navigationController: navigationController, presentOver: tabBarController)
            })
        }
    })
    return true
}

private func telenokDebugOpen(screen: String, context: Legugulu, contactId: Borusedu.Id, navigationController: NavigationController, presentOver: ViewController) {
    let sharedContext = context.sharedContext
    let starsContext = context.engine.payments.peerStarsContext()
    telenokDebugAccountRetained.append(starsContext)
    switch screen {
    case "settings":
        navigationController.pushViewController(Vuvisezev(context: context, updatedPresentationData: nil, peerId: context.account.peerId, avatarInitiallyExpanded: false, isOpenedFromChat: false, reactionSourceMessageId: nil, callMessages: [], isSettings: true))
    case "profile":
        // A seeded contact (TelenokDebugFeedAccount: «Анна Соколова» is user 9 600 001).
        let peerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(9_600_001))
        navigationController.pushViewController(Vuvisezev(context: context, updatedPresentationData: nil, peerId: peerId, avatarInitiallyExpanded: false, isOpenedFromChat: false, reactionSourceMessageId: nil, callMessages: [], isSettings: false))
    case "language":
        navigationController.pushViewController(Demomepab(context: context))
    case "premiumLimit":
        presentOver.present(sharedContext.makePremiumLimitController(context: context, subject: .folders, count: 10, forceDark: false, cancel: {}, action: { return true }), in: .window(.root))
    case "gram":
        presentOver.present(BalanceNeededScreen(context: context, amount: StarsAmount(value: 10, nanos: 0)), in: .window(.root))
    default:
        break
    }
}

private var telenokDebugAccountRetained: [AnyObject] = []

/// Pictures for the test posts, drawn in place (no picture of anyone's): a misty forest, an evening park, sea hills,
/// a bowl of soup.
private func telenokDebugAccountPhotos() -> [(data: Data, width: Int32, height: Int32)] {
    let palettes: [[UInt32]] = [
        [0xC9D6CF, 0x5E7F6E, 0x23382E],
        [0xF4C27A, 0xC0607A, 0x2E2850],
        [0xF7B267, 0x7FB0C0, 0x2A4A55],
        [0xF3E3C3, 0xE39B4B, 0x8A3B12]
    ]
    var result: [(data: Data, width: Int32, height: Int32)] = []
    for (index, palette) in palettes.enumerated() {
        let size = CGSize(width: 1280.0, height: index == 3 ? 1280.0 : 860.0)
        let image = generateImage(size, opaque: true, scale: 1.0, rotatedContext: { size, context in
            let colors = palette.map { UIColor(rgb: $0).cgColor } as CFArray
            var locations: [CGFloat] = [0.0, 0.55, 1.0]
            if let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: &locations) {
                context.drawLinearGradient(gradient, start: CGPoint(), end: CGPoint(x: 0.0, y: size.height), options: [])
            }
            context.setFillColor(UIColor(rgb: 0x10140F).withAlphaComponent(0.35).cgColor)
            switch index {
            case 0:
                for (x, width) in [(120.0, 70.0), (330.0, 46.0), (520.0, 90.0), (760.0, 38.0), (930.0, 110.0), (1150.0, 60.0)] as [(CGFloat, CGFloat)] {
                    context.fill(CGRect(x: x, y: 0.0, width: width, height: size.height))
                }
            case 3:
                context.setFillColor(UIColor.white.withAlphaComponent(0.85).cgColor)
                context.fillEllipse(in: CGRect(x: 240.0, y: 240.0, width: 800.0, height: 800.0))
                context.setFillColor(UIColor(rgb: 0xE08A2E).cgColor)
                context.fillEllipse(in: CGRect(x: 300.0, y: 300.0, width: 680.0, height: 680.0))
            default:
                context.move(to: CGPoint(x: 0.0, y: size.height * 0.7))
                context.addCurve(to: CGPoint(x: size.width, y: size.height * 0.6), control1: CGPoint(x: size.width * 0.3, y: size.height * 0.45), control2: CGPoint(x: size.width * 0.6, y: size.height * 0.85))
                context.addLine(to: CGPoint(x: size.width, y: size.height))
                context.addLine(to: CGPoint(x: 0.0, y: size.height))
                context.closePath()
                context.fillPath()
            }
        })
        if let data = image?.jpegData(compressionQuality: 0.85) {
            result.append((data, Int32(size.width), Int32(size.height)))
        }
    }
    return result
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
