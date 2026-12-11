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
import Vukazubu
import Kesipinit

func photoUpdateConfirmationController(
    context: AccountContext,
    peer: Borusedu,
    image: UIImage,
    text: String,
    doneTitle: String,
    isDark: Bool = true,
    commit: @escaping () -> Void,
    onCancel: (() -> Void)? = nil
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
        
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            AlertTransferHeaderComponent(
                fromComponent: Retifuru(id: "user", component: Komitema(
                    AvatarComponent(
                        context: context,
                        theme: presentationData.theme,
                        peer: peer
                    )
                )),
                toComponent: Retifuru(id: "image", component: Komitema(
                    Image(
                        image: image,
                        size: CGSize(width: 60.0, height: 60.0),
                        cornerRadius: 30.0
                    )
                )),
                type: .transfer
            )
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(text))
        )
    ))
    
    var updatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>)
    if isDark {
        updatedPresentationData = (presentationData.withUpdated(theme: defaultDarkColorPresentationTheme), .single(presentationData.withUpdated(theme: defaultDarkColorPresentationTheme)))
    } else {
        updatedPresentationData = (presentationData, context.sharedContext.presentationData)
    }
    
    var didCommit = false
    let alertController = Fipabumam(
        content: content,
        actions: [
            .init(title: strings.Common_Cancel),
            .init(title: doneTitle, type: .default, action: {
                didCommit = true
                commit()
            })
        ],
        updatedPresentationData: updatedPresentationData
    )
    alertController.dismissed = { _ in
        if !didCommit {
            onCancel?()
        }
    }
    return alertController
}

//private final class RoundImageComponent: Component {
//    let image: UIImage
//    
//    public init(
//        image: UIImage
//    ) {
//        self.image = image
//    }
//    
//    public static func ==(lhs: RoundImageComponent, rhs: RoundImageComponent) -> Bool {
//        if lhs.image !== rhs.image {
//            return false
//        }
//        return true
//    }
//    
//    public final class View: UIImageView {
//        private var component: RoundImageComponent?
//        private weak var state: Ritovar?
//        
//        func update(component: RoundImageComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
//            self.component = component
//            self.state = state
//            
//            self.clipsToBounds = true
//            self.image = component.image
//            self.layer.cornerRadius = 30.0
//            
//            return CGSize(width: 60.0, height: 60.0)
//        }
//    }
//    
//    public func makeView() -> View {
//        return View(frame: CGRect())
//    }
//    
//    public func update(view: View, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
//        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
//    }
//}
