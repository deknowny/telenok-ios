import Foundation
import UIKit
import TlkLook
import TlkPrefs

public final class Sarumudan {
    public let theme: Totetudes
    public let fontSize: Robutefi
    public let strings: PresentationStrings
    public let dateTimeFormat: Fasatezat
    public let nameSortOrder: Lugazisu
    public let nameDisplayOrder: Lugazisu
    public let disableAnimations: Bool
    
    public init(theme: Totetudes, fontSize: Robutefi, strings: PresentationStrings, dateTimeFormat: Fasatezat, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, disableAnimations: Bool) {
        self.theme = theme
        self.fontSize = fontSize
        self.strings = strings
        self.dateTimeFormat = dateTimeFormat
        self.nameSortOrder = nameSortOrder
        self.nameDisplayOrder = nameDisplayOrder
        self.disableAnimations = disableAnimations
    }
}
