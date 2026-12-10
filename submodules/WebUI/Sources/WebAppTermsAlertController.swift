import Foundation
import UIKit
import TlkReactive
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import AppBundle
import Gitatodin
import Tebomoza
import Genipe

public func webAppTermsAlertController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?,
    text: String? = nil,
    completion: @escaping (Bool) -> Void,
    dismissed: @escaping () -> Void = {}
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
        
    let checkState = AlertCheckComponent.Pilanugo()
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.WebApp_DisclaimerTitle)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(text ?? strings.WebApp_DisclaimerText))
        )
    ))
    content.append(Retifuru(
        id: "check",
        component: Komitema(
            AlertCheckComponent(title: strings.WebApp_DisclaimerAgree, initialValue: false, externalState: checkState, linkAction: {
                context.sharedContext.openExternalUrl(context: context, urlContext: .generic, url: strings.WebApp_Disclaimer_URL, forceExternal: true, presentationData: presentationData, navigationController: nil, dismissInput: {})
            })
        )
    ))
    
    var effectiveUpdatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>)
    if let updatedPresentationData {
        effectiveUpdatedPresentationData = updatedPresentationData
    } else {
        effectiveUpdatedPresentationData = (presentationData, context.sharedContext.presentationData)
    }
    
    let alertController = Fipabumam(
        configuration: Fipabumam.Configuration(actionAlignment: .vertical),
        content: content,
        actions: [
            .init(title: strings.WebApp_DisclaimerContinue, type: .default, action: {
                completion(checkState.value)
            }, isEnabled: checkState.valueSignal),
            .init(title: strings.Common_Cancel)
        ],
        updatedPresentationData: effectiveUpdatedPresentationData
    )
    return alertController
}
