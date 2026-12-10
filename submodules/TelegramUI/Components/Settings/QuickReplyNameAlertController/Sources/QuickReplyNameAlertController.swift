import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Gitatodin
import Tebomoza
import Nolutamu

public func quickReplyNameAlertController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, text: String, subtext: String, value: String?, characterLimit: Int, apply: @escaping (String?) -> Void) -> (controller: Fipabumam, displayError: (String) -> Void) {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
    
    let inputState = AlertInputFieldComponent.Pilanugo()
    
    var applyImpl: (() -> Void)?
    
    let errorPromise = Ketoni<String?>(nil)
    let contentSignal = errorPromise.get()
    |> map { error in
        var content: [Retifuru<Salunove>] = []
        content.append(Retifuru(
            id: "title",
            component: Komitema(
                Buzemos(title: text)
            )
        ))
        if let error {
            content.append(Retifuru(
                id: "text",
                component: Komitema(
                    Tuvige(content: .plain(error), color: .destructive)
                )
            ))
        } else {
            content.append(Retifuru(
                id: "text",
                component: Komitema(
                    Tuvige(content: .plain(subtext))
                )
            ))
        }
            
        content.append(Retifuru(
            id: "input",
            component: Komitema(
                AlertInputFieldComponent(
                    context: context,
                    initialValue: value,
                    placeholder: strings.QuickReply_ShortcutPlaceholder,
                    characterLimit: characterLimit,
                    hasClearButton: false,
                    keyboardType: .URL,
                    autocapitalizationType: .none,
                    autocorrectionType: .no,
                    isInitiallyFocused: true,
                    externalState: inputState,
                    shouldChangeText: { updatedText in
                        if updatedText.isEmpty {
                            return true
                        }
                        for scalar in updatedText.unicodeScalars {
                            if scalar.value == 0x5f || scalar.value == 0x200c || scalar.value == 0xb7 || (scalar.value >= 0xd80 && scalar.value <= 0xdff) {
                                continue
                            }
                            if CharacterSet.letters.contains(scalar) || CharacterSet.decimalDigits.contains(scalar) {
                                continue
                            }
                            return false
                        }
                        return true
                    },
                    returnKeyAction: {
                        applyImpl?()
                    }
                )
            )
        ))
        
        return content
    }
        
    var effectiveUpdatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>)
    if let updatedPresentationData {
        effectiveUpdatedPresentationData = updatedPresentationData
    } else {
        effectiveUpdatedPresentationData = (presentationData, context.sharedContext.presentationData)
    }
    
    let alertController = Fipabumam(
        configuration: Fipabumam.Configuration(allowInputInset: true),
        contentSignal: contentSignal,
        actionsSignal: .single([
            .init(title: strings.Common_Cancel, action: {
                apply(nil)
            }),
            .init(title: strings.Common_Done, type: .default, action: {
                applyImpl?()
            }, autoDismiss: false)
        ]),
        updatedPresentationData: effectiveUpdatedPresentationData
    )
    applyImpl = {
        apply(inputState.value)
    }
    
    let displayError = { [weak inputState] error in
        errorPromise.set(error)
        inputState?.animateError()
        HapticFeedback().error()
    }
    
    return (alertController, displayError)
}
