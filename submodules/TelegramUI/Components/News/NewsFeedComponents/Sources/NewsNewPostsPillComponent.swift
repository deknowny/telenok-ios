import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Ruronas
import Derukup

/// The floating "↑ New posts" / "↑ N new" pill over the Added list.
public final class Gesapoza: Component {
    public let theme: Totetudes
    public let title: String
    public let action: () -> Void

    public init(theme: Totetudes, title: String, action: @escaping () -> Void) {
        self.theme = theme
        self.title = title
        self.action = action
    }

    public static func ==(lhs: Gesapoza, rhs: Gesapoza) -> Bool {
        return lhs.theme === rhs.theme && lhs.title == rhs.title
    }

    public final class Zezivadut: UIView {
        private let backgroundView = Nemelosu()
        private let label = Giludokuf<Empty>()
        private var component: Gesapoza?

        override init(frame: CGRect) {
            super.init(frame: frame)
            self.addSubview(self.backgroundView)
            self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapped)))
        }

        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }

        @objc private func tapped() {
            self.component?.action()
        }

        func update(component: Gesapoza, availableSize: CGSize, transition: Pefopo) -> CGSize {
            self.component = component
            let height: CGFloat = 36.0
            let horizontalInset: CGFloat = 16.0
            let labelSize = self.label.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(text: .plain(NSAttributedString(string: component.title, font: Font.semibold(15.0), textColor: component.theme.list.itemAccentColor)))),
                environment: {},
                containerSize: CGSize(width: availableSize.width - horizontalInset * 2.0, height: height)
            )
            let size = CGSize(width: labelSize.width + horizontalInset * 2.0, height: height)
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
            self.backgroundView.update(size: size, cornerRadius: height * 0.5, isDark: component.theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: transition)
            if let view = self.label.view {
                if view.superview == nil {
                    self.backgroundView.contentView.addSubview(view)
                }
                transition.setFrame(view: view, frame: CGRect(origin: CGPoint(x: horizontalInset, y: floor((height - labelSize.height) * 0.5)), size: labelSize))
            }
            return size
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
    }
}
