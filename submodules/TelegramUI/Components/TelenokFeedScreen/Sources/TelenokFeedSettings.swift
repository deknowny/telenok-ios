import Foundation

/// The feed's reader-facing knobs. v (visuality, 0 текстовик … 1 визуал) will be measured on the phone from what the
/// reader opens and how long they look; until then it is picked in the screen's settings menu. The card header offers
/// to subscribe with a «+» on the avatar (variant A, the default since owner 19.11: «Подписаться» must not take the
/// name's room) or the word on the topic line (B); both are in the screen's «…» menu. UserDefaults `telenok.feed.v` / `telenok.feed.header`, or TELENOK_FEED_V / TELENOK_FEED_HEADER at
/// launch (screenshots).
public enum TelenokFeedHeaderStyle: String {
    /// Name on its own line; the topic under it, «Подписаться» after it in the accent, in the topic's size.
    case b = "B"
    /// A small «+» on the avatar's corner; the name and the topic as for a channel the reader is in.
    case a = "A"
}

public enum TelenokFeedSettings {
    public static let visualityKey = "telenok.feed.v"
    public static let headerKey = "telenok.feed.header"

    public static var visuality: Double {
        get {
            if let value = ProcessInfo.processInfo.environment["TELENOK_FEED_V"], let number = Double(value) {
                return min(max(number, 0.0), 1.0)
            }
            if let number = UserDefaults.standard.object(forKey: visualityKey) as? Double {
                return min(max(number, 0.0), 1.0)
            }
            return 0.2
        }
        set {
            UserDefaults.standard.set(newValue, forKey: visualityKey)
        }
    }

    public static var headerStyle: TelenokFeedHeaderStyle {
        get {
            if let value = ProcessInfo.processInfo.environment["TELENOK_FEED_HEADER"], let style = TelenokFeedHeaderStyle(rawValue: value) {
                return style
            }
            if let value = UserDefaults.standard.string(forKey: headerKey), let style = TelenokFeedHeaderStyle(rawValue: value) {
                return style
            }
            return .a
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: headerKey)
        }
    }

    /// Whether posts are the feed's own cards (the default again since owner 26.11, hub 13356: «мне нравилась лента
    /// Телёнка в iOS») or Telegram's own channel post (TelenokFeedChannelPostItem, an experiment: `telenok.feed.cards`
    /// = false or TELENOK_FEED_CARDS=0).
    public static var showsCards: Bool {
        if let value = ProcessInfo.processInfo.environment["TELENOK_FEED_CARDS"] {
            return value != "0"
        }
        if UserDefaults.standard.object(forKey: "telenok.feed.cards") == nil {
            return true
        }
        return UserDefaults.standard.bool(forKey: "telenok.feed.cards")
    }

    /// Whether the «Лента» tab shows Telenok's feed (default) or Telegram's News screen (`telenok.feed.news` = true).
    public static var showsTelegramNews: Bool {
        return UserDefaults.standard.bool(forKey: "telenok.feed.news")
    }

    /// Posts the reader asked not to see («Не показывать такое»), kept with the feed's other preferences
    /// (`telenok.feed.hidden`, "peer:namespace:id", the latest 500). The feed leaves them out; the server hears the
    /// dislike through the feed API where it is on.
    public static let hiddenKey = "telenok.feed.hidden"

    public static var hiddenPosts: Set<String> {
        return Set(UserDefaults.standard.stringArray(forKey: hiddenKey) ?? [])
    }

    public static func hidePost(_ key: String) {
        var list = UserDefaults.standard.stringArray(forKey: hiddenKey) ?? []
        list.removeAll(where: { $0 == key })
        list.append(key)
        UserDefaults.standard.set(Array(list.suffix(500)), forKey: hiddenKey)
    }
}
