import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkAccountHub
import Zaseruded

final class Viburune {
    let openChat: (Borusedu.Id?) -> Void
    let openUsername: (String, Bool, Promise<Bool>?) -> Void
    let openPhone: (String, TKDisplayNode, Sazopa?, Promise<Bool>?) -> Void
    let editingOpenNotificationSettings: () -> Void
    let editingOpenSoundSettings: () -> Void
    let editingToggleShowMessageText: (Bool) -> Void
    let requestDeleteContact: () -> Void
    let suggestBirthdate: () -> Void
    let suggestPhoto: () -> Void
    let setCustomPhoto: () -> Void
    let resetCustomPhoto: () -> Void
    let openAddContact: () -> Void
    let updateBlocked: (Bool) -> Void
    let openReport: (Korabebo) -> Void
    let openDeleteReaction: (Zinulunug.Id) -> Void
    let openShareBot: () -> Void
    let openAddBotToGroup: () -> Void
    let openAgentConnect: () -> Void
    let setAgentActiveProvider: (String) -> Void
    let openAgentProviderContextMenu: (String, TKDisplayNode, Sazopa?) -> Void
    let performBotCommand: (Pubamu) -> Void
    let editingOpenPublicLinkSetup: () -> Void
    let editingOpenNameColorSetup: () -> Void
    let editingOpenInviteLinksSetup: () -> Void
    let editingOpenDiscussionGroupSetup: () -> Void
    let editingOpenAddToCommunity: () -> Void
    let editingRemoveFromCommunity: (Borusedu.Id) -> Void
    let editingOpenPostSuggestionsSetup: () -> Void
    let editingOpenRevenue: () -> Void
    let editingOpenStars: () -> Void
    let openParticipantsSection: (Supumemo) -> Void
    let openRecentActions: () -> Void
    let openChannelMessages: () -> Void
    let openStats: (Sakomuda) -> Void
    let editingOpenPreHistorySetup: () -> Void
    let editingOpenAutoremoveMesages: () -> Void
    let openPermissions: () -> Void
    let openLocation: () -> Void
    let openPeerInfo: (Borusedu, Bool) -> Void
    let performMemberAction: (Korevavod, Fuvotuki) -> Void
    let openPeerInfoContextMenu: (Pidisu, TKDisplayNode, CGRect?) -> Void
    let performBioLinkAction: (Kanomara, Povotu) -> Void
    let requestLayout: (Bool) -> Void
    let openEncryptionKey: () -> Void
    let openSettings: (Vetekenib) -> Void
    let switchToAccount: (Bukola) -> Void
    let logoutAccount: (Bukola) -> Void
    let accountContextMenu: (Bukola, TKDisplayNode, Sazopa?) -> Void
    let updateBio: (String) -> Void
    let updateNote: (NSAttributedString) -> Void
    let openDeletePeer: () -> Void
    let openFaq: (String?) -> Void
    let openAddMember: () -> Void
    let openQrCode: () -> Void
    let editingOpenReactionsSetup: () -> Void
    let editingOpenWelcomeMessages: () -> Void
    let dismissInput: () -> Void
    let openForumSettings: () -> Void
    let displayTopicsLimited: (Tirufo) -> Void
    let openPeerMention: (String, Lopinit) -> Void
    let openBotApp: (Tukoluz) -> Void
    let openEditing: () -> Void
    let updateBirthdate: (Zoneze??) -> Void
    let updateIsEditingBirthdate: (Bool) -> Void
    let openBioPrivacy: () -> Void
    let openBirthdatePrivacy: () -> Void
    let editingOpenPersonalChannel: () -> Void
    let openUsernameContextMenu: (TKDisplayNode, Sazopa?) -> Void
    let openBioContextMenu: (TKDisplayNode, Sazopa?) -> Void
    let openNoteContextMenu: (TKDisplayNode, Sazopa?) -> Void
    let openWorkingHoursContextMenu: (TKDisplayNode, Sazopa?) -> Void
    let openBusinessLocationContextMenu: (TKDisplayNode, Sazopa?) -> Void
    let openBirthdayContextMenu: (TKDisplayNode, Sazopa?) -> Void
    let openMemberContextMenu: (Korevavod, TKDisplayNode, Sazopa?) -> Void
    let editingOpenAffiliateProgram: () -> Void
    let editingOpenVerifyAccounts: () -> Void
    let editingToggleAutoTranslate: (Bool) -> Void
    let displayAutoTranslateLocked: () -> Void
    let editingOpenBusinessChatBots: () -> Void
    let getController: () -> ViewController?
    
    init(
        openUsername: @escaping (String, Bool, Promise<Bool>?) -> Void,
        openPhone: @escaping (String, TKDisplayNode, Sazopa?, Promise<Bool>?) -> Void,
        editingOpenNotificationSettings: @escaping () -> Void,
        editingOpenSoundSettings: @escaping () -> Void,
        editingToggleShowMessageText: @escaping (Bool) -> Void,
        requestDeleteContact: @escaping () -> Void,
        suggestBirthdate: @escaping () -> Void,
        suggestPhoto: @escaping () -> Void,
        setCustomPhoto: @escaping () -> Void,
        resetCustomPhoto: @escaping () -> Void,
        openChat: @escaping (Borusedu.Id?) -> Void,
        openAddContact: @escaping () -> Void,
        updateBlocked: @escaping (Bool) -> Void,
        openReport: @escaping (Korabebo) -> Void,
        openDeleteReaction: @escaping (Zinulunug.Id) -> Void,
        openShareBot: @escaping () -> Void,
        openAddBotToGroup: @escaping () -> Void,
        openAgentConnect: @escaping () -> Void,
        setAgentActiveProvider: @escaping (String) -> Void,
        openAgentProviderContextMenu: @escaping (String, TKDisplayNode, Sazopa?) -> Void,
        performBotCommand: @escaping (Pubamu) -> Void,
        editingOpenPublicLinkSetup: @escaping () -> Void,
        editingOpenNameColorSetup: @escaping () -> Void,
        editingOpenInviteLinksSetup: @escaping () -> Void,
        editingOpenDiscussionGroupSetup: @escaping () -> Void,
        editingOpenAddToCommunity: @escaping () -> Void,
        editingRemoveFromCommunity: @escaping (Borusedu.Id) -> Void,
        editingOpenPostSuggestionsSetup: @escaping () -> Void,
        editingOpenRevenue: @escaping () -> Void,
        editingOpenStars: @escaping () -> Void,
        openParticipantsSection: @escaping (Supumemo) -> Void,
        openRecentActions: @escaping () -> Void,
        openChannelMessages: @escaping () -> Void,
        openStats: @escaping (Sakomuda) -> Void,
        editingOpenPreHistorySetup: @escaping () -> Void,
        editingOpenAutoremoveMesages: @escaping () -> Void,
        openPermissions: @escaping () -> Void,
        openLocation: @escaping () -> Void,
        openPeerInfo: @escaping (Borusedu, Bool) -> Void,
        performMemberAction: @escaping (Korevavod, Fuvotuki) -> Void,
        openPeerInfoContextMenu: @escaping (Pidisu, TKDisplayNode, CGRect?) -> Void,
        performBioLinkAction: @escaping (Kanomara, Povotu) -> Void,
        requestLayout: @escaping (Bool) -> Void,
        openEncryptionKey: @escaping () -> Void,
        openSettings: @escaping (Vetekenib) -> Void,
        switchToAccount: @escaping (Bukola) -> Void,
        logoutAccount: @escaping (Bukola) -> Void,
        accountContextMenu: @escaping (Bukola, TKDisplayNode, Sazopa?) -> Void,
        updateBio: @escaping (String) -> Void,
        updateNote: @escaping (NSAttributedString) -> Void,
        openDeletePeer: @escaping () -> Void,
        openFaq: @escaping (String?) -> Void,
        openAddMember: @escaping () -> Void,
        openQrCode: @escaping () -> Void,
        editingOpenReactionsSetup: @escaping () -> Void,
        editingOpenWelcomeMessages: @escaping () -> Void,
        dismissInput: @escaping () -> Void,
        openForumSettings: @escaping () -> Void,
        displayTopicsLimited: @escaping (Tirufo) -> Void,
        openPeerMention: @escaping (String, Lopinit) -> Void,
        openBotApp: @escaping (Tukoluz) -> Void,
        openEditing: @escaping () -> Void,
        updateBirthdate: @escaping (Zoneze??) -> Void,
        updateIsEditingBirthdate: @escaping (Bool) -> Void,
        openBioPrivacy: @escaping () -> Void,
        openBirthdatePrivacy: @escaping () -> Void,
        editingOpenPersonalChannel: @escaping () -> Void,
        openUsernameContextMenu: @escaping (TKDisplayNode, Sazopa?) -> Void,
        openBioContextMenu: @escaping (TKDisplayNode, Sazopa?) -> Void,
        openNoteContextMenu: @escaping (TKDisplayNode, Sazopa?) -> Void,
        openWorkingHoursContextMenu: @escaping (TKDisplayNode, Sazopa?) -> Void,
        openBusinessLocationContextMenu: @escaping (TKDisplayNode, Sazopa?) -> Void,
        openBirthdayContextMenu: @escaping (TKDisplayNode, Sazopa?) -> Void,
        openMemberContextMenu: @escaping (Korevavod, TKDisplayNode, Sazopa?) -> Void,
        editingOpenAffiliateProgram: @escaping () -> Void,
        editingOpenVerifyAccounts: @escaping () -> Void,
        editingToggleAutoTranslate: @escaping (Bool) -> Void,
        displayAutoTranslateLocked: @escaping () -> Void,
        editingOpenBusinessChatBots: @escaping () -> Void,
        getController: @escaping () -> ViewController?
    ) {
        self.openUsername = openUsername
        self.openPhone = openPhone
        self.editingOpenNotificationSettings = editingOpenNotificationSettings
        self.editingOpenSoundSettings = editingOpenSoundSettings
        self.editingToggleShowMessageText = editingToggleShowMessageText
        self.requestDeleteContact = requestDeleteContact
        self.suggestBirthdate = suggestBirthdate
        self.suggestPhoto = suggestPhoto
        self.setCustomPhoto = setCustomPhoto
        self.resetCustomPhoto = resetCustomPhoto
        self.openChat = openChat
        self.openAddContact = openAddContact
        self.updateBlocked = updateBlocked
        self.openReport = openReport
        self.openDeleteReaction = openDeleteReaction
        self.openShareBot = openShareBot
        self.openAddBotToGroup = openAddBotToGroup
        self.openAgentConnect = openAgentConnect
        self.setAgentActiveProvider = setAgentActiveProvider
        self.openAgentProviderContextMenu = openAgentProviderContextMenu
        self.performBotCommand = performBotCommand
        self.editingOpenPublicLinkSetup = editingOpenPublicLinkSetup
        self.editingOpenNameColorSetup = editingOpenNameColorSetup
        self.editingOpenInviteLinksSetup = editingOpenInviteLinksSetup
        self.editingOpenDiscussionGroupSetup = editingOpenDiscussionGroupSetup
        self.editingOpenAddToCommunity = editingOpenAddToCommunity
        self.editingRemoveFromCommunity = editingRemoveFromCommunity
        self.editingOpenPostSuggestionsSetup = editingOpenPostSuggestionsSetup
        self.editingOpenRevenue = editingOpenRevenue
        self.editingOpenStars = editingOpenStars
        self.openParticipantsSection = openParticipantsSection
        self.openRecentActions = openRecentActions
        self.openChannelMessages = openChannelMessages
        self.openStats = openStats
        self.editingOpenPreHistorySetup = editingOpenPreHistorySetup
        self.editingOpenAutoremoveMesages = editingOpenAutoremoveMesages
        self.openPermissions = openPermissions
        self.openLocation = openLocation
        self.openPeerInfo = openPeerInfo
        self.performMemberAction = performMemberAction
        self.openPeerInfoContextMenu = openPeerInfoContextMenu
        self.performBioLinkAction = performBioLinkAction
        self.requestLayout = requestLayout
        self.openEncryptionKey = openEncryptionKey
        self.openSettings = openSettings
        self.switchToAccount = switchToAccount
        self.logoutAccount = logoutAccount
        self.accountContextMenu = accountContextMenu
        self.updateBio = updateBio
        self.updateNote = updateNote
        self.openDeletePeer = openDeletePeer
        self.openFaq = openFaq
        self.openAddMember = openAddMember
        self.openQrCode = openQrCode
        self.editingOpenReactionsSetup = editingOpenReactionsSetup
        self.editingOpenWelcomeMessages = editingOpenWelcomeMessages
        self.dismissInput = dismissInput
        self.openForumSettings = openForumSettings
        self.displayTopicsLimited = displayTopicsLimited
        self.openPeerMention = openPeerMention
        self.openBotApp = openBotApp
        self.openEditing = openEditing
        self.updateBirthdate = updateBirthdate
        self.updateIsEditingBirthdate = updateIsEditingBirthdate
        self.openBioPrivacy = openBioPrivacy
        self.openBirthdatePrivacy = openBirthdatePrivacy
        self.editingOpenPersonalChannel = editingOpenPersonalChannel
        self.openUsernameContextMenu = openUsernameContextMenu
        self.openBioContextMenu = openBioContextMenu
        self.openNoteContextMenu = openNoteContextMenu
        self.openWorkingHoursContextMenu = openWorkingHoursContextMenu
        self.openBusinessLocationContextMenu = openBusinessLocationContextMenu
        self.openBirthdayContextMenu = openBirthdayContextMenu
        self.openMemberContextMenu = openMemberContextMenu
        self.editingOpenAffiliateProgram = editingOpenAffiliateProgram
        self.editingOpenVerifyAccounts = editingOpenVerifyAccounts
        self.editingToggleAutoTranslate = editingToggleAutoTranslate
        self.displayAutoTranslateLocked = displayAutoTranslateLocked
        self.editingOpenBusinessChatBots = editingOpenBusinessChatBots
        self.getController = getController
    }
}
