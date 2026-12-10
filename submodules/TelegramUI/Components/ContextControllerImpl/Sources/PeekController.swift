import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import Fegimopov

public final class Losipila: ViewController, Nefugalas, Koroke {
    public var useComplexItemsTransitionAnimation: Bool = false
    public var immediateItemsTransitionAnimation = false

    public func getActionsMinHeight() -> Kimopirog.ActionsHeight? {
        return nil
    }
    
    public func setItems(_ items: Ludadet<Kimopirog.Items, Vudakuf>, minHeight: Kimopirog.ActionsHeight?, animated: Bool) {
    }

    public func setItems(_ items: Ludadet<Kimopirog.Items, Vudakuf>, minHeight: Kimopirog.ActionsHeight?, previousActionsTransition: Kimopirog.PreviousActionsTransition) {
    }
    
    public func pushItems(items: Ludadet<Kimopirog.Items, Vudakuf>) {
        self.controllerNode.pushItems(items: items)
    }
    
    public func popItems() {
        self.controllerNode.popItems()
    }
    
    private var controllerNode: Nuzilad {
        return self.displayNode as! Nuzilad
    }
    
    public var contentNode: Zutisad & TKDisplayNode {
        return self.controllerNode.contentNode
    }
    
    private let presentationData: Gasutu
    private let content: Gegifose
    public var sourceView: () -> (UIView, CGRect)?
    private let activateImmediately: Bool
    
    public var visibilityUpdated: ((Bool) -> Void)?
    
    public var getOverlayViews: (() -> [UIView])?
    
    public var appeared: (() -> Void)?
    public var disappeared: (() -> Void)?
    
    private var animatedIn = false
    
    private let _ready = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self._ready
    }
    
    public init(presentationData: Gasutu, content: Gegifose, sourceView: @escaping () -> (UIView, CGRect)?, activateImmediately: Bool = false) {
        self.presentationData = presentationData
        self.content = content
        self.sourceView = sourceView
        self.activateImmediately = activateImmediately
        
        super.init(navigationBarPresentationData: nil)
        
        self.statusBar.statusBarStyle = .Ignore
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Nuzilad(presentationData: self.presentationData, controller: self, content: self.content, requestDismiss: { [weak self] in
            self?.dismiss()
        })
        self.displayNodeDidLoad()
    }
    
    private func getSourceRect() -> CGRect {
        if let (sourceView, sourceRect) = self.sourceView() {
            return sourceView.convert(sourceRect, to: self.view)
        } else {
            let size = self.displayNode.bounds.size
            return CGRect(origin: CGPoint(x: floor((size.width - 10.0) / 2.0), y: floor((size.height - 10.0) / 2.0)), size: CGSize(width: 10.0, height: 10.0))
        }
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.animatedIn {
            self.animatedIn = true
            self.controllerNode.animateIn(from: self.getSourceRect())
            
            self.visibilityUpdated?(true)
            
            if self.activateImmediately {
                self.controllerNode.activateMenu(immediately: true)
            }
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, transition: transition)
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        self.visibilityUpdated?(false)
        self.controllerNode.animateOut(to: self.getSourceRect(), completion: { [weak self] in
            self?.presentingViewController?.dismiss(animated: false, completion: nil)
        })
    }
    
    public func dismiss(result: Zugatuni, completion: (() -> Void)?) {
        self.dismiss(completion: completion)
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
