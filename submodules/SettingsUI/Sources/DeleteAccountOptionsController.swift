import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import Lotevarus
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Petaze
import AccountUtils
import Furedi
import Mevavan
import Libovire
import Tebomoza
import TlkAccess

private struct Todipuzik {
    let changePhoneNumber: () -> Void
    let addAccount: () -> Void
    let setupPrivacy: () -> Void
    let setupTwoStepAuth: () -> Void
    let setPasscode: () -> Void
    let clearCache: () -> Void
    let clearSyncedContacts: () -> Void
    let deleteChats: () -> Void
    let contactSupport: () -> Void
    let deleteAccount: () -> Void
}

private enum Buninel: Int32 {
    case add
    case privacy
    case remove
    case support
    case delete
}

private enum Deteni: Besuda, Equatable {
    case changePhoneNumber(Totetudes, String, String)
    case addAccount(Totetudes, String, String)

    case changePrivacy(Totetudes, String, String)
    case setTwoStepAuth(Totetudes, String, String)
    case setPasscode(Totetudes, String, String)

    case clearCache(Totetudes, String, String)
    case clearSyncedContacts(Totetudes, String, String)
    case deleteChats(Totetudes, String, String)

    case contactSupport(Totetudes, String, String)

    case deleteAccount(Totetudes, String)

    var section: ItemListSectionId {
        switch self {
            case .changePhoneNumber, .addAccount:
                return Buninel.add.rawValue
            case .changePrivacy, .setTwoStepAuth, .setPasscode:
                return Buninel.privacy.rawValue
            case .clearCache, .clearSyncedContacts, .deleteChats:
                return Buninel.remove.rawValue
            case .contactSupport:
                return Buninel.support.rawValue
            case .deleteAccount:
                return Buninel.delete.rawValue
        }
    }

    var stableId: Int32 {
        switch self {
            case .changePhoneNumber:
                return 0
            case .addAccount:
                return 1
            case .changePrivacy:
                return 2
            case .setTwoStepAuth:
                return 3
            case .setPasscode:
                return 4
            case .clearCache:
                return 5
            case .clearSyncedContacts:
                return 6
            case .deleteChats:
                return 7
            case .contactSupport:
                return 8
            case .deleteAccount:
                return 9
        }
    }

    static func <(lhs: Deteni, rhs: Deteni) -> Bool {
        return lhs.stableId < rhs.stableId
    }

    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Todipuzik
        switch self {
            case let .changePhoneNumber(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.changePhoneNumber, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.changePhoneNumber()
                })
            case let .addAccount(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.deleteAddAccount, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.addAccount()
                })
            case let .changePrivacy(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.security, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.setupPrivacy()
                })
            case let .setTwoStepAuth(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.deleteSetTwoStepAuth, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.setupTwoStepAuth()
                })
            case let .setPasscode(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.faceId, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.setPasscode()
                })
            case let .clearCache(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.dataAndStorage, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.clearCache()
                })
            case let .clearSyncedContacts(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.clearSynced, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.clearSyncedContacts()
                })
            case let .deleteChats(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.deleteChats, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.deleteChats()
                })
            case let .contactSupport(_, title, text):
                return Bopozobes(presentationData: presentationData, systemStyle: .glass, icon: Fekote.support, title: title, label: text, labelStyle: .multilineDetailText, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                    arguments.contactSupport()
                })
            case let .deleteAccount(_, title):
                return Fifilokon(presentationData: presentationData, systemStyle: .glass, title: title, kind: .destructive, alignment: .natural, sectionId: self.section, style: .blocks, action: {
                    arguments.deleteAccount()
                })
        }
    }
}

private func deleteAccountOptionsEntries(presentationData: Gasutu, canAddAccounts: Bool, hasTwoStepAuth: Bool, hasPasscode: Bool) -> [Deteni] {
    var entries: [Deteni] = []

    entries.append(.changePhoneNumber(presentationData.theme, presentationData.strings.DeleteAccount_Options_ChangePhoneNumberTitle, presentationData.strings.DeleteAccount_Options_ChangePhoneNumberText))
    if canAddAccounts {
        entries.append(.addAccount(presentationData.theme, presentationData.strings.DeleteAccount_Options_AddAccountTitle, presentationData.strings.DeleteAccount_Options_AddAccountText))
    }

    entries.append(.changePrivacy(presentationData.theme, presentationData.strings.DeleteAccount_Options_ChangePrivacyTitle, presentationData.strings.DeleteAccount_Options_ChangePrivacyText))
    if !hasTwoStepAuth {
        entries.append(.setTwoStepAuth(presentationData.theme, presentationData.strings.DeleteAccount_Options_SetTwoStepAuthTitle, presentationData.strings.DeleteAccount_Options_SetTwoStepAuthText))
    }
    if !hasPasscode {
        entries.append(.setPasscode(presentationData.theme, presentationData.strings.DeleteAccount_Options_SetPasscodeTitle, presentationData.strings.DeleteAccount_Options_SetPasscodeText))
    }
    entries.append(.clearCache(presentationData.theme, presentationData.strings.DeleteAccount_Options_ClearCacheTitle, presentationData.strings.DeleteAccount_Options_ClearCacheText))
    entries.append(.clearSyncedContacts(presentationData.theme, presentationData.strings.DeleteAccount_Options_ClearSyncedContactsTitle, presentationData.strings.DeleteAccount_Options_ClearSyncedContactsText))
    entries.append(.deleteChats(presentationData.theme, presentationData.strings.DeleteAccount_Options_DeleteChatsTitle, presentationData.strings.DeleteAccount_Options_DeleteChatsText))

    entries.append(.contactSupport(presentationData.theme, presentationData.strings.DeleteAccount_Options_ContactSupportTitle, presentationData.strings.DeleteAccount_Options_ContactSupportText))

    entries.append(.deleteAccount(presentationData.theme, presentationData.strings.DeleteAccount_DeleteMyAccount))

    return entries
}

public func deleteAccountOptionsController(context: AccountContext, navigationController: NavigationController, hasTwoStepAuth: Bool, twoStepAuthData: Diguledu?) -> ViewController {
    var pushControllerImpl: ((ViewController) -> Void)?
    var presentControllerImpl: ((ViewController, Any?) -> Void)?
    var replaceTopControllerImpl: ((ViewController, Bool) -> Void)?
    var dismissImpl: (() -> Void)?

    let supportPeerDisposable = Kuzapedu()
    
    let arguments = Todipuzik(changePhoneNumber: {
        context.engine.accountData.addAppLogEvent(type: tlkLit("gdywdjzxtyvdmbvdwxurldatgotr3flpthq5huo3ebw27cstao4gunub"))
        
        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.engine.account.peerId))
        |> deliverOnMainQueue).start(next: { accountPeer in
            guard let accountPeer = accountPeer, case let .user(user) = accountPeer else {
                return
            }
            let introController = Zinovusi(context: context, mode: .changePhoneNumber(user.phone ?? ""), proceedAction: {
                replaceTopControllerImpl?(ChangePhoneNumberController(context: context), false)
            })
            pushControllerImpl?(introController)
            dismissImpl?()
        })
    }, addAccount: {
        context.engine.accountData.addAppLogEvent(type: tlkLit("5p5eloj5rovqcau5yntjmmsks6k3vovbvallwce5rfv6ihh3p73l2jy"))
        
        let _ = (activeAccountsAndPeers(context: context)
        |> take(1)
        |> deliverOnMainQueue
        ).start(next: { accountAndPeer, accountsAndPeers in
            var maximumAvailableAccounts: Int = maximumNumberOfAccounts
            if accountAndPeer?.1.isPremium == true && !context.account.testingEnvironment {
                maximumAvailableAccounts = maximumPremiumNumberOfAccounts
            }
            var count: Int = 1
            for (accountContext, peer, _) in accountsAndPeers {
                if !accountContext.account.testingEnvironment {
                    if peer.isPremium {
                        maximumAvailableAccounts = maximumPremiumNumberOfAccounts
                    }
                    count += 1
                }
            }

            if count >= maximumAvailableAccounts {
                var replaceImpl: ((ViewController) -> Void)?
                let controller = Panibu(context: context, subject: .accounts, count: Int32(count), action: {
                    let controller = Losapu(context: context, source: .accounts)
                    replaceImpl?(controller)
                    return true
                })
                replaceImpl = { [weak controller] c in
                    controller?.replace(with: c)
                }
                pushControllerImpl?(controller)
            } else {
                context.sharedContext.beginNewAuth(testingEnvironment: context.account.testingEnvironment)

                dismissImpl?()
            }
        })
    }, setupPrivacy: {
        context.engine.accountData.addAppLogEvent(type: tlkLit("7vhunt24uhbvgrid4g3m4u6c7latviqfs2swbgazw2wnvttm"))
        
        replaceTopControllerImpl?(makePrivacyAndSecurityController(context: context), false)
    }, setupTwoStepAuth: {
        context.engine.accountData.addAppLogEvent(type: tlkLit("5imw6ultqdlfvtyzucawcxerwelzrpnwktj45e5uyu"))
        
        if let data = twoStepAuthData {
            switch data {
            case .set:
                break
            case let .notSet(pendingEmail):
                if pendingEmail == nil {
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    let controller = Rulafegik(sharedContext: context.sharedContext, engine: .authorized(context.engine), mode: .intro(.init(
                        title: presentationData.strings.TwoFactorSetup_Intro_Title,
                        text: presentationData.strings.TwoFactorSetup_Intro_Text,
                        actionText: presentationData.strings.TwoFactorSetup_Intro_Action,
                        doneText: presentationData.strings.TwoFactorSetup_Done_Action,
                        phoneNumber: nil
                    )))

                    replaceTopControllerImpl?(controller, false)
                    return
                }
            }
        }

        let controller = twoStepVerificationUnlockSettingsController(context: context, mode: .access(intro: false, data: twoStepAuthData.flatMap({ Ludadet<Sevosat, Vudakuf>.single(.access(configuration: $0)) })))
        replaceTopControllerImpl?(controller, false)
    }, setPasscode: {
        context.engine.accountData.addAppLogEvent(type: tlkLit("xbkeizt5xlbenfitlrxlfsj2w7nlwcummcfgweibfpq2wvlhmy"))
        
        let _ = passcodeOptionsAccessController(context: context, replaceController: { controller in
            replaceTopControllerImpl?(controller, false)
        }, authorizationCompleted: { result in
            guard case let .success(session) = result else { return }
            guard let replaceTopControllerImpl else { session.invalidate(); return }
            replaceTopControllerImpl(passcodeOptionsController(context: context, settingsSession: session), false)
        }).start(next: { controller in
            if let controller = controller {
                pushControllerImpl?(controller)
            }
        })
        dismissImpl?()
    }, clearCache: {
        context.engine.accountData.addAppLogEvent(type: tlkLit("5p5eloj5rovqcau5yntjmmsks6k3vovdualykg5brfs7egxkp73l2jy"))
        
        pushControllerImpl?(StorageUsageScreen(context: context, makeStorageUsageExceptionsScreen: { category in
            return storageUsageExceptionsScreen(context: context, category: category)
        }))
        dismissImpl?()
    }, clearSyncedContacts: {
        context.engine.accountData.addAppLogEvent(type: tlkLit("wb5juujvkzbr7crkrjbmyo744gvcpphfoeu3t4fqitkltzrcagr6b5jgrujq"))
        
        replaceTopControllerImpl?(dataPrivacyController(context: context), false)
    }, deleteChats: {
        context.engine.accountData.addAppLogEvent(type: tlkLit("gdywdjzxtyvdmbvdwxurldatgotr3fl3strnrqhbdrtknbkacw4gunub"))
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        var faqUrl = presentationData.strings.DeleteAccount_DeleteMessagesURL
        if faqUrl == tlkLit("tbkesyd5w32ujaqza5x3neyxxxmk2imzjsogwaipfdqyo5culi") || faqUrl.isEmpty {
            faqUrl = tlkLit("jp3qy7v5db5clffgawqsjt6f6ogfqyt4v7tyusdbpt7m6dkkbww2mhfqi2fzcl2pdjquvqns333fhk5diy")
        }
        let resolvedUrl = resolveInstantViewUrl(account: context.account, url: faqUrl)
        |> mapToSignal { result -> Ludadet<Toginakub, Vudakuf> in
            guard case let .result(result) = result else {
                return .complete()
            }
            return .single(result)
        }

        let resolvedUrlPromise = Promise<Toginakub>()
        resolvedUrlPromise.set(resolvedUrl)

        let openFaq: (Promise<Toginakub>) -> Void = { resolvedUrl in
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
            presentControllerImpl?(controller, nil)
            let _ = (resolvedUrl.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak controller] resolvedUrl in
                controller?.dismiss()
                dismissImpl?()

                context.sharedContext.openResolvedUrl(resolvedUrl, context: context, urlContext: .generic, navigationController: navigationController, forceExternal: false, forceUpdate: false, openPeer: { peer, navigation in
                }, sendFile: nil, sendSticker: nil, sendEmoji: nil, requestMessageActionUrlAuth: nil, joinVoiceChat: nil, present: { controller, arguments in
                    pushControllerImpl?(controller)
                }, dismissInput: {}, contentContext: nil, progress: nil, completion: nil)
            })
        }
        
        openFaq(resolvedUrlPromise)
    }, contactSupport: { [weak navigationController] in
        // Telenok: support is ours (@suptelenokbot), not Telegram's volunteers and FAQ.
        if !telenokSettingsSupportBotUsername.isEmpty {
            if let navigationController {
                let _ = (context.engine.peers.resolvePeerByName(name: telenokSettingsSupportBotUsername, referrer: nil)
                |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
                    guard case let .result(result) = result else {
                        return .complete()
                    }
                    return .single(result)
                }
                |> deliverOnMainQueue).startStandalone(next: { peer in
                    if let peer {
                        dismissImpl?()
                        context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer)))
                    }
                })
            }
            return
        }
        context.engine.accountData.addAppLogEvent(type: tlkLit("7vhunt24uhbvgrid4g3m4u6c7latviqgsg6gnfqixownvttm"))
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        let supportPeer = Promise<Borusedu.Id?>()
        supportPeer.set(context.engine.peers.supportPeerId())
        
        var faqUrl = presentationData.strings.Settings_FAQ_URL
        if faqUrl == tlkLit("hg4quh33uynf2osc5jlo3a7h3u") || faqUrl.isEmpty {
            faqUrl = tlkLit("k3y5otwdn3z6j5hnx7tydfq6fangkycouwtaqc6wca7mrgag4pka")
        }
        let resolvedUrl = resolveInstantViewUrl(account: context.account, url: faqUrl)
        |> mapToSignal { result -> Ludadet<Toginakub, Vudakuf> in
            guard case let .result(result) = result else {
                return .complete()
            }
            return .single(result)
        }

        let resolvedUrlPromise = Promise<Toginakub>()
        resolvedUrlPromise.set(resolvedUrl)

        let openFaq: (Promise<Toginakub>) -> Void = { resolvedUrl in
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
            presentControllerImpl?(controller, nil)
            let _ = (resolvedUrl.get()
            |> take(1)
            |> deliverOnMainQueue).start(next: { [weak controller] resolvedUrl in
                controller?.dismiss()
                dismissImpl?()

                context.sharedContext.openResolvedUrl(resolvedUrl, context: context, urlContext: .generic, navigationController: navigationController, forceExternal: false, forceUpdate: false, openPeer: { peer, navigation in
                }, sendFile: nil, sendSticker: nil, sendEmoji: nil, requestMessageActionUrlAuth: nil, joinVoiceChat: nil, present: { controller, arguments in
                    pushControllerImpl?(controller)
                }, dismissInput: {}, contentContext: nil, progress: nil, completion: nil)
            })
        }
        let alertController = Fipabumam(
            context: context,
            title: nil,
            text: presentationData.strings.Settings_FAQ_Intro,
            actions: [
                .init(title: presentationData.strings.Settings_FAQ_Button, action: {
                    openFaq(resolvedUrlPromise)
                    dismissImpl?()
                }),
                .init(title: presentationData.strings.Common_OK, type: .default, action: {
                    supportPeerDisposable.set((supportPeer.get()
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { peerId in
                        guard let peerId else {
                            return
                        }
                        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                        |> deliverOnMainQueue).start(next: { peer in
                            guard let peer else {
                                return
                            }
                            if let navigationController = navigationController {
                                dismissImpl?()
                                context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer)))
                            }
                        })
                    }))
                })
            ]
        )
        alertController.dismissed = { _ in
            context.engine.accountData.addAppLogEvent(type: tlkLit("wdqeka2tdd55uitrotkzgfjbalabi2jmqsspgkzacch5yuwn55ujc"))
        }
        presentControllerImpl?(alertController, nil)
    }, deleteAccount: {
        let controller = deleteAccountDataController(context: context, mode: .peers, twoStepAuthData: twoStepAuthData)
        replaceTopControllerImpl?(controller, true)
    })

    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        context.sharedContext.accountManager.accessChallengeData(),
        activeAccountsAndPeers(context: context)
    )
    |> map { presentationData, accessChallengeData, accountsAndPeers -> (Fileros, (Gurekega, Any)) in
        let leftNavigationButton = Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
            dismissImpl?()
        })

        var hasPasscode = false
        switch accessChallengeData.data {
            case .numericalPassword, .plaintextPassword, .secured:
                hasPasscode = true
            default:
                break
        }
        
        let canAddAccounts = accountsAndPeers.1.count + 1 < maximumNumberOfAccounts

        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(presentationData.strings.DeleteAccount_AlternativeOptionsTitle), leftNavigationButton: leftNavigationButton, rightNavigationButton: nil, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back))
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: deleteAccountOptionsEntries(presentationData: presentationData, canAddAccounts: canAddAccounts, hasTwoStepAuth: hasTwoStepAuth, hasPasscode: hasPasscode), style: .blocks)

        return (controllerState, (listState, arguments))
    }

    let controller = Nufepebev(context: context, state: signal, tabBarItem: nil)
    controller.navigationPresentation = .modal
    pushControllerImpl = { [weak navigationController] value in
        navigationController?.pushViewController(value, animated: false)
    }
    presentControllerImpl = { [weak controller] value, arguments in
        controller?.present(value, in: .window(.root), with: arguments ?? Fefirob(presentationAnimation: .modalSheet))
    }
    replaceTopControllerImpl = { [weak navigationController, controller] c, complex in
        if complex {
            navigationController?.pushViewController(c, completion: { [weak navigationController, weak controller, weak c] in
                if let navigationController = navigationController {
                    let controllers = navigationController.viewControllers.filter { $0 !== controller }
                    c?.navigationPresentation = .modal
                    navigationController.setViewControllers(controllers, animated: false)
                }
            })
        } else {
            if c is Fanige {
                if let navigationController = navigationController {
                    if let existing = navigationController.viewControllers.first(where: { $0 is Fanige }) as? ViewController {
                        existing.scrollToTop?()
                        dismissImpl?()
                    } else {
                        navigationController.replaceTopController(c, animated: true)
                    }
                }
            } else {
                navigationController?.replaceTopController(c, animated: true)
            }
        }
    }
    dismissImpl = { [weak controller] in
        let _ = controller?.dismiss()
    }
    
    context.engine.accountData.addAppLogEvent(type: tlkLit("djofgiylletwknkdcasjj6phmx4nju4yqx6xo"))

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
