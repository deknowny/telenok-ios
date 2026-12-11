import Foundation

/// Phone numbers without libPhoneNumber-iOS (C-audit 2, stage O1): the stock metadata and algorithms in Swift.
/// `PhoneNumberFormat` builds the app-facing functions on top of these.
public enum TlkPhone {
    /// The number parsed without a default region (so it must start with `+`) and formatted INTERNATIONAL,
    /// e.g. `+79123456789` → `+7 912 345-67-89`; nil where the stock parser threw.
    public static func formatInternational(_ number: String) -> String? {
        guard let parsed = try? phoneParse(number, defaultRegion: nil) else {
            return nil
        }
        return phoneFormatInternational(parsed)
    }

    /// `isViablePhoneNumber`: at least two digits, or three and more with phone punctuation, an optional `+`
    /// and an extension.
    public static func isViable(_ string: String) -> Bool {
        return phoneIsViable(string)
    }
}
