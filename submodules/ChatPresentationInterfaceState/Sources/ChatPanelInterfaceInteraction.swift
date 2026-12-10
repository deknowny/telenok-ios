import Foundation
import UIKit
import TKRender
import TlkReactive
import TlkKernel
import TlkCanvas
import TlkAccountHub
import Fegimopov
import Sudased
import Vakozipi
import Repeliv

public enum Giluguvuf {
    case generic
    case pinnedMessage
}

public enum Sarupavi {
    case dismiss
    case preview
    case pause
    case send(viewOnce: Bool)
}

public final class Miguta {
    public let editingMessage: Ludadet<Float?, Vudakuf>
    public let startingBot: Ludadet<Bool, Vudakuf>
    public let unblockingPeer: Ludadet<Bool, Vudakuf>
    public let searching: Ludadet<Bool, Vudakuf>
    public let loadingMessage: Ludadet<Giluguvuf?, Vudakuf>
    public let inlineSearch: Ludadet<Bool, Vudakuf>
    
    public init(editingMessage: Ludadet<Float?, Vudakuf>, startingBot: Ludadet<Bool, Vudakuf>, unblockingPeer: Ludadet<Bool, Vudakuf>, searching: Ludadet<Bool, Vudakuf>, loadingMessage: Ludadet<Giluguvuf?, Vudakuf>, inlineSearch: Ludadet<Bool, Vudakuf>) {
        self.editingMessage = editingMessage
        self.startingBot = startingBot
        self.unblockingPeer = unblockingPeer
        self.searching = searching
        self.loadingMessage = loadingMessage
        self.inlineSearch = inlineSearch
    }
}

public enum Resivomi {
    case earlier
    case later
    case index(Int)
}

public enum Loleri {
    case mediaRecording
    case stickers
    case premiumVoiceMessages
}

public enum Tufonalat {
    case tooltip
    case alert
}

public enum Sazezoda {
    case original
    case translated
}

public final class Sagizenu {
    public enum Loriduno {
        case `default`
        case editMessage
        case editTime
        case editPrice
    }
    
    public let setupReplyMessage: (Zinulunug.Id?, Folivipib?, @escaping (Baseven, @escaping () -> Void) -> Void) -> Void
    public let setupEditMessage: (Zinulunug.Id?, @escaping (Baseven) -> Void) -> Void
    public let beginMessageSelection: ([Zinulunug.Id], @escaping (Baseven) -> Void) -> Void
    public let cancelMessageSelection: (Baseven) -> Void
    public let deleteSelectedMessages: (UIView?) -> Void
    public let reportSelectedMessages: () -> Void
    public let reportMessages: ([EngineRawMessage], Koroke?) -> Void
    public let blockMessageAuthor: (EngineRawMessage, Koroke?) -> Void
    public let deleteMessages: ([EngineRawMessage], Koroke?, @escaping (Zugatuni) -> Void) -> Void
    public let forwardSelectedMessages: () -> Void
    public let forwardCurrentForwardMessages: () -> Void
    public let forwardMessages: ([EngineRawMessage]) -> Void
    public let updateForwardOptionsState: ((Gupokuvuk) -> Gupokuvuk) -> Void
    public let presentForwardOptions: (UIView) -> Void
    public let presentReplyOptions: (UIView) -> Void
    public let presentLinkOptions: (UIView) -> Void
    public let presentSuggestPostOptions: () -> Void
    public let shareSelectedMessages: () -> Void
    public let updateTextInputStateAndMode: (@escaping (Kapegoka, Pulenip) -> (Kapegoka, Pulenip)) -> Void
    public let updateInputModeAndDismissedButtonKeyboardMessageId: ((ChatPresentationInterfaceState) -> (Pulenip, Zinulunug.Id?)) -> Void
    public let openStickers: () -> Void
    public let editMessage: () -> Void
    public let beginMessageSearch: (Tufuratil, String) -> Void
    public let dismissMessageSearch: () -> Void
    public let updateMessageSearch: (String) -> Void
    public let navigateMessageSearch: (Resivomi) -> Void
    public let openSearchResults: () -> Void
    public let openCalendarSearch: () -> Void
    public let toggleMembersSearch: (Bool) -> Void
    public let navigateToMessage: (Zinulunug.Id, Bool, Bool, Giluguvuf) -> Void
    public let navigateToChat: (Borusedu.Id) -> Void
    public let navigateToProfile: (Borusedu.Id) -> Void
    public let openPeerInfo: () -> Void
    public let togglePeerNotifications: () -> Void
    public let sendContextResult: (Nusamab, Razemago, TKDisplayNode, CGRect) -> Bool
    public let sendBotCommand: (EngineRawPeer, String) -> Void
    public let sendShortcut: (Int32) -> Void
    public let openEditShortcuts: () -> Void
    public let sendBotStart: (String?) -> Void
    public let botSwitchChatWithPayload: (Borusedu.Id, String) -> Void
    public let beginMediaRecording: (Bool) -> Void
    public let finishMediaRecording: (Sarupavi) -> Void
    public let stopMediaRecording: () -> Void
    public let stopIncomingStreamingMessage: () -> Void
    public let lockMediaRecording: () -> Void
    public let resumeMediaRecording: () -> Void
    public let deleteRecordedMedia: () -> Void
    public let sendRecordedMedia: (Bool, Bool) -> Void
    public let displayRestrictedInfo: (Loleri, Tufonalat) -> Void
    public let displayVideoUnmuteTip: (CGPoint?) -> Void
    public let switchMediaRecordingMode: () -> Void
    public let setupMessageAutoremoveTimeout: () -> Void
    public let sendSticker: (FileMediaReference, Bool, UIView?, CGRect?, CALayer?, [EngineItemCollectionId]) -> Bool
    public let editSticker: (Zozomeki) -> Void
    public let unblockPeer: () -> Void
    public let pinMessage: (Zinulunug.Id, Koroke?) -> Void
    public let unpinMessage: (Zinulunug.Id, Bool, Koroke?) -> Void
    public let unpinAllMessages: () -> Void
    public let openPinnedList: (Zinulunug.Id) -> Void
    public let shareAccountContact: () -> Void
    public let reportPeer: () -> Void
    public let presentPeerContact: () -> Void
    public let dismissReportPeer: () -> Void
    public let deleteChat: () -> Void
    public let beginCall: (Bool) -> Void
    public let toggleMessageStickerStarred: (Zinulunug.Id) -> Void
    public let presentController: (ViewController, Any?) -> Void
    public let presentControllerInCurrent: (ViewController, Any?) -> Void
    public let getNavigationController: () -> NavigationController?
    public let presentGlobalOverlayController: (ViewController, Any?) -> Void
    public let navigateFeed: () -> Void
    public let openGrouping: () -> Void
    public let toggleSilentPost: () -> Void
    public let requestUnvoteInMessage: (Zinulunug.Id) -> Void
    public let requestStopPollInMessage: (Zinulunug.Id) -> Void
    public let updateInputLanguage: (@escaping (String?) -> String?) -> Void
    public let unarchiveChat: () -> Void
    public let openLinkEditing: () -> Void
    public let openDateEditing: () -> Void
    public let displaySlowmodeTooltip: (UIView, CGRect) -> Void
    public let displaySendMessageOptions: (TKDisplayNode, Sazopa) -> Void
    public let openScheduledMessages: () -> Void
    public let displaySearchResultsTooltip: (TKDisplayNode, CGRect) -> Void
    public let unarchivePeer: () -> Void
    public let scrollToTop: () -> Void
    public let viewReplies: (Zinulunug.Id?, Delupivon) -> Void
    public let activatePinnedListPreview: (TKDisplayNode, Sazopa) -> Void
    public let editMessageMedia: (Zinulunug.Id, Bool) -> Void
    public let joinGroupCall: (Veripog.Rimiso) -> Void
    public let presentInviteMembers: () -> Void
    public let presentGigagroupHelp: () -> Void
    public let openMonoforum: () -> Void
    public let updateShowCommands: ((Bool) -> Bool) -> Void
    public let updateShowSendAsPeers: ((Bool) -> Bool) -> Void
    public let openInviteRequests: () -> Void
    public let openSendAsPeer: (TKDisplayNode, Sazopa?) -> Void
    public let presentChatRequestAdminInfo: () -> Void
    public let displayCopyProtectionTip: (UIView, Bool) -> Void
    public let openWebView: (String, String, Bool, Gopeza) -> Void
    public let updateShowWebView: ((Bool) -> Bool) -> Void
    public let insertText: (NSAttributedString) -> Void
    public let backwardsDeleteText: () -> Void
    public let restartTopic: () -> Void
    public let toggleTranslation: (Sazezoda) -> Void
    public let changeTranslationLanguage: (String) -> Void
    public let addDoNotTranslateLanguage: (String) -> Void
    public let hideTranslationPanel: () -> Void
    public let openPremiumGift: () -> Void
    public let openSuggestPost: (EngineRawMessage?, Loriduno) -> Void
    public let openPremiumRequiredForMessaging: () -> Void
    public let openStarsPurchase: (Int64?) -> Void
    public let openMessagePayment: () -> Void
    public let updateHistoryFilter: ((ChatPresentationInterfaceState.Dunipa?) -> ChatPresentationInterfaceState.Dunipa?) -> Void
    public let updateChatLocationThread: (Int64?, Sakepimov?) -> Void
    public let toggleChatSidebarMode: () -> Void
    public let updateDisplayHistoryFilterAsList: (Bool) -> Void
    public let openBoostToUnrestrict: () -> Void
    public let updateRecordingTrimRange: (Double, Double, Bool, Bool) -> Void
    public let dismissAllTooltips: () -> Void
    public let editTodoMessage: (Zinulunug.Id, Int32?, Bool) -> Void
    public let dismissUrlPreview: () -> Void
    public let dismissForwardMessages: () -> Void
    public let dismissSuggestPost: () -> Void
    public let displayUndo: (Lubegaz) -> Void
    public let presentInputTextTranslation: (NSAttributedString, @escaping (NSAttributedString) -> Void) -> Void
    public let sendEmoji: (String, Dopekomol, Bool) -> Void
    public let openAICompose: () -> Void
    public let openExpandedInput: () -> Void
    public let openSetPeerAvatar: () -> Void
    public let requestLayout: (Baseven) -> Void
    public let chatController: () -> ViewController?
    public let statuses: Miguta?
        
    public init(
        setupReplyMessage: @escaping (Zinulunug.Id?, Folivipib?, @escaping (Baseven, @escaping () -> Void) -> Void) -> Void,
        setupEditMessage: @escaping (Zinulunug.Id?, @escaping (Baseven) -> Void) -> Void,
        beginMessageSelection: @escaping ([Zinulunug.Id], @escaping (Baseven) -> Void) -> Void,
        cancelMessageSelection: @escaping (Baseven) -> Void,
        deleteSelectedMessages: @escaping (UIView?) -> Void,
        reportSelectedMessages: @escaping () -> Void,
        reportMessages: @escaping ([EngineRawMessage], Koroke?) -> Void,
        blockMessageAuthor: @escaping (EngineRawMessage, Koroke?) -> Void,
        deleteMessages: @escaping ([EngineRawMessage], Koroke?, @escaping (Zugatuni) -> Void) -> Void,
        forwardSelectedMessages: @escaping () -> Void,
        forwardCurrentForwardMessages: @escaping () -> Void,
        forwardMessages: @escaping ([EngineRawMessage]) -> Void,
        updateForwardOptionsState: @escaping ((Gupokuvuk) -> Gupokuvuk) -> Void,
        presentForwardOptions: @escaping (UIView) -> Void,
        presentReplyOptions: @escaping (UIView) -> Void,
        presentLinkOptions: @escaping (UIView) -> Void,
        presentSuggestPostOptions: @escaping () -> Void,
        shareSelectedMessages: @escaping () -> Void,
        updateTextInputStateAndMode: @escaping ((Kapegoka, Pulenip) -> (Kapegoka, Pulenip)) -> Void,
        updateInputModeAndDismissedButtonKeyboardMessageId: @escaping ((ChatPresentationInterfaceState) -> (Pulenip, Zinulunug.Id?)) -> Void,
        openStickers: @escaping () -> Void,
        editMessage: @escaping () -> Void,
        beginMessageSearch: @escaping (Tufuratil, String) -> Void,
        dismissMessageSearch: @escaping () -> Void,
        updateMessageSearch: @escaping (String) -> Void,
        openSearchResults: @escaping () -> Void,
        navigateMessageSearch: @escaping (Resivomi) -> Void,
        openCalendarSearch: @escaping () -> Void,
        toggleMembersSearch: @escaping (Bool) -> Void,
        navigateToMessage: @escaping (Zinulunug.Id, Bool, Bool, Giluguvuf) -> Void,
        navigateToChat: @escaping (Borusedu.Id) -> Void,
        navigateToProfile: @escaping (Borusedu.Id) -> Void,
        openPeerInfo: @escaping () -> Void,
        togglePeerNotifications: @escaping () -> Void,
        sendContextResult: @escaping (Nusamab, Razemago, TKDisplayNode, CGRect) -> Bool,
        sendBotCommand: @escaping (EngineRawPeer, String) -> Void,
        sendShortcut: @escaping (Int32) -> Void,
        openEditShortcuts: @escaping () -> Void,
        sendBotStart: @escaping (String?) -> Void,
        botSwitchChatWithPayload: @escaping (Borusedu.Id, String) -> Void,
        beginMediaRecording: @escaping (Bool) -> Void,
        finishMediaRecording: @escaping (Sarupavi) -> Void,
        stopMediaRecording: @escaping () -> Void,
        stopIncomingStreamingMessage: @escaping () -> Void,
        lockMediaRecording: @escaping () -> Void,
        resumeMediaRecording: @escaping () -> Void,
        deleteRecordedMedia: @escaping () -> Void,
        sendRecordedMedia: @escaping (Bool, Bool) -> Void,
        displayRestrictedInfo: @escaping (Loleri, Tufonalat) -> Void,
        displayVideoUnmuteTip: @escaping (CGPoint?) -> Void,
        switchMediaRecordingMode: @escaping () -> Void,
        setupMessageAutoremoveTimeout: @escaping () -> Void,
        sendSticker: @escaping (FileMediaReference, Bool, UIView?, CGRect?, CALayer?, [EngineItemCollectionId]) -> Bool,
        editSticker: @escaping (Zozomeki) -> Void,
        unblockPeer: @escaping () -> Void,
        pinMessage: @escaping (Zinulunug.Id, Koroke?) -> Void,
        unpinMessage: @escaping (Zinulunug.Id, Bool, Koroke?) -> Void,
        unpinAllMessages: @escaping () -> Void,
        openPinnedList: @escaping (Zinulunug.Id) -> Void,
        shareAccountContact: @escaping () -> Void,
        reportPeer: @escaping () -> Void,
        presentPeerContact: @escaping () -> Void,
        dismissReportPeer: @escaping () -> Void,
        deleteChat: @escaping () -> Void,
        beginCall: @escaping (Bool) -> Void,
        toggleMessageStickerStarred: @escaping (Zinulunug.Id) -> Void,
        presentController: @escaping (ViewController, Any?) -> Void,
        presentControllerInCurrent: @escaping (ViewController, Any?) -> Void,
        getNavigationController: @escaping () -> NavigationController?,
        presentGlobalOverlayController: @escaping (ViewController, Any?) -> Void,
        navigateFeed: @escaping () -> Void,
        openGrouping: @escaping () -> Void,
        toggleSilentPost: @escaping () -> Void,
        requestUnvoteInMessage: @escaping (Zinulunug.Id) -> Void,
        requestStopPollInMessage: @escaping (Zinulunug.Id) -> Void,
        updateInputLanguage: @escaping ((String?) -> String?) -> Void,
        unarchiveChat: @escaping () -> Void,
        openLinkEditing: @escaping () -> Void,
        openDateEditing: @escaping () -> Void,
        displaySlowmodeTooltip: @escaping (UIView, CGRect) -> Void,
        displaySendMessageOptions: @escaping (TKDisplayNode, Sazopa) -> Void,
        openScheduledMessages: @escaping () -> Void,
        displaySearchResultsTooltip: @escaping (TKDisplayNode, CGRect) -> Void,
        unarchivePeer: @escaping () -> Void,
        scrollToTop: @escaping () -> Void,
        viewReplies: @escaping (Zinulunug.Id?, Delupivon) -> Void,
        activatePinnedListPreview: @escaping (TKDisplayNode, Sazopa) -> Void,
        joinGroupCall: @escaping (Veripog.Rimiso) -> Void,
        presentInviteMembers: @escaping () -> Void,
        presentGigagroupHelp: @escaping () -> Void,
        openMonoforum: @escaping () -> Void,
        editMessageMedia: @escaping (Zinulunug.Id, Bool) -> Void,
        updateShowCommands: @escaping ((Bool) -> Bool) -> Void,
        updateShowSendAsPeers: @escaping ((Bool) -> Bool) -> Void,
        openInviteRequests: @escaping () -> Void,
        openSendAsPeer: @escaping (TKDisplayNode, Sazopa?) -> Void,
        presentChatRequestAdminInfo: @escaping () -> Void,
        displayCopyProtectionTip: @escaping (UIView, Bool) -> Void,
        openWebView: @escaping (String, String, Bool, Gopeza) -> Void,
        updateShowWebView: @escaping ((Bool) -> Bool) -> Void,
        insertText: @escaping (NSAttributedString) -> Void,
        backwardsDeleteText: @escaping () -> Void,
        restartTopic: @escaping () -> Void,
        toggleTranslation:  @escaping (Sazezoda) -> Void,
        changeTranslationLanguage: @escaping (String) -> Void,
        addDoNotTranslateLanguage:  @escaping (String) -> Void,
        hideTranslationPanel:  @escaping () -> Void,
        openPremiumGift: @escaping () -> Void,
        openSuggestPost: @escaping (EngineRawMessage?, Loriduno) -> Void,
        openPremiumRequiredForMessaging: @escaping () -> Void,
        openStarsPurchase: @escaping (Int64?) -> Void,
        openMessagePayment: @escaping () -> Void,
        openBoostToUnrestrict: @escaping () -> Void,
        updateRecordingTrimRange: @escaping (Double, Double, Bool, Bool) -> Void,
        dismissAllTooltips: @escaping () -> Void,
        editTodoMessage: @escaping (Zinulunug.Id, Int32?, Bool) -> Void,
        dismissUrlPreview: @escaping () -> Void,
        dismissForwardMessages: @escaping () -> Void,
        dismissSuggestPost: @escaping () -> Void,
        displayUndo: @escaping (Lubegaz) -> Void,
        presentInputTextTranslation: @escaping (NSAttributedString, @escaping (NSAttributedString) -> Void) -> Void,
        sendEmoji: @escaping (String, Dopekomol, Bool) -> Void,
        openAICompose: @escaping () -> Void,
        openExpandedInput: @escaping () -> Void,
        openSetPeerAvatar: @escaping () -> Void,
        updateHistoryFilter: @escaping ((ChatPresentationInterfaceState.Dunipa?) -> ChatPresentationInterfaceState.Dunipa?) -> Void,
        updateChatLocationThread: @escaping (Int64?, Sakepimov?) -> Void,
        toggleChatSidebarMode: @escaping () -> Void,
        updateDisplayHistoryFilterAsList: @escaping (Bool) -> Void,
        requestLayout: @escaping (Baseven) -> Void,
        chatController: @escaping () -> ViewController?,
        statuses: Miguta?
    ) {
        self.setupReplyMessage = setupReplyMessage
        self.setupEditMessage = setupEditMessage
        self.beginMessageSelection = beginMessageSelection
        self.cancelMessageSelection = cancelMessageSelection
        self.deleteSelectedMessages = deleteSelectedMessages
        self.reportSelectedMessages = reportSelectedMessages
        self.reportMessages = reportMessages
        self.blockMessageAuthor = blockMessageAuthor
        self.deleteMessages = deleteMessages
        self.forwardSelectedMessages = forwardSelectedMessages
        self.forwardCurrentForwardMessages = forwardCurrentForwardMessages
        self.forwardMessages = forwardMessages
        self.updateForwardOptionsState = updateForwardOptionsState
        self.presentForwardOptions = presentForwardOptions
        self.presentReplyOptions = presentReplyOptions
        self.presentLinkOptions = presentLinkOptions
        self.presentSuggestPostOptions = presentSuggestPostOptions
        self.shareSelectedMessages = shareSelectedMessages
        self.updateTextInputStateAndMode = updateTextInputStateAndMode
        self.updateInputModeAndDismissedButtonKeyboardMessageId = updateInputModeAndDismissedButtonKeyboardMessageId
        self.openStickers = openStickers
        self.editMessage = editMessage
        self.beginMessageSearch = beginMessageSearch
        self.dismissMessageSearch = dismissMessageSearch
        self.updateMessageSearch = updateMessageSearch
        self.openSearchResults = openSearchResults
        self.navigateMessageSearch = navigateMessageSearch
        self.openCalendarSearch = openCalendarSearch
        self.toggleMembersSearch = toggleMembersSearch
        self.navigateToMessage = navigateToMessage
        self.navigateToChat = navigateToChat
        self.navigateToProfile = navigateToProfile
        self.openPeerInfo = openPeerInfo
        self.togglePeerNotifications = togglePeerNotifications
        self.sendContextResult = sendContextResult
        self.sendBotCommand = sendBotCommand
        self.sendShortcut = sendShortcut
        self.openEditShortcuts = openEditShortcuts
        self.sendBotStart = sendBotStart
        self.botSwitchChatWithPayload = botSwitchChatWithPayload
        self.beginMediaRecording = beginMediaRecording
        self.finishMediaRecording = finishMediaRecording
        self.stopMediaRecording = stopMediaRecording
        self.stopIncomingStreamingMessage = stopIncomingStreamingMessage
        self.lockMediaRecording = lockMediaRecording
        self.resumeMediaRecording = resumeMediaRecording
        self.deleteRecordedMedia = deleteRecordedMedia
        self.sendRecordedMedia = sendRecordedMedia
        self.displayRestrictedInfo = displayRestrictedInfo
        self.displayVideoUnmuteTip = displayVideoUnmuteTip
        self.switchMediaRecordingMode = switchMediaRecordingMode
        self.setupMessageAutoremoveTimeout = setupMessageAutoremoveTimeout
        self.sendSticker = sendSticker
        self.editSticker = editSticker
        self.unblockPeer = unblockPeer
        self.pinMessage = pinMessage
        self.unpinMessage = unpinMessage
        self.unpinAllMessages = unpinAllMessages
        self.openPinnedList = openPinnedList
        self.shareAccountContact = shareAccountContact
        self.reportPeer = reportPeer
        self.presentPeerContact = presentPeerContact
        self.dismissReportPeer = dismissReportPeer
        self.deleteChat = deleteChat
        self.beginCall = beginCall
        self.toggleMessageStickerStarred = toggleMessageStickerStarred
        self.presentController = presentController
        self.presentControllerInCurrent = presentControllerInCurrent
        self.getNavigationController = getNavigationController
        self.presentGlobalOverlayController = presentGlobalOverlayController
        self.navigateFeed = navigateFeed
        self.openGrouping = openGrouping
        self.toggleSilentPost = toggleSilentPost
        self.requestUnvoteInMessage = requestUnvoteInMessage
        self.requestStopPollInMessage = requestStopPollInMessage
        self.updateInputLanguage = updateInputLanguage
        self.unarchiveChat = unarchiveChat
        self.openLinkEditing = openLinkEditing
        self.openDateEditing = openDateEditing
        self.displaySlowmodeTooltip = displaySlowmodeTooltip
        self.displaySendMessageOptions = displaySendMessageOptions
        self.openScheduledMessages = openScheduledMessages
        self.displaySearchResultsTooltip = displaySearchResultsTooltip
        self.unarchivePeer = unarchivePeer
        self.scrollToTop = scrollToTop
        self.viewReplies = viewReplies
        self.activatePinnedListPreview = activatePinnedListPreview
        self.editMessageMedia = editMessageMedia
        self.joinGroupCall = joinGroupCall
        self.presentInviteMembers = presentInviteMembers
        self.presentGigagroupHelp = presentGigagroupHelp
        self.openMonoforum = openMonoforum
        self.updateShowCommands = updateShowCommands
        self.updateShowSendAsPeers = updateShowSendAsPeers
        self.openInviteRequests = openInviteRequests
        self.openSendAsPeer = openSendAsPeer
        self.presentChatRequestAdminInfo = presentChatRequestAdminInfo
        self.displayCopyProtectionTip = displayCopyProtectionTip
        self.openWebView = openWebView
        self.updateShowWebView = updateShowWebView
        self.insertText = insertText
        self.backwardsDeleteText = backwardsDeleteText
        self.restartTopic = restartTopic
        self.toggleTranslation = toggleTranslation
        self.changeTranslationLanguage = changeTranslationLanguage
        self.addDoNotTranslateLanguage = addDoNotTranslateLanguage
        self.hideTranslationPanel = hideTranslationPanel
        self.openPremiumGift = openPremiumGift
        self.openSuggestPost = openSuggestPost
        self.openPremiumRequiredForMessaging = openPremiumRequiredForMessaging
        self.openStarsPurchase = openStarsPurchase
        self.openMessagePayment = openMessagePayment
        self.openBoostToUnrestrict = openBoostToUnrestrict
        self.updateRecordingTrimRange = updateRecordingTrimRange
        self.dismissAllTooltips = dismissAllTooltips
        self.editTodoMessage = editTodoMessage
        self.dismissUrlPreview = dismissUrlPreview
        self.dismissForwardMessages = dismissForwardMessages
        self.dismissSuggestPost = dismissSuggestPost
        self.displayUndo = displayUndo
        self.presentInputTextTranslation = presentInputTextTranslation
        self.sendEmoji = sendEmoji
        self.openAICompose = openAICompose
        self.openExpandedInput = openExpandedInput
        self.openSetPeerAvatar = openSetPeerAvatar
        self.updateHistoryFilter = updateHistoryFilter
        self.updateChatLocationThread = updateChatLocationThread
        self.toggleChatSidebarMode = toggleChatSidebarMode
        self.updateDisplayHistoryFilterAsList = updateDisplayHistoryFilterAsList
        self.requestLayout = requestLayout

        self.chatController = chatController
        self.statuses = statuses
    }
    
    public convenience init(
        updateTextInputStateAndMode: @escaping ((Kapegoka, Pulenip) -> (Kapegoka, Pulenip)) -> Void,
        updateInputModeAndDismissedButtonKeyboardMessageId: @escaping ((ChatPresentationInterfaceState) -> (Pulenip, Zinulunug.Id?)) -> Void,
        openLinkEditing: @escaping () -> Void
    ) {
        self.init(setupReplyMessage: { _, _, _ in
        }, setupEditMessage: { _, _ in
        }, beginMessageSelection: { _, _ in
        }, cancelMessageSelection: { _ in
        }, deleteSelectedMessages: { _ in
        }, reportSelectedMessages: {
        }, reportMessages: { _, _ in
        }, blockMessageAuthor: { _, _ in
        }, deleteMessages: { _, _, f in
            f(.default)
        }, forwardSelectedMessages: {
        }, forwardCurrentForwardMessages: {
        }, forwardMessages: { _ in
        }, updateForwardOptionsState: { _ in
        }, presentForwardOptions: { _ in
        }, presentReplyOptions: { _ in
        }, presentLinkOptions: { _ in
        }, presentSuggestPostOptions: {
        }, shareSelectedMessages: {
        }, updateTextInputStateAndMode: updateTextInputStateAndMode, updateInputModeAndDismissedButtonKeyboardMessageId: updateInputModeAndDismissedButtonKeyboardMessageId, openStickers: {
        }, editMessage: {
        }, beginMessageSearch: { _, _ in
        }, dismissMessageSearch: {
        }, updateMessageSearch: { _ in
        }, openSearchResults: {
        }, navigateMessageSearch: { _ in
        }, openCalendarSearch: {
        }, toggleMembersSearch: { _ in
        }, navigateToMessage: { _, _, _, _ in
        }, navigateToChat: { _ in
        }, navigateToProfile: { _ in
        }, openPeerInfo: {
        }, togglePeerNotifications: {
        }, sendContextResult: { _, _, _, _ in
            return false
        }, sendBotCommand: { _, _ in
        }, sendShortcut: { _ in
        }, openEditShortcuts: {
        }, sendBotStart: { _ in
        }, botSwitchChatWithPayload: { _, _ in
        }, beginMediaRecording: { _ in
        }, finishMediaRecording: { _ in
        }, stopMediaRecording: {
        }, stopIncomingStreamingMessage: {
        }, lockMediaRecording: {
        }, resumeMediaRecording: {
        }, deleteRecordedMedia: {
        }, sendRecordedMedia: { _, _ in
        }, displayRestrictedInfo: { _, _ in
        }, displayVideoUnmuteTip: { _ in
        }, switchMediaRecordingMode: {
        }, setupMessageAutoremoveTimeout: {
        }, sendSticker: { _, _, _, _, _, _ in
            return false
        }, editSticker: { _ in
        }, unblockPeer: {
        }, pinMessage: { _, _ in
        }, unpinMessage: { _, _, _ in
        }, unpinAllMessages: {
        }, openPinnedList: { _ in
        }, shareAccountContact: {
        }, reportPeer: {
        }, presentPeerContact: {
        }, dismissReportPeer: {
        }, deleteChat: {
        }, beginCall: { _ in
        }, toggleMessageStickerStarred: { _ in
        }, presentController: { _, _ in
        }, presentControllerInCurrent: { _, _ in
        }, getNavigationController: {
            return nil
        }, presentGlobalOverlayController: { _, _ in
        }, navigateFeed: {
        }, openGrouping: {
        }, toggleSilentPost: {
        }, requestUnvoteInMessage: { _ in
        }, requestStopPollInMessage: { _ in
        }, updateInputLanguage: { _ in
        }, unarchiveChat: {
        }, openLinkEditing: openLinkEditing, openDateEditing: {
        }, displaySlowmodeTooltip: { _, _ in
        }, displaySendMessageOptions: { _, _ in
        }, openScheduledMessages: {
        }, displaySearchResultsTooltip: { _, _ in
        }, unarchivePeer: {
        }, scrollToTop: {
        }, viewReplies: { _, _ in
        }, activatePinnedListPreview: { _, _ in
        }, joinGroupCall: { _ in
        }, presentInviteMembers: {
        }, presentGigagroupHelp: {
        }, openMonoforum: {
        }, editMessageMedia: { _, _ in
        }, updateShowCommands: { _ in
        }, updateShowSendAsPeers: { _ in
        }, openInviteRequests: {
        }, openSendAsPeer:  { _, _ in
        }, presentChatRequestAdminInfo: {
        }, displayCopyProtectionTip: { _, _ in
        }, openWebView: { _, _, _, _ in
        }, updateShowWebView: { _ in
        }, insertText: { _ in
        }, backwardsDeleteText: {
        }, restartTopic: {
        }, toggleTranslation: { _ in
        }, changeTranslationLanguage: { _ in
        }, addDoNotTranslateLanguage: { _ in
        }, hideTranslationPanel: {
        }, openPremiumGift: {
        }, openSuggestPost: { _, _ in
        }, openPremiumRequiredForMessaging: {
        }, openStarsPurchase: { _ in
        }, openMessagePayment: {
        }, openBoostToUnrestrict: {
        }, updateRecordingTrimRange: { _, _, _, _ in
        }, dismissAllTooltips: {
        }, editTodoMessage: { _, _, _ in
        }, dismissUrlPreview: {
        }, dismissForwardMessages: {
        }, dismissSuggestPost: {
        }, displayUndo: { _ in
        }, presentInputTextTranslation: { _, _ in
        }, sendEmoji: { _, _, _ in
        }, openAICompose: {
        }, openExpandedInput: {
        }, openSetPeerAvatar: {
        }, updateHistoryFilter: { _ in
        }, updateChatLocationThread: { _, _ in
        }, toggleChatSidebarMode: {
        }, updateDisplayHistoryFilterAsList: { _ in
        }, requestLayout: { _ in
        }, chatController: {
            return nil
        }, statuses: nil)
    }
}
