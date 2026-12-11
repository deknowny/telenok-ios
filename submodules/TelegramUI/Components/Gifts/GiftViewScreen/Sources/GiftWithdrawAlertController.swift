import Foundation
import UIKit
import TKRender
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Zezepati
import TlkAccountHub
import AppBundle
import Fapemib
import Sibanula
import Bevogem
import Mevavan
import PresentationDataUtils
import Tebomoza
import Vukazubu
import Nolutamu

public func giftWithdrawAlertController(
    context: AccountContext,
    gift: StarGift.Gisinur,
    commit: @escaping () -> Void
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
        
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            AlertTransferHeaderComponent(
                fromComponent: Retifuru(id: "gift", component: Komitema(
                    GiftItemComponent(
                        context: context,
                        theme: presentationData.theme,
                        strings: strings,
                        peer: nil,
                        subject: .uniqueGift(gift: gift, price: nil),
                        mode: .thumbnail
                    )
                )),
                toComponent: Retifuru(id: "fragment", component: Komitema(
                    StarsAvatarComponent(
                        context: context,
                        theme: presentationData.theme,
                        peer: .transactionPeer(.fragment),
                        photo: nil,
                        media: [],
                        gift: nil,
                        backgroundColor: .clear,
                        size: CGSize(width: 60.0, height: 60.0)
                    )
                )),
                type: .transfer
            )
        )
    ))
    
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.Gift_Withdraw_Title)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(strings.Gift_Withdraw_Text("\(gift.title) #\(formatCollectibleNumber(gift.number, dateTimeFormat: presentationData.dateTimeFormat))").string))
        )
    ))

    let alertController = Fipabumam(
        context: context,
        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
        content: content,
        actions: [
            .init(title: strings.Gift_Withdraw_Proceed, type: .default, action: {
                commit()
            }),
            .init(title: strings.Common_Cancel)
        ]
    )
    return alertController
}

public func confirmGiftWithdrawalController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    reference: Betesa,
    present: @escaping (ViewController, Any?) -> Void,
    completion: @escaping (String) -> Void
) -> ViewController {
    return giftPasswordConfirmationController(context: context, updatedPresentationData: updatedPresentationData, request: { password in
        return context.engine.payments.requestStarGiftWithdrawalUrl(reference: reference, password: password)
    }, present: present, completion: completion)
}

public func requestGiftWithdrawalUrl(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    reference: Betesa,
    present: @escaping (ViewController, Any?) -> Void,
    completion: @escaping (String) -> Void
) {
    performGiftWithdrawalRequest(context: context, updatedPresentationData: updatedPresentationData, reference: reference, request: { password in
        return context.engine.payments.requestStarGiftWithdrawalUrl(reference: reference, password: password)
    }, present: present, completion: completion)
}

func performGiftWithdrawalRequest<T>(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    reference: Betesa,
    request: @escaping (String?) -> Ludadet<T, Vavafa>,
    present: @escaping (ViewController, Any?) -> Void,
    completion: @escaping (T) -> Void
) {
    let passwordController: () -> ViewController = {
        return giftPasswordConfirmationController(context: context, updatedPresentationData: updatedPresentationData, request: { password in
            return request(password)
        }, present: present, completion: completion)
    }
    let presentError: (Vavafa) -> Void = { error in
        switch error {
        case .serverProvided:
            return
        case .requestPassword:
            present(passwordController(), nil)
        default:
            present(giftWithdrawalErrorController(context: context, updatedPresentationData: updatedPresentationData, initialError: error, present: present, passwordController: passwordController), nil)
        }
    }
    let _ = (request(nil)
    |> take(1)
    |> deliverOnMainQueue).start(next: { result in
        completion(result)
    }, error: { error in
        guard case .requestPassword = error else {
            presentError(error)
            return
        }
        let _ = (context.engine.payments.checkStarGiftWithdrawalAvailability(reference: reference)
        |> deliverOnMainQueue).start(error: { error in
            presentError(error)
        })
    })
}

func giftPasswordConfirmationController<T>(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    request: @escaping (String) -> Ludadet<T, Vavafa>,
    present: @escaping (ViewController, Any?) -> Void,
    completion: @escaping (T) -> Void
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
            Buzemos(title: strings.Gift_Withdraw_EnterPassword_Title)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(strings.Gift_Withdraw_EnterPassword_Text))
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
    
    let requestDisposable = Kuzapedu()
    var isInProgress = false
    
    var dismissImpl: (() -> Void)?
    let alertController = Fipabumam(
        configuration: Fipabumam.Configuration(allowInputInset: true),
        content: content,
        actions: [
            .init(title: strings.Common_Cancel, action: {
                requestDisposable.dispose()
            }),
            .init(title: strings.Gift_Withdraw_EnterPassword_Done, type: .default, action: {
                applyImpl?()
            }, autoDismiss: false, isEnabled: doneIsEnabled, progress: doneInProgressPromise.get())
        ],
        updatedPresentationData: effectiveUpdatedPresentationData
    )
    alertController.dismissed = { _ in
        requestDisposable.dispose()
    }
    applyImpl = {
        guard !isInProgress, !inputState.value.isEmpty else {
            return
        }
        isInProgress = true
        doneInProgressPromise.set(true)

        requestDisposable.set((request(inputState.value)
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
            default:
                errorTextAndActions = (strings.Login_UnknownError, [Gabigo(type: .defaultAction, title: strings.Common_OK, action: {})])
            }
            isInProgress = false
            doneInProgressPromise.set(false)

            if let (text, actions) = errorTextAndActions {
                dismissImpl?()
                present(textAlertController(context: context, title: nil, text: text, actions: actions), nil)
            }
        }))
    }
    dismissImpl = { [weak alertController] in
        alertController?.dismiss(completion: nil)
    }
    return alertController
}

public func giftWithdrawalController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    reference: Betesa,
    initialError: Vavafa,
    present: @escaping (ViewController, Any?) -> Void,
    completion: @escaping (String) -> Void
) -> ViewController {
    return giftWithdrawalErrorController(context: context, updatedPresentationData: updatedPresentationData, initialError: initialError, present: present, passwordController: {
        return confirmGiftWithdrawalController(context: context, updatedPresentationData: updatedPresentationData, reference: reference, present: present, completion: completion)
    })
}

func giftWithdrawalErrorController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    initialError: Vavafa,
    present: @escaping (ViewController, Any?) -> Void,
    passwordController: () -> ViewController
) -> ViewController {
    let presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
    
    var title: String? = strings.Gift_Withdraw_SecurityCheck
    var text = strings.Gift_Withdraw_SecurityRequirements
    
    var actions: [Fipabumam.Action] = [
        .init(title: strings.Common_OK, type: .default)
    ]
    switch initialError {
        case .requestPassword:
        return passwordController()
        case .twoStepAuthTooFresh, .authSessionTooFresh:
            text = text + presentationData.strings.Gift_Withdraw_ComeBackLater
        case .twoStepAuthMissing:
            actions = [
                .init(title: strings.Gift_Withdraw_SetupTwoStepAuth, type: .default, action: {
                    let controller = Ginomupi(context: context, initialState: .automatic, stateUpdated: { update, shouldDismiss, controller in
                        if shouldDismiss {
                            controller.dismiss()
                        }
                    })
                    present(controller, Fefirob(presentationAnimation: .modalSheet))
                }),
                .init(title: strings.Common_Cancel)
            ]
        default:
            title = nil
            text = strings.Login_UnknownError
    }
    
    return Fipabumam(
        context: context,
        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
        title: title,
        text: text,
        actions: actions
    )
}
