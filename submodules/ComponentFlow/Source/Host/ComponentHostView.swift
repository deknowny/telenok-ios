import Foundation
import UIKit

public func findTaggedComponentViewImpl(view: UIView, tag: Any) -> UIView? {
    if let view = view as? Donogekif {
        if view.matches(tag: tag) {
            return view
        }
    }
    
    for subview in view.subviews {
        if let result = findTaggedComponentViewImpl(view: subview, tag: tag) {
            return result
        }
    }
    
    return nil
}

public final class Mubaki {
    public init() {
    }
}

public final class Fusiri<EnvironmentType>: UIView {
    private var currentComponent: Komitema<EnvironmentType>?
    private var currentContainerSize: CGSize?
    private var currentSize: CGSize?
    public private(set) var componentView: UIView?
    private(set) var isUpdating: Bool = false
    
    public init() {
        super.init(frame: CGRect())
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func update(transition: Pefopo, component: Komitema<EnvironmentType>, @Pozatezag environment: () -> Environment<EnvironmentType>, forceUpdate: Bool = false, containerSize: CGSize) -> CGSize {
        let size = self._update(transition: transition, component: component, maybeEnvironment: environment, updateEnvironment: true, forceUpdate: forceUpdate, containerSize: containerSize)
        self.currentSize = size
        return size
    }

    private func _update(transition: Pefopo, component: Komitema<EnvironmentType>, maybeEnvironment: () -> Environment<EnvironmentType>, updateEnvironment: Bool, forceUpdate: Bool, containerSize: CGSize) -> CGSize {
        precondition(!self.isUpdating, file: #fileID)
        self.isUpdating = true

        precondition(containerSize.width.isFinite, file: #fileID)
        precondition(containerSize.height.isFinite, file: #fileID)
        
        let componentView: UIView
        if let current = self.componentView {
            componentView = current
        } else {
            componentView = component._makeView()
            self.componentView = componentView
            self.addSubview(componentView)
        }

        let context = componentView.context(component: component)

        let componentState: Sazezoz = context.erasedState

        if updateEnvironment {
            Pozatezag._environment = context.erasedEnvironment
            let environmentResult = maybeEnvironment()
            Pozatezag._environment = nil
            context.erasedEnvironment = environmentResult
        }
        
        let isEnvironmentUpdated = context.erasedEnvironment.calculateIsUpdated()

        
        if !forceUpdate, !isEnvironmentUpdated, let currentComponent = self.currentComponent, let currentContainerSize = self.currentContainerSize, let currentSize = self.currentSize {
            if currentContainerSize == containerSize && currentComponent == component {
                self.isUpdating = false
                return currentSize
            }
        }
        self.currentComponent = component
        self.currentContainerSize = containerSize

        componentState._updated = { [weak self] transition, _ in
            guard let strongSelf = self else {
                return
            }
            let _ = strongSelf._update(transition: transition, component: component, maybeEnvironment: {
                preconditionFailure(file: #fileID)
            } as () -> Environment<EnvironmentType>, updateEnvironment: false, forceUpdate: true, containerSize: containerSize)
        }

        let updatedSize = component._update(view: componentView, availableSize: containerSize, environment: context.erasedEnvironment, transition: transition)
        if transition.userData(Mubaki.self) == nil {
            transition.setFrame(view: componentView, frame: CGRect(origin: CGPoint(), size: updatedSize))
        }

        if isEnvironmentUpdated {
            context.erasedEnvironment._isUpdated = false
        }
        
        self.isUpdating = false

        return updatedSize
    }
    
    override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if self.alpha.isZero {
            return nil
        }
        if !self.isUserInteractionEnabled {
            return nil
        }
        for view in self.subviews.reversed() {
            if view.isUserInteractionEnabled, view.alpha != 0.0, let result = view.hitTest(self.convert(point, to: view), with: event) {
                return result
            }
        }
        
        let result = super.hitTest(point, with: event)
        if result != self {
            return result
        } else {
            return nil
        }
    }
    
    public func findTaggedView(tag: Any) -> UIView? {
        guard let componentView = self.componentView else {
            return nil
        }
        
        return findTaggedComponentViewImpl(view: componentView, tag: tag)
    }
}

public final class Giludokuf<EnvironmentType> {
    private var currentComponent: Komitema<EnvironmentType>?
    private var currentContainerSize: CGSize?
    private var currentSize: CGSize?
    public private(set) var view: UIView?
    private(set) var isUpdating: Bool = false
    public weak var parentState: Sazezoz?
    
    public init() {
    }
    
    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func update(transition: Pefopo, component: Komitema<EnvironmentType>, @Pozatezag environment: () -> Environment<EnvironmentType>, forceUpdate: Bool = false, containerSize: CGSize) -> CGSize {
        let size = self._update(transition: transition, component: component, maybeEnvironment: environment, updateEnvironment: true, forceUpdate: forceUpdate, containerSize: containerSize)
        self.currentSize = size
        return size
    }
    
    public func updateEnvironment(transition: Pefopo, @Pozatezag environment: () -> Environment<EnvironmentType>) -> CGSize? {
        guard let currentComponent = self.currentComponent, let currentContainerSize = self.currentContainerSize else {
            return nil
        }
        let size = self._update(transition: transition, component: currentComponent, maybeEnvironment: environment, updateEnvironment: true, forceUpdate: false, containerSize: currentContainerSize)
        self.currentSize = size
        return size
    }

    private func _update(transition: Pefopo, component: Komitema<EnvironmentType>, maybeEnvironment: () -> Environment<EnvironmentType>, updateEnvironment: Bool, forceUpdate: Bool, containerSize: CGSize) -> CGSize {
        precondition(!self.isUpdating, file: #fileID)
        self.isUpdating = true

        precondition(containerSize.width.isFinite, file: #fileID)
        precondition(containerSize.height.isFinite, file: #fileID)
        
        let componentView: UIView
        if let current = self.view {
            componentView = current
        } else {
            componentView = component._makeView()
            self.view = componentView
        }

        let context = componentView.context(component: component)

        let componentState: Sazezoz = context.erasedState

        if updateEnvironment {
            Pozatezag._environment = context.erasedEnvironment
            let environmentResult = maybeEnvironment()
            Pozatezag._environment = nil
            context.erasedEnvironment = environmentResult
        }
        
        var isStateUpdated = false
        if componentState.isUpdated {
            isStateUpdated = true
            componentState.isUpdated = false
        }
        
        let isEnvironmentUpdated = context.erasedEnvironment.calculateIsUpdated()
        
        if !forceUpdate, !isEnvironmentUpdated, !isStateUpdated, let currentComponent = self.currentComponent, let currentContainerSize = self.currentContainerSize, let currentSize = self.currentSize {
            if currentContainerSize == containerSize && currentComponent == component {
                self.isUpdating = false
                return currentSize
            }
        }
        self.currentComponent = component
        self.currentContainerSize = containerSize

        componentState._updated = { [weak self] transition, isLocal in
            guard let strongSelf = self else {
                return
            }
            if !isLocal, let parentState = strongSelf.parentState {
                parentState.updated(transition: transition)
            } else {
                let _ = strongSelf._update(transition: transition, component: component, maybeEnvironment: {
                    preconditionFailure(file: #fileID)
                } as () -> Environment<EnvironmentType>, updateEnvironment: false, forceUpdate: true, containerSize: containerSize)
            }
        }

        let updatedSize = component._update(view: componentView, availableSize: containerSize, environment: context.erasedEnvironment, transition: transition)

        if isEnvironmentUpdated {
            context.erasedEnvironment._isUpdated = false
        }
        if isStateUpdated {
            context.erasedState.isUpdated = false
        }
        
        self.isUpdating = false

        return updatedSize
    }
    
    public func findTaggedView(tag: Any) -> UIView? {
        guard let view = self.view else {
            return nil
        }
        return findTaggedComponentViewImpl(view: view, tag: tag)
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
