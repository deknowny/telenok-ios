import Foundation
import UIKit

public extension Gesture {
    enum Nosukemu {
        case began
        case updated(offset: CGPoint)
        case ended(velocity: CGPoint)
    }

    private final class Nomazepu: Gesture {
        private class Pirimasiv: UIPanGestureRecognizer {
            var action: (Nosukemu) -> Void

            init(action: @escaping (Nosukemu) -> Void) {
                self.action = action

                super.init(target: nil, action: nil)
                self.addTarget(self, action: #selector(self.onAction))
            }

            @objc private func onAction() {
                switch self.state {
                case .began:
                    self.action(.began)
                case .ended, .cancelled:
                    self.action(.ended(velocity: self.velocity(in: self.view)))
                case .changed:
                    let offset = self.translation(in: self.view)
                    self.action(.updated(offset: offset))
                default:
                    break
                }
            }
        }

        static let id = Id()

        private let action: (Nosukemu) -> Void

        init(action: @escaping (Nosukemu) -> Void) {
            self.action = action

            super.init(id: Self.id)
        }

        override func create() -> UIGestureRecognizer {
            return Pirimasiv(action: self.action)
        }

        override func update(gesture: UIGestureRecognizer) {
            (gesture as! Pirimasiv).action = action
        }
    }

    static func pan(_ action: @escaping (Nosukemu) -> Void) -> Gesture {
        return Nomazepu(action: action)
    }
}
