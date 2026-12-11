import Foundation
import UIKit

/// The sign-in screens' colours (the plain list colours of the current theme).
public struct TlkEntryPalette: Equatable {
    public var background: UIColor
    public var text: UIColor
    public var secondaryText: UIColor
    public var placeholder: UIColor
    public var accent: UIColor
    public var destructive: UIColor
    public var hairline: UIColor
    public var buttonFill: UIColor
    public var buttonText: UIColor
    public var buttonDisabledFill: UIColor
    public var buttonDisabledText: UIColor
    public var keyboard: UIKeyboardAppearance

    public init(background: UIColor, text: UIColor, secondaryText: UIColor, placeholder: UIColor, accent: UIColor, destructive: UIColor, hairline: UIColor, buttonFill: UIColor, buttonText: UIColor, buttonDisabledFill: UIColor, buttonDisabledText: UIColor, keyboard: UIKeyboardAppearance) {
        self.background = background
        self.text = text
        self.secondaryText = secondaryText
        self.placeholder = placeholder
        self.accent = accent
        self.destructive = destructive
        self.hairline = hairline
        self.buttonFill = buttonFill
        self.buttonText = buttonText
        self.buttonDisabledFill = buttonDisabledFill
        self.buttonDisabledText = buttonDisabledText
        self.keyboard = keyboard
    }
}

/// The fonts the sign-in screens use (the system font at fixed sizes: these screens do not follow the text size).
enum TlkEntryFont {
    static func title() -> UIFont {
        return UIFont.systemFont(ofSize: 28.0, weight: .semibold)
    }

    static func body(_ size: CGFloat) -> UIFont {
        return UIFont.systemFont(ofSize: size)
    }

    static func button() -> UIFont {
        return UIFont.systemFont(ofSize: 17.0, weight: .semibold)
    }

    static func field() -> UIFont {
        return UIFont.systemFont(ofSize: 20.0)
    }
}
