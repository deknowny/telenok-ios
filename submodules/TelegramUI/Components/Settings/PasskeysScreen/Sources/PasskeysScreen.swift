import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkLook
import Zezepati
import Ludamepim
import Fimevuvi
import Semada
import Derukup
import Dufate
import TlkAccountHub
import AuthenticationServices
import PresentationDataUtils

final class Fozuge: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let displaySkip: Bool
    let initialPasskeysData: [Lilililot]?
    let forceCreate: Bool
    let passkeysDataUpdated: ([Lilililot]) -> Void
    let completion: () -> Void
    let cancel: () -> Void
    
    init(
        context: AccountContext,
        displaySkip: Bool,
        initialPasskeysData: [Lilililot]?,
        forceCreate: Bool,
        passkeysDataUpdated: @escaping ([Lilililot]) -> Void,
        completion: @escaping () -> Void,
        cancel: @escaping () -> Void
    ) {
        self.context = context
        self.displaySkip = displaySkip
        self.initialPasskeysData = initialPasskeysData
        self.forceCreate = forceCreate
        self.passkeysDataUpdated = passkeysDataUpdated
        self.completion = completion
        self.cancel = cancel
    }
    
    static func ==(lhs: Fozuge, rhs: Fozuge) -> Bool {
        return true
    }
    
    class Zezivadut: UIView, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding {
        private var intro: Giludokuf<Empty>?
        private var list: Giludokuf<Empty>?
        private var activityIndicator: UIActivityIndicatorView?

        private var component: Fozuge?
        private var environment: EnvironmentType?
        private weak var state: Ritovar?

        private var passkeysData: [Lilililot]?
        private var loadPasskeysDataDisposable: Zinetu?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.loadPasskeysDataDisposable?.dispose()
        }
        
        func authorizationController(controller: ASAuthorizationController, didCompleteWithAuthorization authorization: ASAuthorization) {
            Task { @MainActor [weak self] in
                guard let self, let component = self.component else {
                    return
                }
                
                let encodeBase64URL: (Data) -> String = { data in
                    var string = data.base64EncodedString()
                    string = string
                        .replacingOccurrences(of: "+", with: "-")
                        .replacingOccurrences(of: "/", with: "_")
                    string = string.replacingOccurrences(of: "=", with: "")
                    return string
                }
                
                if #available(iOS 17.0, *) {
                    if let credential = authorization.credential as? ASAuthorizationPlatformPublicKeyCredentialRegistration {
                        if let clientData = String(data: credential.rawClientDataJSON, encoding: .utf8), let attestationObject = credential.rawAttestationObject {
                            let passkey = await component.context.engine.auth.requestCreatePasskey(id: encodeBase64URL(credential.credentialID), clientData: clientData, attestationObject: attestationObject).get()
                            if let passkey {
                                if self.passkeysData == nil {
                                    self.passkeysData = []
                                }
                                self.passkeysData?.insert(passkey, at: 0)
                                component.passkeysDataUpdated(self.passkeysData ?? [])
                                self.state?.updated(transition: .easeInOut(duration: 0.25))
                            }
                        }
                    }
                }
            }
        }

        func authorizationController(controller: ASAuthorizationController, didCompleteWithError error: any Error) {
            
        }
        
        func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
            guard let windowScene = self.window?.windowScene else {
                preconditionFailure(file: #fileID)
            }
            return ASPresentationAnchor(windowScene: windowScene)
        }

        private func createPasskey() {
            if #available(iOS 15.0, *) {
                Task { @MainActor [weak self] in
                    guard let self, let component = self.component else {
                        return
                    }
                    
                    let decodeBase64: (String) -> Data? = { string in
                        var string = string.replacingOccurrences(of: "-", with: "+")
                            .replacingOccurrences(of: "_", with: "/")
                        while string.count % 4 != 0 {
                            string.append("=")
                        }
                        return Data(base64Encoded: string)
                    }
                    
                    guard let registrationData = await component.context.engine.auth.requestPasskeyRegistration().get()?.data(using: .utf8) else {
                        return
                    }
                    guard let params = try? JSONSerialization.jsonObject(with: registrationData) as? [String: Any] else {
                        return
                    }
                    guard let pkDict = params["publicKey"] as? [String: Any] else {
                        return
                    }
                    guard let rp = pkDict["rp"] as? [String: Any] else {
                        return
                    }
                    guard let relyingPartyIdentifier = rp["id"] as? String else {
                        return
                    }
                    guard let challengeBase64 = pkDict["challenge"] as? String else {
                        return
                    }
                    guard let challengeData = decodeBase64(challengeBase64) else {
                        return
                    }
                    guard let user = pkDict["user"] as? [String: Any] else {
                        return
                    }
                    guard let userIdData = user["id"] as? String else {
                        return
                    }
                    guard let userId = decodeBase64(userIdData) else {
                        return
                    }
                    guard let userName = user["name"] as? String else {
                        return
                    }
                    
                    let platformProvider = ASAuthorizationPlatformPublicKeyCredentialProvider(relyingPartyIdentifier: relyingPartyIdentifier)
                    let platformKeyRequest = platformProvider.createCredentialRegistrationRequest(challenge: challengeData, name: userName, userID: userId)
                    let authController = ASAuthorizationController(authorizationRequests: [platformKeyRequest])
                    authController.delegate = self
                    authController.presentationContextProvider = self
                    authController.performRequests()
                    
                    component.completion()
                }
            }
        }
        
        private func displayDeletePasskey(id: String) {
            guard let component = self.component, let environment = self.environment, let controller = environment.controller() else {
                return
            }
            let alertController = textAlertController(
                context: component.context,
                title: environment.strings.Passkeys_DeleteAlert_Title,
                text: environment.strings.Passkeys_DeleteAlert_Text,
                actions: [
                    Gabigo(type: .genericAction, title: environment.strings.Common_Cancel, action: {}),
                    Gabigo(type: .destructiveAction, title: environment.strings.Passkeys_DeleteAlert_Action, action: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.deletePasskey(id: id)
                    })
                ]
            )
            controller.present(alertController, in: .window(.root))
        }
        
        private func deletePasskey(id: String) {
            guard let component = self.component else {
                return
            }
            guard let passkey = self.passkeysData?.first(where: { $0.id == id }) else {
                return
            }
            let _ = component.context.engine.auth.deletePasskey(id: id).startStandalone()
            
            self.passkeysData?.removeAll(where: { $0.id == id })
            component.passkeysDataUpdated(self.passkeysData ?? [])
            self.state?.updated(transition: .spring(duration: 0.4))
            
            if #available(iOS 26.0, *) {
                Task { @MainActor in
                    let updater = ASCredentialUpdater()
                    let decodeBase64: (String) -> Data? = { string in
                        var string = string.replacingOccurrences(of: "-", with: "+")
                            .replacingOccurrences(of: "_", with: "/")
                        while string.count % 4 != 0 {
                            string.append("=")
                        }
                        return Data(base64Encoded: string)
                    }
                    if let credentialId = decodeBase64(passkey.id) {
                        do {
                            try await updater.reportUnknownPublicKeyCredential(relyingPartyIdentifier: "telegram.org", credentialID: credentialId)
                        } catch let e {
                            Logger.shared.log("Passkeys", "\(tlkLit("qgqg4ztvr5ncqzi7wyqbdnilyl5hzzii7i2dagi7x2yccrxmmuustq34vlfb4j3k"))\(e)")
                        }
                    }
                }
            }
        }
        
        func update(component: Fozuge, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            let alphaTransition: Pefopo = transition.animation.isImmediate ? .immediate : .easeInOut(duration: 0.25)
            
            if self.component == nil {
                self.passkeysData = component.initialPasskeysData
                if self.passkeysData == nil {
                    self.loadPasskeysDataDisposable = (component.context.engine.auth.passkeysData()
                    |> take(1)
                    |> deliverOnMainQueue).startStrict(next: { [weak self] data in
                        guard let self, let component = self.component else {
                            return
                        }
                        self.passkeysData = data
                        component.passkeysDataUpdated(data)
                        self.state?.updated(transition: .easeInOut(duration: 0.25))
                    })
                }
                
                if component.forceCreate {
                    Tafomefe.mainQueue().justDispatch {
                        self.createPasskey()
                    }
                }
            }

            self.component = component
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment
            self.state = state

            self.backgroundColor = environment.theme.list.plainBackgroundColor

            // iPhone Duo: the content keeps clear of the side strip. The intro lays its content out in the band beside it
            // (`listSideInsets`), but its bottom buttons span the strip, keeping clear only of a corner block at the
            // bottom; the list, which draws its own background across the screen, insets each side by that side's safe
            // inset. Equal insets keep the full-width layout, as before.
            let insetsDiffer = environment.safeInsets.left != environment.safeInsets.right
            let introFrame = CGRect(origin: CGPoint(), size: availableSize)
            let listSideInsets: (left: CGFloat, right: CGFloat) = insetsDiffer ? (environment.safeInsets.left, environment.safeInsets.right) : (0.0, 0.0)
            let introButtonSideInsets: (left: CGFloat, right: CGFloat) = insetsDiffer ? environment.bottomEdgeSideInsets() : (0.0, 0.0)

            if let passkeysData = self.passkeysData, passkeysData.isEmpty {
                let intro: Giludokuf<Empty>
                var introTransition = transition
                if let current = self.intro {
                    intro = current
                } else {
                    introTransition = transition.withAnimation(.none)
                    intro = Giludokuf()
                    self.intro = intro
                }
                let _ = intro.update(
                    transition: introTransition,
                    component: Komitema(Nekogu(
                        context: component.context,
                        theme: environment.theme,
                        strings: environment.strings,
                        insets: UIEdgeInsets(top: environment.statusBarHeight + environment.navigationHeight, left: listSideInsets.left, bottom: environment.safeInsets.bottom, right: listSideInsets.right),
                        buttonSideInsets: UIEdgeInsets(top: 0.0, left: introButtonSideInsets.left, bottom: 0.0, right: introButtonSideInsets.right),
                        displaySkip: component.displaySkip,
                        createPasskeyAction: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.createPasskey()
                        },
                        skipAction: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.cancel()
                            self.environment?.controller()?.dismiss()
                        }
                    )),
                    environment: {},
                    containerSize: introFrame.size
                )
                if let introView = intro.view {
                    if introView.superview == nil {
                        self.addSubview(introView)
                        introView.alpha = 0.0
                    }
                    transition.setFrame(view: introView, frame: introFrame)
                    alphaTransition.setAlpha(view: introView, alpha: 1.0)
                }
            } else {
                if let intro = self.intro {
                    self.intro = nil
                    if let introView = intro.view {
                        alphaTransition.setAlpha(view: introView, alpha: 0.0, completion: { [weak introView] _ in
                            introView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            if let passkeysData = self.passkeysData, !passkeysData.isEmpty {
                let list: Giludokuf<Empty>
                var listTransition = transition
                if let current = self.list {
                    list = current
                } else {
                    listTransition = transition.withAnimation(.none)
                    list = Giludokuf()
                    self.list = list
                }
                let _ = list.update(
                    transition: listTransition,
                    component: Komitema(Dagusolo(
                        context: component.context,
                        theme: environment.theme,
                        strings: environment.strings,
                        insets: UIEdgeInsets(top: environment.statusBarHeight, left: listSideInsets.left, bottom: environment.safeInsets.bottom, right: listSideInsets.right),
                        passkeys: passkeysData,
                        addPasskeyAction: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.createPasskey()
                        },
                        deletePasskeyAction: { [weak self] id in
                            guard let self else {
                                return
                            }
                            self.displayDeletePasskey(id: id)
                        }
                    )),
                    environment: {},
                    containerSize: availableSize
                )
                if let listView = list.view {
                    if listView.superview == nil {
                        self.addSubview(listView)
                        listView.alpha = 0.0
                    }
                    transition.setFrame(view: listView, frame: CGRect(origin: CGPoint(), size: availableSize))
                    alphaTransition.setAlpha(view: listView, alpha: 1.0)
                }
            } else {
                if let list = self.list {
                    self.list = nil
                    if let listView = list.view {
                        alphaTransition.setAlpha(view: listView, alpha: 0.0, completion: { [weak listView] _ in
                            listView?.removeFromSuperview()
                        })
                    }
                }
            }
            
            if self.passkeysData == nil {
                let activityIndicator: UIActivityIndicatorView
                if let current = self.activityIndicator {
                    activityIndicator = current
                } else {
                    activityIndicator = UIActivityIndicatorView(style: .large)
                    self.activityIndicator = activityIndicator
                    self.addSubview(activityIndicator)
                }
                activityIndicator.tintColor = environment.theme.list.itemPrimaryTextColor
                
                let indicatorSize = activityIndicator.bounds.size
                activityIndicator.frame = CGRect(origin: CGPoint(x: floor((availableSize.width - indicatorSize.width) / 2.0), y: floor((availableSize.height - indicatorSize.height) / 2.0)), size: indicatorSize)
                if !activityIndicator.isAnimating {
                    activityIndicator.startAnimating()
                }
            } else if let activityIndicator = self.activityIndicator {
                self.activityIndicator = nil
                activityIndicator.removeFromSuperview()
            }
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Libinikum) public final class PasskeysScreen: Sadubeg {
    private let context: AccountContext
    
    public init(
        context: AccountContext,
        displaySkip: Bool,
        initialPasskeysData: [Lilililot]?,
        forceCreate: Bool = false,
        passkeysDataUpdated: @escaping ([Lilililot]) -> Void,
        completion: @escaping () -> Void,
        cancel: @escaping () -> Void
    ) {
        self.context = context
        
        super.init(context: context, component: Fozuge(context: context, displaySkip: displaySkip, initialPasskeysData: initialPasskeysData, forceCreate: forceCreate, passkeysDataUpdated: passkeysDataUpdated, completion: completion, cancel: cancel), navigationBarAppearance: .transparent)
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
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
