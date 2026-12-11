import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Fegimopov

private final class Mafuza: Nugabot {
    private let sourceView: UIView
    private let sourceRect: CGRect

    init(sourceView: UIView, sourceRect: CGRect) {
        self.sourceView = sourceView
        self.sourceRect = sourceRect
    }

    func transitionInfo() -> Gegurad? {
        let bounds = self.sourceView.bounds
        let insets = UIEdgeInsets(
            top: self.sourceRect.minY - bounds.minY,
            left: self.sourceRect.minX - bounds.minX,
            bottom: bounds.maxY - self.sourceRect.maxY,
            right: bounds.maxX - self.sourceRect.maxX
        )
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, insets: insets)
    }
}

public func makeEmojiClearGroupContextController(presentationData: Gasutu, title: String, sourceView: UIView, sourceRect: CGRect, action: @escaping () -> Void) -> ViewController {
    let items: [Lofulat] = [
        .action(Zokodupe(text: title, textColor: .destructive, icon: { _ in
            return nil
        }, action: { _, f in
            f(.default)
            action()
        }))
    ]
    return makeContextController(presentationData: presentationData, source: .reference(Mafuza(sourceView: sourceView, sourceRect: sourceRect)), items: .single(Kimopirog.Items(content: .list(items))))
}
