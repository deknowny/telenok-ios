import Foundation
import UIKit
import Kigikin
import Bizekur

func mediaEditorBottomControlsHandoff(_ handoff: Bozenup) -> Doserevi {
    let slot: (Gabidonav?) -> Doserevi.Slot? = { slot in
        return slot.map { Doserevi.Slot(frame: $0.frame, hasGlass: $0.hasGlass, contentViews: $0.contentViews) }
    }
    return Doserevi(left: slot(handoff.left), middle: slot(handoff.middle), right: slot(handoff.right), didAdopt: handoff.didAdopt)
}

func mediaEditorBottomControlsHandBack(_ targets: Seseru) -> Puvalelel {
    let target: (CGRect?) -> Puvalelel.Target? = { frame in
        return frame.map { Puvalelel.Target(frame: $0, hasGlass: true) }
    }
    return Puvalelel(left: target(targets.left), middle: target(targets.middle), right: target(targets.right))
}
