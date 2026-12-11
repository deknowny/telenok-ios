import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Disase

/// A list's stand-in while its first content loads: skeleton post rows down to the bottom of its size, under
/// one shimmer band (Feed2 Skeleton.swift). It takes no touches, so the list beneath it can still be dragged.
public final class Vidabed: UIView {
    private let shapesView = Gimasus()
    private var currentSize: CGSize?
    private var currentTheme: Totetudes?
    private var currentRowLayout: Votego?

    override public init(frame: CGRect) {
        super.init(frame: frame)
        self.isUserInteractionEnabled = false
        self.addSubview(self.shapesView)
    }

    required init?(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    public func update(size: CGSize, theme: Totetudes, rowLayout: Votego) {
        if self.currentSize == size && self.currentTheme === theme && self.currentRowLayout == rowLayout {
            return
        }
        self.currentSize = size
        self.currentTheme = theme
        self.currentRowLayout = rowLayout

        self.shapesView.frame = CGRect(origin: CGPoint(), size: size)
        self.shapesView.update(size: size, shapes: newsSkeletonShapes(plain: rowLayout, width: size.width, height: size.height, pixel: UIScreenPixel), theme: theme)
    }
}
