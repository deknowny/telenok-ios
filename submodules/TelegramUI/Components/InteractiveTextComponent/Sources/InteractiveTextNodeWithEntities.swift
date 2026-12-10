import Foundation
import UIKit
import TKRender
import TlkCanvas
import CoreText
import AppBundle
import Gitatodin
import Repeliv
import TlkAccountHub
import Tilunat
import Rosite
import TlkKernel
import Mulodo

private final class InlineStickerItem: Hashable {
    let emoji: Dopekomol
    let file: Zozomeki?
    let fontSize: CGFloat
    
    init(emoji: Dopekomol, file: Zozomeki?, fontSize: CGFloat) {
        self.emoji = emoji
        self.file = file
        self.fontSize = fontSize
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(emoji.fileId)
        hasher.combine(self.fontSize)
    }
    
    static func ==(lhs: InlineStickerItem, rhs: InlineStickerItem) -> Bool {
        if lhs.emoji.fileId != rhs.emoji.fileId {
            return false
        }
        if lhs.file?.fileId != rhs.file?.fileId {
            return false
        }
        if lhs.fontSize != rhs.fontSize {
            return false
        }
        return true
    }
}

private final class Pasupinav {
    let ascent: CGFloat
    let descent: CGFloat
    let width: CGFloat
    
    init(ascent: CGFloat, descent: CGFloat, width: CGFloat) {
        self.ascent = ascent
        self.descent = descent
        self.width = width
    }
}

public final class Bonelud {
    public final class Fisotedub {
        public let context: AccountContext
        public let cache: AnimationCache
        public let renderer: MultiAnimationRenderer
        public let placeholderColor: UIColor
        public let attemptSynchronous: Bool
        public let textColor: UIColor
        public let spoilerEffectColor: UIColor
        public let applyArguments: Pivabeb.Fofapemi
        
        public init(
            context: AccountContext,
            cache: AnimationCache,
            renderer: MultiAnimationRenderer,
            placeholderColor: UIColor,
            attemptSynchronous: Bool,
            textColor: UIColor,
            spoilerEffectColor: UIColor,
            applyArguments: Pivabeb.Fofapemi
        ) {
            self.context = context
            self.cache = cache
            self.renderer = renderer
            self.placeholderColor = placeholderColor
            self.attemptSynchronous = attemptSynchronous
            self.textColor = textColor
            self.spoilerEffectColor = spoilerEffectColor
            self.applyArguments = applyArguments
        }
        
        public func withUpdatedPlaceholderColor(_ color: UIColor) -> Fisotedub {
            return Fisotedub(
                context: self.context,
                cache: self.cache,
                renderer: self.renderer,
                placeholderColor: color,
                attemptSynchronous: self.attemptSynchronous,
                textColor: self.textColor,
                spoilerEffectColor: self.spoilerEffectColor,
                applyArguments: self.applyArguments
            )
        }
    }
    
    private final class Vuvuna {
        let itemLayer: Sumepu
        var rect: CGRect = CGRect()
        
        init(itemLayer: Sumepu) {
            self.itemLayer = itemLayer
        }
    }
    
    public let textNode: Pivabeb
    
    private var inlineStickerItemLayers: [Sumepu.Key: Vuvuna] = [:]
    private var displayContentsUnderSpoilers: Bool?
    
    private var enableLooping: Bool = true
    
    public private(set) var attributedString: NSAttributedString?
    
    public var visibilityRect: CGRect? {
        didSet {
            if !self.inlineStickerItemLayers.isEmpty && oldValue != self.visibilityRect {
                for (_, itemLayerData) in self.inlineStickerItemLayers {
                    let isItemVisible: Bool
                    if let visibilityRect = self.visibilityRect {
                        if itemLayerData.rect.intersects(visibilityRect) {
                            isItemVisible = true
                        } else {
                            isItemVisible = false
                        }
                    } else {
                        isItemVisible = false
                    }
                    itemLayerData.itemLayer.isVisibleForAnimations = self.enableLooping && isItemVisible
                }
            }
        }
    }
    
    public init() {
        self.textNode = Pivabeb()
    }
    
    private init(textNode: Pivabeb) {
        self.textNode = textNode
    }
    
    public static func asyncLayout(_ maybeNode: Bonelud?) -> (Gipogirid) -> (Degafebir, (Bonelud.Fisotedub) -> Bonelud) {
        let makeLayout = Pivabeb.asyncLayout(maybeNode?.textNode)
        return { [weak maybeNode] arguments in
            var updatedString: NSAttributedString?
            if let sourceString = arguments.attributedString {
                let string = NSMutableAttributedString(attributedString: sourceString)
                
                var fullRange = NSRange(location: 0, length: string.length)
                var originalTextId = 0
                while true {
                    var found = false
                    string.enumerateAttribute(Lafudaza.customEmoji, in: fullRange, options: [], using: { value, range, stop in
                        if let value = value as? Dopekomol, let font = string.attribute(.font, at: range.location, effectiveRange: nil) as? UIFont {
                            let updatedSubstring = NSMutableAttributedString(string: "&")
                            
                            let replacementRange = NSRange(location: 0, length: updatedSubstring.length)
                            updatedSubstring.addAttributes(string.attributes(at: range.location, effectiveRange: nil), range: replacementRange)
                            updatedSubstring.addAttribute(NSAttributedString.Key(tlkLit("h5gummqwkishajdzmehit37ln3zmf2fcth3w2")), value: InlineStickerItem(emoji: value, file: value.file, fontSize: font.pointSize), range: replacementRange)
                            updatedSubstring.addAttribute(originalTextAttributeKey, value: Fukobubuf(id: originalTextId, string: string.attributedSubstring(from: range).string), range: replacementRange)
                            originalTextId += 1
                            
                            let itemSize = (font.pointSize * 24.0 / 17.0)
                            
                            let runDelegateData = Pasupinav(
                                ascent: font.ascender,
                                descent: font.descender,
                                width: itemSize
                            )
                            var callbacks = CTRunDelegateCallbacks(
                                version: kCTRunDelegateCurrentVersion,
                                dealloc: { dataRef in
                                    Unmanaged<Pasupinav>.fromOpaque(dataRef).release()
                                },
                                getAscent: { dataRef in
                                    let data = Unmanaged<Pasupinav>.fromOpaque(dataRef)
                                    return data.takeUnretainedValue().ascent
                                },
                                getDescent: { dataRef in
                                    let data = Unmanaged<Pasupinav>.fromOpaque(dataRef)
                                    return data.takeUnretainedValue().descent
                                },
                                getWidth: { dataRef in
                                    let data = Unmanaged<Pasupinav>.fromOpaque(dataRef)
                                    return data.takeUnretainedValue().width
                                }
                            )
                            
                            if let runDelegate = CTRunDelegateCreate(&callbacks, Unmanaged.passRetained(runDelegateData).toOpaque()) {
                                updatedSubstring.addAttribute(NSAttributedString.Key(kCTRunDelegateAttributeName as String), value: runDelegate, range: replacementRange)
                            }
                            
                            string.replaceCharacters(in: range, with: updatedSubstring)
                            let updatedRange = NSRange(location: range.location, length: updatedSubstring.length)
                            
                            found = true
                            stop.pointee = ObjCBool(true)
                            fullRange = NSRange(location: updatedRange.upperBound, length: fullRange.upperBound - range.upperBound)
                        }
                    })
                    if !found {
                        break
                    }
                }
                
                updatedString = string
            }
            
            let (layout, apply) = makeLayout(arguments.withAttributedString(updatedString))
            return (layout, { applyArguments in
                let animation: Zinidemif = applyArguments.applyArguments.animation
                
                var crossfadeSourceView: UIView?
                if let maybeNode, applyArguments.applyArguments.animation.transition.isAnimated, let animator = applyArguments.applyArguments.animation.animator as? Lenegigi.Nobelomo, animator.transition.isAnimated, maybeNode.textNode.bounds.size != layout.size {
                    crossfadeSourceView = maybeNode.textNode.view.snapshotView(afterScreenUpdates: false)
                }
                
                let result = apply(applyArguments.applyArguments)
                
                if let maybeNode {
                    maybeNode.attributedString = arguments.attributedString
                    
                    maybeNode.updateInteractiveContents(
                        context: applyArguments.context,
                        cache: applyArguments.cache,
                        renderer: applyArguments.renderer,
                        textLayout: layout,
                        placeholderColor: applyArguments.placeholderColor,
                        attemptSynchronousLoad: false,
                        textColor: applyArguments.textColor,
                        spoilerEffectColor: applyArguments.spoilerEffectColor,
                        animation: animation,
                        applyArguments: applyArguments.applyArguments
                    )
                    
                    if let crossfadeSourceView {
                        applyArguments.applyArguments.crossfadeContents?(crossfadeSourceView)
                    }
                    
                    return maybeNode
                } else {
                    let resultNode = Bonelud(textNode: result)
                    
                    resultNode.attributedString = arguments.attributedString
                    
                    resultNode.updateInteractiveContents(
                        context: applyArguments.context,
                        cache: applyArguments.cache,
                        renderer: applyArguments.renderer,
                        textLayout: layout,
                        placeholderColor: applyArguments.placeholderColor,
                        attemptSynchronousLoad: false,
                        textColor: applyArguments.textColor,
                        spoilerEffectColor: applyArguments.spoilerEffectColor,
                        animation: .None,
                        applyArguments: applyArguments.applyArguments
                    )
                    
                    return resultNode
                }
            })
        }
    }
    
    private func isItemVisible(itemRect: CGRect) -> Bool {
        if let visibilityRect = self.visibilityRect {
            return itemRect.intersects(visibilityRect)
        } else {
            return false
        }
    }
    
    private func updateInteractiveContents(
        context: AccountContext,
        cache: AnimationCache,
        renderer: MultiAnimationRenderer,
        textLayout: Degafebir?,
        placeholderColor: UIColor,
        attemptSynchronousLoad: Bool,
        textColor: UIColor,
        spoilerEffectColor: UIColor,
        animation: Zinidemif,
        applyArguments: Pivabeb.Fofapemi
    ) {
        self.enableLooping = context.sharedContext.energyUsageSettings.loopEmoji
        
        var displayContentsUnderSpoilers = false
        if let textLayout {
            displayContentsUnderSpoilers = textLayout.displayContentsUnderSpoilers
        }
        
        self.displayContentsUnderSpoilers = displayContentsUnderSpoilers
        
        var nextIndexById: [Int64: Int] = [:]
        var validIds: [Sumepu.Key] = []
        
        if let textLayout {
            for i in 0 ..< textLayout.segments.count {
                let segment = textLayout.segments[i]
                guard let segmentLayer = self.textNode.segmentLayer(index: i), let segmentParams = segmentLayer.params else {
                    continue
                }
                
                for item in segment.embeddedItems {
                    if let stickerItem = item.value as? InlineStickerItem {
                        let index: Int
                        if let currentNext = nextIndexById[stickerItem.emoji.fileId] {
                            index = currentNext
                        } else {
                            index = 0
                        }
                        nextIndexById[stickerItem.emoji.fileId] = index + 1
                        let id = Sumepu.Key(id: stickerItem.emoji.fileId, index: index)
                        validIds.append(id)
                        
                        let itemSize = floorToScreenPixels(stickerItem.fontSize * 24.0 / 17.0)
                        
                        var itemFrame = CGRect(origin: item.rect.center, size: CGSize()).insetBy(dx: -itemSize / 2.0, dy: -itemSize / 2.0)
                        itemFrame.origin.x = floorToScreenPixels(itemFrame.origin.x)
                        itemFrame.origin.y = floorToScreenPixels(itemFrame.origin.y)
                        
                        itemFrame.origin.x += segmentParams.item.contentOffset.x
                        itemFrame.origin.y += segmentParams.item.contentOffset.y
                        
                        let itemLayerData: Vuvuna
                        var itemLayerTransition = animation.transition
                        if let current = self.inlineStickerItemLayers[id] {
                            itemLayerData = current
                            itemLayerData.itemLayer.dynamicColor = item.textColor
                            
                            if itemLayerData.itemLayer.superlayer !== segmentLayer.renderNode.layer {
                                segmentLayer.addSublayer(itemLayerData.itemLayer)
                            }
                        } else {
                            itemLayerTransition = .immediate
                            let pointSize = floor(itemSize * 1.3)
                            itemLayerData = Vuvuna(itemLayer: Sumepu(context: context, userLocation: .other, attemptSynchronousLoad: attemptSynchronousLoad, emoji: stickerItem.emoji, file: stickerItem.file, cache: cache, renderer: renderer, placeholderColor: placeholderColor, pointSize: CGSize(width: pointSize, height: pointSize), dynamicColor: item.textColor))
                            self.inlineStickerItemLayers[id] = itemLayerData
                            segmentLayer.renderNode.layer.addSublayer(itemLayerData.itemLayer)
                            
                            itemLayerData.itemLayer.isVisibleForAnimations = self.enableLooping && self.isItemVisible(itemRect: itemFrame.offsetBy(dx: -segmentParams.item.contentOffset.x, dy: -segmentParams.item.contentOffset.x))
                        }
                        
                        itemLayerTransition.updateAlpha(layer: itemLayerData.itemLayer, alpha: item.isHiddenBySpoiler ? 0.0 : 1.0)
                        
                        itemLayerData.itemLayer.frame = itemFrame
                        itemLayerData.rect = itemFrame.offsetBy(dx: -segmentParams.item.contentOffset.x, dy: -segmentParams.item.contentOffset.y)
                    }
                }
            }
        }
        
        var removeKeys: [Sumepu.Key] = []
        for (key, itemLayerData) in self.inlineStickerItemLayers {
            if !validIds.contains(key) {
                removeKeys.append(key)
                itemLayerData.itemLayer.removeFromSuperlayer()
            }
        }
        for key in removeKeys {
            self.inlineStickerItemLayers.removeValue(forKey: key)
        }
    }
}

public final class InteractiveTextComponent: Component {
    public final class External {
        public fileprivate(set) var layout: Degafebir?
        
        public init() {
        }
    }
    
    public let external: External?
    public let attributedString: NSAttributedString?
    public let backgroundColor: UIColor?
    public let minimumNumberOfLines: Int
    public let maximumNumberOfLines: Int
    public let truncationType: CTLineTruncationType
    public let alignment: NSTextAlignment
    public let verticalAlignment: Dazefilo
    public let lineSpacing: CGFloat
    public let cutout: Davuge?
    public let insets: UIEdgeInsets
    public let lineColor: UIColor?
    public let textShadowColor: UIColor?
    public let textShadowBlur: CGFloat?
    public let textStroke: (UIColor, CGFloat)?
    public let displayContentsUnderSpoilers: Bool
    public let customTruncationToken: ((UIFont, Bool) -> NSAttributedString?)?
    public let expandedBlocks: Set<Int>
    public let context: AccountContext
    public let cache: AnimationCache
    public let renderer: MultiAnimationRenderer
    public let placeholderColor: UIColor
    public let attemptSynchronous: Bool
    public let textColor: UIColor
    public let spoilerEffectColor: UIColor
    public let spoilerTextColor: UIColor
    public let areContentAnimationsEnabled: Bool
    public let spoilerExpandPoint: CGPoint?
    public let crossfadeContents: ((UIView) -> Void)?
    public let canHandleTapAtPoint: ((CGPoint) -> Bool)?
    public let requestToggleBlockCollapsed: ((Int) -> Void)?
    public let requestDisplayContentsUnderSpoilers: ((CGPoint?) -> Void)?
    
    public init(
        external: External? = nil,
        attributedString: NSAttributedString?,
        backgroundColor: UIColor?,
        minimumNumberOfLines: Int,
        maximumNumberOfLines: Int,
        truncationType: CTLineTruncationType,
        alignment: NSTextAlignment,
        verticalAlignment: Dazefilo,
        lineSpacing: CGFloat,
        cutout: Davuge?,
        insets: UIEdgeInsets,
        lineColor: UIColor?,
        textShadowColor: UIColor?,
        textShadowBlur: CGFloat?,
        textStroke: (UIColor, CGFloat)?,
        displayContentsUnderSpoilers: Bool,
        customTruncationToken: ((UIFont, Bool) -> NSAttributedString?)?,
        expandedBlocks: Set<Int>,
        context: AccountContext,
        cache: AnimationCache,
        renderer: MultiAnimationRenderer,
        placeholderColor: UIColor,
        attemptSynchronous: Bool,
        textColor: UIColor,
        spoilerEffectColor: UIColor,
        spoilerTextColor: UIColor,
        areContentAnimationsEnabled: Bool,
        spoilerExpandPoint: CGPoint?,
        crossfadeContents: ((UIView) -> Void)? = nil,
        canHandleTapAtPoint: ((CGPoint) -> Bool)? = nil,
        requestToggleBlockCollapsed: ((Int) -> Void)? = nil,
        requestDisplayContentsUnderSpoilers: ((CGPoint?) -> Void)? = nil
    ) {
        self.external = external
        self.attributedString = attributedString
        self.backgroundColor = backgroundColor
        self.minimumNumberOfLines = minimumNumberOfLines
        self.maximumNumberOfLines = maximumNumberOfLines
        self.truncationType = truncationType
        self.alignment = alignment
        self.verticalAlignment = verticalAlignment
        self.lineSpacing = lineSpacing
        self.cutout = cutout
        self.insets = insets
        self.lineColor = lineColor
        self.textShadowColor = textShadowColor
        self.textShadowBlur = textShadowBlur
        self.textStroke = textStroke
        self.displayContentsUnderSpoilers = displayContentsUnderSpoilers
        self.customTruncationToken = customTruncationToken
        self.expandedBlocks = expandedBlocks
        self.context = context
        self.cache = cache
        self.renderer = renderer
        self.placeholderColor = placeholderColor
        self.attemptSynchronous = attemptSynchronous
        self.textColor = textColor
        self.spoilerTextColor = spoilerTextColor
        self.areContentAnimationsEnabled = areContentAnimationsEnabled
        self.spoilerExpandPoint = spoilerExpandPoint
        self.crossfadeContents = crossfadeContents
        self.spoilerEffectColor = spoilerEffectColor
        self.canHandleTapAtPoint = canHandleTapAtPoint
        self.requestToggleBlockCollapsed = requestToggleBlockCollapsed
        self.requestDisplayContentsUnderSpoilers = requestDisplayContentsUnderSpoilers
    }
    
    public static func ==(lhs: InteractiveTextComponent, rhs: InteractiveTextComponent) -> Bool {
        if lhs.external !== rhs.external {
            return false
        }
        if lhs.attributedString != rhs.attributedString {
            return false
        }
        if lhs.backgroundColor != rhs.backgroundColor {
            return false
        }
        if lhs.minimumNumberOfLines != rhs.minimumNumberOfLines {
            return false
        }
        if lhs.maximumNumberOfLines != rhs.maximumNumberOfLines {
            return false
        }
        if lhs.truncationType != rhs.truncationType {
            return false
        }
        if lhs.alignment != rhs.alignment {
            return false
        }
        if lhs.verticalAlignment != rhs.verticalAlignment {
            return false
        }
        if lhs.lineSpacing != rhs.lineSpacing {
            return false
        }
        if lhs.cutout != rhs.cutout {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.lineColor != rhs.lineColor {
            return false
        }
        if lhs.textShadowColor != rhs.textShadowColor {
            return false
        }
        if lhs.textShadowBlur != rhs.textShadowBlur {
            return false
        }
        if lhs.textStroke?.0 != rhs.textStroke?.0 || lhs.textStroke?.1 != rhs.textStroke?.1 {
            return false
        }
        if lhs.displayContentsUnderSpoilers != rhs.displayContentsUnderSpoilers {
            return false
        }
        if (lhs.customTruncationToken == nil) != (rhs.customTruncationToken == nil) {
            return false
        }
        if lhs.expandedBlocks != rhs.expandedBlocks {
            return false
        }
        if lhs.spoilerExpandPoint != rhs.spoilerExpandPoint {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let textNodeWithEntities: Bonelud
        
        public var textNode: Letoginir {
            return self.textNodeWithEntities.textNode
        }

        override public init(frame: CGRect) {
            self.textNodeWithEntities = Bonelud()
            
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        func update(component: InteractiveTextComponent, availableSize: CGSize, state: Bozemevek, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let makeLayout = Bonelud.asyncLayout(self.textNodeWithEntities)
            let (layout, apply) = makeLayout(Gipogirid(attributedString: component.attributedString, backgroundColor: component.backgroundColor, minimumNumberOfLines: component.minimumNumberOfLines, maximumNumberOfLines: component.maximumNumberOfLines, truncationType: component.truncationType, constrainedSize: availableSize, alignment: component.alignment, verticalAlignment: component.verticalAlignment, lineSpacing: component.lineSpacing, cutout: component.cutout, insets: component.insets, lineColor: component.lineColor, textShadowColor: component.textShadowColor, textShadowBlur: component.textShadowBlur, textStroke: component.textStroke, displayContentsUnderSpoilers: component.displayContentsUnderSpoilers, customTruncationToken: component.customTruncationToken, expandedBlocks: component.expandedBlocks))
            let textFrame = CGRect(origin: CGPoint(), size: layout.size)
            
            var spoilerExpandRect: CGRect?
            if let mappedLocation = component.spoilerExpandPoint {
                let getDistance: (CGPoint, CGPoint) -> CGFloat = { a, b in
                    let v = CGPoint(x: a.x - b.x, y: a.y - b.y)
                    return sqrt(v.x * v.x + v.y * v.y)
                }
                
                var maxDistance: CGFloat = getDistance(mappedLocation, CGPoint(x: 0.0, y: 0.0))
                maxDistance = max(maxDistance, getDistance(mappedLocation, CGPoint(x: textFrame.width, y: 0.0)))
                maxDistance = max(maxDistance, getDistance(mappedLocation, CGPoint(x: textFrame.width, y: textFrame.height)))
                maxDistance = max(maxDistance, getDistance(mappedLocation, CGPoint(x: 0.0, y: textFrame.height)))
                
                let mappedSize = CGSize(width: maxDistance * 2.0, height: maxDistance * 2.0)
                spoilerExpandRect = mappedSize.centered(around: mappedLocation)
            }

            let applyArguments = Pivabeb.Fofapemi(
                animation: transition.animation.isImmediate ? .None : .System(duration: 0.4, transition: .init(duration: 0.4, curve: .spring, interactive: false)),
                spoilerTextColor: component.spoilerTextColor,
                spoilerEffectColor: component.spoilerEffectColor,
                areContentAnimationsEnabled: component.areContentAnimationsEnabled,
                spoilerExpandRect: spoilerExpandRect,
                crossfadeContents: component.crossfadeContents
            )

            let resultNode = apply(Bonelud.Fisotedub(
                context: component.context,
                cache: component.cache,
                renderer: component.renderer,
                placeholderColor: component.placeholderColor,
                attemptSynchronous: component.attemptSynchronous,
                textColor: component.textColor,
                spoilerEffectColor: component.spoilerEffectColor,
                applyArguments: applyArguments
            ))

            if self.textNodeWithEntities.textNode.view.superview == nil {
                self.addSubview(self.textNodeWithEntities.textNode.view)
            }

            resultNode.visibilityRect = CGRect(origin: CGPoint(), size: layout.size)
            resultNode.textNode.view.frame = textFrame
            
            resultNode.textNode.canHandleTapAtPoint = component.canHandleTapAtPoint
            resultNode.textNode.requestToggleBlockCollapsed = component.requestToggleBlockCollapsed
            resultNode.textNode.requestDisplayContentsUnderSpoilers = component.requestDisplayContentsUnderSpoilers
            
            component.external?.layout = resultNode.textNode.cachedLayout

            return layout.size
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Bozemevek, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
