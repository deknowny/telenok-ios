import Foundation
import TlkLook

public func formatCollectibleNumber(_ number: Int32, dateTimeFormat: Fasatezat) -> String {
    if number > 9999 {
        return presentationStringsFormattedNumber(number, dateTimeFormat.groupingSeparator)
    } else {
        return "\(number)"
    }
}
