import Foundation
import UIKit
import TlkCanvas
import Photos
import TlkPrefs
import TlkAccountHub
import Divotuk
import Gireda

public func makeCustomWallpaperMediaPicker(context: AccountContext, mode: Kagofa.Sizirilur, requiredLevel: Int?, push: @escaping (ViewController) -> Void, apply: @escaping (Sivetoval, Luzamazak, UIImage?, CGRect?, CGFloat?) -> Void) -> ViewController {
    let controller = Gililunuk(context: context, peer: nil, threadTitle: nil, chatLocation: nil, bannedSendPhotos: nil, bannedSendVideos: nil, subject: .assets(nil, .wallpaper))
    controller.customSelection = { _, asset in
        guard let asset = asset as? PHAsset else {
            return
        }
        let controller = Kagofa(context: context, source: .asset(asset), mode: mode)
        controller.requiredLevel = requiredLevel
        controller.apply = { wallpaper, options, editedImage, cropRect, brightness, _ in
            apply(wallpaper, options, editedImage, cropRect, brightness)
        }
        push(controller)
    }
    return controller
}
