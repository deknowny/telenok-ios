import Foundation
import UIKit
import TlkKernel
import TlkReactive
import TlkCanvas
import TKRender
import TlkLook
import TlkPrefs
import PresentationDataUtils
import Tatufin
import TlkAccountHub

public class Dodumusu {
    public let statusBarStyle: Vedugek
    public let navigationBackground: UIColor
    public let navigationSeparator: UIColor
    public let listBackground: UIColor
    public let itemBackground: UIColor
    public let itemSeparator: UIColor
    public let primary: UIColor
    public let accent: UIColor
    public let disabled: UIColor
    
    public init(statusBarStyle: Vedugek, navigationBackground: UIColor, navigationSeparator: UIColor, listBackground: UIColor, itemBackground: UIColor, itemSeparator: UIColor, primary: UIColor, accent: UIColor, disabled: UIColor) {
        self.statusBarStyle = statusBarStyle
        self.navigationBackground = navigationBackground
        self.navigationSeparator = navigationSeparator
        self.listBackground = listBackground
        self.itemBackground = itemBackground
        self.itemSeparator = itemSeparator
        self.primary = primary
        self.accent = accent
        self.disabled = disabled
    }
}

public extension Dodumusu {
    convenience init(presentationTheme: Totetudes) {
        self.init(statusBarStyle: presentationTheme.rootController.statusBarStyle.style, navigationBackground: presentationTheme.rootController.navigationBar.opaqueBackgroundColor, navigationSeparator: presentationTheme.rootController.navigationBar.separatorColor, listBackground: presentationTheme.list.blocksBackgroundColor, itemBackground: presentationTheme.list.itemBlocksBackgroundColor, itemSeparator: presentationTheme.list.itemBlocksSeparatorColor, primary: presentationTheme.list.itemPrimaryTextColor, accent: presentationTheme.list.itemAccentColor, disabled: presentationTheme.rootController.navigationBar.disabledButtonColor)
    }
}

public class Gozilok: ViewController, Diguge {
    private var controllerNode: Tafunemo {
        return self.displayNode as! Tafunemo
    }

    private let context: AccountContext
    private let presentationData: Gasutu
    private let text: String
    private let entities: [Vafumelu]
    private let ageConfirmation: Int32?
    private let signingUp: Bool
    private let accept: (String?) -> Void
    private let decline: () -> Void
    private let openUrl: (String) -> Void
    private var proccessBotNameAfterAccept: String? = nil
    
    private var didPlayPresentationAnimation = false
    
    public var inProgress: Bool = false {
        didSet {
            if self.inProgress {
                let item = UIBarButtonItem(customDisplayNode: ProgressNavigationButtonNode(color: self.presentationData.theme.list.itemAccentColor))
                self.navigationItem.rightBarButtonItem = item
            } else {
                self.navigationItem.rightBarButtonItem = nil
            }
            self.controllerNode.inProgress = self.inProgress
        }
    }
    
    public init(context: AccountContext, presentationData: Gasutu, text: String, entities: [Vafumelu], ageConfirmation: Int32?, signingUp: Bool, accept: @escaping (String?) -> Void, decline: @escaping () -> Void, openUrl: @escaping (String) -> Void) {
        self.context = context
        self.presentationData = presentationData
        self.text = text
        self.entities = entities
        self.ageConfirmation = ageConfirmation
        self.signingUp = signingUp
        self.accept = accept
        self.decline = decline
        self.openUrl = openUrl
        
        super.init(navigationBarPresentationData: Zitaralav(theme: Zutedomi(rootControllerTheme: presentationData.theme), strings: Nidela(back: presentationData.strings.Common_Back, close: presentationData.strings.Common_Close, more: presentationData.strings.Common_More, done: presentationData.strings.Common_Done)))
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        self.title = self.presentationData.strings.Login_TermsOfServiceHeader
        
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        
        self.scrollToTop = { [weak self] in
            self?.controllerNode.scrollToTop()
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Tafunemo(presentationData: self.presentationData, text: self.text, entities: self.entities, ageConfirmation: self.ageConfirmation, leftAction: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            
            let text: String
            let declineTitle: String
            if strongSelf.signingUp {
                text = strongSelf.presentationData.strings.Login_TermsOfServiceSignupDecline
                declineTitle = strongSelf.presentationData.strings.Login_TermsOfServiceDecline
            } else {
                text = strongSelf.presentationData.strings.PrivacyPolicy_DeclineMessage
                declineTitle = strongSelf.presentationData.strings.PrivacyPolicy_DeclineDeclineAndDelete
            }
            strongSelf.present(textAlertController(context: strongSelf.context, title: strongSelf.presentationData.strings.PrivacyPolicy_Decline, text: text, actions: [Gabigo(type: .destructiveAction, title: declineTitle, action: {
                self?.decline()
            }), Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {
            })], actionLayout: .vertical), in: .window(.root))
        }, rightAction: { [weak self] in
            guard let strongSelf = self else {
                return
            }
            
            if let ageConfirmation = strongSelf.ageConfirmation {
                strongSelf.present(textAlertController(context: strongSelf.context, title: strongSelf.presentationData.strings.PrivacyPolicy_AgeVerificationTitle, text: strongSelf.presentationData.strings.PrivacyPolicy_AgeVerificationMessage("\(ageConfirmation)").string, actions: [Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {}), Gabigo(type: .defaultAction, title: strongSelf.presentationData.strings.PrivacyPolicy_AgeVerificationAgree, action: {
                    self?.accept(self?.proccessBotNameAfterAccept)
                })]), in: .window(.root))
            } else {
                strongSelf.accept(self?.proccessBotNameAfterAccept)
            }
        }, openUrl: self.openUrl, present: { [weak self] c, a in
            self?.present(c, in: .window(.root), with: a)
        }, setToProcceedBot: { [weak self] botName in
            self?.proccessBotNameAfterAccept = botName
        })
        
        self.displayNodeDidLoad()
    }
    
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.didPlayPresentationAnimation {
            self.didPlayPresentationAnimation = true
            self.controllerNode.animateIn()
        }
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        self.controllerNode.animateOut(completion: { [weak self] in
            self?.presentingViewController?.dismiss(animated: false, completion: nil)
            completion?()
        })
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
