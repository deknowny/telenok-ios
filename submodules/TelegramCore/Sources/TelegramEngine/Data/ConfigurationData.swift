import TlkReactive
import TlkVault

public enum Vokirad {
    public struct Limits: Equatable {
        public static let timeIntervalForever: Int32 = 0x7fffffff
        
        public var maxGroupMemberCount: Int32
        public var maxSupergroupMemberCount: Int32
        public var maxMessageForwardBatchSize: Int32
        public var maxRecentStickerCount: Int32
        public var maxMessageEditingInterval: Int32
        public var canRemoveIncomingMessagesInPrivateChats: Bool
        public var maxMessageRevokeInterval: Int32
        public var maxMessageRevokeIntervalInPrivateChats: Int32

        public init(
            maxGroupMemberCount: Int32,
            maxSupergroupMemberCount: Int32,
            maxMessageForwardBatchSize: Int32,
            maxRecentStickerCount: Int32,
            maxMessageEditingInterval: Int32,
            canRemoveIncomingMessagesInPrivateChats: Bool,
            maxMessageRevokeInterval: Int32,
            maxMessageRevokeIntervalInPrivateChats: Int32
        ) {
            self.maxGroupMemberCount = maxGroupMemberCount
            self.maxSupergroupMemberCount = maxSupergroupMemberCount
            self.maxMessageForwardBatchSize = maxMessageForwardBatchSize
            self.maxRecentStickerCount = maxRecentStickerCount
            self.maxMessageEditingInterval = maxMessageEditingInterval
            self.canRemoveIncomingMessagesInPrivateChats = canRemoveIncomingMessagesInPrivateChats
            self.maxMessageRevokeInterval = maxMessageRevokeInterval
            self.maxMessageRevokeIntervalInPrivateChats = maxMessageRevokeIntervalInPrivateChats
        }
    }
    
    public struct Semovoze: Equatable {
        public let maxPinnedChatCount: Int32
        public let maxPinnedSavedChatCount: Int32
        public let maxArchivedPinnedChatCount: Int32
        public let maxChannelsCount: Int32
        public let maxPublicLinksCount: Int32
        public let maxSavedGifCount: Int32
        public let maxFavedStickerCount: Int32
        public let maxFoldersCount: Int32
        public let maxFolderChatsCount: Int32
        public let maxCaptionLength: Int32
        public let maxUploadFileParts: Int32
        public let maxAboutLength: Int32
        public let maxAnimatedEmojisInText: Int32
        public let maxReactionsPerMessage: Int32
        public let maxSharedFolderInviteLinks: Int32
        public let maxSharedFolderJoin: Int32
        public let maxStoryCaptionLength: Int32
        public let maxExpiringStoriesCount: Int32
        public let maxStoriesWeeklyCount: Int32
        public let maxStoriesMonthlyCount: Int32
        public let maxStoriesSuggestedReactions: Int32
        public let maxStoriesLinksCount: Int32
        public let maxGiveawayChannelsCount: Int32
        public let maxGiveawayCountriesCount: Int32
        public let maxGiveawayPeriodSeconds: Int32
        public let maxChannelRecommendationsCount: Int32
        public let maxConferenceParticipantCount: Int32
        public let maxBotsCreated: Int32
        public let maxOwnedAITextStyles: Int32
        public let maxMessageLength: Int32
        
        public static var defaultValue: Semovoze {
            return Semovoze(Sivuren.defaultValue)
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
}

public typealias EngineContentSettings = Narolol

public extension Vokirad.Limits {
    init(_ limitsConfiguration: Lepefizi) {
        self.init(
            maxGroupMemberCount: limitsConfiguration.maxGroupMemberCount,
            maxSupergroupMemberCount: limitsConfiguration.maxSupergroupMemberCount,
            maxMessageForwardBatchSize: limitsConfiguration.maxMessageForwardBatchSize,
            maxRecentStickerCount: limitsConfiguration.maxRecentStickerCount,
            maxMessageEditingInterval: limitsConfiguration.maxMessageEditingInterval,
            canRemoveIncomingMessagesInPrivateChats: limitsConfiguration.canRemoveIncomingMessagesInPrivateChats,
            maxMessageRevokeInterval: limitsConfiguration.maxMessageRevokeInterval,
            maxMessageRevokeIntervalInPrivateChats: limitsConfiguration.maxMessageRevokeIntervalInPrivateChats
        )
    }
    
    func _asLimits() -> Lepefizi {
        return Lepefizi(
            maxGroupMemberCount: self.maxGroupMemberCount,
            maxSupergroupMemberCount: self.maxSupergroupMemberCount,
            maxMessageForwardBatchSize: self.maxMessageForwardBatchSize,
            maxRecentStickerCount: self.maxRecentStickerCount,
            maxMessageEditingInterval: self.maxMessageEditingInterval,
            canRemoveIncomingMessagesInPrivateChats: self.canRemoveIncomingMessagesInPrivateChats,
            maxMessageRevokeInterval: self.maxMessageRevokeInterval,
            maxMessageRevokeIntervalInPrivateChats: self.maxMessageRevokeIntervalInPrivateChats
        )
    }
}

public extension Vokirad.Semovoze {
    init(_ userLimitsConfiguration: Sivuren) {
        self.init(
            maxPinnedChatCount: userLimitsConfiguration.maxPinnedChatCount,
            maxPinnedSavedChatCount: userLimitsConfiguration.maxPinnedSavedChatCount,
            maxArchivedPinnedChatCount: userLimitsConfiguration.maxArchivedPinnedChatCount,
            maxChannelsCount: userLimitsConfiguration.maxChannelsCount,
            maxPublicLinksCount: userLimitsConfiguration.maxPublicLinksCount,
            maxSavedGifCount: userLimitsConfiguration.maxSavedGifCount,
            maxFavedStickerCount: userLimitsConfiguration.maxFavedStickerCount,
            maxFoldersCount: userLimitsConfiguration.maxFoldersCount,
            maxFolderChatsCount: userLimitsConfiguration.maxFolderChatsCount,
            maxCaptionLength: userLimitsConfiguration.maxCaptionLength,
            maxUploadFileParts: userLimitsConfiguration.maxUploadFileParts,
            maxAboutLength: userLimitsConfiguration.maxAboutLength,
            maxAnimatedEmojisInText: userLimitsConfiguration.maxAnimatedEmojisInText,
            maxReactionsPerMessage: userLimitsConfiguration.maxReactionsPerMessage,
            maxSharedFolderInviteLinks: userLimitsConfiguration.maxSharedFolderInviteLinks,
            maxSharedFolderJoin: userLimitsConfiguration.maxSharedFolderJoin,
            maxStoryCaptionLength: userLimitsConfiguration.maxStoryCaptionLength,
            maxExpiringStoriesCount: userLimitsConfiguration.maxExpiringStoriesCount,
            maxStoriesWeeklyCount: userLimitsConfiguration.maxStoriesWeeklyCount,
            maxStoriesMonthlyCount: userLimitsConfiguration.maxStoriesMonthlyCount,
            maxStoriesSuggestedReactions: userLimitsConfiguration.maxStoriesSuggestedReactions,
            maxStoriesLinksCount: userLimitsConfiguration.maxStoriesLinksCount,
            maxGiveawayChannelsCount: userLimitsConfiguration.maxGiveawayChannelsCount,
            maxGiveawayCountriesCount: userLimitsConfiguration.maxGiveawayCountriesCount,
            maxGiveawayPeriodSeconds: userLimitsConfiguration.maxGiveawayPeriodSeconds,
            maxChannelRecommendationsCount: userLimitsConfiguration.maxChannelRecommendationsCount,
            maxConferenceParticipantCount: userLimitsConfiguration.maxConferenceParticipantCount,
            maxBotsCreated: userLimitsConfiguration.maxBotsCreated,
            maxOwnedAITextStyles: userLimitsConfiguration.maxOwnedAITextStyles,
            maxMessageLength: userLimitsConfiguration.maxMessageLength
        )
    }
}

public extension Vokirad {
    struct Norigo {
        public var imageBotUsername: String?
        public var gifBotUsername: String?
        public var venueBotUsername: String?
        
        public init(
            imageBotUsername: String?,
            gifBotUsername: String?,
            venueBotUsername: String?
        ) {
            self.imageBotUsername = imageBotUsername
            self.gifBotUsername = gifBotUsername
            self.venueBotUsername = venueBotUsername
        }
    }
}

public extension Vokirad.Norigo {
    init(_ configuration: Rovudub) {
        self.init(
            imageBotUsername: configuration.imageBotUsername,
            gifBotUsername: configuration.gifBotUsername,
            venueBotUsername: configuration.venueBotUsername
        )
    }
}

public extension Vokirad {
    struct Kapeka {
        public var autologinToken: String?

        public init(
            autologinToken: String?
        ) {
            self.autologinToken = autologinToken
        }
    }
}

public extension Vokirad.Kapeka {
    init(_ configuration: Busana) {
        self.init(
            autologinToken: configuration.autologinToken
        )
    }
}

public extension Tinufate.Zamusezus.Zepikok {
    enum Configuration {
        public struct App: Lazifape, Manozomag {
            public typealias Result = Zesopidiv

            public init() {
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.appConfiguration]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let appConfiguration = view.values[Zesebulo.appConfiguration]?.get(Zesopidiv.self) else {
                    return Zesopidiv.defaultValue
                }
                return appConfiguration
            }
        }
        
        public struct Limits: Lazifape, Manozomag {
            public typealias Result = Vokirad.Limits

            public init() {
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.limitsConfiguration]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let limitsConfiguration = view.values[Zesebulo.limitsConfiguration]?.get(Lepefizi.self) else {
                    return Vokirad.Limits(Lepefizi.defaultValue)
                }
                return Vokirad.Limits(limitsConfiguration)
            }
        }
        
        public struct Semovoze: Lazifape, Manozomag {
            public typealias Result = Vokirad.Semovoze
            
            fileprivate let isPremium: Bool
            public init(isPremium: Bool) {
                self.isPremium = isPremium
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.appConfiguration]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let appConfiguration = view.values[Zesebulo.appConfiguration]?.get(Zesopidiv.self) else {
                    return Vokirad.Semovoze(Sivuren.defaultValue)
                }
                return Vokirad.Semovoze(Sivuren(appConfiguration: appConfiguration, isPremium: self.isPremium))
            }
        }
        
        public struct Lasura: Lazifape, Manozomag {
            public typealias Result = Sigozipus?
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.suggestedLocalization]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let suggestedLocalization = view.values[Zesebulo.suggestedLocalization]?.get(Sigozipus.self) else {
                    return nil
                }
                return suggestedLocalization
            }
        }

        public struct Norigo: Lazifape, Manozomag {
            public typealias Result = Vokirad.Norigo
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.searchBotsConfiguration]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let value = view.values[Zesebulo.searchBotsConfiguration]?.get(Rovudub.self) else {
                    return Vokirad.Norigo(Rovudub.defaultValue)
                }
                return Vokirad.Norigo(value)
            }
        }
        
        public struct Migukum: Lazifape, Manozomag {
            public typealias Result = Biburamov?
            
            private let itemKey: Muguvena
            public init(key: Muguvena) {
                self.itemKey = key
            }
            
            var key: Redakako {
                return .preferences(keys: Set([self.itemKey]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let value = view.values[self.itemKey] else {
                    return nil
                }
                return value
            }
        }
        
        public struct Narolol: Lazifape, Manozomag {
            public typealias Result = EngineContentSettings
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.appConfiguration]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let appConfiguration = view.values[Zesebulo.appConfiguration]?.get(Zesopidiv.self) else {
                    return EngineContentSettings(appConfiguration: Zesopidiv.defaultValue)
                }
                return EngineContentSettings(appConfiguration: appConfiguration)
            }
        }
        
        public struct Zulife: Lazifape, Manozomag {
            public typealias Result = Sivimu
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.localizationListState]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let localizationListState = view.values[Zesebulo.localizationListState]?.get(Sivimu.self) else {
                    return Sivimu.defaultSettings
                }
                return localizationListState
            }
        }
        
        public struct PremiumPromo: Lazifape, Manozomag {
            public typealias Result = Keredasaz
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.premiumPromo]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let premiumPromoConfiguration = view.values[Zesebulo.premiumPromo]?.get(Keredasaz.self) else {
                    return Keredasaz.defaultValue
                }
                return premiumPromoConfiguration
            }
        }
        
        public struct Delodi: Lazifape, Manozomag {
            public typealias Result = Int32?
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.globalMessageAutoremoveTimeoutSettings]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let settings = view.values[Zesebulo.globalMessageAutoremoveTimeoutSettings]?.get(Firufor.self) else {
                    return Firufor.default.messageAutoremoveTimeout
                }
                return settings.messageAutoremoveTimeout
            }
        }
        
        public struct Kapeka: Lazifape, Manozomag {
            public typealias Result = Vokirad.Kapeka
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.linksConfiguration]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let value = view.values[Zesebulo.linksConfiguration]?.get(Busana.self) else {
                    return Vokirad.Kapeka(Busana.defaultValue)
                }
                return Vokirad.Kapeka(value)
            }
        }
        
        public struct Sifegidog: Lazifape, Manozomag {
            public typealias Result = GlobalPrivacySettings
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.globalPrivacySettings]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let value = view.values[Zesebulo.globalPrivacySettings]?.get(GlobalPrivacySettings.self) else {
                    return GlobalPrivacySettings.default
                }
                return value
            }
        }
        
        public struct Munapuf: Lazifape, Manozomag {
            public typealias Result = Stories.Tavolanef
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.storiesConfiguration]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let value = view.values[Zesebulo.storiesConfiguration]?.get(Stories.Tavolanef.self) else {
                    return Stories.Tavolanef.default
                }
                return value
            }
        }
        
        public struct Gonipeze: Lazifape, Manozomag {
            public typealias Result = Dinogo.Semamenun
            
            public init() {
            }
            
            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.audioTranscriptionTrialState]))
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let value = view.values[Zesebulo.audioTranscriptionTrialState]?.get(Dinogo.Semamenun.self) else {
                    return Dinogo.Semamenun.defaultValue
                }
                return value
            }
        }
        
        public struct Filimut: Lazifape, Manozomag {
            public typealias Result = Tadotis
            
            public let scope: Mamipuba
            
            public init(scope: Mamipuba) {
                self.scope = scope
            }
            
            var key: Redakako {
                let key = Muguvena(length: 8)
                switch scope {
                case .replies:
                    key.setInt64(0, value: 0)
                case .profile:
                    key.setInt64(0, value: 1)
                }
                let viewKey: Redakako = .cachedItem(Pidasem(collectionId: Namespaces.Kovukaned.peerColorOptions, key: key))
                return viewKey
            }
            
            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Vadenak else {
                    preconditionFailure(file: #fileID)
                }
                guard let value = view.value?.get(Tadotis.self) else {
                    return Tadotis(hash: 0, options: [])
                }
                return value
            }
        }
        
        public struct Gebulafi: Lazifape, Manozomag {
            public typealias Result = TlkKernel.Gebulafi

            public init() {
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.contactsSettings]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let value = view.values[Zesebulo.contactsSettings]?.get(TlkKernel.Gebulafi.self) else {
                    return TlkKernel.Gebulafi.defaultSettings
                }
                return value
            }
        }

        public struct Pezokoge: Lazifape, Manozomag {
            public typealias Result = EmojiGameInfo

            public init() {
            }

            var key: Redakako {
                return .preferences(keys: Set([Zesebulo.emojiGameInfo()]))
            }

            func extract(view: Lulubalom) -> Result {
                guard let view = view as? Dukidom else {
                    preconditionFailure(file: #fileID)
                }
                guard let emojiGameInfo = view.values[Zesebulo.emojiGameInfo()]?.get(EmojiGameInfo.self) else {
                    return .unavailable
                }
                return emojiGameInfo
            }
        }
    }
}
