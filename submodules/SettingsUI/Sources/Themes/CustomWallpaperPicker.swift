import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkPrefs
import Ramakolag
import TlkAccountHub
import Zipatela
import ImageBlur
import Fatobe
import Gireda

private final class Bekego {
    weak var controller: ViewController?
}

func presentCustomWallpaperPicker(context: AccountContext, present: @escaping (ViewController) -> Void, push: @escaping (ViewController) -> Void) {
    let pickerReference = Bekego()
    let controller = makeCustomWallpaperMediaPicker(context: context, mode: .default, requiredLevel: nil, push: push, apply: { wallpaper, options, editedImage, cropRect, brightness in
        uploadCustomWallpaper(context: context, wallpaper: wallpaper, mode: options, editedImage: editedImage, cropRect: cropRect, brightness: brightness, completion: {
            guard let navigationController = pickerReference.controller?.navigationController as? NavigationController else {
                return
            }
            let controllers = navigationController.viewControllers.filter({ controller in
                if controller is Kagofa || controller is Dodilana {
                    return false
                }
                return true
            })
            navigationController.setViewControllers(controllers, animated: true)
        })
    })
    pickerReference.controller = controller
    push(controller)
}
