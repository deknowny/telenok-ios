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
import Genipe

public func chatAgeRestrictionAlertController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?,
    parentController: ViewController,
    completion: @escaping (Bool) -> Void
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
        
    let checkState = AlertCheckComponent.Pilanugo()
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.SensitiveContent_Title)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(strings.SensitiveContent_Text))
        )
    ))
    content.append(Retifuru(
        id: "check",
        component: Komitema(
            AlertCheckComponent(title: strings.SensitiveContent_ShowAlways, initialValue: false, externalState: checkState)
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
            .init(title: strings.SensitiveContent_ViewAnyway, type: .default, action: {
                completion(checkState.value)
            }),
            .init(title: strings.Common_Cancel)
        ],
        updatedPresentationData: effectiveUpdatedPresentationData
    )
    return alertController
}
