import Foundation
import UIKit
import QuartzCore
import TKRenderMath

// AsyncDisplayKit in Swift (OD-352, group 13): _ASPendingState, the stand-in for a node's view/layer before it is
// loaded (and for properties set off main after it is). Each setter stores the value and marks it set; -applyToView: /
// -applyToLayer: copy only the marked ones, in the stock's order. Same runtime name and selectors; TKDisplayNode
// (Swift/Node) uses it directly.
// Replaced: submodules/AsyncDisplayKit/Source/_ASPendingState.mm at telenok-uniq2 369927abcd (line for line; the
// manual CGColor retain/release went to ARC). One difference: -accessibilityAttributed{Label,Hint,Value} after a plain
// nil string was set answers nil, where the stock threw (NSAttributedString initWithString:nil).

/// Which properties were set since the last -clearChanges (the stock's ASPendingStateFlags bitfield).
struct TKRPendingStateFlags {
    var needsDisplay = false
    var needsLayout = false
    var layoutIfNeeded = false

    var setClipsToBounds = false
    var setOpaque = false
    var setAutoresizingMask = false
    var setFrame = false
    var setBounds = false
    var setBackgroundColor = false
    var setTintColor = false
    var setHidden = false
    var setAlpha = false
    var setCornerRadius = false
    var setContentMode = false
    var setAnchorPoint = false
    var setPosition = false
    var setZPosition = false
    var setTransform = false
    var setSublayerTransform = false
    var setContents = false
    var setContentsGravity = false
    var setContentsRect = false
    var setContentsCenter = false
    var setContentsScale = false
    var setRasterizationScale = false
    var setUserInteractionEnabled = false
    var setExclusiveTouch = false
    var setShadowColor = false
    var setShadowOpacity = false
    var setShadowOffset = false
    var setShadowRadius = false
    var setBorderWidth = false
    var setBorderColor = false
    var setAsyncTransactionContainer = false
    var setAllowsGroupOpacity = false
    var setAllowsEdgeAntialiasing = false
    var setIsAccessibilityElement = false
    var setAccessibilityLabel = false
    var setAccessibilityAttributedLabel = false
    var setAccessibilityHint = false
    var setAccessibilityAttributedHint = false
    var setAccessibilityValue = false
    var setAccessibilityAttributedValue = false
    var setAccessibilityTraits = false
    var setAccessibilityFrame = false
    var setAccessibilityElementsHidden = false
    var setAccessibilityViewIsModal = false
    var setAccessibilityIdentifier = false
    var setAccessibilityCustomActions = false

    // The stock's -hasChanges list as is: it never looked at setAccessibilityCustomActions.
    var hasChanges: Bool {
        return setAnchorPoint
            || setPosition
            || setZPosition
            || setFrame
            || setBounds
            || setTransform
            || setSublayerTransform
            || setContents
            || setContentsGravity
            || setContentsRect
            || setContentsCenter
            || setContentsScale
            || setRasterizationScale
            || setClipsToBounds
            || setBackgroundColor
            || setTintColor
            || setHidden
            || setAlpha
            || setCornerRadius
            || setContentMode
            || setUserInteractionEnabled
            || setExclusiveTouch
            || setShadowOpacity
            || setShadowOffset
            || setShadowRadius
            || setShadowColor
            || setBorderWidth
            || setBorderColor
            || setAutoresizingMask
            || setAllowsGroupOpacity
            || setAllowsEdgeAntialiasing
            || needsDisplay
            || needsLayout
            || setAsyncTransactionContainer
            || setOpaque
            || setIsAccessibilityElement
            || setAccessibilityLabel
            || setAccessibilityAttributedLabel
            || setAccessibilityHint
            || setAccessibilityAttributedHint
            || setAccessibilityValue
            || setAccessibilityAttributedValue
            || setAccessibilityTraits
            || setAccessibilityFrame
            || setAccessibilityElementsHidden
            || setAccessibilityViewIsModal
            || setAccessibilityIdentifier
    }
}

/// The stock's defaults (CALayer's and UIView's; values in TKRMath.PendingStateDefaults, host-tested), shared by every
/// pending state.
private enum ASDKPendingStateDefaults {
    typealias D = TKRMath.PendingStateDefaults
    // "Default UIKit color is an RGB color": one opaque black in device RGB for shadowColor and borderColor.
    static let black: CGColor = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: D.blackRGBA)!
    static let tintColor = UIColor(red: D.tintRGBA.0, green: D.tintRGBA.1, blue: D.tintRGBA.2, alpha: D.tintRGBA.3)
}

/// `layer.contentsGravity = gravity` with the Objective-C nil the stock could pass (contentMode .redraw).
private func asdkSetContentsGravity(_ layer: CALayer, _ gravity: NSString?) {
    if let gravity {
        layer.contentsGravity = CALayerContentsGravity(rawValue: gravity as String)
    } else {
        layer.setValue(nil, forKey: "contentsGravity")
    }
}

/// ASObjectIsEqual: the same object or -isEqual:.
private func asdkObjectIsEqual(_ a: NSObject?, _ b: NSObject?) -> Bool {
    if a === b {
        return true
    }
    guard let a, let b else {
        return false
    }
    return a.isEqual(b)
}

@objc(Fuzavat)
public final class TKRPendingState: NSObject {
    private var flags = TKRPendingStateFlags()

    // MARK: ASDisplayProperties

    @objc public var position: CGPoint = .zero {
        didSet {
            assert(!position.x.isNaN && !position.y.isNaN, "\(tlkLit("u5ajqsflslqafmp6znyacbf6eysq"))\(position) provided to \(self)")
            if position.x.isNaN || position.y.isNaN {
                position = CGPoint(x: TKRMath.zeroingNaN(position.x), y: TKRMath.zeroingNaN(position.y))
            }
            flags.setPosition = true
        }
    }

    @objc public var zPosition: CGFloat = 0.0 {
        didSet { flags.setZPosition = true }
    }

    @objc public var anchorPoint = TKRMath.PendingStateDefaults.anchorPoint {
        didSet { flags.setAnchorPoint = true }
    }

    @objc public var cornerRadius: CGFloat = 0.0 {
        didSet { flags.setCornerRadius = true }
    }

    private var storedContents: AnyObject?
    @objc public var contents: AnyObject? {
        get { return storedContents }
        set {
            if storedContents === newValue {
                return
            }
            storedContents = newValue
            flags.setContents = true
        }
    }

    private var storedContentsGravity: NSString? = CALayerContentsGravity.resize.rawValue as NSString
    @objc public var contentsGravity: NSString? {
        get { return storedContentsGravity }
        set {
            storedContentsGravity = newValue?.copy() as? NSString
            flags.setContentsGravity = true
        }
    }

    @objc public var contentsRect = TKRMath.PendingStateDefaults.unitRect {
        didSet { flags.setContentsRect = true }
    }

    @objc public var contentsCenter = TKRMath.PendingStateDefaults.unitRect {
        didSet { flags.setContentsCenter = true }
    }

    @objc public var contentsScale = TKRMath.PendingStateDefaults.contentsScale {
        didSet { flags.setContentsScale = true }
    }

    @objc public var rasterizationScale = TKRMath.PendingStateDefaults.rasterizationScale {
        didSet { flags.setRasterizationScale = true }
    }

    @objc public var transform = CATransform3DIdentity {
        didSet { flags.setTransform = true }
    }

    @objc public var sublayerTransform = CATransform3DIdentity {
        didSet { flags.setSublayerTransform = true }
    }

    private var storedShadowColor: CGColor? = ASDKPendingStateDefaults.black
    @objc public var shadowColor: CGColor? {
        get { return storedShadowColor }
        set {
            if storedShadowColor === newValue {
                return
            }
            storedShadowColor = newValue
            flags.setShadowColor = true
        }
    }

    @objc public var shadowOpacity = TKRMath.PendingStateDefaults.shadowOpacity {
        didSet { flags.setShadowOpacity = true }
    }

    @objc public var shadowOffset = TKRMath.PendingStateDefaults.shadowOffset {
        didSet { flags.setShadowOffset = true }
    }

    @objc public var shadowRadius = TKRMath.PendingStateDefaults.shadowRadius {
        didSet { flags.setShadowRadius = true }
    }

    @objc public var borderWidth: CGFloat = 0.0 {
        didSet { flags.setBorderWidth = true }
    }

    private var storedOpaque = TKRMath.PendingStateDefaults.opaque
    @objc public var opaque: Bool {
        @objc(isOpaque) get { return storedOpaque }
        set {
            storedOpaque = newValue
            flags.setOpaque = true
        }
    }

    private var storedBorderColor: CGColor? = ASDKPendingStateDefaults.black
    @objc public var borderColor: CGColor? {
        get { return storedBorderColor }
        set {
            if storedBorderColor === newValue {
                return
            }
            storedBorderColor = newValue
            flags.setBorderColor = true
        }
    }

    private var storedBackgroundColor: CGColor?
    @objc public var backgroundColor: CGColor? {
        get { return storedBackgroundColor }
        set {
            if storedBackgroundColor === newValue {
                return
            }
            storedBackgroundColor = newValue
            flags.setBackgroundColor = true
        }
    }

    @objc public var allowsGroupOpacity: Bool = asdkDefaultAllowsGroupOpacity().boolValue {
        didSet { flags.setAllowsGroupOpacity = true }
    }

    @objc public var allowsEdgeAntialiasing: Bool = asdkDefaultAllowsEdgeAntialiasing().boolValue {
        didSet { flags.setAllowsEdgeAntialiasing = true }
    }

    @objc public func setNeedsDisplay() {
        flags.needsDisplay = true
    }

    @objc public func setNeedsLayout() {
        flags.needsLayout = true
    }

    @objc public func layoutIfNeeded() {
        flags.layoutIfNeeded = true
    }

    // MARK: ASDisplayNodeViewProperties

    @objc public var clipsToBounds = false {
        didSet { flags.setClipsToBounds = true }
    }

    private var storedHidden = false
    @objc public var hidden: Bool {
        @objc(isHidden) get { return storedHidden }
        set {
            storedHidden = newValue
            flags.setHidden = true
        }
    }

    @objc public var autoresizingMask: UIView.AutoresizingMask = [] {
        didSet { flags.setAutoresizingMask = true }
    }

    @objc public var tintColor: UIColor? = ASDKPendingStateDefaults.tintColor {
        didSet { flags.setTintColor = true }
    }

    @objc public var alpha = TKRMath.PendingStateDefaults.alpha {
        didSet { flags.setAlpha = true }
    }

    @objc public var bounds: CGRect = .zero {
        didSet {
            assert(!bounds.size.width.isNaN && !bounds.size.height.isNaN, "Invalid bounds \(bounds) provided to \(self)")
            if bounds.size.width.isNaN || bounds.size.height.isNaN {
                bounds.size = CGSize(width: TKRMath.zeroingNaN(bounds.size.width), height: TKRMath.zeroingNaN(bounds.size.height))
            }
            flags.setBounds = true
        }
    }

    // Only for synchronous views wrapped by nodes (see -[TKDisplayNode setFrame:]).
    @objc public var frame: CGRect = .zero {
        didSet { flags.setFrame = true }
    }

    @objc public var contentMode: UIView.ContentMode = .scaleToFill {
        didSet { flags.setContentMode = true }
    }

    private var storedUserInteractionEnabled = TKRMath.PendingStateDefaults.userInteractionEnabled
    @objc public var userInteractionEnabled: Bool {
        @objc(isUserInteractionEnabled) get { return storedUserInteractionEnabled }
        set {
            storedUserInteractionEnabled = newValue
            flags.setUserInteractionEnabled = true
        }
    }

    private var storedExclusiveTouch = false
    @objc public var exclusiveTouch: Bool {
        @objc(isExclusiveTouch) get { return storedExclusiveTouch }
        set {
            storedExclusiveTouch = newValue
            flags.setExclusiveTouch = true
        }
    }

    private var storedAsyncTransactionContainer = false
    @objc(asyncdisplaykit_asyncTransactionContainer)
    public var asdkAsyncTransactionContainer: Bool {
        @objc(asyncdisplaykit_isAsyncTransactionContainer) get { return storedAsyncTransactionContainer }
        @objc(asyncdisplaykit_setAsyncTransactionContainer:) set {
            storedAsyncTransactionContainer = newValue
            flags.setAsyncTransactionContainer = true
        }
    }

    // MARK: Accessibility (NSObject's UIAccessibility properties, stored here until the view exists)

    private var storedIsAccessibilityElement = false
    public override var isAccessibilityElement: Bool {
        get { return storedIsAccessibilityElement }
        set {
            storedIsAccessibilityElement = newValue
            flags.setIsAccessibilityElement = true
        }
    }

    private var storedAccessibilityLabel: String?
    private var storedAccessibilityAttributedLabel: NSAttributedString?
    public override var accessibilityLabel: String? {
        get {
            if flags.setAccessibilityAttributedLabel {
                return storedAccessibilityAttributedLabel?.string
            }
            return storedAccessibilityLabel
        }
        set {
            storedAccessibilityLabel = newValue
            flags.setAccessibilityLabel = true
            flags.setAccessibilityAttributedLabel = false
        }
    }

    public override var accessibilityAttributedLabel: NSAttributedString? {
        get {
            if flags.setAccessibilityLabel {
                return storedAccessibilityLabel.map { NSAttributedString(string: $0) }
            }
            return storedAccessibilityAttributedLabel
        }
        set {
            if !asdkObjectIsEqual(storedAccessibilityAttributedLabel, newValue) {
                storedAccessibilityAttributedLabel = newValue?.copy() as? NSAttributedString
            }
            flags.setAccessibilityAttributedLabel = true
            flags.setAccessibilityLabel = false
        }
    }

    private var storedAccessibilityHint: String?
    private var storedAccessibilityAttributedHint: NSAttributedString?
    public override var accessibilityHint: String? {
        get {
            if flags.setAccessibilityAttributedHint {
                return storedAccessibilityAttributedHint?.string
            }
            return storedAccessibilityHint
        }
        set {
            storedAccessibilityHint = newValue
            flags.setAccessibilityHint = true
            flags.setAccessibilityAttributedHint = false
        }
    }

    public override var accessibilityAttributedHint: NSAttributedString? {
        get {
            if flags.setAccessibilityHint {
                return storedAccessibilityHint.map { NSAttributedString(string: $0) }
            }
            return storedAccessibilityAttributedHint
        }
        set {
            if !asdkObjectIsEqual(storedAccessibilityAttributedHint, newValue) {
                storedAccessibilityAttributedHint = newValue?.copy() as? NSAttributedString
            }
            flags.setAccessibilityAttributedHint = true
            flags.setAccessibilityHint = false
        }
    }

    private var storedAccessibilityValue: String?
    private var storedAccessibilityAttributedValue: NSAttributedString?
    public override var accessibilityValue: String? {
        get {
            if flags.setAccessibilityAttributedValue {
                return storedAccessibilityAttributedValue?.string
            }
            return storedAccessibilityValue
        }
        set {
            storedAccessibilityValue = newValue
            flags.setAccessibilityValue = true
            flags.setAccessibilityAttributedValue = false
        }
    }

    public override var accessibilityAttributedValue: NSAttributedString? {
        get {
            if flags.setAccessibilityValue {
                return storedAccessibilityValue.map { NSAttributedString(string: $0) }
            }
            return storedAccessibilityAttributedValue
        }
        set {
            if !asdkObjectIsEqual(storedAccessibilityAttributedValue, newValue) {
                storedAccessibilityAttributedValue = newValue?.copy() as? NSAttributedString
            }
            flags.setAccessibilityAttributedValue = true
            flags.setAccessibilityValue = false
        }
    }

    private var storedAccessibilityTraits: UIAccessibilityTraits = .none
    public override var accessibilityTraits: UIAccessibilityTraits {
        get { return storedAccessibilityTraits }
        set {
            storedAccessibilityTraits = newValue
            flags.setAccessibilityTraits = true
        }
    }

    private var storedAccessibilityFrame: CGRect = .zero
    public override var accessibilityFrame: CGRect {
        get { return storedAccessibilityFrame }
        set {
            storedAccessibilityFrame = newValue
            flags.setAccessibilityFrame = true
        }
    }

    private var storedAccessibilityElementsHidden = false
    public override var accessibilityElementsHidden: Bool {
        get { return storedAccessibilityElementsHidden }
        set {
            storedAccessibilityElementsHidden = newValue
            flags.setAccessibilityElementsHidden = true
        }
    }

    private var storedAccessibilityViewIsModal = false
    public override var accessibilityViewIsModal: Bool {
        get { return storedAccessibilityViewIsModal }
        set {
            storedAccessibilityViewIsModal = newValue
            flags.setAccessibilityViewIsModal = true
        }
    }

    // NSObject has no accessibilityIdentifier (UIAccessibilityIdentification is UIView's), so it is declared here.
    @objc public var accessibilityIdentifier: String? {
        didSet { flags.setAccessibilityIdentifier = true }
    }

    // The stock synthesized only the setter's storage: reading answers NSObject's own value, as before.
    private var storedAccessibilityCustomActions: [UIAccessibilityCustomAction]?
    public override var accessibilityCustomActions: [UIAccessibilityCustomAction]? {
        get { return super.accessibilityCustomActions }
        set {
            storedAccessibilityCustomActions = newValue
            flags.setAccessibilityCustomActions = true
        }
    }

    // MARK: State

    @objc public var hasSetNeedsLayout: Bool {
        return flags.needsLayout
    }

    @objc public var hasSetNeedsDisplay: Bool {
        return flags.needsDisplay
    }

    @objc public var hasChanges: Bool {
        return flags.hasChanges
    }

    @objc public func clearChanges() {
        flags = TKRPendingStateFlags()
    }

    // MARK: Applying

    // __shouldSetNeedsDisplay: asked for, or opaque / background colour (CGColorEqualToColor) differ from the layer's.
    private func shouldSetNeedsDisplay(_ layer: CALayer) -> Bool {
        return flags.needsDisplay
            || (flags.setOpaque && storedOpaque != layer.isOpaque)
            || (flags.setBackgroundColor && storedBackgroundColor != layer.backgroundColor)
    }

    // ASPendingStateApplyMetricsToLayer: a frame wins over bounds and position (not on synchronous views, which set
    // their frame directly).
    private func applyMetrics(to layer: CALayer) {
        if flags.setFrame {
            let metrics = TKRMath.boundsAndPosition(forFrame: frame, origin: layer.bounds.origin, anchorPoint: layer.anchorPoint)
            layer.bounds = metrics.bounds
            layer.position = metrics.position
        } else {
            if flags.setBounds {
                layer.bounds = bounds
            }
            if flags.setPosition {
                layer.position = position
            }
        }
    }

    @objc(applyToLayer:)
    public func apply(to layer: CALayer) {
        let flags = self.flags

        if shouldSetNeedsDisplay(layer) {
            layer.setNeedsDisplay()
        }
        if flags.setAnchorPoint {
            layer.anchorPoint = anchorPoint
        }
        if flags.setZPosition {
            layer.zPosition = zPosition
        }
        if flags.setTransform {
            layer.transform = transform
        }
        if flags.setSublayerTransform {
            layer.sublayerTransform = sublayerTransform
        }
        if flags.setClipsToBounds {
            layer.masksToBounds = clipsToBounds
        }
        if flags.setBackgroundColor {
            layer.backgroundColor = storedBackgroundColor
        }
        if flags.setOpaque {
            layer.isOpaque = storedOpaque
        }
        if flags.setHidden {
            layer.isHidden = storedHidden
        }
        if flags.setAlpha {
            layer.opacity = Float(alpha)
        }
        if flags.setCornerRadius {
            layer.cornerRadius = cornerRadius
        }
        if flags.setContentMode {
            asdkSetContentsGravity(layer, asdkContentsGravity(fromContentMode: contentMode))
        }
        if flags.setShadowColor {
            layer.shadowColor = storedShadowColor
        }
        if flags.setShadowOpacity {
            layer.shadowOpacity = Float(shadowOpacity)
        }
        if flags.setShadowOffset {
            layer.shadowOffset = shadowOffset
        }
        if flags.setShadowRadius {
            layer.shadowRadius = shadowRadius
        }
        if flags.setBorderWidth {
            layer.borderWidth = borderWidth
        }
        if flags.setBorderColor {
            layer.borderColor = storedBorderColor
        }
        if flags.setAllowsGroupOpacity {
            layer.allowsGroupOpacity = allowsGroupOpacity
        }
        if flags.setAllowsEdgeAntialiasing {
            layer.allowsEdgeAntialiasing = allowsEdgeAntialiasing
        }
        if flags.setAsyncTransactionContainer {
            layer.asdkIsAsyncTransactionContainer = storedAsyncTransactionContainer
        }
        if flags.setOpaque {
            assert(layer.isOpaque == storedOpaque, tlkLit("t73i4tgn3sv3q2nbwir6kyfnbyalqqla5yki6ewwbjulg"))
        }

        applyMetrics(to: layer)

        if flags.setContents {
            layer.contents = storedContents
        }
        if flags.setContentsScale {
            layer.contentsScale = contentsScale
        }
        if flags.setRasterizationScale {
            layer.rasterizationScale = rasterizationScale
        }
        if flags.setContentsGravity {
            asdkSetContentsGravity(layer, storedContentsGravity)
        }
        if flags.setContentsRect {
            layer.contentsRect = contentsRect
        }
        if flags.setContentsCenter {
            layer.contentsCenter = contentsCenter
        }
        if flags.needsLayout {
            layer.setNeedsLayout()
        }
        if flags.layoutIfNeeded {
            layer.layoutIfNeeded()
        }
    }

    // The view's own setters where UIKit has them (not layer.*), so a property set before the view loaded lands the
    // same way as one set in -didLoad.
    @objc(applyToView:withSpecialPropertiesHandling:)
    public func apply(to view: UIView, specialPropertiesHandling: Bool) {
        let layer = view.layer
        let flags = self.flags

        if shouldSetNeedsDisplay(layer) {
            view.setNeedsDisplay()
        }
        if flags.setAnchorPoint {
            layer.anchorPoint = anchorPoint
        }
        if flags.setPosition {
            layer.position = position
        }
        if flags.setZPosition {
            layer.zPosition = zPosition
        }
        if flags.setBounds {
            view.bounds = bounds
        }
        if flags.setTransform {
            layer.transform = transform
        }
        if flags.setSublayerTransform {
            layer.sublayerTransform = sublayerTransform
        }
        if flags.setClipsToBounds {
            view.clipsToBounds = clipsToBounds
        }
        if flags.setBackgroundColor {
            if specialPropertiesHandling {
                // Certain nodes need the view's own background colour setter.
                view.backgroundColor = storedBackgroundColor.map { UIColor(cgColor: $0) }
            } else {
                // The UIView bridge reads the background colour from the layer.
                layer.backgroundColor = storedBackgroundColor
            }
        }
        if flags.setTintColor {
            view.tintColor = tintColor
        }
        if flags.setOpaque {
            layer.isOpaque = storedOpaque
        }
        if flags.setHidden {
            view.isHidden = storedHidden
        }
        if flags.setAlpha {
            view.alpha = alpha
        }
        if flags.setCornerRadius {
            layer.cornerRadius = cornerRadius
        }
        if flags.setContentMode {
            view.contentMode = contentMode
        }
        if flags.setUserInteractionEnabled {
            view.isUserInteractionEnabled = storedUserInteractionEnabled
        }
        if flags.setExclusiveTouch {
            view.isExclusiveTouch = storedExclusiveTouch
        }
        if flags.setShadowColor {
            layer.shadowColor = storedShadowColor
        }
        if flags.setShadowOpacity {
            layer.shadowOpacity = Float(shadowOpacity)
        }
        if flags.setShadowOffset {
            layer.shadowOffset = shadowOffset
        }
        if flags.setShadowRadius {
            layer.shadowRadius = shadowRadius
        }
        if flags.setBorderWidth {
            layer.borderWidth = borderWidth
        }
        if flags.setBorderColor {
            layer.borderColor = storedBorderColor
        }
        if flags.setAutoresizingMask {
            view.autoresizingMask = autoresizingMask
        }
        if flags.setAllowsGroupOpacity {
            layer.allowsGroupOpacity = allowsGroupOpacity
        }
        if flags.setAllowsEdgeAntialiasing {
            layer.allowsEdgeAntialiasing = allowsEdgeAntialiasing
        }
        if flags.setAsyncTransactionContainer {
            view.asdkIsAsyncTransactionContainer = storedAsyncTransactionContainer
        }
        if flags.setOpaque {
            assert(layer.isOpaque == storedOpaque, tlkLit("t73i4tgn3sv3q2nbwir6kyfnbyalqqla5yki6ewwbjulg"))
        }
        if flags.setAccessibilityCustomActions {
            view.accessibilityCustomActions = storedAccessibilityCustomActions
        }
        if flags.setIsAccessibilityElement {
            view.isAccessibilityElement = storedIsAccessibilityElement
        }
        if flags.setAccessibilityLabel {
            view.accessibilityLabel = storedAccessibilityLabel
        }
        if flags.setAccessibilityHint {
            view.accessibilityHint = storedAccessibilityHint
        }
        if flags.setAccessibilityValue {
            view.accessibilityValue = storedAccessibilityValue
        }
        if flags.setAccessibilityAttributedLabel {
            view.accessibilityAttributedLabel = storedAccessibilityAttributedLabel
        }
        if flags.setAccessibilityAttributedHint {
            view.accessibilityAttributedHint = storedAccessibilityAttributedHint
        }
        if flags.setAccessibilityAttributedValue {
            view.accessibilityAttributedValue = storedAccessibilityAttributedValue
        }
        if flags.setAccessibilityTraits {
            view.accessibilityTraits = storedAccessibilityTraits
        }
        if flags.setAccessibilityFrame {
            view.accessibilityFrame = storedAccessibilityFrame
        }
        if flags.setAccessibilityElementsHidden {
            view.accessibilityElementsHidden = storedAccessibilityElementsHidden
        }
        if flags.setAccessibilityViewIsModal {
            view.accessibilityViewIsModal = storedAccessibilityViewIsModal
        }
        if flags.setAccessibilityIdentifier {
            view.accessibilityIdentifier = accessibilityIdentifier
        }

        if flags.setFrame && specialPropertiesHandling {
            // Frame is defined without the transform here (the stock diverged from CALayer on purpose).
            view.frame = frame
        } else {
            applyMetrics(to: layer)
        }

        if flags.setContents {
            layer.contents = storedContents
        }
        if flags.setContentsGravity {
            asdkSetContentsGravity(layer, storedContentsGravity)
        }
        if flags.setContentsRect {
            layer.contentsRect = contentsRect
        }
        if flags.setContentsCenter {
            layer.contentsCenter = contentsCenter
        }
        if flags.setContentsScale {
            layer.contentsScale = contentsScale
        }
        if flags.setRasterizationScale {
            layer.rasterizationScale = rasterizationScale
        }
        if flags.needsLayout {
            view.setNeedsLayout()
        }
        if flags.layoutIfNeeded {
            view.layoutIfNeeded()
        }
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
