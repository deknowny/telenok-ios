import Foundation
import UIKit
import TKRender

public enum Berige {
    case custom
    case modal
}

private func passControllerAppearanceAnimated(presentation: Berige) -> Bool {
    switch presentation {
        case .custom:
            return false
        case .modal:
            return true
    }
}

open class Lavapi: ViewController {
    private let legacyController: UIViewController
    private let presentation: Berige
    
    private var controllerNode: Subazukaz {
        return self.displayNode as! Subazukaz
    }
    private var loadedController = false
    
    var controllerLoaded: (() -> Void)?
    
    private let asPresentable = true
    
    public init(legacyController: UIViewController, presentation: Berige) {
        self.legacyController = legacyController
        self.presentation = presentation
        
        super.init(navigationBarPresentationData: nil)
        
        /*legacyController.navigation_setDismiss { [weak self] in
            self?.dismiss()
        }*/
        if !asPresentable {
            self.addChild(legacyController)
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override open func loadDisplayNode() {
        self.displayNode = Subazukaz()
    }
    
    override open func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if self.ignoreAppearanceMethodInvocations() {
            return
        }
        
        if !loadedController && !asPresentable {
            loadedController = true

            self.controllerNode.controllerView = self.legacyController.view
            self.controllerNode.view.addSubview(self.legacyController.view)
            self.legacyController.didMove(toParent: self)
            
            if let controllerLoaded = self.controllerLoaded {
                controllerLoaded()
            }
        }
        
        if !asPresentable {
            self.legacyController.viewWillAppear(animated && passControllerAppearanceAnimated(presentation: self.presentation))
        }
    }
    
    override open func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if self.ignoreAppearanceMethodInvocations() {
            return
        }
        
        if !asPresentable {
            self.legacyController.viewWillDisappear(animated && passControllerAppearanceAnimated(presentation: self.presentation))
        }
    }
    
    override open func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if self.ignoreAppearanceMethodInvocations() {
            return
        }
        
        if asPresentable {
            if !loadedController {
                loadedController = true
                //self.legacyController.modalPresentationStyle = .currentContext
                self.present(self.legacyController, animated: false, completion: nil)
            }
        } else {
            switch self.presentation {
                case .modal:
                    self.controllerNode.animateModalIn()
                    self.legacyController.viewDidAppear(true)
                case .custom:
                    self.legacyController.viewDidAppear(animated)
            }
        }
    }
    
    override open func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        if !self.asPresentable {
            self.legacyController.viewDidDisappear(animated && passControllerAppearanceAnimated(presentation: self.presentation))
        }
    }
    
    override open func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    override open func dismiss(completion: (() -> Void)? = nil) {
        switch self.presentation {
            case .modal:
                self.controllerNode.animateModalOut { [weak self] in
                    /*if let controller = self?.legacyController as? TGViewController {
                        controller.didDismiss()
                    } else if let controller = self?.legacyController as? TGNavigationController {
                        controller.didDismiss()
                    }*/
                    self?.presentingViewController?.dismiss(animated: false, completion: completion)
                }
            case .custom:
                /*if let controller = self.legacyController as? TGViewController {
                    controller.didDismiss()
                } else if let controller = self.legacyController as? TGNavigationController {
                    controller.didDismiss()
                }*/
                self.presentingViewController?.dismiss(animated: false, completion: completion)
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
