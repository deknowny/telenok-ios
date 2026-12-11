import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import Disase

/// A shimmering stand-in for the post a load-more is fetching, shaped like the full-screen skeleton's first row.
public final class Zuruku: Component {
    public let theme: Totetudes
    public let rowLayout: Votego

    public init(theme: Totetudes, rowLayout: Votego) {
        self.theme = theme
        self.rowLayout = rowLayout
    }

    public static func ==(lhs: Zuruku, rhs: Zuruku) -> Bool {
        return lhs.theme === rhs.theme && lhs.rowLayout == rhs.rowLayout
    }

    public final class Zezivadut: UIView {
        private let shapesView = Gimasus()

        override init(frame: CGRect) {
            super.init(frame: frame)
            self.addSubview(self.shapesView)
        }

        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }

        func update(component: Zuruku, availableSize: CGSize) -> CGSize {
            let size = CGSize(width: availableSize.width, height: component.rowLayout.height)
            self.shapesView.frame = CGRect(origin: CGPoint(), size: size)
            self.shapesView.update(size: size, shapes: newsSkeletonRowShapes(row: component.rowLayout, index: 0, y: 0.0, width: size.width, pixel: UIScreenPixel), theme: component.theme)
            return size
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize)
    }
}
