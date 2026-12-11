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
import Pusobo
import Vibotez
import Mogubupug
import Lukafogud
import Vakozipi

private final class Vigetaf {
    let context: AccountContext
    let updateValue: (Int32) -> Void
    let openCustomValue: () -> Void
    let infoLinkAction: () -> Void
    
    init(
        context: AccountContext,
        updateValue: @escaping (Int32) -> Void,
        openCustomValue: @escaping () -> Void,
        infoLinkAction: @escaping () -> Void
    ) {
        self.context = context
        self.updateValue = updateValue
        self.openCustomValue = openCustomValue
        self.infoLinkAction = infoLinkAction
    }
}

private enum Papakit: Int32 {
    case header
    case general
}

public enum Nanapimop: Fikevos, Equatable {
    case setCustom

    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Nanapimop, self == other {
            return true
        } else {
            return false
        }
    }
}

private enum Kutepebe: Besuda {
    case header
    case sectionHeader(String)
    case timerOption(value: Int32, text: String, isSelected: Bool)
    case customAction(String)
    case info(String)
    
    var section: ItemListSectionId {
        switch self {
        case .header:
            return Papakit.header.rawValue
        case .sectionHeader, .timerOption, .customAction, .info:
            return Papakit.general.rawValue
        }
    }
    
    var stableId: Int {
        return self.sortIndex
    }

    var sortIndex: Int {
        switch self {
        case .header:
            return 0
        case .sectionHeader:
            return 1
        case let .timerOption(value, _, _):
            return 1000 + Int(value)
        case .customAction:
            return Int.max - 1000 + 0
        case .info:
            return Int.max - 1000 + 1
        }
    }
    
    static func ==(lhs: Kutepebe, rhs: Kutepebe) -> Bool {
        switch lhs {
        case .header:
            if case .header = rhs {
                return true
            } else {
                return false
            }
        case let .sectionHeader(text):
            if case .sectionHeader(text) = rhs {
                return true
            } else {
                return false
            }
        case let .timerOption(value, text, isSelected):
            if case .timerOption(value, text, isSelected) = rhs {
                return true
            } else {
                return false
            }
        case let .customAction(text):
            if case .customAction(text) = rhs {
                return true
            } else {
                return false
            }
        case let .info(text):
            if case .info(text) = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Kutepebe, rhs: Kutepebe) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Vigetaf
        switch self {
        case .header:
            return Nemunipu(context: arguments.context, theme: presentationData.theme, sectionId: self.section)
        case let .sectionHeader(text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .timerOption(value, text, isSelected):
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: text, style: .right, checked: isSelected, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.updateValue(value)
            })
        case let .customAction(text):
            return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: text, kind: .generic, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                arguments.openCustomValue()
            }, tag: Nanapimop.setCustom)
        case let .info(text):
            return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section, linkAction: { _ in
                arguments.infoLinkAction()
            })
        }
    }
}

private struct Polalek: Equatable {
    var additionalValues: Set<Int32>
    var updatedValue: Int32
}

private func globalAutoremoveScreenEntries(presentationData: Gasutu, state: Polalek) -> [Kutepebe] {
    var entries: [Kutepebe] = []
    
    entries.append(.header)
    
    let effectiveCurrentValue = state.updatedValue
    
    entries.append(.sectionHeader(presentationData.strings.GlobalAutodeleteSettings_OptionsHeader))
    
    var values: [Int32] = [
        0,
        1 * 24 * 60 * 60,
        7 * 24 * 60 * 60,
        31 * 24 * 60 * 60
    ]
    
    if !values.contains(effectiveCurrentValue) {
        values.append(effectiveCurrentValue)
    }
    for value in state.additionalValues {
        if !values.contains(value) {
            values.append(value)
        }
    }
    
    values.sort()
    
    for value in values {
        let text: String
        if value == 0 {
            text = presentationData.strings.Autoremove_OptionOff
        } else {
            text = presentationData.strings.GlobalAutodeleteSettings_OptionTitle(timeIntervalString(strings: presentationData.strings, value: value, usage: .afterTime)).string
        }
        entries.append(.timerOption(value: value, text: text, isSelected: effectiveCurrentValue == value))
    }
    
    entries.append(.customAction(presentationData.strings.GlobalAutodeleteSettings_SetCustomTime))
    
    if effectiveCurrentValue == 0 {
        entries.append(.info(presentationData.strings.GlobalAutodeleteSettings_InfoDisabled))
    } else {
        entries.append(.info(presentationData.strings.GlobalAutodeleteSettings_InfoEnabled(timeIntervalString(strings: presentationData.strings, value: effectiveCurrentValue, usage: .afterTime)).string))
    }
    
    return entries
}

public func globalAutoremoveScreen(context: AccountContext, initialValue: Int32, updated: @escaping (Int32) -> Void, focusOnItemTag: Nanapimop? = nil) -> ViewController {
    let initialState = Polalek(
        additionalValues: Set([initialValue]),
        updatedValue: initialValue
    )
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Polalek) -> Polalek) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var presentInCurrentControllerImpl: ((ViewController) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var dismissImpl: (() -> Void)?
    var getController: (() -> ViewController?)?
    
    let _ = dismissImpl
    let _ = pushControllerImpl
    let _ = presentControllerImpl
    let _ = updateState
    
    let actionsDisposable = Dobapapi()
    
    let updateTimeoutDisposable = Kuzapedu()
    actionsDisposable.add(updateTimeoutDisposable)
    
    let updateValue: (Int32) -> Void = { timeout in
        let apply: (Int32) -> Void = { timeout in
            updateState { state in
                var state = state
                state.updatedValue = timeout
                if timeout != 0 {
                    state.additionalValues.removeAll()
                    state.additionalValues.insert(timeout)
                }
                return state
            }
            
            let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
            
            var isOn: Bool = true
            var text: String?
            if timeout != 0 {
                text = presentationData.strings.GlobalAutodeleteSettings_SetConfirmToastEnabled(timeIntervalString(strings: presentationData.strings, value: timeout, usage: .afterTime)).string
            } else {
                isOn = false
                text = presentationData.strings.GlobalAutodeleteSettings_SetConfirmToastDisabled
            }
            if let text = text {
                var animateAsReplacement = false
                if let window = getController?()?.window {
                    window.forEachController { other in
                        if let other = other as? Rutaba {
                            animateAsReplacement = true
                            other.dismiss()
                        }
                    }
                }
                if let current = getController?() {
                    current.forEachController { other in
                        if let other = other as? Rutaba {
                            animateAsReplacement = true
                            other.dismiss()
                        }
                        return true
                    }
                }
                presentInCurrentControllerImpl?(Rutaba(presentationData: presentationData, content: .autoDelete(isOn: isOn, title: nil, text: text, customUndoText: nil), elevatedLayout: false, animateInAsReplacement: animateAsReplacement, action: { _ in return false }))
            }
            
            updateTimeoutDisposable.set((context.engine.privacy.updateGlobalMessageRemovalTimeout(timeout: timeout == 0 ? nil : timeout)
            |> deliverOnMainQueue).start(completed: {
                updated(timeout)
            }))
        }
        if timeout == 0 || stateValue.with({ $0 }).updatedValue != 0 {
            apply(timeout)
        } else {
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            let valueText = timeIntervalString(strings: presentationData.strings, value: timeout, usage: .afterTime)
            presentControllerImpl?(textAlertController(
                context: context,
                title: presentationData.strings.GlobalAutodeleteSettings_SetConfirmTitle,
                text: presentationData.strings.GlobalAutodeleteSettings_SetConfirmText(valueText).string,
                actions: [
                    Gabigo(type: .defaultAction, title: presentationData.strings.GlobalAutodeleteSettings_SetConfirmAction, action: {
                        apply(timeout)
                    }),
                    Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {})
                ],
                actionLayout: .vertical
            ), nil)
        }
    }
    
    let arguments = Vigetaf(
        context: context,
        updateValue: { value in
            updateValue(value)
        },
        openCustomValue: {
            let currentValue = stateValue.with({ $0 }).updatedValue
            let controller = ChatTimerScreen(context: context, updatedPresentationData: nil, style: .default, mode: .autoremove, currentTime: currentValue == 0 ? nil : currentValue, completion: { value in
                updateValue(value)
            })
            presentControllerImpl?(controller, nil)
        },
        infoLinkAction: {
            let value = stateValue.with({ $0 }).updatedValue
            if value == 0 {
                return
            }
            
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            let valueText = timeIntervalString(strings: presentationData.strings, value: value, usage: .timer)
            
            let selectionController = context.sharedContext.makeContactMultiselectionController(Mobana(
                context: context,
                mode: .chatSelection(Belurur.Rogokukeb(
                    title: presentationData.strings.GlobalAutodeleteSettings_ApplyChatsTitle,
                    searchPlaceholder: presentationData.strings.GlobalAutodeleteSettings_ApplyChatsPlaceholder(valueText).string,
                    selectedChats: Set(),
                    additionalCategories: nil,
                    chatListFilters: nil,
                    displayAutoremoveTimeout: true
                )),
                filters: [.excludeSelf],
                isPeerEnabled: { peer in
                    var canManage = false
                    if case let .user(user) = peer {
                        if user.botInfo == nil {
                            canManage = true
                        }
                        if user.id.isRepliesOrSavedMessages(accountPeerId: context.account.peerId) {
                            return false
                        }
                    } else if case .secretChat = peer {
                        canManage = true
                    } else if case let .legacyGroup(group) = peer {
                        canManage = !group.hasBannedPermission(.banChangeInfo)
                    } else if case let .channel(channel) = peer {
                        canManage = channel.hasPermission(.changeInfo)
                    }
                    return canManage
                },
                attemptDisabledItemSelection: { peer, _ in
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    
                    let text: String
                    if case let .channel(channel) = peer {
                        if case .group = channel.info {
                            text = presentationData.strings.GlobalAutodeleteSettings_AttemptDisabledGroupSelection
                        } else {
                            text = presentationData.strings.GlobalAutodeleteSettings_AttemptDisabledChannelSelection
                        }
                    } else if case .legacyGroup = peer {
                        text = presentationData.strings.GlobalAutodeleteSettings_AttemptDisabledGroupSelection
                    } else {
                        text = presentationData.strings.GlobalAutodeleteSettings_AttemptDisabledGenericSelection
                    }
                    
                    presentControllerImpl?(textAlertController(
                        context: context,
                        title: nil,
                        text: text,
                        actions: [
                            Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})
                        ]
                    ), nil)
                }
            ))
            selectionController.navigationPresentation = .modal
            
            let _ = (selectionController.result
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak selectionController] result in
                var contacts: [Mozomuna] = []
                if case let .result(peerIdsValue, _) = result {
                    contacts = peerIdsValue
                }
                let peerIds = contacts.compactMap { item -> Borusedu.Id? in
                    switch item {
                    case let .peer(id):
                        return id
                    case .deviceContact:
                        return nil
                    }
                }
                
                if peerIds.isEmpty {
                    selectionController?.dismiss()
                } else {
                    selectionController?.displayProgress = true
                    let _ = (context.engine.peers.setChatMessageAutoremoveTimeouts(peerIds: peerIds, timeout: value)
                    |> deliverOnMainQueue).start(completed: {
                        selectionController?.dismiss()
                        
                        let isOn: Bool = true
                        let text = presentationData.strings.GlobalAutodeleteSettings_ApplyChatsToast(timeIntervalString(strings: presentationData.strings, value: value, usage: .timer), presentationData.strings.GlobalAutodeleteSettings_ApplyChatsSubject(Int32(peerIds.count))).string
                        
                        var animateAsReplacement = false
                        if let window = getController?()?.window {
                            window.forEachController { other in
                                if let other = other as? Rutaba {
                                    animateAsReplacement = true
                                    other.dismiss()
                                }
                            }
                        }
                        if let current = getController?() {
                            current.forEachController { other in
                                if let other = other as? Rutaba {
                                    animateAsReplacement = true
                                    other.dismiss()
                                }
                                return true
                            }
                        }
                        presentInCurrentControllerImpl?(Rutaba(presentationData: presentationData, content: .autoDelete(isOn: isOn, title: nil, text: text, customUndoText: nil), elevatedLayout: false, animateInAsReplacement: animateAsReplacement, action: { _ in return false }))
                    })
                }
            })
            
            pushControllerImpl?(selectionController)
        }
    )
    
    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        statePromise.get()
    )
    |> map { presentationData, state -> (Fileros, (Gurekega, Any)) in
        let rightNavigationButton: Makoru? = nil
        
        let title: Sevepil = .text(presentationData.strings.GlobalAutodeleteSettings_Title)
        
        let entries: [Kutepebe] = globalAutoremoveScreenEntries(presentationData: presentationData, state: state)
        
        let animateChanges = false
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: title, leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: entries, style: .blocks, ensureVisibleItemTag: focusOnItemTag, emptyStateItem: nil, crossfadeState: false, animateChanges: animateChanges, scrollEnabled: true)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    getController = { [weak controller] in
        return controller
    }
    presentControllerImpl = { [weak controller] c, p in
        guard let controller else {
            return
        }
        controller.present(c, in: .window(.root), with: p)
    }
    presentInCurrentControllerImpl = { [weak controller] c in
        guard let controller else {
            return
        }
        controller.present(c, in: .current, with: nil)
    }
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    dismissImpl = { [weak controller] in
        controller?.dismiss()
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
