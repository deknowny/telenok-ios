import Foundation

/// Telenok: how often the notification service extension may go to the network, across pushes.
///
/// Every message push starts the extension, and every start used to open a connection and poll for up
/// to 15 s. With a dead proxy or a blocked network (the usual case in Russia without the app's own
/// route) that is a connection storm: one per push, hundreds a day, each retrying until its cap
/// (bugs.telegram.org/c/64534, /c/61583). The push itself carries the encrypted text, which the
/// extension decrypts without the network, so skipping the network costs only the extras (sender
/// avatar, media preview, the read state).
///
/// After a poll that never got a connection, the next attempt waits 1 min, then 2, 4, ... up to 1 h;
/// one poll that completes resets it.
struct NotificationConnectionBackoff: Codable, Equatable {
    static let baseDelay: Double = 60.0
    static let maxDelay: Double = 60.0 * 60.0

    static let initial = NotificationConnectionBackoff(consecutiveFailures: 0, lastFailureTimestamp: 0.0)

    var consecutiveFailures: Int
    var lastFailureTimestamp: Double

    var delay: Double {
        if self.consecutiveFailures <= 0 {
            return 0.0
        }
        let exponent = min(self.consecutiveFailures - 1, 16)
        return min(NotificationConnectionBackoff.baseDelay * pow(2.0, Double(exponent)), NotificationConnectionBackoff.maxDelay)
    }

    func allowsConnection(now: Double) -> Bool {
        if self.consecutiveFailures <= 0 {
            return true
        }
        if now < self.lastFailureTimestamp {
            // The clock went back: the stored failure says nothing about now.
            return true
        }
        return now >= self.lastFailureTimestamp + self.delay
    }

    func recordingFailure(now: Double) -> NotificationConnectionBackoff {
        return NotificationConnectionBackoff(consecutiveFailures: self.consecutiveFailures + 1, lastFailureTimestamp: now)
    }

    func recordingSuccess() -> NotificationConnectionBackoff {
        return .initial
    }
}

/// The backoff kept in the App Group beside the account data, so every extension start sees the
/// previous ones. A missing or damaged file means no backoff.
final class NotificationConnectionBackoffStore {
    let path: String

    init(rootPath: String) {
        self.path = rootPath + "/telenok-notification-connection.json"
    }

    func load() -> NotificationConnectionBackoff {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: self.path)), let value = try? JSONDecoder().decode(NotificationConnectionBackoff.self, from: data) else {
            return .initial
        }
        return value
    }

    func update(_ f: (NotificationConnectionBackoff) -> NotificationConnectionBackoff) {
        let previous = self.load()
        let updated = f(previous)
        if updated == previous {
            return
        }
        if let data = try? JSONEncoder().encode(updated) {
            let _ = try? data.write(to: URL(fileURLWithPath: self.path), options: .atomic)
        }
    }
}
