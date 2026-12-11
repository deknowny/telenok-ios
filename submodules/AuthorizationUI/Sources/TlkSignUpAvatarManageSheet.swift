import Foundation
import UIKit
import TlkLook
import TlkLens

/// The sign-up gallery's «Manage» menu under the limited-access banner, 1-to-1 with the stock's `manageAccess`
/// (TGMediaAssetsController.m:774-826 @ telenok-main 4586e98de3): a TGMenuSheetController (`dark: false`, the
/// `menuSheetPallete()` of LegacyController.swift:482-493) with «Select More Photos...» and «Change Settings» (20 pt,
/// a divider between them) and «Cancel» as the footer; `dismissesByOutsideTap`, no swipe, `narrowInLandscape`.
/// On a phone its view is added over the picker (`presentInViewController:sourceView:`, TGMenuSheetController.m
/// :450-520; the picker holds the menu — a UINavigationController's children are its stack): the 0.4 dim fades in over 0.25 s, the sheet rises in 0.3 s on curve 7, the picker's back swipe is off
/// while it is up. On iPad it is a popover from the picker's view, arrow down, the two buttons only (the footer is
/// skipped in the regular size class). A button leaves the menu animated and acts at once. Every number comes from
/// `TlkAvatarSheetRules` (host-tested against the stock).
final class TlkSignUpAvatarManageSheet: UIViewController {
    private typealias Rules = TlkAvatarSheetRules

    private let theme: Posofok
    private let regularSizeClass: Bool
    private let mainButtons: [TlkSignUpAvatarSheetButton]
    private let dividers: [UIView]
    private let cancelButton: TlkSignUpAvatarSheetButton
    private let dimView = UIControl()
    private let containerView = UIView()
    private let mainSection = UIView()
    private let footerSection = UIView()
    private let actions: [() -> Void]

    private var menuHeight: CGFloat = 0.0
    private var presented = false
    private var dismissing = false
    private weak var hostNavigationController: UINavigationController?
    /// The menu is gone (its view left the picker); the picker drops its reference.
    var dismissed: (() -> Void)?

    /// `items`: the main buttons' titles and actions, in order.
    init(theme: Posofok, items: [(title: String, action: () -> Void)], cancelTitle: String, regularSizeClass: Bool) {
        self.theme = theme
        self.regularSizeClass = regularSizeClass
        self.mainButtons = items.map { TlkSignUpAvatarSheetButton(title: $0.title, isCancel: false, theme: theme) }
        self.actions = items.map { $0.action }
        var dividers: [UIView] = []
        for index in 0 ..< items.count where Rules.dividerBelowMainItem(index: index, mainItemCount: items.count) {
            let divider = UIView()
            divider.backgroundColor = theme.opaqueItemSeparatorColor
            divider.tag = index
            dividers.append(divider)
        }
        self.dividers = dividers
        self.cancelButton = TlkSignUpAvatarSheetButton(title: cancelTitle, isCancel: true, theme: theme)
        super.init(nibName: nil, bundle: nil)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = .clear

        if !self.regularSizeClass {
            // TGMenuSheetDimView (:245-248).
            self.dimView.backgroundColor = UIColor(white: 0.0, alpha: Rules.dimAlpha)
            self.dimView.alpha = 0.0
            self.dimView.accessibilityIgnoresInvertColors = true
            self.dimView.addTarget(self, action: #selector(self.dimPressed), for: .touchUpInside)
            self.view.addSubview(self.dimView)
            self.view.addSubview(self.containerView)
        } else {
            self.view.backgroundColor = self.theme.opaqueItemBackgroundColor
            self.view.addSubview(self.containerView)
        }

        for section in [self.mainSection, self.footerSection] {
            section.backgroundColor = self.theme.opaqueItemBackgroundColor
            if !self.regularSizeClass {
                section.layer.cornerRadius = Rules.cornerRadius
                section.clipsToBounds = true
            }
        }
        self.containerView.addSubview(self.mainSection)
        for (index, button) in self.mainButtons.enumerated() {
            let action = self.actions[index]
            button.action = { [weak self] in
                // Each button: `dismissAnimated:true manual:false`, then its action at once.
                self?.dismissMenu(manual: false)
                action()
            }
            self.mainSection.addSubview(button)
        }
        for divider in self.dividers {
            self.mainSection.addSubview(divider)
        }
        if !self.regularSizeClass {
            self.containerView.addSubview(self.footerSection)
            self.footerSection.addSubview(self.cancelButton)
            self.cancelButton.action = { [weak self] in
                self?.dismissMenu(manual: false)
            }
        }
    }

    /// `presentInViewController:self sourceView:self.view animated:true`.
    func present(in navigationController: UINavigationController) {
        if self.regularSizeClass {
            let width = Rules.padMenuWidth
            let height = Rules.buttonMenuHeight(mainButtonCount: self.mainButtons.count, regularSizeClass: true, screenHeight: UIScreen.main.bounds.height)
            self.preferredContentSize = CGSize(width: width, height: height)
            self.modalPresentationStyle = .popover
            navigationController.present(self, animated: false, completion: nil)
            if let popover = self.popoverPresentationController {
                popover.backgroundColor = self.theme.opaqueItemBackgroundColor
                popover.permittedArrowDirections = .down
                popover.sourceView = navigationController.view
                popover.sourceRect = navigationController.view.bounds
            }
            return
        }
        self.hostNavigationController = navigationController
        self.view.frame = navigationController.view.bounds
        self.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        navigationController.view.addSubview(self.view)
        navigationController.interactivePopGestureRecognizer?.isEnabled = false

        self.view.layoutIfNeeded()
        self.presented = true
        self.setDimHidden(false)
        self.animateContainer(to: 0.0, curve: Rules.present, completion: nil)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let size = self.view.bounds.size
        guard size.width > 0.0 else {
            return
        }
        let buttonHeight = Rules.buttonHeight
        let screenPixel = 1.0 / UIScreen.main.scale

        if self.regularSizeClass {
            self.containerView.frame = self.view.bounds
            self.mainSection.frame = CGRect(x: 0.0, y: 0.0, width: size.width, height: CGFloat(self.mainButtons.count) * buttonHeight)
            self.layoutMainItems(width: size.width, screenPixel: screenPixel)
            return
        }

        self.dimView.frame = CGRect(origin: CGPoint(), size: size)
        let safeInsets = self.hostNavigationController?.view.safeAreaInsets ?? self.view.safeAreaInsets
        let menuWidth = Rules.narrowMenuWidth(screenSize: size)
        // `narrowInLandscape`: the side insets ignore the safe area (TGMenuSheetView.m:699-700).
        let inset = Rules.edgeInset(regularSizeClass: false)
        let width = menuWidth - inset - inset
        self.menuHeight = Rules.buttonMenuHeight(mainButtonCount: self.mainButtons.count, regularSizeClass: false, screenHeight: size.height)
        let sheetFrame = Rules.sheetFrame(containerSize: size, menuWidth: menuWidth, menuHeight: self.menuHeight, safeAreaBottom: safeInsets.bottom)

        self.mainSection.frame = CGRect(x: sheetFrame.minX + inset, y: sheetFrame.minY + inset, width: width, height: CGFloat(self.mainButtons.count) * buttonHeight)
        self.layoutMainItems(width: width, screenPixel: screenPixel)
        self.footerSection.frame = CGRect(x: sheetFrame.minX + inset, y: self.mainSection.frame.maxY + Rules.interSectionSpacing, width: width, height: buttonHeight)
        self.cancelButton.frame = self.footerSection.bounds

        if !self.presented {
            self.containerView.frame = CGRect(x: 0.0, y: Rules.hiddenOffset(menuHeight: self.menuHeight, safeAreaBottom: safeInsets.bottom), width: size.width, height: size.height)
        } else if !self.dismissing {
            self.containerView.frame = CGRect(origin: CGPoint(x: 0.0, y: self.containerView.frame.minY), size: size)
        }
    }

    private func layoutMainItems(width: CGFloat, screenPixel: CGFloat) {
        let buttonHeight = Rules.buttonHeight
        for (index, button) in self.mainButtons.enumerated() {
            button.frame = CGRect(x: 0.0, y: CGFloat(index) * buttonHeight, width: width, height: buttonHeight)
        }
        for divider in self.dividers {
            let itemMaxY = CGFloat(divider.tag + 1) * buttonHeight
            divider.frame = CGRect(x: 0.0, y: itemMaxY - screenPixel, width: width, height: screenPixel)
            self.mainSection.bringSubviewToFront(divider)
        }
    }

    /// `dismissAnimated:manual:completion:` (TGMenuSheetController.m:560-600): the back swipe back on, the dim out, the
    /// sheet down to the menu height plus the bottom gap, then the view leaves its parent.
    private func dismissMenu(manual: Bool) {
        if self.regularSizeClass {
            self.dismiss(animated: false, completion: nil)
            self.dismissed?()
            return
        }
        guard !self.dismissing else {
            return
        }
        self.dismissing = true
        self.hostNavigationController?.interactivePopGestureRecognizer?.isEnabled = true
        self.view.isUserInteractionEnabled = false
        self.setDimHidden(true)
        let safeInsets = self.hostNavigationController?.view.safeAreaInsets ?? self.view.safeAreaInsets
        let target = Rules.hiddenOffset(menuHeight: self.menuHeight, safeAreaBottom: safeInsets.bottom)
        let curve = Rules.dismiss(fast: false, velocity: 0.0, position: target, currentOffset: self.containerView.frame.minY)
        self.animateContainer(to: target, curve: curve, completion: { [weak self] in
            guard let self else {
                return
            }
            self.view.removeFromSuperview()
            self.dismissed?()
        })
    }

    /// `setDimViewHidden:animated:` (TGMenuSheetController.m:1043-1052).
    private func setDimHidden(_ hidden: Bool) {
        UIView.animate(withDuration: Rules.dimFadeDuration, animations: {
            self.dimView.alpha = hidden ? 0.0 : 1.0
        })
    }

    /// `animateSheetViewToPosition:velocity:type:completion:` (TGMenuSheetController.m:646-690).
    private func animateContainer(to position: CGFloat, curve: TlkAvatarSheetRules.Curve, completion: (() -> Void)?) {
        let change = {
            self.containerView.frame = CGRect(origin: CGPoint(x: 0.0, y: position), size: self.containerView.frame.size)
        }
        let curveOptions = UIView.AnimationOptions(rawValue: curve.curveOption << 16)
        if let damping = curve.damping {
            UIView.animate(withDuration: curve.duration, delay: curve.delay, usingSpringWithDamping: damping, initialSpringVelocity: curve.initialVelocity, options: [curveOptions, .allowAnimatedContent], animations: change, completion: { _ in
                completion?()
            })
        } else {
            UIView.animate(withDuration: curve.duration, delay: curve.delay, options: [curveOptions, .allowUserInteraction, .allowAnimatedContent], animations: change, completion: { _ in
                completion?()
            })
        }
    }

    @objc(ka7a7f03a) private func dimPressed() {
        guard Rules.manageMenuDismissesByOutsideTap else {
            return
        }
        self.dismissMenu(manual: true)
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
