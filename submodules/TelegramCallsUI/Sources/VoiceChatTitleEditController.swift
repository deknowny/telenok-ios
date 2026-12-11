import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Gasulopuk
import Gitatodin
import Tebomoza
import Nolutamu

func voiceChatTitleEditController(
    context: AccountContext,
    forceTheme: Totetudes?,
    title: String,
    text: String,
    placeholder: String,
    doneButtonTitle: String? = nil,
    value: String?,
    maxLength: Int,
    apply: @escaping (String?) -> Void
) -> ViewController {
    var presentationData = context.sharedContext.currentPresentationData.with { $0 }
    if let forceTheme {
        presentationData = presentationData.withUpdated(theme: forceTheme)
    }
    let strings = presentationData.strings

    let inputState = AlertInputFieldComponent.Pilanugo()

    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: title)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(text))
        )
    ))

    var applyImpl: (() -> Void)?
    content.append(Retifuru(
        id: "input",
        component: Komitema(
            AlertInputFieldComponent(
                context: context,
                initialValue: value,
                placeholder: placeholder,
                characterLimit: maxLength,
                hasClearButton: true,
                isInitiallyFocused: true,
                externalState: inputState,
                returnKeyAction: {
                    applyImpl?()
                }
            )
        )
    ))

    let alertController = Fipabumam(
        configuration: Fipabumam.Configuration(allowInputInset: true),
        content: content,
        actions: [
            .init(title: strings.Common_Cancel),
            .init(title: doneButtonTitle ?? strings.Common_Done, type: .default, action: {
                applyImpl?()
            })
        ],
        updatedPresentationData: (presentationData, .single(presentationData))
    )
    applyImpl = {
        let previousValue = value ?? ""
        let newValue = inputState.value.trimmingCharacters(in: .whitespacesAndNewlines)
        apply(previousValue != newValue || value == nil ? newValue : nil)
    }
    return alertController
}

func voiceChatUserNameController(
    context: AccountContext,
    forceTheme: Totetudes?,
    title: String,
    firstNamePlaceholder: String,
    lastNamePlaceholder: String,
    doneButtonTitle: String? = nil,
    firstName: String?,
    lastName: String?,
    maxLength: Int,
    apply: @escaping ((String, String)?) -> Void
) -> ViewController {
    var presentationData = context.sharedContext.currentPresentationData.with { $0 }
    if let forceTheme {
        presentationData = presentationData.withUpdated(theme: forceTheme)
    }
    let strings = presentationData.strings

    let firstNameState = AlertInputFieldComponent.Pilanugo()
    let lastNameState = AlertInputFieldComponent.Pilanugo()

    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: title)
        )
    ))
    
    var nextImpl: (() -> Void)?
    var applyImpl: (() -> Void)?
    content.append(Retifuru(
        id: "firstName",
        component: Komitema(
            AlertInputFieldComponent(
                context: context,
                initialValue: firstName,
                placeholder: firstNamePlaceholder,
                characterLimit: maxLength,
                hasClearButton: true,
                returnKeyType: .next,
                isInitiallyFocused: true,
                externalState: firstNameState,
                returnKeyAction: {
                    nextImpl?()
                }
            )
        )
    ))
    
    content.append(Retifuru(
        id: "lastName",
        component: Komitema(
            AlertInputFieldComponent(
                context: context,
                initialValue: lastName,
                placeholder: lastNamePlaceholder,
                characterLimit: maxLength,
                hasClearButton: true,
                isInitiallyFocused: false,
                externalState: lastNameState,
                returnKeyAction: {
                    applyImpl?()
                }
            )
        )
    ))

    let alertController = Fipabumam(
        configuration: Fipabumam.Configuration(allowInputInset: true),
        content: content,
        actions: [
            .init(title: strings.Common_Cancel),
            .init(title: doneButtonTitle ?? strings.Common_Done, type: .default, action: {
                applyImpl?()
            })
        ],
        updatedPresentationData: (presentationData, .single(presentationData))
    )
    nextImpl = {
        lastNameState.activateInput()
    }
    applyImpl = {
        let previousFirstName = firstName ?? ""
        let previousLastName = lastName ?? ""
        let newFirstName = firstNameState.value.trimmingCharacters(in: .whitespacesAndNewlines)
        let newLastName = lastNameState.value.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if newFirstName.isEmpty {
            firstNameState.animateError()
            return
        }
                
        if previousFirstName != newFirstName || previousLastName != newLastName {
            apply((newFirstName, newLastName))
        } else {
            apply(nil)
        }
    }
    return alertController
}
