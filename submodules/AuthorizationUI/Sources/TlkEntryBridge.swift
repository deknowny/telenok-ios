import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import PresentationDataUtils
import Lolenanan
import Punasan
import Pumegozo
import TlkEntry
import TlkEntryUI

// S7 (docs/tlk-entry.md): the two-step password and new-account screens on Telenok's own code (TlkEntry), behind
// TlkEntrySwitch (off). The controllers keep the sign-in logic and talk to either screen through these protocols.

/// What the password controller asks of its screen.
protocol TlkEntrySecretContent: TKDisplayNode {
    var currentPassword: String { get }
    var loginWithCode: ((String) -> Void)? { get set }
    var forgot: (() -> Void)? { get set }
    var reset: (() -> Void)? { get set }
    var inProgress: Bool { get set }
    func updateData(hint: String, didForgotWithNoRecovery: Bool, suggestReset: Bool)
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven)
    func activateInput()
    func animateError()
    func passwordIsInvalid()
}

extension Diresavi: TlkEntrySecretContent {
}

/// What the new-account controller asks of its screen.
protocol TlkEntryNameContent: TKDisplayNode {
    var currentName: (String, String) { get }
    var currentPhoto: UIImage? { get set }
    var signUpWithName: ((String, String) -> Void)? { get set }
    var openTermsOfService: (() -> Void)? { get set }
    var inProgress: Bool { get set }
    func updateData(firstName: String, lastName: String, hasTermsOfService: Bool)
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven)
    func activateInput()
    func animateError()
}

extension Manaludu: TlkEntryNameContent {
}

private func tlkEntryPalette(_ theme: Totetudes) -> TlkEntryPalette {
    return TlkEntryPalette(
        background: theme.list.plainBackgroundColor,
        text: theme.list.itemPrimaryTextColor,
        secondaryText: theme.list.itemSecondaryTextColor,
        placeholder: theme.list.itemPlaceholderTextColor,
        accent: theme.list.itemAccentColor,
        destructive: theme.list.itemDestructiveColor,
        hairline: theme.list.itemPlainSeparatorColor,
        buttonFill: theme.list.itemCheckColors.fillColor,
        buttonText: theme.list.itemCheckColors.foregroundColor,
        buttonDisabledFill: theme.list.plainBackgroundColor.mixedWith(theme.list.itemDisabledTextColor, alpha: 0.15),
        buttonDisabledText: theme.list.itemDisabledTextColor,
        keyboard: theme.rootController.keyboardColor.keyboardAppearance
    )
}

private func tlkEntryDuration(_ transition: Baseven) -> Double {
    if case let .animated(duration, _) = transition {
        return duration
    }
    return 0.0
}

/// The container layout with the keyboard held while the screen appears (TlkEntryKeyboard).
private func tlkEntryHeldLayout(_ layout: Vilenilo, previous: Vilenilo?, appearance: Double) -> Vilenilo {
    let previousInputHeight = previous?.inputHeight ?? 0.0
    let newInputHeight = layout.inputHeight ?? 0.0
    if let held = TlkEntryKeyboard.heldHeight(previous: previousInputHeight, new: newInputHeight, sinceAppearance: CACurrentMediaTime() - appearance) {
        return layout.withUpdatedInputHeight(held)
    }
    return layout
}

private func tlkEntryViewport(_ layout: Vilenilo, top: CGFloat, bottom: CGFloat, navigationBarHeight: CGFloat) -> TlkEntryViewport {
    let (bandMinX, bandWidth) = authorizationContentBand(layout: layout)
    let (bottomBandMinX, bottomBandWidth) = authorizationBottomBand(layout: layout)
    return TlkEntryViewport(size: layout.size, bandMinX: bandMinX, bandWidth: bandWidth, bottomBandMinX: bottomBandMinX, bottomBandWidth: bottomBandWidth, topInset: top, bottomInset: bottom, navigationBarHeight: navigationBarHeight, pixel: UIScreenPixel)
}

/// The two-step password screen on TlkEntrySecretView. The picture stays the app's animation (IntroPassword).
@available(iOS 16.4, *)
final class TlkEntrySecretNode: TKDisplayNode, TlkEntrySecretContent {
    private let animationNode: AnimatedStickerNode
    private var timer: TlkReactive.Timer?
    private var layoutArguments: (Vilenilo, CGFloat)?
    private let appearanceTimestamp = CACurrentMediaTime()

    var loginWithCode: ((String) -> Void)?
    var forgot: (() -> Void)?
    var reset: (() -> Void)?

    private var screen: TlkEntrySecretView {
        return self.view as! TlkEntrySecretView
    }

    var currentPassword: String {
        return self.screen.password
    }

    var inProgress: Bool = false {
        didSet {
            self.screen.busy = self.inProgress
        }
    }

    init(strings: PresentationStrings, theme: Totetudes) {
        self.animationNode = Gotabon()
        self.animationNode.setup(source: Lurisan(name: "IntroPassword"), width: 256, height: 256, playbackMode: .still(.start), mode: .direct(cachePathPrefix: nil))

        let words = TlkEntrySecretWords(title: strings.LoginPassword_Title, help: strings.TwoStepAuth_EnterPasswordHelp, forgot: strings.TwoStepAuth_EnterPasswordForgot, reset: strings.LoginPassword_ResetAccount, proceed: strings.Login_Continue, fieldLabel: strings.Login_VoiceOver_Password)
        let palette = tlkEntryPalette(theme)

        super.init()

        self.setViewBlock({
            return TlkEntrySecretView(words: words, palette: palette, scale: UIScreenScale)
        })
    }

    override func didLoad() {
        super.didLoad()

        let screen = self.screen
        screen.field.disableAutomaticKeyboardHandling = [.forward, .backward]
        screen.picture = self.animationNode.view
        screen.onProceed = { [weak self] in
            guard let self else {
                return
            }
            self.loginWithCode?(self.currentPassword)
        }
        screen.onForgot = { [weak self] in
            self?.forgot?()
        }
        screen.onReset = { [weak self] in
            self?.reset?()
        }

        self.timer = TlkReactive.Timer(timeout: 7.5, repeat: true, completion: { [weak self] in
            self?.animationNode.playOnce()
        }, queue: Tafomefe.mainQueue())
        self.timer?.start()
    }

    deinit {
        self.timer?.invalidate()
    }

    func updateData(hint: String, didForgotWithNoRecovery: Bool, suggestReset: Bool) {
        self.screen.setHint(hint)
        self.screen.showsReset = didForgotWithNoRecovery || suggestReset
        if let (layout, navigationBarHeight) = self.layoutArguments {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        }
    }

    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        let previous = self.layoutArguments?.0
        self.layoutArguments = (layout, navigationBarHeight)
        let layout = tlkEntryHeldLayout(layout, previous: previous, appearance: self.appearanceTimestamp)

        var insets = layout.insets(options: [])
        insets.top = layout.statusBarHeight ?? 20.0
        if let inputHeight = layout.inputHeight, !inputHeight.isZero {
            insets.bottom = max(inputHeight, insets.bottom)
        }

        let viewport = tlkEntryViewport(layout, top: insets.top, bottom: insets.bottom, navigationBarHeight: navigationBarHeight)
        self.animationNode.updateLayout(size: TlkEntrySecretPlan.pictureSize)
        self.screen.layout(viewport: viewport, duration: tlkEntryDuration(transition))
        if self.screen.showsPicture {
            self.animationNode.visibility = true
        }
    }

    func activateInput() {
        self.screen.focus()
    }

    func animateError() {
        self.screen.shake()
    }

    func passwordIsInvalid() {
        self.screen.markWrong()
    }
}

/// The new-account screen on TlkEntryNameView.
@available(iOS 16.4, *)
final class TlkEntryNameNode: TKDisplayNode, TlkEntryNameContent {
    private let addPhoto: () -> Void
    private var layoutArguments: (Vilenilo, CGFloat)?
    private let appearanceTimestamp = CACurrentMediaTime()

    var signUpWithName: ((String, String) -> Void)?
    var openTermsOfService: (() -> Void)?

    private var screen: TlkEntryNameView {
        return self.view as! TlkEntryNameView
    }

    var currentName: (String, String) {
        let name = self.screen.name
        return (name.first, name.last)
    }

    var currentPhoto: UIImage? {
        didSet {
            self.screen.photo = self.currentPhoto
        }
    }

    var inProgress: Bool = false {
        didSet {
            self.screen.busy = self.inProgress
        }
    }

    init(theme: Totetudes, strings: PresentationStrings, addPhoto: @escaping () -> Void) {
        self.addPhoto = addPhoto

        let words = TlkEntryNameWords(title: strings.Login_InfoTitle, help: strings.Login_InfoHelp, firstPlaceholder: strings.UserInfo_FirstNamePlaceholder, lastPlaceholder: strings.UserInfo_LastNamePlaceholder, terms: strings.Login_TermsOfServiceLabel.replacingOccurrences(of: "\n", with: " "), proceed: strings.Login_Continue, photoLabel: strings.Settings_SetProfilePhoto)
        let palette = tlkEntryPalette(theme)
        let icon = generateTintedImage(image: UIImage(bundleImageName: "Avatar/wkajiy6gae7bjfiqid2fwhoqrei2twy"), color: theme.list.itemAccentColor)

        super.init()

        self.setViewBlock({
            return TlkEntryNameView(words: words, palette: palette, icon: icon, scale: UIScreenScale)
        })
    }

    override func didLoad() {
        super.didLoad()

        let screen = self.screen
        screen.firstField.disableAutomaticKeyboardHandling = [.forward, .backward]
        screen.lastField.disableAutomaticKeyboardHandling = [.forward, .backward]
        screen.onProceed = { [weak self] in
            guard let self else {
                return
            }
            let name = self.currentName
            self.signUpWithName?(name.0, name.1)
        }
        screen.onPickPhoto = { [weak self] in
            self?.addPhoto()
        }
        screen.onOpenTerms = { [weak self] in
            self?.openTermsOfService?()
        }
    }

    func updateData(firstName: String, lastName: String, hasTermsOfService: Bool) {
        self.screen.showsTerms = hasTermsOfService
        self.screen.setName(first: firstName, last: lastName)
        if let (layout, navigationBarHeight) = self.layoutArguments {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        }
    }

    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        let previous = self.layoutArguments?.0
        self.layoutArguments = (layout, navigationBarHeight)
        let layout = tlkEntryHeldLayout(layout, previous: previous, appearance: self.appearanceTimestamp)

        var insets = layout.insets(options: [.statusBar])
        if let inputHeight = layout.inputHeight {
            insets.bottom = max(inputHeight, layout.standardInputHeight)
        }

        let viewport = tlkEntryViewport(layout, top: insets.top, bottom: insets.bottom, navigationBarHeight: navigationBarHeight)
        self.screen.layout(viewport: viewport, duration: tlkEntryDuration(transition))
    }

    func activateInput() {
        self.screen.focus()
    }

    func animateError() {
        self.screen.shake()
    }
}
