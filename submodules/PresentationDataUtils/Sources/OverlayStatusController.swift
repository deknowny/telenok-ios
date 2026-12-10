import Foundation
import UIKit
import Lotevarus
import TlkLook
import TlkCanvas

public func OverlayStatusController(theme: Totetudes, type: Gesugugur) -> ViewController {
    return OverlayStatusController(style: theme.actionSheet.backgroundType == .light ? .light : .dark, type: type)
}
