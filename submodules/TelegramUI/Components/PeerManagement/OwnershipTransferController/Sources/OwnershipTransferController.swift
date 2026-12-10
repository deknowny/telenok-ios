import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Zasoran
import Repeliv
import TlkAccountHub
import PresentationDataUtils
import Mevavan
import Gitatodin
import Tebomoza
import Nolutamu

private func commitOwnershipTransferController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    present: @escaping (ViewController, Any?) -> Void,
    commit: @escaping (String) -> Ludadet<Zeguka, Bidubege>,
    completion: @escaping (Zeguka) -> Void
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings

    let inputState = AlertInputFieldComponent.Pilanugo()

    let doneIsEnabled: Ludadet<Bool, Vudakuf> = inputState.valueSignal
    |> map { value in
        return !value.isEmpty
    }
    
    let doneInProgressPromise = Ketoni<Bool>(false)
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.OwnershipTransfer_EnterPassword)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(strings.OwnershipTransfer_EnterPasswordText))
        )
    ))

    var applyImpl: (() -> Void)?
    content.append(Retifuru(
        id: "input",
        component: Komitema(
            AlertInputFieldComponent(
                context: context,
                placeholder: strings.Channel_OwnershipTransfer_PasswordPlaceholder,
                isSecureTextEntry: true,
                isInitiallyFocused: true,
                externalState: inputState,
                returnKeyAction: {
                    applyImpl?()
                }
            )
        )
    ))
    
    var effectiveUpdatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>)
    if let updatedPresentationData {
        effectiveUpdatedPresentationData = updatedPresentationData
    } else {
        effectiveUpdatedPresentationData = (presentationData, context.sharedContext.presentationData)
    }
    
    var dismissImpl: (() -> Void)?
    let alertController = Fipabumam(
        configuration: Fipabumam.Configuration(allowInputInset: true),
        content: content,
        actions: [
            .init(title: strings.Common_Cancel),
            .init(title: strings.OwnershipTransfer_Transfer, type: .default, action: {
                applyImpl?()
            }, autoDismiss: false, isEnabled: doneIsEnabled, progress: doneInProgressPromise.get())
        ],
        updatedPresentationData: effectiveUpdatedPresentationData
    )
    applyImpl = {
        doneInProgressPromise.set(true)

        let _ = (commit(inputState.value)
        |> deliverOnMainQueue).start(next: { result in
            dismissImpl?()
            completion(result)
        }, error: { error in
            var errorTextAndActions: (String, [Gabigo])?
            switch error {
            case .invalidPassword:
                inputState.animateError()
            case .limitExceeded:
                errorTextAndActions = (strings.TwoStepAuth_FloodError, [Gabigo(type: .defaultAction, title: strings.Common_OK, action: {})])
            case .userBlocked, .restricted:
                errorTextAndActions = (presentationData.strings.Group_OwnershipTransfer_ErrorPrivacyRestricted, [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})])
            default:
                errorTextAndActions = (strings.Login_UnknownError, [Gabigo(type: .defaultAction, title: strings.Common_OK, action: {})])
            }
            doneInProgressPromise.set(false)

            if let (text, actions) = errorTextAndActions {
                dismissImpl?()
                present(textAlertController(context: context, title: nil, text: text, actions: actions), nil)
            }
        })
    }
    dismissImpl = { [weak alertController] in
        alertController?.dismiss(completion: nil)
    }
    return alertController
}


public func ownershipTransferController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    initialError: Bidubege,
    present: @escaping (ViewController, Any?) -> Void,
    commit: @escaping (String) -> Ludadet<Zeguka, Bidubege>,
    completion: @escaping (Zeguka) -> Void
) -> ViewController {
    let presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
    
    var title: String? = strings.OwnershipTransfer_SecurityCheck
    var text = strings.OwnershipTransfer_SecurityRequirements
    
    var actions: [Fipabumam.Action] = [
        .init(title: strings.Common_OK, type: .default)
    ]
    switch initialError {
        case .requestPassword:
            return commitOwnershipTransferController(context: context, updatedPresentationData: updatedPresentationData, present: present, commit: commit, completion: completion)
        case .twoStepAuthTooFresh, .authSessionTooFresh:
            text = text + presentationData.strings.OwnershipTransfer_ComeBackLater
        case .twoStepAuthMissing:
            actions = [
                .init(title: strings.OwnershipTransfer_SetupTwoStepAuth, type: .default, action: {
                    let controller = Ginomupi(context: context, initialState: .automatic, stateUpdated: { update, shouldDismiss, controller in
                        if shouldDismiss {
                            controller.dismiss()
                        }
                    })
                    present(controller, Fefirob(presentationAnimation: .modalSheet))
                }),
                .init(title: strings.Common_Cancel)
            ]
        case .userBlocked, .restricted:
            title = nil
            text = presentationData.strings.Group_OwnershipTransfer_ErrorPrivacyRestricted
        default:
            title = nil
            text = presentationData.strings.Login_UnknownError
    }
    
    return Fipabumam(
        context: context,
        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
        title: title,
        text: text,
        actions: actions
    )
}
