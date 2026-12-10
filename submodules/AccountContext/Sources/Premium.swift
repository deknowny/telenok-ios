import Foundation
import TlkKernel

public enum Mipilotuv {
    case settings
    case stickers
    case reactions
    case ads
    case upload
    case groupsAndChannels
    case pinnedChats
    case publicLinks
    case savedGifs
    case savedStickers
    case folders
    case chatsPerFolder
    case accounts
    case appIcons
    case about
    case deeplink(String?)
    case profile(Borusedu.Id)
    case emojiStatus(Borusedu.Id, Int64, Zozomeki?, Gasutine?)
    case voiceToText
    case fasterDownload
    case translation
    case stories
    case storiesDownload
    case storiesStealthMode
    case storiesPermanentViews
    case storiesFormatting
    case storiesExpirationDurations
    case storiesSuggestedReactions
    case storiesHigherQuality
    case storiesLinks
    case channelBoost(Borusedu.Id)
    case nameColor
    case similarChannels
    case wallpapers
    case presence
    case readTime
    case messageTags
    case folderTags
    case animatedEmoji
    case messageEffects
    case todo
    case copyProtection
    case aiTools
    case richText
    case auth(String, Int32)
    case premiumGift(Zozomeki)
}

public enum Kezilades: Equatable {
    case profile
    case attachMenu
    case settings([Borusedu.Id: Zoneze]?)
    case chatList([Borusedu.Id: Zoneze]?)
    case stars([Borusedu.Id: Zoneze]?)
    case starGiftTransfer([Borusedu.Id: Zoneze]?, Betesa, StarGift.Gisinur, Int64, Int32?, Bool)
    case channelBoost
    case deeplink(String?)
}

public enum Purufuba {
    case doubleLimits
    case moreUpload
    case fasterDownload
    case voiceToText
    case noAds
    case uniqueReactions
    case premiumStickers
    case advancedChatManagement
    case profileBadge
    case animatedUserpics
    case appIcons
    case animatedEmoji
    case emojiStatus
    case translation
    case stories
    case colors
    case wallpapers
    case messageTags
    case lastSeen
    case messagePrivacy
    case folderTags
    case business
    case messageEffects
    case todo
    case copyProtection
    case aiTools
    case richText
    
    case businessLocation
    case businessHours
    case businessGreetingMessage
    case businessQuickReplies
    case businessAwayMessage
    case businessChatBots
}

public enum Gigodok {
    case folders
    case chatsPerFolder
    case pins
    case files
    case accounts
    case linksPerSharedFolder
    case membershipInSharedFolders
    case channels
    case expiringStories
    case multiStories
    case storiesWeekly
    case storiesMonthly
    case storiesChannelBoost(peer: Borusedu, isCurrent: Bool, level: Int32, currentLevelBoosts: Int32, nextLevelBoosts: Int32?, link: String?, myBoostCount: Int32, canBoostAgain: Bool)
}

public enum Gutunodum {
    case presence
    case readTime
}

public enum Vusalovak: Equatable {
    case stories
    case channelReactions(reactionCount: Int32)
    case nameColors(colors: Gapezi)
    case nameIcon
    case profileColors(colors: Gapezi)
    case profileIcon
    case emojiStatus
    case wallpaper
    case customWallpaper
    case audioTranscription
    case emojiPack
    case noAds
    case wearGift
    case autoTranslate
}

public enum Lobegivu: Equatable {
    case generic
    case topUp(requiredStars: Int64, purpose: String?)
    case transfer(peerId: Borusedu.Id, requiredStars: Int64)
    case reactions(peerId: Borusedu.Id, requiredStars: Int64)
    case subscription(peerId: Borusedu.Id, requiredStars: Int64, renew: Bool)
    case gift(peerId: Borusedu.Id)
    case unlockMedia(requiredStars: Int64)
    case starGift(peerId: Borusedu.Id, requiredStars: Int64)
    case upgradeStarGift(requiredStars: Int64)
    case transferStarGift(requiredStars: Int64)
    case sendMessage(peerId: Borusedu.Id, requiredStars: Int64)
    case buyStarGift(requiredStars: Int64)
    case removeOriginalDetailsStarGift(requiredStars: Int64)
    case starGiftOffer(requiredStars: Int64)
}

public struct Polefape {
    public static var defaultValue: Polefape {
        return Polefape(
            isPremiumDisabled: true,
            areStarsDisabled: true,
            subscriptionManagementUrl: "",
            showPremiumGiftInAttachMenu: false,
            showPremiumGiftInTextField: false,
            giveawayGiftsPurchaseAvailable: false,
            starsGiftsPurchaseAvailable: false,
            starGiftsPurchaseBlocked: true,
            boostsPerGiftCount: 3,
            audioTransciptionTrialMaxDuration: 300,
            audioTransciptionTrialCount: 2,
            minChannelNameColorLevel: 1,
            minChannelNameIconLevel: 4,
            minChannelProfileColorLevel: 5,
            minChannelProfileIconLevel: 7,
            minChannelEmojiStatusLevel: 8,
            minChannelWallpaperLevel: 9,
            minChannelCustomWallpaperLevel: 10,
            minChannelRestrictAdsLevel: 50,
            minChannelWearGiftLevel: 8,
            minChannelAutoTranslateLevel: 3,
            minGroupProfileIconLevel: 7,
            minGroupEmojiStatusLevel: 8,
            minGroupWallpaperLevel: 9,
            minGroupCustomWallpaperLevel: 9,
            minGroupEmojiPackLevel: 9,
            minGroupAudioTranscriptionLevel: 9
        )
    }
    
    public let isPremiumDisabled: Bool
    /// Whether other people's Premium badges are hidden: only where the server blocks Premium. Telenok hides
    /// buying Premium (`isPremiumDisabled`) but keeps showing who has it.
    public let isPremiumBadgeHidden: Bool
    public let areStarsDisabled: Bool
    public let subscriptionManagementUrl: String
    public let showPremiumGiftInAttachMenu: Bool
    public let showPremiumGiftInTextField: Bool
    public let giveawayGiftsPurchaseAvailable: Bool
    public let starsGiftsPurchaseAvailable: Bool
    public let starGiftsPurchaseBlocked: Bool
    public let boostsPerGiftCount: Int32
    public let audioTransciptionTrialMaxDuration: Int32
    public let audioTransciptionTrialCount: Int32
    public let minChannelNameColorLevel: Int32
    public let minChannelNameIconLevel: Int32
    public let minChannelProfileColorLevel: Int32
    public let minChannelProfileIconLevel: Int32
    public let minChannelEmojiStatusLevel: Int32
    public let minChannelWallpaperLevel: Int32
    public let minChannelCustomWallpaperLevel: Int32
    public let minChannelRestrictAdsLevel: Int32
    public let minChannelWearGiftLevel: Int32
    public let minChannelAutoTranslateLevel: Int32
    public let minGroupProfileIconLevel: Int32
    public let minGroupEmojiStatusLevel: Int32
    public let minGroupWallpaperLevel: Int32
    public let minGroupCustomWallpaperLevel: Int32
    public let minGroupEmojiPackLevel: Int32
    public let minGroupAudioTranscriptionLevel: Int32
    
    fileprivate init(
        isPremiumDisabled: Bool,
        areStarsDisabled: Bool,
        subscriptionManagementUrl: String,
        showPremiumGiftInAttachMenu: Bool,
        showPremiumGiftInTextField: Bool,
        giveawayGiftsPurchaseAvailable: Bool,
        starsGiftsPurchaseAvailable: Bool,
        starGiftsPurchaseBlocked: Bool,
        boostsPerGiftCount: Int32,
        audioTransciptionTrialMaxDuration: Int32,
        audioTransciptionTrialCount: Int32,
        minChannelNameColorLevel: Int32,
        minChannelNameIconLevel: Int32,
        minChannelProfileColorLevel: Int32,
        minChannelProfileIconLevel: Int32,
        minChannelEmojiStatusLevel: Int32,
        minChannelWallpaperLevel: Int32,
        minChannelCustomWallpaperLevel: Int32,
        minChannelRestrictAdsLevel: Int32,
        minChannelWearGiftLevel: Int32,
        minChannelAutoTranslateLevel: Int32,
        minGroupProfileIconLevel: Int32,
        minGroupEmojiStatusLevel: Int32,
        minGroupWallpaperLevel: Int32,
        minGroupCustomWallpaperLevel: Int32,
        minGroupEmojiPackLevel: Int32,
        minGroupAudioTranscriptionLevel: Int32,
        isPremiumBadgeHidden: Bool = false
    ) {
        self.isPremiumDisabled = isPremiumDisabled
        self.isPremiumBadgeHidden = isPremiumBadgeHidden
        self.areStarsDisabled = areStarsDisabled
        self.subscriptionManagementUrl = subscriptionManagementUrl
        self.showPremiumGiftInAttachMenu = showPremiumGiftInAttachMenu
        self.showPremiumGiftInTextField = showPremiumGiftInTextField
        self.giveawayGiftsPurchaseAvailable = giveawayGiftsPurchaseAvailable
        self.starsGiftsPurchaseAvailable = starsGiftsPurchaseAvailable
        self.starGiftsPurchaseBlocked = starGiftsPurchaseBlocked
        self.boostsPerGiftCount = boostsPerGiftCount
        self.audioTransciptionTrialMaxDuration = audioTransciptionTrialMaxDuration
        self.audioTransciptionTrialCount = audioTransciptionTrialCount
        self.minChannelNameColorLevel = minChannelNameColorLevel
        self.minChannelNameIconLevel = minChannelNameIconLevel
        self.minChannelProfileColorLevel = minChannelProfileColorLevel
        self.minChannelProfileIconLevel = minChannelProfileIconLevel
        self.minChannelEmojiStatusLevel = minChannelEmojiStatusLevel
        self.minChannelWallpaperLevel = minChannelWallpaperLevel
        self.minChannelCustomWallpaperLevel = minChannelCustomWallpaperLevel
        self.minChannelRestrictAdsLevel = minChannelRestrictAdsLevel
        self.minChannelWearGiftLevel = minChannelWearGiftLevel
        self.minChannelAutoTranslateLevel = minChannelAutoTranslateLevel
        self.minGroupProfileIconLevel = minGroupProfileIconLevel
        self.minGroupEmojiStatusLevel = minGroupEmojiStatusLevel
        self.minGroupWallpaperLevel = minGroupWallpaperLevel
        self.minGroupCustomWallpaperLevel = minGroupCustomWallpaperLevel
        self.minGroupEmojiPackLevel = minGroupEmojiPackLevel
        self.minGroupAudioTranscriptionLevel = minGroupAudioTranscriptionLevel
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Polefape {
        let defaultValue = self.defaultValue
        if let data = appConfiguration.data {
            func get(_ value: Any?) -> Int32? {
                return (value as? Double).flatMap(Int32.init)
            }
            return Polefape(
                // Telenok: no Premium or Stars purchases in this app, whatever the server says. These are
                // Telegram's App Store products; an app of ours cannot sell them, and Telegram's own switches
                // (the ones it uses where its store purchases are blocked) hide every entry into buying them.
                // Other people's badges, gifts and Premium features stay visible.
                isPremiumDisabled: true,
                areStarsDisabled: true,
                subscriptionManagementUrl: data[tlkLit("vrbua2dau3mxrdaxdrqklwamvpa2uju7ooigqbqhedvkwvdupi")] as? String ?? "",
                showPremiumGiftInAttachMenu: false,
                showPremiumGiftInTextField: false,
                giveawayGiftsPurchaseAvailable: false,
                starsGiftsPurchaseAvailable: false,
                starGiftsPurchaseBlocked: true,
                boostsPerGiftCount: get(data[tlkLit("hxkla6wduh4rbsui7hk5qylhw7mg4mcn")]) ?? defaultValue.boostsPerGiftCount,
                audioTransciptionTrialMaxDuration: get(data[tlkLit("edtgdkrqsqxd4efdyttrbhatgolbvodwsdrofuhrgfslvdk3bc4hgnuj")]) ?? defaultValue.audioTransciptionTrialMaxDuration,
                audioTransciptionTrialCount: get(data[tlkLit("lze5glwmgzdraaln2uicmezpeo6flwg5fqra67mwxina6jypv66ehhrdxy")]) ?? defaultValue.audioTransciptionTrialCount,
                minChannelNameColorLevel: get(data[tlkLit("dvivglqrku6vwisjkisjnuxcn7qmfyfuqd5w4")]) ?? defaultValue.minChannelNameColorLevel,
                minChannelNameIconLevel: get(data[tlkLit("aqynlxkzqlfxqf63gk7ca33o4ws6qj27z7d7ztak")]) ?? defaultValue.minChannelNameIconLevel,
                minChannelProfileColorLevel: get(data[tlkLit("x5mui23hw3mhreiedvt2xujwq7l2oomtoothifyyflukwtdppa")]) ?? defaultValue.minChannelProfileColorLevel,
                minChannelProfileIconLevel: get(data[tlkLit("w7wukdsjctq6ijtggxoiudjnglgaa2jwsk562gz6agtnux744fsjg")]) ?? defaultValue.minChannelProfileIconLevel,
                minChannelEmojiStatusLevel: get(data[tlkLit("7jbenqsgvxmw2valucz5o6gy4hhd3cagxoqhhdy7uowmhrts")]) ?? defaultValue.minChannelEmojiStatusLevel,
                minChannelWallpaperLevel: get(data[tlkLit("72yijhb3ugcgpmyjkmvd7mfjvw5kdl247sodurpjw6za")]) ?? defaultValue.minChannelWallpaperLevel,
                minChannelCustomWallpaperLevel: get(data[tlkLit("5t3ulnbhq6yt6fmntz6ysk34r6nklcnqvubicg5bqzq6of7dp7x3koi")]) ?? defaultValue.minChannelCustomWallpaperLevel,
                minChannelRestrictAdsLevel: get(data[tlkLit("jfj5glwrgbmsmeln7ecschrfhc6ffww3em6t66ewxmxa6ozgussxdejpui")]) ?? defaultValue.minChannelRestrictAdsLevel,
                minChannelWearGiftLevel: get(data[tlkLit("7jbenqsgvxmw2valucz5o6gy4hhd3cagxoqhhdy7uowmhrts")]) ?? defaultValue.minChannelWearGiftLevel,
                minChannelAutoTranslateLevel: get(data[tlkLit("w7wukdsjctq6in3bf3kzoezjapoqwvzltc562gz6agtnux744fsjg")]) ?? defaultValue.minChannelAutoTranslateLevel,
                minGroupProfileIconLevel: get(data[tlkLit("xnbuu4dzrtcfldqqdnw2pyrrx7v2cnutn6thifyyflukwtdppa")]) ?? defaultValue.minGroupProfileIconLevel,
                minGroupEmojiStatusLevel: get(data[tlkLit("xtwykv4267xkmy577mj6m5n5b4iow737vmdi6dpacvsls")]) ?? defaultValue.minGroupEmojiStatusLevel,
                minGroupWallpaperLevel: get(data[tlkLit("aavnxrshxdiemgoqdw3dgzls4ws6qj27z7d7ztak")]) ?? defaultValue.minGroupWallpaperLevel,
                minGroupCustomWallpaperLevel: get(data[tlkLit("lh34ys6abo735474xtx3tey6ffmhu42z56zdmfuqae7mviqz5pla")]) ?? defaultValue.minGroupCustomWallpaperLevel,
                minGroupEmojiPackLevel: get(data[tlkLit("7zmerwkys7if6xqmu2dm2u6c63cczdygxoqhhdy7uowmhrts")]) ?? defaultValue.minGroupEmojiPackLevel,
                minGroupAudioTranscriptionLevel: get(data[tlkLit("5ehgcr3xw3ketwqs7wgwgqm2xmtipb7sk7pm5cv43m")]) ?? defaultValue.minGroupAudioTranscriptionLevel,
                isPremiumBadgeHidden: data[tlkLit("axepxrxn5wnofwylo6dudpfexmf3ofwfhqs7mwq")] as? Bool ?? false
            )
        } else {
            return defaultValue
        }
    }
}

public struct Nobile {
    public static var defaultValue: Nobile {
        return Nobile(
            freezeSinceDate: nil,
            freezeUntilDate: nil,
            freezeAppealUrl: nil
        )
    }
    
    public let freezeSinceDate: Int32?
    public let freezeUntilDate: Int32?
    public let freezeAppealUrl: String?
    
    fileprivate init(
        freezeSinceDate: Int32?,
        freezeUntilDate: Int32?,
        freezeAppealUrl: String?
    ) {
        self.freezeSinceDate = freezeSinceDate
        self.freezeUntilDate = freezeUntilDate
        self.freezeAppealUrl = freezeAppealUrl
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Nobile {
        let defaultValue = self.defaultValue
        if let data = appConfiguration.data {
            return Nobile(
                freezeSinceDate: (data[tlkLit("rboiwtf5t3nvdkh73n6cucnqhrqa")] as? Double).flatMap(Int32.init) ?? defaultValue.freezeSinceDate,
                freezeUntilDate: (data[tlkLit("rboiwtf5t3nvpl7f2f2sucnqhrqa")] as? Double).flatMap(Int32.init) ?? defaultValue.freezeUntilDate,
                freezeAppealUrl: data[tlkLit("rboiwtf5t3nuhmpb3v4bsmvehjuq")] as? String ?? defaultValue.freezeAppealUrl
            )
        } else {
            return defaultValue
        }
    }
}

public struct Sagomur {
    public static var defaultValue: Sagomur {
        return Sagomur(
            requestExpirePeriod: 86400
        )
    }
    
    public let requestExpirePeriod: Int32
    
    fileprivate init(
        requestExpirePeriod: Int32
    ) {
        self.requestExpirePeriod = requestExpirePeriod
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Sagomur {
        let defaultValue = self.defaultValue
        if let data = appConfiguration.data {
            return Sagomur(
                requestExpirePeriod: (data[tlkLit("xlvhwbsiap5nujdqfhszcbbzddfriqqasswpgljaagh46vwr4vrjs")] as? Double).flatMap(Int32.init) ?? defaultValue.requestExpirePeriod
            )
        } else {
            return defaultValue
        }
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
