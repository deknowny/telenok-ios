import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Gatobosi
import Sasevo
import Fegimopov
import PresentationDataUtils

private enum Pudagas: Hashable {
    case color(Int64)
    case theme(Int64)
    case picker
}

private enum Vusaba: Comparable, Identifiable {
    case color(Int, Totetudes, Pasugobu, Nutemilo?, Bool)
    case theme(Int, Totetudes, Pasugobu, Pasugobu, Bool)
    case picker
    
    var stableId: Pudagas {
        switch self {
            case let .color(_, _, themeReference, accentColor, _):
                return .color(themeReference.index &+ Int64(accentColor?.index ?? 0))
            case let .theme(_, _, _, theme, _):
                return .theme(theme.index)
            case .picker:
                return .picker
        }
    }
    
    static func ==(lhs: Vusaba, rhs: Vusaba) -> Bool {
        switch lhs {
            case let .color(lhsIndex, lhsCurrentTheme, lhsThemeReference, lhsAccentColor, lhsSelected):
                if case let .color(rhsIndex, rhsCurrentTheme, rhsThemeReference, rhsAccentColor, rhsSelected) = rhs, lhsIndex == rhsIndex, lhsCurrentTheme === rhsCurrentTheme, lhsThemeReference.index == rhsThemeReference.index, lhsAccentColor == rhsAccentColor, lhsSelected == rhsSelected {
                    return true
                } else {
                    return false
                }
            case let .theme(lhsIndex, lhsCurrentTheme, lhsBaseThemeReference, lhsTheme, lhsSelected):
                if case let .theme(rhsIndex, rhsCurrentTheme, rhsBaseThemeReference, rhsTheme, rhsSelected) = rhs, lhsIndex == rhsIndex, lhsCurrentTheme === rhsCurrentTheme, lhsBaseThemeReference.index == rhsBaseThemeReference.index, lhsTheme == rhsTheme, lhsSelected == rhsSelected {
                    return true
                } else {
                    return false
                }
            case .picker:
                if case .picker = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Vusaba, rhs: Vusaba) -> Bool {
        switch lhs {
            case .picker:
                return true
            case let .color(lhsIndex, _, _, _, _), let .theme(lhsIndex, _, _, _, _):
                switch rhs {
                    case let .color(rhsIndex, _, _, _, _):
                        return lhsIndex < rhsIndex
                    case let .theme(rhsIndex, _, _, _, _):
                        return lhsIndex < rhsIndex
                    case .picker:
                        return false
            }
        }
    }
    
    func item(strings: PresentationStrings, action: @escaping (Rivosomo?, Bool) -> Void, contextAction: ((Rivosomo?, Bool, TKDisplayNode, Sazopa?) -> Void)?, openColorPicker: @escaping (Bool) -> Void) -> Bonepigeg {
        switch self {
            case let .color(index, currentTheme, themeReference, accentColor, selected):
                // VoiceOver: swatches have no names, so they are numbered, as the other colour pickers' are.
                return Popeni(themeReference: themeReference, theme: currentTheme, color: accentColor.flatMap { .accentColor($0) }, selected: selected, accessibilityLabel: strings.VoiceOver_Common_ColorNumber("\(index + 1)").string, moreActionTitle: strings.Common_More, action: action, contextAction: contextAction)
            case let .theme(index, currentTheme, baseThemeReference, theme, selected):
                return Popeni(themeReference: baseThemeReference, theme: currentTheme, color: .theme(theme), selected: selected, accessibilityLabel: strings.VoiceOver_Common_ColorNumber("\(index + 1)").string, moreActionTitle: strings.Common_More, action: action, contextAction: contextAction)
            case .picker:
                return Vogefirob(accessibilityLabel: strings.Theme_Context_ChangeColors, action: openColorPicker)
        }
    }
}

enum Rivosomo: Equatable {
    case accentColor(Nutemilo)
    case theme(Pasugobu)
    
    var accentColor: UIColor? {
        switch self {
            case let .accentColor(color):
                return color.color
            case let .theme(reference):
            if case let .cloud(theme) = reference, let settings = theme.theme.settings?.first {
                    return UIColor(argb: settings.accentColor)
                } else {
                    return nil
                }
        }
    }
    
    var baseColor: UIColor? {
        switch self {
            case let .accentColor(color):
                return color.baseColor.color
            case .theme:
                return .clear
        }
    }
    
    var plainBubbleColors: [UInt32] {
        switch self {
            case let .accentColor(color):
                return color.plainBubbleColors
            case let .theme(reference):
                if case let .cloud(theme) = reference, let settings = theme.theme.settings?.first, !settings.messageColors.isEmpty {
                    return settings.messageColors
                } else {
                    return []
                }
        }
    }
    
    var customBubbleColors: [UInt32] {
        switch self {
            case let .accentColor(color):
                return color.customBubbleColors
            case let .theme(reference):
                if case let .cloud(theme) = reference, let settings = theme.theme.settings?.first, !settings.messageColors.isEmpty {
                    return settings.messageColors
                } else {
                    return []
                }
        }
    }
    
    var wallpaper: Berubiga? {
        switch self {
            case let .accentColor(color):
                return color.wallpaper
            case .theme:
                return nil
        }
    }
    
    var index: Int64 {
        switch self {
            case let .accentColor(color):
                return Int64(color.index)
            case let .theme(reference):
                return reference.index
                
        }
    }
}

private class Popeni: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let themeReference: Pasugobu
    let theme: Totetudes
    let color: Rivosomo?
    let selected: Bool
    let accessibilityLabel: String
    let moreActionTitle: String
    let action: (Rivosomo?, Bool) -> Void
    let contextAction: ((Rivosomo?, Bool, TKDisplayNode, Sazopa?) -> Void)?
    
    public init(themeReference: Pasugobu, theme: Totetudes, color: Rivosomo?, selected: Bool, accessibilityLabel: String, moreActionTitle: String, action: @escaping (Rivosomo?, Bool) -> Void, contextAction: ((Rivosomo?, Bool, TKDisplayNode, Sazopa?) -> Void)?) {
        self.themeReference = themeReference
        self.theme = theme
        self.color = color
        self.selected = selected
        self.accessibilityLabel = accessibilityLabel
        self.moreActionTitle = moreActionTitle
        self.action = action
        self.contextAction = contextAction
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Tubutiku()
            let (nodeLayout, apply) = node.asyncLayout()(self, params)
            node.insets = nodeLayout.insets
            node.contentSize = nodeLayout.contentSize
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in
                        apply(false)
                    })
                })
            }
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            assert(node() is Tubutiku)
            if let nodeValue = node() as? Tubutiku {
                let layout = nodeValue.asyncLayout()
                async {
                    let (nodeLayout, apply) = layout(self, params)
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { _ in
                            let animated: Bool
                            if case .Crossfade = animation {
                                animated = true
                            } else {
                                animated = false
                            }
                            apply(animated)
                        })
                    }
                }
            }
        }
    }
    
    public var selectable = true
    public func selected(listView: ListView) {
        self.action(self.color, self.selected)
    }
}

private func generateRingImage(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 40.0, height: 40.0), rotatedContext: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        context.setStrokeColor(color.cgColor)
        context.setLineWidth(2.0)
        context.strokeEllipse(in: bounds.insetBy(dx: 1.0, dy: 1.0))
    })
}

private func generateFillImage(color: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 40.0, height: 40.0), rotatedContext: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        context.setFillColor(color.cgColor)
        context.fillEllipse(in: bounds.insetBy(dx: 4.0, dy: 4.0))
    })
}

private func generateCenterImage(topColor: UIColor, bottomColor: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 40.0, height: 40.0), rotatedContext: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        context.addEllipse(in: bounds.insetBy(dx: 10.0, dy: 10.0))
        context.clip()
        
        let gradientColors = [topColor.cgColor, bottomColor.cgColor] as CFArray
        var locations: [CGFloat] = [0.0, 1.0]
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: colorSpace, colors: gradientColors, locations: &locations)!
        context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 10.0), end: CGPoint(x: 0.0, y: size.height - 10.0), options: CGGradientDrawingOptions())
    })
}

private func generateDotsImage() -> UIImage? {
    return generateImage(CGSize(width: 40.0, height: 40.0), rotatedContext: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        context.setFillColor(UIColor.white.cgColor)
        let dotSize = CGSize(width: 4.0, height: 4.0)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 11.0, y: 18.0), size: dotSize))
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 18.0, y: 18.0), size: dotSize))
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 25.0, y: 18.0), size: dotSize))
    })
}

private final class Tubutiku : ListViewItemNode {
    private let containerNode: Gitature
    private let fillNode: TKImageNode
    private let ringNode: TKImageNode
    private let centerNode: TKImageNode
    private let dotsNode: TKImageNode
    
    var item: Popeni?

    init() {
        self.containerNode = Gitature()

        self.fillNode = TKImageNode()
        self.fillNode.displaysAsynchronously = false
        self.fillNode.displayWithoutProcessing = true
        
        self.ringNode = TKImageNode()
        self.ringNode.displaysAsynchronously = false
        self.ringNode.displayWithoutProcessing = true
        
        self.centerNode = TKImageNode()
        self.centerNode.displaysAsynchronously = false
        self.centerNode.displayWithoutProcessing = true
        
        self.dotsNode = TKImageNode()
        self.dotsNode.displaysAsynchronously = false
        self.dotsNode.displayWithoutProcessing = true
        self.dotsNode.image = generateDotsImage()

        super.init(layerBacked: false, rotated: false, seeThrough: false)

        self.addSubnode(self.containerNode)
        self.containerNode.addSubnode(self.fillNode)
        self.containerNode.addSubnode(self.ringNode)
        self.containerNode.addSubnode(self.dotsNode)
        self.containerNode.addSubnode(self.centerNode)

        self.containerNode.activated = { [weak self] gesture, _ in
            guard let strongSelf = self, let item = strongSelf.item else {
                gesture.cancel()
                return
            }
            item.contextAction?(item.color, item.selected, strongSelf.containerNode, gesture)
        }
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.layer.sublayerTransform = CATransform3DMakeRotation(CGFloat.pi / 2.0, 0.0, 0.0, 1.0)
    }
    
    /// VoiceOver: activating a swatch selects it (or, when it is the current one, opens its editor), as a tap does.
    override func accessibilityActivate() -> Bool {
        guard let item = self.item else {
            return false
        }
        item.action(item.color, item.selected)
        return true
    }
    
    func setSelected(_ selected: Bool, animated: Bool = false) {
        let transition: Baseven = animated ? .animated(duration: 0.3, curve: .easeInOut) : .immediate
        if selected {
            transition.updateTransformScale(node: self.fillNode, scale: 1.0)
            transition.updateTransformScale(node: self.centerNode, scale: 0.16)
            transition.updateAlpha(node: self.centerNode, alpha: 0.0)
            transition.updateTransformScale(node: self.dotsNode, scale: 1.0)
            transition.updateAlpha(node: self.dotsNode, alpha: 1.0)
        } else {
            transition.updateTransformScale(node: self.fillNode, scale: 1.2)
            transition.updateTransformScale(node: self.centerNode, scale: 1.0)
            transition.updateAlpha(node: self.centerNode, alpha: 1.0)
            transition.updateTransformScale(node: self.dotsNode, scale: 0.85)
            transition.updateAlpha(node: self.dotsNode, alpha: 0.0)
        }
    }
    
    func asyncLayout() -> (Popeni, Zivokos) -> (Puzaduba, (Bool) -> Void) {
        let currentItem = self.item

        return { [weak self] item, params in
            var updatedAccentColor = false
            var updatedSelected = false
            
            if currentItem == nil || currentItem?.color != item.color || currentItem?.themeReference != item.themeReference {
                updatedAccentColor = true
            }
            if currentItem?.selected != item.selected {
                updatedSelected = true
            }
            
            let itemLayout = Puzaduba(contentSize: CGSize(width: 60.0, height: 58.0), insets: UIEdgeInsets())
            return (itemLayout, { animated in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    strongSelf.isAccessibilityElement = true
                    strongSelf.accessibilityLabel = item.accessibilityLabel
                    strongSelf.accessibilityTraits = item.selected ? [.button, .selected] : .button
                    // The swatch's long-press menu as a "More" action (the menu is opened without a gesture).
                    if item.contextAction == nil {
                        strongSelf.view.accessibilityCustomActions = nil
                    } else if currentItem?.contextAction == nil || strongSelf.view.accessibilityCustomActions == nil {
                        strongSelf.view.accessibilityCustomActions = [UIAccessibilityCustomAction(name: item.moreActionTitle, actionHandler: { [weak strongSelf] _ in
                            guard let strongSelf, let item = strongSelf.item, let contextAction = item.contextAction else {
                                return false
                            }
                            contextAction(item.color, item.selected, strongSelf.containerNode, nil)
                            return true
                        })]
                    }
                    
                    if updatedAccentColor {
                        var fillColor = item.color?.accentColor
                        var strokeColor = item.color?.baseColor
                        if strokeColor == .clear {
                            strokeColor = fillColor
                        }
                                                
                        if let color = strokeColor, color.distance(to: item.theme.list.itemBlocksBackgroundColor) < 200 {
                            if color.distance(to: UIColor.white) < 200 {
                                strokeColor = UIColor(rgb: 0x999999)
                            } else {
                                strokeColor = item.theme.list.controlSecondaryColor
                            }
                        }
            
                        var topColor: UIColor?
                        var bottomColor: UIColor?
                        
                        if let colors = item.color?.plainBubbleColors, !colors.isEmpty {
                            topColor = UIColor(rgb: colors[0])
                            bottomColor = UIColor(rgb: colors.last ?? colors[0])
                        } else if case .builtin(.dayClassic) = item.themeReference {
                            if let accentColor = item.color?.accentColor {
                                let hsb = accentColor.hsb
                                let bubbleColor = UIColor(hue: hsb.0, saturation: (hsb.1 > 0.0 && hsb.2 > 0.0) ? 0.14 : 0.0, brightness: 0.79 + hsb.2 * 0.21, alpha: 1.0)
                                topColor = bubbleColor
                                bottomColor = bubbleColor
                            } else {
                                fillColor = UIColor(rgb: 0x0088ff)
                                strokeColor = fillColor
                                topColor = UIColor(rgb: 0xe1ffc7)
                                bottomColor = topColor
                            }
                        } else if case .builtin(.nightAccent) = item.themeReference {
                            if let accentColor = item.color?.accentColor {
                                bottomColor = accentColor.withMultiplied(hue: 1.019, saturation: 0.731, brightness: 0.59)
                                topColor = bottomColor!.withMultiplied(hue: 0.966, saturation: 0.61, brightness: 0.98)
                            } else {
                                fillColor = UIColor(rgb: 0x2ea6ff)
                                strokeColor = fillColor
                                topColor = UIColor(rgb: 0x466f95)
                                bottomColor = topColor
                            }
                        }
                        
                        strongSelf.fillNode.image = generateFillImage(color: fillColor ?? .clear)
                        strongSelf.ringNode.image = generateRingImage(color: strokeColor ?? .clear)
                        strongSelf.centerNode.image = generateCenterImage(topColor: topColor ?? .clear, bottomColor: bottomColor ?? .clear)
                    }
                    
                    let center = CGPoint(x: 30.0, y: 29.0)
                    let bounds = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: 40.0, height: 40.0))
                    strongSelf.containerNode.frame = CGRect(origin: CGPoint(), size: itemLayout.contentSize)
                    
                    strongSelf.fillNode.position = center
                    strongSelf.ringNode.position = center
                    strongSelf.centerNode.position = center
                    strongSelf.dotsNode.position = center
                    
                    strongSelf.fillNode.bounds = bounds
                    strongSelf.ringNode.bounds = bounds
                    strongSelf.centerNode.bounds = bounds
                    strongSelf.dotsNode.bounds = bounds
                    
                    if updatedSelected {
                        strongSelf.setSelected(item.selected, animated: !updatedAccentColor && currentItem != nil)
                    }
                }
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        super.animateInsertion(currentTimestamp, duration: duration, options: options)
        
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        super.animateRemoved(currentTimestamp, duration: duration)
        
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
    }
    
    override func animateAdded(_ currentTimestamp: Double, duration: Double) {
        super.animateAdded(currentTimestamp, duration: duration)
        
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
}

private class Vogefirob: Bonepigeg {
    var neighborDescriptor: Telala {
        return Telala.noNeighborInfluence
    }

    let accessibilityLabel: String
    let action: (Bool) -> Void
    
    public init(accessibilityLabel: String, action: @escaping (Bool) -> Void) {
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Pevemara()
            let (nodeLayout, apply) = node.asyncLayout()(self, params)
            node.insets = nodeLayout.insets
            node.contentSize = nodeLayout.contentSize
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in
                        apply(false)
                    })
                })
            }
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            assert(node() is Pevemara)
            if let nodeValue = node() as? Pevemara {
                let layout = nodeValue.asyncLayout()
                async {
                    let (nodeLayout, apply) = layout(self, params)
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { _ in
                            apply(animation.isAnimated)
                        })
                    }
                }
            }
        }
    }
    
    public var selectable = true
    public func selected(listView: ListView) {
        self.action(true)
    }
}


private func generateCustomSwatchImage() -> UIImage? {
    return generateImage(CGSize(width: 42.0, height: 42.0), rotatedContext: { size, context in
        let bounds = CGRect(origin: CGPoint(), size: size)
        context.clear(bounds)
        
        let dotSize = CGSize(width: 10.0, height: 10.0)
        
        context.setFillColor(UIColor(rgb: 0xd33213).cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 14.0, y: 16.0), size: dotSize))
        
        context.setFillColor(UIColor(rgb: 0xf08200).cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 14.0, y: 0.0), size: dotSize))
        
        context.setFillColor(UIColor(rgb: 0xedb400).cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 28.0, y: 8.0), size: dotSize))
        
        context.setFillColor(UIColor(rgb: 0x70bb23).cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 28.0, y: 24.0), size: dotSize))
        
        context.setFillColor(UIColor(rgb: 0x5396fa).cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 14.0, y: 32.0), size: dotSize))
        
        context.setFillColor(UIColor(rgb: 0x9472ee).cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 0.0, y: 24.0), size: dotSize))
        
        context.setFillColor(UIColor(rgb: 0xeb6ca4).cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(x: 0.0, y: 8.0), size: dotSize))
    })
}

private final class Pevemara : ListViewItemNode {
    private let imageNode: TKImageNode
    
    var item: Vogefirob?

    init() {
        self.imageNode = TKImageNode()
        self.imageNode.displaysAsynchronously = false
        self.imageNode.displayWithoutProcessing = true
        self.imageNode.image = generateCustomSwatchImage()

        super.init(layerBacked: false, rotated: false, seeThrough: false)

        self.addSubnode(self.imageNode)
    }
    
    /// VoiceOver: opens the colour editor, as a tap does.
    override func accessibilityActivate() -> Bool {
        guard let item = self.item else {
            return false
        }
        item.action(true)
        return true
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.layer.sublayerTransform = CATransform3DMakeRotation(CGFloat.pi / 2.0, 0.0, 0.0, 1.0)
    }
    
    func asyncLayout() -> (Vogefirob, Zivokos) -> (Puzaduba, (Bool) -> Void) {
        return { [weak self] item, params in
            let itemLayout = Puzaduba(contentSize: CGSize(width: 60.0, height: 60.0), insets: UIEdgeInsets())
            return (itemLayout, { animated in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    strongSelf.isAccessibilityElement = true
                    strongSelf.accessibilityLabel = item.accessibilityLabel
                    strongSelf.accessibilityTraits = .button
                    
                    strongSelf.imageNode.frame = CGRect(origin: CGPoint(x: 11.0, y: 9.0), size: CGSize(width: 42.0, height: 42.0))
                }
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        super.animateInsertion(currentTimestamp, duration: duration, options: options)
        
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        super.animateRemoved(currentTimestamp, duration: duration)
        
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
    }
    
    override func animateAdded(_ currentTimestamp: Double, duration: Double) {
        super.animateAdded(currentTimestamp, duration: duration)
        
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
}

enum Dodugo {
    case `default`
    case color(Papenidol)
    case preset(Nutemilo)
    case custom(Nutemilo)
    case theme(Pasugobu)
    
    var index: Int64? {
        switch self {
            case .default:
                return nil
            case let .color(color):
                return Int64(10 + color.rawValue)
            case let .preset(color), let .custom(color):
                return Int64(color.index)
            case let .theme(theme):
                return theme.index
        }
    }
}

class Mepopadud: Bonepigeg, Mabagu {
    var sectionId: ItemListSectionId
    
    let theme: Totetudes
    let strings: PresentationStrings
    let generalThemeReference: Pasugobu
    let themeReference: Pasugobu
    let colors: [Dodugo]
    let currentColor: Rivosomo?
    let updated: (Rivosomo?) -> Void
    let contextAction: ((Bool, Pasugobu, Rivosomo?, TKDisplayNode, Sazopa?) -> Void)?
    let openColorPicker: (Bool) -> Void
    let tag: Fikevos?
    
    init(theme: Totetudes, strings: PresentationStrings, sectionId: ItemListSectionId, generalThemeReference: Pasugobu, themeReference: Pasugobu, colors: [Dodugo], currentColor: Rivosomo?, updated: @escaping (Rivosomo?) -> Void, contextAction: ((Bool, Pasugobu, Rivosomo?, TKDisplayNode, Sazopa?) -> Void)?, openColorPicker: @escaping (Bool) -> Void, tag: Fikevos? = nil) {
        self.theme = theme
        self.strings = strings
        self.generalThemeReference = generalThemeReference
        self.themeReference = themeReference
        self.colors = colors
        self.currentColor = currentColor
        self.updated = updated
        self.contextAction = contextAction
        self.openColorPicker = openColorPicker
        self.tag = tag
        self.sectionId = sectionId
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        // The node holds a ListView, whose view is created in its init and so has to be created on the main thread; only
        // the layout runs in `async`. (A row loaded while scrolling, rather than in the first layout, is configured on a
        // background queue: that crashed on iPhone Duo's shorter folded screen, where this row starts below the fold.)
        Tafomefe.mainQueue().async {
            let node = Gobilugin()
            let makeLayout = node.asyncLayout()
            async {
                let (layout, apply) = makeLayout(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
                
                node.contentSize = layout.contentSize
                node.insets = layout.insets
                
                Tafomefe.mainQueue().async {
                    completion(node, {
                        return (nil, { _ in apply() })
                    })
                }
            }
        }
    }
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Gobilugin {
                let makeLayout = nodeValue.asyncLayout()
                
                async {
                    let (layout, apply) = makeLayout(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply()
                        })
                    }
                }
            }
        }
    }
}

private struct Nidomik {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let updatePosition: Bool
}

private func preparedTransition(strings: PresentationStrings, action: @escaping (Rivosomo?, Bool) -> Void, contextAction: ((Rivosomo?, Bool, TKDisplayNode, Sazopa?) -> Void)?, openColorPicker: @escaping (Bool) -> Void, from fromEntries: [Vusaba], to toEntries: [Vusaba], updatePosition: Bool) -> Nidomik {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(strings: strings, action: action, contextAction: contextAction, openColorPicker: openColorPicker), directionHint: .Down) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(strings: strings, action: action, contextAction: contextAction, openColorPicker: openColorPicker), directionHint: nil) }
    
    return Nidomik(deletions: deletions, insertions: insertions, updates: updates, updatePosition: updatePosition)
}

private func ensureColorVisible(listNode: ListView, accentColor: Rivosomo?, animated: Bool) -> Bool {
    var resultNode: Tubutiku?
    listNode.forEachItemNode { node in
        if resultNode == nil, let node = node as? Tubutiku {
            if node.item?.color?.index == accentColor?.index {
                resultNode = node
            }
        }
    }
    if let resultNode = resultNode {
        listNode.ensureItemNodeVisible(resultNode, animated: animated, overflow: 24.0)
        return true
    } else {
        return false
    }
}

class Gobilugin: ListViewItemNode, Puvova {
    private let containerNode: TKDisplayNode
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let maskNode: TKImageNode
    private var snapshotView: UIView?
    
    private let listNode: ListView
    private var entries: [Vusaba]?
    private var enqueuedTransitions: [Nidomik] = []
    private var initialized = false
    
    private var item: Mepopadud?
    private var layoutParams: Zivokos?
    
    private var tapping = false
    
    var tag: Fikevos? {
        return self.item?.tag
    }
        
    init() {
        self.containerNode = TKDisplayNode()
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.maskNode = TKImageNode()
        
        self.listNode = ListViewImpl()
        self.listNode.transform = CATransform3DMakeRotation(-CGFloat.pi / 2.0, 0.0, 0.0, 1.0)
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.containerNode)
        self.addSubnode(self.listNode)
    }
    
    override func didLoad() {
        super.didLoad()
        self.listNode.view.disablesInteractiveTransitionGestureRecognizer = true
    }
    
    private func enqueueTransition(_ transition: Nidomik) {
        self.enqueuedTransitions.append(transition)
        
        if let _ = self.item {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        guard let item = self.item, let transition = self.enqueuedTransitions.first else {
            return
        }
        self.enqueuedTransitions.remove(at: 0)
        
        let options = Vopasosol()
        var scrollToItem: Gevubuf?
        if !self.initialized || transition.updatePosition || !self.tapping {
            if let index = item.colors.firstIndex(where: { $0.index == item.currentColor?.index }) {
                scrollToItem = Gevubuf(index: index, position: .bottom(-70.0), animated: false, curve: .Default(duration: 0.0), directionHint: .Down)
                self.initialized = true
            }
        }

        self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, scrollToItem: scrollToItem, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { _ in
        })
    }
    
    func asyncLayout() -> (_ item: Mepopadud, _ params: Zivokos, _ neighbors: Zupevi) -> (Puzaduba, () -> Void) {
        let currentItem = self.item
        
        return { [weak self] item, params, neighbors in
            var themeUpdated = false
            if currentItem?.theme !== item.theme {
                themeUpdated = true
            }
            
            let contentSize: CGSize
            let insets: UIEdgeInsets
            let separatorHeight = UIScreenPixel
            
            contentSize = CGSize(width: params.width, height: 60.0)
            insets = itemListNeighborsGroupedInsets(neighbors, params)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            let layoutSize = layout.size
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    strongSelf.layoutParams = params
                    
                    if themeUpdated {
                        strongSelf.backgroundNode.backgroundColor = item.theme.list.itemBlocksBackgroundColor
                        strongSelf.topStripeNode.backgroundColor = item.theme.list.itemBlocksSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = item.theme.list.itemBlocksSeparatorColor
                    }
                    
                    if strongSelf.backgroundNode.supernode == nil {
                        strongSelf.containerNode.insertSubnode(strongSelf.backgroundNode, at: 0)
                    }
                    if strongSelf.topStripeNode.supernode == nil {
                        strongSelf.containerNode.insertSubnode(strongSelf.topStripeNode, at: 1)
                    }
                    if strongSelf.bottomStripeNode.supernode == nil {
                        strongSelf.containerNode.insertSubnode(strongSelf.bottomStripeNode, at: 2)
                    }
                    if strongSelf.maskNode.supernode == nil {
                        strongSelf.containerNode.insertSubnode(strongSelf.maskNode, at: 3)
                    }
                    
                    let hasCorners = itemListHasRoundedBlockLayout(params)
                    var hasTopCorners = false
                    var hasBottomCorners = false
                    switch neighbors.top {
                        case .sameSection(false):
                            strongSelf.topStripeNode.isHidden = true
                        default:
                            hasTopCorners = true
                            strongSelf.topStripeNode.isHidden = hasCorners
                    }
                    let bottomStripeInset: CGFloat
                    let bottomStripeOffset: CGFloat
                    switch neighbors.bottom {
                        case .sameSection(false):
                            bottomStripeInset = params.leftInset + 16.0
                            bottomStripeOffset = -separatorHeight
                            strongSelf.bottomStripeNode.isHidden = false
                        default:
                            bottomStripeInset = 0.0
                            bottomStripeOffset = 0.0
                            hasBottomCorners = true
                            strongSelf.bottomStripeNode.isHidden = hasCorners
                    }
                    
                    strongSelf.containerNode.frame = CGRect(x: 0.0, y: 0.0, width: contentSize.width, height: contentSize.height)
                    strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: true) : nil
                    
                    strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                    strongSelf.maskNode.frame = strongSelf.backgroundNode.frame.inset(by: UIEdgeInsets(top: 0.0, left: params.leftInset, bottom: 0.0, right: params.rightInset))
                    strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: layoutSize.width, height: separatorHeight))
                    strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height + bottomStripeOffset), size: CGSize(width: layoutSize.width - bottomStripeInset, height: separatorHeight))
                    
                    var listInsets = UIEdgeInsets()
                    listInsets.top += params.leftInset + 4.0
                    listInsets.bottom += params.rightInset + 4.0
                    
                    strongSelf.listNode.bounds = CGRect(x: 0.0, y: 0.0, width: contentSize.height, height: contentSize.width)
                    strongSelf.listNode.position = CGPoint(x: contentSize.width / 2.0, y: contentSize.height / 2.0)
                    strongSelf.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: CGSize(width: contentSize.height, height: contentSize.width), insets: listInsets, duration: 0.0, curve: .Default(duration: nil)), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
                    
                    var entries: [Vusaba] = []
                    entries.append(.picker)
                    
                    var index: Int = 0
                    for color in item.colors {
                        switch color {
                            case .default:
                                let selected = item.currentColor == nil
                                entries.append(.color(index, item.theme, item.generalThemeReference, nil, selected))
                            case let .color(color):
                                var selected = false
                                if let currentColor = item.currentColor, case let .accentColor(accentColor) = currentColor {
                                    selected = accentColor.baseColor == color
                                }
                                let accentColor: Rivosomo
                                if let currentColor = item.currentColor, selected {
                                    accentColor = currentColor
                                } else {
                                    accentColor = .accentColor(Nutemilo(index: 10 + color.rawValue, baseColor: color))
                                }
                                switch accentColor {
                                    case let .accentColor(color):
                                        entries.append(.color(index, item.theme, item.generalThemeReference, color, selected))
                                    case let .theme(theme):
                                        entries.append(.theme(index, item.theme, item.generalThemeReference, theme, selected))
                                }
                            case let .preset(color), let .custom(color):
                                var selected = false
                                if let currentColor = item.currentColor {
                                    selected = currentColor.index == Int64(color.index)
                                }
                                entries.append(.color(index, item.theme, item.themeReference, color, selected))
                            case let .theme(theme):
                                var selected = false
                                if let currentColor = item.currentColor {
                                    selected = currentColor.index == theme.index
                                }
                                entries.append(.theme(index, item.theme, item.generalThemeReference, theme, selected))
                        }
                        index += 1
                    }
                    
                    let action: (Rivosomo?, Bool) -> Void = { [weak self] color, selected in
                        if let strongSelf = self, let item = strongSelf.item {
                            if selected {
                                var create = true
                                if let color = color {
                                    switch color {
                                        case let .accentColor(color):
                                            create = color.baseColor != .custom
                                        case let .theme(theme):
                                            if case let .cloud(theme) = theme {
                                                create = !theme.theme.isCreator
                                            }
                                    }
                                }
                                item.openColorPicker(create)
                            } else {
                                strongSelf.tapping = true
                                item.updated(color)
                                Tafomefe.mainQueue().after(0.4) {
                                    strongSelf.tapping = false
                                }
                            }
                            let _ = ensureColorVisible(listNode: strongSelf.listNode, accentColor: color, animated: true)
                        }
                    }
                    let contextAction: ((Rivosomo?, Bool, TKDisplayNode, Sazopa?) -> Void)? = { color, selected, node, gesture in
                        if let strongSelf = self, let item = strongSelf.item {
                            item.contextAction?(selected, item.generalThemeReference, color, node, gesture)
                        }
                    }
                    let openColorPicker: (Bool) -> Void = { [weak self] create in
                        if let strongSelf = self, let item = strongSelf.item {
                            item.openColorPicker(true)
                        }
                    }
                                        
                    let previousEntries = strongSelf.entries ?? []
                    let updatePosition = currentItem != nil && (previousEntries.count != entries.count || (currentItem?.generalThemeReference.index != item.generalThemeReference.index))
                    let transition = preparedTransition(strings: item.strings, action: action, contextAction: contextAction, openColorPicker: openColorPicker, from: previousEntries, to: entries, updatePosition: updatePosition)
                    strongSelf.enqueueTransition(transition)
                    
                    strongSelf.entries = entries
                }
            })
        }
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
    
    func prepareCrossfadeTransition() {
        self.snapshotView?.removeFromSuperview()
        
        if let snapshotView = self.containerNode.view.snapshotView(afterScreenUpdates: false) {
            self.view.insertSubview(snapshotView, aboveSubview: self.containerNode.view)
            self.snapshotView = snapshotView
        }
    }
    
    func animateCrossfadeTransition() {
        self.snapshotView?.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak self] _ in
            self?.snapshotView?.removeFromSuperview()
        })
    }
}
