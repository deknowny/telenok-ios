import Foundation
import UIKit
import SwiftUI
import TlkEntry

/// The words of the new-account screen (from the app's strings).
public struct TlkEntryNameWords: Equatable {
    public var title: String
    public var help: String
    public var firstPlaceholder: String
    public var lastPlaceholder: String
    /// The terms line with the link in brackets: «By signing up, you agree to the [Terms of Service].»
    public var terms: String
    public var proceed: String
    /// What VoiceOver calls the photo circle.
    public var photoLabel: String

    public init(title: String, help: String, firstPlaceholder: String, lastPlaceholder: String, terms: String, proceed: String, photoLabel: String) {
        self.title = title
        self.help = help
        self.firstPlaceholder = firstPlaceholder
        self.lastPlaceholder = lastPlaceholder
        self.terms = terms
        self.proceed = proceed
        self.photoLabel = photoLabel
    }
}

struct TlkEntryNameScene: Equatable {
    var size: CGSize = .zero
    var frames: [TlkEntryNamePart: CGRect] = [:]
    var proceed: CGRect?
    var title: TlkEntryInk?
    var help: TlkEntryInk?
    var terms: TlkEntryInk?
    var showsTerms = false
    var proceedTitle: TlkEntryInk?
    var photo: UIImage?
    var busy = false
}

@MainActor
final class TlkEntryNameStage: ObservableObject {
    @Published var scene = TlkEntryNameScene()
}

struct TlkEntryNameCanvas: View {
    @ObservedObject var stage: TlkEntryNameStage
    let palette: TlkEntryPalette
    let words: TlkEntryNameWords
    let icon: UIImage?
    let proceed: @MainActor () -> Void
    let pickPhoto: @MainActor () -> Void
    let openTerms: @MainActor () -> Void

    var body: some View {
        let scene = self.stage.scene
        ZStack(alignment: .topLeading) {
            Color.clear
                .frame(width: scene.size.width, height: scene.size.height)
            if let frame = scene.frames[.photo] {
                Button {
                    self.pickPhoto()
                } label: {
                    TlkEntryPhotoCircle(size: frame.size, fill: self.palette.accent.withAlphaComponent(0.1), icon: self.icon, photo: scene.photo)
                }
                .buttonStyle(TlkEntryDimStyle())
                .offset(x: frame.minX, y: frame.minY)
                .accessibilityLabel(Text(self.words.photoLabel))
            }
            if let ink = scene.title, let frame = scene.frames[.title] {
                TlkEntryInkView(ink: ink)
                    .offset(x: frame.minX, y: frame.minY)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(self.words.title))
                    .accessibilityAddTraits(.isHeader)
                    .accessibilityIdentifier("Auth.SetName.Title")
            }
            if let ink = scene.help, let frame = scene.frames[.help] {
                TlkEntryInkView(ink: ink)
                    .offset(x: frame.minX, y: frame.minY)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(Text(self.words.help))
            }
            ForEach([TlkEntryNamePart.firstHairline, TlkEntryNamePart.lastHairline], id: \.self) { part in
                if let frame = scene.frames[part] {
                    Color(self.palette.hairline)
                        .frame(width: frame.width, height: frame.height)
                        .offset(x: frame.minX, y: frame.minY)
                        .accessibilityHidden(true)
                }
            }
            if scene.showsTerms, let ink = scene.terms, let frame = scene.frames[.terms] {
                TlkEntryLinkedText(ink: ink, tint: Color(self.palette.accent.withAlphaComponent(0.2)), label: ink.text.string.string, open: self.openTerms)
                    .offset(x: frame.minX, y: frame.minY)
            }
            if let frame = scene.proceed, let title = scene.proceedTitle {
                TlkEntryProceed(size: frame.size, title: title, disabledTitle: title, enabled: true, busy: scene.busy, palette: self.palette, action: self.proceed)
                    .accessibilityIdentifier("Auth.SetName.ContinueButton")
                    .offset(x: frame.minX, y: frame.minY)
            }
        }
        .frame(width: scene.size.width, height: scene.size.height, alignment: .topLeading)
    }
}

/// The photo circle: the accent at 10% with the camera icon, or the chosen photo cut to the circle.
struct TlkEntryPhotoCircle: View {
    let size: CGSize
    let fill: UIColor
    let icon: UIImage?
    let photo: UIImage?

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(self.fill))
            if let icon = self.icon {
                Image(uiImage: icon)
            }
            if let photo = self.photo {
                Image(uiImage: photo)
                    .resizable()
                    .frame(width: self.size.width, height: self.size.height)
                    .clipShape(Circle())
            }
        }
        .frame(width: self.size.width, height: self.size.height)
        .contentShape(Circle())
    }
}

/// The new-account screen drawn by Telenok's own code: SwiftUI draws the photo circle, texts, hairlines, the terms
/// link and the button; the two name fields are UIKit views on top, at the frames TlkEntryNamePlan gives.
@available(iOS 16.4, *)
@preconcurrency @MainActor
public final class TlkEntryNameView: UIView, UITextFieldDelegate {
    public let firstField: TlkEntryField
    public let lastField: TlkEntryField
    private let stage: TlkEntryNameStage
    private let host: UIHostingController<TlkEntryNameCanvas>
    private let words: TlkEntryNameWords
    private let palette: TlkEntryPalette
    private let scale: CGFloat
    private var inks: [String: TlkEntryInk] = [:]
    private var lastViewport: TlkEntryViewport?

    public var onProceed: (() -> Void)?
    public var onPickPhoto: (() -> Void)?
    public var onOpenTerms: (() -> Void)?

    public var showsTerms = false {
        didSet {
            self.stage.scene.showsTerms = self.showsTerms
        }
    }

    public var busy = false {
        didSet {
            self.firstField.alpha = self.busy ? 0.6 : 1.0
            self.lastField.alpha = self.busy ? 0.6 : 1.0
            self.stage.scene.busy = self.busy
        }
    }

    /// The chosen photo (drawn cut to the circle), nil for the camera icon.
    public var photo: UIImage? {
        didSet {
            self.stage.scene.photo = self.photo
        }
    }

    public var name: (first: String, last: String) {
        return (self.firstField.text ?? "", self.lastField.text ?? "")
    }

    /// `icon`: the camera icon in the accent colour.
    public init(words: TlkEntryNameWords, palette: TlkEntryPalette, icon: UIImage?, scale: CGFloat) {
        self.words = words
        self.palette = palette
        self.scale = scale
        let stage = TlkEntryNameStage()
        self.stage = stage
        self.firstField = TlkEntryField()
        self.lastField = TlkEntryField()
        self.host = UIHostingController(rootView: TlkEntryNameCanvas(stage: stage, palette: palette, words: words, icon: icon, proceed: {}, pickPhoto: {}, openTerms: {}))
        super.init(frame: .zero)

        self.backgroundColor = palette.background
        self.host.safeAreaRegions = []
        self.host.view.backgroundColor = .clear
        self.addSubview(self.host.view)

        let font = TlkEntryFont.field()
        self.firstField.style(font: font, palette: palette, placeholder: words.firstPlaceholder)
        self.firstField.returnKeyType = .next
        self.firstField.autocapitalizationType = .words
        self.firstField.autocorrectionType = .no
        self.firstField.textContentType = .givenName
        self.firstField.accessibilityIdentifier = "Auth.SetName.FirstNameField"
        self.firstField.accessibilityLabel = words.firstPlaceholder
        self.firstField.delegate = self

        self.lastField.style(font: font, palette: palette, placeholder: words.lastPlaceholder)
        self.lastField.returnKeyType = .done
        self.lastField.autocapitalizationType = .words
        self.lastField.autocorrectionType = .no
        self.lastField.textContentType = .familyName
        self.lastField.accessibilityIdentifier = "Auth.SetName.LastNameField"
        self.lastField.accessibilityLabel = words.lastPlaceholder
        self.lastField.delegate = self

        self.addSubview(self.firstField)
        self.addSubview(self.lastField)

        self.host.rootView = TlkEntryNameCanvas(stage: stage, palette: palette, words: words, icon: icon, proceed: { [weak self] in
            self?.onProceed?()
        }, pickPhoto: { [weak self] in
            self?.onPickPhoto?()
        }, openTerms: { [weak self] in
            self?.onOpenTerms?()
        })
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    /// Prefills the fields (the name the server suggests), in the placeholder colour as before.
    public func setName(first: String, last: String) {
        let font = TlkEntryFont.field()
        self.firstField.attributedText = NSAttributedString(string: first, attributes: [.font: font, .foregroundColor: self.palette.placeholder])
        self.lastField.attributedText = NSAttributedString(string: last, attributes: [.font: font, .foregroundColor: self.palette.placeholder])
    }

    public func focus() {
        self.firstField.becomeFirstResponder()
    }

    /// The first field shakes while it is empty (no name at all).
    public func shake() {
        if TlkEntryNameRules.shakesFirstField(first: self.firstField.text ?? "") {
            self.firstField.tlkEntryShake()
        }
    }

    /// Lays the screen out in `viewport`, moving everything over `duration` seconds (0: at once).
    public func layout(viewport: TlkEntryViewport, duration: Double) {
        self.lastViewport = viewport
        let titleWidth = TlkEntryNamePlan.titleWidth(viewport)
        let helpWidth = TlkEntryNamePlan.helpWidth(viewport)
        let buttonWidth = viewport.bottomMaximumWidth - 48.0

        let title = self.ink("title|\(titleWidth)") {
            TlkEntryInk.block(self.words.title, font: TlkEntryFont.title(), color: self.palette.text, width: titleWidth, centered: false, scale: self.scale)
        }
        let help = self.ink("help|\(helpWidth)") {
            TlkEntryInk.block(self.words.help, font: TlkEntryFont.body(16.0), color: self.palette.text, width: helpWidth, centered: true, scale: self.scale)
        }
        let terms = self.ink("terms|\(helpWidth)") {
            TlkEntryInk.block(self.words.terms, font: TlkEntryFont.body(13.0), color: self.palette.secondaryText, width: helpWidth, centered: true, link: self.palette.accent, scale: self.scale)
        }
        let proceedTitle = self.ink("proceed|\(buttonWidth)") {
            TlkEntryInk.line(self.words.proceed, font: TlkEntryFont.button(), color: self.palette.buttonText, width: buttonWidth, scale: self.scale)
        }

        let layout = TlkEntryNamePlan.layout(viewport: viewport, measures: TlkEntryNameMeasures(title: title.size, help: help.size, terms: terms.size))

        var scene = self.stage.scene
        scene.size = viewport.size
        scene.frames = layout.frames
        scene.proceed = layout.proceed
        scene.title = title
        scene.help = help
        scene.terms = terms
        scene.showsTerms = self.showsTerms
        scene.proceedTitle = proceedTitle
        scene.photo = self.photo
        scene.busy = self.busy

        let apply: @MainActor @Sendable () -> Void = {
            self.host.view.frame = CGRect(origin: .zero, size: viewport.size)
            if let frame = layout.frames[.firstField] {
                self.firstField.frame = frame
            }
            if let frame = layout.frames[.lastField] {
                self.lastField.frame = frame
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

    public func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField === self.firstField {
            self.lastField.becomeFirstResponder()
        } else {
            self.onProceed?()
        }
        return false
    }
}
