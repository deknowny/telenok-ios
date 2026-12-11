import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkLook
import Tatufin
import TlkAccountHub

public final class Zudedin: ViewController {
    public enum Sizirilur {
        case setup
        case change
    }
    
    private let mode: Sizirilur
    private let blocking: Bool
    
    private var controllerNode: Pekeni {
        return self.displayNode as! Pekeni
    }
    
    private var validLayout: Vilenilo?
    
    private let presentationData: Gasutu
    
    public var proceedWithEmail: ((String) -> Void)?
        
    private let hapticFeedback = HapticFeedback()
    
    public var inProgress: Bool = false {
        didSet {
            self.updateNavigationItems()
            self.controllerNode.inProgress = self.inProgress
        }
    }
    
    private var inBackground = false
    private var inBackgroundDisposable: Zinetu?
    
    public init(context: AccountContext? = nil, presentationData: Gasutu, mode: Sizirilur, blocking: Bool = false, back: @escaping () -> Void) {
        self.presentationData = presentationData
        self.mode = mode
        self.blocking = blocking
        
        super.init(navigationBarPresentationData: Zitaralav(theme: Lakule.navigationBarTheme(presentationData.theme), strings: Nidela(presentationStrings: presentationData.strings)))
        
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        
        self.hasActiveInput = true
        
        self.statusBar.statusBarStyle = presentationData.theme.intro.statusBarStyle.style
        
        self.attemptNavigation = { _ in
            return false
        }
        self.navigationBar?.backPressed = {
            back()
        }
        
        if self.blocking {
            self.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: UIView())
        }
        
        if let context {
            self.inBackgroundDisposable = (context.sharedContext.applicationBindings.applicationInForeground
            |> deliverOnMainQueue).start(next: { [weak self] value in
                guard let self else {
                    return
                }
                let previousValue = self.inBackground
                self.inBackground = value
                
                if !value && previousValue {
                    let _ = (context.engine.notices.getServerProvidedSuggestions(reload: true)
                    |> deliverOnMainQueue).start(next: { [weak self] currentValues in
                        guard let self else {
                            return
                        }
                        if !currentValues.contains(.setupLoginEmail) && !currentValues.contains(.setupLoginEmailBlocking) {
                            self.dismiss()
                        }
                    })
                }
            })
        }
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.inBackgroundDisposable?.dispose()
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Pekeni(strings: self.presentationData.strings, theme: self.presentationData.theme, mode: self.mode)
        self.displayNodeDidLoad()
        
        self.controllerNode.view.disableAutomaticKeyboardHandling = [.forward, .backward]
        
        self.controllerNode.proceedWithEmail = { [weak self] _ in
            self?.nextPressed()
        }
        
    }
    
    override public  func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.controllerNode.activateInput()
    }
    
    func updateNavigationItems() {
        guard let layout = self.validLayout, layout.size.width < 360.0 else {
            return
        }
                        
        if self.inProgress {
            let item = UIBarButtonItem(customDisplayNode: ProgressNavigationButtonNode(color: self.presentationData.theme.rootController.navigationBar.accentTextColor))
            self.navigationItem.rightBarButtonItem = item
        } else {
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Next, style: .done, target: self, action: #selector(self.nextPressed))
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        let hadLayout = self.validLayout != nil
        self.validLayout = layout
        
        if !hadLayout {
            self.updateNavigationItems()
        }
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    @objc(k8ef72d15) private func nextPressed() {
        if self.controllerNode.currentEmail.isEmpty {
            self.hapticFeedback.error()
            self.controllerNode.animateError()
        } else {
            self.proceedWithEmail?(self.controllerNode.currentEmail)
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
