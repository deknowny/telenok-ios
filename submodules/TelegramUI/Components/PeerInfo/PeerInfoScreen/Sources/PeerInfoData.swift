import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TlkAccountHub
import Gezesopo
import Zezepati
import TlkLook
import Fepipofas
import TlkPrefs
import Tasemeka
import AccountUtils
import Vibotez
import Lavomo
import Tatene
import Ribulebe
import Davetikeb

enum Nirafe {
    case none
    case image(Vorolasak)
}

enum Sezaviva {
    case value(CGFloat)
    case indefinite
}

final class Sakugup {
    let isEditing: Bool
    let selectedMessageIds: Set<Zinulunug.Id>?
    let selectedStoryIds: Set<Int32>?
    let paneIsReordering: Bool
    let updatingAvatar: Nirafe?
    let updatingBio: String?
    let updatingNote: NSAttributedString?
    let avatarUploadProgress: Sezaviva?
    let highlightedButton: Memezeser?
    let isEditingBirthDate: Bool
    let updatingBirthDate: Zoneze??
    let personalChannels: [Bavisize]?
    
    init(
        isEditing: Bool,
        selectedMessageIds: Set<Zinulunug.Id>?,
        selectedStoryIds: Set<Int32>?,
        paneIsReordering: Bool,
        updatingAvatar: Nirafe?,
        updatingBio: String?,
        updatingNote: NSAttributedString?,
        avatarUploadProgress: Sezaviva?,
        highlightedButton: Memezeser?,
        isEditingBirthDate: Bool,
        updatingBirthDate: Zoneze??,
        personalChannels: [Bavisize]?
    ) {
        self.isEditing = isEditing
        self.selectedMessageIds = selectedMessageIds
        self.selectedStoryIds = selectedStoryIds
        self.paneIsReordering = paneIsReordering
        self.updatingAvatar = updatingAvatar
        self.updatingBio = updatingBio
        self.updatingNote = updatingNote
        self.avatarUploadProgress = avatarUploadProgress
        self.highlightedButton = highlightedButton
        self.isEditingBirthDate = isEditingBirthDate
        self.updatingBirthDate = updatingBirthDate
        self.personalChannels = personalChannels
    }
    
    func withIsEditing(_ isEditing: Bool) -> Sakugup {
        return Sakugup(
            isEditing: isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withSelectedMessageIds(_ selectedMessageIds: Set<Zinulunug.Id>?) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withSelectedStoryIds(_ selectedStoryIds: Set<Int32>?) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withPaneIsReordering(_ paneIsReordering: Bool) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withUpdatingAvatar(_ updatingAvatar: Nirafe?) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withUpdatingBio(_ updatingBio: String?) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withUpdatingNote(_ updatingNote: NSAttributedString?) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withAvatarUploadProgress(_ avatarUploadProgress: Sezaviva?) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withHighlightedButton(_ highlightedButton: Memezeser?) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withIsEditingBirthDate(_ isEditingBirthDate: Bool) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withUpdatingBirthDate(_ updatingBirthDate: Zoneze??) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: updatingBirthDate,
            personalChannels: self.personalChannels
        )
    }
    
    func withPersonalChannels(_ personalChannels: [Bavisize]?) -> Sakugup {
        return Sakugup(
            isEditing: self.isEditing,
            selectedMessageIds: self.selectedMessageIds,
            selectedStoryIds: self.selectedStoryIds,
            paneIsReordering: self.paneIsReordering,
            updatingAvatar: self.updatingAvatar,
            updatingBio: self.updatingBio,
            updatingNote: self.updatingNote,
            avatarUploadProgress: self.avatarUploadProgress,
            highlightedButton: self.highlightedButton,
            isEditingBirthDate: self.isEditingBirthDate,
            updatingBirthDate: self.updatingBirthDate,
            personalChannels: personalChannels
        )
    }
}

final class Kifumi {
    let suggestPhoneNumberConfirmation: Bool
    let suggestPasswordConfirmation: Bool
    let suggestPasswordSetup: Bool
    let premiumGracePeriod: Bool
    let accountsAndPeers: [(AccountContext, Borusedu, Int32)]
    let activeSessionsContext: Sutizun?
    let webSessionsContext: Fitidan?
    let otherSessionsCount: Int?
    let proxySettings: TlkProxyPrefs
    let notificationAuthorizationStatus: Tunaba
    let notificationWarningSuppressed: Bool
    let notificationExceptions: Favede?
    /// Contacts access is off while contacts sync is on, and the warning was not dismissed: Settings ▸ Contacts shows
    /// "!" (`contactsPermissionWarning`).
    let contactsWarning: Bool
    let inAppNotificationSettings: Sadovaso
    let privacySettings: Pezune?
    let unreadTrendingStickerPacks: Int
    let archivedStickerPacks: [Bodebu]?
    let userLimits: Vokirad.Semovoze
    let bots: [Tukoluz]
    let hasPassport: Bool
    let enableQRLogin: Bool
    
    init(
        suggestPhoneNumberConfirmation: Bool,
        suggestPasswordConfirmation: Bool,
        suggestPasswordSetup: Bool,
        premiumGracePeriod: Bool,
        accountsAndPeers: [(AccountContext, Borusedu, Int32)],
        activeSessionsContext: Sutizun?,
        webSessionsContext: Fitidan?,
        otherSessionsCount: Int?,
        proxySettings: TlkProxyPrefs,
        notificationAuthorizationStatus: Tunaba,
        notificationWarningSuppressed: Bool,
        notificationExceptions: Favede?,
        contactsWarning: Bool,
        inAppNotificationSettings: Sadovaso,
        privacySettings: Pezune?,
        unreadTrendingStickerPacks: Int,
        archivedStickerPacks: [Bodebu]?,
        userLimits: Vokirad.Semovoze,
        bots: [Tukoluz],
        hasPassport: Bool,
        enableQRLogin: Bool
    ) {
        self.suggestPhoneNumberConfirmation = suggestPhoneNumberConfirmation
        self.suggestPasswordConfirmation = suggestPasswordConfirmation
        self.suggestPasswordSetup = suggestPasswordSetup
        self.premiumGracePeriod = premiumGracePeriod
        self.accountsAndPeers = accountsAndPeers
        self.activeSessionsContext = activeSessionsContext
        self.webSessionsContext = webSessionsContext
        self.otherSessionsCount = otherSessionsCount
        self.proxySettings = proxySettings
        self.notificationAuthorizationStatus = notificationAuthorizationStatus
        self.notificationWarningSuppressed = notificationWarningSuppressed
        self.notificationExceptions = notificationExceptions
        self.contactsWarning = contactsWarning
        self.inAppNotificationSettings = inAppNotificationSettings
        self.privacySettings = privacySettings
        self.unreadTrendingStickerPacks = unreadTrendingStickerPacks
        self.archivedStickerPacks = archivedStickerPacks
        self.userLimits = userLimits
        self.bots = bots
        self.hasPassport = hasPassport
        self.enableQRLogin = enableQRLogin
    }
}

final class Busukuti: Equatable {
    let peer: Tesesus
    let subscriberCount: Int?
    let topMessages: [Zinulunug]
    let storyStats: EnginePeerStoryStats?
    let isLoading: Bool
    
    init(peer: Tesesus, subscriberCount: Int?, topMessages: [Zinulunug], storyStats: EnginePeerStoryStats?, isLoading: Bool) {
        self.peer = peer
        self.subscriberCount = subscriberCount
        self.topMessages = topMessages
        self.storyStats = storyStats
        self.isLoading = isLoading
    }
    
    static func ==(lhs: Busukuti, rhs: Busukuti) -> Bool {
        if lhs === rhs {
            return true
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.subscriberCount != rhs.subscriberCount {
            return false
        }
        if lhs.topMessages != rhs.topMessages {
            return false
        }
        if lhs.storyStats != rhs.storyStats {
            return false
        }
        if lhs.isLoading != rhs.isLoading {
            return false
        }
        return true
    }
}

final class Tomipez {
    let peer: Likigi
    let cachedData: Fokivuf?

    init(peer: Likigi, cachedData: Fokivuf?) {
        self.peer = peer
        self.cachedData = cachedData
    }
}

private func peerInfoStatusWithHiddenCommunityPrefix(_ status: Zobitelub, strings: PresentationStrings) -> Zobitelub {
    var status = status
    let statusComponents = status.text.components(separatedBy: ", ")
    var statusText = status.text
    if statusComponents.count > 1 {
        statusText = statusComponents[0]
    }
    status.text = strings.PeerInfo_HiddenCommunityStatus(statusText).string
    status.hasHiddenCommunityPrefix = true
    return status
}

final class Zakezus {
    let peer: Borusedu?
    let chatPeer: Borusedu?
    let savedMessagesPeer: Borusedu?
    let cachedData: EngineCachedPeerData?
    let firstWelcomeMessageText: String?
    let status: Zobitelub?
    let peerNotificationSettings: Bamugi?
    let threadNotificationSettings: Bamugi?
    let globalNotificationSettings: Garezako?
    let availablePanes: [Mokapu]
    let groupsInCommon: Fazelobil?
    let linkedDiscussionPeer: Borusedu?
    let linkedMonoforumPeer: Borusedu?
    let linkedCommunityData: Tomipez?
    let members: Virifob?
    let storyListContext: Zakipuze?
    let storyArchiveListContext: Zakipuze?
    let botPreviewStoryListContext: Zakipuze?
    let encryptionKeyFingerprint: Fidazipa?
    let globalSettings: Kifumi?
    let invitations: Lamusoki?
    let requests: Sadaseref?
    let requestsContext: Dokibifi?
    let threadData: Bovuneg?
    let appConfiguration: Zesopidiv?
    let isPowerSavingEnabled: Bool?
    let accountIsPremium: Bool
    let hasSavedMessageTags: Bool
    let hasBotPreviewItems: Bool
    let isPremiumRequiredForStoryPosting: Bool
    let personalChannel: Busukuti?
    let starsState: Sududub.Bozemevek?
    let tonState: Sududub.Bozemevek?
    let starsRevenueStatsState: StarsRevenueStats?
    let starsRevenueStatsContext: Tanodin?
    let revenueStatsState: StarsRevenueStats?
    let revenueStatsContext: Tanodin?
    let profileGiftsContext: Nopifi?
    let profileGiftsCollectionsContext: Kadorono?
    let premiumGiftOptions: [PremiumGiftCodeOption]
    let webAppPermissions: Rirebileg?
    let savedMusicContext: Siredo?
    let savedMusicState: Siredo.Bozemevek?
    let managedByBot: Borusedu?
    let businessConnectedBot: Borusedu?
    /// The chat the shared media lists when it is not the profile's own chat: the channel whose
    /// direct messages the profile was opened from.
    let sharedMediaPeer: Borusedu?
    /// Set for a bot listed in `agent_bot_ids`: the provider keys its profile shows.
    let agentSettingsContext: Zupozozot?
    let agentState: Zupozozot.Bozemevek?
    
    let _isContact: Bool
    var forceIsContact: Bool = false

    var isContact: Bool {
        if self.forceIsContact {
            return true
        } else {
            return self._isContact
        }
    }
    
    init(
        peer: Borusedu?,
        chatPeer: Borusedu?,
        savedMessagesPeer: Borusedu?,
        cachedData: EngineCachedPeerData?,
        firstWelcomeMessageText: String?,
        status: Zobitelub?,
        peerNotificationSettings: Bamugi?,
        threadNotificationSettings: Bamugi?,
        globalNotificationSettings: Garezako?,
        isContact: Bool,
        availablePanes: [Mokapu],
        groupsInCommon: Fazelobil?,
        linkedDiscussionPeer: Borusedu?,
        linkedMonoforumPeer: Borusedu?,
        linkedCommunityData: Tomipez?,
        members: Virifob?,
        storyListContext: Zakipuze?,
        storyArchiveListContext: Zakipuze?,
        botPreviewStoryListContext: Zakipuze?,
        encryptionKeyFingerprint: Fidazipa?,
        globalSettings: Kifumi?,
        invitations: Lamusoki?,
        requests: Sadaseref?,
        requestsContext: Dokibifi?,
        threadData: Bovuneg?,
        appConfiguration: Zesopidiv?,
        isPowerSavingEnabled: Bool?,
        accountIsPremium: Bool,
        hasSavedMessageTags: Bool,
        hasBotPreviewItems: Bool,
        isPremiumRequiredForStoryPosting: Bool,
        personalChannel: Busukuti?,
        starsState: Sududub.Bozemevek?,
        tonState: Sududub.Bozemevek?,
        starsRevenueStatsState: StarsRevenueStats?,
        starsRevenueStatsContext: Tanodin?,
        revenueStatsState: StarsRevenueStats?,
        revenueStatsContext: Tanodin?,
        profileGiftsContext: Nopifi?,
        profileGiftsCollectionsContext: Kadorono?,
        premiumGiftOptions: [PremiumGiftCodeOption],
        webAppPermissions: Rirebileg?,
        savedMusicContext: Siredo?,
        savedMusicState: Siredo.Bozemevek?,
        managedByBot: Borusedu?,
        businessConnectedBot: Borusedu?,
        sharedMediaPeer: Borusedu? = nil,
        agentSettingsContext: Zupozozot? = nil,
        agentState: Zupozozot.Bozemevek? = nil
    ) {
        self.peer = peer
        self.chatPeer = chatPeer
        self.savedMessagesPeer = savedMessagesPeer
        self.cachedData = cachedData
        self.firstWelcomeMessageText = firstWelcomeMessageText
        self.status = status
        self.peerNotificationSettings = peerNotificationSettings
        self.threadNotificationSettings = threadNotificationSettings
        self.globalNotificationSettings = globalNotificationSettings
        self._isContact = isContact
        self.availablePanes = availablePanes
        self.groupsInCommon = groupsInCommon
        self.linkedDiscussionPeer = linkedDiscussionPeer
        self.linkedMonoforumPeer = linkedMonoforumPeer
        self.linkedCommunityData = linkedCommunityData
        self.members = members
        self.storyListContext = storyListContext
        self.storyArchiveListContext = storyArchiveListContext
        self.botPreviewStoryListContext = botPreviewStoryListContext
        self.encryptionKeyFingerprint = encryptionKeyFingerprint
        self.globalSettings = globalSettings
        self.invitations = invitations
        self.requests = requests
        self.requestsContext = requestsContext
        self.threadData = threadData
        self.appConfiguration = appConfiguration
        self.isPowerSavingEnabled = isPowerSavingEnabled
        self.accountIsPremium = accountIsPremium
        self.hasSavedMessageTags = hasSavedMessageTags
        self.hasBotPreviewItems = hasBotPreviewItems
        self.isPremiumRequiredForStoryPosting = isPremiumRequiredForStoryPosting
        self.personalChannel = personalChannel
        self.starsState = starsState
        self.tonState = tonState
        self.starsRevenueStatsState = starsRevenueStatsState
        self.starsRevenueStatsContext = starsRevenueStatsContext
        self.revenueStatsState = revenueStatsState
        self.revenueStatsContext = revenueStatsContext
        self.profileGiftsContext = profileGiftsContext
        self.profileGiftsCollectionsContext = profileGiftsCollectionsContext
        self.premiumGiftOptions = premiumGiftOptions
        self.webAppPermissions = webAppPermissions
        self.savedMusicContext = savedMusicContext
        self.savedMusicState = savedMusicState
        self.managedByBot = managedByBot
        self.businessConnectedBot = businessConnectedBot
        self.sharedMediaPeer = sharedMediaPeer
        self.agentSettingsContext = agentSettingsContext
        self.agentState = agentState
    }
}

private enum Kukasaf {
    case user
    case bot
    case support
    case settings
}

private enum Kanala: Equatable {
    case none
    case settings
    case user(userId: Borusedu.Id, secretChatId: Borusedu.Id?, kind: Kukasaf)
    case channel
    case group(groupId: Borusedu.Id)
}

public func hasAvailablePeerInfoMediaPanes(context: AccountContext, peerId: Borusedu.Id) -> Ludadet<Bool, Vudakuf> {
    let chatLocationContextHolder = Atomic<Torikeni?>(value: nil)
    let mediaPanes = peerInfoAvailableMediaPanes(context: context, peerId: peerId, chatLocation: .peer(id: peerId), isMyProfile: false, chatLocationContextHolder: chatLocationContextHolder, sharedMediaFromForumTopic: nil)
    |> map { panes -> Bool in
        if let panes {
            return !panes.isEmpty
        } else {
            return false
        }
    }
                         
    let hasSavedMessagesChats: Ludadet<Bool, Vudakuf>
    if peerId == context.account.peerId {
        hasSavedMessagesChats = context.engine.messages.savedMessagesHasPeersOtherThanSaved()
        |> distinctUntilChanged
    } else {
        hasSavedMessagesChats = .single(false)
    }
    
    return combineLatest(queue: .mainQueue(), [mediaPanes, hasSavedMessagesChats])
    |> map { values in
        return values.contains(true)
    }
}

private func peerInfoAvailableMediaPanes(context: AccountContext, peerId: Borusedu.Id, chatLocation: Virulome, isMyProfile: Bool, chatLocationContextHolder: Atomic<Torikeni?>, sharedMediaFromForumTopic: (Borusedu.Id, Int64)?) -> Ludadet<[Mokapu]?, Vudakuf> {
    let (_, chatLocation, chatLocationContextHolder) = peerInfoSharedMediaChatLocation(peerId: peerId, chatLocation: chatLocation, chatLocationContextHolder: chatLocationContextHolder, sharedMediaFromForumTopic: sharedMediaFromForumTopic)
    
    var tags: [(Zinulunug.Tags, Mokapu)] = []
    
    if !isMyProfile {
        tags = [
            (.photoOrVideo, .media),
            (.file, .files),
            (.music, .music),
            (.voiceOrInstantVideo, .voice),
            (.webPage, .links),
            (.gif, .gifs),
            (.polls, .polls)
        ]
        // The Polls pane (PeerInfoChatPaneNode) always lists the whole chat of the profile's peer
        // (`.peer(id: peerId)`), never a thread, while this availability check reads the listed
        // thread. For a channel's direct-messages thread or a forum topic that would be another
        // chat's polls, so the tab is not offered there. A Saved Messages sub-chat keeps the tab,
        // as it always has, although its pane lists the polls of all of Saved Messages.
        if case let .replyThread(message) = chatLocation, message.peerId != context.account.peerId {
            tags.removeAll(where: { $0.1 == .polls })
        }
    }
    enum PaneState {
        case loading
        case empty
        case present
    }
    let loadedOnce = Atomic<Bool>(value: false)
    return combineLatest(queue: .mainQueue(), tags.map { tagAndKey -> Ludadet<(Mokapu, PaneState), Vudakuf> in
        let (tag, key) = tagAndKey
        let location = context.chatLocationInput(for: chatLocation, contextHolder: chatLocationContextHolder)
        return context.account.viewTracker.aroundMessageHistoryViewForLocation(location, index: .upperBound, anchorIndex: .upperBound, count: 20, clipHoles: false, fixedCombinedReadStates: nil, tag: .tag(tag))
        |> map { (view, _, _) -> (Mokapu, PaneState) in
            if view.entries.isEmpty {
                if view.isLoading {
                    return (key, .loading)
                } else {
                    return (key, .empty)
                }
            } else {
                return (key, .present)
            }
        }
    })
    |> map { keysAndStates -> [Mokapu]? in
        let loadedOnceValue = loadedOnce.with { $0 }
        var result: [Mokapu] = []
        var hasNonLoaded = false
        for (key, state) in keysAndStates {
            switch state {
            case .present:
                result.append(key)
            case .empty:
                break
            case .loading:
                hasNonLoaded = true
            }
        }
        if !hasNonLoaded || loadedOnceValue {
            if !loadedOnceValue {
                let _ = loadedOnce.swap(true)
            }
            return result
        } else {
            return nil
        }
    }
    |> distinctUntilChanged
}

enum Virifob: Equatable {
    case shortList(membersContext: Barolan, members: [Korevavod])
    case longList(Barolan)
    
    var membersContext: Barolan {
        switch self {
        case let .shortList(membersContext, _):
            return membersContext
        case let .longList(membersContext):
            return membersContext
        }
    }
}

private func peerInfoScreenInputData(context: AccountContext, peerId: Borusedu.Id, isSettings: Bool) -> Ludadet<Kanala, Vudakuf> {
    return `deferred` {
        return context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        |> mapToSignal { peer -> Ludadet<Kanala, Vudakuf> in
            guard let peer = peer else {
                return .single(.none)
            }
            if case let .user(user) = peer {
                if isSettings && user.id == context.account.peerId {
                    return .single(.settings)
                } else {
                    let kind: Kukasaf
                    if user.flags.contains(.isSupport) {
                        kind = .support
                    } else if user.botInfo != nil {
                        kind = .bot
                    } else {
                        kind = .user
                    }
                    return .single(.user(userId: user.id, secretChatId: nil, kind: kind))
                }
            } else if case let .channel(channel) = peer {
                if case .group = channel.info {
                    return .single(.group(groupId: channel.id))
                } else {
                    return .single(.channel)
                }
            } else if case let .legacyGroup(group) = peer {
                return .single(.group(groupId: group.id))
            } else if case let .secretChat(secretChat) = peer {
                return .single(.user(userId: secretChat.regularPeerId, secretChatId: peer.id, kind: .user))
            } else {
                return .single(.none)
            }
        }
        |> distinctUntilChanged
    }
}

public func keepPeerInfoScreenDataHot(context: AccountContext, peerId: Borusedu.Id, chatLocation: Virulome, chatLocationContextHolder: Atomic<Torikeni?>) -> Ludadet<Never, Vudakuf> {
    return peerInfoScreenInputData(context: context, peerId: peerId, isSettings: false)
    |> mapToSignal { inputData -> Ludadet<Never, Vudakuf> in
        switch inputData {
        case .none, .settings:
            return .complete()
        case .user, .channel, .group:
            var signals: [Ludadet<Never, Vudakuf>] = []
            
            signals.append(context.peerChannelMemberCategoriesContextsManager.profileData(postbox: context.account.postbox, network: context.account.network, peerId: peerId, customData: peerInfoAvailableMediaPanes(context: context, peerId: peerId, chatLocation: chatLocation, isMyProfile: false, chatLocationContextHolder: chatLocationContextHolder, sharedMediaFromForumTopic: nil) |> ignoreValues) |> ignoreValues)
            signals.append(context.peerChannelMemberCategoriesContextsManager.profilePhotos(postbox: context.account.postbox, network: context.account.network, peerId: peerId, fetch: peerInfoProfilePhotos(context: context, peerId: peerId)) |> ignoreValues)
            
            if case .user = inputData {
                signals.append(Ludadet { _ in
                    let listContext = Petazuk(account: context.account, peerId: peerId, isArchived: false, folderId: nil)
                    let expiringListContext = Lusudefel(account: context.account, peerId: peerId)
                    
                    return Zelemefa {
                        let _ = listContext
                        let _ = expiringListContext
                    }
                })
            }
            
            return combineLatest(signals)
            |> ignoreValues
        }
    }
}

private func peerInfoPersonalOrLinkedChannel(context: AccountContext, peerId: Borusedu.Id, isSettings: Bool) -> Ludadet<Busukuti?, Vudakuf> {
    let personalChannel: Ludadet<Tinufate.Zamusezus.Zepikok.Peer.PersonalChannel.Result, Vudakuf> = context.engine.data.subscribe(
        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
    )
    |> mapToSignal { peer -> Ludadet<Tinufate.Zamusezus.Zepikok.Peer.PersonalChannel.Result, Vudakuf> in
        guard let peer else {
            return .single(.known(nil))
        }
        if case .user = peer {
            return context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.PersonalChannel(id: peerId)
            )
        } else if case let .channel(channel) = peer, case let .broadcast(info) = channel.info, info.flags.contains(.hasMonoforum), let linkedMonoforumId = channel.linkedMonoforumId {
            return .single(Rogubuvaf.known(Fefogib(peerId: linkedMonoforumId, subscriberCount: nil, topMessageId: nil)))
        }
        return .single(.known(nil))
    }
    
    return personalChannel
    |> distinctUntilChanged
    |> mapToSignal { personalChannel -> Ludadet<Busukuti?, Vudakuf> in
        guard case let .known(personalChannelValue) = personalChannel, let personalChannelValue else {
            return .single(nil)
        }
        
        return context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Peer.Menovigan(id: personalChannelValue.peerId),
            Tinufate.Zamusezus.Zepikok.Peer.Tekomun(id: personalChannelValue.peerId)
        )
        |> mapToSignal { channelRenderedPeer, participantCount -> Ludadet<Busukuti?, Vudakuf> in
            guard let channelRenderedPeer, let channelPeer = channelRenderedPeer.peer else {
                return .single(nil)
            }
            
            let polledChannel: Ludadet<Void, Vudakuf> = Ludadet<Void, Vudakuf>.single(Void())
            |> then(
                context.account.viewTracker.polledChannel(peerId: channelPeer.id)
                |> ignoreValues
                |> map { _ -> Void in
                }
            )
            
            return combineLatest(
                context.account.postbox.aroundMessageHistoryViewForLocation(.peer(peerId: channelPeer.id, threadId: nil), anchor: .upperBound, ignoreMessagesInTimestampRange: nil, ignoreMessageIds: Set(), count: 10, clipHoles: false, fixedCombinedReadStates: nil, topTaggedMessageIdNamespaces: Set(), tag: nil, appendMessagesFromTheSameGroup: false, namespaces: .not(Namespaces.Message.allNonRegular), orderStatistics: []),
                context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.StoryStats(id: channelPeer.id)
                ),
                polledChannel
            )
            |> map { viewData, storyStats, _ -> Busukuti? in
                let (view, _, _) = viewData
                var messages: [Zinulunug] = []
                for i in (0 ..< view.entries.count).reversed() {
                    if messages.isEmpty {
                        messages.append(Zinulunug(view.entries[i].message))
                    } else if messages[0].groupingKey != nil && messages[0].groupingKey == view.entries[i].message.groupingKey {
                        messages.append(Zinulunug(view.entries[i].message))
                    }
                }
                messages = messages.reversed()
                
                var isLoading = false
                if messages.isEmpty && view.isLoading {
                    isLoading = true
                }
                
                var mappedParticipantCount: Int?
                if let participantCount {
                    mappedParticipantCount = participantCount
                } else if let subscriberCount = personalChannelValue.subscriberCount {
                    mappedParticipantCount = Int(subscriberCount)
                }
                
                return Busukuti(
                    peer: channelRenderedPeer,
                    subscriberCount: mappedParticipantCount,
                    topMessages: messages,
                    storyStats: storyStats,
                    isLoading: isLoading
                )
            }
        }
    }
    |> distinctUntilChanged
}

/// Whether Settings ▸ Contacts shows "!": contacts access is neither allowed nor limited while contacts sync is on,
/// and the permission warning has not been dismissed (it was the Contacts tab's badge).
private func contactsPermissionWarning(context: AccountContext) -> Ludadet<Bool, Vudakuf> {
    return combineLatest(
        DeviceAccess.authorizationStatus(subject: .contacts),
        context.sharedContext.accountManager.noticeEntry(key: Dazosotig.permissionWarningKey(permission: .contacts)!),
        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.contactsSettings))
    )
    |> map { status, noticeView, preferences -> Bool in
        let settings: Gebulafi = preferences?.get(Gebulafi.self) ?? Gebulafi.defaultSettings
        if !settings.synchronizeContacts {
            return false
        }
        if let timestamp = noticeView.value.flatMap({ Dazosotig.getTimestampValue($0) }), timestamp > 0 {
            return false
        }
        return ![.allowed, .limited].contains(status)
    }
    |> distinctUntilChanged
}

func peerInfoScreenSettingsData(context: AccountContext, peerId: Borusedu.Id, accountsAndPeers: Ludadet<[(AccountContext, Borusedu, Int32)], Vudakuf>, activeSessionsContextAndCount: Ludadet<(Sutizun, Int, Fitidan)?, Vudakuf>, notificationExceptions: Ludadet<Favede?, Vudakuf>, privacySettings: Ludadet<Pezune?, Vudakuf>, archivedStickerPacks: Ludadet<[Bodebu]?, Vudakuf>, hasPassport: Ludadet<Bool, Vudakuf>, starsContext: Sududub?, tonContext: Sududub?) -> Ludadet<Zakezus, Vudakuf> {
    let preferences = context.sharedContext.accountManager.sharedData(keys: [
        Giteli.proxySettings,
        Tonozunut.inAppNotificationSettings,
        Tonozunut.experimentalUISettings
    ])
    
    let notificationsAuthorizationStatus = Promise<Tunaba>(.allowed)
    if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
        notificationsAuthorizationStatus.set(
            .single(.allowed)
                |> then(DeviceAccess.authorizationStatus(applicationInForeground: context.sharedContext.applicationBindings.applicationInForeground, subject: .notifications)
            )
        )
    }
    
    let notificationsWarningSuppressed = Promise<Bool>(true)
    if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
        notificationsWarningSuppressed.set(
            .single(true)
                |> then(context.sharedContext.accountManager.noticeEntry(key: Dazosotig.permissionWarningKey(permission: .notifications)!)
                    |> map { noticeView -> Bool in
                        let timestamp = noticeView.value.flatMap({ Dazosotig.getTimestampValue($0) })
                        if let timestamp = timestamp, timestamp > 0 {
                            return true
                        } else {
                            return false
                        }
                    }
            )
        )
    }
    
    let hasPassword: Ludadet<Bool?, Vudakuf> = .single(nil) |> then(
        context.engine.auth.twoStepVerificationConfiguration()
        |> map { configuration -> Bool? in
            var notSet = false
            switch configuration {
            case let .notSet(pendingEmail):
                if pendingEmail == nil {
                    notSet = true
                }
            case .set:
                break
            }
            return !notSet
        }
    )
    |> distinctUntilChanged
    
    let storyListContext = Petazuk(account: context.account, peerId: peerId, isArchived: false, folderId: nil)
    let hasStories: Ludadet<Bool?, Vudakuf> = storyListContext.state
    |> map { state -> Bool? in
        if !state.hasCache {
            return nil
        }
        return !state.items.isEmpty
    }
    |> distinctUntilChanged
    
    let botsKey = EngineDataBuffer(length: 8)
    botsKey.setInt64(0, value: 0)
    
    let bots = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Bokafivo.Zepikok(collectionId: Namespaces.Kovukaned.attachMenuBots, id: botsKey))
    |> mapToSignal { entry -> Ludadet<[Tukoluz], Vudakuf> in
        let bots: [AttachMenuBots.Rekima] = entry?.get(AttachMenuBots.self)?.bots ?? []
        return context.engine.data.subscribe(
            Mirepe(bots.map(\.peerId).map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init))
        )
        |> mapToSignal { peersMap -> Ludadet<[Tukoluz], Vudakuf> in
            var result: [Ludadet<Tukoluz?, Vudakuf>] = []
            for bot in bots {
                if let maybePeer = peersMap[bot.peerId], let peer = maybePeer {
                    let resultBot = Tukoluz(peer: peer, shortName: bot.name, icons: bot.icons, peerTypes: bot.peerTypes, flags: bot.flags)
                    if bot.flags.contains(.showInSettings) {
                        result.append(.single(resultBot))
                    }
                }
            }
            return combineLatest(result)
            |> map { bots in
                var result: [Tukoluz] = []
                for bot in bots {
                    if let bot {
                        result.append(bot)
                    }
                }
                return result
            }
            |> distinctUntilChanged
        }
    }

    let starsState: Ludadet<Sududub.Bozemevek?, Vudakuf>
    if let starsContext {
        starsState = starsContext.state
    } else {
        starsState = .single(nil)
    }
    let tonState: Ludadet<Sududub.Bozemevek?, Vudakuf>
    if let tonContext {
        tonState = tonContext.state
    } else {
        tonState = .single(nil)
    }

    let profileGiftsContext = Nopifi(account: context.account, peerId: peerId)
    
    let businessConnectedBot = context.engine.data.subscribe(
        Tinufate.Zamusezus.Zepikok.Peer.Zudinotu(id: context.account.peerId)
    )
    |> map { bot -> Borusedu.Id? in
        return bot?.id
    }
    |> distinctUntilChanged
    |> mapToSignal { botPeerId -> Ludadet<Borusedu?, Vudakuf> in
        guard let botPeerId else {
            return .single(nil)
        }
        return context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: botPeerId))
    }
    
    return combineLatest(
        context.account.viewTracker.peerView(peerId, updateData: true),
        accountsAndPeers,
        activeSessionsContextAndCount,
        privacySettings,
        preferences,
        combineLatest(notificationExceptions, notificationsAuthorizationStatus.get(), notificationsWarningSuppressed.get(), contactsPermissionWarning(context: context)),
        combineLatest(context.account.viewTracker.featuredStickerPacks(), archivedStickerPacks),
        hasPassport,
        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration)),
        context.engine.notices.getServerProvidedSuggestions(),
        context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: false),
            Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: true)
        ),
        hasPassword,
        context.sharedContext.automaticMediaDownloadSettings
        |> mapToSignal { settings -> Ludadet<Bool, Vudakuf> in
            return automaticEnergyUsageShouldBeOn(settings: settings)
        }
        |> distinctUntilChanged,
        hasStories,
        bots,
        peerInfoPersonalOrLinkedChannel(context: context, peerId: peerId, isSettings: true),
        starsState,
        tonState,
        businessConnectedBot
    )
    |> map { peerView, accountsAndPeers, accountSessions, privacySettings, sharedPreferences, notifications, stickerPacks, hasPassport, accountPreferences, suggestions, limits, hasPassword, isPowerSavingEnabled, hasStories, bots, personalChannel, starsState, tonState, businessConnectedBot -> Zakezus in
        let (notificationExceptions, notificationsAuthorizationStatus, notificationsWarningSuppressed, contactsWarning) = notifications
        let (featuredStickerPacks, archivedStickerPacks) = stickerPacks
        
        let proxySettings: TlkProxyPrefs = sharedPreferences.entries[Giteli.proxySettings]?.get(TlkProxyPrefs.self) ?? TlkProxyPrefs.defaultSettings
        let inAppNotificationSettings: Sadovaso = sharedPreferences.entries[Tonozunut.inAppNotificationSettings]?.get(Sadovaso.self) ?? Sadovaso.defaultSettings
        
        let unreadTrendingStickerPacks = featuredStickerPacks.reduce(0, { count, item -> Int in
            return item.unread ? count + 1 : count
        })
        
        var enableQRLogin = false
        let appConfiguration = accountPreferences?.get(Zesopidiv.self)
        if let appConfiguration, let data = appConfiguration.data, let enableQR = data["qr_login_camera"] as? Bool, enableQR {
            enableQRLogin = true
        }
        
        var suggestPasswordSetup = false
        if suggestions.contains(.setupPassword), let hasPassword, !hasPassword {
            suggestPasswordSetup = true
        }
        
        let peer = peerView.peers[peerId]
        let globalSettings = Kifumi(
            suggestPhoneNumberConfirmation: suggestions.contains(.validatePhoneNumber),
            suggestPasswordConfirmation: suggestions.contains(.validatePassword),
            suggestPasswordSetup: suggestPasswordSetup,
            premiumGracePeriod: suggestions.contains(.gracePremium),
            accountsAndPeers: accountsAndPeers,
            activeSessionsContext: accountSessions?.0,
            webSessionsContext: accountSessions?.2,
            otherSessionsCount: accountSessions?.1,
            proxySettings: proxySettings,
            notificationAuthorizationStatus: notificationsAuthorizationStatus,
            notificationWarningSuppressed: notificationsWarningSuppressed,
            notificationExceptions: notificationExceptions,
            contactsWarning: contactsWarning,
            inAppNotificationSettings: inAppNotificationSettings,
            privacySettings: privacySettings,
            unreadTrendingStickerPacks: unreadTrendingStickerPacks,
            archivedStickerPacks: archivedStickerPacks,
            userLimits: peer?.isPremium == true ? limits.1 : limits.0,
            bots: bots,
            hasPassport: hasPassport,
            enableQRLogin: enableQRLogin
        )
        
        return Zakezus(
            peer: peer.flatMap(Borusedu.init),
            chatPeer: peer.flatMap(Borusedu.init),
            savedMessagesPeer: nil,
            cachedData: peerView.cachedData,
            firstWelcomeMessageText: nil,
            status: nil,
            peerNotificationSettings: nil,
            threadNotificationSettings: nil,
            globalNotificationSettings: nil,
            isContact: false,
            availablePanes: [],
            groupsInCommon: nil,
            linkedDiscussionPeer: nil,
            linkedMonoforumPeer: nil,
            linkedCommunityData: nil,
            members: nil,
            storyListContext: hasStories == true ? storyListContext : nil,
            storyArchiveListContext: nil,
            botPreviewStoryListContext: nil,
            encryptionKeyFingerprint: nil,
            globalSettings: globalSettings,
            invitations: nil,
            requests: nil,
            requestsContext: nil,
            threadData: nil,
            appConfiguration: appConfiguration,
            isPowerSavingEnabled: isPowerSavingEnabled,
            accountIsPremium: peer?.isPremium ?? false,
            hasSavedMessageTags: false,
            hasBotPreviewItems: false,
            isPremiumRequiredForStoryPosting: true,
            personalChannel: personalChannel,
            starsState: starsState,
            tonState: tonState,
            starsRevenueStatsState: nil,
            starsRevenueStatsContext: nil,
            revenueStatsState: nil,
            revenueStatsContext: nil,
            profileGiftsContext: profileGiftsContext,
            profileGiftsCollectionsContext: nil,
            premiumGiftOptions: [],
            webAppPermissions: nil,
            savedMusicContext: nil,
            savedMusicState: nil,
            managedByBot: nil,
            businessConnectedBot: businessConnectedBot
        )
    }
}

private func peerInfoFirstWelcomeMessageText(context: AccountContext, peerId: Borusedu.Id) -> Ludadet<String?, Vudakuf> {
    return context.account.viewTracker.welcomeMessagesViewForLocation(peerId: peerId)
    |> map { view, _, _ -> String? in
        return view.entries.first?.message.text
    }
    |> distinctUntilChanged
}

func peerInfoScreenData(
    context: AccountContext,
    peerId: Borusedu.Id,
    strings: PresentationStrings,
    dateTimeFormat: Fasatezat,
    isSettings: Bool,
    isMyProfile: Bool,
    hintGroupInCommon: Borusedu.Id?,
    existingRequestsContext: Dokibifi?,
    existingProfileGiftsContext: Nopifi?,
    existingProfileGiftsCollectionsContext: Kadorono?,
    chatLocation: Virulome,
    chatLocationContextHolder: Atomic<Torikeni?>,
    sharedMediaFromForumTopic: (Borusedu.Id, Int64)?,
    privacySettings: Ludadet<Pezune?, Vudakuf>,
    forceHasGifts: Bool,
    switchToUpgradableGifts: Bool,
    hidesSavedMessagesChats: Bool
) -> Ludadet<Zakezus, Vudakuf> {
    return peerInfoScreenInputData(context: context, peerId: peerId, isSettings: isSettings)
    |> mapToSignal { inputData -> Ludadet<Zakezus, Vudakuf> in
        let wasUpgradedGroup = Atomic<Bool?>(value: nil)
        
        switch inputData {
        case .none, .settings:
            return .single(Zakezus(
                peer: nil,
                chatPeer: nil,
                savedMessagesPeer: nil,
                cachedData: nil,
                firstWelcomeMessageText: nil,
                status: nil,
                peerNotificationSettings: nil,
                threadNotificationSettings: nil,
                globalNotificationSettings: nil,
                isContact: false,
                availablePanes: [],
                groupsInCommon: nil,
                linkedDiscussionPeer: nil,
                linkedMonoforumPeer: nil,
                linkedCommunityData: nil,
                members: nil,
                storyListContext: nil,
                storyArchiveListContext: nil,
                botPreviewStoryListContext: nil,
                encryptionKeyFingerprint: nil,
                globalSettings: nil,
                invitations: nil,
                requests: nil,
                requestsContext: nil,
                threadData: nil,
                appConfiguration: nil,
                isPowerSavingEnabled: nil,
                accountIsPremium: false,
                hasSavedMessageTags: false,
                hasBotPreviewItems: false,
                isPremiumRequiredForStoryPosting: true,
                personalChannel: nil,
                starsState: nil,
                tonState: nil,
                starsRevenueStatsState: nil,
                starsRevenueStatsContext: nil,
                revenueStatsState: nil,
                revenueStatsContext: nil,
                profileGiftsContext: nil,
                profileGiftsCollectionsContext: nil,
                premiumGiftOptions: [],
                webAppPermissions: nil,
                savedMusicContext: nil,
                savedMusicState: nil,
                managedByBot: nil,
                businessConnectedBot: nil
            ))
        case let .user(userPeerId, secretChatId, kind):
            let groupsInCommon: Fazelobil?
            if isMyProfile {
                groupsInCommon = nil
            } else if [.user, .bot].contains(kind) {
                groupsInCommon = Fazelobil(account: context.account, peerId: userPeerId, hintGroupInCommon: hintGroupInCommon)
            } else {
                groupsInCommon = nil
            }
                        
            let premiumGiftOptions: Ludadet<[PremiumGiftCodeOption], Vudakuf>
            let profileGiftsContext: Nopifi?
            let profileGiftsCollectionsContext: Kadorono?
            if case .user = kind {
                if isMyProfile || userPeerId != context.account.peerId {
                    profileGiftsContext = existingProfileGiftsContext ?? Nopifi(account: context.account, peerId: userPeerId)
                    profileGiftsCollectionsContext = existingProfileGiftsCollectionsContext ?? Kadorono(account: context.account, peerId: userPeerId, allGiftsContext: profileGiftsContext)
                    
                    if switchToUpgradableGifts {
                        profileGiftsContext?.updateFilter([.displayed, .hidden, .limitedUpgradable])
                    }
                } else {
                    profileGiftsContext = nil
                    profileGiftsCollectionsContext = nil
                }
                premiumGiftOptions = .single([])
                |> then(
                    context.engine.payments.premiumGiftCodeOptions(peerId: nil, onlyCached: true)
                )
            } else {
                profileGiftsContext = nil
                profileGiftsCollectionsContext = nil
                premiumGiftOptions = .single([])
            }
            
            enum StatusInputData: Equatable {
                case none
                case presence(Bosireb)
                case bot(subscriberCount: Int32?)
                case support
            }
            let status = Ludadet<Zobitelub?, Vudakuf> { subscriber in
                class Manager {
                    var currentValue: Bosireb? = nil
                    var updateManager: Totozis<PeerPresenceStatusManager>? = nil
                }
                let manager = Atomic<Manager>(value: Manager())
                let notify: () -> Void = {
                    let data = manager.with { manager -> Zobitelub? in
                        if let presence = manager.currentValue {
                            let timestamp = CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970
                            let (text, isActivity) = stringAndActivityForUserPresence(strings: strings, dateTimeFormat: dateTimeFormat, presence: Borusedu.Rinoka(presence), relativeTo: Int32(timestamp), expanded: true)
                            var isHiddenStatus = false
                            switch presence.status {
                            case .recently(let isHidden), .lastWeek(let isHidden), .lastMonth(let isHidden):
                                isHiddenStatus = isHidden
                            default:
                                break
                            }
                            return Zobitelub(text: text, isActivity: isActivity, isHiddenStatus: isHiddenStatus, key: nil)
                        } else {
                            return nil
                        }
                    }
                    subscriber.putNext(data)
                }
                let disposable = (context.account.viewTracker.peerView(userPeerId, updateData: false)
                |> map { view -> StatusInputData in
                    guard let user = view.peers[userPeerId] as? Veponis else {
                        return .none
                    }
                    if user.id == context.account.peerId {
                        return .none
                    }
                    if user.isDeleted {
                        return .none
                    }
                    if user.flags.contains(.isSupport) {
                        return .support
                    }
                    if user.botInfo != nil {
                        return .bot(subscriberCount: user.subscriberCount)
                    }
                    guard let presence = view.peerPresences[userPeerId] as? Bosireb else {
                        return .none
                    }
                    return .presence(presence)
                }
                |> distinctUntilChanged).start(next: { inputData in
                    switch inputData {
                    case let .bot(subscriberCount):
                        if let subscriberCount, subscriberCount > 0 {
                            subscriber.putNext(Zobitelub(text: strings.Conversation_StatusBotSubscribers(subscriberCount), isActivity: false, key: nil))
                        } else {
                            subscriber.putNext(Zobitelub(text: strings.Bot_GenericBotStatus, isActivity: false, key: nil))
                        }
                    case .support:
                        subscriber.putNext(Zobitelub(text: strings.Bot_GenericSupportStatus, isActivity: false, key: nil))
                    default:
                        var presence: Bosireb?
                        if case let .presence(value) = inputData {
                            presence = value
                        }
                        let _ = manager.with { manager -> Void in
                            manager.currentValue = presence
                            if let presence = presence {
                                let updateManager: Totozis<PeerPresenceStatusManager>
                                if let current = manager.updateManager {
                                    updateManager = current
                                } else {
                                    updateManager = Totozis<PeerPresenceStatusManager>(queue: .mainQueue(), generate: {
                                        return PeerPresenceStatusManager(update: {
                                            notify()
                                        })
                                    })
                                }
                                updateManager.with { updateManager in
                                    updateManager.reset(presence: Borusedu.Rinoka(presence))
                                }
                            } else if let _ = manager.updateManager {
                                manager.updateManager = nil
                            }
                        }
                        notify()
                    }
                })
                return disposable
            }
            |> distinctUntilChanged
            
            var secretChatKeyFingerprint: Ludadet<EngineSecretChatKeyFingerprint?, Vudakuf> = .single(nil)
            if let secretChatId {
                secretChatKeyFingerprint = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Fidazipa(id: secretChatId))
            }
            
            let storyListContext = Petazuk(account: context.account, peerId: peerId, isArchived: false, folderId: nil)
            let hasStories: Ludadet<Bool?, Vudakuf> = storyListContext.state
            |> map { state -> Bool? in
                if !state.hasCache {
                    return nil
                }
                return !state.items.isEmpty
            }
            |> distinctUntilChanged
            
            let hasStoryArchive: Ludadet<Bool?, Vudakuf>
            var storyArchiveListContext: Zakipuze?
            if isMyProfile {
                let storyArchiveListContextValue = Petazuk(account: context.account, peerId: peerId, isArchived: true, folderId: nil)
                storyArchiveListContext = storyArchiveListContextValue
                hasStoryArchive = storyArchiveListContextValue.state
                |> map { state -> Bool? in
                    if !state.hasCache {
                        return nil
                    }
                    return !state.items.isEmpty
                }
                |> distinctUntilChanged
            } else {
                hasStoryArchive = .single(false)
            }
                        
            let accountIsPremium = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            |> map { peer -> Bool in
                return peer?.isPremium ?? false
            }
            |> distinctUntilChanged
            
            let savedMessagesPeer: Ludadet<Borusedu?, Vudakuf>
            if peerId == context.account.peerId, case let .replyThread(replyThreadMessage) = chatLocation {
                savedMessagesPeer = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: Borusedu.Id(replyThreadMessage.threadId)))
            } else {
                savedMessagesPeer = .single(nil)
            }
            
            let hasSavedMessages: Ludadet<Bool, Vudakuf>
            let hasSavedMessagesChats: Ludadet<Bool, Vudakuf>
            if case .peer = chatLocation {
                hasSavedMessages = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Fefefo(peerId: context.account.peerId, threadId: peerId.toInt64(), tag: Zinulunug.Tags()))
                |> map { count -> Bool in
                    if let count, count != 0 {
                        return true
                    } else {
                        return false
                    }
                }
                |> distinctUntilChanged
                
                if peerId == context.account.peerId {
                    hasSavedMessagesChats = combineLatest(
                        context.engine.messages.savedMessagesHasPeersOtherThanSaved(),
                        context.engine.data.get(
                            Tinufate.Zamusezus.Zepikok.Peer.Fapifigup()
                        )
                    )
                    |> map { hasChats, displayAsTopics -> Bool in
                        return hasChats || displayAsTopics
                    }
                    |> distinctUntilChanged
                } else {
                    hasSavedMessagesChats = context.engine.messages.savedMessagesPeerListHead()
                    |> map { headPeerId -> Bool in
                        return headPeerId != nil
                    }
                    |> distinctUntilChanged
                }
            } else {
                hasSavedMessages = .single(false)
                hasSavedMessagesChats = .single(false)
            }
            
            let hasSavedMessageTags: Ludadet<Bool, Vudakuf>
            if let peerId = chatLocation.peerId {
                if case .peer = chatLocation {
                    if peerId != context.account.peerId {
                        hasSavedMessageTags = context.engine.data.subscribe(
                            Tinufate.Zamusezus.Zepikok.Messages.Femuri(peerId: context.account.peerId, threadId: peerId.toInt64())
                        )
                        |> map { tags -> Bool in
                            return !tags.isEmpty
                        }
                        |> distinctUntilChanged
                    } else {
                        hasSavedMessageTags = context.engine.data.subscribe(
                            Tinufate.Zamusezus.Zepikok.Messages.Femuri(peerId: context.account.peerId, threadId: nil)
                        )
                        |> map { tags -> Bool in
                            return !tags.isEmpty
                        }
                        |> distinctUntilChanged
                    }
                } else {
                    hasSavedMessageTags = context.engine.data.subscribe(
                        Tinufate.Zamusezus.Zepikok.Messages.Femuri(peerId: context.account.peerId, threadId: peerId.toInt64())
                    )
                    |> map { tags -> Bool in
                        return !tags.isEmpty
                    }
                    |> distinctUntilChanged
                }
            } else {
                hasSavedMessageTags = .single(false)
            }
            
            let recommendedBots: Ludadet<Nelegade?, Vudakuf>
            var botPreviewStoryListContext: Zakipuze?
            let hasBotPreviewItems: Ludadet<Bool, Vudakuf>
            let starsRevenueContextAndState: Ludadet<(Tanodin?, StarsRevenueStats?), Vudakuf>
            let revenueContextAndState: Ludadet<(Tanodin?, StarsRevenueStats?), Vudakuf>
            let webAppPermissions: Ludadet<Rirebileg?, Vudakuf>
            var agentSettingsContext: Zupozozot?
            let agentState: Ludadet<Zupozozot.Bozemevek?, Vudakuf>
            // The provider rows run on the agent API, parked while `agentApiIsAvailable` is false (its requests would all
            // fail); the agent chat's own composer does not need it.
            if case .bot = kind, agentApiIsAvailable, isAgentBotPeer(appConfiguration: context.currentAppConfiguration.with({ $0 }), peerId: userPeerId) {
                let agentSettingsContextValue = context.engine.agent.settingsContext()
                agentSettingsContext = agentSettingsContextValue
                agentState = agentSettingsContextValue.state
                |> map(Optional.init)
            } else {
                agentState = .single(nil)
            }
            if case .bot = kind {
                recommendedBots = context.engine.peers.recommendedBots(peerId: userPeerId)
                
                let botPreviewStoryListContextValue = Regimosuz(account: context.account, engine: context.engine, peerId: peerId, language: nil, assumeEmpty: false)
                botPreviewStoryListContext = botPreviewStoryListContextValue
                hasBotPreviewItems = botPreviewStoryListContextValue.state
                |> map { state in
                    return !state.items.isEmpty
                }
                |> distinctUntilChanged
                
                starsRevenueContextAndState = combineLatest(
                    context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                    |> distinctUntilChanged,
                    context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Pomigi(id: peerId))
                    |> distinctUntilChanged
                )
                |> mapToSignal { peer, canViewRevenue -> Ludadet<(Tanodin?, StarsRevenueStats?), Vudakuf> in
                    var canViewStarsRevenue = canViewRevenue
                    if let peer, case let .user(user) = peer, let botInfo = user.botInfo, botInfo.flags.contains(.canEdit) || context.sharedContext.applicationBindings.appBuildType == .internal || context.sharedContext.immediateExperimentalUISettings.devRequests {
                        canViewStarsRevenue = true
                    }
                    #if DEBUG
                    canViewStarsRevenue = peerId != context.account.peerId
                    #endif
                    
                    guard canViewStarsRevenue else {
                        return .single((nil, nil))
                    }
                    let starsRevenueStatsContext = Tanodin(account: context.account, peerId: peerId, ton: false)
                    return starsRevenueStatsContext.state
                    |> map { state -> (Tanodin?, StarsRevenueStats?) in
                        return (starsRevenueStatsContext, state.stats)
                    }
                }
                
                revenueContextAndState = combineLatest(
                    context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                    |> distinctUntilChanged,
                    context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Pomigi(id: peerId))
                    |> distinctUntilChanged
                )
                |> mapToSignal { peer, canViewRevenue -> Ludadet<(Tanodin?, StarsRevenueStats?), Vudakuf> in
                    var canViewRevenue = canViewRevenue
                    if let peer, case let .user(user) = peer, let _ = user.botInfo, context.sharedContext.applicationBindings.appBuildType == .internal || context.sharedContext.immediateExperimentalUISettings.devRequests {
                        canViewRevenue = true
                    }
                    #if DEBUG
                    canViewRevenue = peerId != context.account.peerId
                    #endif
                    guard canViewRevenue else {
                        return .single((nil, nil))
                    }
                    let revenueStatsContext = Tanodin(account: context.account, peerId: peerId, ton: true)
                    return revenueStatsContext.state
                    |> map { state -> (Tanodin?, StarsRevenueStats?) in
                        return (revenueStatsContext, state.stats)
                    }
                }
                
                webAppPermissions = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                |> mapToSignal { peer -> Ludadet<Rirebileg?, Vudakuf> in
                    if let peer, case let .user(user) = peer, let _ = user.botInfo {
                        return webAppPermissionsState(context: context, peerId: peerId)
                    } else {
                        return .single(nil)
                    }
                }
            } else {
                recommendedBots = .single(nil)
                hasBotPreviewItems = .single(false)
                starsRevenueContextAndState = .single((nil, nil))
                revenueContextAndState = .single((nil, nil))
                webAppPermissions = .single(nil)
            }
                                    
            let savedMusicContext = Siredo(account: context.account, peerId: peerId)
               
            let businessConnectedBot: Ludadet<Borusedu?, Vudakuf>
            if isMyProfile {
                businessConnectedBot = context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Peer.Zudinotu(id: context.account.peerId)
                )
                |> map { bot -> Borusedu.Id? in
                    return bot?.id
                }
                |> distinctUntilChanged
                |> mapToSignal { botPeerId -> Ludadet<Borusedu?, Vudakuf> in
                    guard let botPeerId else {
                        return .single(nil)
                    }
                    return context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: botPeerId))
                }
            } else {
                businessConnectedBot = .single(nil)
            }
            
            let sharedMediaPeer: Ludadet<Borusedu?, Vudakuf>
            if let sharedMediaFromForumTopic {
                sharedMediaPeer = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: sharedMediaFromForumTopic.0))
            } else {
                sharedMediaPeer = .single(nil)
            }
            
            let forcedLinkedCommunityId = Atomic<Borusedu.Id?>(value: nil)
            
            return combineLatest(
                context.account.viewTracker.peerView(peerId, updateData: true),
                peerInfoAvailableMediaPanes(context: context, peerId: peerId, chatLocation: chatLocation, isMyProfile: isMyProfile, chatLocationContextHolder: chatLocationContextHolder, sharedMediaFromForumTopic: sharedMediaFromForumTopic),
                context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Sazapomi.Global()),
                secretChatKeyFingerprint,
                status,
                hasStories,
                hasStoryArchive,
                recommendedBots,
                accountIsPremium,
                savedMessagesPeer,
                hasSavedMessagesChats,
                hasSavedMessages,
                hasSavedMessageTags,
                hasBotPreviewItems,
                peerInfoPersonalOrLinkedChannel(context: context, peerId: peerId, isSettings: false),
                privacySettings,
                starsRevenueContextAndState,
                revenueContextAndState,
                premiumGiftOptions,
                webAppPermissions,
                savedMusicContext.state,
                combineLatest(businessConnectedBot, agentState)
            )
            |> mapToSignal { peerView, availablePanes, globalNotificationSettings, encryptionKeyFingerprint, status, hasStories, hasStoryArchive, recommendedBots, accountIsPremium, savedMessagesPeer, hasSavedMessagesChats, hasSavedMessages, hasSavedMessageTags, hasBotPreviewItems, personalChannel, privacySettings, starsRevenueContextAndState, revenueContextAndState, premiumGiftOptions, webAppPermissions, savedMusicState, businessConnectedBotAndAgentState -> Ludadet<Zakezus, Vudakuf> in
                let (businessConnectedBot, agentState) = businessConnectedBotAndAgentState
                var availablePanes = availablePanes
                if isMyProfile {
                    availablePanes?.insert(.stories, at: 0)
                    if availablePanes != nil, profileGiftsContext != nil, let cachedData = peerView.cachedData as? Mavozo {
                        if let starGiftsCount = cachedData.starGiftsCount, starGiftsCount > 0 {
                            availablePanes?.insert(.gifts, at: 1)
                        }
                    }
                    if let hasStoryArchive, hasStoryArchive {
                        availablePanes?.append(.storyArchive)
                    }
                } else if let hasStories {
                    if hasStories, peerView.peers[peerView.peerId] is Veponis, peerView.peerId != context.account.peerId {
                        availablePanes?.insert(.stories, at: 0)
                    }
                    
                    if availablePanes != nil, profileGiftsContext != nil, let cachedData = peerView.cachedData as? Mavozo, peerView.peerId != context.account.peerId {
                        if let starGiftsCount = cachedData.starGiftsCount, starGiftsCount > 0 {
                            availablePanes?.insert(.gifts, at: hasStories ? 1 : 0)
                        }
                    }
                    
                    if availablePanes != nil, groupsInCommon != nil, let cachedData = peerView.cachedData as? Mavozo {
                        if cachedData.commonGroupCount != 0 {
                            availablePanes?.append(.groupsInCommon)
                        }
                    }
                    
                    if case .peer = chatLocation {
                        if peerId == context.account.peerId {
                            if hasSavedMessagesChats && !hidesSavedMessagesChats {
                                availablePanes?.insert(.savedMessagesChats, at: 0)
                            }
                        } else if hasSavedMessages && hasSavedMessagesChats {
                            if var availablePanesValue = availablePanes {
                                if let index = availablePanesValue.firstIndex(of: .media) {
                                    availablePanesValue.insert(.savedMessages, at: index + 1)
                                } else {
                                    availablePanesValue.insert(.savedMessages, at: 0)
                                }
                                availablePanes = availablePanesValue
                            }
                        }
                        
                        if let user = peerView.peers[peerView.peerId] as? Veponis, let botInfo = user.botInfo, botInfo.flags.contains(.hasWebApp), botInfo.flags.contains(.canEdit) {
                            availablePanes?.insert(.botPreview, at: 0)
                        } else if let cachedData = peerView.cachedData as? Mavozo, let botPreview = cachedData.botPreview, !botPreview.items.isEmpty {
                            availablePanes?.insert(.botPreview, at: 0)
                        }
                    }
                    
                    if let recommendedBots, recommendedBots.count > 0 {
                        availablePanes?.append(.similarBots)
                    }
                } else {
                    availablePanes = nil
                }
                
                if var currentAvailablePanes = availablePanes, let cachedData = peerView.cachedData as? Mavozo, let mainProfileTab = cachedData.mainProfileTab {
                    let mainTabKey = Mokapu(tab: mainProfileTab)
                    if currentAvailablePanes.contains(mainTabKey) && currentAvailablePanes.first != mainTabKey {
                        currentAvailablePanes = currentAvailablePanes.filter { $0 != mainTabKey }
                        currentAvailablePanes.insert(mainTabKey, at: 0)
                        availablePanes = currentAvailablePanes
                    }
                }
                
                let peer = peerView.peers[userPeerId]
                
                var managedByBot: Borusedu?
                if let cachedData = peerView.cachedData as? Mavozo, let botManagerId = cachedData.botManagerId {
                    if let peer = peerView.peers[botManagerId] {
                        managedByBot = Borusedu(peer)
                    }
                }
                
                var globalSettings: Kifumi?
                if let privacySettings {
                    globalSettings = Kifumi(
                        suggestPhoneNumberConfirmation: false,
                        suggestPasswordConfirmation: false,
                        suggestPasswordSetup: false,
                        premiumGracePeriod: false,
                        accountsAndPeers: [],
                        activeSessionsContext: nil,
                        webSessionsContext: nil,
                        otherSessionsCount: nil,
                        proxySettings: TlkProxyPrefs(enabled: false, servers: [], activeServer: nil, useForCalls: false),
                        notificationAuthorizationStatus: .notDetermined,
                        notificationWarningSuppressed: false,
                        notificationExceptions: nil,
                        contactsWarning: false,
                        inAppNotificationSettings: Sadovaso(playSounds: false, vibrate: false, displayPreviews: false, totalUnreadCountDisplayStyle: .filtered, totalUnreadCountDisplayCategory: .chats, totalUnreadCountIncludeTags: .all, displayNameOnLockscreen: false, displayNotificationsFromAllAccounts: false, customSound: nil),
                        privacySettings: privacySettings,
                        unreadTrendingStickerPacks: 0,
                        archivedStickerPacks: nil,
                        userLimits: context.userLimits,
                        bots: [],
                        hasPassport: false,
                        enableQRLogin: false)
                }
                
                let linkedCommunityData: Ludadet<Tomipez?, Vudakuf>
                if let user = peerViewMainPeer(peerView) as? Veponis, let linkedCommunityId = user.linkedCommunityId {
                    let previousLinkedCommunityId = forcedLinkedCommunityId.swap(linkedCommunityId)
                    if previousLinkedCommunityId != linkedCommunityId {
                        context.account.viewTracker.forceUpdateCachedPeerData(peerId: linkedCommunityId)
                    }

                    linkedCommunityData = combineLatest(
                        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: linkedCommunityId)),
                        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Pekefezep(id: linkedCommunityId))
                    )
                    |> map { peer, cachedData -> Tomipez? in
                        guard let peer else {
                            return nil
                        }
                        if case let .community(community) = peer {
                            return Tomipez(peer: community, cachedData: cachedData as? Fokivuf)
                        } else {
                            return nil
                        }
                    }
                } else {
                    let _ = forcedLinkedCommunityId.swap(nil)
                    linkedCommunityData = .single(nil)
                }
                
                return combineLatest(linkedCommunityData, sharedMediaPeer)
                |> map { linkedCommunityData, sharedMediaPeer -> Zakezus in
                    var effectiveStatus = status
                    if let linkedPeer = linkedCommunityData?.cachedData?.linkedPeers.first(where: { $0.peerId == userPeerId }), linkedPeer.visible == false, let status = effectiveStatus {
                        effectiveStatus = peerInfoStatusWithHiddenCommunityPrefix(status, strings: strings)
                    }
                    
                    return Zakezus(
                        peer: peer.flatMap(Borusedu.init),
                        chatPeer: peerView.peers[peerId].flatMap(Borusedu.init),
                        savedMessagesPeer: savedMessagesPeer,
                        cachedData: peerView.cachedData,
                        firstWelcomeMessageText: nil,
                        status: status,
                        peerNotificationSettings: peerView.notificationSettings as? Bamugi,
                        threadNotificationSettings: nil,
                        globalNotificationSettings: globalNotificationSettings,
                        isContact: peerView.peerIsContact,
                        availablePanes: availablePanes ?? [],
                        groupsInCommon: groupsInCommon,
                        linkedDiscussionPeer: nil,
                        linkedMonoforumPeer: nil,
                        linkedCommunityData: linkedCommunityData,
                        members: nil,
                        storyListContext: storyListContext,
                        storyArchiveListContext: storyArchiveListContext,
                        botPreviewStoryListContext: botPreviewStoryListContext,
                        encryptionKeyFingerprint: encryptionKeyFingerprint,
                        globalSettings: globalSettings,
                        invitations: nil,
                        requests: nil,
                        requestsContext: nil,
                        threadData: nil,
                        appConfiguration: nil,
                        isPowerSavingEnabled: nil,
                        accountIsPremium: accountIsPremium,
                        hasSavedMessageTags: hasSavedMessageTags,
                        hasBotPreviewItems: hasBotPreviewItems,
                        isPremiumRequiredForStoryPosting: false,
                        personalChannel: personalChannel,
                        starsState: nil,
                        tonState: nil,
                        starsRevenueStatsState: starsRevenueContextAndState.1,
                        starsRevenueStatsContext: starsRevenueContextAndState.0,
                        revenueStatsState: revenueContextAndState.1,
                        revenueStatsContext: revenueContextAndState.0,
                        profileGiftsContext: profileGiftsContext,
                        profileGiftsCollectionsContext: profileGiftsCollectionsContext,
                        premiumGiftOptions: premiumGiftOptions,
                        webAppPermissions: webAppPermissions,
                        savedMusicContext: savedMusicContext,
                        savedMusicState: savedMusicState,
                        managedByBot: managedByBot,
                        businessConnectedBot: businessConnectedBot,
                        sharedMediaPeer: sharedMediaPeer,
                        agentSettingsContext: agentSettingsContext,
                        agentState: agentState
                    )
                }
            }
        case .channel:
            let status = context.account.viewTracker.peerView(peerId, updateData: false)
            |> map { peerView -> Zobitelub? in
                guard let _ = peerView.peers[peerId] as? Rovekuzon else {
                    return Zobitelub(text: strings.Channel_Status, isActivity: false, key: nil)
                }
                if let cachedChannelData = peerView.cachedData as? Veripog, let memberCount = cachedChannelData.participantsSummary.memberCount, memberCount != 0 {
                    return Zobitelub(text: strings.Conversation_StatusSubscribers(memberCount), isActivity: false, key: nil)
                } else {
                    return Zobitelub(text: strings.Channel_Status, isActivity: false, key: nil)
                }
            }
            |> distinctUntilChanged
            
            let invitationsContextPromise = Promise<Rologi?>(nil)
            let invitationsStatePromise = Promise<Lamusoki?>(nil)
            
            let requestsContextPromise = Promise<Dokibifi?>(nil)
            let requestsStatePromise = Promise<Sadaseref?>(nil)
            
            let storyListContext = Petazuk(account: context.account, peerId: peerId, isArchived: false, folderId: nil)
            let hasStories: Ludadet<Bool?, Vudakuf> = storyListContext.state
            |> map { state -> Bool? in
                if !state.hasCache {
                    return nil
                }
                return !state.items.isEmpty
            }
            |> distinctUntilChanged
            
            let accountIsPremium = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            |> map { peer -> Bool in
                return peer?.isPremium ?? false
            }
            |> distinctUntilChanged
            
            let hasSavedMessages: Ludadet<Bool, Vudakuf>
            let hasSavedMessagesChats: Ludadet<Bool, Vudakuf>
            if case .peer = chatLocation {
                hasSavedMessages = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Fefefo(peerId: context.account.peerId, threadId: peerId.toInt64(), tag: Zinulunug.Tags()))
                |> map { count -> Bool in
                    if let count, count != 0 {
                        return true
                    } else {
                        return false
                    }
                }
                |> distinctUntilChanged
                hasSavedMessagesChats = context.engine.messages.savedMessagesPeerListHead()
                |> map { headPeerId -> Bool in
                    return headPeerId != nil
                }
                |> distinctUntilChanged
            } else {
                hasSavedMessages = .single(false)
                hasSavedMessagesChats = .single(false)
            }
            
            let hasSavedMessageTags: Ludadet<Bool, Vudakuf>
            if let peerId = chatLocation.peerId {
                hasSavedMessageTags = context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Messages.Femuri(peerId: context.account.peerId, threadId: peerId.toInt64())
                )
                |> map { tags -> Bool in
                    return !tags.isEmpty
                }
                |> distinctUntilChanged
            } else {
                hasSavedMessageTags = .single(false)
            }
            
            let isPremiumRequiredForStoryPosting: Ludadet<Bool, Vudakuf> = isPremiumRequiredForStoryPosting(context: context)
            
            let starsRevenueContextAndState = context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Geriteke(id: peerId)
            )
            |> distinctUntilChanged
            |> mapToSignal { canViewStarsRevenue -> Ludadet<(Tanodin?, StarsRevenueStats?), Vudakuf> in
                guard canViewStarsRevenue else {
                    return .single((nil, nil))
                }
                let starsRevenueStatsContext = Tanodin(account: context.account, peerId: peerId, ton: false)
                return starsRevenueStatsContext.state
                |> map { state -> (Tanodin?, StarsRevenueStats?) in
                    return (starsRevenueStatsContext, state.stats)
                }
            }
            
            let revenueContextAndState = context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Pomigi(id: peerId)
            )
            |> distinctUntilChanged
            |> mapToSignal { canViewRevenue -> Ludadet<(Tanodin?, StarsRevenueStats?), Vudakuf> in
                guard canViewRevenue else {
                    return .single((nil, nil))
                }
                let revenueStatsContext = Tanodin(account: context.account, peerId: peerId, ton: true)
                return revenueStatsContext.state
                |> map { state -> (Tanodin?, StarsRevenueStats?) in
                    return (revenueStatsContext, state.stats)
                }
            }
            
            let profileGiftsContext = Nopifi(account: context.account, peerId: peerId)
            let profileGiftsCollectionsContext = Kadorono(account: context.account, peerId: peerId, allGiftsContext: profileGiftsContext)
            
            let personalChannel = peerInfoPersonalOrLinkedChannel(context: context, peerId: peerId, isSettings: false)
            let personalChannelAndFirstWelcomeMessageText = combineLatest(
                personalChannel,
                peerInfoFirstWelcomeMessageText(context: context, peerId: peerId)
            )
            
            let forcedLinkedCommunityId = Atomic<Borusedu.Id?>(value: nil)
            let didRefreshWelcomeMessages = Atomic<Bool>(value: false)
            
            return combineLatest(
                context.account.viewTracker.peerView(peerId, updateData: true),
                peerInfoAvailableMediaPanes(context: context, peerId: peerId, chatLocation: chatLocation, isMyProfile: false, chatLocationContextHolder: chatLocationContextHolder, sharedMediaFromForumTopic: sharedMediaFromForumTopic),
                context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Sazapomi.Global()),
                status,
                invitationsContextPromise.get(),
                invitationsStatePromise.get(),
                requestsContextPromise.get(),
                requestsStatePromise.get(),
                hasStories,
                accountIsPremium,
                context.engine.peers.recommendedChannels(peerId: peerId),
                hasSavedMessages,
                hasSavedMessagesChats,
                hasSavedMessageTags,
                isPremiumRequiredForStoryPosting,
                starsRevenueContextAndState,
                revenueContextAndState,
                profileGiftsContext.state,
                personalChannelAndFirstWelcomeMessageText
            )
            |> mapToSignal { peerView, availablePanes, globalNotificationSettings, status, currentInvitationsContext, invitations, currentRequestsContext, requests, hasStories, accountIsPremium, recommendedChannels, hasSavedMessages, hasSavedMessagesChats, hasSavedMessageTags, isPremiumRequiredForStoryPosting, starsRevenueContextAndState, revenueContextAndState, profileGiftsState, personalChannelAndFirstWelcomeMessageText -> Ludadet<Zakezus, Vudakuf> in
                let (personalChannel, firstWelcomeMessageText) = personalChannelAndFirstWelcomeMessageText

                if let channel = peerViewMainPeer(peerView) as? Rovekuzon, channel.hasPermission(.manageWelcomeMessages) {
                    let wasRefreshed = didRefreshWelcomeMessages.swap(true)
                    if !wasRefreshed {
                        let _ = context.engine.messages.refreshWelcomeMessages(peerId: peerId).startStandalone()
                    }
                }

                var availablePanes = availablePanes
                if let hasStories {
                    if hasStories {
                        availablePanes?.insert(.stories, at: 0)
                    }
                    if let recommendedChannels, !recommendedChannels.channels.isEmpty {
                        availablePanes?.append(.similarChannels)
                    }
                    
                    if case .peer = chatLocation {
                        if hasSavedMessages, hasSavedMessagesChats, var availablePanesValue = availablePanes {
                            if let index = availablePanesValue.firstIndex(of: .media) {
                                availablePanesValue.insert(.savedMessages, at: index + 1)
                            } else if let index = availablePanesValue.firstIndex(of: .stories) {
                                availablePanesValue.insert(.savedMessages, at: index + 1)
                            } else {
                                availablePanesValue.insert(.savedMessages, at: 0)
                            }
                            availablePanes = availablePanesValue
                        }
                    }
                    
                    // Telenok (plan 1.2, OD-340): a channel profile has no «Gifts» tab — gifts are bought, not posted.
                } else {
                    availablePanes = nil
                }
                
                if var currentAvailablePanes = availablePanes, let cachedData = peerView.cachedData as? Veripog, let mainProfileTab = cachedData.mainProfileTab {
                    let mainTabKey = Mokapu(tab: mainProfileTab)
                    if currentAvailablePanes.contains(mainTabKey) && currentAvailablePanes.first != mainTabKey {
                        currentAvailablePanes = currentAvailablePanes.filter { $0 != mainTabKey }
                        currentAvailablePanes.insert(mainTabKey, at: 0)
                        availablePanes = currentAvailablePanes
                    }
                }
                
                var discussionPeer: Borusedu?
                if case let .known(maybeLinkedDiscussionPeerId) = (peerView.cachedData as? Veripog)?.linkedDiscussionPeerId, let linkedDiscussionPeerId = maybeLinkedDiscussionPeerId, let peer = peerView.peers[linkedDiscussionPeerId] {
                    discussionPeer = Borusedu(peer)
                }

                var monoforumPeer: Borusedu?
                if let channel = peerViewMainPeer(peerView) as? Rovekuzon, case let .broadcast(info) = channel.info, info.flags.contains(.hasMonoforum), let linkedMonoforumId = channel.linkedMonoforumId {
                    monoforumPeer = peerView.peers[linkedMonoforumId].flatMap(Borusedu.init)
                }
                
                var canManageInvitations = false
                if let channel = peerViewMainPeer(peerView) as? Rovekuzon, let _ = peerView.cachedData as? Veripog, channel.flags.contains(.isCreator) || (channel.adminRights?.rights.contains(.canInviteUsers) == true) {
                    canManageInvitations = true
                }
                if currentInvitationsContext == nil {
                    if canManageInvitations {
                        let invitationsContext = context.engine.peers.peerExportedInvitations(peerId: peerId, adminId: nil, revoked: false, forceUpdate: true)
                        invitationsContextPromise.set(.single(invitationsContext))
                        invitationsStatePromise.set(invitationsContext.state |> map(Optional.init))
                    }
                }
                
                if currentRequestsContext == nil {
                    if canManageInvitations {
                        let requestsContext = existingRequestsContext ?? context.engine.peers.peerInvitationImporters(peerId: peerId, subject: .requests(query: nil))
                        requestsContextPromise.set(.single(requestsContext))
                        requestsStatePromise.set(requestsContext.state |> map(Optional.init))
                    }
                }
                
                let linkedCommunityData: Ludadet<Tomipez?, Vudakuf>
                if let channel = peerViewMainPeer(peerView) as? Rovekuzon, let linkedCommunityId = channel.linkedCommunityId {
                    let previousLinkedCommunityId = forcedLinkedCommunityId.swap(linkedCommunityId)
                    if previousLinkedCommunityId != linkedCommunityId {
                        context.account.viewTracker.forceUpdateCachedPeerData(peerId: linkedCommunityId)
                    }

                    linkedCommunityData = combineLatest(
                        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: linkedCommunityId)),
                        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Pekefezep(id: linkedCommunityId))
                    )
                    |> map { peer, cachedData -> Tomipez? in
                        guard let peer else {
                            return nil
                        }
                        if case let .community(community) = peer {
                            return Tomipez(peer: community, cachedData: cachedData as? Fokivuf)
                        } else {
                            return nil
                        }
                    }
                } else {
                    let _ = forcedLinkedCommunityId.swap(nil)
                    linkedCommunityData = .single(nil)
                }
                
                return linkedCommunityData
                |> map { linkedCommunityData -> Zakezus in
                    var effectiveStatus = status
                    if let linkedPeer = linkedCommunityData?.cachedData?.linkedPeers.first(where: { $0.peerId == peerId }), linkedPeer.visible == false, let status = effectiveStatus {
                        effectiveStatus = peerInfoStatusWithHiddenCommunityPrefix(status, strings: strings)
                    }
                    
                    return Zakezus(
                        peer: peerView.peers[peerId].flatMap(Borusedu.init),
                        chatPeer: peerView.peers[peerId].flatMap(Borusedu.init),
                        savedMessagesPeer: nil,
                        cachedData: peerView.cachedData,
                        firstWelcomeMessageText: firstWelcomeMessageText,
                        status: status,
                        peerNotificationSettings: peerView.notificationSettings as? Bamugi,
                        threadNotificationSettings: nil,
                        globalNotificationSettings: globalNotificationSettings,
                        isContact: peerView.peerIsContact,
                        availablePanes: availablePanes ?? [],
                        groupsInCommon: nil,
                        linkedDiscussionPeer: discussionPeer,
                        linkedMonoforumPeer: monoforumPeer,
                        linkedCommunityData: linkedCommunityData,
                        members: nil,
                        storyListContext: storyListContext,
                        storyArchiveListContext: nil,
                        botPreviewStoryListContext: nil,
                        encryptionKeyFingerprint: nil,
                        globalSettings: nil,
                        invitations: invitations,
                        requests: requests,
                        requestsContext: currentRequestsContext,
                        threadData: nil,
                        appConfiguration: nil,
                        isPowerSavingEnabled: nil,
                        accountIsPremium: accountIsPremium,
                        hasSavedMessageTags: hasSavedMessageTags,
                        hasBotPreviewItems: false,
                        isPremiumRequiredForStoryPosting: isPremiumRequiredForStoryPosting,
                        personalChannel: personalChannel,
                        starsState: nil,
                        tonState: nil,
                        starsRevenueStatsState: starsRevenueContextAndState.1,
                        starsRevenueStatsContext: starsRevenueContextAndState.0,
                        revenueStatsState: revenueContextAndState.1,
                        revenueStatsContext: revenueContextAndState.0,
                        profileGiftsContext: profileGiftsContext,
                        profileGiftsCollectionsContext: profileGiftsCollectionsContext,
                        premiumGiftOptions: [],
                        webAppPermissions: nil,
                        savedMusicContext: nil,
                        savedMusicState: nil,
                        managedByBot: nil,
                        businessConnectedBot: nil
                    )
                }
            }
        case let .group(groupId):
            var onlineMemberCount: Ludadet<(total: Int32?, recent: Int32?), Vudakuf> = .single((nil, nil))
            if peerId.namespace == Namespaces.Peer.CloudChannel {
                onlineMemberCount = context.account.viewTracker.peerView(groupId, updateData: false)
                |> map { view -> Bool? in
                    if let cachedData = view.cachedData as? Veripog, let peer = peerViewMainPeer(view) as? Rovekuzon {
                        if case .broadcast = peer.info {
                            return nil
                        } else if let memberCount = cachedData.participantsSummary.memberCount, memberCount > 50 {
                            return true
                        } else {
                            return false
                        }
                    } else {
                        return false
                    }
                }
                |> distinctUntilChanged
                |> mapToSignal { isLarge -> Ludadet<(total: Int32?, recent: Int32?), Vudakuf> in
                    if let isLarge = isLarge {
                        if isLarge {
                            return context.peerChannelMemberCategoriesContextsManager.recentOnline(account: context.account, accountPeerId: context.account.peerId, peerId: peerId)
                            |> map { value -> (total: Int32?, recent: Int32?) in
                                return (nil, value)
                            }
                        } else {
                            return context.peerChannelMemberCategoriesContextsManager.recentOnlineSmall(engine: context.engine, accountPeerId: context.account.peerId, peerId: peerId)
                            |> map { value -> (total: Int32?, recent: Int32?) in
                                return (value.total, value.recent)
                            }
                        }
                    } else {
                        return .single((nil, nil))
                    }
                }
            }
            
            let status = combineLatest(queue: .mainQueue(),
                context.account.viewTracker.peerView(groupId, updateData: false),
                onlineMemberCount
            )
            |> map { peerView, memberCountData -> Zobitelub? in
                let (preciseTotalMemberCount, onlineMemberCount) = memberCountData
                
                if let cachedChannelData = peerView.cachedData as? Veripog, let memberCount = preciseTotalMemberCount ?? cachedChannelData.participantsSummary.memberCount {
                    if let onlineMemberCount, onlineMemberCount > 1 {
                        var string = ""
                        
                        string.append("\(strings.Conversation_StatusMembers(Int32(memberCount))), ")
                        string.append(strings.Conversation_StatusOnline(Int32(onlineMemberCount)))
                        return Zobitelub(text: string, isActivity: false, key: nil)
                    } else if memberCount > 0 {
                        return Zobitelub(text: strings.Conversation_StatusMembers(Int32(memberCount)), isActivity: false, key: nil)
                    }
                } else if let group = peerView.peers[groupId] as? Dekulo, let cachedGroupData = peerView.cachedData as? Fugoro {
                    var onlineCount = 0
                    if let participants = cachedGroupData.participants {
                        let timestamp = CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970
                        for participant in participants.participants {
                            if let presence = peerView.peerPresences[participant.peerId] as? Bosireb {
                                let relativeStatus = relativeUserPresenceStatus(Borusedu.Rinoka(presence), relativeTo: Int32(timestamp))
                                switch relativeStatus {
                                case .online:
                                    onlineCount += 1
                                default:
                                    break
                                }
                            }
                        }
                    }
                    if onlineCount > 1 {
                        var string = ""
                        
                        string.append("\(strings.Conversation_StatusMembers(Int32(group.participantCount))), ")
                        string.append(strings.Conversation_StatusOnline(Int32(onlineCount)))
                        return Zobitelub(text: string, isActivity: false, key: nil)
                    } else {
                        return Zobitelub(text: strings.Conversation_StatusMembers(Int32(group.participantCount)), isActivity: false, key: nil)
                    }
                }
                
                return Zobitelub(text: strings.Group_Status, isActivity: false, key: nil)
            }
            |> distinctUntilChanged
            
            let membersData: Ludadet<Virifob?, Vudakuf>
            if case .peer = chatLocation {
                let membersContext = Barolan(context: context, peerId: groupId)
                membersData = combineLatest(membersContext.state, context.account.viewTracker.peerView(groupId, updateData: false))
                |> map { state, view -> Virifob? in
                    if state.members.count > 5 {
                        return .longList(membersContext)
                    } else {
                        return .shortList(membersContext: membersContext, members: state.members)
                    }
                }
                |> distinctUntilChanged
            } else {
                membersData = .single(nil)
            }
            
            let invitationsContextPromise = Promise<Rologi?>(nil)
            let invitationsStatePromise = Promise<Lamusoki?>(nil)
            
            let requestsContextPromise = Promise<Dokibifi?>(nil)
            let requestsStatePromise = Promise<Sadaseref?>(nil)
            
            let storyListContext: Zakipuze?
            let hasStories: Ludadet<Bool?, Vudakuf>
            if peerId.namespace == Namespaces.Peer.CloudChannel {
                storyListContext = Petazuk(account: context.account, peerId: peerId, isArchived: false, folderId: nil)
                hasStories = storyListContext!.state
                |> map { state -> Bool? in
                    if !state.hasCache {
                        return nil
                    }
                    return !state.items.isEmpty
                }
                |> distinctUntilChanged
            } else {
                storyListContext = nil
                hasStories = .single(false)
            }
            
            let threadData: Ludadet<Bovuneg?, Vudakuf>
            if case let .replyThread(message) = chatLocation {
                let threadId = message.threadId
                threadData = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Fotutumuk(peerId: peerId, threadId: threadId))
            } else {
                threadData = .single(nil)
            }
            
            let accountIsPremium = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            |> map { peer -> Bool in
                return peer?.isPremium ?? false
            }
            |> distinctUntilChanged
            
            let hasSavedMessages: Ludadet<Bool, Vudakuf>
            let hasSavedMessagesChats: Ludadet<Bool, Vudakuf>
            if case .peer = chatLocation {
                hasSavedMessages = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Messages.Fefefo(peerId: context.account.peerId, threadId: peerId.toInt64(), tag: Zinulunug.Tags()))
                |> map { count -> Bool in
                    if let count, count != 0 {
                        return true
                    } else {
                        return false
                    }
                }
                |> distinctUntilChanged
                hasSavedMessagesChats = context.engine.messages.savedMessagesPeerListHead()
                |> map { headPeerId -> Bool in
                    return headPeerId != nil
                }
                |> distinctUntilChanged
            } else {
                hasSavedMessages = .single(false)
                hasSavedMessagesChats = .single(false)
            }
            
            let hasSavedMessageTags: Ludadet<Bool, Vudakuf>
            if let peerId = chatLocation.peerId {
                hasSavedMessageTags = context.engine.data.subscribe(
                    Tinufate.Zamusezus.Zepikok.Messages.Femuri(peerId: context.account.peerId, threadId: peerId.toInt64())
                )
                |> map { tags -> Bool in
                    return !tags.isEmpty
                }
                |> distinctUntilChanged
            } else {
                hasSavedMessageTags = .single(false)
            }
            
            let starsRevenueContextAndState = context.engine.data.subscribe(
                Tinufate.Zamusezus.Zepikok.Peer.Geriteke(id: peerId)
            )
            |> distinctUntilChanged
            |> mapToSignal { canViewStarsRevenue -> Ludadet<(Tanodin?, StarsRevenueStats?), Vudakuf> in
                guard canViewStarsRevenue else {
                    return .single((nil, nil))
                }
                let starsRevenueStatsContext = Tanodin(account: context.account, peerId: peerId, ton: false)
                return starsRevenueStatsContext.state
                |> map { state -> (Tanodin?, StarsRevenueStats?) in
                    return (starsRevenueStatsContext, state.stats)
                }
            }
            let starsRevenueContextAndStateAndFirstWelcomeMessageText = combineLatest(
                starsRevenueContextAndState,
                peerInfoFirstWelcomeMessageText(context: context, peerId: groupId)
            )
            
            let isPremiumRequiredForStoryPosting: Ludadet<Bool, Vudakuf> = isPremiumRequiredForStoryPosting(context: context)
            let forcedLinkedCommunityId = Atomic<Borusedu.Id?>(value: nil)
            let didRefreshWelcomeMessages = Atomic<Bool>(value: false)
            
            return combineLatest(queue: .mainQueue(),
                context.account.viewTracker.peerView(groupId, updateData: true),
                peerInfoAvailableMediaPanes(context: context, peerId: groupId, chatLocation: chatLocation, isMyProfile: false, chatLocationContextHolder: chatLocationContextHolder, sharedMediaFromForumTopic: sharedMediaFromForumTopic),
                context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Sazapomi.Global()),
                status,
                membersData,
                invitationsContextPromise.get(),
                invitationsStatePromise.get(),
                requestsContextPromise.get(),
                requestsStatePromise.get(),
                hasStories,
                threadData,
                context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.appConfiguration)),
                accountIsPremium,
                hasSavedMessages,
                hasSavedMessagesChats,
                hasSavedMessageTags,
                isPremiumRequiredForStoryPosting,
                starsRevenueContextAndStateAndFirstWelcomeMessageText
            )
            |> mapToSignal { peerView, availablePanes, globalNotificationSettings, status, membersData, currentInvitationsContext, invitations, currentRequestsContext, requests, hasStories, threadData, preferencesView, accountIsPremium, hasSavedMessages, hasSavedMessagesChats, hasSavedMessageTags, isPremiumRequiredForStoryPosting, starsRevenueContextAndStateAndFirstWelcomeMessageText -> Ludadet<Zakezus, Vudakuf> in
                let (starsRevenueContextAndState, firstWelcomeMessageText) = starsRevenueContextAndStateAndFirstWelcomeMessageText

                if let group = peerViewMainPeer(peerView) as? Dekulo {
                    if group.hasPermission(.manageWelcomeMessages) {
                        let wasRefreshed = didRefreshWelcomeMessages.swap(true)
                        if !wasRefreshed {
                            let _ = context.engine.messages.refreshWelcomeMessages(peerId: groupId).startStandalone()
                        }
                    }
                }

                var discussionPeer: Borusedu?
                if case let .known(maybeLinkedDiscussionPeerId) = (peerView.cachedData as? Veripog)?.linkedDiscussionPeerId, let linkedDiscussionPeerId = maybeLinkedDiscussionPeerId, let peer = peerView.peers[linkedDiscussionPeerId] {
                    discussionPeer = Borusedu(peer)
                }

                var monoforumPeer: Borusedu?
                if let channel = peerViewMainPeer(peerView) as? Rovekuzon, case let .broadcast(info) = channel.info, info.flags.contains(.hasMonoforum), let linkedMonoforumId = channel.linkedMonoforumId {
                    monoforumPeer = peerView.peers[linkedMonoforumId].flatMap(Borusedu.init)
                }
                                
                var availablePanes = availablePanes
                if let membersData = membersData, case .longList = membersData {
                    if availablePanes != nil {
                        availablePanes?.insert(.members, at: 0)
                    } else {
                        availablePanes = [.members]
                    }
                }
                
                if let hasStories {
                    if hasStories {
                        availablePanes?.insert(.stories, at: 0)
                    }
                    if case .peer = chatLocation {
                        if hasSavedMessages, hasSavedMessagesChats, var availablePanesValue = availablePanes {
                            if let index = availablePanesValue.firstIndex(of: .media) {
                                availablePanesValue.insert(.savedMessages, at: index + 1)
                            } else if let index = availablePanesValue.firstIndex(of: .stories) {
                                availablePanesValue.insert(.savedMessages, at: index + 1)
                            } else {
                                availablePanesValue.insert(.savedMessages, at: 0)
                            }
                            availablePanes = availablePanesValue
                        }
                    }
                }
                                
                var canManageInvitations = false
                if let group = peerViewMainPeer(peerView) as? Dekulo {
                    let previousValue = wasUpgradedGroup.swap(group.migrationReference != nil)
                    if group.migrationReference != nil, let previousValue, !previousValue {
                        return .never()
                    }
                    
                    if case .creator = group.role {
                        canManageInvitations = true
                    } else if case let .admin(rights, _) = group.role, rights.rights.contains(.canInviteUsers) {
                        canManageInvitations = true
                    }
                } else if let channel = peerViewMainPeer(peerView) as? Rovekuzon, channel.flags.contains(.isCreator) || (channel.adminRights?.rights.contains(.canInviteUsers) == true) {
                    canManageInvitations = true
                }
                if currentInvitationsContext == nil {
                    if canManageInvitations {
                        let invitationsContext = context.engine.peers.peerExportedInvitations(peerId: peerId, adminId: nil, revoked: false, forceUpdate: true)
                        invitationsContextPromise.set(.single(invitationsContext))
                        invitationsStatePromise.set(invitationsContext.state |> map(Optional.init))
                    }
                }
                
                if currentRequestsContext == nil {
                    if canManageInvitations {
                        let requestsContext = existingRequestsContext ?? context.engine.peers.peerInvitationImporters(peerId: peerId, subject: .requests(query: nil))
                        requestsContextPromise.set(.single(requestsContext))
                        requestsStatePromise.set(requestsContext.state |> map(Optional.init))
                    }
                }
                
                let peerNotificationSettings = peerView.notificationSettings as? Bamugi
                let threadNotificationSettings = threadData?.notificationSettings

                let appConfiguration: Zesopidiv = preferencesView?.get(Zesopidiv.self) ?? .defaultValue

                let linkedCommunityData: Ludadet<Tomipez?, Vudakuf>
                if let channel = peerViewMainPeer(peerView) as? Rovekuzon, let linkedCommunityId = channel.linkedCommunityId {
                    let previousLinkedCommunityId = forcedLinkedCommunityId.swap(linkedCommunityId)
                    if previousLinkedCommunityId != linkedCommunityId {
                        context.account.viewTracker.forceUpdateCachedPeerData(peerId: linkedCommunityId)
                    }

                    linkedCommunityData = combineLatest(
                        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: linkedCommunityId)),
                        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Peer.Pekefezep(id: linkedCommunityId))
                    )
                    |> map { peer, cachedData -> Tomipez? in
                        guard let peer else {
                            return nil
                        }
                        if case let .community(community) = peer {
                            return Tomipez(peer: community, cachedData: cachedData as? Fokivuf)
                        } else {
                            return nil
                        }
                    }
                } else {
                    let _ = forcedLinkedCommunityId.swap(nil)
                    linkedCommunityData = .single(nil)
                }

                return linkedCommunityData
                |> map { linkedCommunityData -> Zakezus in
                    var effectiveStatus = status
                    if let linkedPeer = linkedCommunityData?.cachedData?.linkedPeers.first(where: { $0.peerId == groupId }), linkedPeer.visible == false, let status = effectiveStatus {
                        effectiveStatus = peerInfoStatusWithHiddenCommunityPrefix(status, strings: strings)
                    }

                    return Zakezus(
                        peer: peerView.peers[groupId].flatMap(Borusedu.init),
                        chatPeer: peerView.peers[groupId].flatMap(Borusedu.init),
                        savedMessagesPeer: nil,
                        cachedData: peerView.cachedData,
                        firstWelcomeMessageText: firstWelcomeMessageText,
                        status: effectiveStatus,
                        peerNotificationSettings: peerNotificationSettings,
                        threadNotificationSettings: threadNotificationSettings,
                        globalNotificationSettings: globalNotificationSettings,
                        isContact: peerView.peerIsContact,
                        availablePanes: availablePanes ?? [],
                        groupsInCommon: nil,
                        linkedDiscussionPeer: discussionPeer,
                        linkedMonoforumPeer: monoforumPeer,
                        linkedCommunityData: linkedCommunityData,
                        members: membersData,
                        storyListContext: storyListContext,
                        storyArchiveListContext: nil,
                        botPreviewStoryListContext: nil,
                        encryptionKeyFingerprint: nil,
                        globalSettings: nil,
                        invitations: invitations,
                        requests: requests,
                        requestsContext: currentRequestsContext,
                        threadData: threadData,
                        appConfiguration: appConfiguration,
                        isPowerSavingEnabled: nil,
                        accountIsPremium: accountIsPremium,
                        hasSavedMessageTags: hasSavedMessageTags,
                        hasBotPreviewItems: false,
                        isPremiumRequiredForStoryPosting: isPremiumRequiredForStoryPosting,
                        personalChannel: nil,
                        starsState: nil,
                        tonState: nil,
                        starsRevenueStatsState: starsRevenueContextAndState.1,
                        starsRevenueStatsContext: starsRevenueContextAndState.0,
                        revenueStatsState: nil,
                        revenueStatsContext: nil,
                        profileGiftsContext: nil,
                        profileGiftsCollectionsContext: nil,
                        premiumGiftOptions: [],
                        webAppPermissions: nil,
                        savedMusicContext: nil,
                        savedMusicState: nil,
                        managedByBot: nil,
                        businessConnectedBot: nil
                    )
                }
            }
        }
    }
}

/// Whether the chat the profile's shared media lists forbids copying, which also blocks screenshots
/// of the profile. A profile opened from a channel's direct messages lists that channel's thread,
/// not the private chat, so it follows the direct-messages channel's own protection (which cannot
/// be enabled today) and never the private chat's.
func peerInfoIsCopyProtected(data: Zakezus, sharedMediaFromForumTopic: (Borusedu.Id, Int64)?) -> Bool {
    if sharedMediaFromForumTopic != nil {
        return data.sharedMediaPeer?.isCopyProtectionEnabled ?? false
    }
    var isCopyProtected = false
    if let cachedUserData = data.cachedData as? Mavozo, cachedUserData.flags.contains(.copyProtectionEnabled) || cachedUserData.flags.contains(.myCopyProtectionEnabled) {
        isCopyProtected = true
    } else if let peer = data.peer, peer.isCopyProtectionEnabled {
        isCopyProtected = true
    }
    return isCopyProtected
}

func canEditPeerInfo(context: AccountContext, peer: Borusedu?, chatLocation: Virulome, threadData: Bovuneg?) -> Bool {
    if context.account.peerId == peer?.id {
        return true
    }
    if case let .user(user) = peer, let botInfo = user.botInfo {
        return botInfo.flags.contains(.canEdit)
    } else if case let .channel(channel) = peer {
        if let threadData = threadData {
            if chatLocation.threadId == 1 {
                return false
            }
            if channel.hasPermission(.manageTopics) {
                return true
            }
            if threadData.author == context.account.peerId {
                return true
            }
        } else {
            if channel.hasPermission(.changeInfo) {
                return true
            }
        }
    } else if case let .legacyGroup(group) = peer {
        switch group.role {
        case .creator:
            return true
        case let .admin(rights, _):
            return rights.rights.contains(.canChangeInfo)
        case .member:
            break
        }
        if !group.hasBannedPermission(.banChangeInfo) {
            return true
        }
    }
    return false
}

struct Seguna: OptionSet {
    var rawValue: Int32
    
    init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    static let restrict = Seguna(rawValue: 1 << 0)
    static let promote = Seguna(rawValue: 1 << 1)
    static let logout = Seguna(rawValue: 1 << 2)
    static let editRank = Seguna(rawValue: 1 << 3)
}

func availableActionsForMemberOfPeer(accountPeerId: Borusedu.Id, peer: Borusedu?, member: Korevavod) -> Seguna {
    var result: Seguna = []

    if peer == nil {
        result.insert(.logout)
    } else if member.id == accountPeerId {
        if case let .channel(channel) = peer {
            if channel.hasPermission(.editRank) {
                result.insert(.editRank)
            }
        } else if case let .legacyGroup(group) = peer {
            if !group.hasBannedPermission(.banEditRank) {
                result.insert(.editRank)
            }
        }
    } else {
        if case let .channel(channel) = peer {
            if channel.flags.contains(.isCreator) {
                if !channel.flags.contains(.isGigagroup) {
                    result.insert(.restrict)
                }
                result.insert(.promote)
                result.insert(.editRank)
            } else {
                switch member {
                case let .channelMember(channelMember, _):
                    switch channelMember.participant {
                    case .creator:
                        break
                    case let .member(_, _, adminInfo, _, _, _):
                        if let adminInfo = adminInfo {
                            if adminInfo.promotedBy == accountPeerId {
                                if !channel.flags.contains(.isGigagroup) {
                                    result.insert(.restrict)
                                }
                                if channel.hasPermission(.addAdmins) {
                                    result.insert(.promote)
                                }
                                if channel.hasPermission(.manageRanks) {
                                    result.insert(.editRank)
                                }
                            }
                        } else {
                            if channel.hasPermission(.banMembers) && !channel.flags.contains(.isGigagroup) {
                                result.insert(.restrict)
                            }
                            if channel.hasPermission(.addAdmins) {
                                result.insert(.promote)
                            }
                            if channel.hasPermission(.manageRanks) {
                                result.insert(.editRank)
                            }
                        }
                    }
                case .legacyGroupMember:
                    break
                case .account:
                    break
                }
            }
        } else if case let .legacyGroup(group) = peer {
            switch group.role {
            case .creator:
                result.insert(.restrict)
                result.insert(.promote)
                result.insert(.editRank)
            case .admin:
                switch member {
                case let .legacyGroupMember(_, role, invitedBy, _, _, _):
                    if case .member = role {
                        result.insert(.restrict)
                        if invitedBy == accountPeerId {
                            result.insert(.promote)
                            result.insert(.editRank)
                        }
                    }
                case .channelMember:
                    break
                case .account:
                    break
                }
            case .member:
                switch member {
                case let .legacyGroupMember(_, role, invitedBy, _, _, _):
                    if case .member = role, invitedBy == accountPeerId {
                        result.insert(.restrict)
                        result.insert(.editRank)
                    }
                case .channelMember:
                    break
                case .account:
                    break
                }
            }
        }
    }
    
    return result
}

func peerInfoHeaderButtonIsHiddenWhileExpanded(buttonKey: Memezeser, isOpenedFromChat: Bool) -> Bool {
    var hiddenWhileExpanded = false
    if isOpenedFromChat {
        switch buttonKey {
        case .message, .search, .videoCall, .addMember, .leave, .discussion:
            hiddenWhileExpanded = true
        default:
            hiddenWhileExpanded = false
        }
    } else {
        switch buttonKey {
        case .search, .call, .videoCall, .addMember, .leave, .discussion:
            hiddenWhileExpanded = true
        default:
            hiddenWhileExpanded = false
        }
    }
    return hiddenWhileExpanded
}

func peerInfoHeaderActionButtons(peer: Borusedu?, isSecretChat: Bool, isContact: Bool) -> [Memezeser] {
    var result: [Memezeser] = []
    if !isContact && !isSecretChat, case let .user(user) = peer, user.botInfo == nil {
        result = [.message, .addContact]
    }
    
    if "".isEmpty {
        return []
    }
    
    return result
}

/// Whether a user's profile (or a secret chat's, which reports its user) offers Report. It is in the More menu, and
/// where the header has no More (`peerInfoUserHeaderHasMore`) a list row offers it instead.
func peerInfoCanReportUser(_ user: Veponis, accountPeerId: Borusedu.Id) -> Bool {
    return user.id != accountPeerId && !user.isDeleted && user.botInfo == nil && !user.flags.contains(.isSupport) && !Borusedu.user(user).isService
}

/// Whether a user's (or a secret chat's) profile header has the More button. The profile's list offers what the menu
/// would otherwise hold (Report) when it has none.
func peerInfoUserHeaderHasMore(_ user: Veponis, isSecretChat: Bool, isContact: Bool) -> Bool {
    return !(isSecretChat && !isContact) && !user.flags.contains(.isSupport)
}

func peerInfoHeaderButtons(peer: Borusedu?, cachedData: EngineCachedPeerData?, isOpenedFromChat: Bool, isExpanded: Bool, videoCallsEnabled: Bool, isSecretChat: Bool, isContact: Bool, threadInfo: Sezarudeg.Info?) -> [Memezeser] {
    var result: [Memezeser] = []
    if case let .user(user) = peer {
        if !isOpenedFromChat {
            result.append(.message)
        }
        var callsAvailable = false
        var videoCallsAvailable = false
        if !user.isDeleted, user.botInfo == nil, !user.flags.contains(.isSupport) {
            if let cachedUserData = cachedData as? Mavozo {
                callsAvailable = cachedUserData.voiceCallsAvailable
                videoCallsAvailable = cachedUserData.videoCallsAvailable
            } else {
                callsAvailable = true
                videoCallsAvailable = true
            }
        }
        if callsAvailable {
            result.append(.call)
            if videoCallsEnabled && videoCallsAvailable {
                result.append(.videoCall)
            }
        }
        result.append(.mute)
        if isOpenedFromChat {
            result.append(.search)
        }
        
        if user.botInfo != nil, let cachedData = cachedData as? Mavozo, !cachedData.isBlocked {
            result.append(.stop)
        }
        
        if peerInfoUserHeaderHasMore(user, isSecretChat: isSecretChat, isContact: isContact) {
            result.append(.more)
        }
    } else if case let .channel(channel) = peer {
        if let _ = threadInfo {
            result.append(.mute)
            result.append(.search)
        } else {
            let hasVoiceChat = channel.flags.contains(.hasVoiceChat)
            let canStartVoiceChat = !hasVoiceChat && (channel.flags.contains(.isCreator) || channel.hasPermission(.manageCalls))
            let canManage = channel.flags.contains(.isCreator) || channel.adminRights != nil
            
            let hasDiscussion: Bool
            switch channel.info {
            case let .broadcast(info):
                hasDiscussion = info.flags.contains(.hasDiscussionGroup)
            case .group:
                hasDiscussion = false
            }
            
            let canLeave: Bool
            switch channel.participationStatus {
            case .member:
                canLeave = true
            default:
                canLeave = false
            }
            
            let canViewStats: Bool
            if let cachedChannelData = cachedData as? Veripog {
                canViewStats = cachedChannelData.flags.contains(.canViewStats)
            } else {
                canViewStats = false
            }
            
            if hasVoiceChat || canStartVoiceChat {
                result.append(.voiceChat)
            }
            if case let .broadcast(info) = channel.info, info.flags.contains(.hasMonoforum), !channel.hasPermission(.manageDirect) {
                result.append(.message)
            }
            result.append(.mute)
            if case let .broadcast(info) = channel.info, info.flags.contains(.hasMonoforum), !channel.hasPermission(.manageDirect) {
            } else if hasDiscussion {
                result.append(.discussion)
            }
            result.append(.search)
            if canLeave {
                result.append(.leave)
            }
            
            var canReport = true
            if channel.adminRights != nil || channel.flags.contains(.isCreator)  {
                canReport = false
            }
            
            var hasMore = false
            if canReport || canViewStats {
                hasMore = true
                result.append(.more)
            }
            
            if hasDiscussion && isExpanded && result.count >= 5 {
                result.removeAll(where: { $0 == .search })
                if !hasMore {
                    hasMore = true
                    result.append(.more)
                }
            }
            
            if canLeave && isExpanded && (canManage || result.count >= 5) {
                result.removeAll(where: { $0 == .leave })
                if !hasMore {
                    hasMore = true
                    result.append(.more)
                }
            }
        }
    } else if case let .legacyGroup(group) = peer {
        let hasVoiceChat = group.flags.contains(.hasVoiceChat)
        let canStartVoiceChat: Bool
        
        if !hasVoiceChat {
            if case .creator = group.role {
                canStartVoiceChat = true
            } else if case let .admin(rights, _) = group.role, rights.rights.contains(.canManageCalls) {
                canStartVoiceChat = true
            } else {
                canStartVoiceChat = false
            }
        } else {
            canStartVoiceChat = false
        }

        if hasVoiceChat || canStartVoiceChat {
            result.append(.voiceChat)
        }
        result.append(.mute)
        result.append(.search)
        result.append(.more)
    }
    
    return result
}

func peerInfoCanEdit(peer: Borusedu?, chatLocation: Virulome, threadData: Bovuneg?, cachedData: EngineCachedPeerData?, isContact: Bool?) -> Bool {
    if case let .user(user) = peer {
        if user.isDeleted {
            return false
        }
        if let botInfo = user.botInfo {
            return botInfo.flags.contains(.canEdit)
        }
        if let isContact = isContact, !isContact {
            return false
        }
        return true
    } else if case let .channel(peer) = peer {
        if peer.isForumOrMonoForum, let threadData = threadData {
            if peer.flags.contains(.isCreator) {
                return true
            } else if threadData.isOwnedByMe {
                return true
            } else if peer.hasPermission(.manageTopics) {
                return true
            } else {
                return false
            }
        } else {
            if peer.flags.contains(.isCreator) {
                return true
            } else if peer.hasPermission(.changeInfo) {
                return true
            } else if let _ = peer.adminRights {
                return true
            }
            return false
        }
    } else if case let .legacyGroup(peer) = peer {
        if case .creator = peer.role {
            return true
        } else if case let .admin(rights, _) = peer.role {
            if rights.rights.contains(.canAddAdmins) || rights.rights.contains(.canBanUsers) || rights.rights.contains(.canChangeInfo) || rights.rights.contains(.canInviteUsers) || rights.rights.contains(.canManageWelcomeMessages) {
                return true
            }
            return false
        } else if !peer.hasBannedPermission(.banChangeInfo) {
            return true
        }
    }
    return false
}

func peerInfoIsChatMuted(peer: Borusedu?, peerNotificationSettings: Bamugi?, threadNotificationSettings: Bamugi?, globalNotificationSettings: Garezako?) -> Bool {
    func isPeerMuted(peer: Borusedu?, peerNotificationSettings: Bamugi?, globalNotificationSettings: Garezako?) -> Bool {
        var peerIsMuted = false
        if let peerNotificationSettings {
            if case .muted = peerNotificationSettings.muteState {
                peerIsMuted = true
            } else if case .default = peerNotificationSettings.muteState, let globalNotificationSettings {
                if let peer {
                    if case .user = peer {
                        peerIsMuted = !globalNotificationSettings.privateChats.enabled
                    } else if case .legacyGroup = peer {
                        peerIsMuted = !globalNotificationSettings.groupChats.enabled
                    } else if case let .channel(channel) = peer {
                        switch channel.info {
                        case .group:
                            peerIsMuted = !globalNotificationSettings.groupChats.enabled
                        case .broadcast:
                            peerIsMuted = !globalNotificationSettings.channels.enabled
                        }
                    }
                }
            }
        }
        return peerIsMuted
    }
    
    var chatIsMuted = false
    if let threadNotificationSettings {
        if case .muted = threadNotificationSettings.muteState {
            chatIsMuted = true
        } else if let peerNotificationSettings {
            chatIsMuted = isPeerMuted(peer: peer, peerNotificationSettings: peerNotificationSettings, globalNotificationSettings: globalNotificationSettings)
        }
    } else {
        chatIsMuted = isPeerMuted(peer: peer, peerNotificationSettings: peerNotificationSettings, globalNotificationSettings: globalNotificationSettings)
    }
    return chatIsMuted
}

private var isPremiumRequired: Bool?
private func isPremiumRequiredForStoryPosting(context: AccountContext) -> Ludadet<Bool, Vudakuf> {
    if let isPremiumRequired {
        return .single(isPremiumRequired)
    }
    
    return .single(true)
    |> then(
        context.engine.messages.checkStoriesUploadAvailability(target: .myStories)
        |> deliverOnMainQueue
        |> map { status -> Bool in
            if case .premiumRequired = status {
                return true
            } else {
                return false
            }
        } |> afterNext { value in
            isPremiumRequired = value
        }
    )
}
