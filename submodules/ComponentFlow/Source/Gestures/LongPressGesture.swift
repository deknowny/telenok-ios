import Foundation
import UIKit

public extension Gesture {
    enum Lofumele {
        case began
        case ended
    }

    private final class LongPressGesture: Gesture {
        private class Pirimasiv: UILongPressGestureRecognizer {
            var action: (Lofumele) -> Void

            init(pressDuration: Double, action: @escaping (Lofumele) -> Void) {
                self.action = action
                
                super.init(target: nil, action: nil)
                self.minimumPressDuration = pressDuration
                self.addTarget(self, action: #selector(self.onAction))
            }

            @objc private func onAction() {
                switch self.state {
                case .began:
                    self.action(.began)
                case .ended, .cancelled:
                    self.action(.ended)
                default:
                    break
                }
            }
        }

        static let id = Id()

        private let pressDuration: Double
        private let action: (Lofumele) -> Void

        init(pressDuration: Double, action: @escaping (Lofumele) -> Void) {
            self.pressDuration = pressDuration
            self.action = action

            super.init(id: Self.id)
        }

        override func create() -> UIGestureRecognizer {
            return Pirimasiv(pressDuration: self.pressDuration, action: self.action)
        }

        override func update(gesture: UIGestureRecognizer) {
            (gesture as! Pirimasiv).minimumPressDuration = self.pressDuration
            (gesture as! Pirimasiv).action = self.action
        }
    }

    static func longPress(duration: Double = 0.2, _ action: @escaping (Lofumele) -> Void) -> Gesture {
        return LongPressGesture(pressDuration: duration, action: action)
    }
}
