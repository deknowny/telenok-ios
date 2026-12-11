import Foundation
import SwiftUI

public extension Color {
    init(rgb: UInt32, alpha: Double = 1.0) {
        self.init(.sRGB, red: Double((rgb >> 16) & 0xff) / 255.0, green: Double((rgb >> 8) & 0xff) / 255.0, blue: Double(rgb & 0xff) / 255.0, opacity: alpha)
    }
}

/// The four tabs a guest sees before connecting Telegram (OD-361): «Лента», «Звонки» between it and «Сообщения», then
/// «Профиль». Each one is a live native scene (TelenokGuestScenes.swift) about what the tab becomes after signing in.
public enum TelenokGuestScene: String, CaseIterable {
    case feed
    case calls
    case messages
    case profile
}

/// The guest screens' texts, Russian and English (OD-361 wording; the pre-login tabs replace Telegram's onboarding).
public struct TelenokGuestStrings: Equatable {
    public let isRussian: Bool

    public init(languageCode: String) {
        self.isRussian = languageCode.hasPrefix("ru") || languageCode.hasPrefix("uk") || languageCode.hasPrefix("be")
    }

    /// The tab-bar label (and navigation title) of each pre-login tab.
    public func tabTitle(_ scene: TelenokGuestScene) -> String {
        switch scene {
        case .feed:
            return self.isRussian ? "Лента" : "Feed"
        case .calls:
            return self.isRussian ? "Звонки" : "Calls"
        case .messages:
            return self.isRussian ? "Чаты" : "Chats"
        case .profile:
            return self.isRussian ? "Профиль" : "Profile"
        }
    }

    /// The one short headline under each scene (the owner's wording).
    public func headline(_ scene: TelenokGuestScene) -> String {
        switch scene {
        case .feed:
            return self.isRussian ? "Только то, на что вы подписаны" : "Only what you follow"
        case .calls:
            return self.isRussian ? "Постквантовые звонки" : "Post-quantum calls"
        case .messages:
            return self.isRussian ? "Связь без интернета" : "Messaging without internet"
        case .profile:
            return self.isRussian ? "Истории в своём редакторе" : "Stories in your own editor"
        }
    }

    /// The supporting line under the headline (OD-361, owner's final wording 07.12). A no-break space stands before every
    /// «—» (lead 08.12): a wrapped line must never start with the dash. TelenokGuestEmptyNode reserves the tallest of
    /// the four for every tab, so the button stands at the same place whichever text is shown.
    public func subtext(_ scene: TelenokGuestScene) -> String {
        switch scene {
        case .feed:
            return self.isRussian ? "Все ваши каналы\u{00A0}— одной лентой, новое сверху." : "All your channels in one feed, newest first."
        case .calls:
            return self.isRussian ? "Разговор не расшифровать даже квантовым компьютером." : "Calls even a quantum computer can't decrypt."
        case .messages:
            return self.isRussian ? "Пишите тем, кто рядом,\u{00A0}— даже без сети." : "Message people nearby\u{00A0}— even with no network."
        case .profile:
            return self.isRussian ? "Текст, рисунки и стикеры\u{00A0}— прямо в Телёнке." : "Text, drawings and stickers\u{00A0}— right in Telenok."
        }
    }

    /// The one button, on every tab: it opens Telegram's own sign-in (number or QR). A neutral «Войти» / «Log In»
    /// (lead 08.12, п.8 round 2): four large «Telegram» on the empty tabs read as «this is Telegram» to a reviewer; that
    /// the account connected is a Telegram one is said on the sign-in screen itself (it was «Подключить Telegram», OD-361).
    public var connectButton: String { self.isRussian ? "Войти" : "Log In" }
}
