import Foundation
import UIKit
import SwiftUI
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import TlkAccountHub
import AppBundle
import Limesuna
import TelenokFeed
import TelenokGuest

/// Telenok's guest mode (owner 25.11, hub 13055/13059): without a Telegram account the app opens on «Лента», with
/// «Чаты» beside it (no profile tab). The feed is the reader's subscriptions alone (OD-340), and a guest has none, so
/// both tabs are Telegram's empty-list layout with «Подключить Telegram», which opens Telegram's own sign-in over this
/// screen. Shown by `Sapubutil` instead of the sign-in when there is no account at all.
final class TelenokGuestRootController: NavigationController {
    private let sharedContext: Luzilu
    private let connect: (TelenokGuestReturn) -> Void
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?

    private(set) var tabController: Zefilen?
    private var screens: [TelenokGuestPlaceholderScreen] = []
    private var didPlayPresentationAnimation = false

    init(sharedContext: Luzilu, connect: @escaping (TelenokGuestReturn) -> Void) {
        self.sharedContext = sharedContext
        self.connect = connect
        self.presentationData = sharedContext.currentPresentationData.with { $0 }

        // As the account's Dapugapi: on an iPad in regular width the tabs are the master column (as
        // wide as the chat list) and what they open goes to the detail column, so the feed is never stretched across
        // the screen.
        super.init(mode: .automaticMasterDetail, theme: Ranedovit(presentationTheme: self.presentationData.theme))

        let tabController = Zefilen(theme: self.presentationData.theme, strings: self.presentationData.strings)
        tabController.navigationPresentation = .master

        // OD-361: the four pre-login tabs, «Звонки» between «Лента» and «Сообщения», then «Профиль». Each one is a
        // live scene about what the tab becomes after signing in; the one button opens Telegram's sign-in. Signing in
        // from a tab comes back to the matching account tab (TelenokGuestReturn, read in Dapugapi.addRootControllers).
        let chatsIcon = UIImage(bundleImageName: "Chat List/Tabs/qubqgcloz5uua6a")
        let callsIcon = UIImage(bundleImageName: "Chat List/Tabs/qubqgcloyzsfq6a")
        // «Профиль» is a person, not a gear (lead 08.12), as a signed-in account without a picture (PeerInfoScreen).
        let profileIcon = UIImage(systemName: "person.crop.circle.fill", withConfiguration: UIImage.SymbolConfiguration(pointSize: 24.0, weight: .medium))?.withRenderingMode(.alwaysTemplate)
        let tabs: [(TelenokGuestScene, TelenokGuestReturn.Tab, UIImage?, UIImage?)] = [
            (.feed, .feed, TelenokFeed.tabIcon(selected: false), TelenokFeed.tabIcon(selected: true)),
            (.calls, .calls, callsIcon, callsIcon),
            (.messages, .chats, chatsIcon, chatsIcon),
            (.profile, .profile, profileIcon, profileIcon)
        ]
        var screens: [TelenokGuestPlaceholderScreen] = []
        for (scene, returnTab, image, selectedImage) in tabs {
            let screen = TelenokGuestPlaceholderScreen(scene: scene, presentationData: self.presentationData, connect: { [weak self] in
                self?.connect(TelenokGuestReturn(tab: returnTab))
            })
            screen.tabBarItem.image = image
            screen.tabBarItem.selectedImage = selectedImage ?? image
            screens.append(screen)
        }

        tabController.setControllers(screens, selectedIndex: 0)
        self.tabController = tabController
        self.screens = screens
        self.pushViewController(tabController, animated: false)

        self.presentationDataDisposable = (sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            guard let self else {
                return
            }
            if presentationData.theme !== self.presentationData.theme || presentationData.strings !== self.presentationData.strings {
                self.presentationData = presentationData
                self.updateTheme(Ranedovit(presentationTheme: presentationData.theme))
                tabController.updateTheme(theme: presentationData.theme)
                self.detailsPlaceholderNode?.update(theme: presentationData.theme)
                for screen in self.screens {
                    screen.update(presentationData: presentationData)
                }
            }
        })
    }

    required init(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented", file: #fileID)
    }

    deinit {
        self.presentationDataDisposable?.dispose()
    }

    private var detailsPlaceholderNode: TelenokGuestDetailsPlaceholderNode?

    /// The detail column's placeholder in regular width, as Dapugapi shows its chat placeholder there.
    override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        if case .regular = layout.metrics.widthClass {
            let node: TelenokGuestDetailsPlaceholderNode
            if let current = self.detailsPlaceholderNode {
                node = current
            } else {
                node = TelenokGuestDetailsPlaceholderNode(theme: self.presentationData.theme)
                self.detailsPlaceholderNode = node
            }
            self.updateDetailsPlaceholderNode(node)
        } else if self.detailsPlaceholderNode != nil {
            self.detailsPlaceholderNode = nil
            self.updateDetailsPlaceholderNode(nil)
        }
        super.containerLayoutUpdated(layout, transition: transition)
    }

    /// Signing in finished or the account's screen replaces this one: fade out and leave the window.
    func dismiss() {
        self.view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak self] _ in
            self?.presentingViewController?.dismiss(animated: false, completion: nil)
        })
    }
}

/// The detail column of a guest on an iPad: nothing is open there until Telegram is connected, so the list's
/// background with the calf in the middle (Telegram's own placeholder is the chat wallpaper, which needs an account).
final class TelenokGuestDetailsPlaceholderNode: TKDisplayNode, Lazepar {
    private let calf: UIViewController

    init(theme: Totetudes) {
        self.calf = makeTelenokGuestCalfHost(animated: false)

        super.init()

        self.view.addSubview(self.calf.view)
        self.update(theme: theme)
    }

    func update(theme: Totetudes) {
        self.backgroundColor = theme.list.blocksBackgroundColor
        self.calf.view.alpha = theme.overallDarkAppearance ? 0.5 : 0.35
    }

    func updateLayout(size: CGSize, needsTiling: Bool, transition: Baseven) {
        let side: CGFloat = 96.0
        transition.updateFrame(view: self.calf.view, frame: CGRect(x: floor((size.width - side) / 2.0), y: floor((size.height - side) / 2.0), width: side, height: side))
    }
}

/// The calf (a SwiftUI view) for the native guest screens, which cannot import SwiftUI beside ComponentFlow.
func makeTelenokGuestCalfHost(animated: Bool) -> UIViewController {
    let hosting = UIHostingController(rootView: TelenokCalfMark(animated: animated))
    hosting.view.backgroundColor = .clear
    hosting.view.isUserInteractionEnabled = false
    return hosting
}

/// A pre-login scene (TelenokGuest's SwiftUI) hosted for the native screens, which cannot import SwiftUI beside
/// ComponentFlow. The palette is built here from the theme (it is a SwiftUI value, so it stays on this side of the
/// boundary). The host is transparent and takes no touches; the button below it is the only control.
func makeTelenokGuestSceneHost(scene: TelenokGuestScene, theme: Totetudes, animated: Bool) -> UIViewController {
    // п.8 (owner 08.12): the still icon tile, not the drawn animated scene (`animated` is kept for the scene view).
    let _ = animated
    let hosting = UIHostingController(rootView: TelenokGuestIconView(scene: scene, palette: telenokGuestScenePalette(theme: theme)))
    hosting.view.backgroundColor = .clear
    hosting.view.isUserInteractionEnabled = false
    return hosting
}

/// The guest scenes' palette from the account's presentation theme: the accent and the ink follow the theme so the
/// scenes read in light and dark, while the device bodies stay the icon's near-black, as the calf's circle does.
private func telenokGuestScenePalette(theme: Totetudes) -> TelenokGuestScenePalette {
    let accent = SwiftUI.Color(uiColor: theme.list.itemCheckColors.fillColor)
    return TelenokGuestScenePalette(
        accent: accent,
        accentSoft: accent.opacity(theme.overallDarkAppearance ? 0.22 : 0.12),
        ink: SwiftUI.Color(uiColor: theme.list.itemPrimaryTextColor),
        inkSecondary: SwiftUI.Color(uiColor: theme.list.itemSecondaryTextColor),
        device: SwiftUI.Color(rgb: 0x2c2c31),
        deviceScreen: SwiftUI.Color(rgb: 0x17171a),
        surface: SwiftUI.Color(uiColor: theme.list.itemBlocksBackgroundColor),
        isDark: theme.overallDarkAppearance,
        background: SwiftUI.Color(uiColor: theme.list.plainBackgroundColor),
        onAccent: SwiftUI.Color(uiColor: theme.list.itemCheckColors.foregroundColor)
    )
}

/// The guest screens' language. Without an account Telegram's own strings are its built-in English until the person
/// picks a language at sign-in; the guest screens then follow the device's language (Russian for most readers).
func telenokGuestStrings(_ strings: PresentationStrings) -> TelenokGuestStrings {
    if strings.baseLanguageCode == "en", let preferred = Locale.preferredLanguages.first {
        return TelenokGuestStrings(languageCode: preferred)
    }
    return TelenokGuestStrings(languageCode: strings.baseLanguageCode)
}
