import Foundation
import UIKit

/// The object `ChatInputTextViewBase.targetForAction` answers with: a nil `target` disables the action.
final class ChatInputTextViewActionTarget {
    let target: Any?

    init(target: Any?) {
        self.target = target
    }
}

/// The chat composer's UITextView: edit-menu gating, rich cut, hardware Return, backspace on empty
/// and the iOS 15–16 autocorrection prompt tap. The owner decides through the closures.
public class ChatInputTextViewBase: UITextView {
    var shouldCopy: (() -> Bool)?
    var shouldPaste: (() -> Bool)?
    var shouldRespondToAction: ((Selector?) -> Bool)?
    var targetForAction: ((Selector?) -> ChatInputTextViewActionTarget?)?
    var shouldReturn: ((UIKeyModifierFlags) -> Bool)?
    var backspaceWhileEmpty: (() -> Void)?
    /// Asked first by `deleteBackward`; returning false means the owner handled the key itself.
    public var shouldDeleteBackward: (() -> Bool)?
    var dropAutocorrectioniOS16: (() -> Void)?

    private var autocorrectPromptTapRecognizer: UITapGestureRecognizer?
    private let autocorrectPromptTapDelegate = SimultaneousGestureDelegate()

    private static let autocorrectPromptClass: AnyClass? = NSClassFromString("UI" + tlkLit("h5gemly4l4rxmjcfjibivyphmtz7p7ueqdrhi"))
    private static let promptForReplaceSelector = NSSelectorFromString(tlkLit("qldr3krhwg262pylrdk4nvrvcibee"))

    init(frame: CGRect, textContainer: NSTextContainer?, disableTiling: Bool) {
        super.init(frame: frame, textContainer: textContainer)

        if disableTiling {
            let selector = NSSelectorFromString(tlkLit("qljqnnrluow44baqw3k5f3b5cqiaw"))
            if self.responds(to: selector) {
                _ = self.perform(selector)
            }
        }

        if #available(iOS 17.0, *) {
        } else {
            let recognizer = UITapGestureRecognizer(target: self, action: #selector(self.tlkAutocorrectPromptTap(_:)))
            recognizer.cancelsTouchesInView = false
            recognizer.delaysTouchesBegan = false
            recognizer.delaysTouchesEnded = false
            recognizer.delegate = self.autocorrectPromptTapDelegate
            self.autocorrectPromptTapRecognizer = recognizer
            self.addGestureRecognizer(recognizer)
        }
    }

    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func touchesShouldCancel(in view: UIView) -> Bool {
        return false
    }

    /// The text view is the delegate of its own scroll and text-interaction recognizers; like the stock
    /// view (telenok-main 591d0d8f40, ChatInputTextViewImpl.m), they all recognize simultaneously.
    @objc(gestureRecognizer:shouldRecognizeSimultaneouslyWithGestureRecognizer:)
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }

    @objc private func tlkAutocorrectPromptTap(_ recognizer: UITapGestureRecognizer) {
        guard recognizer.state == .ended else {
            return
        }
        guard let promptClass = ChatInputTextViewBase.autocorrectPromptClass else {
            return
        }
        if let result = self.hitTest(recognizer.location(in: self), with: nil), ObjectIdentifier(type(of: result)) == ObjectIdentifier(promptClass) {
            self.dropAutocorrectioniOS16?()
        }
    }

    override public func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        if let targetForAction = self.targetForAction, let result = targetForAction(action) {
            return result.target != nil
        }

        if let shouldRespondToAction = self.shouldRespondToAction, !shouldRespondToAction(action) {
            return false
        }

        if action == #selector(UIResponderStandardEditActions.paste(_:)) {
            if UIMenuController.shared.menuItems?.first?.action == #selector(UIResponderStandardEditActions.toggleBoldface(_:)) {
                return false
            }
            return true
        }

        if action == ChatInputTextViewBase.promptForReplaceSelector {
            return false
        }

        if action == #selector(UIResponderStandardEditActions.toggleUnderline(_:)) {
            return false
        }

        return super.canPerformAction(action, withSender: sender)
    }

    override public func target(forAction action: Selector, withSender sender: Any?) -> Any? {
        if let targetForAction = self.targetForAction, let result = targetForAction(action) {
            return result.target
        }
        return super.target(forAction: action, withSender: sender)
    }

    override public func copy(_ sender: Any?) {
        if self.shouldCopy?() ?? true {
            super.copy(sender)
        }
    }

    /// Cut is Copy + delete. When the owner writes the pasteboard itself (the chat panels store the
    /// rich `private.telegramtext` + RTF representation and return false), UIKit's own cut would
    /// overwrite that with plain text. So: let the owner write, keep what it wrote, run UIKit's cut
    /// for the deletion (its smart delete and its single "Undo Cut" step), then put the owner's
    /// items back. The items read here are the ones this process just wrote, so no paste prompt.
    override public func cut(_ sender: Any?) {
        guard let shouldCopy = self.shouldCopy, self.selectedRange.length != 0 else {
            super.cut(sender)
            return
        }
        if shouldCopy() {
            super.cut(sender)
            return
        }
        let pasteboard = UIPasteboard.general
        let items = pasteboard.items
        super.cut(sender)
        pasteboard.items = items
    }

    override public func paste(_ sender: Any?) {
        if self.shouldPaste?() ?? true {
            super.paste(sender)
        }
    }

    override public var keyCommands: [UIKeyCommand]? {
        return [
            UIKeyCommand(input: "\r", modifierFlags: [], action: #selector(self.tlkHardwareReturn(_:))),
            UIKeyCommand(input: "\r", modifierFlags: .command, action: #selector(self.tlkHardwareReturn(_:)))
        ]
    }

    @objc private func tlkHardwareReturn(_ sender: Any?) {
        let modifierFlags = (sender as? UIKeyCommand)?.modifierFlags ?? []
        _ = self.shouldReturn?(modifierFlags)
    }

    override public func deleteBackward() {
        if let shouldDeleteBackward = self.shouldDeleteBackward, !shouldDeleteBackward() {
            return
        }
        let notify = self.text.isEmpty
        super.deleteBackward()
        if notify {
            self.backspaceWhileEmpty?()
        }
    }
}

/// The autocorrection prompt tap must not block the text view's own recognizers.
private final class SimultaneousGestureDelegate: NSObject, UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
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
