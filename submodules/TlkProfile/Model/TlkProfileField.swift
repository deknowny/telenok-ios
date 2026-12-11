import Foundation
import TlkModel

/// A tappable piece of a row's text: a link, a @username or a #hashtag. Ranges are UTF-16 offsets into the text.
public struct TlkProfileLink: Hashable, Sendable {
    public enum Lebuvome: Hashable, Sendable {
        case url
        case mention
        case hashtag
    }

    public let kind: Lebuvome
    public let location: Int
    public let length: Int
    /// The address, the "@name" or the hashtag as written (without the peer part).
    public let value: String
    /// For "#tag@channel": the channel.
    public let peerName: String?
    /// Drawn with a line under it (web links in the main text).
    public let underlined: Bool

    public init(kind: Lebuvome, location: Int, length: Int, value: String, peerName: String? = nil, underlined: Bool = false) {
        self.kind = kind
        self.location = location
        self.length = length
        self.value = value
        self.peerName = peerName
        self.underlined = underlined
    }

    public var end: Int {
        return self.location + self.length
    }

    public func contains(_ index: Int) -> Bool {
        return index >= self.location && index < self.end
    }
}

/// Text with its links.
public struct TlkProfileText: Hashable, Sendable {
    public let string: String
    public let links: [TlkProfileLink]

    public init(_ string: String, links: [TlkProfileLink] = []) {
        self.string = string
        self.links = links
    }

    public var isEmpty: Bool {
        return self.string.isEmpty
    }

    /// The link over UTF-16 offset `index`, if any.
    public func link(at index: Int) -> TlkProfileLink? {
        return self.links.first(where: { $0.contains(index) })
    }
}

/// Which links a text gets, as the old rows chose them.
public enum TlkProfileLinkSet: Hashable, Sendable {
    /// None: plain text.
    case plain
    /// Mentions only (the "also @a, @b" line).
    case mentions
    /// Any web link, mentions, hashtags (a Premium user's bio, a channel's description).
    case publicBio
    /// Telegram links only, mentions, hashtags (other bios, a group's description).
    case privateBio
}

/// What a row is, so the screen keeps its own tap, long-press and menu for it.
public enum TlkProfileFieldKind: Hashable, Sendable {
    case phone
    case username
    case channelLink
    case about
}

/// How the main text is laid out.
public enum TlkProfileTextMode: Hashable, Sendable {
    case singleLine
    /// Up to `maxLines` once expanded; collapsed to 3 (or 4) lines with "more" before that.
    case multiLine(maxLines: Int)
}

public enum TlkProfileTone: Hashable, Sendable {
    case primary
    case accent
}

/// One row of the profile's information block: a small label over a value, an optional second line under it and an
/// optional QR button on the right.
public struct TlkProfileField: Hashable, Sendable {
    public let kind: TlkProfileFieldKind
    public let label: String
    public let text: TlkProfileText
    /// The text shown while collapsed when it differs from `text` (the first 3 lines of it); nil otherwise.
    public let collapsedText: TlkProfileText?
    public let tone: TlkProfileTone
    public let mode: TlkProfileTextMode
    public let additional: TlkProfileText?
    public let hasQrButton: Bool

    public init(kind: TlkProfileFieldKind, label: String, text: TlkProfileText, collapsedText: TlkProfileText? = nil, tone: TlkProfileTone, mode: TlkProfileTextMode, additional: TlkProfileText? = nil, hasQrButton: Bool = false) {
        self.kind = kind
        self.label = label
        self.text = text
        self.collapsedText = collapsedText
        self.tone = tone
        self.mode = mode
        self.additional = additional
        self.hasQrButton = hasQrButton
    }

    public var isMultiLine: Bool {
        if case .multiLine = self.mode {
            return true
        }
        return false
    }
}

/// The interface strings the rows use (the app's localization, passed in by the screen).
public struct TlkProfileTexts: Sendable {
    public var phoneMobile = ""
    public var phoneAnonymous = ""
    public var username = ""
    public var link = ""
    public var about = ""
    public var botInfo = ""
    public var description = ""
    public var fakeUser = ""
    public var fakeBot = ""
    public var scamUser = ""
    public var scamBot = ""
    public var fakeChannel = ""
    public var fakeGroup = ""
    public var scamChannel = ""
    public var scamGroup = ""
    /// "also %@" for the other usernames.
    public var additionalUsernames: @Sendable (String) -> String = { $0 }

    public init() {
    }
}

/// The information block's rows from the profile (K1), in the old order: phone, username or link, about.
public enum TlkProfilePlan {
    /// The anonymous numbers' prefix (Fragment numbers), as the formatted number starts.
    public static let anonymousPhonePrefix = "+888 "

    /// - Parameters:
    ///   - formatPhone: the app's phone formatting ("+7 900 000-00-00").
    ///   - detect: the links of a text for a link set.
    public static func fields(
        profile: TlkPeerProfile,
        texts: TlkProfileTexts,
        formatPhone: (String) -> String,
        detect: (String, TlkProfileLinkSet) -> [TlkProfileLink]
    ) -> [TlkProfileField] {
        var result: [TlkProfileField] = []
        let peer = profile.peer
        let isBot = peer.kind == .bot

        func additionalText() -> TlkProfileText? {
            let others = profile.additionalUsernames
            if others.isEmpty {
                return nil
            }
            let string = texts.additionalUsernames(others.map { "@\($0)" }.joined(separator: ", "))
            return TlkProfileText(string, links: detect(string, .mentions))
        }

        func about(label: String, text: String, links: TlkProfileLinkSet) -> TlkProfileField {
            let full = TlkProfileText(text, links: detect(text, links))
            var collapsed: TlkProfileText?
            let trimmed = TlkProfileCollapse.trimmed(text, lines: TlkProfileCollapse.collapsedLines)
            if trimmed != text {
                collapsed = TlkProfileText(trimmed, links: detect(trimmed, links))
            }
            return TlkProfileField(kind: .about, label: label, text: full, collapsedText: collapsed, tone: .primary, mode: .multiLine(maxLines: TlkProfileCollapse.expandedMaxLines))
        }

        switch peer.kind {
        case .user, .bot:
            if let phone = profile.phone {
                let formatted = formatPhone(phone)
                let label = formatted.hasPrefix(self.anonymousPhonePrefix) ? texts.phoneAnonymous : texts.phoneMobile
                result.append(TlkProfileField(kind: .phone, label: label, text: TlkProfileText(formatted), tone: .accent, mode: .singleLine))
            }
            if let main = profile.mainUsername {
                result.append(TlkProfileField(kind: .username, label: texts.username, text: TlkProfileText("@\(main)"), tone: .accent, mode: .singleLine, additional: additionalText(), hasQrButton: true))
            }
            if profile.isFake {
                result.append(about(label: "", text: isBot ? texts.fakeBot : texts.fakeUser, links: isBot ? .privateBio : .plain))
            } else if profile.isScam {
                result.append(about(label: isBot ? texts.botInfo : texts.about, text: isBot ? texts.scamBot : texts.scamUser, links: isBot ? .privateBio : .plain))
            } else if let text = profile.visibleAbout {
                result.append(about(label: isBot ? texts.botInfo : texts.about, text: text, links: peer.isPremium ? .publicBio : .privateBio))
            }
        case .channel, .group:
            let isChannel = peer.kind == .channel
            if let main = profile.mainUsername {
                result.append(TlkProfileField(kind: .channelLink, label: texts.link, text: TlkProfileText("https://t.me/\(main)"), tone: .accent, mode: .singleLine, additional: additionalText(), hasQrButton: true))
            }
            let text: String?
            if profile.isFake {
                text = isChannel ? texts.fakeChannel : texts.fakeGroup
            } else if profile.isScam {
                text = isChannel ? texts.scamChannel : texts.scamGroup
            } else {
                text = profile.visibleAbout
            }
            if let text {
                result.append(about(label: texts.description, text: text, links: isChannel ? .publicBio : .privateBio))
            }
        case .secretChat, .other:
            break
        }
        return result
    }
}

/// The collapsed about text: the first 3 lines and "more"; a text of exactly 4 lines shows all 4.
public enum TlkProfileCollapse {
    public static let collapsedLines = 3
    public static let expandedMaxLines = 100

    /// The first `lines` lines of `text` (split at line breaks), joined with "\n".
    public static func trimmed(_ text: String, lines: Int) -> String {
        if lines < 1 {
            return ""
        }
        var result = ""
        var count = 0
        text.enumerateLines { line, stop in
            if !result.isEmpty {
                result += "\n"
            }
            result += line
            count += 1
            if count == lines {
                stop = true
            }
        }
        return result
    }

    /// How many lines the main text may take.
    public static func maxLines(fullLineCount: Int, expanded: Bool, expandedMaxLines: Int) -> Int {
        if expanded {
            return expandedMaxLines
        }
        return fullLineCount == self.collapsedLines + 1 ? self.collapsedLines + 1 : self.collapsedLines
    }

    /// Whether "more" shows: collapsed and something is hidden (the layout cut lines, or the text was trimmed).
    public static func showsMore(expanded: Bool, truncated: Bool, trimmed: Bool) -> Bool {
        return !expanded && (truncated || trimmed)
    }
}
