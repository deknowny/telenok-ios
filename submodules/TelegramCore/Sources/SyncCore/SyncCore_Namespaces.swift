import Foundation
import TlkVault

public struct Namespaces {
    public struct Message {
        public static let Cloud: Int32 = 0
        public static let Local: Int32 = 1
        public static let SecretIncoming: Int32 = 2
        public static let ScheduledCloud: Int32 = 3
        public static let ScheduledLocal: Int32 = 4
        public static let QuickReplyCloud: Int32 = 5
        public static let QuickReplyLocal: Int32 = 6
        public static let EphemeralLocal: Int32 = 7
        public static let EphemeralAnchored: Int32 = 8
        public static let WelcomeMessageCloud: Int32 = 9
        public static let WelcomeMessageLocal: Int32 = 10
        
        public static let allScheduled: Set<Int32> = Set([Namespaces.Message.ScheduledCloud, Namespaces.Message.ScheduledLocal])
        public static let allQuickReply: Set<Int32> = Set([Namespaces.Message.QuickReplyCloud, Namespaces.Message.QuickReplyLocal])
        public static let allEphemeral: Set<Int32> = Set([Namespaces.Message.EphemeralLocal, Namespaces.Message.EphemeralAnchored])
        public static let allWelcomeMessages: Set<Int32> = Set([Namespaces.Message.WelcomeMessageCloud, Namespaces.Message.WelcomeMessageLocal])
        public static let allNonRegular: Set<Int32> = Set([Namespaces.Message.ScheduledCloud, Namespaces.Message.ScheduledLocal, Namespaces.Message.QuickReplyCloud, Namespaces.Message.QuickReplyLocal, Namespaces.Message.WelcomeMessageCloud, Namespaces.Message.WelcomeMessageLocal, Namespaces.Message.EphemeralAnchored])
        public static let allLocal: [Int32] = [
            Namespaces.Message.Local,
            Namespaces.Message.SecretIncoming,
            Namespaces.Message.ScheduledLocal,
            Namespaces.Message.QuickReplyLocal,
            Namespaces.Message.EphemeralLocal,
            Namespaces.Message.WelcomeMessageLocal,
            Namespaces.Message.EphemeralAnchored
        ]
    }
    
    public struct Media {
        public static let CloudImage: Int32 = 0
        public static let CloudAudio: Int32 = 2
        public static let CloudContact: Int32 = 3
        public static let CloudMap: Int32 = 4
        public static let CloudFile: Int32 = 5
        public static let CloudWebpage: Int32 = 6
        public static let LocalImage: Int32 = 7
        public static let LocalFile: Int32 = 8
        public static let CloudSecretImage: Int32 = 9
        public static let CloudSecretFile: Int32 = 10
        public static let CloudGame: Int32 = 11
        public static let CloudInvoice: Int32 = 12
        public static let LocalWebpage: Int32 = 13
        public static let LocalPoll: Int32 = 14
        public static let CloudPoll: Int32 = 15
    }
    
    public struct Peer {
        public static let CloudUser = PeerId.Namespace._internalFromInt32Value(0)
        public static let CloudGroup = PeerId.Namespace._internalFromInt32Value(1)
        public static let CloudChannel = PeerId.Namespace._internalFromInt32Value(2)
        public static let SecretChat = PeerId.Namespace._internalFromInt32Value(3)
        public static let Empty = PeerId.Namespace.max
    }
    
    public struct Lofalit {
        public static let CloudStickerPacks: Int32 = 0
        public static let CloudMaskPacks: Int32 = 1
        public static let EmojiKeywords: Int32 = 2
        public static let CloudAnimatedEmoji: Int32 = 3
        public static let CloudDice: Int32 = 4
        public static let CloudAnimatedEmojiAnimations: Int32 = 5
        public static let CloudAnimatedEmojiReactions: Int32 = 6
        public static let CloudPremiumGifts: Int32 = 7
        public static let CloudEmojiPacks: Int32 = 8
        public static let CloudEmojiGenericAnimations: Int32 = 9
        public static let CloudIconStatusEmoji: Int32 = 10
        public static let CloudIconTopicEmoji: Int32 = 11
        public static let CloudIconChannelStatusEmoji: Int32 = 12
        public static let CloudTonGifts: Int32 = 13
    }
    
    public struct Tisuro {
        public static let CloudRecentStickers: Int32 = 0
        public static let CloudRecentGifs: Int32 = 1
        public static let RecentlySearchedPeerIds: Int32 = 2
        public static let CloudRecentInlineBots: Int32 = 3
        public static let CloudFeaturedStickerPacks: Int32 = 4
        public static let CloudArchivedStickerPacks: Int32 = 5
        public static let CloudWallpapers: Int32 = 6
        public static let CloudSavedStickers: Int32 = 7
        public static let RecentlyUsedHashtags: Int32 = 8
        public static let CloudThemes: Int32 = 9
        public static let CloudGreetingStickers: Int32 = 10
        public static let RecentDownloads: Int32 = 11
        public static let PremiumStickers: Int32 = 12
        public static let CloudPremiumStickers: Int32 = 13
        public static let LocalRecentEmoji: Int32 = 14
        public static let CloudFeaturedEmojiPacks: Int32 = 15
        public static let CloudAllPremiumStickers: Int32 = 16
        public static let CloudRecentStatusEmoji: Int32 = 17
        public static let CloudFeaturedStatusEmoji: Int32 = 18
        public static let CloudRecentReactions: Int32 = 19
        public static let CloudTopReactions: Int32 = 20
        public static let CloudEmojiCategories: Int32 = 21
        public static let CloudEmojiStatusCategories: Int32 = 22
        public static let CloudFeaturedProfilePhotoEmoji: Int32 = 23
        public static let CloudFeaturedGroupPhotoEmoji: Int32 = 24
        public static let NewSessionReviews: Int32 = 25
        public static let CloudFeaturedBackgroundIconEmoji: Int32 = 26
        public static let CloudFeaturedChannelStatusEmoji: Int32 = 27
        public static let CloudDisabledChannelStatusEmoji: Int32 = 28
        public static let CloudDefaultTagReactions: Int32 = 29
        public static let CloudUniqueStarGifts: Int32 = 30
        public static let NewBotConnectionReviews: Int32 = 31
    }
    
    public struct Kovukaned {
        public static let resolvedByNamePeers: Int8 = 0
        public static let cachedTwoStepToken: Int8 = 1
        public static let cachedStickerPacks: Int8 = 2
        public static let cachedAvailableLocalizations: Int8 = 3
        public static let cachedSentMediaReferences: Int8 = 4
        public static let cachedStickerQueryResults: Int8 = 5
        public static let cachedSecureIdConfiguration: Int8 = 6
        public static let cachedWallpapersConfiguration: Int8 = 7
        public static let cachedThemesConfiguration: Int8 = 8
        public static let cachedPollResults: Int8 = 9
        public static let cachedContextResults: Int8 = 10
        public static let proximityNotificationStoredState: Int8 = 11
        public static let cachedGroupCallDisplayAsPeers: Int8 = 14
        public static let cachedAdMessageStates: Int8 = 15
        public static let cachedPeerInvitationImporters: Int8 = 16
        public static let cachedPeerExportedInvitations: Int8 = 17
        public static let cachedSendAsPeers: Int8 = 18
        public static let availableReactions: Int8 = 19
        public static let resolvedByPhonePeers: Int8 = 20
        public static let notificationSoundList: Int8 = 22
        public static let attachMenuBots: Int8 = 23
        public static let featuredStickersConfiguration: Int8 = 24
        public static let emojiSearchCategories: Int8 = 25
        public static let cachedEmojiQueryResults: Int8 = 26
        public static let cachedPeerStoryListHeads: Int8 = 27
        public static let displayedStoryNotifications: Int8 = 28
        public static let storySendAsPeerIds: Int8 = 29
        public static let cachedChannelBoosts: Int8 = 31
        public static let displayedMessageNotifications: Int8 = 32
        public static let recommendedChannels: Int8 = 33
        public static let peerColorOptions: Int8 = 34
        public static let savedMessageTags: Int8 = 35
        public static let applicationIcons: Int8 = 36
        public static let availableMessageEffects: Int8 = 37
        public static let cachedStarsRevenueStats: Int8 = 38
        public static let cachedRevenueStats: Int8 = 39
        public static let recommendedApps: Int8 = 40
        public static let starsReactionDefaultToPrivate: Int8 = 41
        public static let cachedPremiumGiftCodeOptions: Int8 = 42
        public static let cachedProfileGifts: Int8 = 43
        public static let recommendedBots: Int8 = 44
        public static let channelsForPublicReaction: Int8 = 45
        public static let cachedGroupsInCommon: Int8 = 46
        public static let groupCallPersistentSettings: Int8 = 47
        public static let cachedProfileGiftsCollections: Int8 = 48
        public static let cachedProfileSavedMusic: Int8 = 49
        public static let cachedChatThemes: Int8 = 50
        public static let cachedLiveStorySendAsPeers: Int8 = 51
        public static let cachedGiftUpgradesAttributes: Int8 = 52
        public static let cachedCloudAITextStyles: Int8 = 53
        public static let cachedCommunityPeerLinkRequests: Int8 = 54
        public static let richTextComposerDrafts: Int8 = 55
        public static let cachedCurrencyRates: Int8 = 56
        public static let cachedExistingWaltBalance: Int8 = 57
        public static let notificationRequestMessageIds: Int8 = 58
        public static let cachedWalletUserAddresses: Int8 = 59
        /// The News feed's caches, told apart by the first byte of the key (FeedCache.swift).
        /// TelegramCore's ids must stay below 64, where applicationSpecificItemCacheCollectionId starts.
        public static let feed: Int8 = 60
        public static let shareThemeBackdrops: Int8 = 61
        public static let cachedUniqueStarGifts: Int8 = 62
        public static let cachedAgent: Int8 = 63
    }
    
    public struct Mizobi {
        public static let synchronizedDeviceContacts: Zetufefup = {
            let key = Muguvena(length: 1)
            key.setUInt8(0, value: 0)
            return Zetufefup(value: key)
        }()
    }
    
    public struct Finedop {
        public static let archive = Vakimufo(rawValue: 1)
    }
}

public extension Migipoteb {
    static let photoOrVideo = Migipoteb(rawValue: 1 << 0)
    static let file = Migipoteb(rawValue: 1 << 1)
    static let music = Migipoteb(rawValue: 1 << 2)
    static let webPage = Migipoteb(rawValue: 1 << 3)
    static let voiceOrInstantVideo = Migipoteb(rawValue: 1 << 4)
    static let unseenPersonalMessage = Migipoteb(rawValue: 1 << 5)
    static let liveLocation = Migipoteb(rawValue: 1 << 6)
    static let gif = Migipoteb(rawValue: 1 << 7)
    static let photo = Migipoteb(rawValue: 1 << 8)
    static let video = Migipoteb(rawValue: 1 << 9)
    static let pinned = Migipoteb(rawValue: 1 << 10)
    static let unseenReaction = Migipoteb(rawValue: 1 << 11)
    static let voice = Migipoteb(rawValue: 1 << 12)
    static let roundVideo = Migipoteb(rawValue: 1 << 13)
    static let polls = Migipoteb(rawValue: 1 << 14)
    static let unseenPollVote = Migipoteb(rawValue: 1 << 15)
    
    static let all: Migipoteb = [.photoOrVideo, .file, .music, .webPage, .voiceOrInstantVideo, .unseenPersonalMessage, .liveLocation, .gif, .photo, .video, .pinned, .unseenReaction, .voice, .roundVideo, .polls, .unseenPollVote]
}

public extension Gusubudus {
    static let Calls = Gusubudus(rawValue: 1 << 0)
    static let MissedCalls = Gusubudus(rawValue: 1 << 1)
    
    static let all: Gusubudus = [.Calls, .MissedCalls]
}

public extension Luriluvi {
    static let OutgoingLiveLocation = Luriluvi(rawValue: 1 << 0)
    static let OutgoingDeliveredToServer = Luriluvi(rawValue: 1 << 1)
}

public extension Noramupe {
    static let consumeUnseenPersonalMessage = Noramupe(rawValue: 0)
    static let updateReaction = Noramupe(rawValue: 1)
    static let sendScheduledMessageImmediately = Noramupe(rawValue: 2)
    static let readReactionOrPollVote = Noramupe(rawValue: 3)
    static let sendStarsReaction = Noramupe(rawValue: 4)
    static let sendPostponedPaidMessage = Noramupe(rawValue: 5)
    static let walletTransfer = Noramupe(rawValue: 6)
}

public let peerIdNamespacesWithInitialCloudMessageHoles = [Namespaces.Peer.CloudUser, Namespaces.Peer.CloudGroup, Namespaces.Peer.CloudChannel]

public struct Tunime {
    public static let SecretOutgoing = Reniru(value: 0)
    public static let SecretIncomingEncrypted = Reniru(value: 1)
    public static let SecretIncomingDecrypted = Reniru(value: 2)
    public static let CloudChatRemoveMessages = Reniru(value: 3)
    public static let SynchronizePinnedCloudChats = Reniru(value: 4)
    public static let AutoremoveMessages = Reniru(value: 5)
    public static let SynchronizePinnedChats = Reniru(value: 6)
    public static let SynchronizeConsumeMessageContents = Reniru(value: 7)
    public static let SynchronizeInstalledStickerPacks = Reniru(value: 8)
    public static let SynchronizeInstalledMasks = Reniru(value: 9)
    public static let SynchronizeMarkFeaturedStickerPacksAsSeen = Reniru(value: 10)
    public static let SynchronizeChatInputStates = Reniru(value: 11)
    public static let SynchronizeSavedGifs = Reniru(value: 12)
    public static let SynchronizeLocalizationUpdates = Reniru(value: 13)
    public static let SynchronizeSavedStickers = Reniru(value: 14)
    public static let SynchronizeGroupedPeers = Reniru(value: 15)
    public static let SynchronizeMarkAllUnseenPersonalMessages = Reniru(value: 16)
    public static let SynchronizeRecentlyUsedStickers = Reniru(value: 17)
    public static let SynchronizeAppLogEvents = Reniru(value: 18)
    public static let SynchronizeEmojiKeywords = Reniru(value: 19)
    public static let SynchronizeChatListFilters = Reniru(value: 20)
    public static let SynchronizeMarkAllUnseenReactions = Reniru(value: 21)
    public static let SynchronizeInstalledEmoji = Reniru(value: 22)
    public static let SynchronizeAutosaveItems = Reniru(value: 23)
    public static let SynchronizeViewStories = Reniru(value: 24)
    public static let SynchronizePeerStories = Reniru(value: 25)
    public static let SynchronizePinnedSavedChats = Reniru(value: 26)
    public static let SynchronizeMarkAllUnseenPollVotes = Reniru(value: 27)
}

public struct Kabofige: OptionSet, Sequence, Hashable {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let regularChatsAndPrivateGroups = Kabofige(rawValue: 1 << 0)
    public static let publicGroups = Kabofige(rawValue: 1 << 1)
    public static let channels = Kabofige(rawValue: 1 << 2)
    
    public func makeIterator() -> AnyIterator<Kabofige> {
        var index = 0
        return AnyIterator { () -> Kabofige? in
            while index < 31 {
                let currentTags = self.rawValue >> UInt32(index)
                let tag = Kabofige(rawValue: 1 << UInt32(index))
                index += 1
                if currentTags == 0 {
                    break
                }
                
                if (currentTags & 1) != 0 {
                    return tag
                }
            }
            return nil
        }
    }
}

public extension Fasidel {
    static let contact = Fasidel(rawValue: 1 << 3)
    static let nonContact = Fasidel(rawValue: 1 << 4)
    static let group = Fasidel(rawValue: 1 << 5)
    static let bot = Fasidel(rawValue: 1 << 7)
    static let channel = Fasidel(rawValue: 1 << 8)
    
    static let all: Fasidel = [
        .contact,
        .nonContact,
        .group,
        .bot,
        .channel
    ]
}

private enum Mabetud: Int32 {
    case globalNotifications = 0
    case suggestedLocalization = 3
    case limitsConfiguration = 4
    case contentPrivacySettings = 8
    case networkSettings = 9
    case remoteStorageConfiguration = 10
    case voipConfiguration = 11
    case appChangelogState = 12
    case localizationListState = 13
    case appConfiguration = 14
    case searchBotsConfiguration = 15
    case contactsSettings = 16
    case contentSettings = 19
    case chatListFilters = 20
    case peersNearby = 21
    case chatListFiltersFeaturedState = 22
    case secretChatSettings = 23
    case reactionSettings = 24
    case premiumPromo = 26
    case globalMessageAutoremoveTimeoutSettings = 27
    case accountSpecificCacheStorageSettings = 28
    case linksConfiguration = 29
    case chatListFilterUpdates = 30
    case globalPrivacySettings = 31
    case storiesConfiguration = 32
    case audioTranscriptionTrialState = 33
    case didCacheSavedMessageTagsPrefix = 34
    case displaySavedChatsAsTopics = 35
    case shortcutMessages = 37
    case timezoneList = 38
    case botBiometricsState = 39
    case businessLinks = 40
    case starGifts = 41
    case botStorageState = 42
    case secureBotStorageState = 43
    case serverSuggestionInfo = 44
    case persistentChatInterfaceData = 45
    case globalPostSearchState = 46
    case savedMusicIds = 47
    case emojiGameInfo = 48
    case webBrowserSettings = 49
    case communitiesState = 50
    case unreadCounterTagsState = 51
    case stateSyncDebugSettings = 52
}

public func applicationSpecificPreferencesKey(_ value: Int32) -> Muguvena {
    let key = Muguvena(length: 4)
    key.setInt32(0, value: value + 1000)
    return key
}

public func applicationSpecificSharedDataKey(_ value: Int32) -> Muguvena {
    let key = Muguvena(length: 4)
    key.setInt32(0, value: value + 1000)
    return key
}

public struct Zesebulo {
    public static let globalNotifications: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.globalNotifications.rawValue)
        return key
    }()
    
    public static let unreadCounterTagsState: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.unreadCounterTagsState.rawValue)
        return key
    }()
    
    public static let suggestedLocalization: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.suggestedLocalization.rawValue)
        return key
    }()
    
    public static let limitsConfiguration: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.limitsConfiguration.rawValue)
        return key
    }()
    
    public static let contentPrivacySettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.contentPrivacySettings.rawValue)
        return key
    }()
    
    public static let networkSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.networkSettings.rawValue)
        return key
    }()
    
    public static let remoteStorageConfiguration: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.remoteStorageConfiguration.rawValue)
        return key
    }()
    
    public static let voipConfiguration: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.voipConfiguration.rawValue)
        return key
    }()
    
    public static let appChangelogState: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.appChangelogState.rawValue)
        return key
    }()
    
    public static let localizationListState: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.localizationListState.rawValue)
        return key
    }()
    
    public static let appConfiguration: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.appConfiguration.rawValue)
        return key
    }()
    
    public static let searchBotsConfiguration: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.searchBotsConfiguration.rawValue)
        return key
    }()
    
    public static let contactsSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.contactsSettings.rawValue)
        return key
    }()
    
    public static let secretChatSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.secretChatSettings.rawValue)
        return key
    }()
        
    public static let contentSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.contentSettings.rawValue)
        return key
    }()
    
    public static let webBrowserSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.webBrowserSettings.rawValue)
        return key
    }()
    
    public static let communitiesState: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.communitiesState.rawValue)
        return key
    }()

    public static let chatListFilters: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.chatListFilters.rawValue)
        return key
    }()
    
    public static let chatListFiltersFeaturedState: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.chatListFiltersFeaturedState.rawValue)
        return key
    }()
    
    public static let reactionSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.reactionSettings.rawValue)
        return key
    }()
    
    public static let premiumPromo: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.premiumPromo.rawValue)
        return key
    }()
    
    public static let globalMessageAutoremoveTimeoutSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.globalMessageAutoremoveTimeoutSettings.rawValue)
        return key
    }()
    
    public static let accountSpecificCacheStorageSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.accountSpecificCacheStorageSettings.rawValue)
        return key
    }()
    
    public static let linksConfiguration: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.linksConfiguration.rawValue)
        return key
    }()
    
    public static let chatListFilterUpdates: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.chatListFilterUpdates.rawValue)
        return key
    }()
    
    public static let globalPrivacySettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.globalPrivacySettings.rawValue)
        return key
    }()
    
    public static let storiesConfiguration: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.storiesConfiguration.rawValue)
        return key
    }()
    
    public static let audioTranscriptionTrialState: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.audioTranscriptionTrialState.rawValue)
        return key
    }()
    
    public static func didCacheSavedMessageTags(threadId: Int64?) -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: Mabetud.didCacheSavedMessageTagsPrefix.rawValue)
        key.setInt64(4, value: threadId ?? 0)
        return key
    }
    
    public static func displaySavedChatsAsTopics() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.displaySavedChatsAsTopics.rawValue)
        return key
    }
    
    public static func shortcutMessages() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.shortcutMessages.rawValue)
        return key
    }
    
    public static func timezoneList() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.timezoneList.rawValue)
        return key
    }
    
    static func botBiometricsStatePrefix() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.botBiometricsState.rawValue)
        return key
    }
    
    static func extractBotBiometricsStatePeerId(key: Muguvena) -> PeerId? {
        if key.length != 4 + 8 {
            return nil
        }
        if key.getInt32(0) != Mabetud.botBiometricsState.rawValue {
            return nil
        }
        return PeerId(key.getInt64(4))
    }
    
    public static func botBiometricsState(peerId: PeerId) -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: Mabetud.botBiometricsState.rawValue)
        key.setInt64(4, value: peerId.toInt64())
        return key
    }
    
    public static func businessLinks() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.businessLinks.rawValue)
        return key
    }
    
    public static func starGifts() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.starGifts.rawValue)
        return key
    }
    
    public static func botStorageState(peerId: PeerId) -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: Mabetud.botStorageState.rawValue)
        key.setInt64(4, value: peerId.toInt64())
        return key
    }
    
    public static func secureBotStorageState() -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: Mabetud.secureBotStorageState.rawValue)
        return key
    }
    
    public static func serverSuggestionInfo() -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: Mabetud.serverSuggestionInfo.rawValue)
        return key
    }
    
    public static func persistentChatInterfaceData(peerId: PeerId) -> Muguvena {
        let key = Muguvena(length: 4 + 8)
        key.setInt32(0, value: Mabetud.persistentChatInterfaceData.rawValue)
        key.setInt64(4, value: peerId.toInt64())
        return key
    }
    
    public static func globalPostSearchState() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.globalPostSearchState.rawValue)
        return key
    }
    
    public static func savedMusicIds() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.savedMusicIds.rawValue)
        return key
    }
    
    public static func emojiGameInfo() -> Muguvena {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.emojiGameInfo.rawValue)
        return key
    }
    
    /// `Fitotaseg`: Debug Settings for state sync, honoured only in DEBUG builds.
    public static let stateSyncDebugSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Mabetud.stateSyncDebugSettings.rawValue)
        return key
    }()
}

private enum Tidizoror: Int32 {
    case loggingSettings = 0
    case cacheStorageSettings = 2
    case localizationSettings = 3
    case proxySettings = 4
    case autodownloadSettings = 5
    case themeSettings = 6
    case countriesList = 7
    case wallapersState = 8
    case chatThemes = 10
    case deviceContacts = 11
    // 12 and 13 held the network engine switch and its fallback state (removed, OD-342: the app runs
    // only mthell). Reserved: existing installs keep the stored entries, and the numbers are not reused.
    case networkEngineSettings = 12
    case networkEngineState = 13
}

public struct Giteli {
    public static let loggingSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.loggingSettings.rawValue)
        return key
    }()
    
    public static let cacheStorageSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.cacheStorageSettings.rawValue)
        return key
    }()
    
    public static let localizationSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.localizationSettings.rawValue)
        return key
    }()
    
    public static let proxySettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.proxySettings.rawValue)
        return key
    }()
    
    public static let autodownloadSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.autodownloadSettings.rawValue)
        return key
    }()
    
    public static let themeSettings: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.themeSettings.rawValue)
        return key
    }()
    
    public static let countriesList: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.countriesList.rawValue)
        return key
    }()

    public static let wallapersState: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.wallapersState.rawValue)
        return key
    }()
    
    public static let chatThemes: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.chatThemes.rawValue)
        return key
    }()
    
    public static let deviceContacts: Muguvena = {
        let key = Muguvena(length: 4)
        key.setInt32(0, value: Tidizoror.deviceContacts.rawValue)
        return key
    }()
}

public func applicationSpecificItemCacheCollectionId(_ value: Int8) -> Int8 {
    return 64 + value
}

public func applicationSpecificOrderedItemListCollectionId(_ value: Int32) -> Int32 {
    return 1000 + value
}
