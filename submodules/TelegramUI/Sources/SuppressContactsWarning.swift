import Foundation
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import Vibotez
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Tasemeka

func presentContactsWarningSuppressionImpl(context: AccountContext, present: (ViewController, Any?) -> Void) {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    present(textAlertController(context: context, title: presentationData.strings.Contacts_PermissionsSuppressWarningTitle, text: presentationData.strings.Contacts_PermissionsSuppressWarningText, actions: [Gabigo(type: .genericAction, title: presentationData.strings.Contacts_PermissionsKeepDisabled, action: {
        Dazosotig.setPermissionWarning(accountManager: context.sharedContext.accountManager, permission: .contacts, value: Int32(Date().timeIntervalSince1970))
    }), Gabigo(type: .defaultAction, title: presentationData.strings.Contacts_PermissionsEnable, action: {
        let _ = (DeviceAccess.authorizationStatus(subject: .contacts)
        |> take(1)
        |> deliverOnMainQueue).startStandalone(next: { status in
            switch status {
                case .notDetermined:
                    DeviceAccess.authorizeAccess(to: .contacts)
                case .denied, .restricted:
                    context.sharedContext.applicationBindings.openSettings()
                default:
                    break
            }
        })
    })]), nil)
}
