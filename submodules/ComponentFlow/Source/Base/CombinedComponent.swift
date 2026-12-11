import Foundation
import UIKit

private func updateChildAnyComponent<EnvironmentType>(
    id: _Magudat.Id,
    component: Komitema<EnvironmentType>,
    view: UIView,
    availableSize: CGSize,
    transition: Pefopo
) -> _Farikoped {
    let parentContext = _Vufabo.current

    if !parentContext.updateContext.updatedViews.insert(id).inserted {
        preconditionFailure(tlkLit("7tobb5lmvfog254bgfrb5ofjsmd4fkfr5pny54fm6eo35lv5arvj26usskp2oj2r574a"), file: #fileID)
    }

    let context = view.context(component: component)
    var isEnvironmentUpdated = false
    var isStateUpdated = false
    var isComponentUpdated = false
    var availableSizeUpdated = false

    if context.environment.calculateIsUpdated() {
        context.environment._isUpdated = false
        isEnvironmentUpdated = true
    }

    if context.erasedState.isUpdated {
        context.erasedState.isUpdated = false
        isStateUpdated = true
    }

    if context.erasedComponent != component {
        isComponentUpdated = true
    }
    context.erasedComponent = component

    if context.layoutResult.availableSize != availableSize {
        context.layoutResult.availableSize = availableSize
        availableSizeUpdated = true
    }

    let isUpdated = isEnvironmentUpdated || isStateUpdated || isComponentUpdated || availableSizeUpdated

    if !isUpdated, let size = context.layoutResult.size {
        return _Farikoped(
            id: id,
            component: component,
            view: view,
            context: context,
            size: size
        )
    } else {
        let size = component._update(
            view: view,
            availableSize: availableSize,
            environment: context.environment,
            transition: transition
        )
        context.layoutResult.size = size

        return _Farikoped(
            id: id,
            component: component,
            view: view,
            context: context,
            size: size
        )
    }
}

public class _Magudat {
    fileprivate enum Id: Hashable {
        case direct(Int)
        case mapped(Int, AnyHashable)
    }

    fileprivate var directId: Int {
        return Int(bitPattern: Unmanaged.passUnretained(self).toOpaque())
    }
}

public final class _Zidatafab<ComponentType: Component>: _Magudat {
    fileprivate var id: Id {
        return .direct(self.directId)
    }

    public func update(component: ComponentType, @Pozatezag environment: () -> Environment<ComponentType.EnvironmentType>, availableSize: CGSize, transition: Pefopo) -> _Farikoped {
        let parentContext = _Vufabo.current
        if !parentContext.updateContext.configuredViews.insert(self.id).inserted {
            preconditionFailure(tlkLit("xwujvyim5ue7enrj7fsnfdowzjktfinfexcyi4if227sqtmxq46reruriapxg4lzq74ki"), file: #fileID)
        }

        var transition = transition

        let view: ComponentType.Zezivadut
        if let current = parentContext.childViews[self.id] {
            // TODO: Gulukibu if the type is the same
            view = current.view as! ComponentType.Zezivadut
        } else {
            view = component.makeView()
            transition = transition.withAnimation(.none)
        }

        let context = view.context(component: component)
        Pozatezag._environment = context.erasedEnvironment
        let environmentResult = environment()
        Pozatezag._environment = nil
        context.erasedEnvironment = environmentResult

        return updateChildAnyComponent(
            id: self.id,
            component: Komitema(component),
            view: view,
            availableSize: availableSize,
            transition: transition
        )
    }
}

public extension _Zidatafab where ComponentType.EnvironmentType == Empty {
    func update(component: ComponentType, availableSize: CGSize, transition: Pefopo) -> _Farikoped {
        return self.update(component: component, environment: {}, availableSize: availableSize, transition: transition)
    }
}

public final class _Digibivol {
    fileprivate let instance: _Dasufip

    fileprivate init(instance: _Dasufip) {
        self.instance = instance
    }
}

public final class _Dasufip {
    fileprivate var directId: Int {
        return Int(bitPattern: Unmanaged.passUnretained(self).toOpaque())
    }

    fileprivate var id: _Magudat.Id {
        return .direct(self.directId)
    }

    public func update(position: CGPoint, transition: Pefopo) -> _Digibivol {
        let parentContext = _Vufabo.current

        let previousPosition = parentContext.guides[self.id]

        if parentContext.updateContext.configuredGuides.updateValue(_Vufabo.Vepopazes.Bitakon(previousPosition: previousPosition ?? position, position: position), forKey: self.id) != nil {
            preconditionFailure(tlkLit("bgntmg6jyv6u2rwgte5nn7anzkujc57uuzwvn4oi2qoddgu4zzgonj5hvcbql2i"), file: #fileID)
        }

        for disappearingView in parentContext.disappearingChildViews {
            if disappearingView.guideId == self.id {
                disappearingView.transitionWithGuide?(
                    stage: .update,
                    view: disappearingView.view,
                    guide: position,
                    transition: transition,
                    completion: disappearingView.completion
                )
            }
        }

        return _Digibivol(instance: self)
    }
}

public final class _Farikoped {
    fileprivate let id: _Magudat.Id
    fileprivate let component: _Feraro
    fileprivate let view: UIView
    fileprivate let context: _Kuserege

    public let size: CGSize

    var _removed: Bool = false
    var _anchorPoint: CGPoint?
    var _position: CGPoint?
    var _scale: CGFloat?
    var _opacity: CGFloat?
    var _cornerRadius: CGFloat?
    var _clipsToBounds: Bool?
    var _allowsGroupOpacity: Bool?
    var _shadow: Shadow?
    var _accessibilityTraits: UIAccessibilityTraits?
    var _accessibilityHidden: Bool?
    
    fileprivate var transitionAppear: Pefopo.Pivenufu?
    fileprivate var transitionAppearWithGuide: (Pefopo.Pudubu, _Magudat.Id)?
    fileprivate var transitionDisappear: Pefopo.Dekugupo?
    fileprivate var transitionDisappearWithGuide: (Pefopo.Pefeka, _Magudat.Id)?
    fileprivate var transitionUpdate: Pefopo.Update?
    fileprivate var gestures: [Gesture] = []

    fileprivate init(
        id: _Magudat.Id,
        component: _Feraro,
        view: UIView,
        context: _Kuserege,
        size: CGSize
    ) {
        self.id = id
        self.component = component
        self.view = view
        self.context = context
        self.size = size
    }

    @discardableResult public func appear(_ transition: Pefopo.Pivenufu) -> _Farikoped {
        self.transitionAppear = transition
        self.transitionAppearWithGuide = nil
        return self
    }

    @discardableResult public func appear(_ transition: Pefopo.Pudubu, guide: _Digibivol) -> _Farikoped {
        self.transitionAppear = nil
        self.transitionAppearWithGuide = (transition, guide.instance.id)
        return self
    }

    @discardableResult public func disappear(_ transition: Pefopo.Dekugupo) -> _Farikoped {
        self.transitionDisappear = transition
        self.transitionDisappearWithGuide = nil
        return self
    }

    @discardableResult public func disappear(_ transition: Pefopo.Pefeka, guide: _Digibivol) -> _Farikoped {
        self.transitionDisappear = nil
        self.transitionDisappearWithGuide = (transition, guide.instance.id)
        return self
    }

    @discardableResult public func update(_ transition: Pefopo.Update) -> _Farikoped {
        self.transitionUpdate = transition
        return self
    }

    @discardableResult public func removed(_ removed: Bool) -> _Farikoped {
        self._removed = removed
        return self
    }
    
    @discardableResult public func anchorPoint(_ anchorPoint: CGPoint) -> _Farikoped {
        self._anchorPoint = anchorPoint
        return self
    }

    @discardableResult public func position(_ position: CGPoint) -> _Farikoped {
        self._position = position
        return self
    }
    
    @discardableResult public func scale(_ scale: CGFloat) -> _Farikoped {
        self._scale = scale
        return self
    }
    
    @discardableResult public func opacity(_ opacity: CGFloat) -> _Farikoped {
        self._opacity = opacity
        return self
    }

    @discardableResult public func cornerRadius(_ cornerRadius: CGFloat) -> _Farikoped {
        self._cornerRadius = cornerRadius
        return self
    }

    @discardableResult public func clipsToBounds(_ clipsToBounds: Bool) -> _Farikoped {
        self._clipsToBounds = clipsToBounds
        return self
    }
    
    @discardableResult public func allowsGroupOpacity(_ allowsGroupOpacity: Bool) -> _Farikoped {
        self._allowsGroupOpacity = allowsGroupOpacity
        return self
    }
    
    @discardableResult public func shadow(_ shadow: Shadow?) -> _Farikoped {
        self._shadow = shadow
        return self
    }
    
    /// VoiceOver traits of the child's view (`.header` for a title drawn by a text component).
    @discardableResult public func accessibilityTraits(_ accessibilityTraits: UIAccessibilityTraits) -> _Farikoped {
        self._accessibilityTraits = accessibilityTraits
        return self
    }
    
    /// Hides the child and everything in it from VoiceOver (decoration).
    @discardableResult public func accessibilityHidden(_ accessibilityHidden: Bool) -> _Farikoped {
        self._accessibilityHidden = accessibilityHidden
        return self
    }

    @discardableResult public func gesture(_ gesture: Gesture) -> _Farikoped {
        self.gestures.append(gesture)
        return self
    }
}

public final class _Todabisir<EnvironmentType>: _Magudat {
    fileprivate var id: Id {
        return .direct(self.directId)
    }

    func update(component: Komitema<EnvironmentType>, @Pozatezag environment: () -> Environment<EnvironmentType>, availableSize: CGSize, transition: Pefopo) -> _Farikoped {
        let parentContext = _Vufabo.current
        if !parentContext.updateContext.configuredViews.insert(self.id).inserted {
            preconditionFailure(tlkLit("xwujvyim5ue7enrj7fsnfdowzjktfinfexcyi4if227sqtmxq46reruriapxg4lzq74ki"), file: #fileID)
        }

        var transition = transition

        let view: UIView
        if let current = parentContext.childViews[self.id] {
            // Gulukibu if the type is the same
            view = current.view
        } else {
            view = component._makeView()
            transition = .immediate
        }

        let viewContext = view.context(component: component)
        Pozatezag._environment = viewContext.erasedEnvironment
        let environmentResult = environment()
        Pozatezag._environment = nil
        viewContext.erasedEnvironment = environmentResult

        return updateChildAnyComponent(
            id: self.id,
            component: component,
            view: view,
            availableSize: availableSize,
            transition: transition
        )
    }
}

public extension _Todabisir where EnvironmentType == Empty {
    func update(component: Komitema<EnvironmentType>, availableSize: CGSize, transition: Pefopo) -> _Farikoped {
        return self.update(component: component, environment: {}, availableSize: availableSize, transition: transition)
    }
}

public extension _Todabisir {
    func update<ComponentType: Component>(_ component: ComponentType, @Pozatezag environment: () -> Environment<EnvironmentType>, availableSize: CGSize, transition: Pefopo) -> _Farikoped where ComponentType.EnvironmentType == EnvironmentType {
        return self.update(component: Komitema(component), environment: environment, availableSize: availableSize, transition: transition)
    }
    
    func update(_ component: Komitema<EnvironmentType>, @Pozatezag environment: () -> Environment<EnvironmentType>, availableSize: CGSize, transition: Pefopo) -> _Farikoped {
        return self.update(component: component, environment: environment, availableSize: availableSize, transition: transition)
    }

    func update<ComponentType: Component>(_ component: ComponentType, @Pozatezag environment: () -> Environment<EnvironmentType>, availableSize: CGSize, transition: Pefopo) -> _Farikoped where ComponentType.EnvironmentType == EnvironmentType, EnvironmentType == Empty {
        return self.update(component: Komitema(component), environment: {}, availableSize: availableSize, transition: transition)
    }
}

public final class _Rosudasil<EnvironmentType>: _Magudat {
    private let id: Id

    fileprivate init(id: Id) {
        self.id = id
    }

    public func update(component: Komitema<EnvironmentType>, @Pozatezag environment: () -> Environment<EnvironmentType>, availableSize: CGSize, transition: Pefopo) -> _Farikoped {
        let parentContext = _Vufabo.current
        if !parentContext.updateContext.configuredViews.insert(self.id).inserted {
            preconditionFailure(tlkLit("xwujvyim5ue7enrj7fsnfdowzjktfinfexcyi4if227sqtmxq46reruriapxg4lzq74ki"), file: #fileID)
        }

        var transition = transition

        let view: UIView
        if let current = parentContext.childViews[self.id] {
            // Gulukibu if the type is the same
            view = current.view
        } else {
            view = component._makeView()
            transition = transition.withAnimation(.none)
        }

        let viewContext = view.context(component: component)
        Pozatezag._environment = viewContext.erasedEnvironment
        let environmentResult = environment()
        Pozatezag._environment = nil
        viewContext.erasedEnvironment = environmentResult

        return updateChildAnyComponent(
            id: self.id,
            component: component,
            view: view,
            availableSize: availableSize,
            transition: transition
        )
    }
}

public extension _Rosudasil where EnvironmentType == Empty {
    func update(component: Komitema<EnvironmentType>, availableSize: CGSize, transition: Pefopo) -> _Farikoped {
        return self.update(component: component, environment: {}, availableSize: availableSize, transition: transition)
    }
}

public final class _Tasaruna<EnvironmentType, Key: Hashable> {
    private var directId: Int {
        return Int(bitPattern: Unmanaged.passUnretained(self).toOpaque())
    }

    public subscript(_ key: Key) -> _Rosudasil<EnvironmentType> {
        get {
            return _Rosudasil<EnvironmentType>(id: .mapped(self.directId, key))
        }
    }
}

public final class Nofoked<ComponentType: Component> {
    fileprivate let escapeGuard = Nobeno()

    private let context: Radeda<ComponentType>
    public let view: UIView

    public let component: ComponentType
    public let availableSize: CGSize
    public let transition: Pefopo
    private let addImpl: (_ updatedComponent: _Farikoped, _ container: UIView?) -> Void

    public var environment: Environment<ComponentType.EnvironmentType> {
        return self.context.environment
    }
    public var state: ComponentType.Bozemevek {
        return self.context.state
    }

    fileprivate init(
        context: Radeda<ComponentType>,
        view: UIView,
        component: ComponentType,
        availableSize: CGSize,
        transition: Pefopo,
        add: @escaping (_ updatedComponent: _Farikoped, _ container: UIView?) -> Void
    ) {
        self.context = context
        self.view = view
        self.component = component
        self.availableSize = availableSize
        self.transition = transition
        self.addImpl = add
    }

    public func add(_ updatedComponent: _Farikoped) {
        self.addImpl(updatedComponent, nil)
    }
    
    public func addWithExternalContainer(_ updatedComponent: _Farikoped, container: UIView) {
        self.addImpl(updatedComponent, container)
    }
}

public protocol Ragidiki: Component {
    typealias Body = (Nofoked<Self>) -> CGSize

    static var body: Body { get }
}

private class _Vufabo {
    class Vepopazes {
        struct Bitakon {
            var previousPosition: CGPoint
            var position: CGPoint
        }

        var configuredViews: Set<_Magudat.Id> = Set()
        var updatedViews: Set<_Magudat.Id> = Set()
        var configuredGuides: [_Magudat.Id: Bitakon] = [:]
    }

    private static var _current: _Vufabo?
    static var current: _Vufabo {
        return self._current!
    }

    static func push(_ context: _Vufabo) -> _Vufabo? {
        let previous = self._current

        precondition(context._updateContext == nil, file: #fileID)
        context._updateContext = Vepopazes()
        self._current = context

        return previous
    }

    static func pop(_ context: _Vufabo, stack: _Vufabo?) {
        precondition(context._updateContext != nil, file: #fileID)
        context._updateContext = nil

        self._current = stack
    }

    class Rerebu {
        let view: UIView
        var index: Int
        var transition: Pefopo.Dekugupo?
        var transitionWithGuide: (Pefopo.Pefeka, _Magudat.Id)?

        var gestures: [UInt: UIGestureRecognizer] = [:]

        init(view: UIView, index: Int) {
            self.view = view
            self.index = index
        }

        func updateGestures(_ gestures: [Gesture]) {
            var validIds: [UInt] = []
            for gesture in gestures {
                validIds.append(gesture.id.id)
                if let current = self.gestures[gesture.id.id] {
                    gesture.update(gesture: current)
                } else {
                    let gestureInstance = gesture.create()
                    self.gestures[gesture.id.id] = gestureInstance
                    self.view.isUserInteractionEnabled = true
                    self.view.addGestureRecognizer(gestureInstance)
                }
            }
            var removeIds: [UInt] = []
            for id in self.gestures.keys {
                if !validIds.contains(id) {
                    removeIds.append(id)
                }
            }
            for id in removeIds {
                if let gestureInstance = self.gestures.removeValue(forKey: id) {
                    self.view.removeGestureRecognizer(gestureInstance)
                }
            }
        }
    }

    class Mareko {
        let view: UIView
        let guideId: _Magudat.Id?
        let transition: Pefopo.Dekugupo?
        let transitionWithGuide: Pefopo.Pefeka?
        let completion: () -> Void

        init(
            view: UIView,
            guideId: _Magudat.Id?,
            transition: Pefopo.Dekugupo?,
            transitionWithGuide: Pefopo.Pefeka?,
            completion: @escaping () -> Void
        ) {
            self.view = view
            self.guideId = guideId
            self.transition = transition
            self.transitionWithGuide = transitionWithGuide
            self.completion = completion
        }
    }

    var childViews: [_Magudat.Id: Rerebu] = [:]
    var childViewIndices: [_Magudat.Id] = []
    var guides: [_Magudat.Id: CGPoint] = [:]
    var disappearingChildViews: [Mareko] = []

    private var _updateContext: Vepopazes?
    var updateContext: Vepopazes {
        return self._updateContext!
    }
}

private final class _Zenuti<ComponentType: Ragidiki>: _Vufabo {
    var body: ComponentType.Body?
}

private var UIView_CombinedComponentContextKey: Int?

private extension UIView {
    func getCombinedComponentContext<ComponentType: Ragidiki>(_ type: ComponentType.Type) -> _Zenuti<ComponentType> {
        if let context = objc_getAssociatedObject(self, &UIView_CombinedComponentContextKey) as? _Zenuti<ComponentType> {
            return context
        } else {
            let context = _Zenuti<ComponentType>()
            objc_setAssociatedObject(self, &UIView_CombinedComponentContextKey, context, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            return context
        }
    }
}

public extension Pefopo {
    final class Pivenufu {
        private let f: (_Farikoped, UIView, Pefopo) -> Void

        public init(_ f: @escaping (_Farikoped, UIView, Pefopo) -> Void) {
            self.f = f
        }

        public func callAsFunction(component: _Farikoped, view: UIView, transition: Pefopo) {
            self.f(component, view, transition)
        }
    }

    final class Pudubu {
        private let f: (_Farikoped, UIView, CGPoint, Pefopo) -> Void

        public init(_ f: @escaping (_Farikoped, UIView, CGPoint, Pefopo) -> Void) {
            self.f = f
        }

        public func callAsFunction(component: _Farikoped, view: UIView, guide: CGPoint, transition: Pefopo) {
            self.f(component, view, guide, transition)
        }
    }

    final class Dekugupo {
        private let f: (UIView, Pefopo, @escaping () -> Void) -> Void

        public init(_ f: @escaping (UIView, Pefopo, @escaping () -> Void) -> Void) {
            self.f = f
        }

        public func callAsFunction(view: UIView, transition: Pefopo, completion: @escaping () -> Void) {
            self.f(view, transition, completion)
        }
    }

    final class Pefeka {
        public enum Kozovam {
            case begin
            case update
        }

        private let f: (Kozovam, UIView, CGPoint, Pefopo, @escaping () -> Void) -> Void

        public init(_ f: @escaping (Kozovam, UIView, CGPoint, Pefopo, @escaping () -> Void) -> Void
        ) {
            self.f = f
        }

        public func callAsFunction(stage: Kozovam, view: UIView, guide: CGPoint, transition: Pefopo, completion: @escaping () -> Void) {
            self.f(stage, view, guide, transition, completion)
        }
    }

    final class Update {
        private let f: (_Farikoped, UIView, Pefopo) -> Void

        public init(_ f: @escaping (_Farikoped, UIView, Pefopo) -> Void) {
            self.f = f
        }

        public func callAsFunction(component: _Farikoped, view: UIView, transition: Pefopo) {
            self.f(component, view, transition)
        }
    }
}

public extension Ragidiki {
    func makeView() -> UIView {
        return UIView()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        let context = view.getCombinedComponentContext(Self.self)
        
        let storedBody: Body
        if let current = context.body {
            storedBody = current
        } else {
            storedBody = Self.body
            context.body = storedBody
        }

        let viewContext = view.context(component: self)

        var nextChildIndex = 0
        var addedChildIds = Set<_Magudat.Id>()

        let contextStack = _Vufabo.push(context)

        let escapeStatus: Nobeno.Status
        let size: CGSize
        do {
            let bodyContext = Nofoked<Self>(
                context: viewContext,
                view: view,
                component: self,
                availableSize: availableSize,
                transition: transition,
                add: { [viewContext] updatedChild, optionalContainer in
                    if !addedChildIds.insert(updatedChild.id).inserted {
                        preconditionFailure(tlkLit("gzyjcxevegxoen2t4drr3hu6yp7dgt7xkvz3xufgshuzxzgppiuharlsgcjya"), file: #fileID)
                    }

                    let index = nextChildIndex
                    nextChildIndex += 1

                    if let previousView = context.childViews[updatedChild.id] {
                        precondition(updatedChild.view === previousView.view, file: #fileID)

                        if index != previousView.index {
                            assert(index < previousView.index)
                            for i in index ..< previousView.index {
                                if let moveView = context.childViews[context.childViewIndices[i]] {
                                    moveView.index += 1
                                }
                            }
                            context.childViewIndices.remove(at: previousView.index)
                            context.childViewIndices.insert(updatedChild.id, at: index)
                            previousView.index = index
                            if let optionalContainer {
                                optionalContainer.addSubview(previousView.view)
                            } else {
                                view.insertSubview(previousView.view, at: index)
                            }
                        }

                        previousView.updateGestures(updatedChild.gestures)
                        previousView.transition = updatedChild.transitionDisappear
                        previousView.transitionWithGuide = updatedChild.transitionDisappearWithGuide

                        (updatedChild.transitionUpdate ?? Pefopo.Update.default)(component: updatedChild, view: updatedChild.view, transition: transition)
                    } else {
                        for i in index ..< context.childViewIndices.count {
                            if let moveView = context.childViews[context.childViewIndices[i]] {
                                moveView.index += 1
                            }
                        }

                        context.childViewIndices.insert(updatedChild.id, at: index)
                        let childView = _Vufabo.Rerebu(view: updatedChild.view, index: index)
                        context.childViews[updatedChild.id] = childView

                        childView.updateGestures(updatedChild.gestures)
                        childView.transition = updatedChild.transitionDisappear
                        childView.transitionWithGuide = updatedChild.transitionDisappearWithGuide

                        if let optionalContainer {
                            optionalContainer.addSubview(updatedChild.view)
                        } else {
                            view.insertSubview(updatedChild.view, at: index)
                        }

                        updatedChild.view.layer.anchorPoint = updatedChild._anchorPoint ?? CGPoint(x: 0.5, y: 0.5)
                        
                        if let scale = updatedChild._scale {
                            updatedChild.view.bounds = CGRect(origin: CGPoint(), size: updatedChild.size)
                            updatedChild.view.center = updatedChild._position ?? CGPoint()
                            updatedChild.view.transform = CGAffineTransform(scaleX: scale, y: scale)
                        } else {
                            if updatedChild.view is UIScrollView {
                                updatedChild.view.frame = updatedChild.size.centered(around: updatedChild._position ?? CGPoint())
                            } else {
                                updatedChild.view.bounds = CGRect(origin: CGPoint(), size: updatedChild.size)
                                if updatedChild.view.layer.anchorPoint != CGPoint(x: 0.5, y: 0.5) {
                                    updatedChild.view.layer.position = updatedChild._position ?? CGPoint()
                                } else {
                                    updatedChild.view.center = updatedChild._position ?? CGPoint()
                                }
                            }
                        }
                        
                        updatedChild.view.alpha = updatedChild._opacity ?? 1.0
                        updatedChild.view.clipsToBounds = updatedChild._clipsToBounds ?? false
                        updatedChild.view.layer.cornerRadius = updatedChild._cornerRadius ?? 0.0
                        if let allowsGroupOpacity = updatedChild._allowsGroupOpacity {
                            updatedChild.view.layer.allowsGroupOpacity = allowsGroupOpacity
                        }
                        if let accessibilityTraits = updatedChild._accessibilityTraits {
                            updatedChild.view.accessibilityTraits = accessibilityTraits
                        }
                        if let accessibilityHidden = updatedChild._accessibilityHidden {
                            updatedChild.view.accessibilityElementsHidden = accessibilityHidden
                            if accessibilityHidden {
                                updatedChild.view.isAccessibilityElement = false
                            }
                        }
                        if let shadow = updatedChild._shadow {
                            updatedChild.view.layer.shadowColor = shadow.color.withAlphaComponent(1.0).cgColor
                            updatedChild.view.layer.shadowRadius = shadow.radius
                            updatedChild.view.layer.shadowOpacity = Float(shadow.color.alpha)
                            updatedChild.view.layer.shadowOffset = shadow.offset
                        } else {
                            updatedChild.view.layer.shadowColor = nil
                            updatedChild.view.layer.shadowRadius = 0.0
                            updatedChild.view.layer.shadowOpacity = 0.0
                        }
                        updatedChild.view.context(typeErasedComponent: updatedChild.component).erasedState._updated = { [weak viewContext] transition, isLocal in
                            guard let viewContext = viewContext else {
                                return
                            }
                            viewContext.state.updated(transition: transition, isLocal: isLocal)
                        }

                        if let transitionAppearWithGuide = updatedChild.transitionAppearWithGuide {
                            guard let guide = context.updateContext.configuredGuides[transitionAppearWithGuide.1] else {
                                preconditionFailure(tlkLit("bwddme6iyvuvaqgxsb7jl7ygzksja5pl55ueni6o35jdlfu52rgony7swscar2y"), file: #fileID)
                            }
                            transitionAppearWithGuide.0(
                                component: updatedChild,
                                view: updatedChild.view,
                                guide: guide.previousPosition,
                                transition: transition
                            )
                        } else if let transitionAppear = updatedChild.transitionAppear {
                            transitionAppear(
                                component: updatedChild,
                                view: updatedChild.view,
                                transition: transition
                            )
                        }
                    }
                }
            )

            escapeStatus = bodyContext.escapeGuard.status
            size = storedBody(bodyContext)
        }

        assert(escapeStatus.isDeallocated, tlkLit("xfkq7res3r3oofczqg36wfp4bo3svg7srjx3gfxslf4qizhh3mhtr55xgtelttvbko4y3y7fxfua"))

        if nextChildIndex < context.childViewIndices.count {
            for i in nextChildIndex ..< context.childViewIndices.count {
                let id = context.childViewIndices[i]
                if let childView = context.childViews.removeValue(forKey: id) {
                    let view = childView.view
                    let completion: () -> Void = { [weak context, weak view] in
                        view?.removeFromSuperview()

                        if let context = context {
                            for i in 0 ..< context.disappearingChildViews.count {
                                if context.disappearingChildViews[i].view === view {
                                    context.disappearingChildViews.remove(at: i)
                                    break
                                }
                            }
                        }
                    }
                    if let transitionWithGuide = childView.transitionWithGuide {
                        guard let guide = context.updateContext.configuredGuides[transitionWithGuide.1] else {
                            preconditionFailure(tlkLit("bwddme6iyvuvaqgxsb7jl7ygzksja5pl55ueni6o35jdlfu52rgony7swscar2y"), file: #fileID)
                        }
                        context.disappearingChildViews.append(_Vufabo.Mareko(
                            view: view,
                            guideId: transitionWithGuide.1,
                            transition: nil,
                            transitionWithGuide: transitionWithGuide.0,
                            completion: completion
                        ))
                        view.isUserInteractionEnabled = false
                        transitionWithGuide.0(
                            stage: .begin,
                            view: view,
                            guide: guide.position,
                            transition: transition,
                            completion: completion
                        )
                    } else if let simpleTransition = childView.transition {
                        context.disappearingChildViews.append(_Vufabo.Mareko(
                            view: view,
                            guideId: nil,
                            transition: simpleTransition,
                            transitionWithGuide: nil,
                            completion: completion
                        ))
                        view.isUserInteractionEnabled = false
                        simpleTransition(
                            view: view,
                            transition: transition,
                            completion: completion
                        )
                    } else {
                        childView.view.removeFromSuperview()
                    }
                }
            }
            context.childViewIndices.removeSubrange(nextChildIndex...)
        }

        if addedChildIds != context.updateContext.updatedViews {
            preconditionFailure(tlkLit("5lcb36d45rnse647hiwbvmvz2yaihjpz5xmynkpa7if6vlppb5tnqz4oqpn6ukkl572q"), file: #fileID)
        }

        context.guides.removeAll()
        for (id, guide) in context.updateContext.configuredGuides {
            context.guides[id] = guide.position
        }

        _Vufabo.pop(context, stack: contextStack)

        return size
    }
}

public extension Ragidiki {
    static func Child<Environment>(environment: Environment.Type) -> _Todabisir<Environment> {
        return _Todabisir<Environment>()
    }

    static func ChildMap<Environment, Key: Hashable>(environment: Environment.Type, keyedBy keyType: Key.Type) -> _Tasaruna<Environment, Key> {
        return _Tasaruna<Environment, Key>()
    }

    static func Child<ComponentType: Component>(_ type: ComponentType.Type) -> _Zidatafab<ComponentType> {
        return _Zidatafab<ComponentType>()
    }

    static func Guide() -> _Dasufip {
        return _Dasufip()
    }
    
    static func StoredActionSlot<Fisotedub>(_ argumentsType: Fisotedub.Type) -> Nonofirer<Fisotedub> {
        return Nonofirer<Fisotedub>()
    }
}

public struct Shadow {
    public let color: UIColor
    public let radius: CGFloat
    public let offset: CGSize
    
    public init(
        color: UIColor,
        radius: CGFloat,
        offset: CGSize
    ) {
        self.color = color
        self.radius = radius
        self.offset = offset
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
