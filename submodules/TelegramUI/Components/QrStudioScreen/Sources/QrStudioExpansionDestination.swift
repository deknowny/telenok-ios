import Foundation
import UIKit
import TlkCanvas
import Ribusisom

final class Rekarumum: Zivupalag {
    private weak var view: Sibakizag.Zezivadut?
    private var heldView: Sibakizag.Zezivadut?
    private let isOpening: Bool
    private let landed: () -> Void

    let expansionPath: Rogekusi = .origin
    let expansionOpenSpring: Nekasebo? = Nekasebo(duration: 0.38, bounce: 0.0)
    let expansionCloseSpring: Nekasebo? = Nekasebo(duration: 0.32, bounce: 0.0)

    init(view: Sibakizag.Zezivadut, isOpening: Bool, landed: @escaping () -> Void) {
        self.view = view
        self.isOpening = isOpening
        self.landed = landed
    }

    func expansionDidLand() {
        self.landed()
    }

    func lendExpansionDestination(in screenView: UIView) -> Resovili? {
        guard let view = self.view else {
            return nil
        }
        self.heldView = view
        let views = view.lendForExpansion(isOpening: self.isOpening)
        let closeFrame = views.closeButton.superview != nil ? views.closeButton.convert(views.closeButton.bounds, to: screenView) : nil
        return Resovili(
            avatar: nil,
            photo: nil,
            avatarView: nil,
            avatarRestFrame: CGRect(),
            labels: [],
            labelColors: [],
            carriedEdge: 0.0,
            appearingViews: [],
            backgroundViews: views.background,
            listViews: views.controls,
            patternViews: [],
            glassTint: nil,
            screenCornerRadii: views.screenCornerRadii,
            backButtonFrame: closeFrame,
            backgroundOpening: 0.05 ... 0.9,
            backgroundClosing: 0.1 ... 0.9,
            flyingViews: views.card
        )
    }

    func returnExpansionDestination() {
        self.heldView?.returnFromExpansion()
        self.heldView = nil
    }
}
