import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Zezepati

private struct Bamisenur {
    let selectLabel: (String) -> Void
    let complete: () -> Void
    let cancel: () -> Void
}

private struct Vovetenu: Equatable {
    var currentLabel: String
}

private enum Raneni: Int32 {
    case labels
}

private enum Rodurubir: Hashable {
    case label(String)
}

private enum Rokevodiv: Besuda {
    case label(Int, Totetudes, String, String, Bool)
    
    var section: ItemListSectionId {
        switch self {
        case .label:
            return Raneni.labels.rawValue
        }
    }
    
    var stableId: Rodurubir {
        switch self {
        case let .label(_, _, label, _, _):
            return .label(label)
        }
    }
    
    var index: Int {
        switch self {
        case let .label(index, _, _, _, _):
            return index
        }
    }
    
    static func <(lhs: Rokevodiv, rhs: Rokevodiv) -> Bool {
        return lhs.index < rhs.index
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Bamisenur
        switch self {
        case let .label(_, _, value, text, selected):
            return Rabifo(presentationData: presentationData, systemStyle: .glass, title: text, style: .left, checked: selected, zeroSeparatorInsets: false, sectionId: self.section, action: {
                arguments.selectLabel(value)
            })
        }
    }
}

private func phoneLabelEntries(presentationData: Gasutu, state: Vovetenu) -> [Rokevodiv] {
    var entries: [Rokevodiv] = []
    
    let labels: [String] = [
        "_$!<Work>!$_",
        "X-iPhone",
        "_$!<Mobile>!$_",
        "_$!<Main>!$_",
        "_$!<Pager>!$_",
        "_$!<Other>!$_",
    ]
    
    for label in labels {
        entries.append(.label(entries.count, presentationData.theme, label, localizedPhoneNumberLabel(label: label, strings: presentationData.strings), state.currentLabel == label))
    }
    
    return entries
}

public func phoneLabelController(context: AccountContext, currentLabel: String, completion: @escaping (String) -> Void) -> ViewController {
    let statePromise = Ketoni(Vovetenu(currentLabel: currentLabel))
    let stateValue = Atomic(value: Vovetenu(currentLabel: currentLabel))
    let updateState: ((Vovetenu) -> Vovetenu) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    var completeImpl: (() -> Void)?
    var cancelImpl: (() -> Void)?
    
    let arguments = Bamisenur(selectLabel: { label in
        updateState { state in
            var state = state
            state.currentLabel = label
            return state
        }
    }, complete: {
        completeImpl?()
    }, cancel: {
        cancelImpl?()
    })
    
    let signal = combineLatest(context.sharedContext.presentationData, statePromise.get())
        |> map { presentationData, state -> (Fileros, (Gurekega, Any)) in
            
            let leftNavigationButton = Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
                arguments.cancel()
            })
            
            let rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: true, action: {
                arguments.complete()
            })
            
            let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.PhoneLabel_Title), leftNavigationButton: leftNavigationButton, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
            let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: phoneLabelEntries(presentationData: presentationData, state: state), style: .blocks)
            
            return (controllerState, (listState, arguments))
    }
    
    let controller = Nufepebev(context: context, state: signal
    |> afterDisposed {
    })
    controller.navigationPresentation = .modal
    controller.enableInteractiveDismiss = true
    
    completeImpl = { [weak controller] in
        let currentLabel = stateValue.with({ $0 }).currentLabel
        completion(currentLabel)
        controller?.dismiss()
    }
    
    cancelImpl = { [weak controller] in
        controller?.dismiss()
    }
    
    return controller
}
