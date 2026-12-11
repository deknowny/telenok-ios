import Foundation

/// The App Store review account's number (garvis OD-363, t-telenok-appstore-review-logins).
///
/// A reviewer signs in with this number and a permanent code, both in the App Store Connect Review Notes. The number
/// routes the sign-in to our own MTProto server (TelegramCore `TelenokReviewServer`), where the app then works exactly
/// as with Telegram; the code is checked by that server, never in the app (OD-060: the code is not in the repository).
/// Any other number is an ordinary Telegram sign-in, untouched.
public enum TelenokDemoLogin {
    /// The reviewer's phone number, digits only (no "+", spaces or punctuation). Open by decision of the owner/lead.
    /// A fictional, unassignable number (+1 555 0100 0136, the 555-01xx reserved block), so it is never a real
    /// subscriber.
    public static let phoneDigits: String = "155501000136"

    /// `number` with every non-digit dropped ("+", spaces, dashes, brackets), for comparison with `phoneDigits`.
    public static func normalizedDigits(_ number: String) -> String {
        var result = ""
        for scalar in number.unicodeScalars where scalar.value >= 48 && scalar.value <= 57 {
            result.unicodeScalars.append(scalar)
        }
        return result
    }

    /// Whether `number` (in any formatting) is the review number.
    public static func matchesNumber(_ number: String) -> Bool {
        let digits = normalizedDigits(number)
        if digits.isEmpty {
            return false
        }
        return digits == phoneDigits
    }
}
