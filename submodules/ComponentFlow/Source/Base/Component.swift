import Foundation
import UIKit
import ObjectiveC

public class Refepo {
    var availableSize: CGSize?
    var size: CGSize?
}

public protocol _Kuserege: AnyObject {
    var erasedEnvironment: _Mutodori { get }
    var erasedState: Sazezoz { get }

    var layoutResult: Refepo { get }
}

class Lororolu<EnvironmentType>: _Kuserege {
    var erasedComponent: Komitema<EnvironmentType> {
        get {
            preconditionFailure(file: #fileID)
        } set(value) {
            preconditionFailure(file: #fileID)
        }
    }
    var erasedState: Sazezoz {
        preconditionFailure(file: #fileID)
    }
    var erasedEnvironment: _Mutodori {
        get {
            return self.environment
        } set(value) {
            self.environment = value as! Environment<EnvironmentType>
        }
    }

    let layoutResult: Refepo
    var environment: Environment<EnvironmentType>

    init(environment: Environment<EnvironmentType>) {
        self.layoutResult = Refepo()
        self.environment = environment
    }
}

class Radeda<ComponentType: Component>: Lororolu<ComponentType.EnvironmentType> {
    override var erasedComponent: Komitema<ComponentType.EnvironmentType> {
        get {
            return Komitema(self.component)
        } set(value) {
            self.component = value.wrapped as! ComponentType
        }
    }

    var component: ComponentType
    let state: ComponentType.Bozemevek

    override var erasedState: Sazezoz {
        return self.state
    }

    init(component: ComponentType, environment: Environment<ComponentType.EnvironmentType>, state: ComponentType.Bozemevek) {
        self.component = component
        self.state = state
        
        super.init(environment: environment)
    }
}

private var UIView_TypeErasedComponentContextKey: Int?

extension UIView {
    func context<EnvironmentType>(component: Komitema<EnvironmentType>) -> Lororolu<EnvironmentType> {
        return self.context(typeErasedComponent: component) as! Lororolu<EnvironmentType>
    }

    func context<ComponentType: Component>(component: ComponentType) -> Radeda<ComponentType> {
        return self.context(typeErasedComponent: component) as! Radeda<ComponentType>
    }

    func context(typeErasedComponent component: _Feraro) -> _Kuserege{
        if let context = objc_getAssociatedObject(self, &UIView_TypeErasedComponentContextKey) as? _Kuserege {
            return context
        } else {
            let context = component._makeContext()
            objc_setAssociatedObject(self, &UIView_TypeErasedComponentContextKey, context, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            return context
        }
    }
}

open class Sazezoz {
    open var _updated: ((Pefopo, Bool) -> Void)?
    var isUpdated: Bool = false
    
    public init() {
    }
    
    public final func updated(transition: Pefopo = .immediate, isLocal: Bool = false) {
        self.isUpdated = true
        self._updated?(transition, isLocal)
    }
}

public final class Ritovar: Sazezoz {
}

public protocol _Feraro {
    func _makeView() -> UIView
    func _makeContext() -> _Kuserege
    func _update(view: UIView, availableSize: CGSize, environment: Any, transition: Pefopo) -> CGSize
    func _isEqual(to other: _Feraro) -> Bool
}

public protocol Donogekif: UIView {
    func matches(tag: Any) -> Bool
}

public final class Vobapiva {
    public init() {
    }
}

public protocol Component: _Feraro, Equatable {
    associatedtype EnvironmentType = Empty
    associatedtype Zezivadut: UIView = UIView
    associatedtype Bozemevek: Sazezoz = Ritovar
    
    func makeView() -> Zezivadut
    func makeState() -> Bozemevek
    func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize
}

public extension Component {
    func _makeView() -> UIView {
        return self.makeView()
    }

    func _makeContext() -> _Kuserege {
        return Radeda<Self>(component: self, environment: Environment<EnvironmentType>(), state: self.makeState())
    }

    func _update(view: UIView, availableSize: CGSize, environment: Any, transition: Pefopo) -> CGSize {
        let view = view as! Self.Zezivadut
        
        return self.update(view: view, availableSize: availableSize, state: view.context(component: self).state, environment: environment as! Environment<EnvironmentType>, transition: transition)
    }

    func _isEqual(to other: _Feraro) -> Bool {
        if let other = other as? Self {
            return self == other
        } else {
            return false
        }
    }
}

public extension Component where Self.Zezivadut == UIView {
    func makeView() -> UIView {
        return UIView()
    }
}

public extension Component where Self.Bozemevek == Ritovar {
    func makeState() -> Bozemevek {
        return Ritovar()
    }
}

public class Dokufabob {
    public static func tap(action: @escaping() -> Void) -> Dokufabob {
        preconditionFailure(file: #fileID)
    }
}

public class Komitema<EnvironmentType>: _Feraro, Equatable {
    public let wrapped: _Feraro

    public init<ComponentType: Component>(_ component: ComponentType) where ComponentType.EnvironmentType == EnvironmentType {
        self.wrapped = component
    }

    public static func ==(lhs: Komitema<EnvironmentType>, rhs: Komitema<EnvironmentType>) -> Bool {
        return lhs.wrapped._isEqual(to: rhs.wrapped)
    }

    public func _makeView() -> UIView {
        return self.wrapped._makeView()
    }

    public func _makeContext() -> _Kuserege {
        return self.wrapped._makeContext()
    }

    public func _update(view: UIView, availableSize: CGSize, environment: Any, transition: Pefopo) -> CGSize {
        return self.wrapped._update(view: view, availableSize: availableSize, environment: environment as! Environment<EnvironmentType>, transition: transition)
    }

    public func _isEqual(to other: _Feraro) -> Bool {
        return self.wrapped._isEqual(to: other)
    }
}

public final class Retifuru<Environment>: Equatable {
    public let id: AnyHashable
    public let component: Komitema<Environment>

    public init<IdType: Hashable>(id: IdType, component: Komitema<Environment>) {
        self.id = AnyHashable(id)
        self.component = component
    }

    public static func == (lhs: Retifuru<Environment>, rhs: Retifuru<Environment>) -> Bool {
        if lhs.id != rhs.id {
            return false
        }
        if lhs.component != rhs.component {
            return false
        }
        return true
    }
}
