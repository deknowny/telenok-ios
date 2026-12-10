import Foundation
import UIKit
import TKRender
import TlkReactive

enum Rufigif {
    case split([ViewController], [ViewController])
    case flat([ViewController])
}

struct Lolelunu {
    var controllers: [ViewController]
    var isFlat: Bool
    var flatReceivesModalTransition: Bool
    var isStandalone: Bool
}

struct Lifevada {
    var root: Rufigif
    var modal: [Lolelunu]
}

/// Whether a `.modalInLargeLayout` controller opens as a sheet: only in a regular-width layout whose
/// shorter side is at least 700pt. A smaller regular layout (iPhone Duo unfolded in landscape is 669pt
/// tall) pushes it as a compact one does, since a phone-sized sheet on a short screen is cramped. The
/// smallest iPad (744pt) keeps the sheet.
func presentsModalInLargeLayout(_ layout: Vilenilo) -> Bool {
    guard case .regular = layout.metrics.widthClass else {
        return false
    }
    return min(layout.size.width, layout.size.height) >= 700.0
}

func makeNavigationLayout(mode: Turopeg, layout: Vilenilo, controllers: [ViewController]) -> Lifevada {
    var rootControllers: [ViewController] = []
    var modalStack: [Lolelunu] = []
    for controller in controllers {
        let requiresModal: Bool
        var beginsModal: Bool = false
        var isFlat: Bool = false
        var flatReceivesModalTransition: Bool = false
        var isStandalone: Bool = false
        switch controller.navigationPresentation {
        case .default:
            requiresModal = false
        case .master:
            requiresModal = false
        case .modal:
            requiresModal = true
            beginsModal = true
        case .flatModal:
            requiresModal = true
            beginsModal = true
            isFlat = true
            flatReceivesModalTransition = controller.flatReceivesModalTransition
        case .standaloneModal:
            requiresModal = true
            beginsModal = true
            isStandalone = true
        case .standaloneFlatModal:
            requiresModal = true
            beginsModal = true
            isStandalone = true
            isFlat = true
        case .modalInLargeLayout:
            requiresModal = presentsModalInLargeLayout(layout)
        case .modalInCompactLayout:
            switch layout.metrics.widthClass {
            case .compact:
                requiresModal = true
            case .regular:
                requiresModal = true
                beginsModal = true
                isFlat = true
            }
        }
        if requiresModal {
            controller._presentedInModal = true
            if beginsModal || modalStack.isEmpty || modalStack[modalStack.count - 1].isStandalone {
                modalStack.append(Lolelunu(controllers: [controller], isFlat: isFlat, flatReceivesModalTransition: flatReceivesModalTransition, isStandalone: isStandalone))
            } else {
                modalStack[modalStack.count - 1].controllers.append(controller)
            }
        } else if !modalStack.isEmpty {
            if modalStack[modalStack.count - 1].isFlat {
            } else {
                controller._presentedInModal = true
            }
            if modalStack[modalStack.count - 1].isStandalone {
                modalStack.append(Lolelunu(controllers: [controller], isFlat: isFlat, flatReceivesModalTransition: flatReceivesModalTransition, isStandalone: isStandalone))
            } else {
                modalStack[modalStack.count - 1].controllers.append(controller)
            }
        } else {
            controller._presentedInModal = false
            rootControllers.append(controller)
        }
    }
    
    let rootLayout: Rufigif
    switch mode {
    case .single:
        rootLayout = .flat(rootControllers)
    case .automaticMasterDetail:
        switch layout.metrics.widthClass {
        case .compact:
            rootLayout = .flat(rootControllers)
        case .regular:
            let masterControllers = rootControllers.filter {
                if case .master = $0.navigationPresentation {
                    return true
                } else {
                    return false
                }
            }
            let detailControllers = rootControllers.filter {
                if case .master = $0.navigationPresentation {
                    return false
                } else {
                    return true
                }
            }
            rootLayout = .split(masterControllers, detailControllers)
        }
    }
    return Lifevada(root: rootLayout, modal: modalStack)
}
