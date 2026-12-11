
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
import Kesipinit
import Vukazubu

private func generateLocationIcon() -> UIImage? {
    let size = CGSize(width: 24.0, height: 24.0)
    return generateImage(size, contextGenerator: { size, context in
        let bounds = CGRect(origin: .zero, size: size)
        context.clear(bounds)
        
        context.addEllipse(in: bounds)
        context.clip()
        
        var locations: [CGFloat] = [1.0, 0.0]
        let colors: [CGColor] = [UIColor(rgb: 0x36c089).cgColor, UIColor(rgb: 0x3ca5eb).cgColor]
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: &locations)!
        
        context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: size.width, y: size.height), options: CGGradientDrawingOptions())
        
        if let image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Attach Menu/lwh4yug4wzq6g"), color: .white), let cgImage = image.cgImage {
            context.draw(cgImage, in: bounds.insetBy(dx: 4.0, dy: 4.0))
        }
        
        context.resetClip()
    }, opaque: false)
}

func webAppLocationAlertController(context: AccountContext, accountPeer: Borusedu, botPeer: Borusedu, completion: @escaping (Bool) -> Void) -> ViewController {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
    
    let locationIcon = generateLocationIcon()
    
    var content: [Retifuru<Salunove>] = []
    content.append(Retifuru(
        id: "header",
        component: Komitema(
            AlertTransferHeaderComponent(
                fromComponent: Retifuru(id: "user", component: Komitema(
                    AvatarComponent(
                        context: context,
                        theme: presentationData.theme,
                        peer: accountPeer,
                        icon: Komitema(Image(image: locationIcon, contentMode: .center))
                    )
                )),
                toComponent: Retifuru(id: "bot", component: Komitema(
                    AvatarComponent(
                        context: context,
                        theme: presentationData.theme,
                        peer: botPeer
                    )
                )),
                type: .transfer
            )
        )
    ))
    content.append(Retifuru(
        id: "text",
        component: Komitema(
            Tuvige(content: .plain(strings.WebApp_LocationPermission_Text(botPeer.compactDisplayTitle, botPeer.compactDisplayTitle).string))
        )
    ))
    
    let alertController = Fipabumam(
        context: context,
        content: content,
        actions: [
            .init(title: strings.WebApp_LocationPermission_Decline, action: {
                completion(false)
            }),
            .init(title: strings.WebApp_LocationPermission_Allow, type: .default, action: {
                completion(true)
            })
        ]
    )
    return alertController
}
