import Foundation
import UIKit
import UIKit.UIGestureRecognizerSubclass

/// The main window's recognizers let go of the touches they hold as the window's scene deactivates (#127).
///
/// After going to the Home Screen and back, a chat could not be scrolled until it was left (iOS 27.2 device). A swipe
/// Home begins as a touch in the app: the strip under a chat's composer is the chat's list. If the system takes that
/// touch and the app never hears it end, every recognizer it reached keeps holding it, and UIKit resets a touch's
/// recognizers only once all of them are done. One left `.possible` on a finger that never moves (the list's two-finger
/// selection pan, the back swipe) keeps the others from being reset, the list's pan among them, and a recognizer that
/// failed or ended takes no new touch until it is reset: no finger scrolls the chat until its views leave the window.
/// Reproduced on the simulator by withholding a touch's end from the window; that a device withholds it is suspected,
/// not observed (the simulator resets the recognizers itself as the app resigns).
///
/// So as the scene deactivates, every recognizer in the window still holding a touch is toggled off and back on (one
/// recognizing is cancelled, one still deciding fails), all of them off before any is back on, and the touches'
/// recognizers can be reset. Again as the scene activates, unless a finger came down on the way back, whose gesture is
/// kept. A recognizer the app turned off stays off; the window's own (the system's gates) are left alone. The touch
/// itself cannot be asked: once UIKit has processed its end, it no longer lists the recognizers still holding it.
///
/// It acts on any gesture in progress in the window, not only a chat's. The window runs it after every other observer
/// of the scene change, so a recognizer's owner that lets go of its own touch then (the chat list's pan, at rest:
/// `PhysicsScrollEngine.sceneActivationChanged`) does so first, its own way.
public final class Gosiralep {
    /// Debug Settings ▸ "Chat: CoreList scroll trace" (the chat's backend sets it): a line at every scene change, with
    /// the recognizers let go of, so that a device trace shows whether a touch was ever stuck.
    public static var trace: ((String) -> Void)?

    private let holders: () -> [UIGestureRecognizer]
    /// Whether a finger came down since the scene last deactivated; nil while it is active (no event is looked at).
    private var touchBeganSinceDeactivation: Bool?

    /// `holders`: the recognizers holding touches, `Gosiralep.holders(in:)` of the window.
    init(holders: @escaping () -> [UIGestureRecognizer]) {
        self.holders = holders
    }

    /// Every event the window sends.
    func update(with event: UIEvent) {
        guard self.touchBeganSinceDeactivation == false, event.type == .touches, let touches = event.allTouches else {
            return
        }
        if touches.contains(where: { $0.phase == .began }) {
            self.touchBegan()
        }
    }

    func touchBegan() {
        if self.touchBeganSinceDeactivation != nil {
            self.touchBeganSinceDeactivation = true
        }
    }

    func sceneWillDeactivate() {
        self.touchBeganSinceDeactivation = false
        self.release(reason: "deactivate")
    }

    func sceneDidActivate() {
        guard let touchBeganSinceDeactivation = self.touchBeganSinceDeactivation else {
            return
        }
        self.touchBeganSinceDeactivation = nil
        if touchBeganSinceDeactivation {
            Gosiralep.trace?(tlkLit("hl2midcectxgbm5zkxwxnw677a52lj5n3e7lpxh4pojvf6zljnmxgyytr5sferxbnjmuea7raodwvypbdcrym"))
            return
        }
        self.release(reason: "activate")
    }

    /// The enabled recognizers under `view` holding touches, but those on a window.
    static func holders(in view: UIView) -> [UIGestureRecognizer] {
        var result: [UIGestureRecognizer] = []
        var stack: [UIView] = [view]
        while let view = stack.popLast() {
            if !(view is UIWindow), let recognizers = view.gestureRecognizers {
                for recognizer in recognizers where recognizer.isEnabled && recognizer.numberOfTouches != 0 {
                    result.append(recognizer)
                }
            }
            stack.append(contentsOf: view.subviews)
        }
        return result
    }

    private func release(reason: String) {
        let recognizers = self.holders()
        if let trace = Gosiralep.trace {
            var line = "TOUCH-RELEASE \(reason) recognizers=\(recognizers.count)"
            if !recognizers.isEmpty {
                line += " " + recognizers.map { "\(type(of: $0)):\(Gosiralep.traceName($0.state))/\($0.numberOfTouches)" }.joined(separator: ",")
            }
            trace(line)
        }
        for recognizer in recognizers {
            recognizer.isEnabled = false
        }
        for recognizer in recognizers {
            recognizer.isEnabled = true
        }
    }

    private static func traceName(_ state: UIGestureRecognizer.State) -> String {
        switch state {
        case .possible:
            return "possible"
        case .began:
            return "began"
        case .changed:
            return "changed"
        case .ended:
            return "ended"
        case .cancelled:
            return "cancelled"
        case .failed:
            return "failed"
        @unknown default:
            return "unknown"
        }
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
