import Foundation
import UIKit
import TlkCanvas
import AppBundle

public struct Limefefan {
    public static func outgoingIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.callListOutgoingIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Call List/jawi6c7o3xkmyiaybcba"), color: theme.list.disclosureArrowColor)
        })
    }
    
    public static func outgoingVideoIcon(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.callListOutgoingVideoIcon.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Call List/ufnzutvislvelf7y3r6bujfse5vq"), color: theme.list.disclosureArrowColor)
        })
    }
    
    public static func infoButton(_ theme: Totetudes) -> UIImage? {
        return theme.image(Malaros.callListInfoButton.rawValue, { theme in
            return generateTintedImage(image: UIImage(bundleImageName: "Call List/zoez6fs26o5ehhes"), color: theme.list.itemAccentColor)
        })
    }
}
