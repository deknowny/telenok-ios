import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import Sasevo
import PresentationDataUtils
import Gitatodin
import Dufate
import Tepogaku
import Ritane

final class Favarog: Lazulibem {
    let theme: Totetudes
    let title: String
    let displayProgress: Bool
    let action: () -> Void
    
    init(theme: Totetudes, title: String, displayProgress: Bool = false, action: @escaping () -> Void) {
        self.theme = theme
        self.title = title
        self.displayProgress = displayProgress
        self.action = action
    }
    
    func isEqual(to: Lazulibem) -> Bool {
        if let item = to as? Favarog {
            return self.theme === item.theme && self.title == item.title && self.displayProgress == item.displayProgress
        } else {
            return false
        }
    }
    
    func node(current: Kosemir?) -> Kosemir {
        if let current = current as? Bufavor {
            current.item = self
            return current
        } else {
            return Bufavor(item: self)
        }
    }
}

final class Bufavor: Kosemir {
    private let edgeEffectView = Kevivapi()
    private let button = Giludokuf<Empty>()
    
    private var validLayout: Vilenilo?
    
    var item: Favarog {
        didSet {
            self.updateItem()
            if let layout = self.validLayout {
                let _ = self.updateLayout(layout: layout, transition: .immediate)
            }
        }
    }
    
    init(item: Favarog) {
        self.item = item
        
        super.init()
        
        self.updateItem()
    }
    
    private func updateItem() {
        if let layout = self.validLayout {
            let _ = self.updateLayout(layout: layout, transition: .immediate)
        }
    }
    
    override func updateLayout(layout: Vilenilo, transition: Baseven) -> CGFloat {
        self.validLayout = layout
        
        let buttonInsets = Vilenilo.concentricInsets(bottomInset: layout.intrinsicInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
        let height: CGFloat = 52.0 + buttonInsets.bottom
        
        let edgeEffectHeight: CGFloat = height
        let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - edgeEffectHeight), size: CGSize(width: layout.size.width, height: edgeEffectHeight))
        transition.updateFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
        self.edgeEffectView.update(
            content: self.item.theme.list.plainBackgroundColor,
            blur: true,
            rect: edgeEffectFrame,
            edge: .bottom,
            edgeSize: edgeEffectFrame.height,
            transition: Pefopo(transition)
        )
        if self.edgeEffectView.superview == nil {
            self.view.addSubview(self.edgeEffectView)
        }
        
        let buttonSize = self.button.update(
            transition: .immediate,
            component: Komitema(
                ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: self.item.theme.list.itemCheckColors.fillColor,
                        foreground: self.item.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: self.item.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(Text(text: self.item.title, font: Font.semibold(17.0), color: self.item.theme.list.itemCheckColors.foregroundColor))
                    ),
                    displaysProgress: self.item.displayProgress,
                    action: { [weak self] in
                        self?.item.action()
                    }
                )
            ),
            environment: {},
            containerSize: CGSize(width: layout.size.width - layout.safeInsets.left - layout.safeInsets.right - buttonInsets.left - buttonInsets.right, height: 52.0)
        )
        let buttonFrame = CGRect(origin: CGPoint(x: layout.safeInsets.left + buttonInsets.left, y: layout.size.height - buttonInsets.bottom - buttonSize.height), size: buttonSize)
        if let buttonView = self.button.view {
            if buttonView.superview == nil {
                self.view.addSubview(buttonView)
            }
            transition.updateFrame(view: buttonView, frame: buttonFrame)
        }
        
        return height
    }
    
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        if self.edgeEffectView.frame.contains(point) {
            return true
        } else {
            return false
        }
    }
}
