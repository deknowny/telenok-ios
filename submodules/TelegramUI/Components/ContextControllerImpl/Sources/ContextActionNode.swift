import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkLook
import TlkReactive
import Fapemib
import Fegimopov

public final class Dazutan: TKDisplayNode, Mikopo {
    private var presentationData: Gasutu
    private(set) var action: Zokodupe
    private let getController: () -> Koroke?
    private let actionSelected: (Zugatuni) -> Void
    private let requestLayout: () -> Void
    private let requestUpdateAction: (AnyHashable, Zokodupe) -> Void
    
    private let backgroundNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private let textNode: Gisesamo
    private let statusNode: Gisesamo?
    private let iconNode: TKImageNode
    private let titleIconNode: TKImageNode
    private let badgeBackgroundNode: TKImageNode
    private let badgeTextNode: Gisesamo
    private let buttonNode: Zesobaz
    
    private var iconDisposable: Zinetu?
    
    private var pointerInteraction: Nobakosep?

    public var isActionEnabled: Bool {
        return true
    }
    
    public init(presentationData: Gasutu, action: Zokodupe, getController: @escaping () -> Koroke?, actionSelected: @escaping (Zugatuni) -> Void, requestLayout: @escaping () -> Void, requestUpdateAction: @escaping (AnyHashable, Zokodupe) -> Void) {
        self.presentationData = presentationData
        self.action = action
        self.getController = getController
        self.actionSelected = actionSelected
        self.requestLayout = requestLayout
        self.requestUpdateAction = requestUpdateAction
        
        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)
        let smallTextFont = Font.regular(floor(presentationData.listsFontSize.baseDisplaySize * 14.0 / 17.0))
        
        let boldTextFont = Font.semibold(presentationData.listsFontSize.baseDisplaySize)
        let smallBoldTextFont = Font.semibold(floor(presentationData.listsFontSize.baseDisplaySize * 14.0 / 17.0))
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isAccessibilityElement = false
        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isAccessibilityElement = false
        self.highlightedBackgroundNode.backgroundColor = presentationData.theme.contextMenu.itemHighlightedBackgroundColor
        self.highlightedBackgroundNode.alpha = 0.0
        
        self.textNode = Gisesamo()
        self.textNode.isAccessibilityElement = false
        self.textNode.isUserInteractionEnabled = false
        self.textNode.displaysAsynchronously = false
        let textColor: UIColor
        switch action.textColor {
        case .primary:
            textColor = presentationData.theme.contextMenu.primaryColor
        case .destructive:
            textColor = presentationData.theme.contextMenu.destructiveColor
        case .disabled:
            textColor = presentationData.theme.contextMenu.primaryColor.withMultipliedAlpha(0.4)
        }
        
        let titleFont: UIFont
        let titleBoldFont: UIFont
        switch action.textFont {
        case .regular:
            titleFont = textFont
            titleBoldFont = boldTextFont
        case .small:
            titleFont = smallTextFont
            titleBoldFont = smallBoldTextFont
        case let .custom(customFont, _, _):
            titleFont = customFont
            titleBoldFont = customFont
        }
        
        let subtitleFont = Font.regular(presentationData.listsFontSize.baseDisplaySize * 14.0 / 17.0)
        
        if action.parseMarkdown {
            let attributedText = parseMarkdownIntoAttributedString(action.text, attributes: Gugigu(body: Bogobu(font: titleFont, textColor: textColor), bold: Bogobu(font: titleBoldFont, textColor: textColor), link: Bogobu(font: titleFont, textColor: textColor), linkAttribute: { _ in
                return nil
            }))
            self.textNode.attributedText = attributedText
        } else {
            self.textNode.attributedText = NSAttributedString(string: action.text, font: titleFont, textColor: textColor)
        }
        
        switch action.textLayout {
        case .singleLine:
            self.textNode.maximumNumberOfLines = 1
            self.statusNode = nil
        case .twoLinesMax:
            self.textNode.maximumNumberOfLines = 2
            self.statusNode = nil
        case let .secondLineWithValue(value):
            self.textNode.maximumNumberOfLines = 1
            let statusNode = Gisesamo()
            statusNode.isAccessibilityElement = false
            statusNode.isUserInteractionEnabled = false
            statusNode.displaysAsynchronously = false
            statusNode.attributedText = NSAttributedString(string: value, font: subtitleFont, textColor: presentationData.theme.contextMenu.secondaryColor)
            statusNode.maximumNumberOfLines = 1
            self.statusNode = statusNode
        case let .secondLineWithAttributedValue(value):
            self.textNode.maximumNumberOfLines = 1
            let statusNode = Gisesamo()
            statusNode.isAccessibilityElement = false
            statusNode.isUserInteractionEnabled = false
            statusNode.displaysAsynchronously = false
            
            let mutableString = value.mutableCopy() as! NSMutableAttributedString
            mutableString.addAttribute(.foregroundColor, value: presentationData.theme.contextMenu.secondaryColor, range: NSRange(location: 0, length: mutableString.length))
            mutableString.addAttribute(.font, value: subtitleFont, range: NSRange(location: 0, length: mutableString.length))
            statusNode.attributedText = mutableString
            statusNode.maximumNumberOfLines = 1
            self.statusNode = statusNode
        case .multiline:
            self.textNode.maximumNumberOfLines = 0
            self.statusNode = nil
        }
        
        self.iconNode = TKImageNode()
        self.iconNode.isAccessibilityElement = false
        self.iconNode.displaysAsynchronously = false
        self.iconNode.displayWithoutProcessing = true
        self.iconNode.isUserInteractionEnabled = false
        if let iconSource = action.iconSource {
            self.iconNode.clipsToBounds = true
            self.iconNode.contentMode = iconSource.contentMode
            self.iconNode.cornerRadius = iconSource.cornerRadius
        } else {
            self.iconNode.image = action.icon(presentationData.theme)
        }
        
        self.titleIconNode = TKImageNode()
        self.titleIconNode.isAccessibilityElement = false
        self.titleIconNode.displaysAsynchronously = false
        self.titleIconNode.displayWithoutProcessing = true
        self.titleIconNode.isUserInteractionEnabled = false
        self.titleIconNode.image = action.textIcon(presentationData.theme)
        
        self.badgeBackgroundNode = TKImageNode()
        self.badgeBackgroundNode.isAccessibilityElement = false
        self.badgeBackgroundNode.displaysAsynchronously = false
        self.badgeBackgroundNode.displayWithoutProcessing = true
        self.badgeBackgroundNode.isUserInteractionEnabled = false
        
        self.badgeTextNode = Gisesamo()
        if let badge = action.badge {
            let badgeFillColor: UIColor
            let badgeForegroundColor: UIColor
            switch badge.color {
            case .accent:
                badgeForegroundColor = presentationData.theme.contextMenu.badgeForegroundColor
                badgeFillColor = presentationData.theme.contextMenu.badgeFillColor
            case .inactive:
                badgeForegroundColor = presentationData.theme.contextMenu.badgeInactiveForegroundColor
                badgeFillColor = presentationData.theme.contextMenu.badgeInactiveFillColor
            }
            self.badgeBackgroundNode.image = generateStretchableFilledCircleImage(diameter: 18.0, color: badgeFillColor)
            self.badgeTextNode.attributedText = NSAttributedString(string: badge.value, font: Font.regular(14.0), textColor: badgeForegroundColor)
        }
        self.badgeTextNode.isAccessibilityElement = false
        self.badgeTextNode.isUserInteractionEnabled = false
        self.badgeTextNode.displaysAsynchronously = false
        
        self.buttonNode = Zesobaz()
        self.buttonNode.isAccessibilityElement = true
        self.buttonNode.accessibilityLabel = action.text
        if action.accessibilityIsSelected {
            self.buttonNode.accessibilityTraits = [.button, .selected]
        }
        
        super.init()
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.highlightedBackgroundNode)
        self.addSubnode(self.textNode)
        self.statusNode.flatMap(self.addSubnode)
        self.addSubnode(self.iconNode)
        self.addSubnode(self.badgeBackgroundNode)
        self.addSubnode(self.badgeTextNode)
        self.addSubnode(self.buttonNode)
        if let _ = self.titleIconNode.image {
            self.addSubnode(self.titleIconNode)
        }
        
        self.buttonNode.highligthedChanged = { [weak self] highligted in
            guard let strongSelf = self else {
                return
            }
            if highligted {
                strongSelf.highlightedBackgroundNode.alpha = 1.0
            } else {
                strongSelf.highlightedBackgroundNode.alpha = 0.0
                strongSelf.highlightedBackgroundNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3)
            }
        }
        self.buttonNode.addTarget(self, action: #selector(self.buttonPressed), forControlEvents: .touchUpInside)
        self.buttonNode.isUserInteractionEnabled = self.action.action != nil
        
        if let iconSource = action.iconSource {
            self.iconDisposable = (iconSource.signal
            |> deliverOnMainQueue).start(next: { [weak self] image in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.iconNode.image = image
            }).strict()
        }
    }
    
    deinit {
        self.iconDisposable?.dispose()
    }
    
    public override func didLoad() {
        super.didLoad()
        
        self.pointerInteraction = Nobakosep(node: self.buttonNode, style: .hover, willEnter: { [weak self] in
            if let strongSelf = self {
                strongSelf.highlightedBackgroundNode.alpha = 0.75
            }
        }, willExit: { [weak self] in
            if let strongSelf = self {
                strongSelf.highlightedBackgroundNode.alpha = 0.0
            }
        })
    }
    
    public func updateLayout(constrainedWidth: CGFloat, previous: Zabobos, next: Zabobos) -> (CGSize, (CGSize, Baseven) -> Void) {
        let sideInset: CGFloat = 16.0
        let iconSideInset: CGFloat = 12.0
        let verticalInset: CGFloat = 12.0
        
        let iconSize: CGSize
        if let iconSource = self.action.iconSource {
            iconSize = iconSource.size
        } else {
            iconSize = self.iconNode.image.flatMap({ $0.size }) ?? CGSize()
        }
        
        let standardIconWidth: CGFloat = 32.0
        var rightTextInset: CGFloat = sideInset
        if !iconSize.width.isZero {
            rightTextInset = max(iconSize.width, standardIconWidth) + iconSideInset + sideInset
        }
        if let iconSize = self.titleIconNode.image?.size {
            rightTextInset += iconSize.width + 10.0
        }
        
        let badgeTextSize = self.badgeTextNode.updateLayout(CGSize(width: constrainedWidth, height: .greatestFiniteMagnitude))
        let badgeInset: CGFloat = 4.0
        
        let badgeSize: CGSize
        let badgeWidthSpace: CGFloat
        let badgeSpacing: CGFloat = 10.0
        if badgeTextSize.width.isZero {
            badgeSize = CGSize()
            badgeWidthSpace = 0.0
        } else {
            badgeSize = CGSize(width: max(18.0, badgeTextSize.width + badgeInset * 2.0), height: 18.0)
            badgeWidthSpace = badgeSize.width + badgeSpacing
        }
        
        let textSize = self.textNode.updateLayout(CGSize(width: constrainedWidth - sideInset - rightTextInset - badgeWidthSpace, height: .greatestFiniteMagnitude))
        let statusSize = self.statusNode?.updateLayout(CGSize(width: constrainedWidth - sideInset - rightTextInset - badgeWidthSpace, height: .greatestFiniteMagnitude)) ?? CGSize()
        
        if !statusSize.width.isZero, let statusNode = self.statusNode {
            let verticalSpacing: CGFloat = 2.0
            let combinedTextHeight = textSize.height + verticalSpacing + statusSize.height
            return (CGSize(width: max(textSize.width, statusSize.width) + sideInset + rightTextInset + badgeWidthSpace, height: verticalInset * 2.0 + combinedTextHeight), { size, transition in
                let verticalOrigin = floor((size.height - combinedTextHeight) / 2.0)
                let textFrame = CGRect(origin: CGPoint(x: sideInset, y: verticalOrigin), size: textSize)
                transition.updateFrameAdditive(node: self.textNode, frame: textFrame)
                transition.updateFrameAdditive(node: statusNode, frame: CGRect(origin: CGPoint(x: sideInset, y: verticalOrigin + verticalSpacing + textSize.height), size: statusSize))
                
                let badgeFrame = CGRect(origin: CGPoint(x: textFrame.maxX + badgeSpacing, y: floor((size.height - badgeSize.height) / 2.0)), size: badgeSize)
                transition.updateFrame(node: self.badgeBackgroundNode, frame: badgeFrame)
                transition.updateFrame(node: self.badgeTextNode, frame: CGRect(origin: CGPoint(x: badgeFrame.minX + floorToScreenPixels((badgeFrame.width - badgeTextSize.width) / 2.0), y: badgeFrame.minY + floor((badgeFrame.height - badgeTextSize.height) / 2.0)), size: badgeTextSize))
                
                if !iconSize.width.isZero {
                    transition.updateFrameAdditive(node: self.iconNode, frame: CGRect(origin: CGPoint(x: size.width - standardIconWidth - iconSideInset + floor((standardIconWidth - iconSize.width) / 2.0), y: floor((size.height - iconSize.height) / 2.0)), size: iconSize))
                }
                
                transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
                transition.updateFrame(node: self.highlightedBackgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
                transition.updateFrame(node: self.buttonNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
                
                if let iconSize = self.titleIconNode.image?.size {
                    transition.updateFrame(node: self.titleIconNode, frame: CGRect(origin: CGPoint(x: self.textNode.frame.maxX + 7.0, y: floorToScreenPixels(self.textNode.frame.midY - iconSize.height / 2.0)), size: iconSize))
                }
            })
        } else {
            return (CGSize(width: textSize.width + sideInset + rightTextInset + badgeWidthSpace, height: verticalInset * 2.0 + textSize.height), { size, transition in
                let verticalOrigin = floor((size.height - textSize.height) / 2.0)
                let textFrame = CGRect(origin: CGPoint(x: sideInset, y: verticalOrigin), size: textSize)
                transition.updateFrameAdditive(node: self.textNode, frame: textFrame)
                
                if !iconSize.width.isZero {
                    transition.updateFrameAdditive(node: self.iconNode, frame: CGRect(origin: CGPoint(x: size.width - standardIconWidth - iconSideInset + floor((standardIconWidth - iconSize.width) / 2.0), y: floor((size.height - iconSize.height) / 2.0)), size: iconSize))
                }
                
                let badgeFrame = CGRect(origin: CGPoint(x: textFrame.maxX + badgeSpacing, y: floor((size.height - badgeSize.height) / 2.0)), size: badgeSize)
                transition.updateFrame(node: self.badgeBackgroundNode, frame: badgeFrame)
                transition.updateFrame(node: self.badgeTextNode, frame: CGRect(origin: CGPoint(x: badgeFrame.minX + floorToScreenPixels((badgeFrame.width - badgeTextSize.width) / 2.0), y: badgeFrame.minY + floor((badgeFrame.height - badgeTextSize.height) / 2.0)), size: badgeTextSize))
                
                transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
                transition.updateFrame(node: self.highlightedBackgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
                transition.updateFrame(node: self.buttonNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: size.width, height: size.height)))
                
                if let iconSize = self.titleIconNode.image?.size {
                    transition.updateFrame(node: self.titleIconNode, frame: CGRect(origin: CGPoint(x: self.textNode.frame.maxX + 7.0, y: floorToScreenPixels(self.textNode.frame.midY - iconSize.height / 2.0)), size: iconSize))
                }
            })
        }
    }
    
    public func updateTheme(presentationData: Gasutu) {
        self.presentationData = presentationData

        self.backgroundNode.backgroundColor = presentationData.theme.contextMenu.itemBackgroundColor
        self.highlightedBackgroundNode.backgroundColor = presentationData.theme.contextMenu.itemHighlightedBackgroundColor
        
        let textColor: UIColor
        switch action.textColor {
        case .primary:
            textColor = presentationData.theme.contextMenu.primaryColor
        case .destructive:
            textColor = presentationData.theme.contextMenu.destructiveColor
        case .disabled:
            textColor = presentationData.theme.contextMenu.primaryColor.withMultipliedAlpha(0.4)
        }
        
        let textFont = Font.regular(presentationData.listsFontSize.baseDisplaySize)
        let smallTextFont = Font.regular(floor(presentationData.listsFontSize.baseDisplaySize * 14.0 / 17.0))
        let titleFont: UIFont
        switch self.action.textFont {
        case .regular:
            titleFont = textFont
        case .small:
            titleFont = smallTextFont
        case let .custom(customFont, _, _):
            titleFont = customFont
        }
        
        self.textNode.attributedText = NSAttributedString(string: self.action.text, font: titleFont, textColor: textColor)
        
        let subtitleFont = Font.regular(presentationData.listsFontSize.baseDisplaySize * 13.0 / 17.0)
        switch self.action.textLayout {
        case let .secondLineWithValue(value):
            self.statusNode?.attributedText = NSAttributedString(string: value, font: subtitleFont, textColor: presentationData.theme.contextMenu.secondaryColor)
        case let .secondLineWithAttributedValue(value):
            let mutableString = value.mutableCopy() as! NSMutableAttributedString
            mutableString.addAttribute(.foregroundColor, value: presentationData.theme.contextMenu.secondaryColor, range: NSRange(location: 0, length: mutableString.length))
            mutableString.addAttribute(.font, value: subtitleFont, range: NSRange(location: 0, length: mutableString.length))
            self.statusNode?.attributedText = mutableString
        default:
            break
        }
        
        if self.action.iconSource == nil {
            self.iconNode.image = self.action.icon(presentationData.theme)
        }
        
        self.badgeBackgroundNode.image = generateStretchableFilledCircleImage(diameter: 18.0, color: presentationData.theme.contextMenu.badgeFillColor)
        self.badgeTextNode.attributedText = NSAttributedString(string: self.badgeTextNode.attributedText?.string ?? "", font: Font.regular(14.0), textColor: presentationData.theme.contextMenu.badgeForegroundColor)
    }
    
    @objc private func buttonPressed() {
        self.performAction()
    }

    func updateAction(item: Zokodupe) {
        self.action = item

        let textColor: UIColor
        switch self.action.textColor {
        case .primary:
            textColor = self.presentationData.theme.contextMenu.primaryColor
        case .destructive:
            textColor = self.presentationData.theme.contextMenu.destructiveColor
        case .disabled:
            textColor = self.presentationData.theme.contextMenu.primaryColor.withMultipliedAlpha(0.4)
        }

        let textFont = Font.regular(self.presentationData.listsFontSize.baseDisplaySize)
        let smallTextFont = Font.regular(floor(presentationData.listsFontSize.baseDisplaySize * 14.0 / 17.0))
        let titleFont: UIFont
        switch self.action.textFont {
        case .regular:
            titleFont = textFont
        case .small:
            titleFont = smallTextFont
        case let .custom(customFont, _, _):
            titleFont = customFont
        }

        self.textNode.attributedText = NSAttributedString(string: self.action.text, font: titleFont, textColor: textColor)

        if self.action.iconSource == nil {
            self.iconNode.image = self.action.icon(self.presentationData.theme)
        }

        self.requestLayout()
    }
    
    private var performedAction = false
    public func performAction() {
        guard let controller = self.getController(), !self.performedAction else {
            return
        }
        self.action.action?(Zokodupe.Action(
            controller: controller,
            dismissWithResult: { [weak self] result in
                self?.performedAction = true
                self?.actionSelected(result)
            },
            updateAction: { [weak self] id, updatedAction in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.requestUpdateAction(id, updatedAction)
            }
        ))
    }
    
    public func setIsHighlighted(_ value: Bool) {
        if value && self.buttonNode.isUserInteractionEnabled {
            self.highlightedBackgroundNode.alpha = 1.0
        } else {
            self.highlightedBackgroundNode.alpha = 0.0
        }
    }
    
    public func actionNode(at point: CGPoint) -> Mikopo {
        return self
    }
}
