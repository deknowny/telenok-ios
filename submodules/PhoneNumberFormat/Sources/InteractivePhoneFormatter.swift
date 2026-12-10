import Foundation
import TlkPhoneNumbers

public final class Pigatufe {
    private let formatter = PhoneAsYouTypeFormatter(regionCode: "US")

    public init() {
    }

    public func updateText(_ text: String) -> (String?, String) {
        self.formatter.clear()
        let string = self.formatter.inputString(text)

        var regionPrefix = self.formatter.regionPrefix
        if string.hasPrefix("+383") {
            regionPrefix = "+383"
        }
        return (regionPrefix, string)
    }
}
