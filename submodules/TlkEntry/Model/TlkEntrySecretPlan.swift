import Foundation
import CoreGraphics

/// The two-step password screen: picture, title, help text, the password field over a hairline, «Forgot password?»
/// and, when the account can only be reset, the reset link; the Continue button at the bottom.
public enum TlkEntrySecretPart: Hashable, Sendable {
    case picture
    case title
    case help
    case field
    case hairline
    case forgot
    case reset
}

public struct TlkEntrySecretMeasures: Equatable, Sendable {
    public var title: CGSize
    public var help: CGSize
    public var forgot: CGSize
    public var reset: CGSize

    public init(title: CGSize, help: CGSize, forgot: CGSize, reset: CGSize) {
        self.title = title
        self.help = help
        self.forgot = forgot
        self.reset = reset
    }
}

public struct TlkEntrySecretLayout: Equatable, Sendable {
    public var frames: [TlkEntrySecretPart: CGRect]
    /// The Continue button; nil on small phones (it is the navigation bar's Next there).
    public var proceed: CGRect?

    public init(frames: [TlkEntrySecretPart: CGRect], proceed: CGRect?) {
        self.frames = frames
        self.proceed = proceed
    }
}

public enum TlkEntrySecretPlan {
    public static let pictureSize = CGSize(width: 100.0, height: 100.0)
    public static let proceedHeight: CGFloat = 50.0
    public static let fieldHeight: CGFloat = 44.0

    /// How wide the title, forgot and reset texts may be.
    public static func textWidth(_ viewport: TlkEntryViewport) -> CGFloat {
        return viewport.maximumWidth
    }

    /// How wide the help text may be.
    public static func helpWidth(_ viewport: TlkEntryViewport) -> CGFloat {
        return viewport.maximumWidth - 28.0
    }

    public static func layout(viewport: TlkEntryViewport, measures: TlkEntrySecretMeasures, showsReset: Bool) -> TlkEntrySecretLayout {
        let maximumWidth = viewport.maximumWidth
        var top = viewport.topInset
        let titleInset: CGFloat = viewport.size.width > 320.0 ? 18.0 : 0.0
        let additionalBottomInset: CGFloat = viewport.size.width > 320.0 ? 110.0 : 20.0

        var pieces: [TlkEntryPiece<TlkEntrySecretPart>] = []
        pieces.append(TlkEntryPiece(key: .title, size: measures.title, above: .fixed(titleInset)))
        pieces.append(TlkEntryPiece(key: .help, size: measures.help, above: .fixed(18.0)))
        pieces.append(TlkEntryPiece(key: .field, size: CGSize(width: maximumWidth - 80.0, height: TlkEntrySecretPlan.fieldHeight), above: TlkEntryGap(share: 32.0, cap: 60.0)))
        pieces.append(TlkEntryPiece(key: .hairline, size: CGSize(width: maximumWidth - 48.0, height: viewport.pixel), above: .none))
        pieces.append(TlkEntryPiece(key: .forgot, size: measures.forgot, above: TlkEntryGap(share: 48.0, cap: 100.0)))
        if showsReset {
            pieces.append(TlkEntryPiece(key: .reset, size: measures.reset, above: .fixed(10.0)))
        }

        var proceed: CGRect?
        if !viewport.isCompact {
            pieces.insert(TlkEntryPiece(key: .picture, size: TlkEntrySecretPlan.pictureSize, above: .fixed(10.0)), at: 0)
            proceed = viewport.proceedFrame(height: TlkEntrySecretPlan.proceedHeight)
            if !TlkEntryColumn.fits(height: viewport.size.height - top - viewport.bottomInset - additionalBottomInset, pieces: pieces) {
                pieces.removeFirst()
                top = viewport.navigationBarHeight
            }
        } else {
            top = viewport.navigationBarHeight
        }

        let area = CGRect(x: viewport.bandMinX, y: top, width: viewport.bandWidth, height: viewport.size.height - top - viewport.bottomInset - additionalBottomInset)
        return TlkEntrySecretLayout(frames: TlkEntryColumn.place(area: area, pieces: pieces), proceed: proceed)
    }
}

/// What the password field does with typing.
public enum TlkEntrySecretRules {
    /// Continue is enabled once something is typed.
    public static func canProceed(_ text: String) -> Bool {
        return !text.isEmpty
    }

    /// After a wrong password the first deletion clears the whole field (`clearOnce` is then spent): true when the
    /// edit is that deletion and the field should be emptied instead of applying it.
    public static func clearsField(clearOnce: Bool, replacedLength: Int, replacementLength: Int) -> Bool {
        return clearOnce && replacedLength > replacementLength
    }
}
