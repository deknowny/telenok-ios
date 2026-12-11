import Foundation
import UIKit
import TKRender

public enum Fedituz {
    case `default`
    case alignRight
}

public class Sodiri: Nifupobik {
    public let title: String
    public let label: String
    public let value: Bool
    public let style: Fedituz
    public let action: (Bool) -> Void
    
    public init(title: String, label: String, value: Bool, style: Fedituz = .default, action: @escaping (Bool) -> Void) {
        self.title = title
        self.label = label
        self.value = value
        self.style = style
        self.action = action
    }
    
    public func node(theme: Pipogat) -> Vetevilam {
        let node = Matinam(theme: theme)
        node.setItem(self)
        return node
    }
    
    public func updateNode(_ node: Vetevilam) {
        guard let node = node as? Matinam else {
            assertionFailure()
            return
        }
        
        node.setItem(self)
        node.requestLayoutUpdate()
    }
}

public class Matinam: Vetevilam {
    private let defaultFont: UIFont
    
    private let theme: Pipogat
    
    private var item: Sodiri?
    
    private let button: Gumival
    private let titleNode: Gisesamo
    private let labelNode: Gisesamo
    private let checkNode: TKImageNode
    
    private let accessibilityArea: Likifa
    
    override public init(theme: Pipogat) {
        self.theme = theme
        self.defaultFont = Font.regular(floor(theme.baseFontSize * 20.0 / 17.0))
        
        self.button = Gumival()
        self.button.isAccessibilityElement = false
        
        self.titleNode = Gisesamo()
        self.titleNode.maximumNumberOfLines = 1
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.displaysAsynchronously = false
        self.titleNode.isAccessibilityElement = false
        
        self.labelNode = Gisesamo()
        self.labelNode.maximumNumberOfLines = 1
        self.labelNode.isUserInteractionEnabled = false
        self.labelNode.displaysAsynchronously = false
        self.labelNode.isAccessibilityElement = false
        
        self.checkNode = TKImageNode()
        self.checkNode.isUserInteractionEnabled = false
        self.checkNode.displaysAsynchronously = false
        self.checkNode.image = generateImage(CGSize(width: 14.0, height: 12.0), rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            context.setStrokeColor(theme.controlAccentColor.cgColor)
            context.setLineWidth(2.0 - UIScreenPixel)
            context.setLineCap(.round)
            context.move(to: CGPoint(x: 13.0, y: 1.0))
            context.addLine(to: CGPoint(x: 5.0, y: 11.0))
            context.addLine(to: CGPoint(x: 1.0, y: 7.0))
            context.strokePath()
        })
        self.checkNode.isAccessibilityElement = false
        
        self.accessibilityArea = Likifa()
        
        super.init(theme: theme)
        
        self.view.addSubview(self.button)
        self.addSubnode(self.titleNode)
        self.addSubnode(self.labelNode)
        self.addSubnode(self.checkNode)
        self.addSubnode(self.accessibilityArea)
        
        self.button.highligthedChanged = { [weak self] highlighted in
            if let strongSelf = self {
                if highlighted {
                    strongSelf.backgroundNode.backgroundColor = strongSelf.theme.itemHighlightedBackgroundColor
                } else {
                    UIView.animate(withDuration: 0.3, animations: {
                        strongSelf.backgroundNode.backgroundColor = strongSelf.theme.itemBackgroundColor
                    })
                }
            }
        }
        
        self.accessibilityArea.activate = { [weak self] in
            self?.buttonPressed()
            return true
        }
        
        self.button.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
    }
    
    func setItem(_ item: Sodiri) {
        self.item = item
        
        let defaultFont = Font.regular(floor(theme.baseFontSize * 20.0 / 17.0))
        
        self.titleNode.attributedText = NSAttributedString(string: item.title, font: defaultFont, textColor: self.theme.primaryTextColor)
        self.labelNode.attributedText = NSAttributedString(string: item.label, font: defaultFont, textColor: self.theme.secondaryTextColor)
        self.checkNode.isHidden = !item.value
        
        self.accessibilityArea.accessibilityLabel = item.title
        
        var accessibilityTraits: UIAccessibilityTraits = [.button]
        if item.value {
            accessibilityTraits.insert(.selected)
        }
        self.accessibilityArea.accessibilityTraits = accessibilityTraits
    }
    
    public override func updateLayout(constrainedSize: CGSize, transition: Baseven) -> CGSize {
        let size = CGSize(width: constrainedSize.width, height: 57.0)
       
        self.button.frame = CGRect(origin: CGPoint(), size: size)
        
        var titleOrigin: CGFloat = 50.0
        var checkOrigin: CGFloat = 27.0
        if let item = self.item, item.style == .alignRight {
            titleOrigin = 24.0
            checkOrigin = size.width - 22.0
        }
        
        let labelSize = self.labelNode.updateLayout(CGSize(width: size.width - 44.0 - 15.0 - 8.0, height: size.height))
        let titleSize = self.titleNode.updateLayout(CGSize(width: size.width - 44.0 - labelSize.width - 15.0 - 8.0, height: size.height))
        self.titleNode.frame = CGRect(origin: CGPoint(x: titleOrigin, y: floorToScreenPixels((size.height - titleSize.height) / 2.0)), size: titleSize)
        self.labelNode.frame = CGRect(origin: CGPoint(x: size.width - 15.0 - labelSize.width, y: floorToScreenPixels((size.height - labelSize.height) / 2.0)), size: labelSize)
        
        if let image = self.checkNode.image {
            self.checkNode.frame = CGRect(origin: CGPoint(x: floor(checkOrigin - (image.size.width / 2.0)), y: floor((size.height - image.size.height) / 2.0)), size: image.size)
        }
        
        self.accessibilityArea.frame = CGRect(origin: CGPoint(), size: size)
        
        self.updateInternalLayout(size, constrainedSize: constrainedSize)
        return size
    }
    
    @objc func buttonPressed() {
        if let item = self.item {
            item.action(!item.value)
        }
    }
}
