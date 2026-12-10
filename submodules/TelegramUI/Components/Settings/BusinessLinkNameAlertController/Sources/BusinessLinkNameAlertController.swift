import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Gitatodin
import Derukup
import Semada
import Tebomoza
import Nolutamu

public func businessLinkNameAlertController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    value: String?,
    apply: @escaping (String?) -> Void
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings

    let inputState = AlertInputFieldComponent.Pilanugo()

    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.Business_Links_LinkNameTitle)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(strings.Business_Links_LinkNameText))
        )
    ))

    var applyImpl: (() -> Void)?
    content.append(Retifuru(
        id: "input",
        component: Komitema(
            AlertInputFieldComponent(
                context: context,
                initialValue: value,
                placeholder: strings.Business_Links_LinkNameInputPlaceholder,
                characterLimit: 32,
                hasClearButton: false,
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

    let alertController = Fipabumam(
        configuration: Fipabumam.Configuration(allowInputInset: true),
        content: content,
        actions: [
            .init(title: strings.Common_Cancel),
            .init(title: strings.Common_Done, type: .default, action: {
                applyImpl?()
            })
        ],
        updatedPresentationData: effectiveUpdatedPresentationData
    )
    applyImpl = {
        apply(inputState.value)
    }
    return alertController
}
