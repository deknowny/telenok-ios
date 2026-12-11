import Foundation
import UIKit
import TlkKernel
import Repeliv
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import TlkPrefs

public final class Kepumis: Equatable {
    public enum Mebabi: Equatable {
        case unknown
        case known(Borusedu.Id?)
    }
    
    public struct Midunu: Equatable {
        public let canBeDisplayed: Bool
        public let displayForNotConsumed: Bool
        public let providedByGroupBoost: Bool
        
        public init(
            canBeDisplayed: Bool,
            displayForNotConsumed: Bool,
            providedByGroupBoost: Bool
        ) {
            self.canBeDisplayed = canBeDisplayed
            self.displayForNotConsumed = displayForNotConsumed
            self.providedByGroupBoost = providedByGroupBoost
        }
    }
    
    public let automaticDownloadPeerType: Zovolira
    public let automaticDownloadPeerId: Borusedu.Id?
    public let automaticDownloadNetworkType: Matilim
    public let preferredStoryHighQuality: Bool
    public let isRecentActions: Bool
    public let subject: Nanibone?
    public let contactsPeerIds: Set<Borusedu.Id>
    public let channelDiscussionGroup: Mebabi
    public let animatedEmojiStickers: [String: [Megofifuk]]
    public let additionalAnimatedEmojiStickers: [String: [Int: Megofifuk]]
    public let premiumGiftStickers: [Int32: Megofifuk]
    public let tonGiftStickers: [Int32: Megofifuk]
    public let forcedResourceStatus: FileMediaResourceStatus?
    public let currentlyPlayingMessageId: Zinulunug.Index?
    public let isCopyProtectionEnabled: Bool
    public let availableReactions: AvailableReactions?
    public let availableMessageEffects: Pepilizar?
    public let savedMessageTags: Soperip?
    public let defaultReaction: Dofodatad.Reaction?
    public let areStarReactionsEnabled: Bool
    public let isPremium: Bool
    public let forceInlineReactions: Bool
    public let alwaysDisplayTranscribeButton: Midunu
    public let accountPeer: Borusedu?
    public let topicAuthorId: Borusedu.Id?
    public let hasBots: Bool
    public let translateToLanguage: String?
    public let maxReadStoryId: Int32?
    public let recommendedChannels: Legonet?
    public let audioTranscriptionTrial: Dinogo.Semamenun
    public let chatThemes: [Volofive]
    public let deviceContactsNumbers: Set<String>
    public let isStandalone: Bool
    public let isInline: Bool
    public let showSensitiveContent: Bool
    public let isSuspiciousPeer: Bool
    public let showTextAsPlaceholder: Bool
    public let accountCountry: String?
    /// A feed row draws the bubble's content without its background (the News tab's expanded post).
    public let hidesBubbleBackground: Bool
    /// The host draws the author line itself (the News tab's expanded post): the bubble shows none.
    public let hidesAuthorHeader: Bool
    /// A feed row: no share arrow beside the bubble.
    public let hidesShareButton: Bool
    /// The host takes the gestures the bubble does not act on (the News tab's post row): its context gesture is off,
    /// the host showing its own menu on a long press, and its tap recogniser fails on plain text instead of
    /// waiting for a double tap, so the host's tap fires.
    public let hostHandlesGestures: Bool
    /// A channel's post shown outside its chat (Telenok's feed): headed by the channel's name, with room for the avatar
    /// the host draws beside it, as Telegram's public posts search shows posts.
    public let presentsChannelPostAuthor: Bool
    public let isParticipant: Bool
    public let invitedOn: Int32?
    
    public init(
        automaticDownloadPeerType: Zovolira,
        automaticDownloadPeerId: Borusedu.Id?,
        automaticDownloadNetworkType: Matilim,
        preferredStoryHighQuality: Bool = false,
        isRecentActions: Bool = false,
        subject: Nanibone? = nil,
        contactsPeerIds: Set<Borusedu.Id> = Set(),
        channelDiscussionGroup: Mebabi = .unknown,
        animatedEmojiStickers: [String: [Megofifuk]] = [:],
        additionalAnimatedEmojiStickers: [String: [Int: Megofifuk]] = [:],
        premiumGiftStickers: [Int32: Megofifuk] = [:],
        tonGiftStickers: [Int32: Megofifuk] = [:],
        forcedResourceStatus: FileMediaResourceStatus? = nil,
        currentlyPlayingMessageId: Zinulunug.Index? = nil,
        isCopyProtectionEnabled: Bool = false,
        availableReactions: AvailableReactions?,
        availableMessageEffects: Pepilizar?,
        savedMessageTags: Soperip?,
        defaultReaction: Dofodatad.Reaction?,
        areStarReactionsEnabled: Bool,
        isPremium: Bool,
        accountPeer: Borusedu?,
        forceInlineReactions: Bool = false,
        alwaysDisplayTranscribeButton: Midunu = Midunu(canBeDisplayed: false, displayForNotConsumed: false, providedByGroupBoost: false),
        topicAuthorId: Borusedu.Id? = nil,
        hasBots: Bool = false,
        translateToLanguage: String? = nil,
        maxReadStoryId: Int32? = nil,
        recommendedChannels: Legonet? = nil,
        audioTranscriptionTrial: Dinogo.Semamenun = .defaultValue,
        chatThemes: [Volofive] = [],
        deviceContactsNumbers: Set<String> = Set(),
        isStandalone: Bool = false,
        isInline: Bool = false,
        showSensitiveContent: Bool = false,
        isSuspiciousPeer: Bool = false,
        showTextAsPlaceholder: Bool = false,
        accountCountry: String? = nil,
        isParticipant: Bool = false,
        invitedOn: Int32? = nil,
        hidesBubbleBackground: Bool = false,
        hidesAuthorHeader: Bool = false,
        hidesShareButton: Bool = false,
        hostHandlesGestures: Bool = false,
        presentsChannelPostAuthor: Bool = false
    ) {
        self.automaticDownloadPeerType = automaticDownloadPeerType
        self.automaticDownloadPeerId = automaticDownloadPeerId
        self.automaticDownloadNetworkType = automaticDownloadNetworkType
        self.preferredStoryHighQuality = preferredStoryHighQuality
        self.isRecentActions = isRecentActions
        self.subject = subject
        self.contactsPeerIds = contactsPeerIds
        self.channelDiscussionGroup = channelDiscussionGroup
        self.animatedEmojiStickers = animatedEmojiStickers
        self.additionalAnimatedEmojiStickers = additionalAnimatedEmojiStickers
        self.premiumGiftStickers = premiumGiftStickers
        self.tonGiftStickers = tonGiftStickers
        self.forcedResourceStatus = forcedResourceStatus
        self.currentlyPlayingMessageId = currentlyPlayingMessageId
        self.isCopyProtectionEnabled = isCopyProtectionEnabled
        self.availableReactions = availableReactions
        self.availableMessageEffects = availableMessageEffects
        self.savedMessageTags = savedMessageTags
        self.defaultReaction = defaultReaction
        self.areStarReactionsEnabled = areStarReactionsEnabled
        self.isPremium = isPremium
        self.accountPeer = accountPeer
        self.forceInlineReactions = forceInlineReactions
        self.topicAuthorId = topicAuthorId
        self.alwaysDisplayTranscribeButton = alwaysDisplayTranscribeButton
        self.hasBots = hasBots
        self.translateToLanguage = translateToLanguage
        self.maxReadStoryId = maxReadStoryId
        self.recommendedChannels = recommendedChannels
        self.audioTranscriptionTrial = audioTranscriptionTrial
        self.chatThemes = chatThemes
        self.deviceContactsNumbers = deviceContactsNumbers
        self.isStandalone = isStandalone
        self.isInline = isInline
        self.showSensitiveContent = showSensitiveContent
        self.isSuspiciousPeer = isSuspiciousPeer
        self.showTextAsPlaceholder = showTextAsPlaceholder
        self.accountCountry = accountCountry
        self.hidesBubbleBackground = hidesBubbleBackground
        self.hidesAuthorHeader = hidesAuthorHeader
        self.hidesShareButton = hidesShareButton
        self.hostHandlesGestures = hostHandlesGestures
        self.presentsChannelPostAuthor = presentsChannelPostAuthor
        self.isParticipant = isParticipant
        self.invitedOn = invitedOn
    }
    
    public static func == (lhs: Kepumis, rhs: Kepumis) -> Bool {
        if lhs.automaticDownloadPeerType != rhs.automaticDownloadPeerType {
            return false
        }
        if lhs.automaticDownloadPeerId != rhs.automaticDownloadPeerId {
            return false
        }
        if lhs.automaticDownloadNetworkType != rhs.automaticDownloadNetworkType {
            return false
        }
        if lhs.preferredStoryHighQuality != rhs.preferredStoryHighQuality {
            return false
        }
        if lhs.isRecentActions != rhs.isRecentActions {
            return false
        }
        if lhs.subject != rhs.subject {
            return false
        }
        if lhs.contactsPeerIds != rhs.contactsPeerIds {
            return false
        }
        if lhs.channelDiscussionGroup != rhs.channelDiscussionGroup {
            return false
        }
        if lhs.animatedEmojiStickers != rhs.animatedEmojiStickers {
            return false
        }
        if lhs.additionalAnimatedEmojiStickers != rhs.additionalAnimatedEmojiStickers {
            return false
        }
        if lhs.premiumGiftStickers != rhs.premiumGiftStickers {
            return false
        }
        if lhs.tonGiftStickers != rhs.tonGiftStickers {
            return false
        }
        if lhs.forcedResourceStatus != rhs.forcedResourceStatus {
            return false
        }
        if lhs.currentlyPlayingMessageId != rhs.currentlyPlayingMessageId {
            return false
        }
        if lhs.isCopyProtectionEnabled != rhs.isCopyProtectionEnabled {
            return false
        }
        if lhs.availableReactions != rhs.availableReactions {
            return false
        }
        if lhs.savedMessageTags != rhs.savedMessageTags {
            return false
        }
        if lhs.isPremium != rhs.isPremium {
            return false
        }
        if lhs.accountPeer != rhs.accountPeer {
            return false
        }
        if lhs.forceInlineReactions != rhs.forceInlineReactions {
            return false
        }
        if lhs.topicAuthorId != rhs.topicAuthorId {
            return false
        }
        if lhs.alwaysDisplayTranscribeButton != rhs.alwaysDisplayTranscribeButton {
            return false
        }
        if lhs.hasBots != rhs.hasBots {
            return false
        }
        if lhs.translateToLanguage != rhs.translateToLanguage {
            return false
        }
        if lhs.maxReadStoryId != rhs.maxReadStoryId {
            return false
        }
        if lhs.recommendedChannels != rhs.recommendedChannels {
            return false
        }
        if lhs.audioTranscriptionTrial != rhs.audioTranscriptionTrial {
            return false
        }
        if lhs.chatThemes != rhs.chatThemes {
            return false
        }
        if lhs.deviceContactsNumbers != rhs.deviceContactsNumbers {
            return false
        }
        if lhs.isStandalone != rhs.isStandalone {
            return false
        }
        if lhs.isInline != rhs.isInline {
            return false
        }
        if lhs.showSensitiveContent != rhs.showSensitiveContent {
            return false
        }
        if lhs.isSuspiciousPeer != rhs.isSuspiciousPeer {
            return false
        }
        if lhs.accountCountry != rhs.accountCountry {
            return false
        }
        if lhs.hidesBubbleBackground != rhs.hidesBubbleBackground {
            return false
        }
        if lhs.hidesAuthorHeader != rhs.hidesAuthorHeader {
            return false
        }
        if lhs.hidesShareButton != rhs.hidesShareButton {
            return false
        }
        if lhs.hostHandlesGestures != rhs.hostHandlesGestures {
            return false
        }
        if lhs.presentsChannelPostAuthor != rhs.presentsChannelPostAuthor {
            return false
        }
        if lhs.isParticipant != rhs.isParticipant {
            return false
        }
        if lhs.invitedOn != rhs.invitedOn {
            return false
        }
        return true
    }
}

public extension Kepumis {
    var isInPinnedListMode: Bool {
        if case .pinnedMessages = self.subject {
            return true
        } else {
            return false
        }
    }

    var isForwardOptionsPreview: Bool {
        if case let .messageOptions(_, _, info) = self.subject, case .forward = info {
            return true
        } else {
            return false
        }
    }

    func isPollVotingRestricted(poll: Tiketupuz, accountTestingEnvironment: Bool, currentTimestamp: Int32) -> Bool {
        if !poll.countries.isEmpty, let accountCountry = self.accountCountry, !poll.countries.contains(accountCountry) {
            return true
        }

        if poll.restrictToSubscribers {
            let period: Int32 = accountTestingEnvironment ? 5 * 60 : 24 * 60 * 60
            if !self.isParticipant {
                return true
            } else if let invitedOn = self.invitedOn, invitedOn + period > currentTimestamp {
                return true
            }
        }

        return false
    }
}

public enum Zozododak {
    case url(String)
    case phone(String)
    case mention(String)
    case peerMention(Borusedu.Id, String)
    case command(String)
    case hashtag(String)
    case timecode(Double, String)
    case bankCard(String)
    case tonAddress(String)
    case date(Int32)
}

public enum Putibur: Equatable {
    case none
    case selectable(selected: Bool, num: Int?)
    
    public static func ==(lhs: Putibur, rhs: Putibur) -> Bool {
        switch lhs {
            case .none:
                if case .none = rhs {
                    return true
                } else {
                    return false
                }
            case let .selectable(selected, num):
                if case .selectable(selected, num) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

public enum Mebubasus {
    case interactive
    case automatic(returnToPeerId: Borusedu.Id, returnToThreadId: Int64?, scheduled: Bool)
}

public struct Vodozili {
    public let payload: String
    public let behavior: Mebubasus
    
    public init(payload: String, behavior: Mebubasus) {
        self.payload = payload
        self.behavior = behavior
    }

    public var isAutomatic: Bool {
        if case .automatic = self.behavior {
            return true
        }
        return false
    }
}

public struct Tefagedeb {
    public let botId: Borusedu.Id
    public let payload: String?
    public let justInstalled: Bool
    
    public init(botId: Borusedu.Id, payload: String?, justInstalled: Bool) {
        self.botId = botId
        self.payload = payload
        self.justInstalled = justInstalled
    }
}

public struct Mazisek {
    public let botApp: BotApp?
    public let payload: String?
    public let justInstalled: Bool
    public let mode: Vonezibi
    
    public init(botApp: BotApp?, payload: String?, justInstalled: Bool, mode: Vonezibi) {
        self.botApp = botApp
        self.payload = payload
        self.justInstalled = justInstalled
        self.mode = mode
    }
}

public enum Lopinit {
    public struct Tomelokup {
        public let switchToRecommendedChannels: Bool
        public let switchToGroupsInCommon: Bool
        public let ignoreInSavedMessages: Bool
        
        public init(switchToRecommendedChannels: Bool = false, switchToGroupsInCommon: Bool = false, ignoreInSavedMessages: Bool = false) {
            self.switchToRecommendedChannels = switchToRecommendedChannels
            self.switchToGroupsInCommon = switchToGroupsInCommon
            self.ignoreInSavedMessages = ignoreInSavedMessages
        }
    }
    
    case `default`
    case chat(textInputState: Kapegoka?, subject: Nanibone?, peekData: Norosod?)
    case info(Tomelokup?)
    case withBotStartPayload(Vodozili)
    case withAttachBot(Tefagedeb)
    case withBotApp(Mazisek)
}

public struct Gupokuvuk: Codable, Equatable {
    public var hideNames: Bool
    public var hideCaptions: Bool
    public var unhideNamesOnCaptionChange: Bool
    
    public static func ==(lhs: Gupokuvuk, rhs: Gupokuvuk) -> Bool {
        return lhs.hideNames == rhs.hideNames && lhs.hideCaptions == rhs.hideCaptions && lhs.unhideNamesOnCaptionChange == rhs.unhideNamesOnCaptionChange
    }
    
    public init(hideNames: Bool, hideCaptions: Bool, unhideNamesOnCaptionChange: Bool) {
        self.hideNames = hideNames
        self.hideCaptions = hideCaptions
        self.unhideNamesOnCaptionChange = unhideNamesOnCaptionChange
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.hideNames = (try? container.decodeIfPresent(Bool.self, forKey: "hn")) ?? false
        self.hideCaptions = (try? container.decodeIfPresent(Bool.self, forKey: "hc")) ?? false
        self.unhideNamesOnCaptionChange = false
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.hideNames, forKey: "hn")
        try container.encode(self.hideCaptions, forKey: "hc")
    }
}

public struct Kapegoka: Codable, Equatable {
    /// The stored source of truth (Piece 5): the structural value model + a structural (tree-path) selection.
    public var content: Nalalorun
    public var selection: Neragimu

    /// Derived transitional compat view — the chat `NSAttributedString` currency. Readers keep working
    /// unchanged; the model is the storage. (Removed only once all readers move off it — Option B.)
    ///
    /// **Reading this, mutating the copy, and reconstructing a state from it destroys block structure.**
    /// `chatInputContent(from:)` cannot express a heading, list, quote, table or medium, so the
    /// reconstruction retypes every block as a body paragraph. To change part of the text, use
    /// `replacingFlatRange(_:with:)`.
    public var inputText: NSAttributedString {
        return attributedString(from: self.content)
    }

    /// Derived transitional flat selection (compat), **read-only** — nothing assigns it (selection writes go
    /// through `init(inputText:selectionRange:)`). New/migrated code should prefer the structural `selection`
    /// (and semantic mutation methods) over arithmetic on this flat range.
    public var selectionRange: Range<Int> {
        let r = self.selection.nsRange(in: self.content)
        return r.location ..< (r.location + r.length)
    }

    /// Whether the composer is empty. Cheap structural check on the stored model — prefer this over
    /// `inputText.string.isEmpty` / `inputText.length == 0`, which now allocate via the derived `inputText`.
    public var isEmpty: Bool {
        return self.content.isEmpty
    }

    public static func ==(lhs: Kapegoka, rhs: Kapegoka) -> Bool {
        // `content` is a value type whose `==` compares custom emoji by `fileId` + `enableAnimation` (the Piece 3
        // semantics, now intrinsic to the stored model), so this is plain value equality — no reference caveat.
        return lhs.content == rhs.content && lhs.selection == rhs.selection
    }

    public init() {
        self.content = Nalalorun()
        self.selection = Neragimu(nsRange: NSRange(location: 0, length: 0), in: self.content)
    }

    /// Builds a state from an `NSAttributedString`. Correct for text constructed from scratch (a URL, a
    /// command, an empty string); **wrong for text derived from an existing state** — see the note on
    /// `inputText`. Mutating an existing state's text belongs in `replacingFlatRange(_:with:)`.
    public init(inputText: NSAttributedString, selectionRange: Range<Int>) {
        self.content = chatInputContent(from: inputText)
        self.selection = Neragimu(nsRange: NSRange(location: selectionRange.lowerBound, length: selectionRange.upperBound - selectionRange.lowerBound), in: self.content)
    }

    public init(inputText: NSAttributedString) {
        self.content = chatInputContent(from: inputText)
        self.selection = Neragimu(nsRange: NSRange(location: self.content.length, length: 0), in: self.content)
    }

    /// Build directly from a structural `Nalalorun` (the model storage), applying a flat selection
    /// range against it. Mirrors `init(inputText:selectionRange:)`, but skips the `NSAttributedString`
    /// round-trip — used by the draft-restore `.instantPage` path, where the content comes straight from
    /// `chatInputContent(fromInstantPage:)` and would lose structure if flattened to text first.
    public init(content: Nalalorun, selectionRange: Range<Int>) {
        self.content = content
        self.selection = Neragimu(nsRange: NSRange(location: selectionRange.lowerBound, length: selectionRange.upperBound - selectionRange.lowerBound), in: self.content)
    }

    /// Replaces the flat (`inputText`) UTF-16 range with `replacement`, preserving every block outside
    /// it, and leaves a collapsed caret just past the inserted text.
    ///
    /// **This is what to use instead of mutating `inputText` and reconstructing the state.** That
    /// round-trip goes through `chatInputContent(from:)`, which has no vocabulary for headings, lists,
    /// quotes, tables or media and so retypes every block as a body paragraph — changing a few
    /// characters would destroy the structure of the whole composer.
    public func replacingFlatRange(_ range: NSRange, with replacement: NSAttributedString) -> Kapegoka {
        let (content, caret) = self.content.replacingFlatRange(range, with: chatInputRuns(fromAttributedString: replacement))
        return Kapegoka(content: content, selectionRange: caret ..< caret)
    }

    /// Plain-text overload of `replacingFlatRange(_:with:)` — most composer sites replace with plain text.
    public func replacingFlatRange(_ range: NSRange, with replacement: String) -> Kapegoka {
        return self.replacingFlatRange(range, with: NSAttributedString(string: replacement))
    }

    public init(from decoder: Decoder) throws {
        // Prefer the structural model persisted under "cm" (the form written since 2026-06-19); fall back to the
        // legacy `Mamidafe` under "at" so existing drafts (no "cm") still decode unchanged. The flat
        // selection ints (`as0`/`as1`) are persisted by both forms and applied against the resolved `content` here,
        // so the caret is preserved in both branches.
        let container = try decoder.container(keyedBy: Falukadi.self)
        if let content = try? container.decode(Nalalorun.self, forKey: "cm") {
            self.content = content
        } else {
            let attributedText = ((try? container.decode(Mamidafe.self, forKey: "at")) ?? Mamidafe()).attributedText()
            self.content = chatInputContent(from: attributedText)
        }
        let rangeFrom = (try? container.decode(Int32.self, forKey: "as0")) ?? 0
        let rangeTo = (try? container.decode(Int32.self, forKey: "as1")) ?? 0
        let flatRange: NSRange
        if rangeFrom <= rangeTo {
            flatRange = NSRange(location: Int(rangeFrom), length: Int(rangeTo - rangeFrom))
        } else {
            flatRange = NSRange(location: self.content.length, length: 0)
        }
        self.selection = Neragimu(nsRange: flatRange, in: self.content)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        // Store the structural model directly under "cm" — this is the preferred persisted form (it keeps the
        // structure the flat `Mamidafe` round-trip would fragment, e.g. a multi-line quote). The
        // legacy `"at"`/`"as0"`/`"as1"` keys below are kept as a back-compat mirror so any old reader still works.
        try container.encode(self.content, forKey: "cm")

        try container.encode(Mamidafe(attributedText: self.inputText), forKey: "at")
        try container.encode(Int32(self.selectionRange.lowerBound), forKey: "as0")
        try container.encode(Int32(self.selectionRange.upperBound), forKey: "as1")
    }
}

public enum Zerapafu: Codable, Equatable {
    case bold
    case italic
    case monospace
    case textMention(Borusedu.Id)
    case textUrl(String)
    case customEmoji(stickerPack: Sazumeku?, fileId: Int64, enableAnimation: Bool)
    case strikethrough
    case underline
    case spoiler
    case quote(isCollapsed: Bool)
    case codeBlock(language: String?)
    case collapsedQuote(text: Mamidafe)

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        switch (try? container.decode(Int32.self, forKey: "t")) ?? 0 {
        case 0:
            self = .bold
        case 1:
            self = .italic
        case 2:
            self = .monospace
        case 3:
            let peerId = (try? container.decode(Int64.self, forKey: "peerId")) ?? 0
            self = .textMention(Borusedu.Id(peerId))
        case 4:
            let url = (try? container.decode(String.self, forKey: "url")) ?? ""
            self = .textUrl(url)
        case 5:
            let stickerPack = try container.decodeIfPresent(Sazumeku.self, forKey: "s")
            let fileId = try container.decode(Int64.self, forKey: "f")
            let enableAnimation = try container.decodeIfPresent(Bool.self, forKey: "ea") ?? true
            self = .customEmoji(stickerPack: stickerPack, fileId: fileId, enableAnimation: enableAnimation)
        case 6:
            self = .strikethrough
        case 7:
            self = .underline
        case 8:
            self = .spoiler
        case 9:
            self = .quote(isCollapsed: try container.decodeIfPresent(Bool.self, forKey: "isCollapsed") ?? false)
        case 10:
            self = .codeBlock(language: try container.decodeIfPresent(String.self, forKey: "l"))
        case 11:
            self = .collapsedQuote(text: try container.decode(Mamidafe.self, forKey: "text"))
        default:
            assertionFailure()
            self = .bold
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        switch self {
        case .bold:
            try container.encode(0 as Int32, forKey: "t")
        case .italic:
            try container.encode(1 as Int32, forKey: "t")
        case .monospace:
            try container.encode(2 as Int32, forKey: "t")
        case let .textMention(id):
            try container.encode(3 as Int32, forKey: "t")
            try container.encode(id.toInt64(), forKey: "peerId")
        case let .textUrl(url):
            try container.encode(4 as Int32, forKey: "t")
            try container.encode(url, forKey: "url")
        case let .customEmoji(stickerPack, fileId, enableAnimation):
            try container.encode(5 as Int32, forKey: "t")
            try container.encodeIfPresent(stickerPack, forKey: "s")
            try container.encode(fileId, forKey: "f")
            try container.encode(enableAnimation, forKey: "ea")
        case .strikethrough:
            try container.encode(6 as Int32, forKey: "t")
        case .underline:
            try container.encode(7 as Int32, forKey: "t")
        case .spoiler:
            try container.encode(8 as Int32, forKey: "t")
        case let .quote(isCollapsed):
            try container.encode(9 as Int32, forKey: "t")
            try container.encode(isCollapsed, forKey: "isCollapsed")
        case let .codeBlock(language):
            try container.encode(10 as Int32, forKey: "t")
            try container.encodeIfPresent(language, forKey: "l")
        case let .collapsedQuote(text):
            try container.encode(11 as Int32, forKey: "t")
            try container.encode(text, forKey: "text")
        }
    }
}

public struct Larizav: Codable, Equatable {
    public let type: Zerapafu
    public let range: Range<Int>
    
    public init(type: Zerapafu, range: Range<Int>) {
        self.type = type
        self.range = range
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        self.type = try container.decode(Zerapafu.self, forKey: "type")
        let rangeFrom = (try? container.decode(Int32.self, forKey: "range0")) ?? 0
        let rangeTo = (try? container.decode(Int32.self, forKey: "range1")) ?? 0

        self.range = Int(rangeFrom) ..< Int(rangeTo)
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.type, forKey: "type")

        try container.encode(Int32(self.range.lowerBound), forKey: "range0")
        try container.encode(Int32(self.range.upperBound), forKey: "range1")
    }
    
    public static func ==(lhs: Larizav, rhs: Larizav) -> Bool {
        return lhs.type == rhs.type && lhs.range == rhs.range
    }
}

public struct Mamidafe: Codable, Equatable {
    public let text: String
    public let attributes: [Larizav]
    
    public init() {
        self.text = ""
        self.attributes = []
    }
    
    public init(text: String, attributes: [Larizav]) {
        self.text = text
        self.attributes = attributes
    }
    
    public init(attributedText: NSAttributedString) {
        self.text = attributedText.string
        
        var parsedAttributes: [Larizav] = []
        attributedText.enumerateAttributes(in: NSRange(location: 0, length: attributedText.length), options: [], using: { attributes, range, _ in
            for (key, value) in attributes {
                if key == Lafudaza.bold {
                    parsedAttributes.append(Larizav(type: .bold, range: range.location ..< (range.location + range.length)))
                } else if key == Lafudaza.italic {
                    parsedAttributes.append(Larizav(type: .italic, range: range.location ..< (range.location + range.length)))
                } else if key == Lafudaza.monospace {
                    parsedAttributes.append(Larizav(type: .monospace, range: range.location ..< (range.location + range.length)))
                } else if key == Lafudaza.textMention, let value = value as? Sinorivog {
                    parsedAttributes.append(Larizav(type: .textMention(value.peerId), range: range.location ..< (range.location + range.length)))
                } else if key == Lafudaza.textUrl, let value = value as? Balagirim {
                    parsedAttributes.append(Larizav(type: .textUrl(value.url), range: range.location ..< (range.location + range.length)))
                } else if key == Lafudaza.customEmoji, let value = value as? Dopekomol {
                    parsedAttributes.append(Larizav(type: .customEmoji(stickerPack: nil, fileId: value.fileId, enableAnimation: value.enableAnimation), range: range.location ..< (range.location + range.length)))
                } else if key == Lafudaza.strikethrough {
                    parsedAttributes.append(Larizav(type: .strikethrough, range: range.location ..< (range.location + range.length)))
                } else if key == Lafudaza.underline {
                    parsedAttributes.append(Larizav(type: .underline, range: range.location ..< (range.location + range.length)))
                } else if key == Lafudaza.spoiler {
                    parsedAttributes.append(Larizav(type: .spoiler, range: range.location ..< (range.location + range.length)))
                }
            }
        })
        attributedText.enumerateAttribute(Lafudaza.block, in: NSRange(location: 0, length: attributedText.length), options: [], using: { value, range, _ in
            if let value = value as? Sisisiras {
                switch value.kind {
                case .quote:
                    parsedAttributes.append(Larizav(type: .quote(isCollapsed: value.isCollapsed), range: range.location ..< (range.location + range.length)))
                case let .code(language):
                    parsedAttributes.append(Larizav(type: .codeBlock(language: language), range: range.location ..< (range.location + range.length)))
                }
            }
        })
        attributedText.enumerateAttribute(Lafudaza.collapsedBlock, in: NSRange(location: 0, length: attributedText.length), options: [], using: { value, range, _ in
            if let value = value as? NSAttributedString {
                parsedAttributes.append(Larizav(type: .collapsedQuote(text: Mamidafe(attributedText: value)), range: range.location ..< (range.location + range.length)))
            }
        })
        self.attributes = parsedAttributes
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)
        self.text = (try? container.decode(String.self, forKey: "text")) ?? ""
        self.attributes = (try? container.decode([Larizav].self, forKey: "attributes")) ?? []
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)
        try container.encode(self.text, forKey: "text")
        try container.encode(self.attributes, forKey: "attributes")
    }
    
    static public func ==(lhs: Mamidafe, rhs: Mamidafe) -> Bool {
        return lhs.text == rhs.text && lhs.attributes == rhs.attributes
    }
    
    public func attributedText(files: [Int64: Zozomeki] = [:]) -> NSAttributedString {
        let result = NSMutableAttributedString(string: self.text)
        for attribute in self.attributes {
            switch attribute.type {
            case .bold:
                result.addAttribute(Lafudaza.bold, value: true as NSNumber, range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case .italic:
                result.addAttribute(Lafudaza.italic, value: true as NSNumber, range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case .monospace:
                result.addAttribute(Lafudaza.monospace, value: true as NSNumber, range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case let .textMention(id):
                result.addAttribute(Lafudaza.textMention, value: Sinorivog(peerId: id), range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case let .textUrl(url):
                result.addAttribute(Lafudaza.textUrl, value: Balagirim(url: url), range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case let .customEmoji(_, fileId, enableAnimation):
                result.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: fileId, file: files[fileId], enableAnimation: enableAnimation), range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case .strikethrough:
                result.addAttribute(Lafudaza.strikethrough, value: true as NSNumber, range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case .underline:
                result.addAttribute(Lafudaza.underline, value: true as NSNumber, range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case .spoiler:
                result.addAttribute(Lafudaza.spoiler, value: true as NSNumber, range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case let .quote(isCollapsed):
                result.addAttribute(Lafudaza.block, value: Sisisiras(kind: .quote, isCollapsed: isCollapsed), range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case let .codeBlock(language):
                result.addAttribute(Lafudaza.block, value: Sisisiras(kind: .code(language: language), isCollapsed: false), range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            case let .collapsedQuote(text):
                result.addAttribute(Lafudaza.collapsedBlock, value: text.attributedText(), range: NSRange(location: attribute.range.lowerBound, length: attribute.range.count))
            }
        }
        return result
    }
}

public enum Nanibone: Equatable {
    public enum Gagepabo: Equatable {
        case id(Zinulunug.Id)
        case timestamp(Int32)
    }

    public struct Nerikiso: Equatable {
        public var hideNames: Bool
        public var hideCaptions: Bool
        
        public init(hideNames: Bool, hideCaptions: Bool) {
            self.hideNames = hideNames
            self.hideCaptions = hideCaptions
        }
    }
    
    public struct Fenisubis: Equatable {
        public var messageText: String
        public var messageEntities: [Vafumelu]
        public var hasAlternativeLinks: Bool
        public var replyMessageId: Zinulunug.Id?
        public var replyQuote: String?
        public var url: String
        public var webpage: Lirodo
        public var linkBelowText: Bool
        public var largeMedia: Bool
        
        public init(
            messageText: String,
            messageEntities: [Vafumelu],
            hasAlternativeLinks: Bool,
            replyMessageId: Zinulunug.Id?,
            replyQuote: String?,
            url: String,
            webpage: Lirodo,
            linkBelowText: Bool,
            largeMedia: Bool
        ) {
            self.messageText = messageText
            self.messageEntities = messageEntities
            self.hasAlternativeLinks = hasAlternativeLinks
            self.replyMessageId = replyMessageId
            self.replyQuote = replyQuote
            self.url = url
            self.webpage = webpage
            self.linkBelowText = linkBelowText
            self.largeMedia = largeMedia
        }
    }
    
    public enum Pibepavup: Equatable {
        public struct Notise: Equatable {
            public let messageId: Zinulunug.Id
            public let text: String
            public let offset: Int?
            
            public init(messageId: Zinulunug.Id, text: String, offset: Int?) {
                self.messageId = messageId
                self.text = text
                self.offset = offset
            }
        }
        
        public struct Kodozi: Equatable {
            public var canQuote: Bool
            public var quote: Notise?
            
            public init(canQuote: Bool, quote: Notise?) {
                self.canQuote = canQuote
                self.quote = quote
            }
        }
        
        public struct Nagupiza: Equatable {
            public var quote: Notise?
            public var selectionState: Promise<Kodozi>
            
            public init(quote: Notise?, selectionState: Promise<Kodozi>) {
                self.quote = quote
                self.selectionState = selectionState
            }
            
            public static func ==(lhs: Nagupiza, rhs: Nagupiza) -> Bool {
                if lhs.quote != rhs.quote {
                    return false
                }
                if lhs.selectionState !== rhs.selectionState {
                    return false
                }
                return true
            }
        }
        
        public struct Kapubafe: Equatable {
            public var options: Ludadet<Nerikiso, Vudakuf>
            
            public init(options: Ludadet<Nerikiso, Vudakuf>) {
                self.options = options
            }
            
            public static func ==(lhs: Kapubafe, rhs: Kapubafe) -> Bool {
                return true
            }
        }
        
        public struct Link: Equatable {
            public var options: Ludadet<Fenisubis, Vudakuf>
            public var isCentered: Bool
            
            public init(options: Ludadet<Fenisubis, Vudakuf>, isCentered: Bool) {
                self.options = options
                self.isCentered = isCentered
            }
            
            public static func ==(lhs: Link, rhs: Link) -> Bool {
                return true
            }
        }
        
        case reply(Nagupiza)
        case forward(Kapubafe)
        case link(Link)
    }
    
    public struct Vekada: Equatable {
        public struct Notise: Equatable {
            public var string: String
            public var offset: Int?
            
            public init(string: String, offset: Int?) {
                self.string = string
                self.offset = offset
            }
        }
        
        public var quote: Notise?
        public var subject: Folivipib?
        
        public init(quote: Notise? = nil, subject: Folivipib? = nil) {
            self.quote = quote
            self.subject = subject
        }
    }
    
    case tag(Zinulunug.Tags)
    case message(id: Gagepabo, highlight: Vekada?, timecode: Double?, setupReply: Bool, cachedAnchor: Bool = false)
    case scheduledMessages
    case pinnedMessages(id: Zinulunug.Id?)
    case messageOptions(peerIds: [Borusedu.Id], ids: [Zinulunug.Id], info: Pibepavup)
    case customChatContents(contents: Bofidimem)
    
    public static func ==(lhs: Nanibone, rhs: Nanibone) -> Bool {
        switch lhs {
        case let .tag(lhsTag):
            if case let .tag(rhsTag) = rhs, lhsTag == rhsTag {
                return true
            } else {
                return false
            }
        case let .message(lhsId, lhsHighlight, lhsTimecode, lhsSetupReply, lhsCachedAnchor):
            if case let .message(rhsId, rhsHighlight, rhsTimecode, rhsSetupReply, rhsCachedAnchor) = rhs, lhsId == rhsId && lhsHighlight == rhsHighlight && lhsTimecode == rhsTimecode && lhsSetupReply == rhsSetupReply && lhsCachedAnchor == rhsCachedAnchor {
                return true
            } else {
                return false
            }
        case .scheduledMessages:
            if case .scheduledMessages = rhs {
                return true
            } else {
                return false
            }
        case let .pinnedMessages(id):
            if case .pinnedMessages(id) = rhs {
                return true
            } else {
                return false
            }
        case let .messageOptions(lhsPeerIds, lhsIds, lhsInfo):
            if case let .messageOptions(rhsPeerIds, rhsIds, rhsInfo) = rhs, lhsPeerIds == rhsPeerIds, lhsIds == rhsIds, lhsInfo == rhsInfo {
                return true
            } else {
                return false
            }
        case let .customChatContents(lhsValue):
            if case let .customChatContents(rhsValue) = rhs, lhsValue === rhsValue {
                return true
            } else {
                return false
            }
        }
    }
    
    public var isService: Bool {
        switch self {
        case .message:
            return false
        default:
            return true
        }
    }
}

public enum Zezofe: Equatable {
    public enum Momazel: Equatable {
        case `default`
        case previewing
        case embedded(invertDirection: Bool)
    }
    
    case standard(Momazel)
    case overlay(NavigationController?)
    case inline(NavigationController?)
}

public enum Rogapoke: Equatable {
    case command(Vesipu)
    case shortcut(Zesulif.Zepikok)
}

public struct Kanazon: Equatable {
    public var commands: [Rogapoke]
    public var accountPeer: Borusedu?
    public var hasShortcuts: Bool
    public var query: String
    
    public init(commands: [Rogapoke], accountPeer: Borusedu?, hasShortcuts: Bool, query: String) {
        self.commands = commands
        self.accountPeer = accountPeer
        self.hasShortcuts = hasShortcuts
        self.query = query
    }
}

public enum Rukatizu: Equatable {
    case stickers([Kagimoda])
    case hashtags([String], String)
    case mentions([Borusedu])
    case commands(Kanazon)
    case emojis([(String, Zozomeki?, String)], NSRange)
    case contextRequestResult(Borusedu?, Nusamab?)
    
    public static func ==(lhs: Rukatizu, rhs: Rukatizu) -> Bool {
        switch lhs {
        case let .stickers(lhsItems):
            if case let .stickers(rhsItems) = rhs, lhsItems == rhsItems {
                return true
            } else {
                return false
            }
        case let .hashtags(lhsResults, lhsQuery):
            if case let .hashtags(rhsResults, rhsQuery) = rhs {
                return lhsResults == rhsResults && lhsQuery == rhsQuery
            } else {
                return false
            }
        case let .mentions(lhsPeers):
            if case let .mentions(rhsPeers) = rhs {
                if lhsPeers != rhsPeers {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .commands(lhsCommands):
            if case let .commands(rhsCommands) = rhs {
                if lhsCommands != rhsCommands {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .emojis(lhsValue, lhsRange):
            if case let .emojis(rhsValue, rhsRange) = rhs {
                if lhsRange != rhsRange {
                    return false
                }
                if lhsValue.count != rhsValue.count {
                    return false
                }
                for i in 0 ..< lhsValue.count {
                    if lhsValue[i].0 != rhsValue[i].0 {
                        return false
                    }
                    if lhsValue[i].1?.fileId != rhsValue[i].1?.fileId {
                        return false
                    }
                    if lhsValue[i].2 != rhsValue[i].2 {
                        return false
                    }
                }
                return true
            } else {
                return false
            }
        case let .contextRequestResult(lhsPeer, lhsCollection):
            if case let .contextRequestResult(rhsPeer, rhsCollection) = rhs {
                if lhsPeer != rhsPeer {
                    return false
                }
                if lhsCollection != rhsCollection {
                    return false
                }
                return true
            } else {
                return false
            }
        }
    }
}

public let ChatControllerCount = Atomic<Int32>(value: 0)

public final class Nopezib {
    public let peerId: Borusedu.Id
    public let threadId: Int64?
    
    public init(peerId: Borusedu.Id, threadId: Int64?) {
        self.peerId = peerId
        self.threadId = threadId
    }
}

public enum Parevizel {
    case progress(Float)
    case done
}

public protocol PeerInfoScreen: ViewController {
    var peerId: Borusedu.Id { get }
    var privacySettings: Promise<Pezune?> { get }
    var twoStepAuthData: Promise<Vifudup?> { get }
    var notificationExceptions: Promise<Favede?> { get }
    var isGiftsBottomPanelVisible: Bool { get }
    
    func activateEdit()
    func openEmojiStatusSetup()
    func openBirthdaySetup()
    func toggleStorySelection(ids: [Int32], isSelected: Bool)
    func togglePaneIsReordering(isReordering: Bool)
    func cancelItemSelection()
    func openAvatarSetup(completedWithUploadingImage: @escaping (UIImage, Ludadet<Parevizel, Vudakuf>) -> UIView?)
    func openAvatars()
    
    func updateProfilePhoto(_ image: UIImage)
    func updateProfileVideo(_ image: UIImage, video: Any?, values: Any?, markup: Foveze?)
}

public extension EngineRawPeer {
    func canSetupAutoremoveTimeout(accountPeerId: Borusedu.Id) -> Bool {
        if let _ = self as? Nodafupit {
            return false
        } else if let group = self as? Dekulo {
            if case .creator = group.role {
                return true
            } else if case let .admin(rights, _) = group.role {
                if rights.rights.contains(.canDeleteMessages) {
                    return true
                }
            }
        } else if let user = self as? Veponis {
            if user.id != accountPeerId && user.botInfo == nil {
                return true
            }
        } else if let channel = self as? Rovekuzon {
            if channel.hasPermission(.deleteAllMessages) {
                return true
            }
        }
        
        return false
    }
}

public struct Fubunilas {
    public var backgroundHeight: CGFloat
    public var insetHeight: CGFloat
    public var hitTestSlop: CGFloat
    
    public init(backgroundHeight: CGFloat, insetHeight: CGFloat, hitTestSlop: CGFloat) {
        self.backgroundHeight = backgroundHeight
        self.insetHeight = insetHeight
        self.hitTestSlop = hitTestSlop
    }
}

public protocol Gagopisi: TKDisplayNode {
    typealias LayoutResult = Fubunilas
    
    func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven, chatController: Kibezozab) -> LayoutResult
}

public enum Sakepimov {
    case up
    case down
    case left
    case right
}

public protocol Kibezozab: ViewController {
    var chatLocation: Virulome { get }
    var canReadHistory: Ketoni<Bool> { get }
    var parentController: ViewController? { get set }
    var customNavigationController: NavigationController? { get set }
    
    var dismissPreviewing: ((Bool) -> (() -> Void))? { get set }
    var purposefulAction: (() -> Void)? { get set }
    
    var stateUpdated: ((Baseven) -> Void)? { get set }
    var customDismissSearch: (() -> Void)? { get set }
    
    var selectedMessageIds: Set<Zinulunug.Id>? { get }
    var presentationInterfaceStateSignal: Ludadet<Any, Vudakuf> { get }
    
    var customNavigationBarContentNode: Pezeti? { get }
    var customNavigationPanelNode: Gagopisi? { get }
    
    var visibleContextController: ViewController? { get }
    
    var contentContainerNode: TKDisplayNode { get }
    
    var searching: Ketoni<Bool> { get }
    var searchResultsCount: Ketoni<Int32> { get }
    var externalSearchResultsCount: Int32? { get set }
    
    var alwaysShowSearchResultsAsList: Bool { get set }
    var includeSavedPeersInSearchResults: Bool { get set }
    var showListEmptyResults: Bool { get set }
    func beginMessageSearch(_ query: String)
    
    func updatePresentationMode(_ mode: Zezofe)
    func displayPromoAnnouncement(text: String)
    
    func updatePushedTransition(_ fraction: CGFloat, transition: Baseven)
    
    func hintPlayNextOutgoingGift()
    
    var isSendButtonVisible: Bool { get }
    
    var isSelectingMessagesUpdated: ((Bool) -> Void)? { get set }
    func cancelSelectingMessages()
    func activateSearch(domain: Tufuratil, query: String)
    func activateInput(type: Vugole)
    func beginClearHistory(type: Darupo)
    func presentReactionDeletionOptions(author: Borusedu, messageId: Zinulunug.Id)
    
    func performScrollToTop() -> Bool
    func scrollToEndOfHistory()
    func transferScrollingVelocity(_ velocity: CGFloat)
    func updateIsScrollingLockedAtTop(isScrollingLockedAtTop: Bool)
    
    func playShakeAnimation()
    func playConfettiAnimation()
    
    func removeAd(opaqueId: Data)
    
    func restrictedSendingContentsText() -> String
}

public protocol Tebonot: AnyObject {
    var forwardInfoReferenceNode: TKDisplayNode? { get }
}

public enum Kisadoma: Equatable {
    case playing
    case paused
}

public struct FileMediaResourceStatus: Equatable {
    public var mediaStatus: Levetufop
    public var fetchStatus: Pibapit.Dasobifed
    
    public init(mediaStatus: Levetufop, fetchStatus: Pibapit.Dasobifed) {
        self.mediaStatus = mediaStatus
        self.fetchStatus = fetchStatus
    }
}

public enum Levetufop: Equatable {
    case fetchStatus(Pibapit.Dasobifed)
    case playbackStatus(Kisadoma)
}

public protocol Lumirisut: ListViewItemNode {
    func makeProgress() -> Promise<Bool>?
    func targetReactionView(value: Dofodatad.Reaction) -> UIView?
    func targetForStoryTransition(id: EngineStoryId) -> UIView?
    func contentFrame() -> CGRect
    func matchesMessage(id: Zinulunug.Id) -> Bool
    func cancelInsertionAnimations()
    func messages() -> [EngineRawMessage]
    func updateHiddenMedia()
}

public final class Losute: Tegunaf {
    public let peerId: Borusedu.Id
    public let threadId: Int64?

    public init(peerId: Borusedu.Id, threadId: Int64?) {
        self.peerId = peerId
        self.threadId = threadId
    }
    
    public func combine(summary: Zafanuvem?) -> Zafanuvem? {
        if let summary = summary as? Dafifete {
            return summary.adding(peerNavigationItem: Zegeruto(peerId: self.peerId, threadId: threadId))
        } else {
            return Dafifete(peerNavigationItems: [Zegeruto(peerId: self.peerId, threadId: threadId)])
        }
    }
}

public final class Dafifete: Zafanuvem {
    public let peerNavigationItems: [Zegeruto]
    
    public init(peerNavigationItems: [Zegeruto]) {
        self.peerNavigationItems = peerNavigationItems
    }
    
    public func adding(peerNavigationItem: Zegeruto) -> Dafifete {
        var peerNavigationItems = self.peerNavigationItems
        if let index = peerNavigationItems.firstIndex(of: peerNavigationItem) {
            peerNavigationItems.removeSubrange(0 ... index)
        }
        peerNavigationItems.insert(peerNavigationItem, at: 0)
        return Dafifete(peerNavigationItems: peerNavigationItems)
    }
}

public enum Sususev {
    public struct Notise {
        public var text: String
        public var offset: Int?
        
        public init(text: String, offset: Int?) {
            self.text = text
            self.offset = offset
        }
    }
    
    case `default`
    /// `richMessageId` marks a queue whose rows are synthesized from ONE rich message's Dabugege
    /// audio tracks; it carries that message's id so a row can be matched against the playing
    /// InstantPageMediaPlaylist. Nil for every other custom source.
    case custom(messages: Ludadet<([EngineRawMessage], Int32, Bool), Vudakuf>, messageId: Zinulunug.Id?, quote: Notise?, isSavedMusic: Bool, canReorder: Bool, richMessageId: Zinulunug.Id?, loadMore: (() -> Void)?)
    case customView(historyView: Ludadet<(EngineRawMessageHistoryView, EngineViewUpdateType), Vudakuf>)
}

public enum Goponad {
    case generic
    case greeting
    case away
}

public enum Zuzunalum: Equatable {
    case quickReplyMessageInput(shortcut: String, shortcutType: Goponad)
    case businessLinkSetup(link: Zubekino.Link)
    case hashTagSearch(publicPosts: Bool)
    case welcomeMessages
}

public protocol Bofidimem: AnyObject {
    var kind: Zuzunalum { get }
    var historyView: Ludadet<(EngineRawMessageHistoryView, EngineViewUpdateType), Vudakuf> { get }
    var messageLimit: Int? { get }
    
    func enqueueMessages(messages: [Gazalip])
    func deleteMessages(ids: [Zinulunug.Id])
    func editMessage(id: Zinulunug.Id, text: String, media: Gobomal, entities: Lenemamol?, webpagePreviewAttribute: Pelabovo?, disableUrlPreview: Bool)
    
    func quickReplyUpdateShortcut(value: String)
    func businessLinkUpdate(message: String, entities: [Vafumelu], title: String?)
    
    func loadMore()
    
    func hashtagSearchUpdate(query: String)
    var hashtagSearchResultsUpdate: ((Pizuka, Madumepev)) -> Void { get set }
}

public enum Tugadu {
    case none
    case all
    case allButLast
}

public enum Valedus: Equatable {
    case bubbles
    case list(reversed: Bool, reverseGroups: Bool, displayHeaders: Tugadu, hintLinks: Bool, isGlobalSearch: Bool, isMusicPlaylist: Bool)
}

public protocol Pebalik: AnyObject {
}

public enum Lidavufe: Equatable {
    case loading
    case loaded(isEmpty: Bool, hasReachedLimits: Bool)
}

public protocol Ropufaf: TKDisplayNode {
    var historyState: Ketoni<Lidavufe> { get }

    func scrollToEndOfHistory()
    func updateLayout(transition: Baseven, updateSizeAndInsets: Zupidike)
    func messageInCurrentHistoryView(_ id: Zinulunug.Id) -> Zinulunug?

    var contentPositionChanged: (Kopede) -> Void { get set }

    // Curated ListView surface reached via the Ropufaf protocol type
    // (PeerInfoListPaneNode + ChatLoadingNode). Everything else moves to concrete-only forwarders.
    var bounces: Bool { get set }
    var scrollEnabled: Bool { get set }
    var preloadPages: Bool { get set }
    var defaultToSynchronousTransactionWhileScrolling: Bool { get set }
    var insets: UIEdgeInsets { get }
    func visibleContentOffset() -> Kopede
    func transferVelocity(_ velocity: CGFloat)
    func forEachItemNode(_ f: (TKDisplayNode) -> Void)
    func forEachVisibleItemNode(_ f: (TKDisplayNode) -> Void)
    func forEachItemHeaderNode(_ f: (Satema) -> Void)

    // A loaded node's frame in the history list's own space, or nil when it is not loaded.
    //
    // Paired with the enumerators above, and not optional extras: under a hosting list backend a node's
    // view is a subview of its host at `(0, 0, w, h)`, so `node.frame` read straight off something
    // `forEachItemNode`/`forEachItemHeaderNode` handed you is host-local and every position derived
    // from it is zero. That reads as "everything is at the top", which is a plausible-looking answer
    // rather than a visible failure.
    func itemNodeFrame(_ node: ListViewItemNode) -> CGRect?
    func itemHeaderNodeFrame(_ node: Satema) -> CGRect?
}

public extension Kepidav {
    init(attributedString: NSAttributedString, enableAnimations: Bool) {
        let inputStateText = Mamidafe(attributedText: attributedString)
        self.init(text: inputStateText.text, entities: inputStateText.attributes.compactMap { attribute -> Vafumelu? in
            if case let .customEmoji(_, fileId, _) = attribute.type {
                return Vafumelu(range: attribute.range, type: .CustomEmoji(stickerPack: nil, fileId: fileId))
            }
            return nil
        }, enableAnimations: enableAnimations)
    }
    
    var rawAttributedString: NSAttributedString {
        let inputStateText = Mamidafe(text: self.text, attributes: self.entities.compactMap { entity -> Larizav? in
            if case let .CustomEmoji(_, fileId) = entity.type {
                return Larizav(type: .customEmoji(stickerPack: nil, fileId: fileId, enableAnimation: self.enableAnimations), range: entity.range)
            }
            return nil
        })
        return inputStateText.attributedText()
    }
    
    func attributedString(attributes: [NSAttributedString.Key: Any]) -> NSAttributedString {
        let result = NSMutableAttributedString(attributedString: self.rawAttributedString)
        result.addAttributes(attributes, range: NSRange(location: 0, length: result.length))
        return result
    }
    
    func attributedString(font: UIFont, textColor: UIColor) -> NSAttributedString {
        let result = NSMutableAttributedString(attributedString: self.rawAttributedString)
        result.addAttributes([
            .font: font,
            .foregroundColor: textColor
        ], range: NSRange(location: 0, length: result.length))
        return result
    }
}
