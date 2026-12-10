import Foundation

/// The App Store review account (garvis OD-363): the reviewer's number signs in on our own MTProto server
/// (mthell-server, namespace `telenok-review` on app; telenok `deploy/telenok-review`) instead of Telegram. After
/// that the app runs the same code as with Telegram: the same screens, loading, sending, account switching.
///
/// The server is chosen per account record before its network starts: the sign-in marks a new record
/// (`mark`), and every network of that record seeds all datacenters with the review server and makes keys with its
/// RSA key. The mark is copied into the account's own network store on the first start, so the app's extensions
/// (they open the same store) follow it too. Every other account is untouched.
public enum TelenokReviewServer {
    // The App Store review server's address is not published: the public source carries a documentation-range
    // placeholder (RFC 5737), the App Store build has the real address. Only the review number goes there.
    public static let host = "192.0.2.1"
    public static let port: UInt16 = 20444

    /// mthell-server/src/dev_public.txt: not a secret, it only opens keys with mthell-server.
    public static let publicKeys: [String] = [
        "-----BEGIN RSA PUBLIC KEY-----\n" +
        "MIIBCgKCAQEAq9gfrFCAVEuDlgx+1QA//5QA6nUg3ezYsTrczs1KzF97tI3m9KY+\n" +
        "vSp0lGxVY4FCCrvTwpiG6xHYlRZKNL6BmkUHXY615R9NLrh+66ZbQSFxIn7l7oDr\n" +
        "vOADkYPe7ciII5pmBgk3f5VjQ/nXjMWNgB5pXsXZbazDN5SsswqZvHzlG7+RxtU7\n" +
        "qUIun/c03dh3yONYlyRy7kKSU2B69vSQTOAQ7QuLhzdAuq9ULhaxnhtcz0zKWw+H\n" +
        "Zuft7PJZHjMMoc8vx9fHmLfm2snIIW4bOWilUrBLC5Y7yHOQa+XqoPoTtQOJ+jFi\n" +
        "hxj9yM9xiWWXJx0YlDC/T3/ZdWQ5012u1QIDAQAB\n" +
        "-----END RSA PUBLIC KEY-----"
    ]

    static let storeKey = "tlknet:review-server"
    static let markPrefix = "telenok.review-server.account."
    static let numberPrefix = "telenok.review-server.number."

    /// Every datacenter (1–5) is the review server: it answers for all of them, and help.getConfig gives the same.
    public static func seedAddressSets() -> [Int: TlkDatacenterAddressSet] {
        var result: [Int: TlkDatacenterAddressSet] = [:]
        for id in 1 ... 5 {
            result[id] = TlkDatacenterAddressSet(addressList: [TlkDatacenterAddress(ip: host, port: port)])
        }
        return result
    }

    /// Marks a new sign-in record for the review server (before its network starts).
    public static func mark(accountId: Int64) {
        UserDefaults.standard.set(true, forKey: markPrefix + String(accountId))
    }

    /// The number a new sign-in record submits by itself once its sign-in opens.
    public static func setPendingNumber(accountId: Int64, number: String) {
        UserDefaults.standard.set(number, forKey: numberPrefix + String(accountId))
    }

    public static func hasPendingNumber(accountId: Int64) -> Bool {
        return UserDefaults.standard.string(forKey: numberPrefix + String(accountId)) != nil
    }

    /// The number the sign-in of this record submits by itself (once).
    public static func takePendingNumber(accountId: Int64) -> String? {
        let key = numberPrefix + String(accountId)
        let value = UserDefaults.standard.string(forKey: key)
        if value != nil {
            UserDefaults.standard.removeObject(forKey: key)
        }
        return value
    }

    /// Whether the record's network goes to the review server; `store` is that network's store.
    public static func isOn(accountId: Int64, store: TlkNetStore?) -> Bool {
        if let store, store.data(forKey: storeKey) != nil {
            return true
        }
        if UserDefaults.standard.bool(forKey: markPrefix + String(accountId)) {
            store?.setData(Data([1]), forKey: storeKey)
            return true
        }
        return false
    }
}
