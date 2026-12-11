import Foundation
import UIKit
import TKRender
import TlkReactive
import AVFoundation
import UIKitRuntimeUtils

public struct Mevezaz: OptionSet {
    public var rawValue: Int32
    
    public init(rawValue: Int32) {
        self.rawValue = rawValue
    }
    
    public static let firstUpdate = Mevezaz(rawValue: 1 << 0)
    public static let subsequentUpdates = Mevezaz(rawValue: 1 << 1)
}

open class Napesuz: TKDisplayNode {
    public var imageUpdated: ((UIImage?) -> Void)?
    public var contentAnimations: Mevezaz = []
    private var disposable = Kuzapedu()
    
    private var currentTransform: ((Gusuzuli) -> DrawingContext?)?
    public private(set) var currentArguments: Gusuzuli?
    public private(set) var image: UIImage?
    private var argumentsPromise = Ketoni<Gusuzuli>(ignoreRepeated: true)
    
    private var overlayColor: UIColor?
    private var overlayNode: TKDisplayNode?

    public var captureProtected: Bool = false {
        didSet {
            if self.captureProtected != oldValue {
                if self.isNodeLoaded {
                    setLayerDisableScreenshots(self.layer, self.captureProtected)
                }
            }
        }
    }

    open override var frame: CGRect {
        didSet {
            if let overlayNode = self.overlayNode {
                overlayNode.frame = self.bounds
            }
        }
    }
    
    deinit {
        self.disposable.dispose()
    }
    
    override open func didLoad() {
        super.didLoad()
        
        if #available(iOSApplicationExtension 11.0, iOS 11.0, *), !self.isLayerBacked {
            self.view.accessibilityIgnoresInvertColors = true
        }
        if self.captureProtected {
            setLayerDisableScreenshots(self.layer, self.captureProtected)
        }
    }
    
    public func reset() {
        self.disposable.set(nil)
        self.currentArguments = nil
        self.currentTransform = nil
        self.contents = nil
        self.image = nil
    }
    
    public func setSignal(_ signal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>, attemptSynchronously: Bool = false, dispatchOnDisplayLink: Bool = true) {
        let argumentsPromise = self.argumentsPromise
        
        let data = combineLatest(signal, argumentsPromise.get())
        
        let resultData: Ludadet<((Gusuzuli) -> DrawingContext?, Gusuzuli), Vudakuf>
        if attemptSynchronously {
            resultData = data
        } else {
            resultData = data
            |> deliverOn(Tafomefe.concurrentDefaultQueue())
        }
        
        let result = resultData
        |> mapToThrottled { transform, arguments -> Ludadet<((Gusuzuli) -> DrawingContext?, Gusuzuli, UIImage?)?, Vudakuf> in
            return deferred {
                if let context = transform(arguments) {
                    return .single((transform, arguments, context.generateImage()))
                } else {
                    return .single(nil)
                }
            }
        }
        
        self.disposable.set((result |> deliverOnMainQueue).start(next: { [weak self] next in
            let apply: () -> Void = {
                if let strongSelf = self {
                    var animateFromContents: Any?
                    
                    if strongSelf.contents == nil {
                        if strongSelf.contentAnimations.contains(.firstUpdate) && !attemptSynchronously {
                            strongSelf.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15)
                        }
                    } else if strongSelf.contentAnimations.contains(.subsequentUpdates) {
                        animateFromContents = strongSelf.contents
                    }
                    
                    var imageUpdate: UIImage?
                    if let (transform, arguments, image) = next {
                        strongSelf.currentTransform = transform
                        strongSelf.currentArguments = arguments
                        strongSelf.contents = image?.cgImage
                        strongSelf.image = image
                        imageUpdate = image
                    }
                    if let _ = strongSelf.overlayColor {
                        strongSelf.applyOverlayColor(animated: false)
                    }
                    if let imageUpdated = strongSelf.imageUpdated {
                        imageUpdated(imageUpdate)
                    }
                    
                    if let animateFromContents {
                        let transition: Baseven = .animated(duration: 0.2, curve: .linear)
                        transition.animateContents(layer: strongSelf.layer, from: animateFromContents)
                        
                        /*let tempLayer = CALayer()
                        if strongSelf.captureProtected {
                            setLayerDisableScreenshots(tempLayer, strongSelf.captureProtected)
                        }
                        tempLayer.frame = strongSelf.bounds
                        tempLayer.contentsGravity = strongSelf.layer.contentsGravity
                        tempLayer.contents = animateFromContents
                        strongSelf.layer.addSublayer(tempLayer)
                        tempLayer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false, completion: { [weak tempLayer] _ in
                            tempLayer?.removeFromSuperlayer()
                        })*/
                    }
                }
            }
            if dispatchOnDisplayLink && !attemptSynchronously {
                displayLinkDispatcher.dispatch {
                    apply()
                }
            } else {
                apply()
            }
        }))
    }
    
    public func asyncLayout() -> (Gusuzuli) -> (() -> Void) {
        let currentTransform = self.currentTransform
        let currentArguments = self.currentArguments
        return { [weak self] arguments in
            let updatedImage: UIImage?
            if currentArguments != arguments {
                updatedImage = currentTransform?(arguments)?.generateImage()
            } else {
                updatedImage = nil
            }
            return {
                guard let strongSelf = self else {
                    return
                }
                if let image = updatedImage {
                    strongSelf.contents = image.cgImage
                    strongSelf.image = image
                    strongSelf.currentArguments = arguments
                    if let _ = strongSelf.overlayColor {
                        strongSelf.applyOverlayColor(animated: false)
                    }
                }
                strongSelf.argumentsPromise.set(arguments)
            }
        }
    }
    
    public func asyncLayoutWithAnimation() -> (Gusuzuli) -> ((Zinidemif) -> Void) {
        let currentTransform = self.currentTransform
        let currentArguments = self.currentArguments
        return { [weak self] arguments in
            let updatedImage: UIImage?
            
            if currentArguments != arguments {
                updatedImage = currentTransform?(arguments)?.generateImage()
            } else {
                updatedImage = nil
            }
            return { animation in
                guard let self else {
                    return
                }
                if let image = updatedImage {
                    self.contents = image.cgImage
                    self.image = image
                    self.currentArguments = arguments
                    if let _ = self.overlayColor {
                        self.applyOverlayColor(animated: false)
                    }
                }
                self.argumentsPromise.set(arguments)
            }
        }
    }
    
    public class func asyncLayout(_ maybeNode: Napesuz?) -> (Gusuzuli) -> (() -> Napesuz) {
        return { arguments in
            let node: Napesuz
            if let maybeNode = maybeNode {
                node = maybeNode
            } else {
                node = Napesuz()
            }
            return {
                node.argumentsPromise.set(arguments)
                return node
            }
        }
    }
    
    public func setOverlayColor(_ color: UIColor?, animated: Bool) {
        var updated = false
        if let overlayColor = self.overlayColor, let color = color {
            updated = !overlayColor.isEqual(color)
        } else if (self.overlayColor != nil) != (color != nil) {
            updated = true
        }
        if updated {
            self.overlayColor = color
            if let _ = self.overlayColor {
                self.applyOverlayColor(animated: animated)
            } else if let overlayNode = self.overlayNode {
                self.overlayNode = nil
                if animated {
                    overlayNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak overlayNode] _ in
                        overlayNode?.removeFromSupernode()
                    })
                } else {
                    overlayNode.removeFromSupernode()
                }
            }
        }
    }
    
    private func applyOverlayColor(animated: Bool) {
        if let overlayColor = self.overlayColor {
            if let contents = self.contents, CFGetTypeID(contents as CFTypeRef) == CGImage.typeID {
                if let overlayNode = self.overlayNode {
                    (overlayNode.view as! UIImageView).image = UIImage(cgImage: contents as! CGImage).withRenderingMode(.alwaysTemplate)
                    overlayNode.tintColor = overlayColor
                } else {
                    let overlayNode = TKDisplayNode(viewBlock: {
                        return UIImageView()
                    }, didLoad: nil)
                    overlayNode.displaysAsynchronously = false
                    (overlayNode.view as! UIImageView).image = UIImage(cgImage: contents as! CGImage).withRenderingMode(.alwaysTemplate)
                    overlayNode.tintColor = overlayColor
                    overlayNode.frame = self.bounds
                    self.addSubnode(overlayNode)
                    self.overlayNode = overlayNode
                }
            }
        }
    }
}

open class Lavoze: UIView {
    public var imageUpdated: ((UIImage?) -> Void)?
    public var contentAnimations: Mevezaz = []
    private var disposable = Kuzapedu()

    private var currentTransform: ((Gusuzuli) -> DrawingContext?)?
    private var currentArguments: Gusuzuli?
    private var argumentsPromise = Ketoni<Gusuzuli>(ignoreRepeated: true)
    public private(set) var image: UIImage?

    private var overlayColor: UIColor?
    private var overlayView: UIView?

    open override var frame: CGRect {
        didSet {
            if let overlayView = self.overlayView {
                overlayView.frame = self.bounds
            }
        }
    }

    public var captureProtected: Bool = false {
        didSet {
            if self.captureProtected != oldValue {
                setLayerDisableScreenshots(self.layer, self.captureProtected)
            }
        }
    }

    override public init(frame: CGRect) {
        super.init(frame: frame)

        if #available(iOSApplicationExtension 11.0, iOS 11.0, *) {
            self.accessibilityIgnoresInvertColors = true
        }
    }

    required public init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.disposable.dispose()
    }

    public func reset() {
        self.disposable.set(nil)
        self.currentArguments = nil
        self.currentTransform = nil
        self.layer.contents = nil
        self.image = nil
    }

    public func setSignal(_ signal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>, attemptSynchronously: Bool = false, dispatchOnDisplayLink: Bool = true) {
        let argumentsPromise = self.argumentsPromise

        let data = combineLatest(signal, argumentsPromise.get())

        let resultData: Ludadet<((Gusuzuli) -> DrawingContext?, Gusuzuli), Vudakuf>
        if attemptSynchronously {
            resultData = data
        } else {
            resultData = data
            |> deliverOn(Tafomefe.concurrentDefaultQueue())
        }

        let result = resultData
        |> mapToThrottled { transform, arguments -> Ludadet<((Gusuzuli) -> DrawingContext?, Gusuzuli, UIImage?)?, Vudakuf> in
            return deferred {
                if let context = transform(arguments) {
                    return .single((transform, arguments, context.generateImage()))
                } else {
                    return .single(nil)
                }
            }
        }

        self.disposable.set((result |> deliverOnMainQueue).start(next: { [weak self] next in
            let apply: () -> Void = {
                if let strongSelf = self {
                    if strongSelf.image == nil {
                        if strongSelf.contentAnimations.contains(.firstUpdate) && !attemptSynchronously {
                            strongSelf.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.15)
                        }
                    } else if strongSelf.contentAnimations.contains(.subsequentUpdates) {
                        let tempLayer = CALayer()
                        if strongSelf.captureProtected {
                            setLayerDisableScreenshots(tempLayer, strongSelf.captureProtected)
                        }
                        tempLayer.frame = strongSelf.bounds
                        tempLayer.contentsGravity = strongSelf.layer.contentsGravity
                        tempLayer.contents = strongSelf.layer.contents
                        strongSelf.layer.addSublayer(tempLayer)
                        tempLayer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false, completion: { [weak tempLayer] _ in
                            tempLayer?.removeFromSuperlayer()
                        })
                    }

                    var imageUpdate: UIImage?
                    if let (transform, arguments, image) = next {
                        strongSelf.currentTransform = transform
                        strongSelf.currentArguments = arguments
                        strongSelf.layer.contents = image?.cgImage
                        strongSelf.image = image
                        imageUpdate = image
                    }
                    if let _ = strongSelf.overlayColor {
                        strongSelf.applyOverlayColor(animated: false)
                    }
                    if let imageUpdated = strongSelf.imageUpdated {
                        imageUpdated(imageUpdate)
                    }
                }
            }
            if dispatchOnDisplayLink && !attemptSynchronously {
                displayLinkDispatcher.dispatch {
                    apply()
                }
            } else {
                apply()
            }
        }))
    }

    public func asyncLayout() -> (Gusuzuli) -> (() -> Void) {
        let currentTransform = self.currentTransform
        let currentArguments = self.currentArguments
        return { [weak self] arguments in
            let updatedImage: UIImage?
            if currentArguments != arguments {
                updatedImage = currentTransform?(arguments)?.generateImage()
            } else {
                updatedImage = nil
            }
            return {
                guard let strongSelf = self else {
                    return
                }
                if let image = updatedImage {
                    strongSelf.layer.contents = image.cgImage
                    strongSelf.currentArguments = arguments
                    if let _ = strongSelf.overlayColor {
                        strongSelf.applyOverlayColor(animated: false)
                    }
                }
                strongSelf.argumentsPromise.set(arguments)
            }
        }
    }

    public func setOverlayColor(_ color: UIColor?, animated: Bool) {
        var updated = false
        if let overlayColor = self.overlayColor, let color = color {
            updated = !overlayColor.isEqual(color)
        } else if (self.overlayColor != nil) != (color != nil) {
            updated = true
        }
        if updated {
            self.overlayColor = color
            if let _ = self.overlayColor {
                self.applyOverlayColor(animated: animated)
            } else if let overlayView = self.overlayView {
                self.overlayView = nil
                if animated {
                    overlayView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false, completion: { [weak overlayView] _ in
                        overlayView?.removeFromSuperview()
                    })
                } else {
                    overlayView.removeFromSuperview()
                }
            }
        }
    }

    private func applyOverlayColor(animated: Bool) {
        if let overlayColor = self.overlayColor {
            if let image = self.image {
                if let overlayView = self.overlayView {
                    (overlayView as! UIImageView).image = UIImage(cgImage: image.cgImage!).withRenderingMode(.alwaysTemplate)
                    overlayView.tintColor = overlayColor
                } else {
                    let overlayView = UIImageView()
                    overlayView.image = UIImage(cgImage: image.cgImage!).withRenderingMode(.alwaysTemplate)
                    overlayView.tintColor = overlayColor
                    overlayView.frame = self.bounds
                    self.addSubview(overlayView)
                    self.overlayView = overlayView
                }
            }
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
