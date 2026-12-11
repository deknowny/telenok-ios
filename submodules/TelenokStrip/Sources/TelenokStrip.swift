import Foundation

/// What OD-340 took out of this build, where the app still meets it in data: a widget message
/// (`messageMediaWidget`) in a build without the widget runtime (`//build-system:telenokMessageWidgets`), and an
/// invoice in a real currency (Telenok has no card payment form: only invoices in Stars are paid, from the balance).
public enum TelenokStrip {
    private static func isCyrillic(_ languageCode: String) -> Bool {
        let code = languageCode.lowercased()
        return code.hasPrefix("ru") || code.hasPrefix("uk") || code.hasPrefix("be")
    }

    /// The neutral line a widget message shows in place of the widget.
    public static func messageWidgetPlaceholder(languageCode: String) -> String {
        if self.isCyrillic(languageCode) {
            return "Виджет не поддерживается"
        }
        return "Widget not supported"
    }

    /// The alert an invoice in a real currency shows in place of the payment form.
    public static func cardPaymentUnavailable(languageCode: String) -> String {
        if self.isCyrillic(languageCode) {
            return "Оплата картой недоступна"
        }
        return "Card payments are not available"
    }

    /// What every former way into buying Telegram Premium says: Telenok sells no Premium (OD-340). Premium a user
    /// already has keeps working.
    public static func premiumUnavailable(languageCode: String) -> String {
        if self.isCyrillic(languageCode) {
            return tlkLit("tc4nox7bdqrxntdeqqdjnqtxnu3diyuy74wp65unxecqqmiyr5k5d4x63jrrnezk7psrzxhpbi")
        }
        return "Premium is not available in Telenok"
    }

    /// What every former way into buying a gift (sending one, a gift store, an auction, Premium or Stars for someone
    /// else) says. Received gifts stay visible in profiles.
    public static func giftsUnavailable(languageCode: String) -> String {
        if self.isCyrillic(languageCode) {
            return "Покупка подарков недоступна"
        }
        return "Buying gifts is not available"
    }

    /// What a payment in Stars says when the balance is short: Telenok sells no Stars (OD-340), so there is
    /// nothing to buy, only the balance the user already has.
    public static func notEnoughStars(languageCode: String) -> String {
        if self.isCyrillic(languageCode) {
            return "Недостаточно звёзд"
        }
        return "Not enough Stars"
    }

    /// What sign-up says when the server wants it paid (Premium bought in the App Store, OD-340): Telenok sells
    /// nothing, so that number cannot be signed up here. Signing in to an existing account is unchanged.
    public static func paidSignUpUnavailable(languageCode: String) -> String {
        if self.isCyrillic(languageCode) {
            return "Регистрация этого номера недоступна в Телёнке"
        }
        return "Signing up with this number is not available in Telenok"
    }

    /// What sign-in says when the server wants a reCAPTCHA for this way (`RECAPTCHA_CHECK_`, which the network
    /// fails as `RECAPTCHA_UNAVAILABLE`): Telenok has no reCAPTCHA (owner hub 15533), the user picks another way.
    public static func signInMethodUnavailable(languageCode: String) -> String {
        if self.isCyrillic(languageCode) {
            return "Этот способ входа недоступен, используйте другой"
        }
        return "This sign-in method is not available, please use another one"
    }

    /// Whether a sign-in error is the server's reCAPTCHA demand that Telenok does not answer.
    public static func isSignInMethodUnavailable(errorText: String) -> Bool {
        return errorText.hasPrefix("RECAPTCHA_")
    }

    /// Whether an invoice in this currency is paid in the app: only Stars, from the balance the user already has.
    public static func isPayableInApp(currency: String) -> Bool {
        return currency == "XTR"
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
