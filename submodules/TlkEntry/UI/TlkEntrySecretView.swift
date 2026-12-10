import Foundation
import UIKit
import SwiftUI
import TlkEntry

/// The words of the two-step password screen (from the app's strings).
public struct TlkEntrySecretWords: Equatable {
    public var title: String
    public var help: String
    public var forgot: String
    public var reset: String
    public var proceed: String
    /// What VoiceOver calls the field (it shows only the password hint).
    public var fieldLabel: String

    public init(title: String, help: String, forgot: String, reset: String, proceed: String, fieldLabel: String) {
        self.title = title
        self.help = help
        self.forgot = forgot
        self.reset = reset
        self.proceed = proceed
        self.fieldLabel = fieldLabel
    }
}

struct TlkEntrySecretScene: Equatable {
    var size: CGSize = .zero
    var frames: [TlkEntrySecretPart: CGRect] = [:]
    var proceed: CGRect?
    var title: TlkEntryInk?
    var help: TlkEntryInk?
    var forgot: TlkEntryInk?
    var reset: TlkEntryInk?
    var proceedTitle: TlkEntryInk?
    var proceedDisabledTitle: TlkEntryInk?
    var enabled = false
    var busy = false
}

@MainActor
final class TlkEntrySecretStage: ObservableObject {
    @Published var scene = TlkEntrySecretScene()
}

struct TlkEntrySecretCanvas: View {
    @ObservedObject var stage: TlkEntrySecretStage
    let palette: TlkEntryPalette
    let words: TlkEntrySecretWords
    let proceed: @MainActor () -> Void
    let forgot: @MainActor () -> Void
    let reset: @MainActor () -> Void

    var body: some View {
        let scene = self.stage.scene
        ZStack(alignment: .topLeading) {
            Color.clear
                .frame(width: scene.size.width, height: scene.size.height)
            if let ink = scene.title, let frame = scene.frames[.title] {
                TlkEntryInkView(ink: ink)
                    .offset(x: frame.minX, y: frame.minY)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(self.words.title))
                    .accessibilityAddTraits(.isHeader)
            }
            if let ink = scene.help, let frame = scene.frames[.help] {
                TlkEntryInkView(ink: ink)
                    .offset(x: frame.minX, y: frame.minY)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(self.words.help))
            }
            if let frame = scene.frames[.hairline] {
                Color(self.palette.hairline)
                    .frame(width: frame.width, height: frame.height)
                    .offset(x: frame.minX, y: frame.minY)
                    .accessibilityHidden(true)
            }
            if let ink = scene.forgot, let frame = scene.frames[.forgot] {
                Button {
                    self.forgot()
                } label: {
                    TlkEntryInkView(ink: ink)
                        .contentShape(Rectangle())
                }
                .buttonStyle(TlkEntryDimStyle())
                .offset(x: frame.minX, y: frame.minY)
                .accessibilityLabel(Text(self.words.forgot))
            }
            if let ink = scene.reset, let frame = scene.frames[.reset] {
                Button {
                    self.reset()
                } label: {
                    TlkEntryInkView(ink: ink)
                        .contentShape(Rectangle())
                }
                .buttonStyle(TlkEntryDimStyle())
                .offset(x: frame.minX, y: frame.minY)
                .accessibilityLabel(Text(self.words.reset))
            }
            if let frame = scene.proceed, let title = scene.proceedTitle, let disabledTitle = scene.proceedDisabledTitle {
                TlkEntryProceed(size: frame.size, title: title, disabledTitle: disabledTitle, enabled: scene.enabled, busy: scene.busy, palette: self.palette, action: self.proceed)
                    .offset(x: frame.minX, y: frame.minY)
            }
        }
        .frame(width: scene.size.width, height: scene.size.height, alignment: .topLeading)
    }
}

/// The two-step password screen drawn by Telenok's own code: SwiftUI draws the texts, the hairline, the links and
/// the button; the password field (and the picture the bridge passes in) are UIKit views on top, at the frames
/// TlkEntrySecretPlan gives. Main thread only; `@preconcurrency` lets the Swift 5 sign-in screens use it as any UIView.
@available(iOS 16.4, *)
@preconcurrency @MainActor
public final class TlkEntrySecretView: UIView, UITextFieldDelegate {
    public let field: TlkEntryField
    private let stage: TlkEntrySecretStage
    private let host: UIHostingController<TlkEntrySecretCanvas>
    private let words: TlkEntrySecretWords
    private let palette: TlkEntryPalette
    private let scale: CGFloat
    private var inks: [String: TlkEntryInk] = [:]
    private var hint = ""
    private var clearOnce = false
    private var lastViewport: TlkEntryViewport?

    public var onProceed: (() -> Void)?
    public var onForgot: (() -> Void)?
    public var onReset: (() -> Void)?

    /// The picture above the title (the bridge's animation); placed and shown by the layout.
    public var picture: UIView? {
        didSet {
            oldValue?.removeFromSuperview()
            if let picture = self.picture {
                picture.isHidden = true
                self.insertSubview(picture, belowSubview: self.field)
            }
        }
    }

    public var showsReset = false {
        didSet {
            if self.showsReset != oldValue, let viewport = self.lastViewport {
                self.layout(viewport: viewport, duration: 0.0)
            }
        }
    }

    public var busy = false {
        didSet {
            self.field.alpha = self.busy ? 0.6 : 1.0
            self.stage.scene.busy = self.busy
        }
    }

    public var password: String {
        return self.field.text ?? ""
    }

    public init(words: TlkEntrySecretWords, palette: TlkEntryPalette, scale: CGFloat) {
        self.words = words
        self.palette = palette
        self.scale = scale
        let stage = TlkEntrySecretStage()
        self.stage = stage
        self.field = TlkEntryField()
        self.host = UIHostingController(rootView: TlkEntrySecretCanvas(stage: stage, palette: palette, words: words, proceed: {}, forgot: {}, reset: {}))
        super.init(frame: .zero)

        self.backgroundColor = palette.background
        self.host.safeAreaRegions = []
        self.host.view.backgroundColor = .clear
        self.addSubview(self.host.view)

        self.field.style(font: TlkEntryFont.field(), palette: palette, placeholder: "")
        self.field.isSecureTextEntry = true
        self.field.returnKeyType = .done
        self.field.accessibilityLabel = words.fieldLabel
        self.field.delegate = self
        self.field.addTarget(self, action: #selector(self.textChanged), for: .editingChanged)
        self.addSubview(self.field)

        self.host.rootView = TlkEntrySecretCanvas(stage: stage, palette: palette, words: words, proceed: { [weak self] in
            self?.onProceed?()
        }, forgot: { [weak self] in
            self?.onForgot?()
        }, reset: { [weak self] in
            self?.onReset?()
        })
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    /// The password hint shown as the field's placeholder.
    public func setHint(_ hint: String) {
        self.hint = hint
        self.field.attributedPlaceholder = NSAttributedString(string: hint, attributes: [.font: TlkEntryFont.field(), .foregroundColor: self.palette.placeholder])
    }

    public func focus() {
        self.field.becomeFirstResponder()
    }

    /// The field shakes (nothing typed).
    public func shake() {
        self.field.tlkEntryShake()
    }

    /// The password was wrong: the next deletion clears the field.
    public func markWrong() {
        self.clearOnce = true
    }

    /// Lays the screen out in `viewport`, moving everything over `duration` seconds (0: at once).
    public func layout(viewport: TlkEntryViewport, duration: Double) {
        self.lastViewport = viewport
        let textWidth = TlkEntrySecretPlan.textWidth(viewport)
        let helpWidth = TlkEntrySecretPlan.helpWidth(viewport)
        let buttonWidth = viewport.bottomMaximumWidth - 48.0

        let title = self.ink("title|\(textWidth)") {
            TlkEntryInk.block(self.words.title, font: TlkEntryFont.title(), color: self.palette.text, width: textWidth, centered: false, scale: self.scale)
        }
        let help = self.ink("help|\(helpWidth)") {
            TlkEntryInk.block(self.words.help, font: TlkEntryFont.body(17.0), color: self.palette.text, width: helpWidth, spacing: 0.1, centered: true, scale: self.scale)
        }
        let forgot = self.ink("forgot|\(textWidth)") {
            TlkEntryInk.line(self.words.forgot, font: TlkEntryFont.body(16.0), color: self.palette.accent, width: textWidth, scale: self.scale)
        }
        let reset = self.ink("reset|\(textWidth)") {
            TlkEntryInk.line(self.words.reset, font: TlkEntryFont.body(16.0), color: self.palette.destructive, width: textWidth, scale: self.scale)
        }
        let proceedTitle = self.ink("proceed|\(buttonWidth)") {
            TlkEntryInk.line(self.words.proceed, font: TlkEntryFont.button(), color: self.palette.buttonText, width: buttonWidth, scale: self.scale)
        }
        let proceedDisabledTitle = self.ink("proceed-off|\(buttonWidth)") {
            TlkEntryInk.line(self.words.proceed, font: TlkEntryFont.button(), color: self.palette.buttonDisabledText, width: buttonWidth, scale: self.scale)
        }

        let measures = TlkEntrySecretMeasures(title: title.size, help: help.size, forgot: forgot.size, reset: reset.size)
        let layout = TlkEntrySecretPlan.layout(viewport: viewport, measures: measures, showsReset: self.showsReset)

        var scene = self.stage.scene
        scene.size = viewport.size
        scene.frames = layout.frames
        scene.proceed = layout.proceed
        scene.title = title
        scene.help = help
        scene.forgot = forgot
        scene.reset = self.showsReset ? reset : nil
        scene.proceedTitle = proceedTitle
        scene.proceedDisabledTitle = proceedDisabledTitle
        scene.enabled = TlkEntrySecretRules.canProceed(self.password)
        scene.busy = self.busy

        let apply: @MainActor @Sendable () -> Void = {
            self.host.view.frame = CGRect(origin: .zero, size: viewport.size)
            if let frame = layout.frames[.field] {
                self.field.frame = frame
            }
            if let picture = self.picture {
                if let frame = layout.frames[.picture] {
                    picture.frame = frame
                    picture.isHidden = false
                } else {
                    picture.isHidden = true
                }
            }
        }
        if duration > 0.0 {
            UIView.animate(withDuration: duration, delay: 0.0, options: [.curveEaseInOut, .beginFromCurrentState], animations: apply)
            withAnimation(.easeInOut(duration: duration)) {
                self.stage.scene = scene
            }
        } else {
            apply()
            self.stage.scene = scene
        }
    }

    /// Whether the picture is on screen (the bridge plays it only then).
    public var showsPicture: Bool {
        return !(self.picture?.isHidden ?? true)
    }

    public override func layoutSubviews() {
        super.layoutSubviews()
        if self.host.view.frame.size != self.bounds.size {
            self.host.view.frame = self.bounds
        }
    }

    private func ink(_ key: String, _ make: () -> TlkEntryInk) -> TlkEntryInk {
        if let ink = self.inks[key] {
            return ink
        }
        let ink = make()
        self.inks[key] = ink
        return ink
    }

    @objc private func textChanged() {
        self.stage.scene.enabled = TlkEntrySecretRules.canProceed(self.password)
    }

    public func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if self.clearOnce {
            self.clearOnce = false
            if TlkEntrySecretRules.clearsField(clearOnce: true, replacedLength: range.length, replacementLength: string.count) {
                textField.text = ""
                return false
            }
        }
        return true
    }

    public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        self.onProceed?()
        return false
    }
}
