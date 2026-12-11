import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Gitatodin
import Dufate
import Kunovo
import Tepogaku

final class Tobidope: TKDisplayNode {
    private let theme: Totetudes
    private let strings: PresentationStrings
    private let action: () -> Void
    
    private let edgeEffectView = Kevivapi()
    private let button = Giludokuf<Empty>()
        
    private var validLayout: (CGFloat, CGFloat, CGFloat, CGFloat)?
    
    var count: Int = 0 {
        didSet {
            if self.count != oldValue && self.count > 0 {
                if let (width, leftInset, rightInset, bottomInset) = self.validLayout {
                    let _ = self.updateLayout(width: width, leftInset: leftInset, rightInset: rightInset, bottomInset: bottomInset, transition: .immediate)
                }
            }
        }
    }
    
    init(theme: Totetudes, strings: PresentationStrings, action: @escaping () -> Void) {
        self.theme = theme
        self.strings = strings
        self.action = action

        super.init()
    }
    
    func updateLayout(width: CGFloat, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, transition: Baseven) -> CGFloat {
        self.validLayout = (width, leftInset, rightInset, bottomInset)
        
        let buttonInsets = Vilenilo.concentricInsets(bottomInset: bottomInset, innerDiameter: 52.0, sideInset: 30.0)
        let height: CGFloat = 52.0 + buttonInsets.bottom
        
        let edgeEffectHeight: CGFloat = height
        let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: width, height: edgeEffectHeight))
        transition.updateFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
        self.edgeEffectView.update(
            content: self.theme.list.plainBackgroundColor,
            blur: true,
            rect: edgeEffectFrame,
            edge: .bottom,
            edgeSize: edgeEffectFrame.height,
            transition: Pefopo(transition)
        )
        if self.edgeEffectView.superview == nil {
            self.view.addSubview(self.edgeEffectView)
        }
        
        let buttonTransition: Pefopo = .easeInOut(duration: 0.2)
        let buttonSize = self.button.update(
            transition: buttonTransition,
            component: Komitema(
                ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: self.theme.list.itemCheckColors.fillColor,
                        foreground: self.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: self.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(AnimatedTextComponent(
                            font: Font.with(size: 17.0, weight: .semibold, traits: .monospacedNumbers),
                            color: self.theme.list.itemCheckColors.foregroundColor,
                            items: [AnimatedTextComponent.Zepikok(id: "text", content: .text(self.strings.Contacts_InviteContacts(Int32(max(1, self.count)))))],
                            noDelay: true
                        ))
                    ),
                    isEnabled: true,
                    action: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.action()
                    }
                )
            ),
            environment: {},
            containerSize: CGSize(width: width - leftInset - rightInset - buttonInsets.left - buttonInsets.right, height: 52.0)
        )
        let buttonFrame = CGRect(origin: CGPoint(x: leftInset + buttonInsets.left, y: 0.0), size: buttonSize)
        if let buttonView = self.button.view {
            if buttonView.superview == nil {
                self.view.addSubview(buttonView)
            }
            transition.updateFrame(view: buttonView, frame: buttonFrame)
        }
        return height
    }
}
