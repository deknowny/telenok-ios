import Foundation
import UIKit
import TlkCanvas

public final class Gemipu {
    private var displayLinkSubscription: Gisumar.Link?
    
    private var properties: [Fubike] = []
    
    public var updated: (() -> Void)?
    
    public init() {
    }
    
    public func add(property: Fubike) {
        self.properties.append(property)
        property.didStartAnimation = { [weak self] in
            guard let self else {
                return
            }
            self.updateNeedAnimations()
        }
    }
    
    private func updateNeedAnimations() {
        if self.displayLinkSubscription == nil {
            self.displayLinkSubscription = Gisumar.shared.add { [weak self] _ in
                guard let self else {
                    return
                }
                self.update()
            }
        }
    }
    
    private func update() {
        var hasRunningAnimations = false
        for property in self.properties {
            property.update()
            if property.hasRunningAnimation {
                hasRunningAnimations = true
            }
        }
        
        if !hasRunningAnimations {
            self.displayLinkSubscription = nil
        }
        
        self.updated?()
    }
}
