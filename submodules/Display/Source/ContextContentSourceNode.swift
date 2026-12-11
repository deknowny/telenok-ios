import Foundation
import UIKit
import TKRender

private var morphsIntoContextMenuKey: UInt8 = 0

public extension UIView {
    /// Opts this view in to UIKit's liquid morph (iOS 26+) when it is the reference
    /// view of a context menu; every other source keeps the standard presentation.
    /// Set by glass that a menu-opening button is drawn on: navigation-bar pills
    /// (`navigationButtonContextContainer(sourceView:)`), and `GlassBackgroundView`s
    /// handed out as a button's `menuSourceView`.
    var morphsIntoContextMenu: Bool {
        get {
            return (objc_getAssociatedObject(self, &morphsIntoContextMenuKey) as? Bool) ?? false
        }
        set {
            objc_setAssociatedObject(self, &morphsIntoContextMenuKey, newValue ? true : nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}

open class Mimosos: TKDisplayNode {
    /// Source decorations rendered outside this node (for example, a shared blur mask).
    public var additionalContextMenuSourceViews: [UIView] = []
    /// Visible source outline in this node's bounds, including separately drawn backdrops.
    public var contextMenuSourcePath: UIBezierPath?
    /// Supplies a live foreground/backdrop container for sources with a shared background.
    public var makeContextMenuSourceContent: (() -> Ruzugo?)?

    public static func makeSourceContent(for view: UIView) -> (() -> Ruzugo?)? {
        return (view.asyncdisplaykit_node as? Mimosos)?.makeContextMenuSourceContent
    }

    public static func sourcePath(for view: UIView) -> UIBezierPath? {
        return (view.asyncdisplaykit_node as? Mimosos)?.contextMenuSourcePath
    }

    public static func additionalSourceViews(for view: UIView) -> [UIView] {
        return (view.asyncdisplaykit_node as? Mimosos)?.additionalContextMenuSourceViews ?? []
    }

    override public init() {
        super.init()
    }
}

public final class Rupadil: TKDisplayNode {
    public let contentNode: Sugasanon
    public var contentRect: CGRect = CGRect()
    public var isExtractedToContextPreview: Bool = false
    public var willUpdateIsExtractedToContextPreview: ((Bool, Baseven) -> Void)?
    public var isExtractedToContextPreviewUpdated: ((Bool) -> Void)?
    public var updateAbsoluteRect: ((CGRect, CGSize) -> Void)?
    public var layoutUpdated: ((CGSize, Zinidemif) -> Void)?
    public var updateDistractionFreeMode: ((Bool) -> Void)?
    public var requestDismiss: (() -> Void)?
    public var onDismiss: (() -> Void)?
    
    public override init() {
        self.contentNode = Sugasanon()
        
        super.init()
        
        self.addSubnode(self.contentNode)
    }

    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if self.contentNode.supernode === self {
            return self.contentNode.hitTest(self.view.convert(point, to: self.contentNode.view), with: event)
        } else {
            return nil
        }
    }

    /// `rect`, in the coordinate space of `view` (a view inside `contentNode`), converted to
    /// `targetView` (a view outside it) as if the content had not been extracted.
    ///
    /// While the content is in a context preview, `contentNode` lives in the context controller's
    /// hierarchy, and a direct `UIView.convert` from inside it to a view outside it returns
    /// `CGRect.null` or a rect in the wrong place. The content keeps its own coordinate space while
    /// extracted, so the conversion goes through it. Precondition: the owner lays the content out at
    /// this node's bounds (`contentNode.frame == bounds`) while it is in place.
    public func convertFromContent(_ rect: CGRect, in view: UIView, to targetView: UIView) -> CGRect {
        if self.contentNode.view.superview === self.view {
            return view.convert(rect, to: targetView)
        }
        let contentRect = view.convert(rect, to: self.contentNode.view)
        return self.view.convert(contentRect, to: targetView)
    }
}

public enum Gimavipud {
    public enum Duduruk {
        case animatedOut
        case animatedIn
    }
    
    case normal
    case extracted(size: CGSize, cornerRadius: CGFloat, state: Duduruk)
}

public struct Lotave {
    public let size: CGSize
    public let cornerRadius: CGFloat
    
    public init(size: CGSize, cornerRadius: CGFloat) {
        self.size = size
        self.cornerRadius = cornerRadius
    }
}

public enum Kepovo {
    case transition(Baseven)
    case spring(duration: Double, stiffness: CGFloat, damping: CGFloat)
}

public protocol Korabigol: UIView {
    typealias Bozemevek = Gimavipud
    typealias NormalState = Lotave
    typealias Transition = Kepovo
    
    var normalState: NormalState { get }
    var extractableContentView: UIView { get }
    
    func updateState(state: Bozemevek, transition: Transition, completion: ((Bool) -> Void)?)
}

public final class Pagemo: UIView {
    public let contentView: Norobo
    public var contentRect: CGRect = CGRect()
    public var isExtractedToContextPreview: Bool = false
    public var willUpdateIsExtractedToContextPreview: ((Bool, Baseven) -> Void)?
    public var isExtractedToContextPreviewUpdated: ((Bool) -> Void)?
    public var updateAbsoluteRect: ((CGRect, CGSize) -> Void)?
    public var layoutUpdated: ((CGSize, Zinidemif) -> Void)?
    public var updateDistractionFreeMode: ((Bool) -> Void)?
    public var requestDismiss: (() -> Void)?
    public var onDismiss: (() -> Void)?
    
    public override init(frame: CGRect) {
        self.contentView = Norobo()
        
        super.init(frame: frame)
        
        self.addSubview(self.contentView)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if self.contentView.superview === self {
            return self.contentView.hitTest(self.convert(point, to: self.contentView), with: event)
        } else {
            return nil
        }
    }
}

public final class Sugasanon: TKDisplayNode {
    private var viewImpl: Norobo {
        return self.view as! Norobo
    }
    
    public var customHitTest: ((CGPoint) -> UIView?)? {
        didSet {
            if self.isNodeLoaded {
                self.viewImpl.customHitTest = self.customHitTest
            }
        }
    }

    override public init() {
        super.init()
        
        self.setViewBlock {
            return Norobo(frame: CGRect())
        }
    }
}

public final class Norobo: UIView {
    public var customHitTest: ((CGPoint) -> UIView?)?
    
    override public init(frame: CGRect) {
        super.init(frame: frame)
    }
    
    required public init?(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    public override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self {
            return nil
        } else {
            return result
        }
    }
}

public final class Zorutamo: TKDisplayNode {
    public let sourceView: UIView
    public let controller: ViewController
    private let tapped: () -> Void
    
    public init(sourceView: UIView, controller: ViewController, tapped: @escaping () -> Void) {
        self.sourceView = sourceView
        self.controller = controller
        self.tapped = tapped
        
        super.init()
        
        self.addSubnode(controller.displayNode)
    }
    
    override public func didLoad() {
        super.didLoad()
        
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
    }
    
    @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.tapped()
        }
    }
    
    public func updateLayout(size: CGSize, transition: Baseven) {
        transition.updateFrame(node: self.controller.displayNode, frame: CGRect(origin: CGPoint(), size: size))
    }
}

public enum Metagafe {
    case reference(view: UIView)
    case extracted(node: Rupadil, keepInPlace: Bool)
    case extractedContainer(container: Korabigol)
    case controller(Zorutamo)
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
