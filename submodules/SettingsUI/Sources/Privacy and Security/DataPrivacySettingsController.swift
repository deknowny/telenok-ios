import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Tasemeka
import Vakozipi
import Gitatodin
import Tebomoza
import Genipe

private final class Masagot {
    let account: Account
    let clearPaymentInfo: () -> Void
    let updateSecretChatLinkPreviews: (Bool) -> Void
    let deleteContacts: () -> Void
    let updateSyncContacts: (Bool) -> Void
    let updateSuggestFrequentContacts: (Bool) -> Void
    let deleteCloudDrafts: () -> Void
    let openBotListSettings: () -> Void
    
    init(account: Account, clearPaymentInfo: @escaping () -> Void, updateSecretChatLinkPreviews: @escaping (Bool) -> Void, deleteContacts: @escaping () -> Void, updateSyncContacts: @escaping (Bool) -> Void, updateSuggestFrequentContacts: @escaping (Bool) -> Void, deleteCloudDrafts: @escaping () -> Void, openBotListSettings: @escaping () -> Void) {
        self.account = account
        self.clearPaymentInfo = clearPaymentInfo
        self.updateSecretChatLinkPreviews = updateSecretChatLinkPreviews
        self.deleteContacts = deleteContacts
        self.updateSyncContacts = updateSyncContacts
        self.updateSuggestFrequentContacts = updateSuggestFrequentContacts
        self.deleteCloudDrafts = deleteCloudDrafts
        self.openBotListSettings = openBotListSettings
    }
}

private enum Pinubub: Int32 {
    case contacts
    case frequentContacts
    case chats
    case payments
    case secretChats
    case bots
}

public enum Tezolakil: Fikevos, Equatable {
    case deleteSynced
    case syncContacts
    case suggestContacts
    case deleteCloudDrafts
    case clearPaymentInfo
    case linkPreviews
    
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Tezolakil, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Rutavan: Besuda {
    case contactsHeader(Totetudes, String)
    case deleteContacts(Totetudes, String, Bool)
    case syncContacts(Totetudes, String, Bool)
    case syncContactsInfo(Totetudes, String)
    
    case frequentContacts(Totetudes, String, Bool)
    case frequentContactsInfo(Totetudes, String)
    
    case chatsHeader(Totetudes, String)
    case deleteCloudDrafts(Totetudes, String, Bool)
    
    case paymentHeader(Totetudes, String)
    case clearPaymentInfo(Totetudes, String, Bool)
    case paymentInfo(Totetudes, String)
    
    case secretChatLinkPreviewsHeader(Totetudes, String)
    case secretChatLinkPreviews(Totetudes, String, Bool)
    case secretChatLinkPreviewsInfo(Totetudes, String)
    
    case botList
    
    var section: ItemListSectionId {
        switch self {
        case .contactsHeader, .deleteContacts, .syncContacts, .syncContactsInfo:
            return Pinubub.contacts.rawValue
        case .frequentContacts, .frequentContactsInfo:
            return Pinubub.frequentContacts.rawValue
        case .chatsHeader, .deleteCloudDrafts:
            return Pinubub.chats.rawValue
        case .paymentHeader, .clearPaymentInfo, .paymentInfo:
            return Pinubub.payments.rawValue
        case .secretChatLinkPreviewsHeader, .secretChatLinkPreviews, .secretChatLinkPreviewsInfo:
            return Pinubub.secretChats.rawValue
        case .botList:
            return Pinubub.bots.rawValue
        }
    }
    
    var stableId: Int32 {
        switch self {
        case .contactsHeader:
            return 0
        case .deleteContacts:
            return 1
        case .syncContacts:
            return 2
        case .syncContactsInfo:
            return 3
            
        case .frequentContacts:
            return 4
        case .frequentContactsInfo:
            return 5
            
        case .chatsHeader:
            return 6
        case .deleteCloudDrafts:
            return 7
            
        case .paymentHeader:
            return 8
        case .clearPaymentInfo:
            return 9
        case .paymentInfo:
            return 10
            
        case .secretChatLinkPreviewsHeader:
            return 11
        case .secretChatLinkPreviews:
            return 12
        case .secretChatLinkPreviewsInfo:
            return 13
            
        case .botList:
            return 14
        }
    }
    
    static func ==(lhs: Rutavan, rhs: Rutavan) -> Bool {
        switch lhs {
        case let .contactsHeader(lhsTheme, lhsText):
            if case let .contactsHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .deleteContacts(lhsTheme, lhsText, lhsEnabled):
            if case let .deleteContacts(rhsTheme, rhsText, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEnabled == rhsEnabled {
                return true
            } else {
                return false
            }
        case let .syncContacts(lhsTheme, lhsText, lhsEnabled):
            if case let .syncContacts(rhsTheme, rhsText, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEnabled == rhsEnabled {
                return true
            } else {
                return false
            }
        case let .syncContactsInfo(lhsTheme, lhsText):
            if case let .syncContactsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .frequentContacts(lhsTheme, lhsText, lhsEnabled):
            if case let .frequentContacts(rhsTheme, rhsText, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEnabled == rhsEnabled {
                return true
            } else {
                return false
            }
        case let .frequentContactsInfo(lhsTheme, lhsText):
            if case let .frequentContactsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .chatsHeader(lhsTheme, lhsText):
            if case let .chatsHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .deleteCloudDrafts(lhsTheme, lhsText, lhsEnabled):
            if case let .deleteCloudDrafts(rhsTheme, rhsText, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEnabled == rhsEnabled {
                return true
            } else {
                return false
            }
        case let .paymentHeader(lhsTheme, lhsText):
            if case let .paymentHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .clearPaymentInfo(lhsTheme, lhsText, lhsEnabled):
            if case let .clearPaymentInfo(rhsTheme, rhsText, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEnabled == rhsEnabled {
                return true
            } else {
                return false
            }
        case let .paymentInfo(lhsTheme, lhsText):
            if case let .paymentInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .secretChatLinkPreviewsHeader(lhsTheme, lhsText):
            if case let .secretChatLinkPreviewsHeader(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .secretChatLinkPreviews(lhsTheme, lhsText, lhsEnabled):
            if case let .secretChatLinkPreviews(rhsTheme, rhsText, rhsEnabled) = rhs, lhsTheme === rhsTheme, lhsText == rhsText, lhsEnabled == rhsEnabled {
                return true
            } else {
                return false
            }
        case let .secretChatLinkPreviewsInfo(lhsTheme, lhsText):
            if case let .secretChatLinkPreviewsInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case .botList:
            if case .botList = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Rutavan, rhs: Rutavan) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Masagot
        switch self {
        case let .contactsHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .deleteContacts(_, text, value):
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: value ? .generic : .disabled, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                arguments.deleteContacts()
            }, tag: Tezolakil.deleteSynced)
        case let .syncContacts(_, text, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                arguments.updateSyncContacts(updatedValue)
            }, tag: Tezolakil.syncContacts)
        case let .syncContactsInfo(_, text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .frequentContacts(_, text, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, enableInteractiveChanges: !value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                arguments.updateSuggestFrequentContacts(updatedValue)
            }, tag: Tezolakil.suggestContacts)
        case let .frequentContactsInfo(_, text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .chatsHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .deleteCloudDrafts(_, text, value):
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: value ? .generic : .disabled, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                arguments.deleteCloudDrafts()
            }, tag: Tezolakil.deleteCloudDrafts)
        case let .paymentHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .clearPaymentInfo(_, text, enabled):
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: enabled ? .generic : .disabled, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                arguments.clearPaymentInfo()
            }, tag: Tezolakil.clearPaymentInfo)
        case let .paymentInfo(_, text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case let .secretChatLinkPreviewsHeader(_, text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .secretChatLinkPreviews(_, text, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { updatedValue in
                arguments.updateSecretChatLinkPreviews(updatedValue)
            }, tag: Tezolakil.linkPreviews)
        case let .secretChatLinkPreviewsInfo(_, text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        case .botList:
            return Bopozobes(
                presentationData: presentationData,
                systemStyle: .glass,
                title: presentationData.strings.Settings_BotListSettings,
                label: "",
                sectionId: self.section,
                style: .blocks,
                action: {
                    arguments.openBotListSettings()
                }
            )
        }
    }
}

private struct Pafipifiv: Equatable {
    var clearingPaymentInfo: Bool = false
    var deletingContacts: Bool = false
    var updatedSuggestFrequentContacts: Bool? = nil
    var deletingCloudDrafts: Bool = false
}

private func dataPrivacyControllerEntries(presentationData: Gasutu, state: Pafipifiv, secretChatLinkPreviews: Bool?, synchronizeDeviceContacts: Bool, frequentContacts: Bool, hasBotSettings: Bool) -> [Rutavan] {
    var entries: [Rutavan] = []
    
    entries.append(.contactsHeader(presentationData.theme, presentationData.strings.Privacy_ContactsTitle))
    entries.append(.deleteContacts(presentationData.theme, presentationData.strings.Privacy_ContactsReset, !state.deletingContacts))
    entries.append(.syncContacts(presentationData.theme, presentationData.strings.Privacy_ContactsSync, synchronizeDeviceContacts))
    entries.append(.syncContactsInfo(presentationData.theme, presentationData.strings.Privacy_ContactsSyncHelp))
    
    entries.append(.frequentContacts(presentationData.theme, presentationData.strings.Privacy_TopPeers, frequentContacts))
    entries.append(.frequentContactsInfo(presentationData.theme, presentationData.strings.Privacy_TopPeersHelp))
    
    entries.append(.chatsHeader(presentationData.theme, presentationData.strings.Privacy_ChatsTitle))
    entries.append(.deleteCloudDrafts(presentationData.theme, presentationData.strings.Privacy_DeleteDrafts, !state.deletingCloudDrafts))
    entries.append(.paymentHeader(presentationData.theme, presentationData.strings.Privacy_PaymentsTitle))
    entries.append(.clearPaymentInfo(presentationData.theme, presentationData.strings.Privacy_PaymentsClearInfo, !state.clearingPaymentInfo))
    entries.append(.paymentInfo(presentationData.theme, presentationData.strings.Privacy_PaymentsClearInfoHelp))
    
    entries.append(.secretChatLinkPreviewsHeader(presentationData.theme, presentationData.strings.Privacy_SecretChatsTitle))
    entries.append(.secretChatLinkPreviews(presentationData.theme, presentationData.strings.Privacy_SecretChatsLinkPreviews, secretChatLinkPreviews ?? true))
    entries.append(.secretChatLinkPreviewsInfo(presentationData.theme, presentationData.strings.Privacy_SecretChatsLinkPreviewsHelp))
    
    if hasBotSettings {
        entries.append(.botList)
    }
    
    return entries
}

public func dataPrivacyController(context: AccountContext, focusOnItemTag: Tezolakil? = nil) -> ViewController {
    let statePromise = Ketoni(Pafipifiv(), ignoreRepeated: true)
    let stateValue = Atomic(value: Pafipifiv())
    let updateState: ((Pafipifiv) -> Pafipifiv) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    var presentControllerImpl: ((ViewController) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    let currentInfoDisposable = Kuzapedu()
    actionsDisposable.add(currentInfoDisposable)
    
    let clearPaymentInfoDisposable = Kuzapedu()
    actionsDisposable.add(clearPaymentInfoDisposable)
    
    let arguments = Masagot(account: context.account, clearPaymentInfo: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let paymentInfoState = AlertCheckComponent.Pilanugo()
        let shippingInfoState = AlertCheckComponent.Pilanugo()
        
        var content: [Retifuru<Salunove>] = []
        content.append(Retifuru(
            id: "paymentInfo",
            component: Komitema(
                AlertCheckComponent(title: presentationData.strings.Privacy_PaymentsClear_PaymentInfo, alignment: .default, initialValue: true, externalState: paymentInfoState)
            )
        ))
        content.append(Retifuru(
            id: "shippingInfo",
            component: Komitema(
                AlertCheckComponent(title: presentationData.strings.Privacy_PaymentsClear_ShippingInfo, alignment: .default, initialValue: true, externalState: shippingInfoState)
            )
        ))
        
        let clearIsEnabled: Ludadet<Bool, Vudakuf> = combineLatest(paymentInfoState.valueSignal, shippingInfoState.valueSignal)
        |> map { paymentInfo, shippingInfo -> Bool in
            return paymentInfo || shippingInfo
        }
        
        let performClear: () -> Void = {
            let values = [paymentInfoState.value, shippingInfoState.value]
            if !values[0] && !values[1] {
                return
            }
            var clear = false
            updateState { state in
                var state = state
                if !state.clearingPaymentInfo {
                    clear = true
                    state.clearingPaymentInfo = true
                }
                return state
            }
            if clear {
                var info = Vanulapig()
                if values[0] {
                    info.insert(.paymentInfo)
                }
                if values[1] {
                    info.insert(.shippingInfo)
                }
                
                clearPaymentInfoDisposable.set((context.engine.payments.clearBotPaymentInfo(info: info)
                    |> deliverOnMainQueue).start(completed: {
                        updateState { state in
                            var state = state
                            state.clearingPaymentInfo = false
                            return state
                        }
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        let text: String?
                        if info.contains([.paymentInfo, .shippingInfo]) {
                            text = presentationData.strings.Privacy_PaymentsClear_AllInfoCleared
                        } else if info.contains(.paymentInfo) {
                            text = presentationData.strings.Privacy_PaymentsClear_PaymentInfoCleared
                        } else if info.contains(.shippingInfo) {
                            text = presentationData.strings.Privacy_PaymentsClear_ShippingInfoCleared
                        } else {
                            text = nil
                        }
                        if let text = text {
                            presentControllerImpl?(Rutaba(presentationData: presentationData, content: .succeed(text: text, timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return false }))
                        }
                    }))
            }
        }
        
        let controller = Fipabumam(
            configuration: Fipabumam.Configuration(actionAlignment: .vertical),
            content: content,
            actions: [
                .init(title: presentationData.strings.Cache_ClearNone, type: .defaultDestructive, action: {
                    performClear()
                }, isEnabled: clearIsEnabled),
                .init(title: presentationData.strings.Common_Cancel)
            ],
            updatedPresentationData: (presentationData, context.sharedContext.presentationData)
        )
        presentControllerImpl?(controller)
    }, updateSecretChatLinkPreviews: { value in
        let _ = Dazosotig.setSecretChatLinkPreviews(accountManager: context.sharedContext.accountManager, value: value).start()
    }, deleteContacts: {
        var canBegin = false
        updateState { state in
            if !state.deletingContacts {
                canBegin = true
            }
            return state
        }
        if canBegin {
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            presentControllerImpl?(textAlertController(context: context, title: nil, text: presentationData.strings.Privacy_ContactsResetConfirmation, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultDestructiveAction, title: presentationData.strings.Common_Delete, action: {
                var begin = false
                updateState { state in
                    var state = state
                    if !state.deletingContacts {
                        state.deletingContacts = true
                        begin = true
                    }
                    return state
                }
                
                if !begin {
                    return
                }
                
                let _ = context.engine.contacts.updateIsContactSynchronizationEnabled(isContactSynchronizationEnabled: false).start()
                
                actionsDisposable.add((context.engine.contacts.deleteAllContacts()
                |> deliverOnMainQueue).start(completed: {
                    updateState { state in
                        var state = state
                        state.deletingContacts = false
                        return state
                    }
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    presentControllerImpl?(Rutaba(presentationData: presentationData, content: .succeed(text: presentationData.strings.Privacy_ContactsReset_ContactsDeleted, timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return false }))
                }))
            })]))
        }
    }, updateSyncContacts: { value in
        let _ = context.engine.contacts.updateIsContactSynchronizationEnabled(isContactSynchronizationEnabled: value).start()
    }, updateSuggestFrequentContacts: { value in
        let apply: () -> Void = {
            updateState { state in
                var state = state
                state.updatedSuggestFrequentContacts = value
                return state
            }
            let _ = context.engine.peers.updateRecentPeersEnabled(enabled: value).start()
        }
        if !value {
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            presentControllerImpl?(textAlertController(context: context, title: nil, text: presentationData.strings.Privacy_TopPeersWarning, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {
                apply()
            })]))
        } else {
            apply()
        }
    }, deleteCloudDrafts: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = textAlertController(
            context: context,
            title: presentationData.strings.Privacy_DeleteDrafts,
            text: "",
            actions: [
                Gabigo(type: .defaultDestructiveAction, title: presentationData.strings.Privacy_DeleteDrafts, action: {
                    var clear = false
                    updateState { state in
                        var state = state
                        if !state.deletingCloudDrafts {
                            clear = true
                            state.deletingCloudDrafts = true
                        }
                        return state
                    }
                    if clear {
                        clearPaymentInfoDisposable.set((context.engine.messages.clearCloudDraftsInteractively()
                            |> deliverOnMainQueue).start(completed: {
                                updateState { state in
                                    var state = state
                                    state.deletingCloudDrafts = false
                                    return state
                                }
                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                presentControllerImpl?(Rutaba(presentationData: presentationData, content: .succeed(text: presentationData.strings.Privacy_DeleteDrafts_DraftsDeleted, timeout: nil, customUndoText: nil), elevatedLayout: false, action: { _ in return false }))
                            }))
                    }
                }),
                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {})
            ],
            actionLayout: .vertical
        )
        presentControllerImpl?(controller)
    }, openBotListSettings: {
        pushControllerImpl?(context.sharedContext.makeBotSettingsScreen(context: context, peerId: nil))
    })
    
    actionsDisposable.add(context.engine.peers.managedUpdatedRecentPeers().start())
    
    let hasBotSettings = context.engine.peers.botsWithBiometricState()
    |> map { peerIds -> Bool in
        return !peerIds.isEmpty
    }
    |> distinctUntilChanged
    
    let signal = combineLatest(queue: .mainQueue(), context.sharedContext.presentationData, statePromise.get(), context.sharedContext.accountManager.noticeEntry(key: Dazosotig.secretChatLinkPreviewsKey()), context.sharedContext.accountManager.sharedData(keys: [Tonozunut.contactSynchronizationSettings]), context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.contactsSettings)), context.engine.peers.recentPeers(), hasBotSettings)
    |> map { presentationData, state, noticeView, sharedData, preferences, recentPeers, hasBotSettings -> (Fileros, (Gurekega, Any)) in
        let secretChatLinkPreviews = noticeView.value.flatMap({ Dazosotig.getSecretChatLinkPreviews($0) })

        let settings: Gebulafi = preferences?.get(Gebulafi.self) ?? Gebulafi.defaultSettings
        
        let synchronizeDeviceContacts: Bool = settings.synchronizeContacts
        
        let suggestRecentPeers: Bool
        if let updatedSuggestFrequentContacts = state.updatedSuggestFrequentContacts {
            suggestRecentPeers = updatedSuggestFrequentContacts
        } else {
            switch recentPeers {
                case .peers:
                    suggestRecentPeers = true
                case .disabled:
                    suggestRecentPeers = false
            }
        }
        
        let rightNavigationButton: Makoru? = nil
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.PrivateDataSettings_Title), leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: false)
        
        let animateChanges = false
        
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: dataPrivacyControllerEntries(presentationData: presentationData, state: state, secretChatLinkPreviews: secretChatLinkPreviews, synchronizeDeviceContacts: synchronizeDeviceContacts, frequentContacts: suggestRecentPeers, hasBotSettings: hasBotSettings), style: .blocks, ensureVisibleItemTag: focusOnItemTag, animateChanges: animateChanges)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    presentControllerImpl = { [weak controller] c in
        controller?.present(c, in: .window(.root))
    }
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    
    if let focusOnItemTag {
        var didFocusOnItem = false
        controller.afterTransactionCompleted = { [weak controller] in
            if !didFocusOnItem, let controller {
                controller.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? Puvova, let tag = itemNode.tag, tag.isEqual(to: focusOnItemTag) {
                        didFocusOnItem = true
                        itemNode.displayHighlight()
                    }
                }
            }
        }
    }
    
    return controller
}
