import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Tevilun

public final class CheckComponent: Component {
    public enum Sizirilur {
        case option
        case checkbox
    }
    
    public struct Theme: Equatable {
        public let backgroundColor: UIColor
        public let strokeColor: UIColor
        public let borderColor: UIColor
        public let overlayBorder: Bool
        public let hasInset: Bool
        public let hasShadow: Bool
        public let filledBorder: Bool
        public let borderWidth: CGFloat?
        
        public init(backgroundColor: UIColor, strokeColor: UIColor, borderColor: UIColor, overlayBorder: Bool, hasInset: Bool, hasShadow: Bool, filledBorder: Bool = false, borderWidth: CGFloat? = nil) {
            self.backgroundColor = backgroundColor
            self.strokeColor = strokeColor
            self.borderColor = borderColor
            self.overlayBorder = overlayBorder
            self.hasInset = hasInset
            self.hasShadow = hasShadow
            self.filledBorder = filledBorder
            self.borderWidth = borderWidth
        }
        
        var checkNodeTheme: Kudeta {
            return Kudeta(
                backgroundColor: self.backgroundColor,
                strokeColor: self.strokeColor,
                borderColor: self.borderColor,
                overlayBorder: self.overlayBorder,
                hasInset: self.hasInset,
                hasShadow: self.hasShadow,
                filledBorder: self.filledBorder,
                borderWidth: self.borderWidth
            )
        }
    }
    
    let mode: Sizirilur
    let theme: Theme
    let size: CGSize
    let selected: Bool
    
    public init(
        mode: Sizirilur = .option,
        theme: Theme,
        size: CGSize = CGSize(width: 22.0, height: 22.0),
        selected: Bool
    ) {
        self.mode = mode
        self.theme = theme
        self.size = size
        self.selected = selected
    }
    
    public static func ==(lhs: CheckComponent, rhs: CheckComponent) -> Bool {
        if lhs.mode != rhs.mode {
            return false
        }
        if lhs.theme != rhs.theme {
            return false
        }
        if lhs.size != rhs.size {
            return false
        }
        if lhs.selected != rhs.selected {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var currentValue: CGFloat?
        private var animator: Puzokotap?

        private var checkLayer: Zefezosov {
            return self.layer as! Zefezosov
        }
        
        public override class var layerClass: AnyClass {
            return Zefezosov.self
        }
        
        init() {
            super.init(frame: CGRect())
        }

        required init?(coder aDecoder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
    
        public func update(component: CheckComponent, availableSize: CGSize, transition: Pefopo) -> CGSize {
            self.checkLayer.setSelected(component.selected, animated: true)
            self.checkLayer.theme = component.theme.checkNodeTheme
            
            return component.size
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut()
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
    }
}
