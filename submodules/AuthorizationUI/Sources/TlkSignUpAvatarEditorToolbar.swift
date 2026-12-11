import Foundation
import UIKit
import TlkCanvas
import AppBundle
import TlkLens

/// The sign-up avatar editor's toolbar: TGPhotoToolbarView with TGPhotoEditorButton and TGModernButton in our UIKit
/// code (telenok-main 4586e98de3, submodules/LegacyComponents/Sources/TGPhotoToolbarView.m, TGPhotoEditorButton.m,
/// TGModernButton.m). Cancel (cross) and done (check) at the ends, the avatar screen's tabs (rotate, mirror, tools)
/// between them; the editor creates it with a solid black background and no stars button. Values:
/// TlkAvatarEditorToolbarRules (host tests TlkAvatarEditorToolbarRulesTests). The stock's info label, quality/timer
/// tabs and stars done button are not used at sign-up and are not ported.
final class TlkSignUpAvatarEditorToolbar: UIView {
    typealias Rules = TlkAvatarEditorToolbarRules

    var cancelPressed: (() -> Void)?
    var donePressed: (() -> Void)?
    var doneLongPressed: ((UIView) -> Void)?
    var tabPressed: ((Rules.Tab) -> Void)?

    /// UIInterfaceOrientationLandscapeLeft in the stock: the vertical toolbar stands at the screen's left edge.
    var toolbarOnLeft = false {
        didSet {
            self.setNeedsLayout()
        }
    }

    private let backgroundView = UIView()
    private let buttonsWrapperView = UIView()
    private let cancelButton = TlkAvatarEditorIconButton()
    private let doneButton = TlkAvatarEditorIconButton()
    private var tabButtons: [TlkAvatarEditorTabButton] = []
    private(set) var currentTabs: [Rules.Tab] = []
    private var transitionedOut = false

    override init(frame: CGRect) {
        super.init(frame: frame)

        // `toolbarBackgroundColor` (solidBackground: true).
        self.backgroundView.backgroundColor = UIColor(white: Rules.backgroundWhite, alpha: 1.0)
        self.addSubview(self.backgroundView)
        self.backgroundView.addSubview(self.buttonsWrapperView)

        let side = Rules.sideButtonSize
        self.cancelButton.frame = CGRect(x: 0.0, y: 0.0, width: side, height: side)
        self.cancelButton.isExclusiveTouch = true
        self.cancelButton.setImage(generateTintedImage(image: UIImage(bundleImageName: Rules.cancelIconName), color: .white), for: .normal)
        self.cancelButton.addTarget(self, action: #selector(self.cancelButtonAction), for: .touchUpInside)
        self.backgroundView.addSubview(self.cancelButton)

        self.doneButton.frame = CGRect(x: 0.0, y: 0.0, width: side, height: side)
        self.doneButton.isExclusiveTouch = true
        self.doneButton.setImage(generateTintedImage(image: UIImage(bundleImageName: Rules.doneIconName), color: .white), for: .normal)
        self.doneButton.addTarget(self, action: #selector(self.doneButtonAction), for: .touchUpInside)
        self.backgroundView.addSubview(self.doneButton)

        let longPress = UILongPressGestureRecognizer(target: self, action: #selector(self.doneLongPressAction(_:)))
        longPress.minimumPressDuration = Rules.doneLongPressDuration
        self.doneButton.addGestureRecognizer(longPress)
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// `setDoneButtonType:` (TGPhotoToolbarView.m:115-147): `themeApplyImage` is the theme's apply icon
    /// (`pallete.doneIconImage`), used by the avatar crop tab.
    func setDoneIcon(_ icon: Rules.DoneIcon, themeApplyImage: UIImage?) {
        switch icon {
        case .themeApply:
            self.doneButton.setImage(themeApplyImage, for: .normal)
        case .whiteCheck:
            self.doneButton.setImage(generateTintedImage(image: UIImage(bundleImageName: Rules.doneIconName), color: .white), for: .normal)
        }
    }

    /// `setBackButtonType:` (TGPhotoToolbarView.m:95-113): «Editor/Cancel» tinted white, or the picker's back arrow
    /// (LegacyComponents' «PhotoPickerBackIcon», untinted) off the avatar's crop tab.
    func setBackButton(_ type: TlkAvatarEditorTabRules.BackButton) {
        switch type {
        case .cancel:
            self.cancelButton.setImage(generateTintedImage(image: UIImage(bundleImageName: Rules.cancelIconName), color: .white), for: .normal)
        case .back:
            self.cancelButton.setImage(UIImage(bundleImageName: TlkAvatarEditorTabRules.backIconName), for: .normal)
        }
    }

    // `pointInside:withEvent:` (:233-240): touches go through where there is no button.
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        for view in [self.cancelButton, self.doneButton] as [UIView] + self.tabButtons {
            if view.isHidden || view.alpha < CGFloat(Float.ulpOfOne) {
                continue
            }
            if view.point(inside: self.convert(point, to: view), with: event) {
                return true
            }
        }
        return false
    }

    // MARK: - Tabs

    /// `setToolbarTabs:animated:` (:242-388): buttons for new tabs fade in, removed ones leave a snapshot that fades out.
    func setTabs(_ tabs: [Rules.Tab], animated: Bool) {
        let tabs = Rules.ordered(tabs)
        if tabs == self.currentTabs {
            return
        }
        var transitionViews: [UIView] = []
        let animateRemoval = animated && !self.currentTabs.isEmpty
        for button in self.tabButtons where !tabs.contains(button.tab) {
            if animateRemoval, let snapshot = button.snapshotView(afterScreenUpdates: false) {
                snapshot.frame = button.frame
                button.superview?.addSubview(snapshot)
                transitionViews.append(snapshot)
            }
            button.removeFromSuperview()
        }
        let previous = self.currentTabs
        self.currentTabs = tabs
        self.tabButtons.removeAll(where: { !tabs.contains($0.tab) })

        var newButtons: [TlkAvatarEditorTabButton] = []
        for tab in tabs where !previous.contains(tab) {
            let button = TlkAvatarEditorTabButton(tab: tab)
            button.addTarget(self, action: #selector(self.tabButtonAction(_:)), for: .touchUpInside)
            newButtons.append(button)
            if animated {
                button.alpha = 0.0
            }
        }
        self.tabButtons = Rules.ordered(self.tabButtons.map { $0.tab } + newButtons.map { $0.tab }).compactMap { tab in
            return self.tabButtons.first(where: { $0.tab == tab }) ?? newButtons.first(where: { $0.tab == tab })
        }
        for button in newButtons {
            // Inserted below the first existing button with a larger tag (:343-356), so the subview order is the tag order.
            if let next = self.buttonsWrapperView.subviews.compactMap({ $0 as? TlkAvatarEditorTabButton }).first(where: { $0.tab.rawValue > button.tab.rawValue }) {
                self.buttonsWrapperView.insertSubview(button, belowSubview: next)
            } else {
                self.buttonsWrapperView.addSubview(button)
            }
        }
        self.setNeedsLayout()

        if animated {
            UIView.animate(withDuration: Rules.tabsCrossfadeDuration, animations: {
                for button in newButtons {
                    button.alpha = 1.0
                }
                for view in transitionViews {
                    view.alpha = 0.0
                }
            }, completion: { _ in
                // The stock only zeroed the snapshots' alpha again and left them in place.
                for view in transitionViews {
                    view.alpha = 0.0
                }
            })
        }
    }

    /// `setActiveTab:` (:427-434).
    func setActiveTab(_ tab: Rules.Tab?) {
        for button in self.tabButtons {
            button.setSelected(button.tab == tab, animated: false)
        }
    }

    /// `setEditButtonsHighlighted:` (:512-519): applied tools tint the tab's icon in the accent colour.
    func setHighlightedTabs(_ tabs: [Rules.Tab]) {
        for button in self.tabButtons {
            button.isApplied = tabs.contains(button.tab)
        }
    }

    /// `setEditButtonsDisabled:` (:521-528).
    func setDisabledTabs(_ tabs: [Rules.Tab]) {
        for button in self.tabButtons {
            button.isDisabled = tabs.contains(button.tab)
        }
    }

    func view(for tab: Rules.Tab) -> UIView? {
        return self.tabButtons.first(where: { $0.tab == tab })
    }

    var cancelButtonFrame: CGRect {
        return self.cancelButton.frame
    }

    var doneButtonFrame: CGRect {
        return self.doneButton.frame
    }

    // MARK: - Enabling and hiding (:436-630)

    func setDoneButtonEnabled(_ enabled: Bool, animated: Bool) {
        self.doneButton.isUserInteractionEnabled = enabled
        let alpha: CGFloat = enabled ? 1.0 : Rules.disabledAlpha
        if animated {
            UIView.animate(withDuration: Rules.enableDuration, delay: 0.0, options: [.beginFromCurrentState], animations: {
                self.doneButton.alpha = alpha
            }, completion: nil)
        } else {
            self.doneButton.alpha = alpha
        }
    }

    func setEditButtonsEnabled(_ enabled: Bool, animated: Bool) {
        self.buttonsWrapperView.isUserInteractionEnabled = enabled
        let alpha: CGFloat = enabled ? 1.0 : Rules.disabledAlpha
        if animated {
            UIView.animate(withDuration: Rules.enableDuration, delay: 0.0, options: [.beginFromCurrentState], animations: {
                self.buttonsWrapperView.alpha = alpha
            }, completion: nil)
        } else {
            self.buttonsWrapperView.alpha = alpha
        }
    }

    func setEditButtonsHidden(_ hidden: Bool, animated: Bool) {
        let target: CGFloat = hidden ? 0.0 : 1.0
        if animated {
            for button in self.tabButtons {
                button.isHidden = false
            }
            UIView.animate(withDuration: Rules.hideDuration, animations: {
                for button in self.tabButtons {
                    button.alpha = target
                }
            }, completion: { _ in
                for button in self.tabButtons {
                    button.isHidden = hidden
                }
            })
        } else {
            for button in self.tabButtons {
                button.alpha = target
                button.isHidden = hidden
            }
        }
    }

    func setCancelDoneButtonsHidden(_ hidden: Bool, animated: Bool) {
        let target: CGFloat = hidden ? 0.0 : 1.0
        let views: [UIView] = [self.cancelButton, self.doneButton]
        if animated {
            for view in views {
                view.isHidden = false
            }
            UIView.animate(withDuration: Rules.hideDuration, animations: {
                for view in views {
                    view.alpha = target
                }
            }, completion: { _ in
                for view in views {
                    view.isHidden = hidden
                }
            })
        } else {
            for view in views {
                view.alpha = target
                view.isHidden = hidden
            }
        }
    }

    // MARK: - Transitions (:845-947)

    /// Slides the background in from below (portrait) or from its side (landscape): UIView spring 0.4 s, damping 1.0,
    /// velocity 0, curve linear. The toolbar stays black under the sliding background until it lands.
    func transitionIn(animated: Bool, transparent: Bool = false) {
        self.transitionedOut = false
        self.backgroundColor = transparent ? .clear : .black
        let size = self.bounds.size
        let apply = {
            var frame = self.backgroundView.frame
            if size.width > size.height {
                frame.origin.y = 0.0
            } else {
                frame.origin.x = 0.0
            }
            self.backgroundView.frame = frame
        }
        let completion: (Bool) -> Void = { finished in
            if finished {
                self.backgroundColor = .clear
            }
        }
        if animated {
            self.backgroundView.frame = CGRect(origin: Rules.hiddenBackgroundOrigin(toolbarSize: size, toolbarOnLeft: self.toolbarOnLeft), size: self.backgroundView.frame.size)
            UIView.animate(withDuration: Rules.transitionDuration, delay: 0.0, usingSpringWithDamping: Rules.transitionDamping, initialSpringVelocity: Rules.transitionInitialVelocity, options: [.curveLinear], animations: apply, completion: completion)
        } else {
            apply()
            completion(true)
        }
    }

    func transitionOut(animated: Bool, transparent: Bool = false, hideOnCompletion: Bool = false) {
        self.transitionedOut = true
        let size = self.bounds.size
        let apply = {
            self.backgroundView.frame = CGRect(origin: Rules.hiddenBackgroundOrigin(toolbarSize: size, toolbarOnLeft: self.toolbarOnLeft), size: self.backgroundView.frame.size)
        }
        let completion: (Bool) -> Void = { _ in
            if hideOnCompletion {
                self.isHidden = true
            }
        }
        self.backgroundColor = transparent ? .clear : .black
        if animated {
            UIView.animate(withDuration: Rules.transitionDuration, delay: 0.0, usingSpringWithDamping: Rules.transitionDamping, initialSpringVelocity: Rules.transitionInitialVelocity, options: [.curveLinear], animations: apply, completion: completion)
        } else {
            apply()
            completion(true)
        }
    }

    // MARK: - Layout (:673-843)

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = self.bounds.size
        if !self.transitionedOut {
            self.backgroundView.frame = CGRect(origin: .zero, size: size)
        } else {
            self.backgroundView.frame = CGRect(origin: Rules.hiddenBackgroundOrigin(toolbarSize: size, toolbarOnLeft: self.toolbarOnLeft), size: size)
        }
        self.buttonsWrapperView.frame = self.backgroundView.bounds

        let buttons = self.buttonsWrapperView.subviews.compactMap { $0 as? TlkAvatarEditorTabButton }
        let scale = self.window?.screen.scale ?? UIScreen.main.scale
        if size.width > size.height {
            self.cancelButton.frame = Rules.portraitCancelFrame()
            let xs = Rules.portraitTabXs(toolbarWidth: size.width, count: buttons.count, screenScale: scale)
            if buttons.count <= 4 {
                for (button, x) in zip(buttons, xs) {
                    button.frame = CGRect(origin: CGPoint(x: x, y: Rules.portraitTabY), size: button.frame.size)
                }
            }
            self.doneButton.frame = Rules.portraitDoneFrame(toolbarWidth: size.width, doneSize: self.doneButton.frame.size)
        } else {
            let x = Rules.landscapeTabX(toolbarWidth: size.width, toolbarOnLeft: self.toolbarOnLeft, buttonWidth: buttons.first?.frame.width ?? Rules.tabButtonSize)
            let ys = Rules.landscapeTabYs(toolbarHeight: size.height, count: buttons.count)
            if buttons.count <= 4 {
                for (button, y) in zip(buttons, ys) {
                    button.frame = CGRect(origin: CGPoint(x: x, y: y), size: button.frame.size)
                }
            }
            self.cancelButton.frame = Rules.landscapeCancelFrame(toolbarSize: size, toolbarOnLeft: self.toolbarOnLeft)
            self.cancelButton.contentHorizontalAlignment = .center
            self.doneButton.frame = Rules.landscapeDoneFrame(toolbarSize: size, toolbarOnLeft: self.toolbarOnLeft)
            self.doneButton.contentHorizontalAlignment = .center
        }
    }

    // MARK: - Actions

    @objc private func cancelButtonAction() {
        self.cancelPressed?()
    }

    @objc private func doneButtonAction() {
        self.donePressed?()
    }

    @objc private func doneLongPressAction(_ recognizer: UILongPressGestureRecognizer) {
        if recognizer.state == .began {
            self.doneLongPressed?(self.doneButton)
        }
    }

    @objc private func tabButtonAction(_ sender: TlkAvatarEditorTabButton) {
        self.tabPressed?(sender.tab)
    }
}

/// TGModernButton with `modernHighlight` and no highlight image: a highlighted button drops to 0.4 alpha, at once on
/// touch down and over 0.2 s when the touch moves, ends or is cancelled (TGModernButton.m:53-72, :204-219).
private final class TlkAvatarEditorIconButton: UIButton {
    var modernHighlight = true {
        didSet {
            if !self.modernHighlight {
                self.alpha = 1.0
            }
        }
    }
    var hitOutset: CGFloat = 0.0
    private var animateHighlight = false

    override init(frame: CGRect) {
        super.init(frame: frame)
        // `adjustsImageWhenHighlighted = false` (TGPhotoToolbarView.m:60, :81): set by key, the property is deprecated
        // and warnings are errors (as RoundReplyCaptureView.swift does).
        self.setValue(false, forKey: "adjustsImageWhenHighlighted")
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesMoved(touches, with: event)
        self.animateHighlight = false
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesEnded(touches, with: event)
        self.animateHighlight = false
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        self.animateHighlight = true
        super.touchesCancelled(touches, with: event)
        self.animateHighlight = false
    }

    override var isHighlighted: Bool {
        didSet {
            guard self.modernHighlight else {
                return
            }
            let alpha: CGFloat = (self.isHighlighted ? TlkAvatarEditorToolbarRules.highlightedAlpha : 1.0) * (self.isEnabled ? 1.0 : 0.5)
            if abs(alpha - self.alpha) > CGFloat(Float.ulpOfOne) {
                if self.animateHighlight {
                    UIView.animate(withDuration: TlkAvatarEditorToolbarRules.highlightFadeDuration, animations: {
                        self.alpha = alpha
                    })
                } else {
                    self.alpha = alpha
                }
            }
        }
    }

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        if self.alpha <= CGFloat(Float.ulpOfOne) || self.isHidden {
            return false
        }
        return self.bounds.insetBy(dx: -self.hitOutset, dy: -self.hitOutset).contains(point)
    }
}

/// TGPhotoEditorButton (TGPhotoEditorButton.m): a 33×33 tab button with a light rounded selection plate; the selected
/// icon is dark, an applied tool's icon is the accent yellow, a disabled button is at 0.2. Touches reach 16 pt past it.
final class TlkAvatarEditorTabButton: UIControl {
    typealias Rules = TlkAvatarEditorToolbarRules

    let tab: Rules.Tab
    private let selectionView = UIImageView()
    private let button = TlkAvatarEditorIconButton()
    private let iconImage: UIImage?

    var isApplied = false {
        didSet {
            if self.isApplied != oldValue {
                self.updateIcon()
            }
        }
    }

    var isDisabled = false {
        didSet {
            self.button.isUserInteractionEnabled = !self.isDisabled
            self.button.alpha = self.isDisabled ? Rules.disabledAlpha : 1.0
        }
    }

    init(tab: Rules.Tab) {
        self.tab = tab
        self.iconImage = tab.iconName.flatMap { generateTintedImage(image: UIImage(bundleImageName: $0), color: UIColor(rgb: Rules.iconRGB)) }
        let size = Rules.tabButtonSize
        super.init(frame: CGRect(x: 0.0, y: 0.0, width: size, height: size))
        self.tag = tab.rawValue

        self.selectionView.frame = self.bounds
        self.selectionView.isHidden = true
        self.selectionView.image = TlkAvatarEditorTabButton.selectionBackground
        self.addSubview(self.selectionView)

        self.button.frame = self.bounds
        self.button.hitOutset = Rules.tabHitOutset
        self.button.isExclusiveTouch = true
        self.button.addTarget(self, action: #selector(self.buttonAction), for: .touchUpInside)
        self.addSubview(self.button)

        self.accessibilityTraits = .button
        self.updateIcon()
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    /// Drawn once for all buttons (`dispatch_once`, TGPhotoEditorButton.m:24-37): 0xd1d1d1, radius 8, stretched from
    /// a quarter of the height.
    private static let selectionBackground: UIImage? = {
        let size = Rules.tabButtonSize
        let image = generateImage(CGSize(width: size, height: size), opaque: false, rotatedContext: { contextSize, context in
            context.clear(CGRect(origin: .zero, size: contextSize))
            context.setFillColor(UIColor(rgb: Rules.selectionBackgroundRGB).cgColor)
            context.addPath(UIBezierPath(roundedRect: CGRect(origin: .zero, size: contextSize), cornerRadius: Rules.selectionCornerRadius).cgPath)
            context.fillPath()
        })
        let cap = size / 4.0
        return image?.resizableImage(withCapInsets: UIEdgeInsets(top: cap, left: cap, bottom: cap, right: cap))
    }()

    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        return self.bounds.insetBy(dx: -Rules.tabHitOutset, dy: -Rules.tabHitOutset).contains(point)
    }

    /// `setIconImage:` and `updateIcon` (TGPhotoEditorButton.m:61-125): normal white, applied yellow, the selected
    /// state dark (`toolbarSelectedIconColor`).
    private func updateIcon() {
        let normal: UIImage?
        if self.isApplied {
            normal = generateTintedImage(image: self.iconImage, color: UIColor(rgb: Rules.appliedIconRGB))
        } else {
            normal = self.iconImage
        }
        self.button.setImage(normal, for: .normal)
        let selected = generateTintedImage(image: self.iconImage, color: UIColor(rgb: Rules.selectedIconRGB))
        self.button.setImage(selected, for: .selected)
        self.button.setImage(selected, for: [.selected, .highlighted])
    }

    func setSelected(_ selected: Bool, animated: Bool) {
        self.isSelected = selected
        if self.tab.dontHighlightOnSelection {
            return
        }
        self.button.isSelected = selected
        self.button.modernHighlight = !selected
        if animated {
            if selected {
                self.selectionView.isHidden = false
                self.selectionView.alpha = 0.0
                UIView.animate(withDuration: Rules.selectionFadeInDuration, animations: {
                    self.selectionView.alpha = 1.0
                })
            } else {
                self.selectionView.isHidden = true
            }
        } else {
            self.selectionView.isHidden = !selected
        }
    }

    @objc private func buttonAction() {
        self.sendActions(for: .touchUpInside)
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
