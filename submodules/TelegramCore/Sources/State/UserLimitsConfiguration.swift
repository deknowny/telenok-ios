import TlkVault
import TlkReactive

public struct Sivuren: Equatable {
    public var maxPinnedChatCount: Int32
    public var maxPinnedSavedChatCount: Int32
    public var maxArchivedPinnedChatCount: Int32
    public var maxChannelsCount: Int32
    public var maxPublicLinksCount: Int32
    public var maxSavedGifCount: Int32
    public var maxFavedStickerCount: Int32
    public var maxFoldersCount: Int32
    public var maxFolderChatsCount: Int32
    public var maxCaptionLength: Int32
    public var maxUploadFileParts: Int32
    public var maxAboutLength: Int32
    public var maxAnimatedEmojisInText: Int32
    public var maxReactionsPerMessage: Int32
    public var maxSharedFolderInviteLinks: Int32
    public var maxSharedFolderJoin: Int32
    public var maxStoryCaptionLength: Int32
    public var maxExpiringStoriesCount: Int32
    public var maxStoriesWeeklyCount: Int32
    public var maxStoriesMonthlyCount: Int32
    public var maxStoriesSuggestedReactions: Int32
    public var maxStoriesLinksCount: Int32
    public var maxGiveawayChannelsCount: Int32
    public var maxGiveawayCountriesCount: Int32
    public var maxGiveawayPeriodSeconds: Int32
    public var maxChannelRecommendationsCount: Int32
    public var maxConferenceParticipantCount: Int32
    public var maxBotsCreated: Int32
    public var maxOwnedAITextStyles: Int32
    public var maxMessageLength: Int32
    
    public static var defaultValue: Sivuren {
        return Sivuren(
            maxPinnedChatCount: 5,
            maxPinnedSavedChatCount: 5,
            maxArchivedPinnedChatCount: 100,
            maxChannelsCount: 500,
            maxPublicLinksCount: 10,
            maxSavedGifCount: 200,
            maxFavedStickerCount: 5,
            maxFoldersCount: 10,
            maxFolderChatsCount: 100,
            maxCaptionLength: 1024,
            maxUploadFileParts: 4000,
            maxAboutLength: 70,
            maxAnimatedEmojisInText: 10,
            maxReactionsPerMessage: 1,
            maxSharedFolderInviteLinks: 3,
            maxSharedFolderJoin: 2,
            maxStoryCaptionLength: 200,
            maxExpiringStoriesCount: 3,
            maxStoriesWeeklyCount: 7,
            maxStoriesMonthlyCount: 30,
            maxStoriesSuggestedReactions: 1,
            maxStoriesLinksCount: 3,
            maxGiveawayChannelsCount: 10,
            maxGiveawayCountriesCount: 10,
            maxGiveawayPeriodSeconds: 86400 * 31,
            maxChannelRecommendationsCount: 10,
            maxConferenceParticipantCount: 100,
            maxBotsCreated: 20,
            maxOwnedAITextStyles: 5,
            maxMessageLength: 4096
        )
    }

    public init(
        maxPinnedChatCount: Int32,
        maxPinnedSavedChatCount: Int32,
        maxArchivedPinnedChatCount: Int32,
        maxChannelsCount: Int32,
        maxPublicLinksCount: Int32,
        maxSavedGifCount: Int32,
        maxFavedStickerCount: Int32,
        maxFoldersCount: Int32,
        maxFolderChatsCount: Int32,
        maxCaptionLength: Int32,
        maxUploadFileParts: Int32,
        maxAboutLength: Int32,
        maxAnimatedEmojisInText: Int32,
        maxReactionsPerMessage: Int32,
        maxSharedFolderInviteLinks: Int32,
        maxSharedFolderJoin: Int32,
        maxStoryCaptionLength: Int32,
        maxExpiringStoriesCount: Int32,
        maxStoriesWeeklyCount: Int32,
        maxStoriesMonthlyCount: Int32,
        maxStoriesSuggestedReactions: Int32,
        maxStoriesLinksCount: Int32,
        maxGiveawayChannelsCount: Int32,
        maxGiveawayCountriesCount: Int32,
        maxGiveawayPeriodSeconds: Int32,
        maxChannelRecommendationsCount: Int32,
        maxConferenceParticipantCount: Int32,
        maxBotsCreated: Int32,
        maxOwnedAITextStyles: Int32,
        maxMessageLength: Int32
    ) {
        self.maxPinnedChatCount = maxPinnedChatCount
        self.maxPinnedSavedChatCount = maxPinnedSavedChatCount
        self.maxArchivedPinnedChatCount = maxArchivedPinnedChatCount
        self.maxChannelsCount = maxChannelsCount
        self.maxPublicLinksCount = maxPublicLinksCount
        self.maxSavedGifCount = maxSavedGifCount
        self.maxFavedStickerCount = maxFavedStickerCount
        self.maxFoldersCount = maxFoldersCount
        self.maxFolderChatsCount = maxFolderChatsCount
        self.maxCaptionLength = maxCaptionLength
        self.maxUploadFileParts = maxUploadFileParts
        self.maxAboutLength = maxAboutLength
        self.maxAnimatedEmojisInText = maxAnimatedEmojisInText
        self.maxReactionsPerMessage = maxReactionsPerMessage
        self.maxSharedFolderInviteLinks = maxSharedFolderInviteLinks
        self.maxSharedFolderJoin = maxSharedFolderJoin
        self.maxStoryCaptionLength = maxStoryCaptionLength
        self.maxExpiringStoriesCount = maxExpiringStoriesCount
        self.maxStoriesWeeklyCount = maxStoriesWeeklyCount
        self.maxStoriesMonthlyCount = maxStoriesMonthlyCount
        self.maxStoriesSuggestedReactions = maxStoriesSuggestedReactions
        self.maxStoriesLinksCount = maxStoriesLinksCount
        self.maxGiveawayChannelsCount = maxGiveawayChannelsCount
        self.maxGiveawayCountriesCount = maxGiveawayCountriesCount
        self.maxGiveawayPeriodSeconds = maxGiveawayPeriodSeconds
        self.maxChannelRecommendationsCount = maxChannelRecommendationsCount
        self.maxConferenceParticipantCount = maxConferenceParticipantCount
        self.maxBotsCreated = maxBotsCreated
        self.maxOwnedAITextStyles = maxOwnedAITextStyles
        self.maxMessageLength = maxMessageLength
    }
}

extension Sivuren {
    init(appConfiguration: Zesopidiv, isPremium: Bool) {
        let keySuffix = isPremium ? "_premium" : "_default"
        var defaultValue = Sivuren.defaultValue
        if isPremium {
            defaultValue.maxPinnedSavedChatCount = 100
        }
        
        func getValue(_ key: String, orElse defaultValue: Int32) -> Int32 {
            if let value = appConfiguration.data?[key + keySuffix] as? Double {
                return Int32(value)
            } else {
                return defaultValue
            }
        }
        
        func getGeneralValue(_ key: String, orElse defaultValue: Int32) -> Int32 {
            if let value = appConfiguration.data?[key] as? Double {
                return Int32(value)
            } else {
                return defaultValue
            }
        }
        
        self.maxPinnedChatCount = getValue(tlkLit("hpjl4zoywxkt7x4tzdenq22mqtlgup2n"), orElse: defaultValue.maxPinnedChatCount)
        self.maxPinnedSavedChatCount = getValue(tlkLit("7uoxqv3dw3cffwqq4gewe54iw4lylb7anxpprcv4ye"), orElse: defaultValue.maxPinnedSavedChatCount)
        self.maxArchivedPinnedChatCount = getValue(tlkLit("7gyyjhr2uonwpiqhkmrcvi4gxcqzblk452tdu47jw6ua"), orElse: defaultValue.maxArchivedPinnedChatCount)
        self.maxChannelsCount = getValue("channels_limit", orElse: defaultValue.maxChannelsCount)
        self.maxPublicLinksCount = getValue(tlkLit("o63ewgloq6xogysp2zt6mddtmyywxyyzje"), orElse: defaultValue.maxPublicLinksCount)
        self.maxSavedGifCount = getValue(tlkLit("dg6qqdtws4neo4tx6rv5xo644u"), orElse: defaultValue.maxSavedGifCount)
        self.maxFavedStickerCount = getValue(tlkLit("fth3m2w4w7kbh4e4y7inq22mqtlgup2n"), orElse: defaultValue.maxFavedStickerCount)
        self.maxFoldersCount = getValue(tlkLit("hpjl4zoywx4qnruw2lb467cmqtlgup2n"), orElse: defaultValue.maxFoldersCount)
        self.maxFolderChatsCount = getValue(tlkLit("5ikw6xtir37v3uqq7kfwgw5hxuiyvfxxnxpprcv4ye"), orElse: defaultValue.maxFolderChatsCount)
        self.maxCaptionLength = getValue(tlkLit("htnk67o6xxed7q47zda4sz2mqtlgup2n"), orElse: defaultValue.maxCaptionLength)
        self.maxUploadFileParts = getValue(tlkLit("flf3gzwww34q3tuc7haniy3wtdphkisk"), orElse: defaultValue.maxUploadFileParts)
        self.maxAboutLength = getValue(tlkLit("xtkqbmb6t2w44pq6v3motvr5dqhay"), orElse: defaultValue.maxAboutLength)
        self.maxAnimatedEmojisInText = getGeneralValue(tlkLit("4mmx2qlgr3cwjwqs46bxaxe5xiti5d7lldn45cvuzu"), orElse: defaultValue.maxAnimatedEmojisInText)
        self.maxReactionsPerMessage = getValue(tlkLit("v7ja5jr6vcxmkizgv7b5hsaldqdaa"), orElse: 1)
        self.maxSharedFolderInviteLinks = getValue(tlkLit("nbohsct5dggjcyizwqi4ymfpbrwoh5zdwavq"), orElse: isPremium ? 100 : 3)
        self.maxSharedFolderJoin = getValue(tlkLit("nbohsct5dggjctjpwaemykvpdnwoh5zdwavq"), orElse: isPremium ? 100 : 2)
        self.maxStoryCaptionLength = getValue(tlkLit("7uegcqd6w3bvvsyi46ax654uxmlyzfxmnxpprcv4ye"), orElse: defaultValue.maxStoryCaptionLength)
        self.maxExpiringStoriesCount = getValue(tlkLit("fth3a66orxbrrx4t2th5g2cmqtlgup2n"), orElse: defaultValue.maxExpiringStoriesCount)
        self.maxStoriesWeeklyCount = getValue(tlkLit("cqwnxqk6qlkhqbwzaorry53f36rockdfz7y7ztaq"), orElse: defaultValue.maxStoriesWeeklyCount)
        self.maxStoriesMonthlyCount = getValue(tlkLit("7uegcqdortjwjsaz4cne4rmxwagyhdx5nxpprcv4ye"), orElse: defaultValue.maxStoriesMonthlyCount)
        self.maxStoriesSuggestedReactions = getValue(tlkLit("u7yuwesoct7oijlbhxoymer4bdfdqrb2sc37olj5bkr6ax6k4fsis"), orElse: defaultValue.maxStoriesMonthlyCount)
        self.maxStoriesLinksCount = getGeneralValue(tlkLit("fth3a666w7kt7tuiypd6e6tbqtqgun2b"), orElse: defaultValue.maxStoriesLinksCount)
        self.maxGiveawayChannelsCount = getGeneralValue(tlkLit("nrow4g3qa6pjyyirxyb7unfpdja7zqjdxatq"), orElse: defaultValue.maxGiveawayChannelsCount)
        self.maxGiveawayCountriesCount = getGeneralValue(tlkLit("nrow4g3qa6pjyyitwujmwmfyczlpzqjdxatq"), orElse: defaultValue.maxGiveawayCountriesCount)
        self.maxGiveawayPeriodSeconds = getGeneralValue(tlkLit("scgyw4xgaa7btkysntsv2hhyw4hk7rq"), orElse: defaultValue.maxGiveawayPeriodSeconds)
        self.maxChannelRecommendationsCount = getValue(tlkLit("7qmw2xlkqtcvlxyz5kyxeqezwaly5dxxnxpprcv4ye"), orElse: defaultValue.maxChannelRecommendationsCount)
        self.maxConferenceParticipantCount = getGeneralValue(tlkLit("5ujwavdctpcvlwaz2ggxareuqefifghbnxpprcv4ye"), orElse: defaultValue.maxConferenceParticipantCount)
        self.maxBotsCreated = getValue(tlkLit("rrazuwuytd3epihf3vdbsbf4efyq"), orElse: defaultValue.maxBotsCreated)
        self.maxOwnedAITextStyles = getValue(tlkLit("54kw2xlkthhurxrd7kax6tnhvumj3b7anxpprcv4ye"), orElse: defaultValue.maxBotsCreated)
        self.maxMessageLength = getValue(tlkLit("glpky6wwwxbt7q47zda4sz2mqtlgup2n"), orElse: defaultValue.maxMessageLength)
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
