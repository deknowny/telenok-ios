import Foundation

/// Telenok: tails on message bubbles (owner 01.12, hub 15268: off by default, Settings → Appearance → «Хвостики у
/// сообщений» brings them back). Stored in `Gugomodit` under its own key, so every build that
/// never wrote it — the owner's phone included — reads off: a new field, not an inverted old one.
public enum TelenokMessageTails {
    /// The key in `Gugomodit`' stored entry.
    public static let storageKey = "mtails"

    /// What a fresh install and every older stored entry read.
    public static let defaultValue = false

    /// The value for what the entry holds under `storageKey` (nil: the key is absent).
    public static func decode(_ stored: Int32?) -> Bool {
        guard let stored else {
            return TelenokMessageTails.defaultValue
        }
        return stored != 0
    }

    /// What to store under `storageKey`; nil writes nothing, so with the default the stored bytes stay as before.
    public static func encode(_ value: Bool) -> Int32? {
        return value == TelenokMessageTails.defaultValue ? nil : (value ? 1 : 0)
    }
}
