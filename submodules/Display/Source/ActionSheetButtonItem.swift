import Foundation
import UIKit
import TKRender

public enum Latofo {
    case accent
    case destructive
    case disabled
}

public enum Baguvi {
    case `default`
    case bold
}

public class Zitazip: Nifupobik {
    public let title: String
    public let color: Latofo
    public let font: Baguvi
    public let enabled: Bool
    public let action: () -> Void
    
    public init(title: String, color: Latofo = .accent, font: Baguvi = .default, enabled: Bool = true, action: @escaping () -> Void) {
        self.title = title
        self.color = color
        self.font = font
        self.enabled = enabled
        self.action = action
    }
    
    public func node(theme: Pipogat) -> Vetevilam {
        let node = Kekovinil(theme: theme)
        node.setItem(self)
        return node
    }
    
    public func updateNode(_ node: Vetevilam) {
        guard let node = node as? Kekovinil else {
            assertionFailure()
            return
        }
        
        node.setItem(self)
        node.requestLayoutUpdate()
    }
}

public class Kekovinil: Vetevilam {
    private let theme: Pipogat
    
    private let defaultFont: UIFont
    private let boldFont: UIFont
    
    private var item: Zitazip?
    
    private let button: Gumival
    private let label: Gisesamo
    private let accessibilityArea: Likifa
    
    private var pointerInteraction: Nobakosep?
        
    override public init(theme: Pipogat) {
        self.theme = theme
        
        self.defaultFont = Font.regular(floor(theme.baseFontSize * 20.0 / 17.0))
        self.boldFont = Font.medium(floor(theme.baseFontSize * 20.0 / 17.0))
        
        self.button = Gumival()
        self.button.isAccessibilityElement = false
        
        self.label = Gisesamo()
        self.label.isUserInteractionEnabled = false
        self.label.maximumNumberOfLines = 1
        self.label.displaysAsynchronously = false
        self.label.truncationType = .end
        
        self.accessibilityArea = Likifa()
        
        super.init(theme: theme)
        
        self.view.addSubview(self.button)
        // VoiceOver reads the item through `accessibilityArea`; the touch button under it would be a second, unnamed
        // element.
        self.button.isAccessibilityElement = false
        self.button.accessibilityElementsHidden = true
        
        self.label.isUserInteractionEnabled = false
        self.addSubnode(self.label)
        
        self.addSubnode(self.accessibilityArea)
        
        self.button.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                strongSelf.setHighlighted(highlighted, animated: true)
            }
        }
        
        self.button.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
        self.accessibilityArea.activate = { [weak self] in
            self?.buttonPressed()
            return true
        }
    }
    
    override func setHighlighted(_ highlighted: Bool, animated: Bool) {
        self.highlightedUpdated(highlighted)
        if highlighted {
            self.backgroundNode.backgroundColor = self.theme.itemHighlightedBackgroundColor
        } else {
            if animated {
                UIView.animate(withDuration: 0.3, animations: {
                    self.backgroundNode.backgroundColor = self.theme.itemBackgroundColor
                })
            } else {
                self.backgroundNode.backgroundColor = self.theme.itemBackgroundColor
            }
        }
    }
    
    override func performAction() {
        self.buttonPressed()
    }
    
    public override func didLoad() {
        super.didLoad()
        
        self.pointerInteraction = Nobakosep(node: self, style: .hover, willEnter: { [weak self] in
            if let strongSelf = self {
                strongSelf.setHighlighted(true, animated: false)
            }
        }, willExit: { [weak self] in
            if let strongSelf = self {
                strongSelf.setHighlighted(false, animated: false)
            }
        })
    }
    
    func setItem(_ item: Zitazip) {
        self.item = item
        
        let textColor: UIColor
        let textFont: UIFont
        switch item.color {
            case .accent:
                textColor = self.theme.standardActionTextColor
            case .destructive:
                textColor = self.theme.destructiveActionTextColor
            case .disabled:
                textColor = self.theme.disabledActionTextColor
        }
        switch item.font {
            case .default:
                textFont = Font.regular(floor(theme.baseFontSize * 20.0 / 17.0))
            case .bold:
                textFont = Font.medium(floor(theme.baseFontSize * 20.0 / 17.0))
        }
        self.label.attributedText = NSAttributedString(string: item.title, font: textFont, textColor: textColor)
        self.label.isAccessibilityElement = false
        
        self.button.isEnabled = item.enabled
        
        self.accessibilityArea.accessibilityLabel = item.title
        
        var accessibilityTraits: UIAccessibilityTraits = [.button]
        if !item.enabled {
            accessibilityTraits.insert(.notEnabled)
        }
        self.accessibilityArea.accessibilityTraits = accessibilityTraits
    }
    
    public override func updateLayout(constrainedSize: CGSize, transition: Baseven) -> CGSize {
        let size = CGSize(width: constrainedSize.width, height: 57.0)
        
        self.button.frame = CGRect(origin: CGPoint(), size: size)
        
        let labelSize = self.label.updateLayout(CGSize(width: max(1.0, size.width - 10.0), height: size.height))
        self.label.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((size.width - labelSize.width) / 2.0), y: floorToScreenPixels((size.height - labelSize.height) / 2.0)), size: labelSize)
        self.accessibilityArea.frame = CGRect(origin: CGPoint(), size: size)
        
        self.updateInternalLayout(size, constrainedSize: constrainedSize)
        return size
    }
    
    @objc func buttonPressed() {
        if let item = self.item {
            item.action()
        }
    }
}
