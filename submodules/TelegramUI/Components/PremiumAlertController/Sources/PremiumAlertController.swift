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
import Mogimorus

public func premiumAlertController(
    context: AccountContext,
    parentController: ViewController,
    title: String? = nil,
    text: String
) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            Tubago()
        )
    ))
    
    let title = strings.PremiumNeeded_Title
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
    
    let alertController = Fipabumam(
        context: context,
        content: content,
        actions: [
            .init(title: strings.Common_Cancel),
            .init(title: strings.PremiumNeeded_Subscribe, type: .default, action: { [weak parentController] in
                let controller = context.sharedContext.makePremiumIntroController(context: context, source: .nameColor, forceDark: false, dismissed: nil)
                parentController?.push(controller)
            })
        ]
    )
    return alertController
}

private final class Tubago: Component {
    public typealias EnvironmentType = Salunove
        
    public init() {
    }
    
    public static func ==(lhs: Tubago, rhs: Tubago) -> Bool {
        return true
    }
    
    public final class Zezivadut: UIView {
        private let clippingView = UIView()
        private let icon = Giludokuf<Empty>()
        
        private var component: Tubago?
        private weak var state: Ritovar?
        
        func update(component: Tubago, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let environment = environment[Salunove.self]
            
            let starHeight: CGFloat = 105.0
            let starSize = self.icon.update(
                transition: .immediate,
                component: Komitema(
                    PremiumStarComponent(
                        theme: environment.theme,
                        isIntro: false,
                        isVisible: true,
                        hasIdleAnimations: true,
                        colors: [
                            UIColor(rgb: 0x6a94ff),
                            UIColor(rgb: 0x9472fd),
                            UIColor(rgb: 0xe26bd3)
                        ]
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width + 60.0, height: 200.0)
            )
            if let view = self.icon.view {
                if view.superview == nil {
                    self.addSubview(self.clippingView)
                    self.clippingView.addSubview(view)
                }
                view.frame = CGRect(origin: CGPoint(x: 0.0, y: -24.0), size: starSize)
            }
            
            self.clippingView.clipsToBounds = true
            self.clippingView.layer.cornerRadius = 35.0
            self.clippingView.frame = CGRect(origin: CGPoint(x: -30.0, y: -22.0), size: CGSize(width: starSize.width, height: starSize.height))
           
            return CGSize(width: availableSize.width, height: starHeight + 10.0)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
