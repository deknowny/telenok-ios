import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Petaze
import Sarufeme
import Vedizope
import Libizu
import Vakozipi

private struct Nefiban {
    let context: AccountContext
    let openLink: (String) -> Void
    let selectCountryCode: () -> Void
    let updatePassword: (String) -> Void
    let proceed: () -> Void
}

private enum Runitono: Int32 {
    case header
    case main
}

private enum Denefurid: Equatable, Fikevos {
    case password
    
    func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Denefurid {
            return self == other
        } else {
            return false
        }
    }
}


private enum Rururugo: Besuda, Equatable {
    case header(Totetudes, String, String, String, Bool)
    case peers(Totetudes, [Borusedu])
    case phone(Totetudes, PresentationStrings)
    case password(Totetudes, String)
    case info(Totetudes, String)

    var section: ItemListSectionId {
        switch self {
            case .header:
                return Runitono.header.rawValue
            case .peers, .info, .phone, .password:
                return Runitono.main.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
            case .header:
                return 0
            case .peers:
                return 1
            case .info:
                return 2
            case .phone:
                return 3
            case .password:
                return 4
        }
    }

    static func == (lhs: Rururugo, rhs: Rururugo) -> Bool {
        switch lhs {
            case let .header(lhsTheme, lhsAnimation, lhsTitle, lhsText, lhsHideOnSmallScreens):
                if case let .header(rhsTheme, rhsAnimation, rhsTitle, rhsText, rhsHideOnSmallScreens) = rhs, lhsTheme === rhsTheme, lhsAnimation == rhsAnimation, lhsTitle == rhsTitle, lhsText == rhsText, lhsHideOnSmallScreens == rhsHideOnSmallScreens {
                    return true
                } else {
                    return false
                }
            case let .peers(lhsTheme, lhsPeers):
                if case let .peers(rhsTheme, rhsPeers) = rhs, lhsTheme === rhsTheme, lhsPeers == rhsPeers {
                    return true
                } else {
                    return false
                }
            case let .info(lhsTheme, lhsText):
                if case let .info(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .phone(lhsTheme, lhsStrings):
                if case let .phone(rhsTheme, rhsStrings) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings {
                    return true
                } else {
                    return false
                }
            case let .password(lhsTheme, lhsPlaceholder):
                if case let .password(rhsTheme, rhsPlaceholder) = rhs, lhsTheme === rhsTheme, lhsPlaceholder == rhsPlaceholder {
                    return true
                } else {
                    return false
                }

        }
    }
    
    static func <(lhs: Rururugo, rhs: Rururugo) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Nefiban
        switch self {
            case let .header(theme, animation, title, text, hideOnSmallScreens):
                return Setedemob(context: arguments.context, theme: theme, title: title, text: NSAttributedString(string: text), animationName: animation, hideOnSmallScreens: hideOnSmallScreens, sectionId: self.section, linkAction: nil)
            case let .peers(_, peers):
                return Vobibum(context: arguments.context, theme: presentationData.theme, systemStyle: .glass, strings: presentationData.strings, peers: peers, sectionId: self.section)
            case let .info(_, text):
                return Peludiku(presentationData: presentationData, text: .markdown(text), sectionId: self.section)
            case .phone:
                return Tusited(theme: presentationData.theme, systemStyle: .glass, strings: presentationData.strings, value: (nil, nil, ""), sectionId: self.section, selectCountryCode: {
                    arguments.selectCountryCode()
                }, updated: { _ in
                    
                })
            case let .password(_, placeholder):
                return Gotofas(presentationData: presentationData, systemStyle: .glass, title: NSAttributedString(), text: "", placeholder: placeholder, type: .password, returnKeyType: .done, tag: Denefurid.password, sectionId: self.section, textUpdated: { value in
                    arguments.updatePassword(value)
                }, action: {
                    arguments.proceed()
                })
        }
    }
}

private func deleteAccountDataEntries(presentationData: Gasutu, mode: Fobakebe, peers: [Borusedu]) -> [Rururugo] {
    var entries: [Rururugo] = []
    
    let headerTitle: String
    let headerText: String
    let headerAnimation: String
    var hideOnSmallScreen = false
    
    switch mode {
    case .peers:
        headerAnimation = "Files"
        headerTitle = presentationData.strings.DeleteAccount_CloudStorageTitle
        headerText = presentationData.strings.DeleteAccount_CloudStorageText
    case .groups:
        headerAnimation = "Delete2"
        headerTitle = presentationData.strings.DeleteAccount_GroupsAndChannelsTitle
        headerText = presentationData.strings.DeleteAccount_GroupsAndChannelsText
    case .messages:
        headerAnimation = "Delete3"
        headerTitle = presentationData.strings.DeleteAccount_MessageHistoryTitle
        headerText = presentationData.strings.DeleteAccount_MessageHistoryText
    case .phone:
        headerAnimation = "Delete4"
        headerTitle = presentationData.strings.DeleteAccount_EnterPhoneNumber
        headerText = ""
        hideOnSmallScreen = true
    case .password:
        headerAnimation = "Delete5"
        headerTitle = presentationData.strings.DeleteAccount_EnterPassword
        headerText = ""
        hideOnSmallScreen = true
    }
    
    entries.append(.header(presentationData.theme, headerAnimation, headerTitle, headerText, hideOnSmallScreen))
    
    switch mode {
        case .peers:
            if !peers.isEmpty {
                entries.append(.peers(presentationData.theme, peers))
            }
        case .groups:
            if !peers.isEmpty {
                entries.append(.peers(presentationData.theme, peers))
                entries.append(.info(presentationData.theme, presentationData.strings.DeleteAccount_GroupsAndChannelsInfo))
            }
        case .messages:
            break
        case .phone:
            entries.append(.phone(presentationData.theme, presentationData.strings))
        case .password:
            entries.append(.password(presentationData.theme, presentationData.strings.LoginPassword_PasswordPlaceholder))
    }
    
    return entries
}

enum Fobakebe {
    case peers
    case groups([Borusedu])
    case messages
    case phone
    case password
}

private struct Negozaz: Equatable {
    var password: String
    var isLoading: Bool
    
    static func == (lhs: Negozaz, rhs: Negozaz) -> Bool {
        return lhs.password == rhs.password && lhs.isLoading == rhs.isLoading
    }
}

func deleteAccountDataController(context: AccountContext, mode: Fobakebe, twoStepAuthData: Diguledu?) -> ViewController {
    let initialState = Negozaz(password: "", isLoading: false)
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Negozaz) -> Negozaz) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    var presentControllerImpl: ((ViewController) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var replaceTopControllerImpl: ((ViewController) -> Void)?
    var dismissImpl: (() -> Void)?
    var updateCodeImpl: (() -> Void)?
   
    var activateInputImpl: (() -> Void)?
    var dismissInputImpl: (() -> Void)?
    
    if case .phone = mode {
        loadServerCountryCodes(accountManager: context.sharedContext.accountManager, engine: context.engine, completion: {
            updateCodeImpl?()
        })
    }

    var updateCountryCodeImpl: ((Int32, String) -> Void)?
    var proceedImpl: (() -> Void)?
    
    let arguments = Nefiban(context: context, openLink: { _ in
      
    }, selectCountryCode: {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = Safabeli(strings: presentationData.strings, theme: presentationData.theme, glass: true)
        controller.completeWithCountryCode = { code, name in
            updateCountryCodeImpl?(Int32(code), name)
            activateInputImpl?()
        }
        dismissInputImpl?()
        pushControllerImpl?(controller)
    }, updatePassword: { password in
        updateState { current in
            var updated = current
            updated.password = password
            return updated
        }
    }, proceed: {
        proceedImpl?()
    })
    
    let preloadedGroupPeers = Promise<[Borusedu]>([])
    
    let peers: Ludadet<[Borusedu], Vudakuf>
    switch mode {
        case .peers:
            peers = combineLatest(
                context.engine.peers.recentPeers()
                |> map { recentPeers -> [Borusedu] in
                    if case let .peers(peers) = recentPeers {
                        return peers.map { Borusedu($0) }
                    } else {
                        return []
                    }
                },
                context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
            ) |> map { recentPeers, accountPeer -> [Borusedu] in
                var peers: [Borusedu] = []
                if let accountPeer = accountPeer {
                    peers.append(accountPeer)
                }
                peers.append(contentsOf: recentPeers.prefix(9))
                return peers
            }
        
            preloadedGroupPeers.set(context.engine.peers.adminedPublicChannels(scope: .all) |> map { result in
                return result.map(\.peer)
            })
        case let .groups(preloadedPeers):
            peers = .single(preloadedPeers.shuffled())
        default:
            peers = .single([])
    }
    
    let cancelImpl = {
        dismissImpl?()
        
        switch mode {
            case .peers:
                context.engine.accountData.addAppLogEvent(type: tlkLit("x75iwqm6yh62u6fqxq76czfmeqdpit3gvixysagrdnulw"))
            case .groups:
                context.engine.accountData.addAppLogEvent(type: tlkLit("npaysf4r6frazith6weklb2jz2nq2zvwh3astvpgzq4edwq"))
            case .messages:
                context.engine.accountData.addAppLogEvent(type: tlkLit("xbkeizt5xlbenfitlrzlnwbdq7m22jupmcph2ajrftszuqtdpi"))
            case .phone:
                context.engine.accountData.addAppLogEvent(type: tlkLit("x75iwqm6yh62u6fqxq76czfmeqk7at35vmxysagrdnulw"))
            case .password:
                context.engine.accountData.addAppLogEvent(type: tlkLit("5imw6ultqdlfvtyzucowktmiqffy3a63khj77bfq3e"))
        }
    }
    
    var secondaryActionDisabled = false
    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        peers,
        statePromise.get()
    )
    |> map { presentationData, peers, state -> (Fileros, (Gurekega, Any)) in
        let leftNavigationButton = Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
            cancelImpl()
        })

        var focusItemTag: Denefurid?
        var buttonTitle: String
        switch mode {
            case .phone:
                buttonTitle = ""
            case .password:
                buttonTitle = ""
                focusItemTag = .password
            default:
                buttonTitle = presentationData.strings.DeleteAccount_ComeBackLater
        }
        
        let rightNavigationButton: Makoru?
        if state.isLoading {
            rightNavigationButton = Makoru(content: .none, style: .activity, enabled: true, action: {})
        } else {
            rightNavigationButton = nil
        }
        
        let footerItem = Bipefib(theme: presentationData.theme, title: buttonTitle, secondaryTitle: presentationData.strings.DeleteAccount_Continue, action: {
            cancelImpl()
        }, secondaryAction: {
            if !secondaryActionDisabled {
                secondaryActionDisabled = true
                proceedImpl?()
            }
        })
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.DeleteAccount_DeleteMyAccountTitle), leftNavigationButton: leftNavigationButton, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: deleteAccountDataEntries(presentationData: presentationData, mode: mode, peers: peers), style: .blocks, focusItemTag: focusItemTag, footerItem: footerItem)

        return (controllerState, (listState, arguments))
    }

    let controller = Nufepebev(context: context, state: signal, tabBarItem: nil)
    presentControllerImpl = { [weak controller] c in
        controller?.present(c, in: .window(.root))
    }
    pushControllerImpl = { [weak controller] c in
        controller?.push(c)
    }
    replaceTopControllerImpl = { [weak controller] c in
        if let navigationController = controller?.navigationController as? NavigationController {
            navigationController.pushViewController(c, completion: { [weak navigationController, weak controller, weak c] in
                if let navigationController = navigationController {
                    let controllers = navigationController.viewControllers.filter { $0 !== controller }
                    c?.navigationPresentation = .modal
                    navigationController.setViewControllers(controllers, animated: false)
                }
            })
        }
    }
    dismissImpl = { [weak controller] in
        let _ = controller?.dismiss()
    }
    updateCodeImpl = { [weak controller] in
        controller?.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Rimeropu {
                itemNode.updateCountryCode()
            }
        }
    }
    
    activateInputImpl = { [weak controller] in
        controller?.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Rimeropu {
                itemNode.activateInput()
            }
        }
    }
    dismissInputImpl = { [weak controller] in
        controller?.view.endEditing(true)
    }
    controller.didAppear = { firstTime in
        if !firstTime {
            return
        }
        activateInputImpl?()
    }
    
    updateCountryCodeImpl = { [weak controller] code, name in
        controller?.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Rimeropu {
                itemNode.updateCountryCode(code: code, name: name)
            }
        }
    }
    
    proceedImpl = { [weak controller] in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        let action: ([Borusedu], String?) -> Void = { preloadedPeers, password in
            let nextMode: Fobakebe?
            switch mode {
                case .peers:
                    if !preloadedPeers.isEmpty {
                        nextMode = .groups(preloadedPeers)
                    } else {
                        nextMode = .messages
                    }
                case .groups:
                    nextMode = .messages
                case .messages:
                    nextMode = .phone
                case .phone:
                    if let twoStepAuthData = twoStepAuthData, case .set = twoStepAuthData {
                        nextMode = .password
                    } else {
                        nextMode = nil
                    }
                case .password:
                    nextMode = nil
            }
            
            if let nextMode = nextMode {
                let controller = deleteAccountDataController(context: context, mode: nextMode, twoStepAuthData: twoStepAuthData)
                replaceTopControllerImpl?(controller)
            } else {
                context.engine.accountData.addAppLogEvent(type: tlkLit("wdqeka2tdd55uitrotezobbyglgqqwbztcto4jjgbw75c3gq4rriu"))
                
                presentControllerImpl?(textAlertController(context: context, title: presentationData.strings.DeleteAccount_ConfirmationAlertTitle, text: presentationData.strings.DeleteAccount_ConfirmationAlertText, actions: [Gabigo(type: .destructiveAction, title: presentationData.strings.DeleteAccount_ConfirmationAlertDelete, action: {
                    context.engine.accountData.addAppLogEvent(type: tlkLit("b24r6cdguefu6ydbqvq5xogu7u"))
                    
                    invokeAppLogEventsSynchronization(postbox: context.account.postbox)
                    
                    updateState { current in
                        var updated = current
                        updated.isLoading = true
                        return updated
                    }
                    
                    let accountId = context.account.id
                    let accountManager = context.sharedContext.accountManager
                    let _ = (context.engine.auth.deleteAccount(reason: "Manual", password: password)
                    |> deliverOnMainQueue).start(error: { _ in
                        updateState { current in
                            var updated = current
                            updated.isLoading = false
                            return updated
                        }
                        
                        secondaryActionDisabled = false
                        presentControllerImpl?(textAlertController(context: context, title: nil, text: presentationData.strings.Login_UnknownError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]))
                    }, completed: {
                        dismissImpl?()
                                                
                        let presentGlobalController = context.sharedContext.presentGlobalController
                        let _ = logoutFromAccount(id: accountId, accountManager: accountManager, alreadyLoggedOutRemotely: false).start(completed: {
                            Tafomefe.mainQueue().after(0.1) {
                                presentGlobalController(Rutaba(presentationData: presentationData, content: .info(title: nil, text: presentationData.strings.DeleteAccount_Success, timeout: nil, customUndoText: nil), elevatedLayout: true, animateInAsReplacement: false, action: { _ in return false }), nil)
                            }
                        })
                    })
                }), Gabigo(type: .defaultAction, title: presentationData.strings.Common_Cancel, action: {
                    context.engine.accountData.addAppLogEvent(type: tlkLit("gdywdjzxtyvdmbvdwx2rdhikaovadjdztd6nbvpqfjvkbo2xa6ex2mu5"))
                    
                    dismissImpl?()
                })], actionLayout: .vertical))
            }
        }
        
        switch mode {
            case .peers:
                let _ = (preloadedGroupPeers.get()
                |> take(1)
                |> deliverOnMainQueue).start(next: { peers in
                    action(peers, nil)
                })
            case .phone:
                var code: String?
                var number: String?
                controller?.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? Rimeropu {
                        let value = itemNode.codeNumberAndFullNumber
                        if value.0 == "+93" && value.1.hasPrefix("9998") {
                            code = "+"
                            number = value.1
                        } else {
                            code = value.0
                            number = value.1
                        }
                    }
                }
            
                if let code, var number, (code + number).count > 4 {
                    let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                    |> deliverOnMainQueue)
                    .start(next: { accountPeer in
                        if let accountPeer = accountPeer, case let .user(user) = accountPeer, var phone = user.phone {
                            if !phone.hasPrefix("+") {
                                phone = "+\(phone)"
                            }
                            
                            var matches = false
                            if phone == (code + number) {
                                matches = true
                            } else {
                                while number.hasPrefix("0") {
                                    number.removeFirst()
                                    if phone == (code + number) {
                                        matches = true
                                    }
                                }
                            }
                            
                            if !matches {
                                secondaryActionDisabled = false
                                presentControllerImpl?(textAlertController(context: context, title: nil, text: presentationData.strings.DeleteAccount_InvalidPhoneNumberError, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]))
                                return
                            }
                            action([], nil)
                        }
                    })
                }
            case .password:
                let state = stateValue.with { $0 }
                if !state.password.isEmpty {
                    updateState { current in
                        var updated = current
                        updated.isLoading = true
                        return updated
                    }
                    
                    let _ = (context.engine.auth.requestTwoStepVerifiationSettings(password: state.password)
                    |> deliverOnMainQueue).start(error: { error in
                        secondaryActionDisabled = false
                        
                        updateState { current in
                            var updated = current
                            updated.isLoading = false
                            return updated
                        }
                        
                        let text: String
                        switch error {
                            case .limitExceeded:
                                text = presentationData.strings.LoginPassword_FloodError
                            case .invalidPassword:
                                text = presentationData.strings.DeleteAccount_InvalidPasswordError
                            default:
                                text = presentationData.strings.Login_UnknownError
                        }
                        presentControllerImpl?(textAlertController(context: context, title: nil, text: text, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]))
                    }, completed: {
                        updateState { current in
                            var updated = current
                            updated.isLoading = false
                            return updated
                        }
                        
                        action([], state.password)
                    })
                    return
                }
                
            default:
                action([], nil)
        }
    }
    
    switch mode {
        case .peers:
            context.engine.accountData.addAppLogEvent(type: tlkLit("5imw6ultqdlfvtyzucowktmiqenipdprk3w6fd52yi"))
        case .groups:
            context.engine.accountData.addAppLogEvent(type: tlkLit("7g6yjejbvwpftmance2txnfjs6xyzlcm7kfas2pmwgvq"))
        case .messages:
            context.engine.accountData.addAppLogEvent(type: tlkLit("npaysf4r6frazith6weklb2jz2iru6vqf7krhroy2ezuxqi"))
        case .phone:
            context.engine.accountData.addAppLogEvent(type: tlkLit("5imw6ultqdlfvtyzucowktmiqeeyhdpkk7w6fd52yi"))
        case .password:
            context.engine.accountData.addAppLogEvent(type: tlkLit("chp77shq6ga5zxy3folv3ofhqftlgg7vfqtpysi"))
    }
    
    return controller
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
