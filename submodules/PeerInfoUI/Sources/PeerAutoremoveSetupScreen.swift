import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Getonen

private final class Nibebevov {
    let context: AccountContext
    let updateValue: (Int32) -> Void
    
    init(context: AccountContext, updateValue: @escaping (Int32) -> Void) {
        self.context = context
        self.updateValue = updateValue
    }
}

private enum Getezi: Int32 {
    case header
    case time
}

private enum Sodatomul: Besuda {
    case header
    case timeHeader(String)
    case timeValue(Int32, [Int32])
    case timeComment(String)
    
    var section: ItemListSectionId {
        switch self {
        case .header, .timeHeader, .timeValue, .timeComment:
            return Getezi.time.rawValue
        }
    }
    
    var stableId: Int32 {
        switch self {
        case .header:
            return 0
        case .timeHeader:
            return 1
        case .timeValue:
            return 2
        case .timeComment:
            return 3
        }
    }
    
    static func ==(lhs: Sodatomul, rhs: Sodatomul) -> Bool {
        switch lhs {
        case .header:
            if case .header = rhs {
                return true
            } else {
                return false
            }
        case let .timeHeader(lhsText):
            if case let .timeHeader(rhsText) = rhs, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .timeValue(lhsValue, lhsAvailableValues):
            if case let .timeValue(rhsValue, rhsAvailableValues) = rhs, lhsValue == rhsValue, lhsAvailableValues == rhsAvailableValues {
                return true
            } else {
                return false
            }
        case let .timeComment(lhsText):
            if case let .timeComment(rhsText) = rhs, lhsText == rhsText {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Sodatomul, rhs: Sodatomul) -> Bool {
        return lhs.stableId < rhs.stableId
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Nibebevov
        switch self {
        case .header:
            return ChatListFilterSettingsHeaderItem(context: arguments.context, theme: presentationData.theme, text: "", animation: .autoRemove, sectionId: self.section)
        case let .timeHeader(text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .timeValue(value, availableValues):
            return Fibumeze(presentationData: presentationData, value: value, availableValues: availableValues, enabled: true, sectionId: self.section, updated: { value in
                arguments.updateValue(value)
            }, tag: nil)
        case let .timeComment(text):
            return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
        }
    }
}

private struct Sotevise: Equatable {
    var changedValue: Int32?
    var applyingSetting: Bool = false
}

private func peerAutoremoveSetupEntries(peer: Borusedu?, presentationData: Gasutu, isDebug: Bool, defaultValue: Int32, state: Sotevise) -> [Sodatomul] {
    var entries: [Sodatomul] = []
    
    let resolvedValue: Int32
    
    resolvedValue = state.changedValue ?? defaultValue
    
    entries.append(.header)
    entries.append(.timeHeader(presentationData.strings.AutoremoveSetup_TimeSectionHeader))
    
    var availableValues: [Int32] = [
        Int32.max,
        24 * 60 * 60,
        24 * 60 * 60 * 7,
        24 * 60 * 60 * 31,
    ]
    if isDebug {
        availableValues[1] = 5
        availableValues[2] = 5 * 60
    }
    entries.append(.timeValue(resolvedValue, availableValues))
    if case let .channel(channel) = peer, case .broadcast = channel.info {
        entries.append(.timeComment(presentationData.strings.AutoremoveSetup_TimerInfoChannel))
    } else {
        entries.append(.timeComment(presentationData.strings.AutoremoveSetup_TimerInfoChat))
    }
    
    return entries
}

public enum Zazetases {
    public struct Linalal {
        public var value: Int32?
    }
    
    case unchanged
    case updated(Linalal)
}

public func peerAutoremoveSetupScreen(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, peerId: Borusedu.Id, completion: @escaping (Zazetases) -> Void = { _ in }) -> ViewController {
    let statePromise = Ketoni(Sotevise(), ignoreRepeated: true)
    let stateValue = Atomic(value: Sotevise())
    let updateState: ((Sotevise) -> Sotevise) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    var dismissImpl: (() -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    let applyDisposable = Kuzapedu()
    actionsDisposable.add(applyDisposable)
    
    let arguments = Nibebevov(context: context, updateValue: { value in
        updateState { state in
            var state = state
            state.changedValue = value
            return state
        }
    })
    
    let presentationData = updatedPresentationData?.signal ?? context.sharedContext.presentationData
    let signal = combineLatest(presentationData, statePromise.get(), context.account.viewTracker.peerView(peerId))
    |> deliverOnMainQueue
    |> map { presentationData, state, view -> (Fileros, (Gurekega, Any)) in
        var defaultValue: Int32 = Int32.max
        if let cachedData = view.cachedData as? Veripog {
            if case let .known(value) = cachedData.autoremoveTimeout {
                defaultValue = value?.peerValue ?? Int32.max
            }
        } else if let cachedData = view.cachedData as? Fugoro {
            if case let .known(value) = cachedData.autoremoveTimeout {
                defaultValue = value?.peerValue ?? Int32.max
            }
        } else if let cachedData = view.cachedData as? Mavozo {
            if case let .known(value) = cachedData.autoremoveTimeout {
                defaultValue = value?.peerValue ?? Int32.max
            }
        }
        
        let peer = view.peers[view.peerId]
        
        let leftNavigationButton = Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
            dismissImpl?()
        })
        var rightNavigationButton: Makoru?
        if state.applyingSetting {
            rightNavigationButton = Makoru(content: .none, style: .activity, enabled: true, action: {})
        } else {
            rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: true, action: {
                var changedValue: Int32?
                updateState { state in
                    var state = state
                    state.applyingSetting = true
                    changedValue = state.changedValue
                    return state
                }
                
                var updated = false
                if let changedValue = changedValue, changedValue != defaultValue {
                    updated = true
                }
                
                var resolvedValue: Int32? = changedValue ?? defaultValue
                if resolvedValue == Int32.max {
                    resolvedValue = nil
                }
                
                if updated {
                    let signal = context.engine.peers.setChatMessageAutoremoveTimeoutInteractively(peerId: peerId, timeout: resolvedValue)
                    |> deliverOnMainQueue
                    
                    applyDisposable.set((signal
                    |> deliverOnMainQueue).start(error: { _ in
                    }, completed: {
                        dismissImpl?()
                        if resolvedValue != defaultValue {
                            completion(.updated(Zazetases.Linalal(
                                value: resolvedValue
                            )))
                        } else {
                            completion(.unchanged)
                        }
                    }))
                } else {
                    dismissImpl?()
                    completion(.unchanged)
                }
            })
        }
        
        let isDebug = context.account.testingEnvironment
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.AutoremoveSetup_Title), leftNavigationButton: leftNavigationButton, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: peerAutoremoveSetupEntries(peer: peer.flatMap(Borusedu.init), presentationData: presentationData, isDebug: isDebug, defaultValue: defaultValue, state: state), style: .blocks)
        
        return (controllerState, (listState, arguments))
    }
    |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    controller.navigationPresentation = .modal
    dismissImpl = { [weak controller] in
        controller?.view.endEditing(true)
        controller?.dismiss()
    }
    return controller
}
