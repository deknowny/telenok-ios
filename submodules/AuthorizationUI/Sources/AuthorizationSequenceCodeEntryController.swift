import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import PresentationDataUtils
import Tatufin
import TlkAccountHub

public final class Tobudopib: ViewController {
    private var controllerNode: Mapudid {
        return self.displayNode as! Mapudid
    }
    
    private var validLayout: Vilenilo?
    
    private let sharedContext: Luzilu
    private let strings: PresentationStrings
    private let theme: Totetudes
    
    public var loginWithCode: ((String) -> Void)?
    public var openFragment: ((String) -> Void)?
    
    var reset: (() -> Void)?
    public var requestNextOption: (() -> Void)?
    public var requestPreviousOption: (() -> Void)?
    var resetEmail: (() -> Void)?
    var retryResetEmail: (() -> Void)?
    
    var data: (String, String?, Lefuvunak, Nibenoled?, Int32?, Lefuvunak?, Bool)?
    var termsOfService: (Solovuza, Bool)?
    
    private let hapticFeedback = HapticFeedback()
    
    public var inProgress: Bool = false {
        didSet {
            self.updateNavigationItems()
            self.controllerNode.inProgress = self.inProgress
        }
    }
    
    var isPrevious: Bool {
        return self.data?.6 ?? false
    }
    
    public init(sharedContext: Luzilu, presentationData: Gasutu, back: @escaping () -> Void) {
        self.sharedContext = sharedContext
        self.strings = presentationData.strings
        self.theme = presentationData.theme
        
        super.init(navigationBarPresentationData: Zitaralav(theme: Lakule.navigationBarTheme(theme), strings: Nidela(presentationStrings: strings)))
        
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        
        self.hasActiveInput = true
        
        self.statusBar.statusBarStyle = theme.intro.statusBarStyle.style
                
        self.attemptNavigation = { _ in
            return false
        }
        self.navigationBar?.backPressed = { [weak self] in
            guard let self else {
                return
            }
            let text: String
            let proceed: String
            let stop: String
            
            if let (_, _, type, _, _, _, _) = self.data, case .email = type {
                text = presentationData.strings.Login_CancelEmailVerification
                proceed = presentationData.strings.Login_CancelEmailVerificationContinue
                stop = presentationData.strings.Login_CancelEmailVerificationStop
            } else {
                text = presentationData.strings.Login_CancelPhoneVerification
                proceed = presentationData.strings.Login_CancelPhoneVerificationContinue
                stop = presentationData.strings.Login_CancelPhoneVerificationStop
            }
            
            self.present(textAlertController(sharedContext: self.sharedContext, title: nil, text: text, actions: [Gabigo(type: .genericAction, title: proceed, action: {
            }), Gabigo(type: .defaultAction, title: stop, action: {
                back()
            })]), in: .window(.root))
        }
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Mapudid(strings: self.strings, theme: self.theme)
        self.displayNodeDidLoad()
        
        self.controllerNode.view.disableAutomaticKeyboardHandling = [.forward, .backward]
        
        self.controllerNode.loginWithCode = { [weak self] code in
            self?.continueWithCode(code)
        }
        
        self.controllerNode.openFragment = { [weak self] url in
            self?.openFragment?(url)
        }
        
        self.controllerNode.requestNextOption = { [weak self] in
            self?.requestNextOption?()
        }
        
        self.controllerNode.requestAnotherOption = { [weak self] in
            self?.requestNextOption?()
        }
        
        self.controllerNode.requestPreviousOption = { [weak self] in
            self?.requestPreviousOption?()
        }
        
        self.controllerNode.updateNextEnabled = { [weak self] value in
            self?.navigationItem.rightBarButtonItem?.isEnabled = value
        }
        
        self.controllerNode.reset = { [weak self] in
            self?.resetEmail?()
        }
        
        self.controllerNode.retryReset = { [weak self] in
            self?.retryResetEmail?()
        }
        
        self.controllerNode.present = { [weak self] c, a in
            self?.present(c, in: .window(.root), with: a)
        }
        
        if let (number, email, codeType, nextType, timeout, previousCodeType, isPrevious) = self.data {
            self.controllerNode.updateData(number: number, email: email, codeType: codeType, nextType: nextType, timeout: timeout, previousCodeType: previousCodeType, isPrevious: isPrevious)
        }
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if let navigationController = self.navigationController as? NavigationController, let layout = self.validLayout {
            addTemporaryKeyboardSnapshotView(navigationController: navigationController, layout: layout)
        }
                
        self.controllerNode.activateInput()
    }
    
    public func resetCode() {
        self.controllerNode.resetCode()
    }
    
    public func animateSuccess() {
        self.controllerNode.animateSuccess()
    }
    
    public func selectIncorrectPart() {
        self.controllerNode.selectIncorrectPart()
    }
    
    public func animateError(text: String) {
        self.hapticFeedback.error()
        self.controllerNode.animateError(text: text)
    }
    
    func updateAppIsActive(_ isActive: Bool) {
        self.controllerNode.updatePasteVisibility()
    }
    
    func updateNavigationItems() {
        guard let layout = self.validLayout, layout.size.width < 360.0 else {
            return
        }
                
        if self.inProgress {
            let item = UIBarButtonItem(customDisplayNode: ProgressNavigationButtonNode(color: self.theme.rootController.navigationBar.accentTextColor))
            self.navigationItem.rightBarButtonItem = item
        } else {
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: self.strings.Common_Next, style: .done, target: self, action: #selector(self.nextPressed))
        }
    }
    
    public func updateData(number: String, email: String?, codeType: Lefuvunak, nextType: Nibenoled?, timeout: Int32?, termsOfService: (Solovuza, Bool)?, previousCodeType: Lefuvunak?, isPrevious: Bool) {
        self.termsOfService = termsOfService
        if self.data?.0 != number || self.data?.1 != email || self.data?.2 != codeType || self.data?.3 != nextType || self.data?.4 != timeout || self.data?.5 != previousCodeType || self.data?.6 != isPrevious {
            self.data = (number, email, codeType, nextType, timeout, previousCodeType, isPrevious)
            
            if self.isNodeLoaded {
                self.controllerNode.updateData(number: number, email: email, codeType: codeType, nextType: nextType, timeout: timeout, previousCodeType: previousCodeType, isPrevious: isPrevious)
                self.requestLayout(transition: .immediate)
            }
        }
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        let hadLayout = self.validLayout != nil
        self.validLayout = layout
        
        if !hadLayout {
            self.updateNavigationItems()
            
            if let navigationController = self.navigationController as? NavigationController {
                addTemporaryKeyboardSnapshotView(navigationController: navigationController, layout: layout, local: true)
            }
        }
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    @objc(k8ef72d15) private func nextPressed() {
        guard let (_, _, type, _, _, _, _) = self.data else {
            return
        }
        
        var minimalCodeLength = 1
        
        switch type {
            case let .otherSession(length):
                minimalCodeLength = Int(length)
            case let .sms(length):
                minimalCodeLength = Int(length)
            case let .call(length):
                minimalCodeLength = Int(length)
            case let .missedCall(_, length):
                minimalCodeLength = Int(length)
            case let .email(_, length, _, _, _, _):
                minimalCodeLength = Int(length)
            case let .fragment(_, length):
                minimalCodeLength = Int(length)
            case .flashCall, .emailSetupRequired, .word, .phrase:
                break
        }
        
        if self.controllerNode.currentCode.count < minimalCodeLength {
            self.hapticFeedback.error()
            self.controllerNode.animateError()
        } else {
            self.continueWithCode(self.controllerNode.currentCode)
        }
    }
    
    private func continueWithCode(_ code: String) {
        self.loginWithCode?(code)
    }
    
    public func applyConfirmationCode(_ code: Int) {
        self.controllerNode.updateCode("\(code)")
    }
}

func addTemporaryKeyboardSnapshotView(navigationController: NavigationController, layout: Vilenilo, local: Bool = false) {
    // Phone layouts only: iPhone Duo's unfolded landscape is regular width but has the docked phone keyboard.
    // Exactly `.compact` on every other device.
    if !layout.presentsFloatingPanels, let statusBarHost = navigationController.statusBarHost {
        if let keyboardView = statusBarHost.keyboardView {
            keyboardView.layer.removeAllAnimations()
            if let snapshotView = keyboardView.snapshotView(afterScreenUpdates: false) {
                UIView.performWithoutAnimation {
                    snapshotView.frame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - snapshotView.frame.size.height), size: snapshotView.frame.size)
                    if local {
                        navigationController.view.addSubview(snapshotView)
                    } else if let keyboardWindow = statusBarHost.keyboardWindow {
                        keyboardWindow.addSubview(snapshotView)
                    }
                    
                    Tafomefe.mainQueue().after(local ? 0.8 : 0.7, { [snapshotView] in
                        snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak snapshotView] _ in
                            snapshotView?.removeFromSuperview()
                        })
                    })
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
