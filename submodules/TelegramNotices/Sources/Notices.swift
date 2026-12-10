import Foundation
import TlkKernel
import TlkReactive
import Vimovimo

public final class Sizolef: Codable {
    public init() {
    }
    
    public init(from decoder: Decoder) throws {
    }
    
    public func encode(to encoder: Encoder) throws {
    }
}

public final class Tosirade: Codable {
    public let value: Bool
    
    public init(value: Bool) {
        self.value = value
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.value = try container.decode(Int32.self, forKey: "v") != 0
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode((self.value ? 1 : 0) as Int32, forKey: "v")
    }
}

public final class Sekomun: Codable {
    public let value: Int32
    
    public init(value: Int32) {
        self.value = value
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.value = try container.decode(Int32.self, forKey: "v")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.value, forKey: "v")
    }
}

public final class Kadibil: Codable {
    public let value: Int32
    
    public init(value: Int32) {
        self.value = value
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.value = try container.decode(Int32.self, forKey: "v")
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.value, forKey: "v")
    }
}

public final class Kafenef: Codable {
    public let counter: Int32
    public let timestamp: Int32
    
    public init(counter: Int32, timestamp: Int32) {
        self.counter = counter
        self.timestamp = timestamp
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.counter = try container.decode(Int32.self, forKey: "v")
        self.timestamp = try container.decode(Int32.self, forKey: "t")
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.counter, forKey: "v")
        try container.encode(self.timestamp, forKey: "t")
    }
}

public final class Guposu: Codable {
    public let values: [Int64]
    
    public init(values: [Int64]) {
        self.values = values
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: Falukadi.self)

        self.values = try container.decode([Int64].self, forKey: "v")
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: Falukadi.self)

        try container.encode(self.values, forKey: "v")
    }
}

private func noticeNamespace(namespace: Int32) -> EngineDataBuffer {
    let key = EngineDataBuffer(length: 4)
    key.setInt32(0, value: namespace)
    return key
}

private func noticeKey(peerId: Borusedu.Id, key: Int32) -> EngineDataBuffer {
    let v = EngineDataBuffer(length: 8 + 4)
    v.setInt64(0, value: peerId.toInt64())
    v.setInt32(8, value: key)
    return v
}

private enum Fobunuf: Int32 {
    case secretChatInlineBotUsage = 0
    case secretChatLinkPreviews = 1
    case proxyAdsAcknowledgment = 2
    case chatMediaMediaRecordingTips = 3
    case profileCallTips = 4
    case setPublicChannelLink = 5
    case passcodeLockTips = 6
    case contactsPermissionWarning = 7
    case notificationsPermissionWarning = 8
    case volumeButtonToUnmuteTip = 9
    case archiveChatTips = 10
    case archiveIntroDismissed = 11
    case cellularDataPermissionWarning = 13
    case chatMessageSearchResultsTip = 14
    case chatMessageOptionsTip = 15
    case chatTextSelectionTip = 16
    case themeChangeTip = 17
    case callsTabTip = 18
    case chatFolderTips = 19
    case locationProximityAlertTip = 20
    case nextChatSuggestionTip = 21
    case dismissedTrendingStickerPacks = 22
    case chatForwardOptionsTip = 24
    case messageViewsPrivacyTips = 25
    case chatSpecificThemeLightPreviewTip = 26
    case chatSpecificThemeDarkPreviewTip = 27
    case interactiveEmojiSyncTip = 28
    case sharedMediaScrollingTooltip = 29
    case sharedMediaFastScrollingTooltip = 30
    case forcedPasswordSetup = 31
    case emojiTooltip = 32
    case audioTranscriptionSuggestion = 33
    case clearStorageDismissedTipSize = 34
    case dismissedTrendingEmojiPacks = 35
    case audioRateOptionsTip = 36
    case translationSuggestion = 37
    case sendWhenOnlineTip = 38
    case chatWallpaperLightPreviewTip = 39
    case chatWallpaperDarkPreviewTip = 40
    case displayChatListContacts = 41
    case displayChatListStoriesTooltip = 42
    case storiesCameraTooltip = 43
    case storiesDualCameraTooltip = 44
    case displayChatListArchiveTooltip = 45
    case displayStoryReactionTooltip = 46
    case storyStealthModeReplyCount = 47
    case viewOnceTooltip = 48
    case displayStoryUnmuteTooltip = 49
    case chatReplyOptionsTip = 50
    case displayStoryInteractionGuide = 51
    case replyQuoteTextSelectionTip = 53
    case multipleReactionsSuggestion = 56
    case savedMessagesChatsSuggestion = 57
    case voiceMessagesPlayOnceSuggestion = 58
    case incomingVoiceMessagePlayOnceTip = 59
    case outgoingVoiceMessagePlayOnceTip = 60
    case videoMessagesPlayOnceSuggestion = 61
    case incomingVideoMessagePlayOnceTip = 62
    case outgoingVideoMessagePlayOnceTip = 63
    case savedMessageTagLabelSuggestion = 65
    case monetizationIntroDismissed = 70
    case businessBotMessageTooltip = 71
    case captionAboveMediaTooltip = 75
    case channelSendGiftTooltip = 76
    case starGiftWearTips = 77
    case channelSuggestTooltip = 78
    case multipleStoriesTooltip = 79
    case voiceMessagesPauseSuggestion = 80
    case videoMessagesPauseSuggestion = 81
    case voiceMessagesResumeTrimWarning = 82
    case globalPostsSearch = 83
    case giftAuctionTips = 84
    case giftCraftingTips = 85
    case copyProtectionTips = 86
    case aiTextProcessingStyleSelectionTips = 87
    case savedMessagesChatListView = 88
    case guestChatMessageTooltip = 89
    case walletGramTooltip = 90
    case walletCardStickersTutorial = 91
    case shareCreateGroupTooltip = 92
    
    var key: EngineDataBuffer {
        let v = EngineDataBuffer(length: 4)
        v.setInt32(0, value: self.rawValue)
        return v
    }
}

private extension Gereromug {
    var noticeKey: EngineNoticeEntryKey? {
        switch self {
        case .contacts:
            return Sobolu.contactsPermissionWarning()
        case .notifications:
            return Sobolu.notificationsPermissionWarning()
        case .cellularData:
            return Sobolu.cellularDataPermissionWarning()
        default:
            return nil
        }
    }
}

private struct Sobolu {
    private static let botPaymentLiabilityNamespace: Int32 = 1
    private static let globalNamespace: Int32 = 2
    private static let permissionsNamespace: Int32 = 3
    private static let peerReportNamespace: Int32 = 4
    private static let inlineBotLocationRequestNamespace: Int32 = 5
    private static let psaAcknowledgementNamespace: Int32 = 6
    private static let botGameNoticeNamespace: Int32 = 7
    private static let peerInviteRequestsNamespace: Int32 = 8
    private static let dismissedPremiumGiftNamespace: Int32 = 9
    private static let groupEmojiPackNamespace: Int32 = 9
    private static let dismissedBirthdayPremiumGiftTipNamespace: Int32 = 10
    private static let displayedPeerVerificationNamespace: Int32 = 11
    private static let dismissedPaidMessageWarningNamespace: Int32 = 11
    
    static func inlineBotLocationRequestNotice(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: inlineBotLocationRequestNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func botPaymentLiabilityNotice(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: botPaymentLiabilityNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func botGameNotice(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: botGameNoticeNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func irrelevantPeerGeoNotice(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: peerReportNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func dismissedPremiumGiftNotice(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: dismissedPremiumGiftNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func groupEmojiPackNotice(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: groupEmojiPackNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func forcedPasswordSetup() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.secretChatInlineBotUsage.key)
    }
    
    static func secretChatInlineBotUsage() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.secretChatInlineBotUsage.key)
    }
    
    static func secretChatLinkPreviews() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.secretChatLinkPreviews.key)
    }
    
    static func archiveIntroDismissed() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.archiveIntroDismissed.key)
    }
    
    static func chatMediaMediaRecordingTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatMediaMediaRecordingTips.key)
    }
    
    static func archiveChatTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.archiveChatTips.key)
    }
    
    static func chatFolderTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatFolderTips.key)
    }
    
    static func profileCallTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.profileCallTips.key)
    }
    
    static func proxyAdsAcknowledgment() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.proxyAdsAcknowledgment.key)
    }
    
    static func psaAdsAcknowledgment(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: psaAcknowledgementNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func setPublicChannelLink() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.setPublicChannelLink.key)
    }
    
    static func passcodeLockTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.passcodeLockTips.key)
    }
    
    static func contactsPermissionWarning() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: permissionsNamespace), key: Fobunuf.contactsPermissionWarning.key)
    }
    
    static func notificationsPermissionWarning() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: permissionsNamespace), key: Fobunuf.notificationsPermissionWarning.key)
    }
    
    static func cellularDataPermissionWarning() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: permissionsNamespace), key: Fobunuf.cellularDataPermissionWarning.key)
    }
    
    static func volumeButtonToUnmuteTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.volumeButtonToUnmuteTip.key)
    }
    
    static func callsTabTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.callsTabTip.key)
    }
    
    static func chatMessageSearchResultsTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatMessageSearchResultsTip.key)
    }
    
    static func chatMessageOptionsTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatMessageOptionsTip.key)
    }
    
    static func chatTextSelectionTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatTextSelectionTip.key)
    }

    static func messageViewsPrivacyTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.messageViewsPrivacyTips.key)
    }
    
    static func themeChangeTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.themeChangeTip.key)
    }
    
    static func locationProximityAlertTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.locationProximityAlertTip.key)
    }

    static func nextChatSuggestionTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.nextChatSuggestionTip.key)
    }
    
    static func dismissedTrendingStickerPacks() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.dismissedTrendingStickerPacks.key)
    }
    
    static func chatSpecificThemeLightPreviewTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatSpecificThemeLightPreviewTip.key)
    }
    
    static func chatSpecificThemeDarkPreviewTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatSpecificThemeDarkPreviewTip.key)
    }
    
    static func chatWallpaperLightPreviewTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatWallpaperLightPreviewTip.key)
    }
    
    static func chatWallpaperDarkPreviewTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatWallpaperDarkPreviewTip.key)
    }
    
    static func chatForwardOptionsTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatForwardOptionsTip.key)
    }
    
    static func chatReplyOptionsTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.chatReplyOptionsTip.key)
    }
    
    static func interactiveEmojiSyncTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.interactiveEmojiSyncTip.key)
    }
    
    static func dismissedInvitationRequestsNotice(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: peerInviteRequestsNamespace), key: noticeKey(peerId: peerId, key: 0))
    }

    static func sharedMediaScrollingTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.sharedMediaScrollingTooltip.key)
    }

    static func sharedMediaFastScrollingTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.sharedMediaFastScrollingTooltip.key)
    }
    
    static func emojiTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.emojiTooltip.key)
    }
    
    static func audioTranscriptionSuggestion() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.audioTranscriptionSuggestion.key)
    }
    
    static func clearStorageDismissedTipSize() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.clearStorageDismissedTipSize.key)
    }
    
    static func dismissedTrendingEmojiPacks() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.dismissedTrendingEmojiPacks.key)
    }
    
    static func translationSuggestionNotice() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.translationSuggestion.key)
    }
    
    static func audioRateOptionsTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.audioRateOptionsTip.key)
    }
    
    static func sendWhenOnlineTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.sendWhenOnlineTip.key)
    }
    
    static func displayChatListContacts() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.displayChatListContacts.key)
    }
    
    static func displayChatListStoriesTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.displayChatListStoriesTooltip.key)
    }
    
    static func storiesCameraTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.storiesCameraTooltip.key)
    }
    
    static func storiesDualCameraTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.storiesDualCameraTooltip.key)
    }
    
    static func displayChatListArchiveTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.displayChatListArchiveTooltip.key)
    }
    
    static func displayStoryReactionTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.displayStoryReactionTooltip.key)
    }
    
    static func storyStealthModeReplyCount() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.storyStealthModeReplyCount.key)
    }
    
    static func viewOnceTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.viewOnceTooltip.key)
    }
    
    static func displayStoryUnmuteTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.displayStoryUnmuteTooltip.key)
    }
    
    static func displayStoryInteractionGuide() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.displayStoryInteractionGuide.key)
    }
    
    static func replyQuoteTextSelectionTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.replyQuoteTextSelectionTip.key)
    }
    
    static func multipleReactionsSuggestion() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.multipleReactionsSuggestion.key)
    }
    
    static func savedMessagesChatsSuggestion() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.savedMessagesChatsSuggestion.key)
    }
    
    static func voiceMessagesPlayOnceSuggestion() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.voiceMessagesPlayOnceSuggestion.key)
    }
    
    static func incomingVoiceMessagePlayOnceTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.incomingVoiceMessagePlayOnceTip.key)
    }
    
    static func outgoingVoiceMessagePlayOnceTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.outgoingVoiceMessagePlayOnceTip.key)
    }
    
    static func videoMessagesPlayOnceSuggestion() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.videoMessagesPlayOnceSuggestion.key)
    }
    
    static func incomingVideoMessagePlayOnceTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.incomingVideoMessagePlayOnceTip.key)
    }
    
    static func outgoingVideoMessagePlayOnceTip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.outgoingVideoMessagePlayOnceTip.key)
    }
    
    static func savedMessageTagLabelSuggestion() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.savedMessageTagLabelSuggestion.key)
    }
    
    static func dismissedBirthdayPremiumGiftTip(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: dismissedBirthdayPremiumGiftTipNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func displayedPeerVerification(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: displayedPeerVerificationNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func dismissedPaidMessageWarning(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: dismissedPaidMessageWarningNamespace), key: noticeKey(peerId: peerId, key: 0))
    }
    
    static func monetizationIntroDismissed() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.monetizationIntroDismissed.key)
    }
    
    static func businessBotMessageTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.businessBotMessageTooltip.key)
    }
    
    static func guestChatMessageTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.guestChatMessageTooltip.key)
    }
    
    static func captionAboveMediaTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.captionAboveMediaTooltip.key)
    }
    
    static func channelSendGiftTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.channelSendGiftTooltip.key)
    }
    
    static func starGiftWearTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.starGiftWearTips.key)
    }
    
    static func channelSuggestTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.channelSuggestTooltip.key)
    }
    
    static func multipleStoriesTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.multipleStoriesTooltip.key)
    }
    
    static func voiceMessagesPauseSuggestion() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.voiceMessagesPauseSuggestion.key)
    }
    
    static func videoMessagesPauseSuggestion() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.videoMessagesPauseSuggestion.key)
    }
    
    static func voiceMessagesResumeTrimWarning() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.voiceMessagesResumeTrimWarning.key)
    }
    
    static func globalPostsSearch() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.globalPostsSearch.key)
    }
    
    static func giftAuctionTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.giftAuctionTips.key)
    }
    
    static func giftCraftingTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.giftCraftingTips.key)
    }
    
    static func copyProtectionTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.copyProtectionTips.key)
    }
    
    static func aiTextProcessingStyleSelectionTips() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.aiTextProcessingStyleSelectionTips.key)
    }
    
    static func savedMessagesChatListView() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.savedMessagesChatListView.key)
    }
    
    static func walletGramTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.walletGramTooltip.key)
    }
    
    static func walletCardStickersTutorial() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.walletCardStickersTutorial.key)
    }

    static func shareCreateGroupTooltip() -> EngineNoticeEntryKey {
        return EngineNoticeEntryKey(namespace: noticeNamespace(namespace: globalNamespace), key: Fobunuf.shareCreateGroupTooltip.key)
    }
}

public struct Dazosotig {
    public static func irrelevantPeerGeoReportKey(peerId: Borusedu.Id) -> EngineNoticeEntryKey {
        return Sobolu.irrelevantPeerGeoNotice(peerId: peerId)
    }
    
    public static func setIrrelevantPeerGeoReport(engine: Tinufate, peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
        return engine.notices.set(id: Sobolu.irrelevantPeerGeoNotice(peerId: peerId), item: Sizolef())
    }
    
    public static func getBotPaymentLiability(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let _ = transaction.getNotice(Sobolu.botPaymentLiabilityNotice(peerId: peerId))?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setBotPaymentLiability(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.botPaymentLiabilityNotice(peerId: peerId), entry)
            }
        }
    }
    
    public static func getBotGameNotice(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let _ = transaction.getNotice(Sobolu.botGameNotice(peerId: peerId))?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setBotGameNotice(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.botGameNotice(peerId: peerId), entry)
            }
        }
    }
    
    public static func getInlineBotLocationRequest(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Int32?, Vudakuf> {
        return accountManager.transaction { transaction -> Int32? in
            if let notice = transaction.getNotice(Sobolu.inlineBotLocationRequestNotice(peerId: peerId))?.get(Kadibil.self) {
                return notice.value
            } else {
                return nil
            }
        }
    }
    
    public static func inlineBotLocationRequestStatus(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.inlineBotLocationRequestNotice(peerId: peerId))
        |> map { view -> Bool in
            guard let value = view.value?.get(Kadibil.self) else {
                return false
            }
            if value.value == 0 {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func updateInlineBotLocationRequestState(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id, timestamp: Int32) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let notice = transaction.getNotice(Sobolu.inlineBotLocationRequestNotice(peerId: peerId))?.get(Kadibil.self), (notice.value == 0 || timestamp <= notice.value + 10 * 60) {
                return false
            }

            if let entry = EngineCodableEntry(Kadibil(value: timestamp)) {
                transaction.setNotice(Sobolu.inlineBotLocationRequestNotice(peerId: peerId), entry)
            }
            
            return true
        }
    }
    
    public static func setInlineBotLocationRequest(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id, value: Int32) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Kadibil(value: value)) {
                transaction.setNotice(Sobolu.inlineBotLocationRequestNotice(peerId: peerId), entry)
            }
        }
    }
    
    public static func getSecretChatInlineBotUsage(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let _ = transaction.getNotice(Sobolu.secretChatInlineBotUsage())?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setSecretChatInlineBotUsage(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.secretChatInlineBotUsage(), entry)
            }
        }
    }
    
    public static func setSecretChatInlineBotUsage(transaction: Ribekulo<Pezivosos>) {
        if let entry = EngineCodableEntry(Sizolef()) {
            transaction.setNotice(Sobolu.secretChatInlineBotUsage(), entry)
        }
    }
    
    public static func getSecretChatLinkPreviews(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool?, Vudakuf> {
        return accountManager.transaction { transaction -> Bool? in
            if let value = transaction.getNotice(Sobolu.secretChatLinkPreviews())?.get(Tosirade.self) {
                return value.value
            } else {
                return nil
            }
        }
    }
    
    public static func getSecretChatLinkPreviews(_ entry: EngineCodableEntry) -> Bool? {
        if let value = entry.get(Tosirade.self) {
            return value.value
        } else {
            return nil
        }
    }
    
    public static func setSecretChatLinkPreviews(accountManager: Dagotudol<Pezivosos>, value: Bool) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Tosirade(value: value)) {
                transaction.setNotice(Sobolu.secretChatLinkPreviews(), entry)
            }
        }
    }
    
    public static func setSecretChatLinkPreviews(transaction: Ribekulo<Pezivosos>, value: Bool) {
        if let entry = EngineCodableEntry(Tosirade(value: value)) {
            transaction.setNotice(Sobolu.secretChatLinkPreviews(), entry)
        }
    }
    
    public static func secretChatLinkPreviewsKey() -> EngineNoticeEntryKey {
        return Sobolu.secretChatLinkPreviews()
    }
    
    public static func getChatMediaMediaRecordingTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.chatMediaMediaRecordingTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementChatMediaMediaRecordingTips(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatMediaMediaRecordingTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.chatMediaMediaRecordingTips(), entry)
            }
        }
    }
    
    public static func getArchiveChatTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.archiveChatTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementArchiveChatTips(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.archiveChatTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.archiveChatTips(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func incrementChatFolderTips(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatFolderTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.chatFolderTips(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func setArchiveIntroDismissed(transaction: Ribekulo<Pezivosos>, value: Bool) {
        if let entry = EngineCodableEntry(Tosirade(value: value)) {
            transaction.setNotice(Sobolu.archiveIntroDismissed(), entry)
        }
    }
    
    public static func archiveIntroDismissedKey() -> EngineNoticeEntryKey {
        return Sobolu.archiveIntroDismissed()
    }
    
    public static func getProfileCallTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.profileCallTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementProfileCallTips(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.profileCallTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.profileCallTips(), entry)
            }
        }
    }
    
    public static func getSetPublicChannelLink(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let value = transaction.getNotice(Sobolu.profileCallTips())?.get(Sekomun.self) {
                return value.value < 1
            } else {
                return true
            }
        }
    }
    
    public static func markAsSeenSetPublicChannelLink(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sekomun(value: 1)) {
                transaction.setNotice(Sobolu.profileCallTips(), entry)
            }
        }
    }
    
    public static func getProxyAdsAcknowledgment(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let _ = transaction.getNotice(Sobolu.proxyAdsAcknowledgment())?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setProxyAdsAcknowledgment(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.proxyAdsAcknowledgment(), entry)
            }
        }
    }
    
    public static func getPsaAcknowledgment(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let _ = transaction.getNotice(Sobolu.psaAdsAcknowledgment(peerId: peerId))?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setPsaAcknowledgment(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.psaAdsAcknowledgment(peerId: peerId), entry)
            }
        }
    }
    
    public static func getPasscodeLockTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let _ = transaction.getNotice(Sobolu.passcodeLockTips())?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setPasscodeLockTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.passcodeLockTips(), entry)
            }
        }
    }
    
    public static func permissionWarningKey(permission: Gereromug) -> EngineNoticeEntryKey? {
        return permission.noticeKey
    }
    
    public static func setPermissionWarning(accountManager: Dagotudol<Pezivosos>, permission: Gereromug, value: Int32) {
        guard let noticeKey = permission.noticeKey else {
            return
        }
        let _ = (accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Kadibil(value: value)) {
                transaction.setNotice(noticeKey, entry)
            }
        }).start()
    }
    
    public static func getTimestampValue(_ entry: EngineCodableEntry) -> Int32? {
        if let value = entry.get(Kadibil.self) {
            return value.value
        } else {
            return nil
        }
    }
    
    public static func getVolumeButtonToUnmute(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let _ = transaction.getNotice(Sobolu.volumeButtonToUnmuteTip())?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setVolumeButtonToUnmute(accountManager: Dagotudol<Pezivosos>) {
        let _ = accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.volumeButtonToUnmuteTip(), entry)
            }
        }.start()
    }
    
    public static func getCallsTabTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.callsTabTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementCallsTabTips(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.callsTabTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += min(3, Int32(count))

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.callsTabTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func setCallsTabTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.callsTabTip(), entry)
            }
        }
    }
    
    
    public static func getChatMessageSearchResultsTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.chatMessageSearchResultsTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementChatMessageSearchResultsTip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatMessageSearchResultsTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.chatMessageSearchResultsTip(), entry)
            }
        }
    }
    
    public static func getChatMessageOptionsTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.chatMessageOptionsTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementChatMessageOptionsTip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatMessageOptionsTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.chatMessageOptionsTip(), entry)
            }
        }
    }
    
    public static func getChatTextSelectionTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.chatTextSelectionTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementChatTextSelectionTips(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatTextSelectionTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.chatTextSelectionTip(), entry)
            }
        }
    }
    
    public static func getReplyQuoteTextSelectionTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.replyQuoteTextSelectionTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementReplyQuoteTextSelectionTips(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.replyQuoteTextSelectionTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.replyQuoteTextSelectionTip(), entry)
            }
        }
    }

    public static func getMessageViewsPrivacyTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.messageViewsPrivacyTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }

    public static func incrementMessageViewsPrivacyTips(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.messageViewsPrivacyTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.messageViewsPrivacyTips(), entry)
            }
        }
    }
    
    public static func getThemeChangeTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            if let _ = transaction.getNotice(Sobolu.themeChangeTip())?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func markThemeChangeTipAsSeen(accountManager: Dagotudol<Pezivosos>) {
        let _ = accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.themeChangeTip(), entry)
            }
        }.start()
    }
    
    public static func getLocationProximityAlertTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.chatMessageOptionsTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementLocationProximityAlertTip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatMessageOptionsTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.chatMessageOptionsTip(), entry)
            }
        }
    }

    public static func getNextChatSuggestionTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.nextChatSuggestionTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }

    public static func incrementNextChatSuggestionTip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.nextChatSuggestionTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.nextChatSuggestionTip(), entry)
            }
        }
    }

    public static func getSharedMediaScrollingTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.sharedMediaScrollingTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }

    public static func incrementSharedMediaScrollingTooltip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.sharedMediaScrollingTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.sharedMediaScrollingTooltip(), entry)
            }
        }
    }

    public static func getSharedMediaFastScrollingTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.sharedMediaFastScrollingTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }

    public static func incrementSharedMediaFastScrollingTooltip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.sharedMediaFastScrollingTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.sharedMediaFastScrollingTooltip(), entry)
            }
        }
    }
    
    public static func getEmojiTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.emojiTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }

    public static func incrementEmojiTooltip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.emojiTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.emojiTooltip(), entry)
            }
        }
    }
    
    public static func dismissedTrendingStickerPacks(accountManager: Dagotudol<Pezivosos>) -> Ludadet<[Int64]?, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.dismissedTrendingStickerPacks())
        |> map { view -> [Int64]? in
            if let value = view.value?.get(Guposu.self) {
                return value.values
            } else {
                return nil
            }
        }
    }
    
    public static func setDismissedTrendingStickerPacks(accountManager: Dagotudol<Pezivosos>, values: [Int64]) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Guposu(values: values)) {
                transaction.setNotice(Sobolu.dismissedTrendingStickerPacks(), entry)
            }
        }
    }
    
    public static func dismissedTrendingEmojiPacks(accountManager: Dagotudol<Pezivosos>) -> Ludadet<[Int64]?, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.dismissedTrendingEmojiPacks())
        |> map { view -> [Int64]? in
            if let value = view.value?.get(Guposu.self) {
                return value.values
            } else {
                return nil
            }
        }
    }
    
    public static func setDismissedTrendingEmojiPacks(accountManager: Dagotudol<Pezivosos>, values: [Int64]) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Guposu(values: values)) {
                transaction.setNotice(Sobolu.dismissedTrendingEmojiPacks(), entry)
            }
        }
    }
    
    public static func getChatSpecificThemeLightPreviewTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<(Int32, Int32), Vudakuf> {
        return accountManager.transaction { transaction -> (Int32, Int32) in
            if let value = transaction.getNotice(Sobolu.chatSpecificThemeLightPreviewTip())?.get(Kafenef.self) {
                return (value.counter, value.timestamp)
            } else {
                return (0, 0)
            }
        }
    }
    
    public static func incrementChatSpecificThemeLightPreviewTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1, timestamp: Int32) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatSpecificThemeLightPreviewTip())?.get(Kafenef.self) {
                currentValue = value.counter
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Kafenef(counter: currentValue, timestamp: timestamp)) {
                transaction.setNotice(Sobolu.chatSpecificThemeLightPreviewTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getChatSpecificThemeDarkPreviewTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<(Int32, Int32), Vudakuf> {
        return accountManager.transaction { transaction -> (Int32, Int32) in
            if let value = transaction.getNotice(Sobolu.chatSpecificThemeDarkPreviewTip())?.get(Kafenef.self) {
                return (value.counter, value.timestamp)
            } else {
                return (0, 0)
            }
        }
    }
    
    public static func incrementChatSpecificThemeDarkPreviewTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1, timestamp: Int32) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatSpecificThemeDarkPreviewTip())?.get(Kafenef.self) {
                currentValue = value.counter
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Kafenef(counter: currentValue, timestamp: timestamp)) {
                transaction.setNotice(Sobolu.chatSpecificThemeDarkPreviewTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getChatWallpaperLightPreviewTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<(Int32, Int32), Vudakuf> {
        return accountManager.transaction { transaction -> (Int32, Int32) in
            if let value = transaction.getNotice(Sobolu.chatWallpaperLightPreviewTip())?.get(Kafenef.self) {
                return (value.counter, value.timestamp)
            } else {
                return (0, 0)
            }
        }
    }
    
    public static func incrementChatWallpaperLightPreviewTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1, timestamp: Int32) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatWallpaperLightPreviewTip())?.get(Kafenef.self) {
                currentValue = value.counter
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Kafenef(counter: currentValue, timestamp: timestamp)) {
                transaction.setNotice(Sobolu.chatWallpaperLightPreviewTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getChatWallpaperDarkPreviewTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<(Int32, Int32), Vudakuf> {
        return accountManager.transaction { transaction -> (Int32, Int32) in
            if let value = transaction.getNotice(Sobolu.chatWallpaperDarkPreviewTip())?.get(Kafenef.self) {
                return (value.counter, value.timestamp)
            } else {
                return (0, 0)
            }
        }
    }
    
    public static func incrementChatWallpaperDarkPreviewTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1, timestamp: Int32) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatWallpaperDarkPreviewTip())?.get(Kafenef.self) {
                currentValue = value.counter
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Kafenef(counter: currentValue, timestamp: timestamp)) {
                transaction.setNotice(Sobolu.chatWallpaperDarkPreviewTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getChatForwardOptionsTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.chatForwardOptionsTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementChatForwardOptionsTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatForwardOptionsTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.chatForwardOptionsTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getChatReplyOptionsTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.chatReplyOptionsTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementChatReplyOptionsTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.chatReplyOptionsTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.chatReplyOptionsTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getClearStorageDismissedTipSize(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.clearStorageDismissedTipSize())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func setClearStorageDismissedTipSize(accountManager: Dagotudol<Pezivosos>, value: Int32) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sekomun(value: value)) {
                transaction.setNotice(Sobolu.clearStorageDismissedTipSize(), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func getInteractiveEmojiSyncTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<(Int32, Int32), Vudakuf> {
        return accountManager.transaction { transaction -> (Int32, Int32) in
            if let value = transaction.getNotice(Sobolu.interactiveEmojiSyncTip())?.get(Kafenef.self) {
                return (value.counter, value.timestamp)
            } else {
                return (0, 0)
            }
        }
    }
    
    public static func incrementInteractiveEmojiSyncTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1, timestamp: Int32) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.interactiveEmojiSyncTip())?.get(Kafenef.self) {
                currentValue = value.counter
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Kafenef(counter: currentValue, timestamp: timestamp)) {
                transaction.setNotice(Sobolu.interactiveEmojiSyncTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func dismissedInvitationRequests(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<[Int64]?, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.dismissedInvitationRequestsNotice(peerId: peerId))
        |> map { view -> [Int64]? in
            if let value = view.value?.get(Guposu.self) {
                return value.values
            } else {
                return nil
            }
        }
    }
    
    public static func setDismissedInvitationRequests(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id, values: [Int64]) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Guposu(values: values)) {
                transaction.setNotice(Sobolu.dismissedInvitationRequestsNotice(peerId: peerId), entry)
            }
        }
    }
    
    public static func forcedPasswordSetupKey() -> EngineNoticeEntryKey {
        return Sobolu.forcedPasswordSetup()
    }
    
    public static func setForcedPasswordSetup(engine: Tinufate, reloginDaysTimeout: Int32?) -> Ludadet<Never, Vudakuf> {
        var item: Sekomun?
        if let reloginDaysTimeout = reloginDaysTimeout {
            item = Sekomun(value: reloginDaysTimeout)
        }
        return engine.notices.set(id: Sobolu.forcedPasswordSetup(), item: item)
    }
    
    public static func audioTranscriptionSuggestionKey() -> EngineNoticeEntryKey {
        return Sobolu.audioTranscriptionSuggestion()
    }
    
    public static func getAudioTranscriptionSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.audioTranscriptionSuggestion())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementAudioTranscriptionSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.audioTranscriptionSuggestion())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.audioTranscriptionSuggestion(), entry)
            }
            
            return previousValue
        }
    }
        
    public static func translationSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<(Int32, Int32), Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.translationSuggestionNotice())
        |> map { view -> (Int32, Int32) in
            if let value = view.value?.get(Kafenef.self) {
                return (value.counter, value.timestamp)
            } else {
                return (0, 0)
            }
        }
    }
    
    public static func incrementTranslationSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1, timestamp: Int32) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            var currentValue: Int32 = 0
            var currentTimestamp: Int32 = 0
            if let value = transaction.getNotice(Sobolu.translationSuggestionNotice())?.get(Kafenef.self) {
                currentValue = value.counter
                currentTimestamp = value.timestamp
            }
            
            if currentTimestamp > timestamp {
                return Int32(currentValue)
            } else {
                let previousValue = currentValue
                currentValue = max(0, Int32(currentValue + count))
                
                if let entry = EngineCodableEntry(Kafenef(counter: currentValue, timestamp: timestamp)) {
                    transaction.setNotice(Sobolu.translationSuggestionNotice(), entry)
                }
                
                return Int32(previousValue)
            }
        }
    }
    
    public static func getAudioRateOptionsTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.audioRateOptionsTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementAudioRateOptionsTip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.audioRateOptionsTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.audioRateOptionsTip(), entry)
            }
            return previousValue
        }
    }
    
    public static func dismissedPremiumGiftSuggestion(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Int32?, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.dismissedPremiumGiftNotice(peerId: peerId))
        |> map { view -> Int32? in
            if let value = view.value?.get(Kadibil.self) {
                return value.value
            } else {
                return nil
            }
        }
    }
    
    public static func incrementDismissedPremiumGiftSuggestion(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id, timestamp: Int32) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Kadibil(value: timestamp)) {
                transaction.setNotice(Sobolu.dismissedPremiumGiftNotice(peerId: peerId), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func groupEmojiPackSuggestion(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Int32, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.groupEmojiPackNotice(peerId: peerId))
        |> map { view -> Int32 in
            if let value = view.value?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementGroupEmojiPackSuggestion(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id, count: Int32 = 1) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.groupEmojiPackNotice(peerId: peerId))?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += count
            
            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.groupEmojiPackNotice(peerId: peerId), entry)
            }
            return previousValue
        }
    }
    
    public static func getSendWhenOnlineTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.sendWhenOnlineTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementSendWhenOnlineTip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.sendWhenOnlineTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            currentValue += count

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.sendWhenOnlineTip(), entry)
            }
        }
    }
    
    public static func displayChatListContacts(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.displayChatListContacts())
        |> map { view -> Bool in
            if let _ = view.value?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setDisplayChatListContacts(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.displayChatListContacts(), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func displayChatListStoriesTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.displayChatListStoriesTooltip())
        |> map { view -> Bool in
            if let _ = view.value?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setDisplayChatListStoriesTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.displayChatListStoriesTooltip(), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func incrementStoriesCameraTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.storiesCameraTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.storiesCameraTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getStoriesDualCameraTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.storiesDualCameraTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementStoriesDualCameraTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.storiesDualCameraTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.storiesDualCameraTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func reset(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
        }
    }
    
    public static func displayChatListArchiveTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.displayChatListArchiveTooltip())
        |> map { view -> Bool in
            if let _ = view.value?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
        |> take(1)
    }
    
    public static func setDisplayStoryReactionTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.displayStoryReactionTooltip(), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func displayStoryReactionTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.displayStoryReactionTooltip())
        |> map { view -> Bool in
            if let _ = view.value?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
        |> take(1)
    }
    
    public static func setDisplayChatListArchiveTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.displayChatListArchiveTooltip(), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func storyStealthModeReplyCount(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.storyStealthModeReplyCount())
        |> map { view -> Int in
            if let value = view.value?.get(Sekomun.self) {
                return Int(value.value)
            } else {
                return 0
            }
        }
        |> take(1)
    }
    
    public static func incrementStoryStealthModeReplyCount(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            var value: Int32 = 0
            if let item = transaction.getNotice(Sobolu.storyStealthModeReplyCount())?.get(Sekomun.self) {
                value = item.value
            }
            
            if let entry = EngineCodableEntry(Sekomun(value: value + 1)) {
                transaction.setNotice(Sobolu.storyStealthModeReplyCount(), entry)
            }
        }
        |> ignoreValues
    }

    public static func incrementViewOnceTooltip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.viewOnceTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.viewOnceTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func setDisplayStoryUnmuteTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.displayStoryUnmuteTooltip(), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func displayStoryUnmuteTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.displayStoryUnmuteTooltip())
        |> map { view -> Bool in
            if let _ = view.value?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
        |> take(1)
    }
    
    public static func setDisplayStoryInteractionGuide(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.displayStoryInteractionGuide(), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func displayStoryInteractionGuide(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.displayStoryInteractionGuide())
        |> map { view -> Bool in
            if let _ = view.value?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
        |> take(1)
    }
            
    public static func getMultipleReactionsSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.multipleReactionsSuggestion())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementMultipleReactionsSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.multipleReactionsSuggestion())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.multipleReactionsSuggestion(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getSavedMessagesChatsSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.savedMessagesChatsSuggestion())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementSavedMessagesChatsSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.savedMessagesChatsSuggestion())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.savedMessagesChatsSuggestion(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getVoiceMessagesPlayOnceSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.voiceMessagesPlayOnceSuggestion())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementVoiceMessagesPlayOnceSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.voiceMessagesPlayOnceSuggestion())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.voiceMessagesPlayOnceSuggestion(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getIncomingVoiceMessagePlayOnceTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.incomingVoiceMessagePlayOnceTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementIncomingVoiceMessagePlayOnceTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.incomingVoiceMessagePlayOnceTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.incomingVoiceMessagePlayOnceTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getOutgoingVoiceMessagePlayOnceTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.outgoingVoiceMessagePlayOnceTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementOutgoingVoiceMessagePlayOnceTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.outgoingVoiceMessagePlayOnceTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.outgoingVoiceMessagePlayOnceTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getVideoMessagesPlayOnceSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.videoMessagesPlayOnceSuggestion())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementVideoMessagesPlayOnceSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.videoMessagesPlayOnceSuggestion())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.videoMessagesPlayOnceSuggestion(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getIncomingVideoMessagePlayOnceTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.incomingVideoMessagePlayOnceTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementIncomingVideoMessagePlayOnceTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.incomingVideoMessagePlayOnceTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.incomingVideoMessagePlayOnceTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getOutgoingVideoMessagePlayOnceTip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.outgoingVideoMessagePlayOnceTip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementOutgoingVideoMessagePlayOnceTip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.outgoingVideoMessagePlayOnceTip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.outgoingVideoMessagePlayOnceTip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getSavedMessageTagLabelSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.savedMessageTagLabelSuggestion())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementSavedMessageTagLabelSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.savedMessageTagLabelSuggestion())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)
            
            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.savedMessageTagLabelSuggestion(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func dismissedBirthdayPremiumGiftTip(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Int32?, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.dismissedBirthdayPremiumGiftTip(peerId: peerId))
        |> map { view -> Int32? in
            if let value = view.value?.get(Kadibil.self) {
                return value.value
            } else {
                return nil
            }
        }
    }
    
    public static func incrementDismissedBirthdayPremiumGiftTip(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id, timestamp: Int32) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Kadibil(value: timestamp)) {
                transaction.setNotice(Sobolu.dismissedBirthdayPremiumGiftTip(peerId: peerId), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func displayedPeerVerification(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.displayedPeerVerification(peerId: peerId))
        |> map { view -> Bool in
            if let _ = view.value?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
    }
    
    public static func setDisplayedPeerVerification(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.displayedPeerVerification(peerId: peerId), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func dismissedPaidMessageWarningNamespace(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id) -> Ludadet<Int64?, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.dismissedPaidMessageWarning(peerId: peerId))
        |> map { view -> Int64? in
            if let counter = view.value?.get(Sekomun.self) {
                return Int64(counter.value)
            } else {
                return nil
            }
        }
    }
    
    public static func setDismissedPaidMessageWarningNamespace(accountManager: Dagotudol<Pezivosos>, peerId: Borusedu.Id, amount: Int64?) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let amount, let entry = EngineCodableEntry(Sekomun(value: Int32(amount))) {
                transaction.setNotice(Sobolu.dismissedPaidMessageWarning(peerId: peerId), entry)
            } else {
                transaction.setNotice(Sobolu.dismissedPaidMessageWarning(peerId: peerId), nil)
            }
        }
        |> ignoreValues
    }
    
    public static func setMonetizationIntroDismissed(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Never, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.monetizationIntroDismissed(), entry)
            }
        }
        |> ignoreValues
    }
    
    public static func monetizationIntroDismissed(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.noticeEntry(key: Sobolu.monetizationIntroDismissed())
        |> map { view -> Bool in
            if let _ = view.value?.get(Sizolef.self) {
                return true
            } else {
                return false
            }
        }
        |> take(1)
    }
    
    public static func getBusinessBotMessageTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.businessBotMessageTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementBusinessBotMessageTooltip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.businessBotMessageTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.businessBotMessageTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getGuestChatMessageTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.guestChatMessageTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementGuestChatMessageTooltip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.guestChatMessageTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)
            
            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.guestChatMessageTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getCaptionAboveMediaTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.captionAboveMediaTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementCaptionAboveMediaTooltip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.captionAboveMediaTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.captionAboveMediaTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getChannelSendGiftTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.channelSendGiftTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementChannelSendGiftTooltip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.channelSendGiftTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.channelSendGiftTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getChannelSuggestTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.channelSuggestTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementChannelSuggestTooltip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.channelSuggestTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.channelSuggestTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getStarGiftWearTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.starGiftWearTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementStarGiftWearTips(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.starGiftWearTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.starGiftWearTips(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getMultipleStoriesTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.multipleStoriesTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementMultipleStoriesTooltip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.multipleStoriesTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.multipleStoriesTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
        
    public static func getVoiceMessagesPauseSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.voiceMessagesPauseSuggestion())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementVoiceMessagesPauseSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.voiceMessagesPauseSuggestion())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.voiceMessagesPauseSuggestion(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getVideoMessagesPauseSuggestion(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.videoMessagesPauseSuggestion())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementVideoMessagesPauseSuggestion(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.videoMessagesPauseSuggestion())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.videoMessagesPauseSuggestion(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getVoiceMessagesResumeTrimWarning(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.voiceMessagesResumeTrimWarning())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementVoiceMessagesResumeTrimWarning(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.voiceMessagesResumeTrimWarning())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.voiceMessagesResumeTrimWarning(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getGlobalPostsSearch(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.globalPostsSearch())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementGlobalPostsSearch(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.globalPostsSearch())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.globalPostsSearch(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getGiftAuctionTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.giftAuctionTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementGiftAuctionTips(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.giftAuctionTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.giftAuctionTips(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getGiftCraftingTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.giftCraftingTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementGiftCraftingTips(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.giftCraftingTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.giftCraftingTips(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getCopyProtectionTips(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.copyProtectionTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementCopyProtectionTips(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.copyProtectionTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.copyProtectionTips(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getAITextProcessingStyleSelection(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.aiTextProcessingStyleSelectionTips())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementAITextProcessingStyleSelection(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.aiTextProcessingStyleSelectionTips())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.aiTextProcessingStyleSelectionTips(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getSavedMessagesChatListView(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.savedMessagesChatListView())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementSavedMessagesChatListView(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.savedMessagesChatListView())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)

            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.savedMessagesChatListView(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func getWalletGramTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            if let value = transaction.getNotice(Sobolu.walletGramTooltip())?.get(Sekomun.self) {
                return value.value
            } else {
                return 0
            }
        }
    }
    
    public static func incrementWalletGramTooltip(accountManager: Dagotudol<Pezivosos>, count: Int = 1) -> Ludadet<Int, Vudakuf> {
        return accountManager.transaction { transaction -> Int in
            var currentValue: Int32 = 0
            if let value = transaction.getNotice(Sobolu.walletGramTooltip())?.get(Sekomun.self) {
                currentValue = value.value
            }
            let previousValue = currentValue
            currentValue += Int32(count)
            
            if let entry = EngineCodableEntry(Sekomun(value: currentValue)) {
                transaction.setNotice(Sobolu.walletGramTooltip(), entry)
            }
            
            return Int(previousValue)
        }
    }
    
    public static func resetWalletGramTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            transaction.setNotice(Sobolu.walletGramTooltip(), nil)
        }
    }
    
    public static func getWalletCardStickersTutorial(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Bool, Vudakuf> {
        return accountManager.transaction { transaction -> Bool in
            return transaction.getNotice(Sobolu.walletCardStickersTutorial())?.get(Sizolef.self) != nil
        }
    }
    
    public static func setWalletCardStickersTutorial(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            if let entry = EngineCodableEntry(Sizolef()) {
                transaction.setNotice(Sobolu.walletCardStickersTutorial(), entry)
            }
        }
    }

    public static func getShareCreateGroupTooltip(accountManager: Dagotudol<Pezivosos>) -> Ludadet<Int32, Vudakuf> {
        return accountManager.transaction { transaction -> Int32 in
            return transaction.getNotice(Sobolu.shareCreateGroupTooltip())?.get(Sekomun.self)?.value ?? 0
        }
    }

    public static func incrementShareCreateGroupTooltip(accountManager: Dagotudol<Pezivosos>, count: Int32 = 1) -> Ludadet<Void, Vudakuf> {
        return accountManager.transaction { transaction -> Void in
            let currentValue = transaction.getNotice(Sobolu.shareCreateGroupTooltip())?.get(Sekomun.self)?.value ?? 0
            if let entry = EngineCodableEntry(Sekomun(value: currentValue + count)) {
                transaction.setNotice(Sobolu.shareCreateGroupTooltip(), entry)
            }
        }
    }
}
