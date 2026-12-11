import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkLook
import TlkKit
import TlkKitUI
import TlkKitBridge

/// S0's example screen (docs/tlk-kit.md): the log out options (Settings → Livupiki → Log Out) drawn by the kit inside
/// the old navigation, with the same words, icons, sizes and colours, for side-by-side snapshots. Only with the
/// simulator launch argument `-tlk-kit-demo` (TlkKitSwitch, off in every build); rows only highlight, nothing is
/// performed (no log out).
@MainActor
func tlkKitDemoIfAsked(context: AccountContext, navigationController: NavigationController) {
    guard TlkKitSwitch.isOn else {
        return
    }
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings

    let screen = TlkListScreen()
    screen.title = strings.LogoutOptions_Title
    screen.list.style = .glass

    let icons: [(String, UIImage?)] = [
        ("addAccount", Fekote.deleteAddAccount),
        ("passcode", Fekote.permissions),
        ("cache", Fekote.dataAndStorage),
        ("phone", Fekote.changePhoneNumber),
        ("support", Fekote.support),
    ]
    var images: [String: UIImage] = [:]
    for (name, image) in icons {
        if let image {
            images[name] = image
        }
    }
    screen.list.images = images

    // As the old screen with one account and no passcode: every alternative is shown.
    screen.update(sections: [
        TlkListSection(id: "options", header: strings.LogoutOptions_AlternativeOptionsSection, rows: [
            TlkListRow(id: "addAccount", title: strings.LogoutOptions_AddAccountTitle, detail: strings.LogoutOptions_AddAccountText, icon: "addAccount", accessory: .arrow),
            TlkListRow(id: "passcode", title: strings.LogoutOptions_SetPasscodeTitle, detail: strings.LogoutOptions_SetPasscodeText, icon: "passcode", accessory: .arrow),
            TlkListRow(id: "cache", title: strings.LogoutOptions_ClearCacheTitle, detail: strings.LogoutOptions_ClearCacheText, icon: "cache", accessory: .arrow),
            TlkListRow(id: "phone", title: strings.LogoutOptions_ChangePhoneNumberTitle, detail: strings.LogoutOptions_ChangePhoneNumberText, icon: "phone", accessory: .arrow),
            TlkListRow(id: "support", title: strings.LogoutOptions_ContactSupportTitle, detail: strings.LogoutOptions_ContactSupportText, icon: "support", accessory: .arrow),
        ]),
        TlkListSection(id: "logout", footer: strings.LogoutOptions_LogOutInfo, rows: [
            TlkListRow(id: "logout", title: strings.LogoutOptions_LogOut, tone: .destructive),
        ]),
    ])

    let host = TlkHostedScreen(content: screen, presentationData: presentationData, updatedPresentationData: context.sharedContext.presentationData)
    navigationController.pushViewController(host, animated: false)
}
