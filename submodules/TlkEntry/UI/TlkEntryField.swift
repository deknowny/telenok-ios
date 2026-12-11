import Foundation
import UIKit

/// The sign-in screens' text field: text and placeholder fill the whole (pixel-aligned) box, a Backspace on an empty
/// field is reported, and a new keyboard colour applies at once even while typing.
@preconcurrency @MainActor
public final class TlkEntryField: UITextField {
    /// Backspace was pressed while the field was empty.
    public var onEmptyBackspace: (() -> Void)?

    public override func editingRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.integral
    }

    public override func textRect(forBounds bounds: CGRect) -> CGRect {
        return bounds.integral
    }

    public override func placeholderRect(forBounds bounds: CGRect) -> CGRect {
        return self.editingRect(forBounds: bounds)
    }

    public override func deleteBackward() {
        if (self.text ?? "").isEmpty {
            self.onEmptyBackspace?()
        }
        super.deleteBackward()
    }

    public override var keyboardAppearance: UIKeyboardAppearance {
        get {
            return super.keyboardAppearance
        }
        set {
            guard newValue != super.keyboardAppearance else {
                return
            }
            let typing = self.isFirstResponder
            if typing {
                self.resignFirstResponder()
            }
            super.keyboardAppearance = newValue
            if typing {
                self.becomeFirstResponder()
            }
        }
    }

    func style(font: UIFont, palette: TlkEntryPalette, placeholder: String) {
        self.font = font
        self.textColor = palette.text
        self.textAlignment = .natural
        self.keyboardAppearance = palette.keyboard
        self.tintColor = palette.accent
        self.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [.font: font, .foregroundColor: palette.placeholder])
    }
}

extension UIView {
    /// The sideways shake of a wrong entry: 3 pt each way, four times in 0.3 s.
    func tlkEntryShake() {
        let animation = CAKeyframeAnimation(keyPath: "position.x")
        let values: [CGFloat] = [0.0, 3.0, -3.0, 3.0, -3.0, 0.0]
        animation.values = values.map { NSNumber(value: Double($0)) }
        var keyTimes: [NSNumber] = []
        for index in 0 ..< values.count {
            keyTimes.append(NSNumber(value: Double(index) / Double(values.count - 1)))
        }
        animation.keyTimes = keyTimes
        animation.duration = 0.3
        animation.isAdditive = true
        self.layer.add(animation, forKey: "shake")
    }
}
