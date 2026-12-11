import Foundation
import UIKit
import QuartzCore
import ObjectiveC
import TKRenderMath

// AsyncDisplayKit in Swift (OD-352, group 13): TKDisplayNode itself. Ported method by method from the last
// Objective-C++ of the framework — Source/TKDisplayNode.mm, TKDisplayNode+UIViewBridge.mm, TKDisplayNode+Layout.mm,
// TKDisplayNode+AsyncDisplay.mm and the ivars of ASDisplayNodeInternal.h at telenok-uniq2 3b0db125de (stock:
// submodules/AsyncDisplayKit/Source at telenok-main 591d0d8f40). The API the app's Swift sees is the one the headers
// gave it (same names, same Objective-C selectors); the selectors Swift/Core sends to a node (the display view and
// layer, the pending-state controller, the recursive display queue, the accessibility collector) stay as they were.
//
// Where the Swift port differs from the Objective-C, by necessity:
// - +initialize filled each class's flags into a dynamically added -_staticInitialize; here they are computed on the
//   first init of each class and cached (same values).
// - "implements -drawRect:… / +displayWithParameters:… / -drawParametersForAsyncLayer:" was -respondsToSelector:; the
//   base class has to declare them for Swift subclasses to override, so it is "a subclass overrides it".
// - +load called ASInitializeFrameworkMainThread; Swift has no +load, so the first node initialized on the main
//   thread does (UIKit's layer defaults are read there; before that they fall back to Info.plist, as the stock's).
// - -dealloc's ivar walk could not see Swift stored properties, so the view and the layer are handed to the
//   main-thread queue explicitly (the walk still runs for subclasses' ivars).

private struct ASDisplayNodeFlags {
    // public properties
    var viewEverHadAGestureRecognizerAttached = false
    var layerBacked = false
    var displaysAsynchronously = false
    var displaySuspended = false

    // Wrapped view handling: the contents of a layer backing a UIImageView (or a custom view without -drawRect:) are
    // neither cleared nor redisplayed (see TKDisplayNode.mm@591d0d8f40's comments on these flags).
    var canClearContentsOfLayer = false
    var canCallSetNeedsDisplayOfLayer = false

    var implementsDrawRect = false
    var implementsImageDisplay = false
    var implementsDrawParameters = false

    // internal state
    var isEnteringHierarchy = false
    var isExitingHierarchy = false
    var isInHierarchy = false
    // VISIBILITY_NOTIFICATIONS_DISABLED_BITS = 4
    var visibilityNotificationsDisabled: UInt8 = 0
    var isDeallocating = false
}

/// 2^4 - 1: the most nested "begin disabling hierarchy notifications" the 4-bit field holds.
let asdkMaxVisibilityNotificationsDisabled: UInt8 = (1 << 4) - 1

private struct ASDKNodeClassInfo {
    var implementsDrawRect: Bool
    var implementsImageDisplay: Bool
    var implementsDrawParameters: Bool
    var methodOverrides: TKDisplayNodeMethodOverrides
}

private final class ASDKNodeClassInfoCache: @unchecked Sendable {
    let lock = NSLock()
    var infos: [ObjectIdentifier: ASDKNodeClassInfo] = [:]
}

private let asdkNodeClassInfoCache = ASDKNodeClassInfoCache()

private let asdkDrawRectSelector = NSSelectorFromString("drawRect:withParameters:isCancelled:isRasterizing:")
private let asdkDisplayWithParametersSelector = NSSelectorFromString("displayWithParameters:isCancelled:")
private let asdkDrawParametersSelector = NSSelectorFromString(tlkLit("x7wywvn2zh42uynq4yu6o4u2cql5su3kuaj2maggdv762"))

private func asdkNodeSubclassOverrides(_ cls: AnyClass, _ selector: Selector) -> Bool {
    return asdkSubclassOverridesSelector(TKDisplayNode.self, cls, selector).boolValue
}

/// GetASDisplayNodeFlags + GetASDisplayNodeMethodOverrides (TKDisplayNode.mm@591d0d8f40), once per class.
private func asdkNodeClassInfo(_ cls: AnyClass) -> ASDKNodeClassInfo {
    let key = ObjectIdentifier(cls)
    asdkNodeClassInfoCache.lock.lock()
    if let info = asdkNodeClassInfoCache.infos[key] {
        asdkNodeClassInfoCache.lock.unlock()
        return info
    }
    asdkNodeClassInfoCache.lock.unlock()

    var overrides: TKDisplayNodeMethodOverrides = []
    // Handling touches
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("bjleoiyxkuremjcbl4s556xhp37of6uoqptdu"))) {
        overrides.insert(.touchesBegan)
    }
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("bjleoiyxkureslsqlmx556xhp37of6uoqptdu"))) {
        overrides.insert(.touchesMoved)
    }
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("5g3zbej5ugnxxjiglqrshpn4vtzitksn4k6ca77kvlta"))) {
        overrides.insert(.touchesCancelled)
    }
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("bjleoiyxkurecl2clmx556xhp37of6uoqptdu"))) {
        overrides.insert(.touchesEnded)
    }
    // Responder chain
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("dvmfyaq2km7gsjdak44zp6o4n7s5py4frh3xe"))) {
        overrides.insert(.canBecomeFirstResponder)
    }
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("hxplyzw2w7qatxmj2l2nq7ddq7iwgm2l"))) {
        overrides.insert(.becomeFirstResponder)
    }
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("dvmfyeq2im4ggl3ak44zp6o4n7s5py4frh3xe"))) {
        overrides.insert(.canResignFirstResponder)
    }
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("fxpkyygqxtqatxmj2l2nq7ddq7iwgm2l"))) {
        overrides.insert(.resignFirstResponder)
    }
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("aoxtqataxmexy4lx3nunzmwq4m"))) {
        overrides.insert(.isFirstResponder)
    }
    // Layout related methods
    if asdkNodeSubclassOverrides(cls, NSSelectorFromString(tlkLit("nbkxihledspjcwzdwmo4aefcdzd4t5z2vjsq"))) {
        overrides.insert(.calcSizeThatFits)
    }

    let info = ASDKNodeClassInfo(
        implementsDrawRect: asdkSubclassOverridesClassSelector(TKDisplayNode.self, cls, asdkDrawRectSelector).boolValue,
        implementsImageDisplay: asdkSubclassOverridesClassSelector(TKDisplayNode.self, cls, asdkDisplayWithParametersSelector).boolValue,
        implementsDrawParameters: asdkNodeSubclassOverrides(cls, asdkDrawParametersSelector),
        methodOverrides: overrides
    )
    asdkNodeClassInfoCache.lock.lock()
    asdkNodeClassInfoCache.infos[key] = info
    asdkNodeClassInfoCache.lock.unlock()
    return info
}

/// ASDisplayNodeNeedsSpecialPropertiesHandling: for nodes wrapping a UIKit view, frame and background color go to the
/// view, not only to its layer.
private func asdkNeedsSpecialPropertiesHandling(_ isSynchronous: Bool, _ isLayerBacked: Bool) -> Bool {
    return isSynchronous && !isLayerBacked
}

private let asdkDefaultDrawRectIMP: IMP? = UIView.instanceMethod(for: #selector(UIView.draw(_:)))

private var asdkLayerDelegateAssociationKey: UInt8 = 0

@objc(TKDisplayNode)
open class TKDisplayNode: NSObject, TKLocking {
    // MARK: Ivars (ASDisplayNodeInternal.h, TKDisplayNode.h, TKDisplayNode+FrameworkPrivate.h)

    /// TKDisplayNode.h's public `_displayNodeContext`.
    public var _displayNodeContext: UnsafeMutableRawPointer?

    let instanceLock = TKRRecursiveMutex()
    private let atomics = TKRNodeAtomics()

    // Accessibility collection (Swift/Core/ASDisplayViewAccessibility.swift), main thread only: the opt-out.
    private var _accessibilityUsesViewElements = false

    private var _pendingViewState: TKRPendingState?

    private var _view: UIView?
    private var _layer: CALayer?

    private var _flags = ASDisplayNodeFlags()

    private weak var _supernode: TKDisplayNode?
    private var _subnodes: [TKDisplayNode]?
    // Set this to nil whenever you modify _subnodes
    private var _cachedSubnodes: [TKDisplayNode]?

    // This is the desired contentsScale, not the scale at which the layer's contents should be displayed
    private var _contentsScaleForDisplay: CGFloat = 0.0
    private var _methodOverrides: TKDisplayNodeMethodOverrides = []

    private var _hitTestSlop: UIEdgeInsets = .zero

    // Measurement
    private var _calculatedDisplayNodeLayout = TKRDisplayNodeLayout()
    private var _pendingDisplayNodeLayout = TKRDisplayNodeLayout()
    /// Incremented on -setNeedsLayout / -invalidateCalculatedLayout. Starts at 1. Read and written under the lock.
    private var _layoutVersion: UInt = 0

    // View Loading
    private var _viewBlock: TKDisplayNodeViewBlock?
    private var _layerBlock: TKDisplayNodeLayerBlock?
    private var _onDidLoadBlocks: [TKDisplayNodeDidLoadBlock]?
    private var _viewClass: AnyClass = TKRDisplayView.self
    private var _layerClass: AnyClass = TKRDisplayLayer.self

    // Corner Radius support
    private var _cornerRadius: CGFloat = 0.0

    // Accessibility support
    private var _isAccessibilityElement = false
    private var _accessibilityLabel: String?
    private var _accessibilityAttributedLabel: NSAttributedString?
    private var _accessibilityHint: String?
    private var _accessibilityAttributedHint: NSAttributedString?
    private var _accessibilityValue: String?
    private var _accessibilityAttributedValue: NSAttributedString?
    private var _accessibilityTraits: UIAccessibilityTraits = []
    private var _accessibilityFrame: CGRect = .zero
    private var _accessibilityElementsHidden = false
    private var _accessibilityViewIsModal = false
    private var _accessibilityIdentifier: String?
    private var _isAccessibilityContainer = false

    // Safe Area support
    private var _fallbackSafeAreaInsets: UIEdgeInsets = .zero

    // TKDisplayNode+FrameworkPrivate.h
    private var _isInDisplayState = false
    private var _hierarchyState: TKHierarchyState = []
    private var _threadSafeBounds: CGRect = .zero

    // MARK: Class hooks

    /// The view class of a node not given a view block (TKDisplayNode+FrameworkPrivate.h).
    @objc open class func viewClass() -> AnyClass {
        return TKRDisplayView.self
    }

    @objc open class func layerClass() -> AnyClass {
        return TKRDisplayLayer.self
    }

    // MARK: - Lifecycle

    private func initializeInstance() {
        if Thread.isMainThread {
            asdkInitializeFrameworkMainThread()
        }

        let info = asdkNodeClassInfo(type(of: self))
        _flags.displaysAsynchronously = true
        _flags.implementsDrawRect = info.implementsDrawRect
        _flags.implementsImageDisplay = info.implementsImageDisplay
        _flags.implementsDrawParameters = info.implementsDrawParameters
        _methodOverrides = info.methodOverrides

        _viewClass = type(of: self).viewClass()
        _layerClass = type(of: self).layerClass()
        let isSynchronous = !(_viewClass is TKRDisplayView.Type) || !(_layerClass is TKRDisplayLayer.Type)
        atomics.synchronous = isSynchronous

        _contentsScaleForDisplay = asdkScreenScale()

        _layoutVersion = 1

        _flags.canClearContentsOfLayer = true
        _flags.canCallSetNeedsDisplayOfLayer = true

        _fallbackSafeAreaInsets = .zero
    }

    public override init() {
        super.init()
        initializeInstance()
    }

    /// The stock's designated -initWithViewBlock:didLoadBlock: ([self init], then the blocks).
    public init(viewBlock: @escaping TKDisplayNodeViewBlock, didLoad didLoadBlock: TKDisplayNodeDidLoadBlock?) {
        super.init()
        initializeInstance()

        setViewBlock(viewBlock)
        if let didLoadBlock {
            onDidLoad(didLoadBlock)
        }
    }

    public convenience init(viewBlock: @escaping TKDisplayNodeViewBlock) {
        self.init(viewBlock: viewBlock, didLoad: nil)
    }

    // MARK: TKLocking (ASSynthesizeLockingMethodsWithMutex)

    @objc open func lock() {
        instanceLock.lock()
    }

    @objc open func unlock() {
        instanceLock.unlock()
    }

    @objc(tryLock) open func tryLock() -> Bool {
        return instanceLock.tryLock()
    }

    @objc(setViewBlock:) open func setViewBlock(_ viewBlock: @escaping TKDisplayNodeViewBlock) {
        assert(!self.isNodeLoaded)

        _viewBlock = viewBlock
        atomics.synchronous = true
    }

    @objc(setLayerBlock:) open func setLayerBlock(_ layerBlock: @escaping TKDisplayNodeLayerBlock) {
        assert(!self.isNodeLoaded)

        _layerBlock = layerBlock
        _flags.layerBacked = true
        atomics.synchronous = true
    }

    /// The bits Swift/Core's display view reads (TKDisplayNodeMethodOverrides).
    @objc(methodOverrides) func asdkMethodOverrides() -> UInt {
        return _methodOverrides.rawValue
    }

    @objc(onDidLoad:) open func onDidLoad(_ body: @escaping TKDisplayNodeDidLoadBlock) {
        instanceLock.lock()

        if _layer != nil {
            instanceLock.unlock()
            body(self)
            return
        } else if _onDidLoadBlocks == nil {
            _onDidLoadBlocks = [body]
        } else {
            _onDidLoadBlocks?.append(body)
        }
        instanceLock.unlock()
    }

    deinit {
        _flags.isDeallocating = true

        lockedAsyncLayer?.asdkAsyncDelegate = nil
        _view?.asyncdisplaykit_node = nil
        _layer?.asyncdisplaykit_node = nil

        // Remove any subnodes so they lose their connection to the now deallocated parent. Subnodes do not retain
        // their supernode, but may legitimately outlive it.
        for subnode in _subnodes ?? [] {
            subnode.setSupernode(nil)
        }

        if !Thread.isMainThread {
            var view: AnyObject? = _view
            _view = nil
            asdkHandOffToMainThreadDeallocation(&view)
            var layer: AnyObject? = _layer
            _layer = nil
            asdkHandOffToMainThreadDeallocation(&layer)
        }
        self.asdkScheduleIvarsForMainThreadDeallocation()

        setSupernode(nil)
    }

    // MARK: - Loading

    private func lockedShouldLoadViewOrLayer() -> Bool {
        return !_flags.isDeallocating
    }

    private func lockedViewToLoad() -> UIView {
        var view: UIView
        var initializedWithCustomView = false
        if let viewBlock = _viewBlock {
            initializedWithCustomView = true
            view = viewBlock()
            assert(!(view is TKRDisplayView), tlkLit("s5dfcdvfzzwi3sb4npic3uel4gzyamd44sdbjgktibpownhokwjyjxahbbciwmoe2ppkr43anvrduet5zrufbjdj"))
            _viewBlock = nil
            _viewClass = type(of: view)
        } else {
            view = (_viewClass as! UIView.Type).init()
        }

        // Special handling of wrapping UIKit components
        if atomics.synchronous {
            // UIImageView layers. More details on the flags
            if _viewClass is UIImageView.Type {
                _flags.canClearContentsOfLayer = false
                _flags.canCallSetNeedsDisplayOfLayer = false
            }

            if initializedWithCustomView {
                if type(of: view).instanceMethod(for: #selector(UIView.draw(_:))) != asdkDefaultDrawRectIMP {
                } else {
                    _flags.canClearContentsOfLayer = false
                    _flags.canCallSetNeedsDisplayOfLayer = false
                }
            }

            // UIActivityIndicator
            if _viewClass is UIActivityIndicatorView.Type || _viewClass is UIVisualEffectView.Type {
                self.isOpaque = false
            }

            // CAEAGLLayer
            if let eaglLayerClass = NSClassFromString("CAEAGLLayer"), type(of: view.layer).isSubclass(of: eaglLayerClass) {
                _flags.canClearContentsOfLayer = false
            }
        }

        return view
    }

    private func lockedLayerToLoad() -> CALayer {
        assert(_flags.layerBacked, tlkLit("ugwjf5anx47pefzw65xjpcwrzjmt3i74nlgyo6qf3c5xcs4kyq4ruqupk4pdop3zrx7le"))

        let layer: CALayer
        if let layerBlock = _layerBlock {
            layer = layerBlock()
            assert(!(layer is TKRDisplayLayer), tlkLit("hzdd2bs4ebibii5ukdfnepggist46f4o3bbtu3atrpy3zmwr7lsxjmfpps63t6m2lffgk6kmstp5qj2r65nvnfzvzagq"))
            _layerBlock = nil
            _layerClass = type(of: layer)
        } else {
            layer = (_layerClass as! CALayer.Type).init()
        }

        return layer
    }

    private func lockedLoadViewOrLayer() {
        if _flags.layerBacked {
            let layer = lockedLayerToLoad()
            _layer = layer
            // CALayer's .delegate is documented weak but is assign; a weak proxy avoids a dangling pointer when the
            // layer outlives the node. The proxy is not a CALayerDelegate by type, so it is reinterpreted, as the
            // stock's cast.
            let instance = TKRWeakProxy.asdkWeakProxy(target: self)
            layer.delegate = unsafeBitCast(instance as AnyObject, to: (any CALayerDelegate).self)
            objc_setAssociatedObject(layer, &asdkLayerDelegateAssociationKey, instance, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        } else {
            let view = lockedViewToLoad()
            _view = view
            view.asyncdisplaykit_node = self
            _layer = view.layer
        }
        _layer?.asyncdisplaykit_node = self

        lockedAsyncLayer?.asdkAsyncDelegate = self
    }

    private func didLoadInternal() {
        assert(Thread.isMainThread)

        self.didLoad()

        instanceLock.lock()
        let onDidLoadBlocks = _onDidLoadBlocks
        _onDidLoadBlocks = nil
        instanceLock.unlock()

        for block in onDidLoadBlocks ?? [] {
            block(self)
        }
    }

    /// Called on the main thread right after the view or layer loads (TKDisplayNode+Subclasses.h).
    @objc open func didLoad() {
    }

    @objc open var isNodeLoaded: Bool {
        @objc(isNodeLoaded) get {
            if Thread.isMainThread {
                // The view and layer are created and destroyed on main only, so main can read without the lock.
                return _layer != nil
            } else {
                instanceLock.lock()
                defer { instanceLock.unlock() }
                return _layer != nil
            }
        }
    }

    // MARK: - Misc Setter / Getter

    @objc open var view: UIView {
        @objc(view) get {
            instanceLock.lock()

            assert(!_flags.layerBacked, tlkLit("62vyq6tsjswtnr2bmiihgbzwgl362m3shv2htt42xibch6gm4yw3clfjsp7xmr33oh353uoc"))
            if _flags.layerBacked {
                instanceLock.unlock()
                return asdkNullReference(UIView.self)
            }

            if let view = _view {
                instanceLock.unlock()
                return view
            }

            if !lockedShouldLoadViewOrLayer() {
                instanceLock.unlock()
                return asdkNullReference(UIView.self)
            }

            // Loading a view needs to happen on the main thread
            assert(Thread.isMainThread)
            lockedLoadViewOrLayer()

            if _pendingViewState?.hasSetNeedsLayout == true {
                // Need to unlock before calling setNeedsLayout to avoid deadlocks.
                instanceLock.unlock()
                self.internalSetNeedsLayout()
                instanceLock.lock()
            }

            lockedApplyPendingStateToViewOrLayer()

            // The following methods should not be called with a lock
            instanceLock.unlock()

            // No need for the lock as accessing the subviews or layers are always happening on main
            addSubnodeViewsAndLayers()

            // A subclass hook should never be called with a lock
            didLoadInternal()

            return _view ?? asdkNullReference(UIView.self)
        }
    }

    @objc open var layer: CALayer {
        @objc(layer) get {
            instanceLock.lock()
            if let layer = _layer {
                instanceLock.unlock()
                return layer
            }

            if !lockedShouldLoadViewOrLayer() {
                instanceLock.unlock()
                return asdkNullReference(CALayer.self)
            }

            // Loading a layer needs to happen on the main thread
            assert(Thread.isMainThread)
            lockedLoadViewOrLayer()
            let layer = _layer

            if _pendingViewState?.hasSetNeedsLayout == true {
                // Need to unlock before calling setNeedsLayout to avoid deadlocks.
                instanceLock.unlock()
                self.internalSetNeedsLayout()
                instanceLock.lock()
            }

            lockedApplyPendingStateToViewOrLayer()

            // The following methods should not be called with a lock
            instanceLock.unlock()

            addSubnodeViewsAndLayers()

            didLoadInternal()

            return layer ?? asdkNullReference(CALayer.self)
        }
    }

    /// The _TKDisplayLayer backing the node, if any; does not create the layer.
    var asyncLayer: TKRDisplayLayer? {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        return lockedAsyncLayer
    }

    private var lockedAsyncLayer: TKRDisplayLayer? {
        return _layer as? TKRDisplayLayer
    }

    @objc open var isSynchronous: Bool {
        @objc(isSynchronous) get {
            return atomics.synchronous
        }
    }

    @objc open var isLayerBacked: Bool {
        @objc(isLayerBacked) get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _flags.layerBacked
        }
        @objc(setLayerBacked:) set {
            assert(!newValue || self.supportsLayerBacking, "Node \(self) does not support layer backing.")

            instanceLock.lock()
            defer { instanceLock.unlock() }
            if _flags.layerBacked == newValue {
                return
            }

            if _layer != nil {
                assertionFailure(tlkLit("rqnjzantrh6q3633weso3qlo62vxhqru4wwe2hvyipgiidj655snfngxtibhpwj3orqjlwtynqlal6hv5toze5y"))
                return
            }

            _flags.layerBacked = newValue
        }
    }

    @objc open var supportsLayerBacking: Bool {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        return !atomics.synchronous && !_flags.viewEverHadAGestureRecognizerAttached && _viewClass == TKRDisplayView.self && _layerClass == TKRDisplayLayer.self
    }

    @objc open var threadSafeBounds: CGRect {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _threadSafeBounds
        }
        @objc(setThreadSafeBounds:) set {
            instanceLock.lock()
            _threadSafeBounds = newValue
            instanceLock.unlock()
        }
    }

    @objc func nodeViewDidAddGestureRecognizer() {
        instanceLock.lock()
        _flags.viewEverHadAGestureRecognizerAttached = true
        instanceLock.unlock()
    }

    open var fallbackSafeAreaInsets: UIEdgeInsets {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _fallbackSafeAreaInsets
        }
        set {
            var needsManualUpdate = false
            instanceLock.lock()
            if newValue == _fallbackSafeAreaInsets {
                instanceLock.unlock()
                return
            }
            _fallbackSafeAreaInsets = newValue
            // !AS_AT_LEAST_IOS11 is false on every supported iOS.
            needsManualUpdate = _flags.layerBacked
            instanceLock.unlock()

            if needsManualUpdate {
                self.safeAreaInsetsDidChange()
            }
        }
    }

    func fallbackUpdateSafeAreaOnChildren() {
        let insets = self.safeAreaInsets
        let bounds = self.bounds

        for child in self.subnodes ?? [] {
            if !child.isLayerBacked {
                // View-backed nodes already know what their safe area is.
                continue
            }

            let childFrame = child.frame
            let childInsets = UIEdgeInsets(
                top: TKRMath.foundationMax(insets.top - (childFrame.minY - bounds.minY), 0),
                left: TKRMath.foundationMax(insets.left - (childFrame.minX - bounds.minX), 0),
                bottom: TKRMath.foundationMax(insets.bottom - (bounds.maxY - childFrame.maxY), 0),
                right: TKRMath.foundationMax(insets.right - (bounds.maxX - childFrame.maxX), 0)
            )

            child.fallbackSafeAreaInsets = childInsets
        }
    }

    // MARK: - UIResponder

    /// HANDLE_NODE_RESPONDER_METHOD: a wrapped UIKit view answers itself; an _TKDisplayView subclass that overrides
    /// the method answers through it; else _TKDisplayView's superclass (UIView) answers.
    private func handleResponderMethod(_ selector: Selector, viewMethod: (UIView) -> Bool, displayViewSuper: (TKRDisplayView) -> Bool) -> Bool {
        assert(Thread.isMainThread)
        guard let view = _view else {
            return false
        }
        if atomics.synchronous {
            return viewMethod(view)
        } else {
            if asdkSubclassOverridesSelector(TKRDisplayView.self, _viewClass, selector).boolValue {
                return viewMethod(view)
            } else if let displayView = view as? TKRDisplayView {
                return displayViewSuper(displayView)
            } else {
                return viewMethod(view)
            }
        }
    }

    private func internalCanBecomeFirstResponder() -> Bool {
        if _view == nil {
            // By default we return NO if not view is created yet
            return false
        }
        return handleResponderMethod(#selector(getter: UIResponder.canBecomeFirstResponder), viewMethod: { $0.canBecomeFirstResponder }, displayViewSuper: { $0.asdkSuperCanBecomeFirstResponder() })
    }

    private func internalBecomeFirstResponder() -> Bool {
        // Note: This implicitly loads the view if it hasn't been loaded yet.
        _ = self.view

        if !self.canBecomeFirstResponder() {
            return false
        }

        return handleResponderMethod(#selector(UIResponder.becomeFirstResponder), viewMethod: { $0.becomeFirstResponder() }, displayViewSuper: { $0.asdkSuperBecomeFirstResponder() })
    }

    private func internalCanResignFirstResponder() -> Bool {
        if _view == nil {
            // By default we return YES if no view is created yet
            return true
        }
        return handleResponderMethod(#selector(getter: UIResponder.canResignFirstResponder), viewMethod: { $0.canResignFirstResponder }, displayViewSuper: { $0.asdkSuperCanResignFirstResponder() })
    }

    private func internalResignFirstResponder() -> Bool {
        // Note: This implicitly loads the view if it hasn't been loaded yet.
        _ = self.view

        if !self.canResignFirstResponder() {
            return false
        }

        return handleResponderMethod(#selector(UIResponder.resignFirstResponder), viewMethod: { $0.resignFirstResponder() }, displayViewSuper: { $0.asdkSuperResignFirstResponder() })
    }

    private func internalIsFirstResponder() -> Bool {
        if _view == nil {
            // If no view is created yet we can just return NO as it's unlikely it's the first responder
            return false
        }
        return handleResponderMethod(#selector(getter: UIResponder.isFirstResponder), viewMethod: { $0.isFirstResponder }, displayViewSuper: { $0.asdkSuperIsFirstResponder() })
    }

    @objc(canBecomeFirstResponder) open func canBecomeFirstResponder() -> Bool {
        assert(Thread.isMainThread)
        return internalCanBecomeFirstResponder()
    }

    @objc(canResignFirstResponder) open func canResignFirstResponder() -> Bool {
        assert(Thread.isMainThread)
        return internalCanResignFirstResponder()
    }

    @objc(isFirstResponder) open func isFirstResponder() -> Bool {
        assert(Thread.isMainThread)
        return internalIsFirstResponder()
    }

    @discardableResult
    @objc(becomeFirstResponder) open func becomeFirstResponder() -> Bool {
        assert(Thread.isMainThread)
        return internalBecomeFirstResponder()
    }

    @discardableResult
    @objc(resignFirstResponder) open func resignFirstResponder() -> Bool {
        assert(Thread.isMainThread)
        return internalResignFirstResponder()
    }

    @objc(canPerformAction:withSender:) open func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        assert(Thread.isMainThread)
        return !self.isLayerBacked && self.view.canPerformAction(action, withSender: sender)
    }

    // MARK: - Layout

    /// -__setNeedsLayout: invoked before -setNeedsLayout reaches the view.
    private func internalSetNeedsLayout() {
        self.invalidateCalculatedLayout()
    }

    @objc(k779e81fa) open func invalidateCalculatedLayout() {
        instanceLock.lock()
        _layoutVersion &+= 1
        instanceLock.unlock()
    }

    /// -__layout: the display layer's -layoutSublayers.
    @objc(__layout) func internalLayout() {
        var loaded = false
        do {
            instanceLock.lock()
            loaded = _layer != nil
            let bounds = _threadSafeBounds

            if bounds == .zero {
                // Layout on a zero-bounds view often ends in negative sizes after margins.
                instanceLock.unlock()
                return
            }

            // Confirms the measurement is up to date (updating it if needed) and applies it.
            instanceLock.unlock()
            self._u_measureNodeWithBoundsIfNecessary(bounds)
        }

        // Per API contract, `-layout` is called only if the node is loaded.
        if loaded {
            asdkPerformBlockOnMainThread {
                self.layout()
            }
        }

        fallbackUpdateSafeAreaOnChildren()
    }

    // MARK: Calculation

    @objc(calculateSizeThatFits:) open func calculateSizeThatFits(_ constrainedSize: CGSize) -> CGSize {
        return TKRMath.sizeValidForSize(constrainedSize) ? constrainedSize : .zero
    }

    /// Called on the main thread to lay out subnodes; the node is loaded (TKDisplayNode+Subclasses.h).
    @objc open func layout() {
        assert(Thread.isMainThread)
    }

    // MARK: - Display

    @objc open var displaysAsynchronously: Bool {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return lockedDisplaysAsynchronously()
        }
        @objc(setDisplaysAsynchronously:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }

            // Can't do this for synchronous nodes (using layers that are not _TKDisplayLayer and so we can't control
            // display prevention/cancel)
            if atomics.synchronous {
                return
            }

            if _flags.displaysAsynchronously == newValue {
                return
            }

            _flags.displaysAsynchronously = newValue

            lockedAsyncLayer?.displaysAsynchronously = newValue
        }
    }

    /// Core implementation of -displaysAsynchronously (TKDisplayNode+FrameworkPrivate.h).
    public func _locked_displaysAsynchronously() -> Bool {
        return !atomics.synchronous && _flags.displaysAsynchronously
    }

    private func lockedDisplaysAsynchronously() -> Bool {
        return _locked_displaysAsynchronously()
    }

    @objc open func displayImmediately() {
        assert(Thread.isMainThread)
        assert(!atomics.synchronous, tlkLit("rkegn3ldfzc74juk4tillu65kg3fi2emvnyaq67mp4maeej5ujrlqeuhaijr5ey5w3oemmgwau4lzeeg"))

        self.asyncLayer?.displayImmediately()
    }

    /// -__setNeedsDisplay: after -setNeedsDisplay reaches the view, a node in its display state that draws itself is
    /// scheduled for a recursive display.
    private func internalSetNeedsDisplay() {
        var shouldScheduleForDisplay = false
        instanceLock.lock()
        let nowDisplay = _isInDisplayState
        // FIXME (stock): this should not need to recursively display.
        if _layer != nil && !atomics.synchronous && nowDisplay && implementsDisplay() {
            shouldScheduleForDisplay = true
        }
        instanceLock.unlock()

        if shouldScheduleForDisplay {
            // Main run loop, weak, one node per turn, -_recursivelyTriggerDisplayAndBlock:NO (as the stock).
            asdkDisplayNodeEnqueueForRecursiveDisplay(self)
        }
    }

    /// Whether the node runs through the display process.
    func implementsDisplay() -> Bool {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        return _flags.implementsDrawRect || _flags.implementsImageDisplay
    }

    /// Whether setNeedsDisplay on the layer keeps its contents (see the canCallSetNeedsDisplayOfLayer flag).
    func canCallSetNeedsDisplayOfLayer() -> Bool {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        return _flags.canCallSetNeedsDisplayOfLayer
    }

    @objc(_recursivelyTriggerDisplayAndBlock:) func recursivelyTriggerDisplay(andBlock shouldBlock: Bool) {
        assert(Thread.isMainThread)

        let layer = self.layer
        // -layoutIfNeeded is recursive and walks up to superlayers, so it runs outside the recursion below. If our
        // own layer is not dirty, layout has run on this subtree before.
        if layer.needsLayout() {
            layer.layoutIfNeeded()
        }
        asdkRecursivelyTriggerDisplay(for: layer, shouldBlock: shouldBlock)
    }

    @objc(recursivelyEnsureDisplaySynchronously:) open func recursivelyEnsureDisplaySynchronously(_ synchronously: Bool) {
        recursivelyTriggerDisplay(andBlock: synchronously)
    }

    @objc(setNeedsDisplayAtScale:) open func setNeedsDisplayAtScale(_ contentsScale: CGFloat) {
        instanceLock.lock()
        if contentsScale == _contentsScaleForDisplay {
            instanceLock.unlock()
            return
        }
        _contentsScaleForDisplay = contentsScale
        instanceLock.unlock()

        self.setNeedsDisplay()
    }

    /// The only rounding the app uses is the layer's own .cornerRadius (stock ASCornerRoundingTypeDefaultSlowCALayer).
    func updateCornerRadius(_ newCornerRadius: CGFloat) {
        instanceLock.lock()
        let oldCornerRadius = _cornerRadius
        _cornerRadius = newCornerRadius
        instanceLock.unlock()

        asdkPerformBlockOnMainThread {
            if oldCornerRadius != newCornerRadius {
                self.layerCornerRadius = newCornerRadius
            }
        }
    }

    @objc open var displaySuspended: Bool {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _flags.displaySuspended
        }
        @objc(setDisplaySuspended:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }

            // Can't do this for synchronous nodes
            if atomics.synchronous || _flags.displaySuspended == newValue {
                return
            }

            _flags.displaySuspended = newValue

            lockedAsyncLayer?.displaySuspended = newValue
        }
    }

    /// Wrapped views' layers keep their contents on hide when set (TKDisplayNode.h).
    @objc open var disableClearContentsOnHide: Bool = false

    // MARK: <CALayerDelegate>

    /// Only the delegate of a layer-backed node's layer (through ASWeakProxy); UIView does this for views.
    @objc(actionForLayer:forKey:) func asdkAction(for layer: CALayer, forKey event: String) -> CAAction? {
        if event == kCAOnOrderIn {
            self.__enterHierarchy()
        } else if event == kCAOnOrderOut {
            self.__exitHierarchy()
        }

        assert(_flags.layerBacked, tlkLit("ix3hinlahr2p3aeft7t7djfd66d2wkbnoplp2sp6b4kr53r33gia37v23bzyq6wmi3dv2o5vcyggzcsrdj3jywnqftarhaxksu"))
        return NSNull()
    }

    // MARK: - Converting to and from the Node's Coordinate System

    private func transformToAncestor(_ ancestor: TKDisplayNode?) -> CATransform3D {
        var transform = CATransform3DIdentity
        var currentNode: TKDisplayNode? = self
        while let node = currentNode, node.supernode != nil {
            if node === ancestor {
                return transform
            }

            let anchorPoint = node.anchorPoint
            let bounds = node.bounds
            let position = node.position
            let origin = CGPoint(x: position.x - bounds.size.width * anchorPoint.x,
                                 y: position.y - bounds.size.height * anchorPoint.y)

            transform = CATransform3DTranslate(transform, origin.x, origin.y, 0)
            transform = CATransform3DTranslate(transform, -bounds.origin.x, -bounds.origin.y, 0)
            currentNode = node.supernode
        }
        return transform
    }

    private static func transformFromReference(_ referenceNode: TKDisplayNode, toTarget targetNode: TKDisplayNode) -> CATransform3D {
        let ancestor = asdkDisplayNodeFindClosestCommonAncestor(referenceNode, targetNode) as? TKDisplayNode

        // Transform into global (away from reference coordinate space)
        let transformToGlobal = referenceNode.transformToAncestor(ancestor)

        // Transform into local (via inverse transform from target to ancestor)
        let transformToLocal = CATransform3DInvert(targetNode.transformToAncestor(ancestor))

        return CATransform3DConcat(transformToGlobal, transformToLocal)
    }

    private func ultimateParent() -> TKDisplayNode {
        return asdkDisplayNodeUltimateParent(ofNode: self) as! TKDisplayNode
    }

    @objc(convertPoint:fromNode:) open func convert(_ point: CGPoint, from node: TKDisplayNode?) -> CGPoint {
        // node == nil: UIView-style, from the window if there is one, else the point as is.
        if node == nil && self.isNodeLoaded {
            let layer = self.layer
            if let window = asdkFindWindow(ofLayer: layer) {
                return layer.convert(point, from: window.layer)
            } else {
                return point
            }
        }

        let referenceNode = node ?? ultimateParent()
        let nodeTransform = TKDisplayNode.transformFromReference(referenceNode, toTarget: self)
        let flattenedTransform = CATransform3DGetAffineTransform(nodeTransform)
        return point.applying(flattenedTransform)
    }

    @objc(convertPoint:toNode:) open func convert(_ point: CGPoint, to node: TKDisplayNode?) -> CGPoint {
        if node == nil && self.isNodeLoaded {
            let layer = self.layer
            if let window = asdkFindWindow(ofLayer: layer) {
                return layer.convert(point, to: window.layer)
            } else {
                return point
            }
        }

        let targetNode = node ?? ultimateParent()
        let nodeTransform = TKDisplayNode.transformFromReference(self, toTarget: targetNode)
        let flattenedTransform = CATransform3DGetAffineTransform(nodeTransform)
        return point.applying(flattenedTransform)
    }

    @objc(convertRect:fromNode:) open func convert(_ rect: CGRect, from node: TKDisplayNode?) -> CGRect {
        if node == nil && self.isNodeLoaded {
            let layer = self.layer
            if let window = asdkFindWindow(ofLayer: layer) {
                return layer.convert(rect, from: window.layer)
            } else {
                return rect
            }
        }

        let referenceNode = node ?? ultimateParent()
        let nodeTransform = TKDisplayNode.transformFromReference(referenceNode, toTarget: self)
        let flattenedTransform = CATransform3DGetAffineTransform(nodeTransform)
        return rect.applying(flattenedTransform)
    }

    @objc(convertRect:toNode:) open func convert(_ rect: CGRect, to node: TKDisplayNode?) -> CGRect {
        if node == nil && self.isNodeLoaded {
            let layer = self.layer
            if let window = asdkFindWindow(ofLayer: layer) {
                return layer.convert(rect, to: window.layer)
            } else {
                return rect
            }
        }

        let targetNode = node ?? ultimateParent()
        let nodeTransform = TKDisplayNode.transformFromReference(self, toTarget: targetNode)
        let flattenedTransform = CATransform3DGetAffineTransform(nodeTransform)
        return rect.applying(flattenedTransform)
    }

    // MARK: - Managing the Node Hierarchy

    private static func shouldDisableNotificationsForMovingBetweenParents(_ from: TKDisplayNode?, _ to: TKDisplayNode?) -> Bool {
        guard let from, let to else {
            return false
        }
        if from.isSynchronous {
            return false
        }
        if to.isSynchronous {
            return false
        }
        if from.isInHierarchy != to.isInHierarchy {
            return false
        }
        return true
    }

    /// Incremented value of i if i is not NSNotFound.
    private static func incrementIfFound(_ i: Int) -> Int {
        return i == NSNotFound ? NSNotFound : i + 1
    }

    /// Whether the view API can be used between a node and its subnode.
    private static func canUseViewAPI(_ node: TKDisplayNode, _ subnode: TKDisplayNode) -> Bool {
        return !subnode.isLayerBacked && !node.isLayerBacked
    }

    // NOTE: This method must be dealloc-safe (should not retain self).
    @objc open var supernode: TKDisplayNode? {
        @objc(supernode) get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _supernode
        }
    }

    @objc(_setSupernode:) func setSupernode(_ newSupernode: TKDisplayNode?) {
        var supernodeDidChange = false
        var oldSupernode: TKDisplayNode?
        instanceLock.lock()
        if _supernode !== newSupernode {
            // Access supernode properties outside of lock to avoid remote chance of deadlock.
            oldSupernode = _supernode
            _supernode = newSupernode
            supernodeDidChange = true
        }
        instanceLock.unlock()

        if supernodeDidChange {
            // Hierarchy state
            let stateToEnterOrExit = newSupernode?.hierarchyState ?? oldSupernode?.hierarchyState ?? []
            if let newSupernode {
                if newSupernode.isNodeLoaded {
                    // Trigger the subnode to load its layer, which will create its view if it needs one.
                    _ = self.layer
                }

                self.enterHierarchyState(stateToEnterOrExit)
            } else {
                // We exit the hierarchy when our view/layer does so.
                self.exitHierarchyState(stateToEnterOrExit)
            }
        }
    }

    @objc open var subnodes: [TKDisplayNode]? {
        @objc(subnodes) get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            if _cachedSubnodes == nil {
                _cachedSubnodes = _subnodes
            }
            return _cachedSubnodes ?? []
        }
    }

    /// Central helper every add, insert or replace ends in; thread affinity, lock not held.
    /// - viewSublayerIndex / sublayerIndex: the index in layer.sublayers at which to insert the view or layer.
    private func insertSubnode(_ subnode: TKDisplayNode, atSubnodeIndex subnodeIndex: Int, sublayerIndex: Int, andRemoveSubnode oldSubnode: TKDisplayNode?) {
        if subnode === self {
            assertionFailure(tlkLit("rov5yxhhdvxd64vkghatevwg6oe5zxz2lxne3jzsncyjk7v2dudgipcij7jn4ywily5keck33i"))
            return
        }

        if subnodeIndex == NSNotFound {
            assertionFailure(tlkLit("3prxacwk7kvwounoz3lccdrgvphlfvgkehsgxg22swzrakyufswllmw5v4cklkimf7y5gazpko62xvi"))
            return
        }

        if self.isLayerBacked && !subnode.isLayerBacked {
            assertionFailure("Cannot add a view-backed node as a subnode of a layer-backed node. Supernode: \(self), subnode: \(subnode)")
            return
        }

        instanceLock.lock()
        let subnodesCount = _subnodes?.count ?? 0
        instanceLock.unlock()
        if subnodeIndex > subnodesCount || subnodeIndex < 0 {
            assertionFailure("Cannot insert a subnode at index \(subnodeIndex). Count is \(subnodesCount)")
            return
        }

        // Disable appearance methods during move between supernodes, but make sure we restore their state after.
        let oldParent = subnode.supernode
        let disableNotifications = TKDisplayNode.shouldDisableNotificationsForMovingBetweenParents(oldParent, self)
        if disableNotifications {
            subnode.__incrementVisibilityNotificationsDisabled()
        }

        subnode._removeFromSupernode()
        oldSubnode?._removeFromSupernode()

        instanceLock.lock()
        if _subnodes == nil {
            _subnodes = []
        }
        _subnodes?.insert(subnode, at: subnodeIndex)
        _cachedSubnodes = nil
        instanceLock.unlock()

        // This call will apply our .hierarchyState to the new subnode.
        subnode.setSupernode(self)

        if self.isNodeLoaded {
            // If the node is loaded insert the subview/sublayer now.
            insertSubnodeSubviewOrSublayer(subnode, at: sublayerIndex)
        } // Otherwise we will insert subview/sublayer when we get loaded

        if disableNotifications {
            subnode.__decrementVisibilityNotificationsDisabled()
        }
    }

    /// Inserts the view or layer of the subnode at the index in _view.subviews / _layer.sublayers.
    private func insertSubnodeSubviewOrSublayer(_ subnode: TKDisplayNode, at idx: Int) {
        assert(Thread.isMainThread)
        assert(idx != NSNotFound, tlkLit("3prxacwk7kvwounoz3lccdrgvphlfvgkehsgxg22swzrakyufswllmw5v4cklkimf7y5gazpko62xvi"))
        if idx == NSNotFound {
            return
        }

        // If we can use view API, do. Due to an Apple bug, -insertSubview:atIndex: actually wants a LAYER index,
        // which we pass in.
        if TKDisplayNode.canUseViewAPI(self, subnode) {
            _view?.insertSubview(subnode.view, at: idx)
        } else {
            _layer?.insertSublayer(subnode.layer, at: UInt32(truncatingIfNeeded: idx))
        }
    }

    @objc(addSubnode:) open func addSubnode(_ subnode: TKDisplayNode) {
        self._addSubnode(subnode)
    }

    @objc(_addSubnode:) func _addSubnode(_ subnode: TKDisplayNode) {
        // Don't add if it's already a subnode
        let oldParent = subnode.supernode
        if subnode === self || oldParent === self {
            return
        }

        instanceLock.lock()
        let subnodesIndex = _subnodes?.count ?? 0
        let sublayersIndex = _layer?.sublayers?.count ?? 0
        instanceLock.unlock()

        insertSubnode(subnode, atSubnodeIndex: subnodesIndex, sublayerIndex: sublayersIndex, andRemoveSubnode: nil)
    }

    private func addSubnodeViewsAndLayers() {
        assert(Thread.isMainThread)

        for node in self.subnodes ?? [] {
            addSubnodeSubviewOrSublayer(node)
        }
    }

    private func addSubnodeSubviewOrSublayer(_ subnode: TKDisplayNode) {
        assert(Thread.isMainThread)

        // Due to a bug in Apple's framework the layer index is used to insert a subview, so the count of the
        // sublayers adds the subnode at the end.
        let idx = _layer?.sublayers?.count ?? 0 // No locking is needed as it's main thread only
        insertSubnodeSubviewOrSublayer(subnode, at: idx)
    }

    /// Index of an object by identity, NSNotFound if absent (-indexOfObjectIdenticalTo:).
    private static func indexIdentical<T: AnyObject>(_ array: [T]?, _ object: T?) -> Int {
        guard let array, let object else {
            return NSNotFound
        }
        return array.firstIndex(where: { $0 === object }) ?? NSNotFound
    }

    @objc(insertSubnode:belowSubnode:) open func insertSubnode(_ subnode: TKDisplayNode, belowSubnode below: TKDisplayNode) {
        if below.supernode !== self {
            assertionFailure(tlkLit("hn3zyvorowrk2m2n7tuavbgkqh4d4tvadjykfwxs2pxn5jokhy7gcb3tggkia"))
            return
        }

        var belowSubnodeIndex: Int
        var belowSublayerIndex = NSNotFound
        instanceLock.lock()
        belowSubnodeIndex = TKDisplayNode.indexIdentical(_subnodes, below)

        if let layer = _layer {
            belowSublayerIndex = TKDisplayNode.indexIdentical(layer.sublayers, below.layer)
            assert(belowSublayerIndex != NSNotFound, tlkLit("hpezxn3ut4yljmhfwi3kzsnefijjirlspiflvm37u23eu5ufm5qy46y2naap7qigtigjv65avdl2jdx3rou54mph6zkgzlq5d7mczwerzs2wn66xplzbdsp7mbjdxgrwkhj7nwiwte"))
            if belowSublayerIndex == NSNotFound {
                instanceLock.unlock()
                return
            }
        }

        // If the subnode is already in the subnodes array / sublayers and it's before the below node, removing it to
        // insert it will mess up our calculation
        if subnode.supernode === self {
            let currentIndexInSubnodes = TKDisplayNode.indexIdentical(_subnodes, subnode)
            if currentIndexInSubnodes < belowSubnodeIndex {
                belowSubnodeIndex -= 1
            }
            if let layer = _layer {
                let currentIndexInSublayers = TKDisplayNode.indexIdentical(layer.sublayers, subnode.layer)
                if currentIndexInSublayers < belowSublayerIndex {
                    belowSublayerIndex -= 1
                }
            }
        }
        instanceLock.unlock()

        insertSubnode(subnode, atSubnodeIndex: belowSubnodeIndex, sublayerIndex: belowSublayerIndex, andRemoveSubnode: nil)
    }

    @objc(insertSubnode:aboveSubnode:) open func insertSubnode(_ subnode: TKDisplayNode, aboveSubnode above: TKDisplayNode) {
        if above.supernode !== self {
            assertionFailure(tlkLit("hn3zyvorowrk2m2n7tuavbgkql7t2v5sdjykfwxs2pxn5jokhy7gcb3tggkia"))
            return
        }

        var aboveSubnodeIndex: Int
        var aboveSublayerIndex = NSNotFound
        instanceLock.lock()
        aboveSubnodeIndex = TKDisplayNode.indexIdentical(_subnodes, above)

        if let layer = _layer {
            aboveSublayerIndex = TKDisplayNode.indexIdentical(layer.sublayers, above.layer)
            assert(aboveSublayerIndex != NSNotFound, tlkLit("6xlycbb5vsm7enjnt4ua2bivmhmac3pxggvn4rqd2ueitehgp5w4mhrg7uyxury5hfuwcz33tdyzo2hbiundqweq4gb3ygroi4dxtmtzzb6wcox4tbrvqijwraa5e4kxopqjbbi"))
            if aboveSublayerIndex == NSNotFound {
                instanceLock.unlock()
                return
            }
        }

        // If the subnode is already in the subnodes array / sublayers and it's before the above node, removing it
        // to insert it will mess up our calculation
        if subnode.supernode === self {
            let currentIndexInSubnodes = TKDisplayNode.indexIdentical(_subnodes, subnode)
            if currentIndexInSubnodes <= aboveSubnodeIndex {
                aboveSubnodeIndex -= 1
            }
            if let layer = _layer {
                let currentIndexInSublayers = TKDisplayNode.indexIdentical(layer.sublayers, subnode.layer)
                if currentIndexInSublayers <= aboveSublayerIndex {
                    aboveSublayerIndex -= 1
                }
            }
        }
        instanceLock.unlock()

        insertSubnode(subnode, atSubnodeIndex: TKDisplayNode.incrementIfFound(aboveSubnodeIndex), sublayerIndex: TKDisplayNode.incrementIfFound(aboveSublayerIndex), andRemoveSubnode: nil)
    }

    @objc(insertSubnode:atIndex:) open func insertSubnode(_ subnode: TKDisplayNode, at idx: Int) {
        var sublayerIndex = NSNotFound
        instanceLock.lock()
        let subnodesCount = _subnodes?.count ?? 0
        if idx > subnodesCount || idx < 0 {
            instanceLock.unlock()
            assertionFailure("Cannot insert a subnode at index \(idx). Count is \(subnodesCount)")
            return
        }

        // Account for potentially having other subviews
        if _layer != nil && idx == 0 {
            sublayerIndex = 0
        } else if let layer = _layer {
            let positionInRelationTo: TKDisplayNode? = (subnodesCount > 0 && idx > 0) ? _subnodes?[idx - 1] : nil
            if let positionInRelationTo {
                sublayerIndex = TKDisplayNode.incrementIfFound(TKDisplayNode.indexIdentical(layer.sublayers, positionInRelationTo.layer))
            }
        }
        instanceLock.unlock()

        insertSubnode(subnode, atSubnodeIndex: idx, sublayerIndex: sublayerIndex, andRemoveSubnode: nil)
    }

    private func removeSubnode(_ subnode: TKDisplayNode) {
        // The supernode is only compared by value, never messaged: this runs while tearing down, maybe in -dealloc.
        if subnode.supernode !== self {
            return
        }

        instanceLock.lock()
        _subnodes?.removeAll(where: { $0 === subnode })
        _cachedSubnodes = nil
        instanceLock.unlock()

        subnode.setSupernode(nil)
    }

    @objc open func removeFromSupernode() {
        self._removeFromSupernode()
    }

    @objc(_removeFromSupernode) func _removeFromSupernode() {
        instanceLock.lock()
        weak let supernode = _supernode
        weak let view = _view
        weak let layer = _layer
        instanceLock.unlock()

        removeFromSupernode(supernode, view: view, layer: layer)
    }

    @objc(_removeFromSupernodeIfEqualTo:) func _removeFromSupernodeIfEqual(to supernode: TKDisplayNode?) {
        instanceLock.lock()

        // Only remove if supernode is still the expected supernode
        if _supernode !== supernode {
            instanceLock.unlock()
            return
        }

        weak let view = _view
        weak let layer = _layer
        instanceLock.unlock()

        removeFromSupernode(supernode, view: view, layer: layer)
    }

    private func removeFromSupernode(_ supernode: TKDisplayNode?, view: UIView?, layer: CALayer?) {
        // Continue even if supernode is nil to ensure view/layer are removed from hierarchy. The supernode lets go of
        // us before the view leaves (_TKDisplayView clears our supernode in willMoveToSuperview:nil); this may drop
        // the last strong reference.
        supernode?.removeSubnode(self)

        if let view {
            view.removeFromSuperview()
        } else if let layer {
            layer.removeFromSuperlayer()
        }
    }

    // MARK: - Visibility API

    func __visibilityNotificationsDisabled() -> Bool {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        return _flags.visibilityNotificationsDisabled > 0
    }

    func __selfOrParentHasVisibilityNotificationsDisabled() -> Bool {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        return _hierarchyState.contains(.transitioningSupernodes)
    }

    func __incrementVisibilityNotificationsDisabled() {
        instanceLock.lock()
        assert(_flags.visibilityNotificationsDisabled < asdkMaxVisibilityNotificationsDisabled, tlkLit("lx6cinjeon275c6l2xzl7oxg5le2wozeollpohppjymrh3rh2sdurkfgyv3i6ygtb7ceco52bmoslaczabzjuhn5epivrjw66i"))
        if _flags.visibilityNotificationsDisabled < asdkMaxVisibilityNotificationsDisabled {
            _flags.visibilityNotificationsDisabled += 1
        }
        let visibilityNotificationsDisabled = _flags.visibilityNotificationsDisabled == 1
        instanceLock.unlock()

        if visibilityNotificationsDisabled {
            // Must have just transitioned from 0 to 1. Notify all subnodes that we are in a disabled state.
            self.enterHierarchyState(.transitioningSupernodes)
        }
    }

    func __decrementVisibilityNotificationsDisabled() {
        instanceLock.lock()
        assert(_flags.visibilityNotificationsDisabled > 0, tlkLit("jbkxmwlfkcnyaxicx4fmakv6l5b653j27fxq"))
        if _flags.visibilityNotificationsDisabled > 0 {
            _flags.visibilityNotificationsDisabled -= 1
        }
        let visibilityNotificationsDisabled = _flags.visibilityNotificationsDisabled == 0
        instanceLock.unlock()

        if visibilityNotificationsDisabled {
            // Must have just transitioned from 1 to 0. Notify all subnodes that we are no longer in a disabled state.
            self.exitHierarchyState(.transitioningSupernodes)
        }
    }

    // MARK: - Hierarchy State

    @objc open var isInHierarchy: Bool {
        @objc(isInHierarchy) get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _flags.isInHierarchy
        }
    }

    @objc(__enterHierarchy) open func __enterHierarchy() {
        assert(Thread.isMainThread)
        assert(!_flags.isEnteringHierarchy, tlkLit("vwujz6aevffpgnbnwzu5nfwrr4lcdkxgh7mzwykt2h5fo4m5q4xr4u5mlmpwkmderlz3q"))

        // Locked across the checks so each property access does not lock on its own.
        instanceLock.lock()

        if !_flags.isInHierarchy && _flags.visibilityNotificationsDisabled == 0 && !__selfOrParentHasVisibilityNotificationsDisabled() {
            _flags.isEnteringHierarchy = true
            _flags.isInHierarchy = true

            // -willEnterHierarchy and the subnodes' entering run without the lock: overrides may walk the tree.
            instanceLock.unlock()
            self.willEnterHierarchy()
            for subnode in self.subnodes ?? [] {
                subnode.__enterHierarchy()
            }
            instanceLock.lock()

            _flags.isEnteringHierarchy = false

            // If we don't have contents finished drawing by the time we are on screen, ask for them now.
            if self.contents == nil && implementsDisplay() {
                self.layer.setNeedsDisplay()
            }
        }

        instanceLock.unlock()

        self.didEnterHierarchy()
    }

    @objc(__exitHierarchy) open func __exitHierarchy() {
        assert(Thread.isMainThread)
        assert(!_flags.isExitingHierarchy, tlkLit("5tobn3de5upwy5mfpzxrvi5o2zcndi7s6hdzdyh26zmmdankcnqiyqmiske6mos44tsa"))

        instanceLock.lock()

        if _flags.isInHierarchy && _flags.visibilityNotificationsDisabled == 0 && !__selfOrParentHasVisibilityNotificationsDisabled() {
            _flags.isExitingHierarchy = true
            _flags.isInHierarchy = false

            instanceLock.unlock()
            self.didExitHierarchy()
            for subnode in self.subnodes ?? [] {
                subnode.__exitHierarchy()
            }
            instanceLock.lock()

            _flags.isExitingHierarchy = false
        }

        instanceLock.unlock()
    }

    public func enterHierarchyState(_ hierarchyState: TKHierarchyState) {
        if hierarchyState.isEmpty {
            return // No-op with a 0-bitfield argument, so don't bother recursing.
        }

        asdkDisplayNodePerformBlockOnEveryNode(nil, self, false, { node in
            let node = node as! TKDisplayNode
            node.hierarchyState = node.hierarchyState.union(hierarchyState)
        })
    }

    public func exitHierarchyState(_ hierarchyState: TKHierarchyState) {
        if hierarchyState.isEmpty {
            return
        }
        asdkDisplayNodePerformBlockOnEveryNode(nil, self, false, { node in
            let node = node as! TKDisplayNode
            node.hierarchyState = node.hierarchyState.subtracting(hierarchyState)
        })
    }

    public var hierarchyState: TKHierarchyState {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _hierarchyState
        }
        set {
            instanceLock.lock()
            _hierarchyState = newValue
            instanceLock.unlock()
        }
    }

    /// Called on the main thread before the node enters a window (TKDisplayNode+Subclasses.h). A node in a window is
    /// in its display state (stock: interfaceState = ASInterfaceStateInHierarchy; nothing is range-managed).
    @objc open func willEnterHierarchy() {
        assert(Thread.isMainThread)
        assert(_flags.isEnteringHierarchy, tlkLit("gt57haapt3zi657jzcop3rvizt6i6ilvtfq46vrk2o7u3ebtdrdaxa53hmnjsyrbbpje52ezqt4wijrq5japyhj6zzg7rosjrddfjdm37bopvj2lwfk5ns6hqgczkumc62odhazuj4mteuoppycmnrrnumgui6fckbu63pi"))
        assert(!_flags.isExitingHierarchy, tlkLit("vpwbdmm44rrq6slnrs7u4zzsfffjky6xmbkzikxh4a6iieqfctz5obwlyflnmtvyg7ritvd5whh5s522koeorruy7qofpmgrixeahpw3xpkudszpgi5pyqedfizcthjoxial4fqdl6t3i"))

        instanceLock.lock()
        _isInDisplayState = true
        instanceLock.unlock()
    }

    @objc open func didEnterHierarchy() {
        assert(Thread.isMainThread)
        assert(!_flags.isEnteringHierarchy, tlkLit("hittdo3belzq6ev3bt3pibkccaoz2jkczvhaar6btwwhbv5rnuovbbuckie2itctofohd5uqsnsrnnnizffl3ifowxhpa2cb5pkicw6shvvfcbzshpabzbv23p3fylweb6ieqeai6g7jjufwqeeywhncatihl2qizjybg"))
        assert(!_flags.isExitingHierarchy, tlkLit("vpwbdmm44rrq6slnrs7u4zzsfffjky6xmbkzikxh4a6iieqfctz5obwlyflnmtvyg7ritvd5whh5s522koeorruy7qofpmgrixeahpw3xpkudszpgi5pyqedfizcthjoxial4fqdl6t3i"))
    }

    /// Leaving the window leaves the display state (stock: interfaceState = ASInterfaceStateNone, the not
    /// range-managed branch): a node that draws itself cancels its display and drops its contents on the next run
    /// loop turn unless it came back by then.
    @objc open func didExitHierarchy() {
        assert(Thread.isMainThread)
        assert(_flags.isExitingHierarchy, tlkLit("t3e7hhtlhf7mo62fzjg2ygtboyubn5bex5hkxwha2gzgfkh5rhakrczfpvx2hdvzdsu7pqyinmnuast46umlf4dtv6efcddse5ymin2ybf6z3c6v3adjz52mcrwsbyt7drqx3fhrzar36hnq4nqso6nywh7rcuibjhqa"))
        assert(!_flags.isEnteringHierarchy, tlkLit("vpwbdmm44rrq6slnrs7u4zzsfffjky6xmbkzikxh4a6iieqfctz5obwlyflnmtvyg7ritvd5whh5s522koeorruy7qofpmgrixeahpw3xpkudszpgi5pyqedfizcthjoxial4fqdl6t3i"))

        instanceLock.lock()
        if !_isInDisplayState {
            instanceLock.unlock()
            return
        }
        _isInDisplayState = false
        instanceLock.unlock()

        if implementsDisplay() && !self.disableClearContentsOnHide {
            self.asyncLayer?.cancelAsyncDisplay()
            DispatchQueue.main.async {
                self.instanceLock.lock()
                let isInDisplayState = self._isInDisplayState
                self.instanceLock.unlock()
                if !isInDisplayState {
                    self.clearContents()
                }
            }
        }
    }

    @objc open func clearContents() {
        assert(Thread.isMainThread)

        instanceLock.lock()
        if _flags.canClearContentsOfLayer {
            // No-op if these haven't been created yet, as that guarantees they don't have contents to release.
            _layer?.contents = nil
        }
        instanceLock.unlock()
    }

    // MARK: - Gesture Recognizing

    @objc(touchesBegan:withEvent:) open func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Subclass hook
    }

    @objc(touchesMoved:withEvent:) open func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Subclass hook
    }

    @objc(touchesEnded:withEvent:) open func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        // Subclass hook
    }

    @objc(touchesCancelled:withEvent:) open func touchesCancelled(_ touches: Set<UITouch>?, with event: UIEvent?) {
        // Subclass hook
    }

    @objc(gestureRecognizerShouldBegin:) open func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        assert(Thread.isMainThread)

        // No locking needed as it's main thread only
        guard let view = _view else {
            return true
        }

        // If we reach the base implementation, forward up the view hierarchy.
        guard let superview = view.superview else {
            return false
        }
        return superview.gestureRecognizerShouldBegin(gestureRecognizer)
    }

    @objc(hitTest:withEvent:) open func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        assert(Thread.isMainThread)
        return _view?.hitTest(point, with: event)
    }

    @objc open var hitTestSlop: UIEdgeInsets {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _hitTestSlop
        }
        @objc(setHitTestSlop:) set {
            instanceLock.lock()
            _hitTestSlop = newValue
            instanceLock.unlock()
        }
    }

    @objc(pointInside:withEvent:) open func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        assert(Thread.isMainThread)
        let slop = self.hitTestSlop
        if let view = _view, slop == .zero {
            // Safer to use UIView's -pointInside:withEvent: if we can.
            return view.point(inside: point, with: event)
        } else {
            return self.bounds.inset(by: slop).contains(point)
        }
    }

    // MARK: - Pending View State

    /// ASDisplayNodeGetPendingState: the pending view state, created if needed.
    private var pendingState: TKRPendingState {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        if let result = _pendingViewState {
            return result
        }
        let result = TKRPendingState()
        _pendingViewState = result
        return result
    }

    private func lockedApplyPendingStateToViewOrLayer() {
        assert(Thread.isMainThread)

        // If no view/layer properties were set before the view/layer were created, _pendingViewState is nil and the
        // view/layer defaults are still valid.
        lockedApplyPendingViewState()

        if _flags.displaySuspended {
            lockedAsyncLayer?.displaySuspended = true
        }
        if !_flags.displaysAsynchronously {
            lockedAsyncLayer?.displaysAsynchronously = false
        }
    }

    @objc(applyPendingViewState) func applyPendingViewState() {
        assert(Thread.isMainThread)

        instanceLock.lock()
        if _pendingViewState?.hasSetNeedsLayout == true {
            // Need to unlock before calling setNeedsLayout to avoid deadlocks.
            instanceLock.unlock()
            self.internalSetNeedsLayout()
            instanceLock.lock()
        }

        lockedApplyPendingViewState()
        instanceLock.unlock()
    }

    private func lockedApplyPendingViewState() {
        assert(Thread.isMainThread)
        assert(_layer != nil, tlkLit("g5ptibsnorlry3fzkshmi5g5l3v4suw42fmc46qyz6yp5jgo7p2htyvbmkrkb447jygscyc2rll5amctwmee5fzyzbiq"))

        if _flags.layerBacked {
            if let layer = _layer {
                _pendingViewState?.apply(to: layer)
            }
        } else {
            let specialPropertiesHandling = asdkNeedsSpecialPropertiesHandling(atomics.synchronous, _flags.layerBacked)
            if let view = _view {
                _pendingViewState?.apply(to: view, specialPropertiesHandling: specialPropertiesHandling)
            }
        }

        _pendingViewState?.clearChanges()
    }

    // MARK: - Accessibility (TKDisplayNode+Beta.h)

    @objc open var isAccessibilityContainer: Bool {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _isAccessibilityContainer
        }
        @objc(setIsAccessibilityContainer:) set {
            instanceLock.lock()
            _isAccessibilityContainer = newValue
            instanceLock.unlock()
        }
    }

    @objc open var defaultAccessibilityLabel: String? {
        return nil
    }

    /// The node's own accessibility elements are its view's, sorted by the collector (main thread only).
    @objc open var accessibilityUsesViewElements: Bool {
        get {
            assert(Thread.isMainThread)
            return _accessibilityUsesViewElements
        }
        @objc(setAccessibilityUsesViewElements:) set {
            assert(Thread.isMainThread)
            _accessibilityUsesViewElements = newValue
        }
    }

    /// The default `accessibilityElements` of a node: the collector in Swift/Core/ASDisplayViewAccessibility.swift.
    /// Only the getter is the node's; the setter stays NSObject's.
    open override var accessibilityElements: [Any]? {
        get {
            return asdkDisplayNodeCollectAccessibilityElements(self) as? [Any]
        }
        set {
            super.accessibilityElements = newValue
        }
    }

    // MARK: - ASMeasurement (TKDisplayNode+Layout.mm)
    //
    // Every node sizes itself through -calculateSizeThatFits: and is framed by its owner, so what stays of the
    // stock's layout is the measurement cache, step for step: the pending and the calculated measurement, the layout
    // version and the "requested from above" escalation to the root.

    @objc(measure:) open func measure(_ constrainedSize: CGSize) -> CGSize {
        return layoutSizeThatFits(TKRSizeRange(min: .zero, max: constrainedSize))
    }

    /// -_layoutSizeThatFits: as Swift/Core's display view sends it: the ASSizeRange travels as a CGRect
    /// (min.width, min.height, max.width, max.height).
    @objc(_layoutSizeThatFits:) func asdkLayoutSizeThatFits(_ range: CGRect) -> CGSize {
        let sizeRange = TKRSizeRange(min: CGSize(width: range.origin.x, height: range.origin.y), max: CGSize(width: range.size.width, height: range.size.height))
        return layoutSizeThatFits(sizeRange)
    }

    func layoutSizeThatFits(_ constrainedSize: TKRSizeRange) -> CGSize {
        return layoutSizeThatFits(constrainedSize, parentSize: constrainedSize.max)
    }

    func layoutSizeThatFits(_ constrainedSize: TKRSizeRange, parentSize: CGSize) -> CGSize {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        let version = _layoutVersion
        if _calculatedDisplayNodeLayout.isValid(constrainedSize, parentSize, version) {
            return _calculatedDisplayNodeLayout.size
        } else if _pendingDisplayNodeLayout.isValid(constrainedSize, parentSize, version) {
            return _pendingDisplayNodeLayout.size
        } else {
            // Create a pending measurement for the layout pass
            let size = calculateSizeThatFitsRange(constrainedSize)
            _pendingDisplayNodeLayout = TKRDisplayNodeLayout(size: size, constrainedSize: constrainedSize, parentSize: parentSize, version: version)
            return size
        }
    }

    /// -calculateSizeThatFits: within the range, clamped and pixel-ceiled as the stock's ASLayout stored it.
    private func calculateSizeThatFitsRange(_ constrainedSize: TKRSizeRange) -> CGSize {
        let resolvedRange = TKRMath.resolvedForAutoStyle(constrainedSize)
        instanceLock.lock()
        defer { instanceLock.unlock() }
        let size = self.calculateSizeThatFits(resolvedRange.max)
        return TKRMath.measuredSize(resolvedRange, size, ceilPixel: asdkCeilPixelValue)
    }

    @objc open var calculatedSize: CGSize {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        if _pendingDisplayNodeLayout.isValid(_layoutVersion) {
            return _pendingDisplayNodeLayout.size
        }
        return _calculatedDisplayNodeLayout.size
    }

    // MARK: ASLayoutInternal

    /// Informs the root node that the intrinsic size of the receiver is no longer valid.
    public func _u_setNeedsLayoutFromAbove() {
        // Mark the node for layout in the next layout pass
        self.setNeedsLayout()

        instanceLock.lock()
        // Escalate to the root; entire tree must allow adjustments so the layout fits the new child.
        let supernode = _supernode
        instanceLock.unlock()

        if let supernode {
            // Threading model requires that we unlock before calling a method on our parent.
            supernode._u_setNeedsLayoutFromAbove()
        } else {
            // Let the root node method know that the size was invalidated
            self._rootNodeDidInvalidateSize()
        }
    }

    public func _rootNodeDidInvalidateSize() {
        instanceLock.lock()

        // We are the root node and need to re-flow the layout; at least one child needs a new size.
        let boundsSizeForLayout = asdkCeilSizeValues(self.bounds.size)

        // Figure out constrainedSize to use
        var constrainedSize = TKRSizeRange(exactSize: boundsSizeForLayout)
        if _pendingDisplayNodeLayout.hasLayout {
            constrainedSize = _pendingDisplayNodeLayout.constrainedSize
        } else if _calculatedDisplayNodeLayout.hasLayout {
            constrainedSize = _calculatedDisplayNodeLayout.constrainedSize
        }

        instanceLock.unlock()

        // Perform a measurement pass, adapting to the child's new size.
        let layoutSize = layoutSizeThatFits(constrainedSize)

        // Check if the measured size is different from our current bounds.
        if boundsSizeForLayout != layoutSize {
            // If so, inform our container we need an update.
            displayNodeDidInvalidateSize(newSize: layoutSize)
        }
    }

    /// The default: the node resizes itself to the new size, keeping its frame's origin.
    private func displayNodeDidInvalidateSize(newSize size: CGSize) {
        let oldBounds = self.bounds
        let oldSize = oldBounds.size
        let newSize = size

        if oldSize != newSize {
            self.bounds = CGRect(origin: oldBounds.origin, size: newSize)

            // Frame's origin must be preserved. Since it is computed from bounds size, anchorPoint and position,
            // position needs to be adjusted.
            let anchorPoint = self.anchorPoint
            let oldPosition = self.position
            let xDelta = (newSize.width - oldSize.width) * anchorPoint.x
            let yDelta = (newSize.height - oldSize.height) * anchorPoint.y
            self.position = CGPoint(x: oldPosition.x + xDelta, y: oldPosition.y + yDelta)
        }
    }

    public func _u_measureNodeWithBoundsIfNecessary(_ bounds: CGRect) {
        instanceLock.lock()
        defer { instanceLock.unlock() }

        let boundsSizeForLayout = asdkCeilSizeValues(bounds.size)

        // Prefer a newer and not yet applied _pendingDisplayNodeLayout over _calculatedDisplayNodeLayout. If there is
        // no such _pending, check if _calculated is valid to reuse (avoiding recalculation below).
        var pendingLayoutIsPreferred = false
        if _pendingDisplayNodeLayout.isValid(_layoutVersion) {
            let calculatedVersion = _calculatedDisplayNodeLayout.version
            let pendingVersion = _pendingDisplayNodeLayout.version
            if pendingVersion > calculatedVersion {
                pendingLayoutIsPreferred = true // Newer _pending
            } else if pendingVersion == calculatedVersion && !_pendingDisplayNodeLayout.constrainedSize.isEqual(to: _calculatedDisplayNodeLayout.constrainedSize) {
                pendingLayoutIsPreferred = true // _pending with a different constrained size
            }
        }
        let calculatedLayoutIsReusable = _calculatedDisplayNodeLayout.isValid(_layoutVersion)
            && (_calculatedDisplayNodeLayout.requestedLayoutFromAbove || _calculatedDisplayNodeLayout.size == boundsSizeForLayout)
        if !pendingLayoutIsPreferred && calculatedLayoutIsReusable {
            return
        }

        var nextLayout = _pendingDisplayNodeLayout

        // nextLayout was likely created by a call to -measure:, check if it is valid and can be applied. If our bounds
        // size is different than it, or invalid, recalculate.
        let pendingLayoutApplicable = nextLayout.hasLayout && nextLayout.isValid(_layoutVersion) && nextLayout.size == boundsSizeForLayout

        if !pendingLayoutApplicable {
            // Use the last known constrainedSize passed from a parent during layout (if never, use bounds).
            let version = _layoutVersion
            let constrainedSize = lockedConstrainedSizeForLayoutPass()
            let size = calculateSizeThatFitsRange(constrainedSize)
            nextLayout = TKRDisplayNodeLayout(size: size, constrainedSize: constrainedSize, parentSize: boundsSizeForLayout, version: version)
            // Now that the constrained size of pending layout might have been reused, the measurement is useless
            _pendingDisplayNodeLayout.clear()
        }

        // If our new measurement for self doesn't match current size, ask our parent to update it.
        if !nextLayout.requestedLayoutFromAbove && boundsSizeForLayout != nextLayout.size {
            // Remember that we already asked for this measurement so an app's different bounds don't loop asking.
            nextLayout.requestedLayoutFromAbove = true

            instanceLock.unlock()
            self._u_setNeedsLayoutFromAbove()
            instanceLock.lock()

            // _u_setNeedsLayoutFromAbove raised _layoutVersion; without this the measurement is invalid at once.
            nextLayout.version = _layoutVersion
        }

        // Apply nextLayout (the stock's ASLayoutTransition without automatic subnode management only set the
        // calculated layout).
        setCalculatedDisplayNodeLayout(nextLayout)
    }

    private func lockedConstrainedSizeForLayoutPass() -> TKRSizeRange {
        let boundsSizeForLayout = asdkCeilSizeValues(self.threadSafeBounds.size)

        // Checkout if constrained size of pending or calculated measurement can be used
        if _pendingDisplayNodeLayout.requestedLayoutFromAbove || _pendingDisplayNodeLayout.size == boundsSizeForLayout {
            // We assume the size from the last returned -measure: was applied so use the pending constrained size
            return _pendingDisplayNodeLayout.constrainedSize
        } else if _calculatedDisplayNodeLayout.hasLayout && (_calculatedDisplayNodeLayout.requestedLayoutFromAbove || _calculatedDisplayNodeLayout.size == boundsSizeForLayout) {
            // We assume the _calculatedDisplayNodeLayout is still valid and the frame is not different
            return _calculatedDisplayNodeLayout.constrainedSize
        } else {
            // Neither can be reused (a frame set manually that differs from the measured one, or -measure: never
            // called), so the current bounds is used.
            return TKRSizeRange(exactSize: boundsSizeForLayout)
        }
    }

    private func setCalculatedDisplayNodeLayout(_ displayNodeLayout: TKRDisplayNodeLayout) {
        instanceLock.lock()
        assert(displayNodeLayout.size.width >= 0.0)
        assert(displayNodeLayout.size.height >= 0.0)
        _calculatedDisplayNodeLayout = displayNodeLayout
        instanceLock.unlock()
    }

    // MARK: - Async display (TKDisplayNode+AsyncDisplay.mm)

    /// Draws `bounds` into the current context (TKDisplayNode.h). Not implemented by the base class: a subclass that
    /// overrides it is drawn with it.
    @objc(drawRect:withParameters:isCancelled:isRasterizing:)
    open class func draw(_ bounds: CGRect, withParameters parameters: Any?, isCancelled isCancelledBlock: () -> Bool, isRasterizing: Bool) {
    }

    /// The image to display (TKDisplayNode.h). Not implemented by the base class: a subclass that overrides it is
    /// displayed with it, without a graphics context.
    @objc(displayWithParameters:isCancelled:)
    open class func display(withParameters parameters: Any?, isCancelled isCancelledBlock: () -> Bool) -> UIImage? {
        return nil
    }

    /// The parameters drawing reads on the display queue (TKDisplayNode+Subclasses.h); a subclass that overrides it
    /// is asked on the main thread.
    @objc(drawParametersForAsyncLayer:)
    open func drawParameters(forAsyncLayer layer: TKRDisplayLayer) -> NSObjectProtocol? {
        return nil
    }

    private func asdkDrawParameters() -> NSObjectProtocol? {
        instanceLock.lock()
        let implementsDrawParameters = _flags.implementsDrawParameters
        instanceLock.unlock()

        if implementsDrawParameters, let asyncLayer = self.asyncLayer {
            return self.drawParameters(forAsyncLayer: asyncLayer)
        } else if implementsDrawParameters {
            // The stock messaged nil's layer: -drawParametersForAsyncLayer:nil.
            return self.drawParameters(forAsyncLayer: asdkNullReference(TKRDisplayLayer.self))
        } else {
            return nil
        }
    }

    private func displayBlock(asynchronous: Bool, isCancelledBlock: @escaping () -> Bool) -> (() -> AnyObject?)? {
        assert(Thread.isMainThread)

        instanceLock.lock()
        let flags = _flags

        let shouldCreateGraphicsContext = !flags.implementsImageDisplay
        let usesImageDisplay = flags.implementsImageDisplay
        let usesDrawRect = flags.implementsDrawRect

        if !usesImageDisplay && !usesDrawRect {
            instanceLock.unlock()
            return nil
        }

        let opaque = self.isOpaque
        let bounds = self.bounds
        let contentsScaleForDisplay = _contentsScaleForDisplay

        instanceLock.unlock()

        let drawParameters = asdkDrawParameters()

        if bounds.isEmpty && shouldCreateGraphicsContext {
            return nil
        }

        assert(contentsScaleForDisplay != 0.0, tlkLit("ijng4h35dgn4kxi7wqj4akv6bqj7z7jpwu5a"))

        return {
            if isCancelledBlock() {
                return nil
            }

            var image: UIImage?
            // The stock's block messaged self.class, so the node stays alive while it draws.
            let nodeClass = type(of: self)
            let workWithContext: () -> Void = {
                let currentContext = UIGraphicsGetCurrentContext()

                if shouldCreateGraphicsContext && currentContext == nil {
                    assertionFailure("\(tlkLit("nrnnwlg2gekq2dbi5ebtmfrsfhbubcxxbigt6zehxiero7tywkqfjgl45q"))\(bounds.size))")
                    return
                }

                if usesImageDisplay {
                    // A display method hands back an image directly.
                    image = nodeClass.display(withParameters: drawParameters, isCancelled: isCancelledBlock)
                } else if usesDrawRect {
                    // A draw method operates on the current context.
                    nodeClass.draw(bounds, withParameters: drawParameters, isCancelled: isCancelledBlock, isRasterizing: false)
                }
            }

            if shouldCreateGraphicsContext {
                return asdkGraphicsCreateImage(bounds.size, ObjCBool(opaque), contentsScaleForDisplay, nil, { ObjCBool(isCancelledBlock()) }, workWithContext)
            } else {
                workWithContext()
                return image
            }
        }
    }

    @objc(displayAsyncLayer:asynchronously:) func displayAsyncLayer(_ asyncLayer: CALayer, asynchronously: Bool) {
        assert(Thread.isMainThread)

        instanceLock.lock()
        let layer = _layer
        instanceLock.unlock()

        let isCancelledBlock: () -> Bool
        if asynchronously {
            let displaySentinelValue = atomics.incrementDisplaySentinel()
            isCancelledBlock = { [weak self] in
                guard let self else {
                    return true
                }
                return displaySentinelValue != self.atomics.displaySentinel
            }
        } else {
            isCancelledBlock = {
                return false
            }
        }

        guard let displayBlock = displayBlock(asynchronous: asynchronously, isCancelledBlock: isCancelledBlock) else {
            return
        }

        assert(layer != nil, tlkLit("3cqjlfzwwdegpkajiyrt34nnu7ujzjqz4slceoxkw6ya"))
        let completionBlock: (AnyObject?, Bool) -> Void = { value, canceled in
            assert(Thread.isMainThread)
            if !canceled && !isCancelledBlock() {
                let image = value as? UIImage
                let stretchable = image.map { $0.capInsets != .zero } ?? false
                if stretchable {
                    if let layer {
                        asdkLayerSetResizableContents(layer, image)
                    }
                } else {
                    layer?.contentsScale = self.contentsScale
                    layer?.contents = image?.cgImage
                }
            }
        }

        if asynchronously {
            guard let layer else {
                return
            }
            let containerLayer = layer.asdkParentTransactionContainer ?? layer
            let transaction = containerLayer.asdkAsyncTransaction
            transaction.addOperation(block: displayBlock, priority: 0, queue: TKRDisplayLayer.displayQueue, completion: completionBlock)
        } else {
            let contents = displayBlock()
            completionBlock(contents, false)
        }
    }

    @objc(cancelDisplayAsyncLayer:) func cancelDisplayAsyncLayer(_ asyncLayer: CALayer) {
        _ = atomics.incrementDisplaySentinel()
    }

    // MARK: - UIViewBridge (TKDisplayNode+UIViewBridge.mm)
    //
    // A property of a loaded node goes to its view (or layer) on the main thread; off the main thread, or before the
    // node loads, it goes to the pending state, which the main thread applies later.

    /// ASDisplayNodeShouldApplyBridgedWriteToView; called with the lock held.
    private func shouldApplyBridgedWriteToView() -> Bool {
        let loaded = _layer != nil
        if Thread.isMainThread {
            return loaded
        } else {
            if loaded && !pendingState.hasChanges {
                TKRPendingStateController.asdkSharedInstance().asdkRegister(node: self)
            }
            return false
        }
    }

    /// _getFromViewOrLayer
    @inline(__always) private func bridgeRead<T>(view: (UIView) -> T, layer: (CALayer) -> T, pending: (TKRPendingState) -> T) -> T {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        if let loadedLayer = _layer {
            if let loadedView = _view {
                return view(loadedView)
            }
            return layer(loadedLayer)
        }
        return pending(pendingState)
    }

    /// _getFromLayer
    @inline(__always) private func bridgeReadLayer<T>(_ layer: (CALayer) -> T, pending: (TKRPendingState) -> T) -> T {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        if let loadedLayer = _layer {
            return layer(loadedLayer)
        }
        return pending(pendingState)
    }

    /// _setToViewOrLayer
    @inline(__always) private func bridgeWrite(view: (UIView) -> Void, layer: (CALayer) -> Void, pending: (TKRPendingState) -> Void) {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        if shouldApplyBridgedWriteToView() {
            if let loadedView = _view {
                view(loadedView)
            } else if let loadedLayer = _layer {
                layer(loadedLayer)
            }
        } else {
            pending(pendingState)
        }
    }

    /// _setToLayer
    @inline(__always) private func bridgeWriteLayer(_ layer: (CALayer) -> Void, pending: (TKRPendingState) -> Void) {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        if shouldApplyBridgedWriteToView() {
            if let loadedLayer = _layer {
                layer(loadedLayer)
            }
        } else {
            pending(pendingState)
        }
    }

    /// _setToViewOnly; called with the lock held.
    @inline(__always) private func lockedBridgeWriteViewOnly(_ view: (UIView) -> Void, pending: (TKRPendingState) -> Void) {
        if shouldApplyBridgedWriteToView() {
            if let loadedView = _view {
                view(loadedView)
            }
        } else {
            pending(pendingState)
        }
    }

    /// _getFromViewOnly; called with the lock held. A loaded layer-backed node has no view: Objective-C's nil
    /// answered zero.
    @inline(__always) private func lockedBridgeReadViewOnly<T>(_ view: (UIView) -> T, pending: (TKRPendingState) -> T, nilView: T) -> T {
        if _layer != nil {
            if let loadedView = _view {
                return view(loadedView)
            }
            return nilView
        }
        return pending(pendingState)
    }

    @objc open var alpha: CGFloat {
        get {
            return bridgeRead(view: { $0.alpha }, layer: { CGFloat($0.opacity) }, pending: { $0.alpha })
        }
        @objc(setAlpha:) set {
            bridgeWrite(view: { $0.alpha = newValue }, layer: { $0.opacity = Float(newValue) }, pending: { $0.alpha = newValue })
        }
    }

    @objc open var cornerRadius: CGFloat {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return _cornerRadius
        }
        @objc(setCornerRadius:) set {
            updateCornerRadius(newValue)
        }
    }

    @objc open var contentsGravity: String {
        get {
            let gravity: String? = bridgeReadLayer({ $0.contentsGravity.rawValue }, pending: { $0.contentsGravity as String? })
            // A nil NSString through the nonnull property bridged to "".
            return gravity ?? ""
        }
        @objc(setContentsGravity:) set {
            bridgeWriteLayer({ $0.contentsGravity = CALayerContentsGravity(rawValue: newValue) }, pending: { $0.contentsGravity = newValue as NSString })
        }
    }

    @objc open var contentsRect: CGRect {
        get {
            return bridgeReadLayer({ $0.contentsRect }, pending: { $0.contentsRect })
        }
        @objc(setContentsRect:) set {
            bridgeWriteLayer({ $0.contentsRect = newValue }, pending: { $0.contentsRect = newValue })
        }
    }

    @objc open var contentsCenter: CGRect {
        get {
            return bridgeReadLayer({ $0.contentsCenter }, pending: { $0.contentsCenter })
        }
        @objc(setContentsCenter:) set {
            bridgeWriteLayer({ $0.contentsCenter = newValue }, pending: { $0.contentsCenter = newValue })
        }
    }

    @objc open var contentsScale: CGFloat {
        get {
            return bridgeReadLayer({ $0.contentsScale }, pending: { $0.contentsScale })
        }
        @objc(setContentsScale:) set {
            bridgeWriteLayer({ $0.contentsScale = newValue }, pending: { $0.contentsScale = newValue })
        }
    }

    @objc open var rasterizationScale: CGFloat {
        get {
            return bridgeReadLayer({ $0.rasterizationScale }, pending: { $0.rasterizationScale })
        }
        @objc(setRasterizationScale:) set {
            bridgeWriteLayer({ $0.rasterizationScale = newValue }, pending: { $0.rasterizationScale = newValue })
        }
    }

    @objc open var bounds: CGRect {
        get {
            return bridgeRead(view: { $0.bounds }, layer: { $0.bounds }, pending: { $0.bounds })
        }
        @objc(setBounds:) set {
            instanceLock.lock()
            if shouldApplyBridgedWriteToView() {
                if let loadedView = _view {
                    loadedView.bounds = newValue
                } else {
                    _layer?.bounds = newValue
                }
            } else {
                pendingState.bounds = newValue
            }
            self.threadSafeBounds = newValue
            instanceLock.unlock()
        }
    }

    @objc open var frame: CGRect {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            // Frame is only defined when transform is identity.
            let position = self.position
            let bounds = self.bounds
            let anchorPoint = self.anchorPoint
            let origin = CGPoint(x: position.x - bounds.size.width * anchorPoint.x,
                                 y: position.y - bounds.size.height * anchorPoint.y)
            return CGRect(x: origin.x, y: origin.y, width: bounds.size.width, height: bounds.size.height)
        }
        @objc(setFrame:) set {
            let rect = newValue
            var setToView = false
            var setToLayer = false
            var newBounds = CGRect.zero
            var newPosition = CGPoint.zero
            var nodeLoaded = false
            let isMainThread = Thread.isMainThread

            instanceLock.lock()
            let flags = _flags
            let specialPropertiesHandling = asdkNeedsSpecialPropertiesHandling(atomics.synchronous, flags.layerBacked)

            nodeLoaded = _layer != nil
            if !specialPropertiesHandling {
                // A layer-backed node, or a view whose frame comes from its layer: bounds and position are set.
                let canReadProperties = isMainThread || !nodeLoaded
                if canReadProperties {
                    // We don't have to set frame directly, and we can read current properties. Compute a new bounds
                    // and position and set them on self.
                    let layer = _layer
                    let origin = nodeLoaded ? (layer?.bounds.origin ?? .zero) : self.bounds.origin
                    let anchorPoint = nodeLoaded ? (layer?.anchorPoint ?? .zero) : self.anchorPoint

                    let boundsAndPosition = TKRMath.boundsAndPosition(forFrame: rect, origin: origin, anchorPoint: anchorPoint)
                    newBounds = boundsAndPosition.bounds
                    newPosition = boundsAndPosition.position

                    if !TKRMath.rectValidForLayout(newBounds) || !TKRMath.positionValidForLayout(newPosition) {
                        // The new frame is invalid and unsafe to be set (the stock's non-fatal assertion).
                        instanceLock.unlock()
                        return
                    }

                    if nodeLoaded {
                        setToLayer = true
                    } else {
                        self.bounds = newBounds
                        self.position = newPosition
                    }
                } else {
                    // We don't have to set frame directly, but we can't read properties. Store the frame in our
                    // pending state, and it'll get decomposed into bounds and position when the pending state is
                    // applied.
                    let pendingState = self.pendingState
                    if nodeLoaded && !pendingState.hasChanges {
                        TKRPendingStateController.asdkSharedInstance().asdkRegister(node: self)
                    }
                    pendingState.frame = rect
                }
            } else {
                if nodeLoaded && isMainThread {
                    // We do have to set frame directly, and we're on main thread with a loaded node. Just set the
                    // frame.
                    setToView = true
                } else {
                    // We do have to set frame directly, but either the node isn't loaded or we're on a non-main
                    // thread. Set the frame on the pending state, and it'll call setFrame: when applied.
                    let pendingState = self.pendingState
                    if nodeLoaded && !pendingState.hasChanges {
                        TKRPendingStateController.asdkSharedInstance().asdkRegister(node: self)
                    }
                    pendingState.frame = rect
                }
            }
            instanceLock.unlock()

            if setToView {
                _view?.frame = rect
            } else if setToLayer {
                _layer?.bounds = newBounds
                _layer?.position = newPosition
            }
        }
    }

    @objc open func setNeedsDisplay() {
        var shouldApply = false
        var viewOrLayer: AnyObject?
        instanceLock.lock()
        shouldApply = shouldApplyBridgedWriteToView()
        viewOrLayer = _view ?? _layer
        if !shouldApply {
            // Not loaded or not on main thread: the pending state calls -setNeedsDisplay when applied.
            pendingState.setNeedsDisplay()
        }
        instanceLock.unlock()

        if shouldApply {
            // On main thread with loaded node.
            if let view = viewOrLayer as? UIView {
                view.setNeedsDisplay()
            } else if let layer = viewOrLayer as? CALayer {
                layer.setNeedsDisplay()
            }
        }

        internalSetNeedsDisplay()
    }

    @objc open func setNeedsLayout() {
        var shouldApply = false
        var loaded = false
        var viewOrLayer: AnyObject?
        instanceLock.lock()
        shouldApply = shouldApplyBridgedWriteToView()
        loaded = _layer != nil
        viewOrLayer = _view ?? _layer
        if !shouldApply && loaded {
            // The node is loaded but we're not on main: the pending state calls -setNeedsLayout when applied.
            pendingState.setNeedsLayout()
        }
        instanceLock.unlock()

        if shouldApply {
            // The node is loaded and we're on main. Quite the opposite of the not-loaded case, calling setNeedsLayout
            // on the view also invalidates the node.
            internalSetNeedsLayout()
            if let view = viewOrLayer as? UIView {
                view.setNeedsLayout()
            } else if let layer = viewOrLayer as? CALayer {
                layer.setNeedsLayout()
            }
        } else if !loaded {
            // The node is not loaded and we're not on main.
            internalSetNeedsLayout()
        }
    }

    @objc open func layoutIfNeeded() {
        var shouldApply = false
        var loaded = false
        var viewOrLayer: AnyObject?
        instanceLock.lock()
        shouldApply = shouldApplyBridgedWriteToView()
        loaded = _layer != nil
        viewOrLayer = _view ?? _layer
        if !shouldApply && loaded {
            // The node is loaded but we're not on main: the pending state calls -layoutIfNeeded when applied.
            pendingState.layoutIfNeeded()
        }
        instanceLock.unlock()

        if shouldApply {
            // The node is loaded and we're on main: run the layout on the view.
            if let view = viewOrLayer as? UIView {
                view.layoutIfNeeded()
            } else if let layer = viewOrLayer as? CALayer {
                layer.layoutIfNeeded()
            }
        } else if !loaded {
            // The node is not loaded and we're not on main.
            internalLayout()
        }
    }

    @objc open var isOpaque: Bool {
        @objc(isOpaque) get {
            return bridgeReadLayer({ $0.isOpaque }, pending: { $0.opaque })
        }
        @objc(setOpaque:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }

            if shouldApplyBridgedWriteToView() {
                let oldOpaque = _layer?.isOpaque ?? false
                _layer?.isOpaque = newValue
                if oldOpaque != newValue {
                    self.setNeedsDisplay()
                }
            } else {
                // NOTE: If we're in the background, we cannot read the current value of bgcolor (if loaded). When the
                // pending state is applied to the view on main, we will call `setNeedsDisplay` if the new opaque value
                // doesn't match the one on the layer.
                pendingState.opaque = newValue
            }
        }
    }

    @objc open var isUserInteractionEnabled: Bool {
        @objc(isUserInteractionEnabled) get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            if _flags.layerBacked {
                return false
            }
            return lockedBridgeReadViewOnly({ $0.isUserInteractionEnabled }, pending: { $0.userInteractionEnabled }, nilView: false)
        }
        @objc(setUserInteractionEnabled:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            lockedBridgeWriteViewOnly({ $0.isUserInteractionEnabled = newValue }, pending: { $0.userInteractionEnabled = newValue })
        }
    }

    @objc open var isExclusiveTouch: Bool {
        @objc(isExclusiveTouch) get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return lockedBridgeReadViewOnly({ $0.isExclusiveTouch }, pending: { $0.exclusiveTouch }, nilView: false)
        }
        @objc(setExclusiveTouch:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            lockedBridgeWriteViewOnly({ $0.isExclusiveTouch = newValue }, pending: { $0.exclusiveTouch = newValue })
        }
    }

    @objc open var clipsToBounds: Bool {
        get {
            return bridgeRead(view: { $0.clipsToBounds }, layer: { $0.masksToBounds }, pending: { $0.clipsToBounds })
        }
        @objc(setClipsToBounds:) set {
            bridgeWrite(view: { $0.clipsToBounds = newValue }, layer: { $0.masksToBounds = newValue }, pending: { $0.clipsToBounds = newValue })
        }
    }

    @objc open var anchorPoint: CGPoint {
        get {
            return bridgeReadLayer({ $0.anchorPoint }, pending: { $0.anchorPoint })
        }
        @objc(setAnchorPoint:) set {
            bridgeWriteLayer({ $0.anchorPoint = newValue }, pending: { $0.anchorPoint = newValue })
        }
    }

    @objc open var position: CGPoint {
        get {
            return bridgeReadLayer({ $0.position }, pending: { $0.position })
        }
        @objc(setPosition:) set {
            bridgeWriteLayer({ $0.position = newValue }, pending: { $0.position = newValue })
        }
    }

    @objc open var zPosition: CGFloat {
        get {
            return bridgeReadLayer({ $0.zPosition }, pending: { $0.zPosition })
        }
        @objc(setZPosition:) set {
            bridgeWriteLayer({ $0.zPosition = newValue }, pending: { $0.zPosition = newValue })
        }
    }

    @objc open var transform: CATransform3D {
        get {
            return bridgeReadLayer({ $0.transform }, pending: { $0.transform })
        }
        @objc(setTransform:) set {
            bridgeWriteLayer({ $0.transform = newValue }, pending: { $0.transform = newValue })
        }
    }

    @objc open var subnodeTransform: CATransform3D {
        get {
            return bridgeReadLayer({ $0.sublayerTransform }, pending: { $0.sublayerTransform })
        }
        @objc(setSubnodeTransform:) set {
            bridgeWriteLayer({ $0.sublayerTransform = newValue }, pending: { $0.sublayerTransform = newValue })
        }
    }

    @objc open var contents: Any? {
        get {
            return bridgeReadLayer({ $0.contents }, pending: { $0.contents })
        }
        @objc(setContents:) set {
            let object = newValue.map { $0 as AnyObject }
            bridgeWriteLayer({ $0.contents = object }, pending: { $0.contents = object })
        }
    }

    @objc open var isHidden: Bool {
        @objc(isHidden) get {
            return bridgeRead(view: { $0.isHidden }, layer: { $0.isHidden }, pending: { $0.hidden })
        }
        @objc(setHidden:) set {
            bridgeWrite(view: { $0.isHidden = newValue }, layer: { $0.isHidden = newValue }, pending: { $0.hidden = newValue })
        }
    }

    @objc open var autoresizingMask: UIView.AutoresizingMask {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            assert(!_flags.layerBacked, tlkLit("gzdcubcloiefqof7kkmycjg3l2544rmiyqlsm3k5337prjgo7xuhtjxapw6ozzuxlehxgpk5qxineo2qwmkvlerj3ziq"))
            return lockedBridgeReadViewOnly({ $0.autoresizingMask }, pending: { $0.autoresizingMask }, nilView: [])
        }
        @objc(setAutoresizingMask:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            assert(!_flags.layerBacked, tlkLit("gzdcubcloiefqof7kkmycjg3l2544rmiyqlsm3k5337prjgo7xuhtjxapw6ozzuxlehxgpk5qxineo2qwmkvlerj3ziq"))
            lockedBridgeWriteViewOnly({ $0.autoresizingMask = newValue }, pending: { $0.autoresizingMask = newValue })
        }
    }

    @objc open var contentMode: UIView.ContentMode {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            if let layer = _layer {
                if _flags.layerBacked {
                    return asdkContentMode(fromContentsGravity: layer.contentsGravity.rawValue as NSString)
                } else {
                    return _view?.contentMode ?? .scaleToFill
                }
            } else {
                return pendingState.contentMode
            }
        }
        @objc(setContentMode:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            if shouldApplyBridgedWriteToView() {
                if _flags.layerBacked {
                    // KVC: a nil gravity (UIViewContentModeRedraw has none) is set as the stock's nil.
                    _layer?.setValue(asdkContentsGravity(fromContentMode: newValue), forKey: "contentsGravity")
                } else {
                    _view?.contentMode = newValue
                }
            } else {
                pendingState.contentMode = newValue
            }
        }
    }

    open override var accessibilityCustomActions: [UIAccessibilityCustomAction]? {
        get {
            // The stock overrode only the setter: reading answers NSObject's own value.
            return super.accessibilityCustomActions
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            if shouldApplyBridgedWriteToView() {
                if !_flags.layerBacked {
                    _view?.accessibilityCustomActions = newValue
                }
            } else {
                pendingState.accessibilityCustomActions = newValue
            }
        }
    }

    @objc open var backgroundColor: UIColor? {
        get {
            let color: CGColor? = bridgeReadLayer({ $0.backgroundColor }, pending: { $0.backgroundColor })
            // [UIColor colorWithCGColor:nil] is nil in Objective-C's messaging.
            return color.map { UIColor(cgColor: $0) }
        }
        @objc(setBackgroundColor:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }

            let newBackgroundCGColor = newValue?.cgColor
            if shouldApplyBridgedWriteToView() {
                let oldBackgroundCGColor = _layer?.backgroundColor

                let specialPropertiesHandling = asdkNeedsSpecialPropertiesHandling(atomics.synchronous, _flags.layerBacked)
                if specialPropertiesHandling {
                    _view?.backgroundColor = newValue
                } else {
                    _layer?.backgroundColor = newBackgroundCGColor
                }

                // CGColorEqualToColor: two NULLs are equal, NULL and a color are not.
                let equal: Bool
                if let oldBackgroundCGColor, let newBackgroundCGColor {
                    equal = oldBackgroundCGColor == newBackgroundCGColor
                } else {
                    equal = oldBackgroundCGColor == nil && newBackgroundCGColor == nil
                }
                if !equal {
                    self.setNeedsDisplay()
                }
            } else {
                // NOTE: If we're in the background, we cannot read the current value of bgcolor (if loaded). When the
                // pending state is applied to the view on main, we will call `setNeedsDisplay` if the new background
                // color doesn't match the one on the layer.
                pendingState.backgroundColor = newBackgroundCGColor
            }
        }
    }

    @objc open var tintColor: UIColor! {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            assert(!_flags.layerBacked, tlkLit("gzdcubcloiefqof7kkmycjg3l2544rmiyqlsm3k5337prjgo7xuhtjxapw6ozzuxlehxgpk5qxineo2qwmkvlerj3ziq"))
            return lockedBridgeReadViewOnly({ $0.tintColor }, pending: { $0.tintColor }, nilView: nil)
        }
        @objc(setTintColor:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            assert(!_flags.layerBacked, tlkLit("gzdcubcloiefqof7kkmycjg3l2544rmiyqlsm3k5337prjgo7xuhtjxapw6ozzuxlehxgpk5qxineo2qwmkvlerj3ziq"))
            lockedBridgeWriteViewOnly({ $0.tintColor = newValue }, pending: { $0.tintColor = newValue })
        }
    }

    /// Notifies the node when the tint color has changed.
    @objc open func tintColorDidChange() {
        // ignore this, allow subclasses to be notified
    }

    @objc open var shadowColor: CGColor? {
        get {
            return bridgeReadLayer({ $0.shadowColor }, pending: { $0.shadowColor })
        }
        @objc(setShadowColor:) set {
            bridgeWriteLayer({ $0.shadowColor = newValue }, pending: { $0.shadowColor = newValue })
        }
    }

    @objc open var shadowOpacity: CGFloat {
        get {
            return bridgeReadLayer({ CGFloat($0.shadowOpacity) }, pending: { $0.shadowOpacity })
        }
        @objc(setShadowOpacity:) set {
            bridgeWriteLayer({ $0.shadowOpacity = Float(newValue) }, pending: { $0.shadowOpacity = newValue })
        }
    }

    @objc open var shadowOffset: CGSize {
        get {
            return bridgeReadLayer({ $0.shadowOffset }, pending: { $0.shadowOffset })
        }
        @objc(setShadowOffset:) set {
            bridgeWriteLayer({ $0.shadowOffset = newValue }, pending: { $0.shadowOffset = newValue })
        }
    }

    @objc open var shadowRadius: CGFloat {
        get {
            return bridgeReadLayer({ $0.shadowRadius }, pending: { $0.shadowRadius })
        }
        @objc(setShadowRadius:) set {
            bridgeWriteLayer({ $0.shadowRadius = newValue }, pending: { $0.shadowRadius = newValue })
        }
    }

    @objc open var borderWidth: CGFloat {
        get {
            return bridgeReadLayer({ $0.borderWidth }, pending: { $0.borderWidth })
        }
        @objc(setBorderWidth:) set {
            bridgeWriteLayer({ $0.borderWidth = newValue }, pending: { $0.borderWidth = newValue })
        }
    }

    @objc open var borderColor: CGColor? {
        get {
            return bridgeReadLayer({ $0.borderColor }, pending: { $0.borderColor })
        }
        @objc(setBorderColor:) set {
            bridgeWriteLayer({ $0.borderColor = newValue }, pending: { $0.borderColor = newValue })
        }
    }

    @objc open var allowsGroupOpacity: Bool {
        get {
            return bridgeReadLayer({ $0.allowsGroupOpacity }, pending: { $0.allowsGroupOpacity })
        }
        @objc(setAllowsGroupOpacity:) set {
            bridgeWriteLayer({ $0.allowsGroupOpacity = newValue }, pending: { $0.allowsGroupOpacity = newValue })
        }
    }

    @objc open var allowsEdgeAntialiasing: Bool {
        get {
            return bridgeReadLayer({ $0.allowsEdgeAntialiasing }, pending: { $0.allowsEdgeAntialiasing })
        }
        @objc(setAllowsEdgeAntialiasing:) set {
            bridgeWriteLayer({ $0.allowsEdgeAntialiasing = newValue }, pending: { $0.allowsEdgeAntialiasing = newValue })
        }
    }

    @objc open var safeAreaInsets: UIEdgeInsets {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        if !_flags.layerBacked && _layer != nil {
            return self.view.safeAreaInsets
        }
        return _fallbackSafeAreaInsets
    }

    @objc open func safeAreaInsetsDidChange() {
        assert(Thread.isMainThread)
        fallbackUpdateSafeAreaOnChildren()
    }

    // MARK: InternalPropertyBridge

    var layerCornerRadius: CGFloat {
        get {
            return bridgeReadLayer({ $0.cornerRadius }, pending: { $0.cornerRadius })
        }
        set {
            bridgeWriteLayer({ $0.cornerRadius = newValue }, pending: { $0.cornerRadius = newValue })
        }
    }

    // MARK: - UIViewBridgeAccessibility
    //
    // _getAccessibilityFromViewOrProperty: a loaded node with a view answers the view's value, a loaded layer-backed
    // node its own, a node not loaded the pending state's. _setAccessibilityToViewAndProperty: the node keeps the
    // value and the view (or the pending state) gets it.

    @inline(__always) private func accessibilityRead<T>(_ nodeValue: T, view: (UIView) -> T, pending: (TKRPendingState) -> T) -> T {
        if _layer != nil {
            if let loadedView = _view {
                return view(loadedView)
            }
            return nodeValue
        }
        return pending(pendingState)
    }

    open override var isAccessibilityElement: Bool {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_isAccessibilityElement, view: { $0.isAccessibilityElement }, pending: { $0.isAccessibilityElement })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _isAccessibilityElement = newValue
            lockedBridgeWriteViewOnly({ $0.isAccessibilityElement = newValue }, pending: { $0.isAccessibilityElement = newValue })
        }
    }

    open override var accessibilityLabel: String? {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityLabel, view: { $0.accessibilityLabel }, pending: { $0.accessibilityLabel })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityLabel = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityLabel = newValue }, pending: { $0.accessibilityLabel = newValue })
            let accessibilityAttributedLabel = newValue.map { NSAttributedString(string: $0) }
            _accessibilityAttributedLabel = accessibilityAttributedLabel
            lockedBridgeWriteViewOnly({ $0.accessibilityAttributedLabel = accessibilityAttributedLabel }, pending: { $0.accessibilityAttributedLabel = accessibilityAttributedLabel })
        }
    }

    open override var accessibilityAttributedLabel: NSAttributedString? {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityAttributedLabel, view: { $0.accessibilityAttributedLabel }, pending: { $0.accessibilityAttributedLabel })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityAttributedLabel = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityAttributedLabel = newValue }, pending: { $0.accessibilityAttributedLabel = newValue })
            let string = newValue?.string
            _accessibilityLabel = string
            lockedBridgeWriteViewOnly({ $0.accessibilityLabel = string }, pending: { $0.accessibilityLabel = string })
        }
    }

    open override var accessibilityHint: String? {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityHint, view: { $0.accessibilityHint }, pending: { $0.accessibilityHint })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityHint = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityHint = newValue }, pending: { $0.accessibilityHint = newValue })
            let accessibilityAttributedHint = newValue.map { NSAttributedString(string: $0) }
            _accessibilityAttributedHint = accessibilityAttributedHint
            lockedBridgeWriteViewOnly({ $0.accessibilityAttributedHint = accessibilityAttributedHint }, pending: { $0.accessibilityAttributedHint = accessibilityAttributedHint })
        }
    }

    open override var accessibilityAttributedHint: NSAttributedString? {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityAttributedHint, view: { $0.accessibilityAttributedHint }, pending: { $0.accessibilityAttributedHint })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityAttributedHint = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityAttributedHint = newValue }, pending: { $0.accessibilityAttributedHint = newValue })
            let string = newValue?.string
            _accessibilityHint = string
            lockedBridgeWriteViewOnly({ $0.accessibilityHint = string }, pending: { $0.accessibilityHint = string })
        }
    }

    open override var accessibilityValue: String? {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityValue, view: { $0.accessibilityValue }, pending: { $0.accessibilityValue })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityValue = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityValue = newValue }, pending: { $0.accessibilityValue = newValue })
            let accessibilityAttributedValue = newValue.map { NSAttributedString(string: $0) }
            _accessibilityAttributedValue = accessibilityAttributedValue
            lockedBridgeWriteViewOnly({ $0.accessibilityAttributedValue = accessibilityAttributedValue }, pending: { $0.accessibilityAttributedValue = accessibilityAttributedValue })
        }
    }

    open override var accessibilityAttributedValue: NSAttributedString? {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityAttributedValue, view: { $0.accessibilityAttributedValue }, pending: { $0.accessibilityAttributedValue })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityAttributedValue = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityAttributedValue = newValue }, pending: { $0.accessibilityAttributedValue = newValue })
            let string = newValue?.string
            _accessibilityValue = string
            lockedBridgeWriteViewOnly({ $0.accessibilityValue = string }, pending: { $0.accessibilityValue = string })
        }
    }

    open override var accessibilityTraits: UIAccessibilityTraits {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityTraits, view: { $0.accessibilityTraits }, pending: { $0.accessibilityTraits })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityTraits = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityTraits = newValue }, pending: { $0.accessibilityTraits = newValue })
        }
    }

    open override var accessibilityFrame: CGRect {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityFrame, view: { $0.accessibilityFrame }, pending: { $0.accessibilityFrame })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityFrame = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityFrame = newValue }, pending: { $0.accessibilityFrame = newValue })
        }
    }

    open override var accessibilityElementsHidden: Bool {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityElementsHidden, view: { $0.accessibilityElementsHidden }, pending: { $0.accessibilityElementsHidden })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityElementsHidden = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityElementsHidden = newValue }, pending: { $0.accessibilityElementsHidden = newValue })
        }
    }

    open override var accessibilityViewIsModal: Bool {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityViewIsModal, view: { $0.accessibilityViewIsModal }, pending: { $0.accessibilityViewIsModal })
        }
        set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityViewIsModal = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityViewIsModal = newValue }, pending: { $0.accessibilityViewIsModal = newValue })
        }
    }

    @objc open var accessibilityIdentifier: String? {
        get {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            return accessibilityRead(_accessibilityIdentifier, view: { $0.accessibilityIdentifier }, pending: { $0.accessibilityIdentifier })
        }
        @objc(setAccessibilityIdentifier:) set {
            instanceLock.lock()
            defer { instanceLock.unlock() }
            _accessibilityIdentifier = newValue
            lockedBridgeWriteViewOnly({ $0.accessibilityIdentifier = newValue }, pending: { $0.accessibilityIdentifier = newValue })
        }
    }

    open override func accessibilityElementCount() -> Int {
        instanceLock.lock()
        defer { instanceLock.unlock() }
        return lockedBridgeReadViewOnly({ $0.accessibilityElementCount() }, pending: { $0.accessibilityElementCount() }, nilView: 0)
    }

    // MARK: - ASAsyncTransactionContainer

    @objc open var asyncdisplaykit_asyncTransactionContainer: Bool {
        @objc(asyncdisplaykit_isAsyncTransactionContainer) get {
            return bridgeRead(view: { $0.asdkIsAsyncTransactionContainer }, layer: { $0.asdkIsAsyncTransactionContainer }, pending: { $0.asdkAsyncTransactionContainer })
        }
        @objc(asyncdisplaykit_setAsyncTransactionContainer:) set {
            bridgeWrite(view: { $0.asdkIsAsyncTransactionContainer = newValue }, layer: { $0.asdkIsAsyncTransactionContainer = newValue }, pending: { $0.asdkAsyncTransactionContainer = newValue })
        }
    }

    @objc open var asyncdisplaykit_asyncTransactionContainerState: UInt {
        @objc(asyncdisplaykit_asyncTransactionContainerState) get {
            assert(Thread.isMainThread)
            return _layer?.asdkAsyncTransactionContainerState ?? 0
        }
    }

    @objc(asyncdisplaykit_cancelAsyncTransactions) open func asyncdisplaykit_cancelAsyncTransactions() {
        assert(Thread.isMainThread)
        _layer?.asdkCancelAsyncTransactions()
    }

    @objc open var asyncdisplaykit_currentAsyncTransaction: TKRAsyncTransaction? {
        @objc(asyncdisplaykit_currentAsyncTransaction) get {
            return _layer?.asdkCurrentAsyncTransaction
        }
        @objc(asyncdisplaykit_setCurrentAsyncTransaction:) set {
            _layer?.asdkCurrentAsyncTransaction = newValue
        }
    }
}

/// recursivelyTriggerDisplayForLayer (TKDisplayNode.mm@591d0d8f40). Handles layers just added (CA has not called
/// -display yet), layers previously in a hierarchy, and layers with nothing to display; with shouldBlock, waits for
/// each layer's display transactions as the recursion unwinds.
private func asdkRecursivelyTriggerDisplay(for layer: CALayer, shouldBlock: Bool) {
    let node = layer.asyncdisplaykit_node

    if let node, node.isSynchronous && node.canCallSetNeedsDisplayOfLayer() {
        // Layers of wrapped UIKit components get displayed, as their contents were cleared and would not come back.
        layer.setNeedsDisplay()
    }

    if let node, node.implementsDisplay() {
        // Kicks off the work on the display queue and creates the transaction to block on below.
        layer.displayIfNeeded()
    }

    // Kick off the recursion first, so that all necessary display calls are sent and the displayQueue is full of
    // parallelizable work. The docs say `sublayers` returns a copy; it does not.
    for sublayer in layer.sublayers ?? [] {
        asdkRecursivelyTriggerDisplay(for: sublayer, shouldBlock: shouldBlock)
    }

    if shouldBlock {
        // As the recursion unwinds, verify each transaction is complete and block if it is not.
        for transaction in layer.asdkAsyncLayerTransactions?.allObjects ?? [] {
            transaction.waitUntilComplete()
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
