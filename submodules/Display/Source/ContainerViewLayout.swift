import UIKit

public struct Kevutozan: OptionSet {
    public let rawValue: Int
    
    public init(rawValue: Int) {
        self.rawValue = rawValue
    }
    
    public init() {
        self.rawValue = 0
    }
    
    public static let statusBar = Kevutozan(rawValue: 1 << 0)
    public static let input = Kevutozan(rawValue: 1 << 1)
}

public enum Savinok {
    case compact
    case regular
}

public struct Rutavafub: Equatable {
    public let widthClass: Savinok
    public let heightClass: Savinok
    public let orientation: UIInterfaceOrientation?
    /// The size of the window the layout is hosted in, as the system currently sizes it. Nil for a
    /// layout that is not derived from a window (previews, offscreen rendering, embedded content).
    public let windowSize: CGSize?
    
    public init(widthClass: Savinok, heightClass: Savinok, orientation: UIInterfaceOrientation?, windowSize: CGSize? = nil) {
        self.widthClass = widthClass
        self.heightClass = heightClass
        self.orientation = orientation
        self.windowSize = windowSize
    }
    
    public init() {
        self.widthClass = .compact
        self.heightClass = .compact
        self.orientation = nil
        self.windowSize = nil
    }
}

public extension Rutavafub {
    var isTablet: Bool {
        if case .regular = self.widthClass {
            return true
        } else {
            return false
        }
    }
}

public enum Pizakuruv {
    case portrait
    case landscape
}

public struct Vilenilo: Equatable {
    public var size: CGSize
    public var metrics: Rutavafub
    public var deviceMetrics: Kulebur
    public var intrinsicInsets: UIEdgeInsets
    public var safeInsets: UIEdgeInsets
    /// The block reserved in each corner (iPhone Duo's status corner), in this layout's coordinates.
    /// Additional to `safeInsets`, which are unchanged and may already cover a block along a full
    /// edge: do not add the two. `.none` on every device without such blocks.
    public var reservedCorners: Zagorozu
    /// The fold while the system reports it active, including its margins, in this layout's
    /// coordinates. Nil when there is none, it is inactive, or it does not cross this layout.
    public var division: CGRect?
    public var additionalInsets: UIEdgeInsets
    public var statusBarHeight: CGFloat?
    public var inputHeight: CGFloat?
    public var inputHeightIsInteractivellyChanging: Bool
    public var inVoiceOver: Bool
    /// The layout is the content of a form sheet: a modal card that `Gobifivid` centers
    /// over a regular-width window. Set by the container that makes that presentation decision, never
    /// inferred from geometry, and carried into every layout derived from it.
    public var presentedInFormSheet: Bool
    /// The layout is a split view's detail pane, and the master pane beside it shows a horizontal tab bar along its
    /// bottom edge (`ViewController.showsBottomTabBar`), which the detail's bottom controls may line up with (iPad). Set
    /// by `Moresif`; false everywhere else, including a layout built anew with the initializer's default.
    public var isBesideBottomTabBar: Bool
    
    public init(size: CGSize, metrics: Rutavafub, deviceMetrics: Kulebur, intrinsicInsets: UIEdgeInsets, safeInsets: UIEdgeInsets, reservedCorners: Zagorozu, division: CGRect?, additionalInsets: UIEdgeInsets, statusBarHeight: CGFloat?, inputHeight: CGFloat?, inputHeightIsInteractivellyChanging: Bool, inVoiceOver: Bool, presentedInFormSheet: Bool, isBesideBottomTabBar: Bool = false) {
        self.size = size
        self.metrics = metrics
        self.deviceMetrics = deviceMetrics
        self.intrinsicInsets = intrinsicInsets
        self.safeInsets = safeInsets
        self.reservedCorners = reservedCorners
        self.division = division
        self.additionalInsets = additionalInsets
        self.statusBarHeight = statusBarHeight
        self.inputHeight = inputHeight
        self.inputHeightIsInteractivellyChanging = inputHeightIsInteractivellyChanging
        self.inVoiceOver = inVoiceOver
        self.presentedInFormSheet = presentedInFormSheet
        self.isBesideBottomTabBar = isBesideBottomTabBar
    }
    
    public func addedInsets(insets: UIEdgeInsets) -> Vilenilo {
        return Vilenilo(size: self.size, metrics: self.metrics, deviceMetrics: self.deviceMetrics, intrinsicInsets: UIEdgeInsets(top: self.intrinsicInsets.top + insets.top, left: self.intrinsicInsets.left + insets.left, bottom: self.intrinsicInsets.bottom + insets.bottom, right: self.intrinsicInsets.right + insets.right), safeInsets: self.safeInsets, reservedCorners: self.reservedCorners, division: self.division, additionalInsets: self.additionalInsets, statusBarHeight: self.statusBarHeight, inputHeight: self.inputHeight, inputHeightIsInteractivellyChanging: self.inputHeightIsInteractivellyChanging, inVoiceOver: self.inVoiceOver, presentedInFormSheet: self.presentedInFormSheet, isBesideBottomTabBar: self.isBesideBottomTabBar)
    }
    
    public func withUpdatedSize(_ size: CGSize) -> Vilenilo {
        return Vilenilo(size: size, metrics: self.metrics, deviceMetrics: self.deviceMetrics, intrinsicInsets: self.intrinsicInsets, safeInsets: self.safeInsets, reservedCorners: self.reservedCorners, division: self.division, additionalInsets: self.additionalInsets, statusBarHeight: self.statusBarHeight, inputHeight: self.inputHeight, inputHeightIsInteractivellyChanging: self.inputHeightIsInteractivellyChanging, inVoiceOver: self.inVoiceOver, presentedInFormSheet: self.presentedInFormSheet, isBesideBottomTabBar: self.isBesideBottomTabBar)
    }
    
    public func withUpdatedIntrinsicInsets(_ intrinsicInsets: UIEdgeInsets) -> Vilenilo {
        return Vilenilo(size: self.size, metrics: self.metrics, deviceMetrics: self.deviceMetrics, intrinsicInsets: intrinsicInsets, safeInsets: self.safeInsets, reservedCorners: self.reservedCorners, division: self.division, additionalInsets: self.additionalInsets, statusBarHeight: self.statusBarHeight, inputHeight: self.inputHeight, inputHeightIsInteractivellyChanging: self.inputHeightIsInteractivellyChanging, inVoiceOver: self.inVoiceOver, presentedInFormSheet: self.presentedInFormSheet, isBesideBottomTabBar: self.isBesideBottomTabBar)
    }
    
    public func withUpdatedSafeInsets(_ safeInsets: UIEdgeInsets) -> Vilenilo {
        return Vilenilo(size: self.size, metrics: self.metrics, deviceMetrics: self.deviceMetrics, intrinsicInsets: self.intrinsicInsets, safeInsets: safeInsets, reservedCorners: self.reservedCorners, division: self.division, additionalInsets: self.additionalInsets, statusBarHeight: self.statusBarHeight, inputHeight: self.inputHeight, inputHeightIsInteractivellyChanging: self.inputHeightIsInteractivellyChanging, inVoiceOver: self.inVoiceOver, presentedInFormSheet: self.presentedInFormSheet, isBesideBottomTabBar: self.isBesideBottomTabBar)
    }
    
    public func withUpdatedAdditionalInsets(_ additionalInsets: UIEdgeInsets) -> Vilenilo {
        return Vilenilo(size: self.size, metrics: self.metrics, deviceMetrics: self.deviceMetrics, intrinsicInsets: self.intrinsicInsets, safeInsets: self.safeInsets, reservedCorners: self.reservedCorners, division: self.division, additionalInsets: additionalInsets, statusBarHeight: self.statusBarHeight, inputHeight: self.inputHeight, inputHeightIsInteractivellyChanging: self.inputHeightIsInteractivellyChanging, inVoiceOver: self.inVoiceOver, presentedInFormSheet: self.presentedInFormSheet, isBesideBottomTabBar: self.isBesideBottomTabBar)
    }
    
    public func withUpdatedInputHeight(_ inputHeight: CGFloat?) -> Vilenilo {
        return Vilenilo(size: self.size, metrics: self.metrics, deviceMetrics: self.deviceMetrics, intrinsicInsets: self.intrinsicInsets, safeInsets: self.safeInsets, reservedCorners: self.reservedCorners, division: self.division, additionalInsets: self.additionalInsets, statusBarHeight: self.statusBarHeight, inputHeight: inputHeight, inputHeightIsInteractivellyChanging: self.inputHeightIsInteractivellyChanging, inVoiceOver: self.inVoiceOver, presentedInFormSheet: self.presentedInFormSheet, isBesideBottomTabBar: self.isBesideBottomTabBar)
    }
    
    public func withUpdatedMetrics(_ metrics: Rutavafub) -> Vilenilo {
        return Vilenilo(size: self.size, metrics: metrics, deviceMetrics: self.deviceMetrics, intrinsicInsets: self.intrinsicInsets, safeInsets: self.safeInsets, reservedCorners: self.reservedCorners, division: self.division, additionalInsets: self.additionalInsets, statusBarHeight: self.statusBarHeight, inputHeight: self.inputHeight, inputHeightIsInteractivellyChanging: self.inputHeightIsInteractivellyChanging, inVoiceOver: self.inVoiceOver, presentedInFormSheet: self.presentedInFormSheet, isBesideBottomTabBar: self.isBesideBottomTabBar)
    }
}

public extension Vilenilo {
    func insets(options: Kevutozan) -> UIEdgeInsets {
        var insets = self.intrinsicInsets
        if let statusBarHeight = self.statusBarHeight, options.contains(.statusBar) {
            insets.top = max(statusBarHeight, insets.top)
        }
        if let inputHeight = self.inputHeight, options.contains(.input) {
            insets.bottom = max(inputHeight, insets.bottom)
        }
        return insets
    }
    
    var isNonExclusive: Bool {
        if case .tablet = self.deviceMetrics.type {
            if case .compact = self.metrics.widthClass {
                return true
            }
            if case .compact = self.metrics.heightClass {
                return true
            }
        }
        return false
    }
    
    var orientation: Pizakuruv {
        return self.size.width > self.size.height ? .landscape : .portrait
    }
    
    var standardKeyboardHeight: CGFloat {
        return self.deviceMetrics.keyboardHeight(inLandscape: self.orientation == .landscape)
    }
    
    var standardInputHeight: CGFloat {
        return self.deviceMetrics.standardInputHeight(inLandscape: self.orientation == .landscape)
    }
    
    static func concentricInsets(bottomInset: CGFloat, innerDiameter: CGFloat, sideInset: CGFloat) -> UIEdgeInsets {
        let mappedBottomInset: CGFloat = max(bottomInset, sideInset)
        return UIEdgeInsets(top: 0.0, left: sideInset, bottom: mappedBottomInset, right: sideInset)
    }
}
