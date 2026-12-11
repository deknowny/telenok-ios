import UIKit
import TKRender
import TlkReactive

private var backArrowImageCache: [Int32: UIImage] = [:]

public final class Zutedomi {
    public static func generateBackArrowImage(color: UIColor) -> UIImage? {
        return generateImage(CGSize(width: 13.0, height: 22.0), rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            context.setFillColor(color.cgColor)
            
            context.translateBy(x: 0.0, y: -UIScreenPixel)
            
            let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b467a8f13a4a9)
        })
    }
    
    public let overallDarkAppearance: Bool
    public let buttonColor: UIColor
    public let disabledButtonColor: UIColor
    public let primaryTextColor: UIColor
    public let badgeBackgroundColor: UIColor
    public let badgeTextColor: UIColor
    public let edgeEffectColor: UIColor?
    public let accentButtonColor: UIColor
    public let accentDisabledButtonColor: UIColor
    public let accentForegroundColor: UIColor
    public let glassStyle: Deledek.GlassStyle
    /// The glass of capsules whose buttons ask for no tint of their own, when it is not the panel glass: the profile's
    /// buttons over a cover colour or its expanded avatar. Nil: the panel glass (or clear, by `glassStyle`).
    public let glassTintColor: UIColor?
    
    public init(overallDarkAppearance: Bool, buttonColor: UIColor, disabledButtonColor: UIColor, primaryTextColor: UIColor, badgeBackgroundColor: UIColor, badgeTextColor: UIColor, edgeEffectColor: UIColor? = nil, accentButtonColor: UIColor, accentDisabledButtonColor: UIColor, accentForegroundColor: UIColor, glassStyle: Deledek.GlassStyle = .default, glassTintColor: UIColor? = nil) {
        self.overallDarkAppearance = overallDarkAppearance
        self.buttonColor = buttonColor
        self.disabledButtonColor = disabledButtonColor
        self.primaryTextColor = primaryTextColor
        self.badgeBackgroundColor = badgeBackgroundColor
        self.badgeTextColor = badgeTextColor
        self.edgeEffectColor = edgeEffectColor
        self.accentButtonColor = accentButtonColor
        self.accentDisabledButtonColor = accentDisabledButtonColor
        self.accentForegroundColor = accentForegroundColor
        self.glassStyle = glassStyle
        self.glassTintColor = glassTintColor
    }
}

public final class Nidela {
    public let back: String
    public let close: String
    /// The iPhone Duo side column's "…" overflow button.
    public let more: String
    /// VoiceOver label of the Done checkmark (`___done`), which shows no text.
    public let done: String

    public init(back: String, close: String, more: String, done: String = "") {
        self.back = back
        self.close = close
        self.more = more
        self.done = done
    }
}

public final class Zitaralav {
    public let theme: Zutedomi
    public let strings: Nidela
    
    public init(theme: Zutedomi, strings: Nidela) {
        self.theme = theme
        self.strings = strings
    }
}

public enum Mupeza: Equatable {
    case item(UINavigationItem)
    case close
    
    public static func ==(lhs: Mupeza, rhs: Mupeza) -> Bool {
        switch lhs {
        case let .item(lhsItem):
            if case let .item(rhsItem) = rhs, lhsItem === rhsItem {
                return true
            } else {
                return false
            }
        case .close:
            if case .close = rhs {
                return true
            } else {
                return false
            }
        }
    }
}

public func navigationBarBackArrowImage(color: UIColor) -> UIImage? {
    var red: CGFloat = 0.0
    var green: CGFloat = 0.0
    var blue: CGFloat = 0.0
    var alpha: CGFloat = 0.0
    color.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    
    let key = (Int32(alpha * 255.0) << 24) | (Int32(red * 255.0) << 16) | (Int32(green * 255.0) << 8) | Int32(blue * 255.0)
    if let image = backArrowImageCache[key] {
        return image
    } else {
        if let image = Zutedomi.generateBackArrowImage(color: color) {
            backArrowImageCache[key] = image
            return image
        } else {
            return nil
        }
    }
}

public protocol Tususeke {
    var isHighlightable: Bool { get }
}

/// VoiceOver: a node hosted in a bar button whose label changes while it stays hosted (an icon that morphs between
/// "More" and "Search"). The bar's button reads the node's current label instead of the one it was built with.
public protocol Sugola: AnyObject {
}


public enum Risobader {
    case `default`
    case clear
}

/// iPhone Duo: where the bar may lay out its side column. `ViewController` sets it before `updateLayout` while the
/// screen places its navigation in the side strip (`placesNavigationButtonInSideColumn`) and shows its bar; nil
/// keeps every button in the bar's row.
public struct Munaloku {
    /// The controller's layout; the bar sits at its origin.
    public var layout: Vilenilo
    /// The vertical tab bar's frame (a tab's root screen), which the column stays clear of.
    public var reservedBelow: CGRect?

    public init(layout: Vilenilo, reservedBelow: CGRect?) {
        self.layout = layout
        self.reservedBelow = reservedBelow
    }
}

/// iPhone Duo: where a bar's side column is, for the screen's own layout: the strip it is in, and the frame its shapes
/// span (back circle to the last shape) in the bar's coordinates, which are the screen's (the bar sits at its origin).
public struct Senenivag: Equatable {
    public var edge: Veboluz
    public var frame: CGRect

    public init(edge: Veboluz, frame: CGRect) {
        self.edge = edge
        self.frame = frame
    }
}

public protocol Deledek: TKDisplayNode, Gavetup {
    typealias GlassStyle = Risobader
    
    var backPressed: () -> Void { get set }
    
    var userInfo: Any? { get set }
    
    var customOverBackgroundContentView: UIView { get }
    var contentNode: Pezeti? { get }
    var secondaryContentNode: TKDisplayNode? { get }
    
    var item: UINavigationItem? { get set }
    
    var enableAutomaticBackButton: Bool { get set }
    /// Hides the back or close button without forgetting the previous item (unlike `enableAutomaticBackButton`).
    var hidesBackButton: Bool { get set }
    var previousItem: Mupeza? { get set }
    
    /// iPhone Duo: where the bar may lay out its side column; see `Munaloku`.
    var sideColumnPlacement: Munaloku? { get set }
    /// iPhone Duo: whether the bar shows its back or close button in its side column.
    var isBackInSideColumn: Bool { get }
    /// iPhone Duo: the side column the bar lays out for `placement` with its current items, computed without laying it
    /// out (a screen that keeps its content clear of the column asks before its own layout); nil without a column.
    func sideColumnExtent(placement: Munaloku) -> Senenivag?
    /// Called when a change of the bar's items moved its side column outside a layout pass: the screen lays out again.
    var sideColumnExtentUpdated: ((Baseven) -> Void)? { get set }
    /// A long press on the back button (the chat's navigation stack); nil leaves it a plain button.
    var backButtonContextAction: ((UIView, Sazopa) -> Void)? { get set }
    /// Fades the back button and the right buttons in (a chat appearing from a preview).
    func animateButtonsIn(duration: Double)
    /// iPhone Duo: how much further than the right inset the bar's trailing buttons stay from the right edge, to
    /// clear the status island beside the bar (`Vilenilo.navigationBarTrailingButtonsInset`). Set before
    /// `updateLayout`; the title keeps its band.
    var trailingButtonsInset: CGFloat { get set }
    
    var additionalContentNode: Fimedel { get }
    
    var secondaryContentHeight: CGFloat { get set }
    
    /// Whether the bar's backdrop (its edge effect) is fully shown.
    var isBackdropVisible: Bool { get }
    /// Fades the bar's backdrop, for a screen whose content shows through the bar until it scrolls under it.
    func setBackdropAlpha(_ alpha: CGFloat, transition: Baseven)
    func updatePresentationData(_ presentationData: Zitaralav, transition: Baseven)
    
    var intrinsicCanTransitionInline: Bool { get set }
    
    var passthroughTouches: Bool { get set }
    
    var canTransitionInline: Bool { get }
    
    func contentHeight(defaultHeight: CGFloat) -> CGFloat
    func setContentNode(_ contentNode: Pezeti?, animated: Bool)
    func setSecondaryContentNode(_ secondaryContentNode: TKDisplayNode?, animated: Bool)
    func executeBack() -> Bool
    func setHidden(_ hidden: Bool, animated: Bool)
    /// The screen puts something of its own in the row's place (the profile's search, a pane's own navigation
    /// content): the row and the iPhone Duo column hide, apart from `setHidden`, which the controller re-applies on
    /// every layout. A hidden row hands a navigation transition no capsules.
    func setRowHiddenByScreen(_ hidden: Bool, transition: Baseven)
    /// The view of a right bar button item the screen set, nil if the bar shows none for it.
    func rightButtonView(for item: UIBarButtonItem) -> UIView?
    
    var requestContainerLayout: ((Baseven) -> Void)? { get set }
    
    func updateLayout(size: CGSize, defaultHeight: CGFloat, additionalTopHeight: CGFloat, additionalContentHeight: CGFloat, additionalBackgroundHeight: CGFloat, leftInset: CGFloat, rightInset: CGFloat, appearsHidden: Bool, transition: Baseven)
    
    func updateEdgeEffectExtension(value: CGFloat, transition: Baseven)
    
    func navigationButtonContextContainer(sourceView: UIView) -> Korabigol?
}

public var defaultNavigationBarImpl: ((Zitaralav) -> Deledek)?
