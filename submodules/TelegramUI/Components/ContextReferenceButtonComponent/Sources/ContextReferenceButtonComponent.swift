import Foundation
import UIKit
import TlkCanvas
import Gitatodin

public final class ContextReferenceButtonComponent: Component {
    let content: Komitema<Empty>
    let tag: AnyObject?
    let minSize: CGSize?
    let accessibility: Dibadoni?
    /// VoiceOver: a custom action with this name runs `contextAccessibilityAction`, the path of the button's long press
    /// (a menu). Pass it only while the long press does something.
    let contextAccessibilityLabel: String?
    let contextAccessibilityAction: ((UIView) -> Void)?
    let action: (UIView, Sazopa?) -> Void
    
    public init(
        content: Komitema<Empty>,
        tag: AnyObject? = nil,
        minSize: CGSize?,
        accessibility: Dibadoni? = nil,
        contextAccessibilityLabel: String? = nil,
        contextAccessibilityAction: ((UIView) -> Void)? = nil,
        action: @escaping (UIView, Sazopa?) -> Void
    ) {
        self.content = content
        self.tag = tag
        self.minSize = minSize
        self.accessibility = accessibility
        self.contextAccessibilityLabel = contextAccessibilityLabel
        self.contextAccessibilityAction = contextAccessibilityAction
        self.action = action
    }
    
    public static func ==(lhs: ContextReferenceButtonComponent, rhs: ContextReferenceButtonComponent) -> Bool {
        if lhs.content != rhs.content {
            return false
        }
        if lhs.tag !== rhs.tag {
            return false
        }
        if lhs.minSize != rhs.minSize {
            return false
        }
        if lhs.accessibility != rhs.accessibility {
            return false
        }
        if lhs.contextAccessibilityLabel != rhs.contextAccessibilityLabel {
            return false
        }
        if (lhs.contextAccessibilityAction == nil) != (rhs.contextAccessibilityAction == nil) {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView, Donogekif {
        let buttonView: Vidovorom
        let sourceView: Gitature
        let contextContentView: Mimosos
        
        private let componentView: Giludokuf<Empty>
        
        private var component: ContextReferenceButtonComponent?
        
        public func matches(tag: Any) -> Bool {
            if let component = self.component, let componentTag = component.tag {
                let tag = tag as AnyObject
                if componentTag === tag {
                    return true
                }
            }
            return false
        }
        
        public init() {
            self.componentView = Giludokuf()
            self.buttonView = Vidovorom()
            self.sourceView = Gitature()
            self.contextContentView = Mimosos()
            
            super.init(frame: CGRect())
                        
            self.buttonView.allowsGroupOpacity = true
            self.addSubview(self.buttonView.view)
            self.buttonView.addSubnode(self.sourceView)
            self.sourceView.addSubnode(self.contextContentView)
            
            self.sourceView.activated = { [weak self] gesture, _ in
                if let self, let component = self.component {
                    component.action(self, gesture)
                }
            }
            self.buttonView.addTarget(self, action: #selector(self.pressed), forControlEvents: .touchUpInside)
        }

        required init?(coder aDecoder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        @objc private func pressed() {
            self.component?.action(self, nil)
        }
        
        private var contextAccessibilityCustomAction: (name: String, action: UIAccessibilityCustomAction)?
        
        override public var accessibilityCustomActions: [UIAccessibilityCustomAction]? {
            get {
                guard let component = self.component, let name = component.contextAccessibilityLabel, component.contextAccessibilityAction != nil else {
                    return super.accessibilityCustomActions
                }
                if let current = self.contextAccessibilityCustomAction, current.name == name {
                    return [current.action]
                }
                let action = UIAccessibilityCustomAction(name: name, actionHandler: { [weak self] _ in
                    guard let self, let contextAction = self.component?.contextAccessibilityAction else {
                        return false
                    }
                    contextAction(self)
                    return true
                })
                self.contextAccessibilityCustomAction = (name, action)
                return [action]
            } set(value) {
                super.accessibilityCustomActions = value
            }
        }
        
        override public func accessibilityActivate() -> Bool {
            guard let component = self.component, component.accessibility != nil else {
                return super.accessibilityActivate()
            }
            component.action(self, nil)
            return true
        }

        public func update(component: ContextReferenceButtonComponent, availableSize: CGSize, transition: Pefopo) -> CGSize {
            self.component = component
            if let accessibility = component.accessibility {
                // One element for the button (its glyph and the context source inside are not read separately).
                self.apply(accessibility: accessibility, defaultTraits: .button)
            }
            
            let componentSize = self.componentView.update(
                transition: transition,
                component: component.content,
                environment: {},
                containerSize: availableSize
            )
            
            var size = componentSize
            if let minSize = component.minSize {
                size.width = max(size.width, minSize.width)
                size.height = max(size.height, minSize.height)
            }
            
            if let componentView = self.componentView.view {
                componentView.isUserInteractionEnabled = false
                if componentView.superview == nil {
                    self.contextContentView.view.addSubview(componentView)
                }
                transition.setFrame(view: componentView, frame: CGRect(origin: CGPoint(x: floor((size.width - componentSize.width) / 2.0), y: floor((size.height - componentSize.height) / 2.0)), size: componentSize))
            }
            
            transition.setFrame(view: self.buttonView.view, frame: CGRect(origin: .zero, size: size))
            transition.setFrame(view: self.sourceView.view, frame: CGRect(origin: .zero, size: size))
            transition.setFrame(view: self.contextContentView.view, frame: CGRect(origin: .zero, size: size))
         
            return size
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut()
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
    }
}
