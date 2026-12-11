import Foundation
import TlkReactive
import TlkKernel
import TlkCanvas
import Vibotez
import TlkAccountHub
import TlkShareSheet
import Febogi
import PresentationDataUtils
import Ramuzimo
import Vavutale

func openAddContactImpl(context: AccountContext, peer: Borusedu?, firstName: String = "", lastName: String = "", phoneNumber: String, label: String = "_$!<Mobile>!$_", present: @escaping (ViewController, Any?) -> Void, pushController: @escaping (ViewController) -> Void, completed: @escaping () -> Void = {}) {
    let _ = (DeviceAccess.authorizationStatus(subject: .contacts)
    |> take(1)
    |> deliverOnMainQueue).startStandalone(next: { value in
        switch value {
        case .allowed:
            let controller = context.sharedContext.makeNewContactScreen(
                context: context,
                peer: peer,
                firstName: firstName.isEmpty ? nil : firstName,
                lastName: lastName.isEmpty ? nil : lastName,
                phoneNumber: cleanPhoneNumber(phoneNumber, removePlus: true),
                shareViaException: false,
                completion: { peer, stableId, contactData in
                    if let peer = peer {
                        if let infoController = context.sharedContext.makePeerInfoController(context: context, updatedPresentationData: nil, peer: peer, mode: .generic, avatarInitiallyExpanded: false, fromChat: false, requestsContext: nil) {
                            pushController(infoController)
                        }
                    } else if let stableId, let contactData {
                        pushController(deviceContactInfoController(context: Babeba(context: context), environment: Vugirel(sharedContext: context.sharedContext), subject: .vcard(nil, stableId, contactData), completed: nil, cancelled: nil))
                    }
                    completed()
                }
            )
            pushController(controller)
        case .notDetermined:
            DeviceAccess.authorizeAccess(to: .contacts)
        default:
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            present(textAlertController(context: context, title: presentationData.strings.AccessDenied_Title, text: presentationData.strings.Contacts_AccessDeniedError, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Common_NotNow, action: {}), Gabigo(type: .defaultAction, title: presentationData.strings.AccessDenied_Settings, action: {
                context.sharedContext.applicationBindings.openSettings()
            })]), nil)
        }
    })
}
