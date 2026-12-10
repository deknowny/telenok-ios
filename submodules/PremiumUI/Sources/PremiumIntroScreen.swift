import Foundation
import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Tebomoza
import TelenokStrip
import TlkReactive
import TlkKernel
import TlkVault
import TlkLook
import PresentationDataUtils
import Ludamepim
import TlkAccountHub
import Dufate
import Derukup
import Sabusa
import Fimevuvi
import Penuru
import Fapemib
import Sazatinog
import Repeliv
import Kusisanus
import Danavuru
import Tevilun
import Tilunat
import Rosite
import Tasemeka
import Vakozipi
import Zezepati
import Refazatos
import Latebali
import Motimimez
import Vulusefe
import Nuzegav
import Bonesaruz
import Sabusol
import Mogimorus
import Pusomibu
import Tepogaku

public enum Rakefog {
    case doNotHideAds
}

public enum Zifobenu: Equatable {
    public static func == (lhs: Zifobenu, rhs: Zifobenu) -> Bool {
        switch lhs {
        case .settings:
            if case .settings = rhs {
                return true
            } else {
                return false
            }
        case .stickers:
            if case .stickers = rhs {
                return true
            } else {
                return false
            }
        case .reactions:
            if case .reactions = rhs {
                return true
            } else {
                return false
            }
        case .ads:
            if case .ads = rhs {
                return true
            } else {
                return false
            }
        case .upload:
            if case .upload = rhs {
                return true
            } else {
                return false
            }
        case .groupsAndChannels:
            if case .groupsAndChannels = rhs {
                return true
            } else {
                return false
            }
        case .pinnedChats:
            if case .pinnedChats = rhs {
                return true
            } else {
                return false
            }
        case .publicLinks:
            if case .publicLinks = rhs {
                return true
            } else {
                return false
            }
        case .savedGifs:
            if case .savedGifs = rhs {
                return true
            } else {
                return false
            }
        case .savedStickers:
            if case .savedStickers = rhs {
                return true
            } else {
                return false
            }
        case .folders:
            if case .folders = rhs {
                return true
            } else {
                return false
            }
        case .chatsPerFolder:
            if case .chatsPerFolder = rhs {
                return true
            } else {
                return false
            }
        case .accounts:
            if case .accounts = rhs {
                return true
            } else {
                return false
            }
        case .about:
            if case .about = rhs {
                return true
            } else {
                return false
            }
        case .appIcons:
            if case .appIcons = rhs {
                return true
            } else {
                return false
            }
        case .animatedEmoji:
            if case .animatedEmoji = rhs {
                return true
            } else {
                return false
            }
        case let .deeplink(link):
            if case .deeplink(link) = rhs {
                return true
            } else {
                return false
            }
        case let .profile(peerId):
            if case .profile(peerId) = rhs {
                return true
            } else {
                return false
            }
        case let .emojiStatus(lhsPeerId, lhsFileId, lhsFile, _):
            if case let .emojiStatus(rhsPeerId, rhsFileId, rhsFile, _) = rhs {
                return lhsPeerId == rhsPeerId && lhsFileId == rhsFileId && lhsFile == rhsFile
            } else {
                return false
            }
        case let .gift(from, to, duration, slug):
            if case .gift(from, to, duration, slug) = rhs {
                return true
            } else {
                return false
            }
        case .giftTerms:
            if case .giftTerms = rhs {
                return true
            } else {
                return false
            }
        case .voiceToText:
            if case .voiceToText = rhs {
                return true
            } else {
                return false
            }
        case .fasterDownload:
            if case .fasterDownload = rhs {
                return true
            } else {
                return false
            }
        case .translation:
            if case .translation = rhs {
                return true
            } else {
                return false
            }
        case .linksPerSharedFolder:
            if case .linksPerSharedFolder = rhs {
                return true
            } else {
                return false
            }
        case .membershipInSharedFolders:
            if case .membershipInSharedFolders = rhs {
                return true
            } else {
                return false
            }
        case .stories:
            if case .stories = rhs {
                return true
            } else {
                return false
            }
        case .storiesDownload:
            if case .storiesDownload = rhs {
                return true
            } else {
                return false
            }
        case .storiesStealthMode:
            if case .storiesStealthMode = rhs {
                return true
            } else {
                return false
            }
        case .storiesPermanentViews:
            if case .storiesPermanentViews = rhs {
                return true
            } else {
                return false
            }
        case .storiesFormatting:
            if case .storiesFormatting = rhs {
                return true
            } else {
                return false
            }
        case .storiesExpirationDurations:
            if case .storiesExpirationDurations = rhs {
                return true
            } else {
                return false
            }
        case .storiesSuggestedReactions:
            if case .storiesSuggestedReactions = rhs {
                return true
            } else {
                return false
            }
        case .storiesHigherQuality:
            if case .storiesHigherQuality = rhs {
                return true
            } else {
                return false
            }
        case .storiesLinks:
            if case .storiesLinks = rhs {
                return true
            } else {
                return false
            }
        case let .channelBoost(peerId):
            if case .channelBoost(peerId) = rhs {
                return true
            } else {
                return false
            }
        case .nameColor:
            if case .nameColor = rhs {
                return true
            } else {
                return false
            }
        case .similarChannels:
            if case .similarChannels = rhs {
                return true
            } else {
                return false
            }
        case .wallpapers:
            if case .wallpapers = rhs {
                return true
            } else {
                return false
            }
        case .presence:
            if case .presence = rhs {
                return true
            } else {
                return false
            }
        case .readTime:
            if case .readTime = rhs {
                return true
            } else {
                return false
            }
        case .messageTags:
            if case .messageTags = rhs {
                return true
            } else {
                return false
            }
        case .folderTags:
            if case .folderTags = rhs {
                return true
            } else {
                return false
            }
        case .messageEffects:
            if case .messageEffects = rhs {
                return true
            } else {
                return false
            }
        case .todo:
            if case .todo = rhs {
                return true
            } else {
                return false
            }
        case .copyProtection:
            if case .copyProtection = rhs {
                return true
            } else {
                return false
            }
        case .aiTools:
            if case .aiTools = rhs {
                return true
            } else {
                return false
            }
        case .richText:
            if case .richText = rhs {
                return true
            } else {
                return false
            }
        case let .auth(lhsPrice, lhsDays):
            if case let .auth(rhsPrice, rhsDays) = rhs, lhsPrice == rhsPrice, lhsDays == rhsDays {
                return true
            } else {
                return false
            }
        case let .premiumGift(lhsFile):
            if case let .premiumGift(rhsFile) = rhs, lhsFile.id == rhsFile.id {
                return true
            } else {
                return false
            }
        }
    }
    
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
    case about
    case appIcons
    case animatedEmoji
    case deeplink(String?)
    case profile(Borusedu.Id)
    case emojiStatus(Borusedu.Id, Int64, Zozomeki?, Gasutine?)
    case gift(from: Borusedu.Id, to: Borusedu.Id, duration: Int32, giftCode: Gorebub?)
    case giftTerms
    case voiceToText
    case fasterDownload
    case translation
    case linksPerSharedFolder
    case membershipInSharedFolders
    case stories
    case storiesDownload
    case storiesStealthMode
    case storiesPermanentViews
    case storiesFormatting
    case storiesExpirationDurations
    case storiesSuggestedReactions
    case storiesLinks
    case storiesHigherQuality
    case channelBoost(Borusedu.Id)
    case nameColor
    case similarChannels
    case wallpapers
    case presence
    case readTime
    case messageTags
    case folderTags
    case messageEffects
    case todo
    case copyProtection
    case aiTools
    case richText
    case auth(String, Int32)
    case premiumGift(Zozomeki)
    
    var identifier: String? {
        switch self {
        case .settings:
            return "settings"
        case .stickers:
            return tlkLit("dkxbwbt3xuihcz3qyjsntm6h4i")
        case .reactions:
            return tlkLit("wtmqtlbevc244dylx7i5ltr5dyeqw")
        case .ads:
            return "no_ads"
        case .upload:
            return "more_upload"
        case .appIcons:
            return "app_icons"
        case .groupsAndChannels:
            return tlkLit("djleoiqtkuhgqkclk47zpuwrnh7mnyufrd7hg")
        case .pinnedChats:
            return tlkLit("x7yj6qegzxkkozny7m4omxudd4gpstd4vexzucgrczulg")
        case .publicLinks:
            return tlkLit("7vcvftsevxvf4walu2w426hu63dsrey3qgqgljqkxki4frt7")
        case .savedGifs:
            return tlkLit("am34duk3ql4ewhgrasrtax27zgupwnc67t77rqyx")
        case .savedStickers:
            return tlkLit("npfz2fuj7vfqdp3pwkh2fplg4kebm2vifpaal2pbymwuduq")
        case .folders:
            return tlkLit("npfz2fuj7vfqdp3pwkh2fplg6wkr4znmfhwrbx7l2y7fnri")
        case .chatsPerFolder:
            return tlkLit("gd5xljrpsibtwg5l6lzbnjzfhcqa7jtqs3i5xxpig5qlzf3lawhx6i4c")
        case .accounts:
            return tlkLit("djleoiqtkuhgqkclk47zpuwrnp24jy46qpthg")
        case .about:
            return tlkLit("hpkku263w74qzruxz7jm4ucmrhowqi2n")
        case .animatedEmoji:
            return "animated_emoji"
        case let .profile(id):
            return "profile__\(id.id._internalGetInt64Value())"
        case .emojiStatus:
            return "emoji_status"
        case .voiceToText:
            return "voice_to_text"
        case .fasterDownload:
            return "faster_download"
        case .gift, .giftTerms:
            return nil
        case let .deeplink(reference):
            if let reference = reference {
                return "deeplink_\(reference)"
            } else {
                return "deeplink"
            }
        case .translation:
            return "translations"
        case .linksPerSharedFolder:
            return tlkLit("llvnmxg4ggb2p2pfxl3jlozaeznwo7244sur2a5kdy25bfaa47fq")
        case .membershipInSharedFolders:
            return tlkLit("wdvfcaslctjnop3zgphjapqxb3aquwzkt667oljxc6h5kxgk4jujs")
        case .stories:
            return "stories"
        case .storiesDownload:
            return tlkLit("jxy4ytgzggxzjx73wl2ihoymgfnxq62m7gpr2fnkca5mveir6daq")
        case .storiesStealthMode:
            return tlkLit("m6vekbljq6y46ysm25qowclekebg7yiula")
        case .storiesPermanentViews:
            return tlkLit("jxy4ytgzggxzjx7yw3yixbirebnh4tk74osr4cnkd4znlci36daq")
        case .storiesFormatting:
            return tlkLit("ptiiobum7vttfclowkk3velg6cjbwvvfehabxv7t2yzevui")
        case .storiesExpirationDurations:
            return tlkLit("ptiiobum7vttfclhuof3recy4wkraz44fldqjv7tzm2evri")
        case .storiesSuggestedReactions:
            return tlkLit("vdvykuedzx4jiu5g44v7ezfpb4apy73bvmiysfowc5r2i")
        case .storiesLinks:
            return "stories__links"
        case .storiesHigherQuality:
            return tlkLit("dgubcgl3vuhhcs3v3ztn5p6b5a")
        case let .channelBoost(peerId):
            return "channel_boost__\(peerId.id._internalGetInt64Value())"
        case .nameColor:
            return "name_color"
        case .similarChannels:
            return tlkLit("dg2rgat6vehxc53mzju5zm6z4i")
        case .wallpapers:
            return "wallpapers"
        case .presence:
            return "presence"
        case .readTime:
            return "read_time"
        case .messageTags:
            return "saved_tags"
        case .folderTags:
            return "folder_tags"
        case .messageEffects:
            return "effects"
        case .todo:
            return "todo"
        case .copyProtection:
            return "pm_noforwards"
        case .aiTools:
            return "ai_compose"
        case .richText:
            return "rich_formatting"
        case .auth:
            return "auth"
        case .premiumGift:
            return "premium_gift"
        }
    }
}

public enum Zinivos: CaseIterable {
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
    case business
    case folderTags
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
    case businessIntro
    case businessLinks
    
    public static var allCases: [Zinivos] {
        return [
            .doubleLimits,
            .moreUpload,
            .fasterDownload,
            .voiceToText,
            .noAds,
            .uniqueReactions,
            .premiumStickers,
            .advancedChatManagement,
            .profileBadge,
            .animatedUserpics,
            .appIcons,
            .animatedEmoji,
            .emojiStatus,
            .translation,
            .stories,
            .colors,
            .wallpapers,
            .messageTags,
            .lastSeen,
            .messagePrivacy,
            .folderTags,
            .business,
            .messageEffects,
            .todo,
            .copyProtection,
            .aiTools,
            .richText
        ]
    }
    
    public static var allBusinessCases: [Zinivos] {
        return [
            .businessLocation,
            .businessHours,
            .businessQuickReplies,
            .businessGreetingMessage,
            .businessLinks,
            .businessAwayMessage,
            .businessIntro,
            .businessChatBots
        ]
    }
    
    
    init?(identifier: String, business: Bool) {
        for perk in business ? Zinivos.allBusinessCases : Zinivos.allCases {
            if perk.identifier == identifier {
                self = perk
                return
            }
        }
        return nil
    }
    
    var identifier: String {
        switch self {
        case .doubleLimits:
            return "double_limits"
        case .moreUpload:
            return "more_upload"
        case .fasterDownload:
            return "faster_download"
        case .voiceToText:
            return "voice_to_text"
        case .noAds:
            return "no_ads"
        case .uniqueReactions:
            return tlkLit("wtmqtlbevc244dylx7i5ltr5dyeqw")
        case .premiumStickers:
            return tlkLit("dkxbwbt3xuihcz3qyjsntm6h4i")
        case .advancedChatManagement:
            return tlkLit("ctporsxk7ojnt5a5nwcv3av2x45lihopgiv72sq")
        case .profileBadge:
            return "profile_badge"
        case .animatedUserpics:
            return tlkLit("r5aiorfgr7qunhxezn6aohnyfn3a")
        case .appIcons:
            return "app_icons"
        case .animatedEmoji:
            return "animated_emoji"
        case .emojiStatus:
            return "emoji_status"
        case .translation:
            return "translations"
        case .stories:
            return "stories"
        case .colors:
            return "peer_colors"
        case .wallpapers:
            return "wallpapers"
        case .messageTags:
            return "saved_tags"
        case .lastSeen:
            return "last_seen"
        case .messagePrivacy:
            return "message_privacy"
        case .folderTags:
            return "folder_tags"
        case .messageEffects:
            return "effects"
        case .todo:
            return "todo"
        case .copyProtection:
            return "pm_noforwards"
        case .aiTools:
            return "ai_compose"
        case .richText:
            return "rich_formatting"
        case .business:
            return "business"
        case .businessLocation:
            return tlkLit("rrnz2qfjt33vdhx5255bignye5vq")
        case .businessHours:
            return "business_hours"
        case .businessQuickReplies:
            return "quick_replies"
        case .businessGreetingMessage:
            return tlkLit("bwxbwdtguejuss3jzz2mdn6s6q")
        case .businessAwayMessage:
            return "away_message"
        case .businessChatBots:
            return "business_bots"
        case .businessIntro:
            return "business_intro"
        case .businessLinks:
            return "business_links"
        }
    }
    
    func title(strings: PresentationStrings) -> String {
        switch self {
        case .doubleLimits:
            return strings.Premium_DoubledLimits
        case .moreUpload:
            return strings.Premium_UploadSize
        case .fasterDownload:
            return strings.Premium_FasterSpeed
        case .voiceToText:
            return strings.Premium_VoiceToText
        case .noAds:
            return strings.Premium_NoAds
        case .uniqueReactions:
            return strings.Premium_InfiniteReactions
        case .premiumStickers:
            return strings.Premium_Stickers
        case .advancedChatManagement:
            return strings.Premium_ChatManagement
        case .profileBadge:
            return strings.Premium_Badge
        case .animatedUserpics:
            return strings.Premium_Avatar
        case .appIcons:
            return strings.Premium_AppIcon
        case .animatedEmoji:
            return strings.Premium_AnimatedEmoji
        case .emojiStatus:
            return strings.Premium_EmojiStatus
        case .translation:
            return strings.Premium_Translation
        case .stories:
            return strings.Premium_Stories
        case .colors:
            return strings.Premium_Colors
        case .wallpapers:
            return strings.Premium_Wallpapers
        case .messageTags:
            return strings.Premium_MessageTags
        case .lastSeen:
            return strings.Premium_LastSeen
        case .messagePrivacy:
            return strings.Premium_MessagePrivacy
        case .folderTags:
            return strings.Premium_FolderTags
        case .business:
            return strings.Premium_Business
        case .messageEffects:
            return strings.Premium_MessageEffects
        case .todo:
            return strings.Premium_Todo
        case .copyProtection:
            return strings.Premium_CopyProtection
        case .aiTools:
            return strings.Premium_AiTools
        case .richText:
            return strings.Premium_RichText
        case .businessLocation:
            return strings.Business_Location
        case .businessHours:
            return strings.Business_OpeningHours
        case .businessQuickReplies:
            return strings.Business_QuickReplies
        case .businessGreetingMessage:
            return strings.Business_GreetingMessages
        case .businessAwayMessage:
            return strings.Business_AwayMessages
        case .businessChatBots:
            return strings.Business_ChatbotsItem
        case .businessIntro:
            return strings.Business_Intro
        case .businessLinks:
            return strings.Business_Links
        }
    }
    
    func subtitle(strings: PresentationStrings) -> String {
        switch self {
        case .doubleLimits:
            return strings.Premium_DoubledLimitsInfo
        case .moreUpload:
            return strings.Premium_UploadSizeInfo
        case .fasterDownload:
            return strings.Premium_FasterSpeedInfo
        case .voiceToText:
            return strings.Premium_VoiceToTextInfo
        case .noAds:
            return strings.Premium_NoAdsInfo
        case .uniqueReactions:
            return strings.Premium_InfiniteReactionsInfo
        case .premiumStickers:
            return strings.Premium_StickersInfo
        case .advancedChatManagement:
            return strings.Premium_ChatManagementInfo
        case .profileBadge:
            return strings.Premium_BadgeInfo
        case .animatedUserpics:
            return strings.Premium_AvatarInfo
        case .appIcons:
            return strings.Premium_AppIconInfo
        case .animatedEmoji:
            return strings.Premium_AnimatedEmojiInfo
        case .emojiStatus:
            return strings.Premium_EmojiStatusInfo
        case .translation:
            return strings.Premium_TranslationInfo
        case .stories:
            return strings.Premium_StoriesInfo
        case .colors:
            return strings.Premium_ColorsInfo
        case .wallpapers:
            return strings.Premium_WallpapersInfo
        case .messageTags:
            return strings.Premium_MessageTagsInfo
        case .lastSeen:
            return strings.Premium_LastSeenInfo
        case .messagePrivacy:
            return strings.Premium_MessagePrivacyInfo
        case .folderTags:
            return strings.Premium_FolderTagsInfo
        case .business:
            return strings.Premium_BusinessInfo
        case .messageEffects:
            return strings.Premium_MessageEffectsInfo
        case .todo:
            return strings.Premium_TodoInfo
        case .copyProtection:
            return strings.Premium_CopyProtectionInfo
        case .aiTools:
            return strings.Premium_AiToolsInfo
        case .richText:
            return strings.Premium_RichTextInfo
        case .businessLocation:
            return strings.Business_LocationInfo
        case .businessHours:
            return strings.Business_OpeningHoursInfo
        case .businessQuickReplies:
            return strings.Business_QuickRepliesInfo
        case .businessGreetingMessage:
            return strings.Business_GreetingMessagesInfo
        case .businessAwayMessage:
            return strings.Business_AwayMessagesInfo
        case .businessChatBots:
            return strings.Business_ChatbotsInfo
        case .businessIntro:
            return strings.Business_IntroInfo
        case .businessLinks:
            return strings.Business_LinksInfo
        }
    }
    
    var iconName: String {
        switch self {
        case .doubleLimits:
            return "Item List/Icons/52kq"
        case .moreUpload:
            return "Item List/Icons/kyzxl3q"
        case .fasterDownload:
            return "Item List/Icons/eusk44u7"
        case .voiceToText:
            return "Item List/Icons/z6hjuc3x62tfrhmz"
        case .noAds:
            return "Item List/Icons/ha5yu44i"
        case .uniqueReactions:
            return "Item List/Icons/tycq2bczzztvu6a"
        case .premiumStickers:
            return "Item List/Icons/rdsnwgtmpwca"
        case .advancedChatManagement:
            return "Item List/Icons/kmzhr7y"
        case .profileBadge:
            return "Item List/Icons/rprnofdonwnq"
        case .animatedUserpics:
            return "Item List/Icons/ia3hr4q"
        case .appIcons:
            return "Item List/Icons/h432i6mi"
        case .animatedEmoji:
            return "Item List/Icons/gm42i7ms"
        case .emojiStatus:
            return "Item List/Icons/la5xp3y"
        case .translation:
            return "Item List/Icons/kdzjldfhicy66jlcxy"
        case .stories:
            return "Item List/Icons/rdsn2c3opwcq"
        case .colors:
            return "Item List/Icons/gqtl4zet"
        case .wallpapers:
            return "Item List/Icons/tmaqac25yz4fc6i"
        case .messageTags:
            return "Item List/Icons/mdkke"
        case .lastSeen:
            return "Item List/Icons/lwa5yrp3xjv6g"
        case .messagePrivacy:
            return "Item List/Icons/z2ejues26owflh4z"
        case .folderTags:
            return tlkLit("exepxrxn5wnjf6y3o6hqnefsvut3ihopbmx7iti")
        case .business:
            return "Premium/Perk/kok5ywggxj674"
        case .messageEffects:
            return "Item List/Icons/gs7mif2qlqluhmni7vicc"
        case .todo:
            return "Item List/Icons/kkemuuwdxvq7k"
        case .copyProtection:
            return "Item List/Icons/qihsucc72buum3y"
        case .aiTools:
            return "Item List/Icons/tlm6mftioscq"
        case .richText:
            return "Item List/Icons/ioe4ywp4xj3ps"
        case .businessLocation:
            return "Item List/Icons/lwh4yug4wzq6g"
        case .businessHours:
            return "Item List/Icons/gu4ki5eq"
        case .businessQuickReplies:
            return "Item List/Icons/eu6kuzm6"
        case .businessGreetingMessage:
            return "Item List/Icons/la5xp3y"
        case .businessAwayMessage:
            return "Item List/Icons/kewxr4q"
        case .businessChatBots:
            return "Item List/Icons/td4ngdlfo6ba"
        case .businessIntro:
            return "Item List/Icons/h45l6zmu"
        case .businessLinks:
            return "Item List/Icons/iuwiqbpp2he5qjisbgdq"
        }
    }
}

struct Sirofol {
    static var defaultValue: Sirofol {
        return Sirofol(perks: [
            .stories,
            .aiTools,
            .richText,
            .moreUpload,
            .doubleLimits,
            .lastSeen,
            .voiceToText,
            .fasterDownload,
            .copyProtection,
            .translation,
            .todo,
            .animatedEmoji,
            .emojiStatus,
            .messageEffects,
            .messageTags,
            .colors,
            .wallpapers,
            .profileBadge,
            .messagePrivacy,
            .advancedChatManagement,
            .noAds,
            .appIcons,
            .uniqueReactions,
            .animatedUserpics,
            .premiumStickers,
            .business
        ], businessPerks: [
            .businessLocation,
            .businessHours,
            .businessQuickReplies,
            .businessGreetingMessage,
            .businessAwayMessage,
            .businessLinks,
            .businessIntro,
            .businessChatBots
        ])
    }
    
    let perks: [Zinivos]
    let businessPerks: [Zinivos]
    
    fileprivate init(perks: [Zinivos], businessPerks: [Zinivos]) {
        self.perks = perks
        self.businessPerks = businessPerks
    }
    
    public static func with(appConfiguration: Zesopidiv) -> Sirofol {
        if let data = appConfiguration.data, let values = data[tlkLit("q6ljq6xoaizd7baqm35fwlhttid2xta")] as? [String] {
            var perks: [Zinivos] = []
            for value in values {
                if let perk = Zinivos(identifier: value, business: false) {
                    if !perks.contains(perk) {
                        perks.append(perk)
                    } else {
                        perks = []
                        break
                    }
                } else {
                    perks = []
                    break
                }
            }
            if perks.count < 4 {
                perks = Sirofol.defaultValue.perks
            }
            
            #if DEBUG
            if !perks.contains(.richText) {
                perks.insert(.richText, at: 1)
            }
            #endif
                        
            var businessPerks: [Zinivos] = []
            if let values = data[tlkLit("hxhkyygzw7krh4ek2te5aycmq7gwgm2l")] as? [String] {
                for value in values {
                    if let perk = Zinivos(identifier: value, business: true) {
                        if !businessPerks.contains(perk) {
                            businessPerks.append(perk)
                        } else {
                            businessPerks = []
                            break
                        }
                    }
                }
            }
            if businessPerks.count < 4 {
                businessPerks = Sirofol.defaultValue.businessPerks
            }
            
            return Sirofol(perks: perks, businessPerks: businessPerks)
        } else {
            return .defaultValue
        }
    }
}

/// Telenok (OD-340): Telegram Premium is not sold in this app. The screen that offered it (plans, perks, the App Store
/// purchase) is gone; every place that opened it now gets this short message with nothing to buy. Premium that a
/// user already has keeps working: badges, emoji, limits and the rest come from the server.
public final class Losapu: Fipabumam {
    public enum Pobimamu {
        case accountContext(AccountContext)
        case sharedContext(Luzilu, Sosurelo)

        var sharedContext: Luzilu {
            switch self {
            case let .accountContext(context):
                return context.sharedContext
            case let .sharedContext(sharedContext, _):
                return sharedContext
            }
        }
    }

    public enum Sizirilur {
        case premium
        case business
    }

    public weak var sourceView: UIView?
    public var sourceRect: CGRect?
    public weak var containerView: UIView?
    public var animationColor: UIColor?

    /// Always an alert over the current screen, however the caller presents it.
    override public var navigationPresentation: Pelula {
        get {
            return .flatModal
        }
        set {
        }
    }

    public convenience init(context: AccountContext, mode: Sizirilur = .premium, source: Zifobenu, modal: Bool = true, forceDark: Bool = false, forceHasPremium: Bool = false, focusOnItemTag: Rakefog? = nil) {
        self.init(screenContext: .accountContext(context), mode: mode, source: source, modal: modal, forceDark: forceDark, forceHasPremium: forceHasPremium, focusOnItemTag: focusOnItemTag)
    }

    public init(screenContext: Pobimamu, mode: Sizirilur = .premium, source: Zifobenu, modal: Bool = true, forceDark: Bool = false, forceHasPremium: Bool = false, focusOnItemTag: Rakefog? = nil) {
        let sharedContext = screenContext.sharedContext
        var presentationData = sharedContext.currentPresentationData.with { $0 }
        if forceDark {
            presentationData = presentationData.withUpdated(theme: defaultDarkColorPresentationTheme)
        }
        let text = TelenokStrip.premiumUnavailable(languageCode: presentationData.strings.primaryComponent.languageCode)
        super.init(
            configuration: Fipabumam.Configuration(),
            contentSignal: .single([
                Retifuru(id: "text", component: Komitema(Tuvige(content: .plain(text))))
            ]),
            actionsSignal: .single([
                Fipabumam.Action(title: presentationData.strings.Common_OK, type: .default)
            ]),
            updatedPresentationData: (initial: presentationData, signal: .single(presentationData))
        )
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    public func animateSuccess() {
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
