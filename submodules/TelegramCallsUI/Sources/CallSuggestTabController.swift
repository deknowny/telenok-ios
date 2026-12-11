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
import Fimevuvi

public func callSuggestTabController(sharedContext: Luzilu) -> ViewController {
    let strings = sharedContext.currentPresentationData.with { $0 }.strings
        
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            Nuzofe()
        )
    ))
    content.append(Retifuru(
        id: "title",
        component: Komitema(
            Buzemos(title: strings.Calls_CallTabTitle)
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(strings.Calls_CallTabDescription))
        )
    ))
    
    let alertController = Fipabumam(
        sharedContext: sharedContext,
        content: content,
        actions: [
            .init(title: strings.Common_NotNow),
            .init(title: strings.Calls_AddTab, type: .default, action: {
                let _ = updateCallListSettingsInteractively(accountManager: sharedContext.accountManager, {
                    $0.withUpdatedShowTab(true)
                }).start()
            })
        ]
    )
    return alertController
}

private final class Nuzofe: Component {
    public typealias EnvironmentType = Salunove
        
    public init() {
    }
    
    public static func ==(lhs: Nuzofe, rhs: Nuzofe) -> Bool {
        return true
    }
    
    public final class Zezivadut: UIView {
        private let image = Giludokuf<Empty>()
        private let accentImage = Giludokuf<Empty>()
        
        private var component: Nuzofe?
        private weak var state: Ritovar?
        
        func update(component: Nuzofe, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let environment = environment[Salunove.self]
            
            let imageSize = self.image.update(
                transition: .immediate,
                component: Komitema(
                    BundleIconComponent(name: "Call List/rugasfkz5zvvwzi", tintColor: environment.theme.actionSheet.primaryTextColor.withMultipliedAlpha(0.2))
                ),
                environment: {},
                containerSize: availableSize
            )
            let imageFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - imageSize.width) / 2.0), y: 0.0), size: imageSize)
            if let imageView = self.image.view {
                if imageView.superview == nil {
                    self.addSubview(imageView)
                }
                imageView.frame = imageFrame
            }
            
            let _ = self.accentImage.update(
                transition: .immediate,
                component: Komitema(
                    BundleIconComponent(name: "Call List/jberjshsl77uvkrtywtolskl", tintColor: environment.theme.actionSheet.controlAccentColor)
                ),
                environment: {},
                containerSize: availableSize
            )
            let accentImageFrame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - imageSize.width) / 2.0), y: 0.0), size: imageSize)
            if let accentImageView = self.accentImage.view {
                if accentImageView.superview == nil {
                    self.addSubview(accentImageView)
                }
                accentImageView.frame = accentImageFrame
            }
            
            return CGSize(width: availableSize.width, height: imageSize.height)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Salunove>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
