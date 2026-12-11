import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkLook
import Derukup
import Fimevuvi
import Tudobener
import Mulodo
import Repeliv
import TlkAccountHub

public final class CollectionTabItemComponent: Component {
    public typealias EnvironmentType = TabSelectorComponent.Dagafot
    
    public enum Vutodusu: Equatable {
        case collection(Zozomeki)
        case add
    }
    
    public let context: AccountContext
    public let icon: Vutodusu?
    public let title: String
    public let theme: Totetudes
    
    public init(
        context: AccountContext,
        icon: Vutodusu?,
        title: String,
        theme: Totetudes
    ) {
        self.context = context
        self.icon = icon
        self.title = title
        self.theme = theme
    }
    
    public static func ==(lhs: CollectionTabItemComponent, rhs: CollectionTabItemComponent) -> Bool {
        if lhs.icon != rhs.icon {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let title = Giludokuf<Empty>()
        private let icon = Giludokuf<Empty>()
        private var iconLayer: Sumepu?
                
        private var component: CollectionTabItemComponent?
                
        func update(component: CollectionTabItemComponent, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let environment = environment[EnvironmentType.self].value
                        
            let iconSpacing: CGFloat = 3.0
            
            let normalColor = component.theme.list.itemPrimaryTextColor
            let selectedColor = component.theme.list.itemPrimaryTextColor
            let effectiveColor = normalColor.mixedWith(selectedColor, alpha: environment.selectionFraction)
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.medium(14.0), textColor: effectiveColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 100.0)
            )
                        
            var iconOffset: CGFloat = 0.0
            var iconSize = CGSize()
            if let icon = component.icon  {
                switch icon {
                case let .collection(file):
                    iconSize = CGSize(width: 16.0, height: 16.0)
                    
                    let iconLayer: Sumepu
                    if let current = self.iconLayer {
                        iconLayer = current
                    } else {
                        iconLayer = Sumepu(
                            context: component.context,
                            userLocation: .other,
                            attemptSynchronousLoad: true,
                            emoji: Dopekomol(interactivelySelectedFromPackId: nil, fileId: file.fileId.id, file: file),
                            file: file,
                            cache: component.context.animationCache,
                            renderer: component.context.animationRenderer,
                            placeholderColor: component.theme.list.mediaPlaceholderColor,
                            pointSize: iconSize,
                            loopCount: 1
                        )
                        iconLayer.isVisibleForAnimations = true
                        self.layer.addSublayer(iconLayer)
                        self.iconLayer = iconLayer
                    }
                    let iconFrame = CGRect(origin: CGPoint(x: iconOffset, y: floorToScreenPixels((titleSize.height - iconSize.height) * 0.5)), size: iconSize)
                    iconLayer.frame = iconFrame
                case .add:
                    iconSize = self.icon.update(
                        transition: .immediate,
                        component: Komitema(BundleIconComponent(
                            name: "Chat/Input/Media/fg5nsak5pejwfmfl3fltc",
                            tintColor: component.theme.list.itemPrimaryTextColor
                        )),
                        environment: {},
                        containerSize: CGSize(width: 100.0, height: 100.0)
                    )
                    let iconFrame = CGRect(origin: CGPoint(x: iconOffset, y: floorToScreenPixels((titleSize.height - iconSize.height) * 0.5)), size: iconSize)
                    if let iconView = self.icon.view {
                        if iconView.superview == nil {
                            iconView.isUserInteractionEnabled = false
                            self.addSubview(iconView)
                        }
                        iconView.frame = iconFrame
                    }
                }
                                
                iconOffset += iconSize.width + iconSpacing
            } else {
                if let iconLayer = self.iconLayer {
                    self.iconLayer = nil
                    iconLayer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { _ in
                        iconLayer.removeFromSuperlayer()
                    })
                    iconLayer.animateScale(from: 1.0, to: 0.01, duration: 0.2, removeOnCompletion: false)
                }
                if let iconView = self.icon.view {
                    iconView.removeFromSuperview()
                }
            }
            
            let titleFrame = CGRect(origin: CGPoint(x: iconOffset, y: 0.0), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    titleView.isUserInteractionEnabled = false
                    self.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }
                        
            let size: CGSize
            if let _ = component.icon {
                size = CGSize(width: iconSize.width + iconSpacing + titleSize.width, height: titleSize.height)
            } else {
                size = titleSize
            }
             
            return size
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
