import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkPrefs
import Fesego
import Lotevarus
import TlkAccountHub
import Zamananok
import Zulina
import Zutozu
import Vufosele
import PresentationDataUtils
import Vavutale
import AccountUtils
import Kusisanus
import Selutitog
import Mogubupug
import Furedi
import Libovire
import Dulutes
import Fatobe
import Navepeset
import Vakozipi
import Tesirup
import Fegimopov
import Kobovuma
import Vadokamul
import Daleluvak
import Zelopu
import Pinemumom

enum Budedudo {
    case profile
    case proxy
    case savedMessages
    case calls
    case stickers
    case notifications
    case privacy
    case data
    case appearance
    case language
    case support
    case faq
    case tips
    case chatFolders
    case deleteAccount
    case devices
    case premium
    case business
    case stars
    case ton
    case stories
    case myProfile
    case gift
    case powerSaving
}

public enum Bofasuk {
    case push
    case modal
    case immediate
    case dismiss
}

public struct Tozonizik {
    public let id: AnyHashable
    let title: String
    let alternate: [String]
    let icon: Budedudo
    let breadcrumbs: [String]
    let isVisible: Bool
    public let present: (AccountContext, NavigationController?, @escaping (Bofasuk, ViewController?) -> Void) -> Void
    
    init(
        id: AnyHashable,
        title: String = "",
        alternate: [String] = [],
        icon: Budedudo = .privacy,
        breadcrumbs: [String] = [],
        isVisible: Bool = true,
        present: @escaping (AccountContext, NavigationController?, @escaping (Bofasuk, ViewController?) -> Void) -> Void
    ) {
        self.id = id
        self.title = title
        self.alternate = alternate
        self.icon = icon
        self.breadcrumbs = breadcrumbs
        self.isVisible = isVisible
        self.present = present
    }
    
    func withUpdatedTitle(_ title: String) -> Tozonizik {
        return Tozonizik(id: self.id, title: title, alternate: self.alternate, icon: self.icon, breadcrumbs: self.breadcrumbs, isVisible: self.isVisible,  present: self.present)
    }
}

private func presentPasscodeSettingsFromSearch(context: AccountContext, focusOnItemTag: Koredo? = nil, present: @escaping (Bofasuk, ViewController?) -> Void) {
    weak var accessController: ViewController?
    let _ = passcodeOptionsAccessController(context: context, replaceController: { controller in
        guard let navigation = accessController?.navigationController as? NavigationController else { return }
        accessController = controller
        navigation.replaceTopController(controller, animated: true)
    }, authorizationCompleted: { result in
        guard case let .success(session) = result else { return }
        let controller = passcodeOptionsController(context: context, focusOnItemTag: focusOnItemTag, settingsSession: session)
        if let navigation = accessController?.navigationController as? NavigationController {
            navigation.replaceTopController(controller, animated: true)
        } else {
            present(.push, controller)
        }
    }).start(next: { controller in
        if let controller {
            accessController = controller
            present(.push, controller)
        }
    })
}

private func synonyms(_ string: String?) -> [String] {
    if let string = string, !string.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        return string.components(separatedBy: "\n")
    } else {
        return []
    }
}

private func profileSearchableItems(
    context: AccountContext,
    canAddAccount: Bool
) -> [Tozonizik] {
    let icon: Budedudo = .profile
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    var items: [Tozonizik] = []
    
    items.append(
        Tozonizik(
            id: "search",
            isVisible: false,
            present: { context, _, present in
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.openSettings(edit: false)
                    Tafomefe.mainQueue().after(0.1) {
                        rootController.getSettingsController()?.tabBarActivateSearch()
                    }
                }
            }
        )
    )
    items.append(
        Tozonizik(
            id: "edit",
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.openSettings(edit: true)
                }
            }
        )
    )
    //TODO:highlight
    items.append(
        Tozonizik(
            id: "edit/first-name",
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.openSettings(edit: true)
                }
            }
        )
    )
    
    //TODO:highlight
    items.append(
        Tozonizik(
            id: "edit/last-name",
            icon: .profile,
            isVisible: false,
            present: { context, _, present in
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.openSettings(edit: true)
                }
            }
        )
    )
    
    //TODO:highlight
    items.append(
        Tozonizik(
            id: "edit/bio",
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.openSettings(edit: true)
                }
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("xdjqnmlfuku4upq6x6o5rtzzcmbau"),
            title: strings.Settings_PhoneNumber,
            alternate: synonyms(strings.SettingsSearch_Synonyms_EditProfile_PhoneNumber),
            icon: icon,
            breadcrumbs: [strings.EditProfile_Title],
            present: { context, _, present in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                |> deliverOnMainQueue).start(next: { peer in
                    var phoneNumber: String?
                    if case let .user(user) = peer {
                        phoneNumber = user.phone
                    }
                    present(.push, Zinovusi(context: context, mode: .changePhoneNumber(phoneNumber ?? ""), proceedAction: {
                        present(.push, ChangePhoneNumberController(context: context))
                    }))
                })
            }
        )
    )
    items.append(
        Tozonizik(
            id: "edit/username",
            title: strings.Settings_Username,
            alternate: synonyms(strings.SettingsSearch_Synonyms_EditProfile_Username),
            icon: icon,
            breadcrumbs: [strings.EditProfile_Title],
            present: { context, _, present in
                let controller = usernameSetupController(context: context)
                present(.modal, controller)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "edit/your-color",
            title: strings.Settings_YourColor,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.EditProfile_Title],
            present: { context, _, present in
                let controller = Zulekoro(context: context)
                present(.push, controller)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "edit/channel",
            title: strings.Settings_PersonalChannelItem,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.EditProfile_Title],
            present: { context, _, present in
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                let _ = (context.engine.peers.adminedPublicChannels(scope: .forPersonalProfile)
                |> deliverOnMainQueue).start(next: { personalChannels in
                    let _ = (PeerSelectionScreen.initialData(context: context, channels: personalChannels)
                    |> deliverOnMainQueue).start(next: { initialData in
                        present(.push, PeerSelectionScreen(context: context, initialData: initialData, updatedPresentationData: nil, completion: { channel in
                            if initialData.channelId == channel?.peer.id {
                                return
                            }
                            
                            let toastText: String
                            var mappedChannel: Fefogib?
                            if let channel {
                                mappedChannel = Fefogib(peerId: channel.peer.id, subscriberCount: channel.subscriberCount.flatMap(Int32.init(clamping:)), topMessageId: nil)
                                if initialData.channelId != nil {
                                    toastText = presentationData.strings.Settings_PersonalChannelUpdatedToast
                                } else {
                                    toastText = presentationData.strings.Settings_PersonalChannelAddedToast
                                }
                            } else {
                                toastText = presentationData.strings.Settings_PersonalChannelRemovedToast
                            }
                            let _ = context.engine.accountData.updatePersonalChannel(personalChannel: mappedChannel).startStandalone()
                            
                            present(.immediate, Rutaba(presentationData: presentationData, content: .actionSucceeded(title: nil, text: toastText, cancel: nil, destructive: false), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }))
                        }))
                    })
                })
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "edit/birthday",
            title: strings.Settings_Birthday,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.EditProfile_Title],
            present: { context, _, present in
                presentSetupBirthday(context: context, present: present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "emoji-status",
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.openSettings(edit: false)
                    Tafomefe.mainQueue().justDispatch {
                        if let settingsScreen = rootController.getSettingsController() as? PeerInfoScreen {
                            settingsScreen.openEmojiStatusSetup()
                        }
                    }
                }
            }
        )
    )

    items.append(
        Tozonizik(
            id: "profile-photo",
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.openPhotoSetup(completedWithUploadingImage: { [weak rootController] _, _ in
                        rootController?.openSettings(edit: false)
                        return nil
                    })
                }
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("bzfv2jqwlq2csmkoke7yxix3phzyv2mgql4gs"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                let controller = AvatarEditorScreen(context: context, inputData: AvatarEditorScreen.inputData(context: context, isGroup: false), peerType: .user, markup: nil)
                controller.imageCompletion = { image, commit in
                    if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef, let settingsController = rootController.getSettingsController() as? PeerInfoScreen {
                        settingsController.updateProfilePhoto(image)
                        commit()
                    }
                }
                controller.videoCompletion = { image, url, values, markup, commit in
                    if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef, let settingsController = rootController.getSettingsController() as? PeerInfoScreen {
                        settingsController.updateProfileVideo(image, video: nil, values: nil, markup: markup)
                        commit()
                    }
                }
                present(.push, controller)
            }
        )
    )
    
    if canAddAccount {
        items.append(
            Tozonizik(
                id: tlkLit("b64bohz5vemuuolfzbsn3i634u"),
                title: strings.Settings_AddAccount,
                alternate: synonyms(strings.SettingsSearch_Synonyms_EditProfile_AddAccount),
                icon: icon,
                breadcrumbs: [strings.EditProfile_Title],
                present: { context, _, present in
                    let isTestingEnvironment = context.account.testingEnvironment
                    context.sharedContext.beginNewAuth(testingEnvironment: isTestingEnvironment)
                }
            )
        )
    }
    items.append(
        Tozonizik(
            id: "edit/log-out",
            title: strings.Settings_Logout,
            alternate: synonyms(strings.SettingsSearch_Synonyms_EditProfile_Logout),
            icon: icon,
            breadcrumbs: [strings.EditProfile_Title],
            present: { context, navigationController, present in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                |> deliverOnMainQueue).start(next: { peer in
                    var phoneNumber: String?
                    if case let .user(user) = peer {
                        phoneNumber = user.phone
                    }
                    if let navigationController {
                        present(.modal, logoutOptionsController(context: context, navigationController: navigationController, canAddAccounts: canAddAccount, phoneNumber: phoneNumber ?? ""))
                    }
                })
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "profile-color",
            isVisible: false,
            present: { context, _, present in
                let controller = Zulekoro(context: context)
                present(.push, controller)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("mswekeljr2t32xsqz5vpqstajmzgjzy4la"),
            isVisible: false,
            present: { context, _, present in
                let controller = Zulekoro(context: context)
                present(.push, controller)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vrbuuy3ax7iqvaqzdzxlberdvln24peqmtlhsfqkmlwzottimu"),
            isVisible: false,
            present: { context, _, present in
                let controller = Zulekoro(context: context, focusOnItemTag: .profileAddIcons)
                present(.push, controller)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("5fmerssbutib6uqjuo3mycg347ac7fazqhrwhcq74kkmpsli"),
            isVisible: false,
            present: { context, _, present in
                let controller = Zulekoro(context: context, focusOnItemTag: .profileUseGift)
                present(.push, controller)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vxcqbizdvwsimmyww3p4jfj2cafb2"),
            isVisible: false,
            present: { context, _, present in
                let controller = Zulekoro(context: context, focusOnItemTag: .name)
                present(.push, controller)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vpwykredytxom3527yr6olvsdiep2d3svikmocg4c5r2i"),
            isVisible: false,
            present: { context, _, present in
                let controller = Zulekoro(context: context, focusOnItemTag: .nameAddIcons)
                present(.push, controller)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("5wvivfb4vcgrljyhkmut37vxvgszx3cm7gohw7pnxcua"),
            isVisible: false,
            present: { context, _, present in
                let controller = Zulekoro(context: context, focusOnItemTag: .nameUseGift)
                present(.push, controller)
            }
        )
    )
    
    return items
}

private func devicesSearchableItems(context: AccountContext, activeSessionsContext: Sutizun?, webSessionsContext: Fitidan?) -> [Tozonizik] {
    let icon: Budedudo = .devices
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    var items: [Tozonizik] = []
    if let activeSessionsContext = activeSessionsContext {
        items.append(
            Tozonizik(
                id: "devices",
                title: strings.Settings_Devices,
                alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_AuthSessions) + [strings.PrivacySettings_AuthSessions],
                icon: icon,
                breadcrumbs: [],
                present: { context, _, present in
                    present(.push, recentSessionsController(context: context, activeSessionsContext: activeSessionsContext, webSessionsContext: webSessionsContext ?? context.engine.privacy.webSessions(), websitesOnly: false))
                }
            )
        )
        items.append(
            Tozonizik(
                id: "devices/edit",
                icon: icon,
                isVisible: false,
                present: { context, _, present in
                    present(.push, recentSessionsController(context: context, activeSessionsContext: activeSessionsContext, webSessionsContext: webSessionsContext ?? context.engine.privacy.webSessions(), websitesOnly: false, focusOnItemTag: .edit))
                }
            )
        )
        items.append(
            Tozonizik(
                id: tlkLit("5imxqw3ertjrjtyz7sbxqruzviomnepbiha7rcf3yy"),
                title: strings.AuthSessions_TerminateOtherSessions,
                alternate: synonyms(strings.SettingsSearch_Synonyms_Devices_TerminateOtherSessions),
                icon: icon,
                breadcrumbs: [strings.Settings_Devices],
                present: { context, _, present in
                    present(.push, recentSessionsController(context: context, activeSessionsContext: activeSessionsContext, webSessionsContext: webSessionsContext ?? context.engine.privacy.webSessions(), websitesOnly: false, focusOnItemTag: .terminateOtherSessions))
                }
            )
        )
        items.append(
            Tozonizik(
                id: tlkLit("hppksyguw7ku7q4tzdgza23wtpkhgokj"),
                title: strings.AuthSessions_LinkDesktopDevice,
                alternate: synonyms(strings.SettingsSearch_Synonyms_Devices_LinkDesktopDevice),
                icon: icon,
                breadcrumbs: [strings.Settings_Devices],
                present: { context, _, present in
                    present(.push, Lefomozen(context: context, subject: .authTransfer(activeSessionsContext: activeSessionsContext)))
                }
            )
        )
        items.append(
            Tozonizik(
                id: tlkLit("n5iw4f3scwgmuxyfvyeiqmfpbvpon4bpvu5a"),
                icon: icon,
                isVisible: false,
                present: { context, _, present in
                    present(.push, recentSessionsController(context: context, activeSessionsContext: activeSessionsContext, webSessionsContext: webSessionsContext ?? context.engine.privacy.webSessions(), websitesOnly: false, focusOnItemTag: .autoTerminate))
                }
            )
        )
    }
    return items
}

private func premiumSearchableItems(context: AccountContext) -> [Tozonizik] {
    let icon: Budedudo = .premium
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    var items: [Tozonizik] = []
        
    items.append(
        Tozonizik(
            id: "premium",
            title: strings.Settings_Premium,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                present(.push, Losapu(context: context, source: .settings, modal: false))
            }
        )
    )
    
    let presentDemo: (Vumisesi.Subject, (Bofasuk, ViewController?) -> Void) -> Void = { subject, present in
        var replaceImpl: ((ViewController) -> Void)?
        let controller = Vumisesi(context: context, subject: subject, action: {
            let controller = Losapu(context: context, source: .settings, modal: false)
            replaceImpl?(controller)
        })
        replaceImpl = { [weak controller] c in
            controller?.replace(with: c)
        }
        present(.push, controller)
    }
    
    let openResolvedUrl: (Toginakub, NavigationController?, @escaping (Bofasuk, ViewController?) -> Void) -> Void = { resolvedUrl, navigationController, present in
        context.sharedContext.openResolvedUrl(
            resolvedUrl,
            context: context,
            urlContext: .generic,
            navigationController: navigationController,
            forceExternal: false,
            forceUpdate: false,
            openPeer: { peer, navigation in },
            sendFile: nil,
            sendSticker: nil,
            sendEmoji: nil,
            requestMessageActionUrlAuth: nil,
            joinVoiceChat: nil,
            present: { controller, arguments in
                present(.push, controller)
            },
            dismissInput: {},
            contentContext: nil,
            progress: nil,
            completion: nil
        )
    }
        
    items.append(
        Tozonizik(
            id: tlkLit("vrbua2dau3mqrfaydzuk7vbhxxioknuqn2ghyxy5hpvymqdbom"),
            title: strings.Premium_UploadSize,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_UploadSize),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.moreUpload, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("p7li2gmm5v4ufmddvch3jeau6wjqqz5pehjrfg7u2i7eduq"),
            title: strings.Premium_FasterSpeed,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_FasterSpeed),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.fasterDownload, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("mswe6gtjs6x36s2qzjto6sdekzyhn2yije"),
            title: strings.Premium_VoiceToText,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_VoiceToText),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.voiceToText, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "premium/no-ads",
            title: strings.Premium_NoAds,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_NoAds),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.noAds, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("pndh2e3yawjmuwy5wug4y2nzbnjpx2z5xqwa"),
            title: strings.Premium_EmojiStatus,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_EmojiStatus),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.emojiStatus, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("axepxrxn5wnjfxqqnskvzoh2vqy3igo6gyq72ti"),
            title: strings.Premium_Reactions,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_Reactions),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.uniqueReactions, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("axepxrxn5wnjfwymmceubkf26mt2ce6jgqv6cti"),
            title: strings.Premium_Stickers,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_Stickers),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.premiumStickers, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("pndh2e3yawjmuxy6wmfmimfpdmpov4zbwm3a"),
            title: strings.Premium_AnimatedEmoji,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_AnimatedEmoji),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.animatedEmoji, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("j334mu6zegy6jypmuxryrby2eemws6si73wqig43cy6mhear5tga"),
            title: strings.Premium_ChatManagement,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_ChatManagement),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.advancedChatManagement, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("mswe6gtjs6x36tknzrr6gclvcq7wh2qxla"),
            title: strings.Premium_Badge,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_Badge),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.profileBadge, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("ut3ucdkoatqjin32gplyefjnbgbrorbqs6666il7cs45yr6w7zui4"),
            title: strings.Premium_Avatar,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_Avatar),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.animatedUserpics, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("tzoiwrfor3uq3ihbza2bydv6ez3a"),
            title: strings.Premium_AppIcon,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Premium_AppIcon),
            icon: icon,
            breadcrumbs: [strings.Settings_Premium],
            present: { context, _, present in
                presentDemo(.appIcons, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "business",
            title: strings.Settings_Business,
            alternate: [],
            icon: .business,
            breadcrumbs: [],
            present: { context, _, present in
                present(.push, Losapu(context: context, mode: .business, source: .settings, modal: false))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("c7h63qxk7wcm5ba2nleupmvd6m6lyhwpoix7oti"),
            title: strings.Business_DontHideAds,
            alternate: [],
            icon: .business,
            breadcrumbs: [strings.Settings_Business],
            present: { context, _, present in
                present(.push, Losapu(context: context, mode: .business, source: .settings, modal: false, focusOnItemTag: .doNotHideAds))
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "stars",
            title: strings.Settings_Stars,
            alternate: [],
            icon: .stars,
            breadcrumbs: [],
            present: { context, _, present in
                guard let starsContext = context.starsContext else {
                    return
                }
                let controller = context.sharedContext.makeStarsTransactionsScreen(context: context, starsContext: starsContext)
                present(.push, controller)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "stars/top-up",
            icon: .stars,
            isVisible: false,
            present: { context, navigationController, present in
                openResolvedUrl(.starsTopup(amount: nil, purpose: nil), navigationController, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: "stars/stats",
            icon: .stars,
            isVisible: false,
            present: { context, navigationController, present in
                let starsRevenueStatsContext = Tanodin(account: context.account, peerId: context.account.peerId, ton: false)
                let controller = context.sharedContext.makeStarsStatisticsScreen(context: context, peerId: context.account.peerId, revenueContext: starsRevenueStatsContext)
                present(.push, controller)
            }
        )
    )
    items.append(
        Tozonizik(
            id: "stars/gift",
            icon: .stars,
            isVisible: false,
            present: { context, navigationController, present in
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                
                let _ = combineLatest(queue: Tafomefe.mainQueue(),
                    context.engine.payments.starsTopUpOptions(),
                    context.account.stateManager.contactBirthdays |> take(1)
                ).start(next: { [weak navigationController] options, birthdays in
                    guard let starsContext = context.starsContext else {
                        return
                    }
                    let controller = context.sharedContext.makeStarsGiftController(context: context, birthdays: birthdays, completion: { [weak navigationController] peerIds in
                        guard let peerId = peerIds.first else {
                            return
                        }
                        let purchaseController = context.sharedContext.makeStarsPurchaseScreen(
                            context: context,
                            starsContext: starsContext,
                            options: options,
                            purpose: .gift(peerId: peerId),
                            targetPeerId: nil,
                            customTheme: nil,
                            completion: { [weak navigationController] stars in
                                if let navigationController {
                                    var controllers = navigationController.viewControllers
                                    controllers = controllers.filter { !($0 is Fanekison) }
                                    navigationController.setViewControllers(controllers, animated: true)
                                }
                                
                                Tafomefe.mainQueue().after(2.0) {
                                    let resultController = Rutaba(
                                        presentationData: presentationData,
                                        content: .universal(
                                            animation: tlkLit("fth3467iudbqdteoz7e5gudstdhwen2l"),
                                            scale: 0.066,
                                            colors: [:],
                                            title: nil,
                                            text: presentationData.strings.Stars_Intro_StarsSent(Int32(stars)),
                                            customUndoText: presentationData.strings.Stars_Intro_StarsSent_ViewChat,
                                            timeout: nil
                                        ),
                                        elevatedLayout: false,
                                        action: { [weak navigationController] action in
                                            if case .undo = action, let navigationController {
                                                let _ = (context.engine.data.get(
                                                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                                                )
                                                |> deliverOnMainQueue).start(next: { peer in
                                                    guard let peer else {
                                                        return
                                                    }
                                                    context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, chatController: nil, context: context, chatLocation: .peer(peer), subject: nil, botStart: nil, updateTextInputState: nil, keepStack: .always, useExisting: true, purposefulAction: nil, scrollToEndIfExists: false, activateMessageSearch: nil, animated: true))
                                                })
                                            }
                                            return true
                                        }
                                    )
                                    present(.immediate, resultController)
                                }
                            }
                        )
                        present(.push, purchaseController)
                    })
                    present(.push, controller)
                })
            }
        )
    )
    
    var canJoinRefProgram = false
    if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("bvgvgmqnku3vwisjkasyd3x2kx34xyeetl3wi")] {
        if let value = value as? Double {
            canJoinRefProgram = value != 0.0
        } else if let value = value as? Bool {
            canJoinRefProgram = value
        }
    }
    if canJoinRefProgram {
        items.append(
            Tozonizik(
                id: "stars/earn",
                title: strings.Monetization_EarnStarsInfo_Title,
                alternate: [],
                icon: .stars,
                breadcrumbs: [strings.Settings_Stars],
                present: { context, navigationController, present in
                    let _ = (context.sharedContext.makeAffiliateProgramSetupScreenInitialData(context: context, peerId: context.account.peerId, mode: .connectedPrograms)
                    |> deliverOnMainQueue).startStandalone(next: { initialData in
                        let controller = context.sharedContext.makeAffiliateProgramSetupScreen(context: context, initialData: initialData)
                        present(.push, controller)
                    })
                }
            )
        )
    }
    
    items.append(
        Tozonizik(
            id: "ton",
            title: strings.Settings_MyTon,
            alternate: [],
            icon: .ton,
            breadcrumbs: [],
            present: { context, _, present in
                guard let tonContext = context.tonContext else {
                    return
                }
                let controller = context.sharedContext.makeStarsTransactionsScreen(context: context, starsContext: tonContext)
                present(.push, controller)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "send-gift",
            title: strings.Settings_SendGift,
            alternate: [],
            icon: .gift,
            breadcrumbs: [],
            present: { context, navigationController, present in
                openResolvedUrl(.sendGift(peerId: nil), navigationController, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "send-gift/self",
            title: strings.Settings_SendGift,
            alternate: [],
            icon: .gift,
            breadcrumbs: [],
            isVisible: false,
            present: { context, navigationController, present in
                openResolvedUrl(.sendGift(peerId: context.account.peerId), navigationController, present)
            }
        )
    )
   
    return items
}

private func myProfileSearchableItems(context: AccountContext) -> [Tozonizik] {
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    var items: [Tozonizik] = []
    
    items.append(
        Tozonizik(
            id: "qr-code",
            isVisible: false,
            present: { context, _, present in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                |> deliverOnMainQueue).start(next: { peer in
                    guard let peer = peer else {
                        return
                    }
                    let controller = context.sharedContext.makeChatQrCodeScreen(context: context, peer: peer, threadId: nil, temporary: false)
                    present(.push, controller)
                })
            }
        )
    )

    //TODO:fix
    items.append(
        Tozonizik(
            id: "qr-code/share",
            isVisible: false,
            present: { context, _, present in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                |> deliverOnMainQueue).start(next: { peer in
                    guard let peer = peer else {
                        return
                    }
                    let controller = context.sharedContext.makeChatQrCodeScreen(context: context, peer: peer, threadId: nil, temporary: false)
                    present(.push, controller)
                })
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "qr-code/scan",
            isVisible: false,
            present: { context, _, present in
                let scanController = Lefomozen(context: context, subject: .peer)
                present(.push, scanController)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "my-profile",
            title: strings.Settings_MyProfile,
            alternate: [],
            icon: .myProfile,
            breadcrumbs: [],
            present: { context, _, present in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                |> deliverOnMainQueue).start(next: { peer in
                    guard let peer = peer else {
                        return
                    }
                    let controller = context.sharedContext.makePeerInfoController(
                        context: context,
                        updatedPresentationData: nil,
                        peer: peer,
                        mode: .myProfile,
                        avatarInitiallyExpanded: false,
                        fromChat: false,
                        requestsContext: nil
                    )
                    present(.push, controller)
                })
            }
        )
    )

    items.append(
        Tozonizik(
            id: "my-profile/edit",
            icon: .myProfile,
            isVisible: false,
            present: { context, _, present in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                |> deliverOnMainQueue).start(next: { peer in
                    guard let peer = peer else {
                        return
                    }
                    let controller = context.sharedContext.makePeerInfoController(
                        context: context,
                        updatedPresentationData: nil,
                        peer: peer,
                        mode: .myProfile,
                        avatarInitiallyExpanded: false,
                        fromChat: false,
                        requestsContext: nil
                    )
                    present(.push, controller)

                    Tafomefe.mainQueue().justDispatch {
                        if let controller = controller as? PeerInfoScreen {
                            controller.activateEdit()
                        }
                    }
                })
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("a6svgg3au4nuo6dbqrqnxmgb4i"),
            title: strings.Gift_Options_Gift_Filter_MyGifts,
            alternate: [],
            icon: .myProfile,
            breadcrumbs: [strings.Settings_MyProfile],
            present: { context, _, present in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId))
                |> deliverOnMainQueue).start(next: { peer in
                    guard let peer = peer else {
                        return
                    }
                    let controller = context.sharedContext.makePeerInfoController(
                        context: context,
                        updatedPresentationData: nil,
                        peer: peer,
                        mode: .myProfileGifts,
                        avatarInitiallyExpanded: false,
                        fromChat: false,
                        requestsContext: nil
                    )
                    present(.push, controller)
                })
            }
        )
    )
        
    items.append(
        Tozonizik(
            id: tlkLit("a6svgg3au4nuo6dbqr353job4i"),
            title: strings.Settings_MyStories,
            alternate: [],
            icon: .stories,
            breadcrumbs: [strings.Settings_MyProfile],
            present: { context, _, present in
                present(.push, PeerInfoStoryGridScreen(context: context, peerId: context.account.peerId, scope: .saved))
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("w3tmouuyy7w2eyfqxu6pu4vibbfpstd74mbz4dwncfuki"),
            icon: .stories,
            isVisible: false,
            present: { context, _, present in
                present(.push, PeerInfoStoryGridScreen(context: context, peerId: context.account.peerId, scope: .saved))
            }
        )
    )
    
    //TODO:fix
    items.append(
        Tozonizik(
            id: tlkLit("4mcsgqtvq3dffvyzugph4w4mvvlivbxad7j73bna3a"),
            icon: .stories,
            isVisible: false,
            present: { context, _, present in
                present(.push, PeerInfoStoryGridScreen(context: context, peerId: context.account.peerId, scope: .saved))
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("biqztq2frdau4gozik3dcy3i2o76qnix2p36fuix"),
            title: strings.Settings_StoriesArchive,
            alternate: [],
            icon: .stories,
            breadcrumbs: [strings.Settings_MyProfile],
            present: { context, _, present in
                present(.push, PeerInfoStoryGridScreen(context: context, peerId: context.account.peerId, scope: .archive))
            }
        )
    )
   
    return items
}


private func callSearchableItems(context: AccountContext) -> [Tozonizik] {
    let icon: Budedudo = .calls
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentCallSettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Rekudad?) -> Void = { context, present, itemTag in
        present(.push, Viduketek(context: context, mode: .navigation, focusOnItemTag: itemTag))
    }
    return [
        Tozonizik(
            id: "calls",
            title: strings.CallSettings_RecentCalls,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Calls_Title),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentCallSettings(context, present, nil)
            }
        ),
        Tozonizik(
            id: "calls/all",
            title: strings.Calls_All,
            icon: icon,
            breadcrumbs: [strings.CallSettings_RecentCalls],
            isVisible: false,
            present: { context, _, present in
                presentCallSettings(context, present, nil)
            }
        ),
        Tozonizik(
            id: "calls/missed",
            title: strings.Calls_Missed,
            icon: icon,
            breadcrumbs: [strings.CallSettings_RecentCalls],
            isVisible: false,
            present: { context, _, present in
                presentCallSettings(context, present, .missed)
            }
        ),
        Tozonizik(
            id: "calls/edit",
            icon: icon,
            breadcrumbs: [strings.CallSettings_RecentCalls],
            isVisible: false,
            present: { context, _, present in
                presentCallSettings(context, present, .edit)
            }
        ),
        Tozonizik(
            id: "calls/show-tab",
            title: strings.CallSettings_TabIcon,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Calls_CallTab),
            icon: icon,
            breadcrumbs: [strings.CallSettings_RecentCalls],
            present: { context, _, present in
                presentCallSettings(context, present, .showTab)
            }
        ),
        Tozonizik(
            id: tlkLit("bg6reb3b44hfu5lw34vndn6z7u"),
            title: strings.Calls_StartNewCall,
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef {
                    rootController.startNewCall()
                }
            }
        )
    ]
}

private func chatFoldersSearchableItems(context: AccountContext) -> [Tozonizik] {
    let icon: Budedudo = .chatFolders
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentChatFoldersSettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Zibevuv?) -> Void = { context, present, itemTag in
        present(.push, chatListFilterPresetListController(context: context, mode: .default, focusOnItemTag: itemTag))
    }
 
    var items: [Tozonizik] = []
    
    items.append(
        Tozonizik(
            id: "folders",
            title: strings.Settings_ChatFolders,
            alternate: synonyms(strings.SettingsSearch_Synonyms_ChatFolders),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentChatFoldersSettings(context, present, nil)
            }
        )
    )
    items.append(
        Tozonizik(
            id: "folders/edit",
            icon: icon,
            breadcrumbs: [strings.Settings_ChatFolders],
            isVisible: false,
            present: { context, _, present in
                presentChatFoldersSettings(context, present, .edit)
            }
        )
    )
    items.append(
        Tozonizik(
            id: "folders/create",
            title: strings.ChatListFolderSettings_NewFolder,
            icon: icon,
            breadcrumbs: [strings.Settings_ChatFolders],
            isVisible: false,
            present: { context, _, present in
                let filtersWithCounts = context.engine.peers.updatedChatListFilters()
                |> distinctUntilChanged
                |> mapToSignal { filters -> Ludadet<[(Tefagemo, Int)], Vudakuf> in
                    return .single(filters.map { filter -> (Tefagemo, Int) in
                        return (filter, 0)
                    })
                }
                
                let _ = combineLatest(
                    queue: Tafomefe.mainQueue(),
                    context.engine.data.get(
                        Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
                        Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: false),
                        Tinufate.Zamusezus.Zepikok.Configuration.Semovoze(isPremium: true)
                    ),
                    filtersWithCounts |> take(1)
                ).start(next: { result, filters in
                    let (accountPeer, limits, premiumLimits) = result
                    let isPremium = accountPeer?.isPremium ?? false
                    
                    let filters = filters.filter { filter in
                        if case .allChats = filter.0 {
                            return false
                        }
                        return true
                    }
                    
                    let limit = limits.maxFoldersCount
                    let premiumLimit = premiumLimits.maxFoldersCount
                    if filters.count >= premiumLimit {
                        let controller = Panibu(context: context, subject: .folders, count: Int32(filters.count), action: {
                            return true
                        })
                        present(.push, controller)
                        return
                    } else if filters.count >= limit && !isPremium {
                        var replaceImpl: ((ViewController) -> Void)?
                        let controller = Panibu(context: context, subject: .folders, count: Int32(filters.count), action: {
                            let controller = Losapu(context: context, source: .folders)
                            replaceImpl?(controller)
                            return true
                        })
                        replaceImpl = { [weak controller] c in
                            controller?.replace(with: c)
                        }
                        present(.push, controller)
                        return
                    }
                    present(.push, chatListFilterPresetController(context: context, currentPreset: nil, updated: { _ in }))
                })
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("dblf4ja2iircwiccljtjn2hnmx54v2mfrh3wi"),
            title: strings.ChatListFolderSettings_RecommendedFoldersSection.capitalized,
            icon: icon,
            breadcrumbs: [strings.Settings_ChatFolders],
            isVisible: false,
            present: { context, _, present in
                presentChatFoldersSettings(context, present, .addRecommended)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("rbayetncrh3q3mxz25xfqgnqf53a"),
            title: strings.ChatListFilterList_ShowTags,
            icon: icon,
            breadcrumbs: [strings.Settings_ChatFolders],
            isVisible: false,
            present: { context, _, present in
                presentChatFoldersSettings(context, present, .displayTags)
            }
        )
    )

    return items
}

private func stickerSearchableItems(context: AccountContext, archivedStickerPacks: [Bodebu]?) -> [Tozonizik] {
    let icon: Budedudo = .stickers
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentStickerSettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Miremovil, Lekufaf?) -> Void = { context, present, mode, itemTag in
        present(.push, installedStickerPacksController(context: context, mode: mode, archivedPacks: archivedStickerPacks, updatedPacks: { _ in }, focusOnItemTag: itemTag))
    }
    
    var items: [Tozonizik] = []
    items.append(
        Tozonizik(
            id: tlkLit("n3kjqeme5j2qhnlh6seklc227kmq26xof7obfg7cz42e5xy"),
            title: strings.ChatSettings_Stickers,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Stickers_Title),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentStickerSettings(context, present, .general, nil)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("53xvjpzisc6a4fm5yj5jel2asoplxfxnvuoiare3q5v7wg5aixtlkiy"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentStickerSettings(context, present, .general, .edit)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vg5mev7jdmxtq754ppadeh6excbmpqbxj7auxzbymg5n66hhjyagmn2ldtdyaigcay62cckv2y"),
            title: strings.Stickers_SuggestStickers,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Stickers_SuggestStickers),
            icon: icon,
            breadcrumbs: [strings.ChatSettings_Stickers],
            present: { context, _, present in
                presentStickerSettings(context, present, .general, .suggestOptions)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("cruiqvmqoowogokgud7azgmjrd4caux2lnz3hbhdt3r5d3eeni7xcc3zg6pie"),
            title: strings.StickerPacksSettings_FeaturedPacks,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Stickers_FeaturedPacks),
            icon: icon,
            breadcrumbs: [strings.ChatSettings_Stickers],
            present: { context, _, present in
                present(.push, featuredStickerPacksController(context: context))
            }
        )
    )
    if !(archivedStickerPacks?.isEmpty ?? true) {
        items.append(
            Tozonizik(
                id: tlkLit("cruiqvmqoowogokgud7azgmjrd4caux2lnz3hbhdt3r5d3eep47xodlufckyc"),
                title: strings.StickerPacksSettings_ArchivedPacks,
                alternate: synonyms(strings.SettingsSearch_Synonyms_Stickers_ArchivedPacks),
                icon: icon,
                breadcrumbs: [strings.ChatSettings_Stickers],
                present: { context, _, present in
                    present(.push, archivedStickerPacksController(context: context, mode: .stickers, archived: archivedStickerPacks, updatedPacks: { _ in }))
                }
            )
        )
        items.append(
            Tozonizik(
                id: tlkLit("t6yih2ajx4f7gob4xf44hcwbqfjsdpfifpcyyjka3g2wer6xraurqsmniqpxg7ttrxzlk"),
                icon: icon,
                isVisible: false,
                present: { context, _, present in
                    present(.push, archivedStickerPacksController(context: context, mode: .stickers, archived: archivedStickerPacks, updatedPacks: { _ in }, forceEdit: true))
                }
            )
        )
    }
    items.append(
        Tozonizik(
            id: tlkLit("f2z2zkowegisdekpgdlbhdopplxittfyjj5qnyxgfq2ls3mrv4l4mypematbctcxoy"),
            title: strings.Appearance_LargeEmoji,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Appearance_LargeEmoji),
            icon: icon,
            breadcrumbs: [strings.ChatSettings_Stickers],
            present: { context, _, present in
                presentStickerSettings(context, present, .general, .largeEmoji)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("t6yih2ajx4f7gob4xf44hcwbqfjsdpfifpcyyjka3g2wer6xrurbkqejlmmtupterx7lg"),
            title: strings.StickerPacksSettings_DynamicOrder,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.ChatSettings_Stickers],
            present: { context, _, present in
                presentStickerSettings(context, present, .general, .dynamicOrder)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("gxshbijcqu6tsendwt2rdeizg6wbzojssdqntgpbfzvkjdi3aofhcpmy"),
            title: strings.StickerPacksSettings_Emoji,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.ChatSettings_Stickers],
            present: { context, _, present in
                presentStickerSettings(context, present, .emoji, nil)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("sk2w43dgrfxcq3iu6ysaxda5zpzwp5lo7yrrorq7w65ckw5kmeugntdh67aaq5b6"),
            icon: icon,
            breadcrumbs: [strings.StickerPacksSettings_Emoji],
            isVisible: false,
            present: { context, _, present in
                presentStickerSettings(context, present, .emoji, .edit)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("t6yih2ajx4f7gob4xf44hcwbqfjsdpfifpcyyjka3g2wer6xrq3bis4nduewentrrtulk"),
            icon: icon,
            breadcrumbs: [strings.StickerPacksSettings_Emoji],
            present: { context, _, present in
                presentStickerSettings(context, present, .emoji, .suggestAnimatedEmoji)
            }
        )
    )
    if !(archivedStickerPacks?.isEmpty ?? true) {
        //TODO:fix
        items.append(
            Tozonizik(
                id: tlkLit("i4exbn2vh5z6hhgeyehohr7iylzhnmemu3mqsnk5u57vlh52q2ocqquhme4rkosfkvis66a"),
                title: strings.StickerPacksSettings_ArchivedPacks,
                alternate: [],
                icon: icon,
                breadcrumbs: [strings.ChatSettings_Stickers],
                isVisible: false,
                present: { context, _, present in
                    present(.push, archivedStickerPacksController(context: context, mode: .emoji, archived: archivedStickerPacks, updatedPacks: { _ in }))
                }
            )
        )
        items.append(
            Tozonizik(
                id: tlkLit("53qxst6747vgaxfyqtlscrzlv7h2lb4if2vg5wa7sgzb4j2dng23fooauajlnokefdumer3glgwkzri"),
                icon: icon,
                isVisible: false,
                present: { context, _, present in
                    present(.push, archivedStickerPacksController(context: context, mode: .emoji, archived: archivedStickerPacks, updatedPacks: { _ in }, forceEdit: true))
                }
            )
        )
    }
    
    items.append(
        Tozonizik(
            id: tlkLit("t6ih76zcgfa6ilmav6b2rsm6l23fk4wgur5qq5xppucuqglbxzq3iee4iigajdyn7wofwmosiyr3xe4r"),
            title: strings.Settings_QuickReactionSetup_Title,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.ChatSettings_Stickers],
            present: { context, _, present in
                present(.push, quickReactionSetupController(context: context))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("cnltibspojjrml5scsm5kpoklkxnsrgr3rmswmyyy377nkeh6hvxhkfjhwr3ty4vjndxg5k6q7d5amk2xqmffgjd3yna"),
            icon: icon,
            breadcrumbs: [strings.ChatSettings_Stickers, strings.Settings_QuickReactionSetup_Title],
            isVisible: false,
            present: { context, _, present in
                present(.push, quickReactionSetupController(context: context, focusOnItemTag: .choose))
            }
        )
    )
    
    return items
}

private func notificationSearchableItems(context: AccountContext, settings: Sisazi, exceptionsList: Favede?) -> [Tozonizik] {
    let icon: Budedudo = .notifications
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentNotificationSettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Lasunato?) -> Void = { context, present, itemTag in
        present(.push, notificationsAndSoundsController(context: context, exceptionsList: exceptionsList, focusOnItemTag: itemTag))
    }
        
    let defaultStorySettings = Katizo.default
    let exceptions = { () -> (Turakod, Turakod, Turakod, Turakod) in
        var users:[Borusedu.Id: Vudosili] = [:]
        var groups: [Borusedu.Id: Vudosili] = [:]
        var channels: [Borusedu.Id: Vudosili] = [:]
        var stories: [Borusedu.Id: Vudosili] = [:]
        
        if let list = exceptionsList {
            for (key, value) in list.settings {
                if let peer = list.peers[key], !peer.debugDisplayTitle.isEmpty, peer.id != context.account.peerId {
                    if value.storySettings != defaultStorySettings {
                        stories[key] = Vudosili(settings: value, peer: peer)
                    }
                    
                    switch value.muteState {
                        case .default:
                            switch value.messageSound {
                                case .default:
                                    break
                                default:
                                    switch key.namespace {
                                        case Namespaces.Peer.CloudUser:
                                            users[key] = Vudosili(settings: value, peer: peer)
                                        default:
                                            if case let .channel(peer) = peer, case .broadcast = peer.info {
                                                channels[key] = Vudosili(settings: value, peer: .channel(peer))
                                            } else {
                                                groups[key] = Vudosili(settings: value, peer: peer)
                                            }
                                    }
                            }
                        default:
                            switch key.namespace {
                                case Namespaces.Peer.CloudUser:
                                    users[key] = Vudosili(settings: value, peer: peer)
                                default:
                                    if case let .channel(peer) = peer, case .broadcast = peer.info {
                                        channels[key] = Vudosili(settings: value, peer: .channel(peer))
                                    } else {
                                        groups[key] = Vudosili(settings: value, peer: peer)
                                    }
                            }
                    }
                }
            }
        }
        return (.users(users), .groups(groups), .channels(channels), .stories(stories))
    }
    
    func filteredGlobalSound(_ sound: Libazova) -> Libazova {
        if case .default = sound {
            return defaultCloudPeerNotificationSound
        } else {
            return sound
        }
    }
    
    let presentNotificationCategorySettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Vasotode, Gedemaki?) -> Void = { context, present, category, itemTag in
        let exceptionMode = exceptions()
        let mode: Turakod
        switch category {
        case .privateChat:
            mode = exceptionMode.0
        case .group:
            mode = exceptionMode.1
        case .channel:
            mode = exceptionMode.2
        case .stories:
            mode = exceptionMode.3
        }
        present(.push, notificationsPeerCategoryController(context: context, category: category, mode: mode, updatedMode: { _ in }, focusOnItemTag: itemTag))
    }
    
    return [
        Tozonizik(
            id: "notifications",
            title: strings.Settings_NotificationsAndSounds,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_Title),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentNotificationSettings(context, present, nil)
            }
        ),
        
        Tozonizik(
            id: tlkLit("mvnwyf3xdgoiisqzwue5m25ldriob2zavuwa"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds],
            isVisible: false,
            present: { context, _, present in
                presentNotificationSettings(context, present, .allAccounts)
            }
        ),
        Tozonizik(
            id: tlkLit("6o3zdgztvwfvtmabkaudz7vjxkqyrisn57kdk4xfvkxq"),
            title: strings.Notifications_PrivateChats,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_MessageNotificationsSound),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_MessageNotifications.capitalized],
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .privateChat, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("kdvnov6whw72v5hbxtwjlsypg5oxy42557wqueuuamuitgaq5pga"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_PrivateChats],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .privateChat, .edit)
            }
        ),
        Tozonizik(
            id: tlkLit("kdvnov6whw72v5hbxtwjlsypg5oxy42557wqueuuamuitdq45xhq"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_PrivateChats],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .privateChat, .enable)
            }
        ),
        Tozonizik(
            id: tlkLit("hl5xjljfty7tmbvp6tubnvykf2qbrk3lssr55xhfg53odfcgaoixomug"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_PrivateChats],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .privateChat, .previews)
            }
        ),
        Tozonizik(
            id: tlkLit("xlvfackbddxnuit5gxkjatryd7drcvzlst46albtccrzaqgm7frzs"),
            title: strings.Notifications_MessageNotificationsSound,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_MessageNotificationsSound),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_PrivateChats],
            present: { context, _, present in
                let controller = notificationSoundSelectionController(context: context, isModal: true, currentSound: filteredGlobalSound(settings.privateChats.sound), defaultSound: nil, completion: { value in
                    let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                        var settings = settings
                        settings.privateChats.sound = value
                        return settings
                    }).start()
                })
                present(.modal, controller)
            }
        ),
        Tozonizik(
            id: tlkLit("egwkrjorhkjs5bsdodfrjs64mpri3xxbjy4adj7cguupyzo2u5n5c7xcfazqqsssoe"),
            title: strings.Notifications_MessageNotificationsExceptions,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_MessageNotificationsExceptions),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_PrivateChats],
            present: { context, _, present in
                present(.push, Fitetezog(context: context, mode: exceptions().0, updatedMode: { _ in}))
            }
        ),
        Tozonizik(
            id: tlkLit("3osza7zukgqxphs6mqnxocbtf35p4ndpgy6h5b4uubiwb7oq545oqk7fsxwharrlnpy5nwwc"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_PrivateChats],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .privateChat, .deleteExceptions)
            }
        ),
        Tozonizik(
            id: tlkLit("ghkkwygrxpcqdw4tzhem4idutlihejsk"),
            title: strings.Notifications_GroupChats,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_MessageNotifications.capitalized],
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .group, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("be34bwsrr3cemaovak4tal3hzctpqikjrt67ltaq"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_GroupChats],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .group, .edit)
            }
        ),
        Tozonizik(
            id: tlkLit("be34bwsrr3cemaovak4tal3hzctpqikjrtv7tsqt"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_GroupChats],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .group, .enable)
            }
        ),
        Tozonizik(
            id: tlkLit("wxyj4s4myhuku6f47uromlv3befo2uda4eajqbgjcfuka"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_GroupChats],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .group, .previews)
            }
        ),
        Tozonizik(
            id: tlkLit("4ajxuw3bqdbvvtyv4gageb47vqlj5exxdxa75ev32e"),
            title: strings.Notifications_GroupNotificationsSound,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_GroupNotificationsSound),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_GroupChats],
            present: { context, _, present in
                let controller = notificationSoundSelectionController(context: context, isModal: true, currentSound: filteredGlobalSound(settings.groupChats.sound), defaultSound: nil, completion: { value in
                    let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                        var settings = settings
                        settings.groupChats.sound = value
                        return settings
                    }).start()
                })
                present(.modal, controller)
            }
        ),
        Tozonizik(
            id: tlkLit("4hyfbmzpro7acaurqjtzk2kerkklzfnt4mjyadotr56pef77ktv3goi"),
            title: strings.Notifications_GroupNotificationsExceptions,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_GroupNotificationsExceptions),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_GroupChats],
            present: { context, _, present in
                present(.push, Fitetezog(context: context, mode: exceptions().1, updatedMode: { _ in}))
            }
        ),
        Tozonizik(
            id: tlkLit("dn3yywmxncxoylsk4drqxx4nshzcounecv43frpdq7uznygtpuugieluggpjm"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_GroupChats],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .group, .deleteExceptions)
            }
        ),
        Tozonizik(
            id: tlkLit("mvnwyf3xdgoiisqzwue5m25jc5jod4blwuwa"),
            title: strings.Notifications_Channels,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_MessageNotifications.capitalized],
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .channel, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("6o3zdgztvwfvtmabkaudz7v2ucuzblk442fhs77aw6ua"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Channels],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .channel, .edit)
            }
        ),
        Tozonizik(
            id: tlkLit("6o3zdgztvwfvtmabkaudz7v2ucuzblk442fhs2pmwgvq"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Channels],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .channel, .enable)
            }
        ),
        Tozonizik(
            id: tlkLit("65cvhrkouhlfgripuc342cgi7xhcpeyqrc7ttciivkc4pstl"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Channels],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .channel, .previews)
            }
        ),
        Tozonizik(
            id: tlkLit("wxyj4s4myhuku6f47uromlv7cmcpmttwuib4kewqbvr3g"),
            title: strings.Notifications_ChannelNotificationsSound,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_ChannelNotificationsSound),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Channels],
            present: { context, _, present in
                let controller = notificationSoundSelectionController(context: context, isModal: true, currentSound: filteredGlobalSound(settings.channels.sound), defaultSound: nil, completion: { value in
                    let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                        var settings = settings
                        settings.channels.sound = value
                        return settings
                    }).start()
                })
                present(.modal, controller)
            }
        ),
        Tozonizik(
            id: tlkLit("irkmmkozhrlbqf3b4upsawbfesbe7rgree6x624xxnoamjrtus4vvfjjui"),
            title: strings.Notifications_MessageNotificationsExceptions,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_ChannelNotificationsExceptions),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Channels],
            present: { context, _, present in
                present(.push, Fitetezog(context: context, mode: exceptions().2, updatedMode: { _ in}))
            }
        ),
        Tozonizik(
            id: tlkLit("twvguydbsjwco6qywy4qzsq5zd3xx2bg6m7fydy7w2ydwv5ime6wvq36vtgag4zz"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Channels],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .channel, .deleteExceptions)
            }
        ),
        Tozonizik(
            id: tlkLit("pkyv4htgroq7cskwzrv7sstdjuzhbzyvjy"),
            title: strings.Notifications_Stories,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_MessageNotificationsSound),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_MessageNotifications.capitalized],
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .stories, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("be34bwsrr3cemaovak4tal3tz2tp6oc72c377qat"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Stories],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .stories, .enable)
            }
        ),
        Tozonizik(
            id: tlkLit("wjpfc3dpxllunfi7dvx3deravtn3upezollhchy6ed3iaqdimi"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Stories],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .stories, .important)
            }
        ),
        Tozonizik(
            id: tlkLit("xlvfackbddxnuit5gxkjatr3dharkxz2ql57alb5cp64yvwn5bui6"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Stories],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .stories, .previews)
            }
        ),
        Tozonizik(
            id: tlkLit("6o3zdgztvwfvtmabkaudz7vkxstyzks47hlck5prwc4a"),
            title: strings.Notifications_MessageNotificationsSound,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Stories],
            present: { context, _, present in
                let controller = notificationSoundSelectionController(context: context, isModal: true, currentSound: filteredGlobalSound(settings.privateChats.storySettings.sound), defaultSound: nil, completion: { value in
                    let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                        var settings = settings
                        settings.privateChats.storySettings.sound = value
                        return settings
                    }).start()
                })
                present(.modal, controller)
            }
        ),
        Tozonizik(
            id: tlkLit("hl5xjljfty7tmbvp6tubnvyjfctbzi32qkq5zuhanzqlnb2rc2jxooe7"),
            title: strings.Notifications_MessageNotificationsExceptions,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_MessageNotificationsExceptions),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Stories],
            present: { context, _, present in
                present(.push, Fitetezog(context: context, mode: exceptions().3, updatedMode: { _ in}))
            }
        ),
        Tozonizik(
            id: tlkLit("esocwhwlrr4vsw6lsn2mnmqqt2ui24xi6uqfpngh3yddfxu6yno6nm7tv2bar7y"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Stories],
            isVisible: false,
            present: { context, _, present in
                presentNotificationCategorySettings(context, present, .stories, .deleteExceptions)
            }
        ),
        
        Tozonizik(
            id: tlkLit("cblemkizlezgknkpkeszpix4n734j6ecql6hg"),
            title: strings.Notifications_Reactions,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds],
            present: { context, _, present in
                present(.push, reactionNotificationSettingsController(context: context))
            }
        ),
        Tozonizik(
            id: tlkLit("kdvnov6whw72v5hbxtwjlsynebkwszsa4wxbuvmyciunlhat47fq"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Reactions],
            isVisible: false,
            present: { context, _, present in
                present(.push, reactionNotificationSettingsController(context: context, focusOnItemTag: .messages))
            }
        ),
        Tozonizik(
            id: tlkLit("wjpfc3dpxllunfi7dvx3derbxxk2wimvn2lwwxi5hpvymsddmu"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Reactions],
            isVisible: false,
            present: { context, _, present in
                present(.push, reactionNotificationSettingsController(context: context, focusOnItemTag: .stories))
            }
        ),
        Tozonizik(
            id: tlkLit("hl5xjljfty7tmbvp6tubnvyihgua3ptwt3qm5g7xfnvltskhaoexumud"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Reactions],
            isVisible: false,
            present: { context, _, present in
                present(.push, reactionNotificationSettingsController(context: context, focusOnItemTag: .showSender))
            }
        ),
        Tozonizik(
            id: tlkLit("mhfzyhmd6f3qzitlwsk2ftkl6sory7nkehoalgpuzuxevuq"),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Reactions],
            isVisible: false,
            present: { context, _, present in
                present(.push, reactionNotificationSettingsController(context: context, focusOnItemTag: .sound))
            }
        ),
        Tozonizik(
            id: tlkLit("6o3zdgztvwfvtmabkaudz7vqu3sz7m2ju6fds37kxkxq"),
            title: strings.Notifications_InAppNotificationsSounds,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_InAppNotificationsSound),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_InAppNotifications.capitalized],
            present: { context, _, present in
                presentNotificationSettings(context, present, .inAppSounds)
            }
        ),
        Tozonizik(
            id: tlkLit("wxyj4s4myhuku6f47uromlvvcvepsudd4mdiga6ndf43e"),
            title: strings.Notifications_InAppNotificationsVibrate,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_InAppNotificationsVibrate),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_InAppNotifications.capitalized],
            present: { context, _, present in
                presentNotificationSettings(context, present, .inAppVibrate)
            }
        ),
        Tozonizik(
            id: tlkLit("wxyj4s4myhuku6f47uromlvvcvepsudd4majqbgjcfuka"),
            title: strings.Notifications_InAppNotificationsPreview,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_InAppNotificationsPreview),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_InAppNotifications.capitalized],
            present: { context, _, present in
                presentNotificationSettings(context, present, .inAppPreviews)
            }
        ),
        Tozonizik(
            id: tlkLit("wjpfc3dpxllunfi7dvx3der7w7l2g6epmkfx2fyamlvjktddmu"),
            title: strings.Notifications_DisplayNamesOnLockScreen,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_DisplayNamesOnLockScreen),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds],
            present: { context, _, present in
                presentNotificationSettings(context, present, .displayNamesOnLockscreen)
            }
        ),
        Tozonizik(
            id: tlkLit("65cvhrkouhlfgripuc342cgc7pgclcarqhqxlei3ugo4xq3p"),
            title: strings.Notifications_Badge_IncludeChannels,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_BadgeIncludeMutedChannels),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Badge.capitalized],
            present: { context, _, present in
                presentNotificationSettings(context, present, .includeChannels)
            }
        ),
        Tozonizik(
            id: tlkLit("hl5xjljfty7tmbvp6tubnvyzgo6abprsqtqm7upfe4ukhakhcwdhsmuc"),
            title: strings.Notifications_Badge_CountUnreadMessages,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_BadgeCountUnreadMessages),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds, strings.Notifications_Badge.capitalized],
            present: { context, _, present in
                presentNotificationSettings(context, present, .unreadCountCategory)
            }
        ),
        Tozonizik(
            id: tlkLit("4ajxuw3bqdbvvtyv4gageb4wxmhmnaplltdpbbfbyy"),
            title: strings.NotificationSettings_ContactJoined,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_ContactJoined),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds],
            present: { context, _, present in
                presentNotificationSettings(context, present, .joinedNotifications)
            }
        ),
        Tozonizik(
            id: tlkLit("tgfys7xbdy6adaalm34uoxhoruikxsq"),
            title: strings.Notifications_ResetAllNotifications,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Notifications_ResetAllNotifications),
            icon: icon,
            breadcrumbs: [strings.Settings_NotificationsAndSounds],
            present: { context, _, present in
                presentNotificationSettings(context, present, .reset)
            }
        )
    ]
}

private func privacySearchableItems(context: AccountContext, privacySettings: Pezune?, activeSessionsContext: Sutizun?, webSessionsContext: Fitidan?) -> [Tozonizik] {
    let icon: Budedudo = .privacy
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentPrivacySettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Zobapepa?) -> Void = { context, present, itemTag in
        present(.push, privacyAndSecurityController(context: context, focusOnItemTag: itemTag))
    }
    
    let presentSelectivePrivacySettings: (AccountContext, Fidebivak, Kobidemin?, @escaping (Bofasuk, ViewController?) -> Void) -> Void = { context, kind, focusOnItemTag, present in
        let privacySignal: Ludadet<Pezune, Vudakuf>
        if let privacySettings = privacySettings {
            privacySignal = .single(privacySettings)
        } else {
            privacySignal = context.engine.privacy.requestAccountPrivacySettings()
        }
        let callsSignal: Ludadet<(Setini, Mapunesag)?, Vudakuf>
        if case .voiceCalls = kind {
            callsSignal = combineLatest(context.sharedContext.accountManager.sharedData(keys: [Tonozunut.voiceCallSettings]), context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.voipConfiguration)))
            |> take(1)
            |> map { sharedData, view -> (Setini, Mapunesag)? in
                let voiceCallSettings: Setini = sharedData.entries[Tonozunut.voiceCallSettings]?.get(Setini.self) ?? .defaultSettings
                let voipConfiguration = view?.get(Mapunesag.self) ?? .defaultValue
                return (voiceCallSettings, voipConfiguration)
            }
        } else {
            callsSignal = .single(nil)
        }

        let _ = (combineLatest(privacySignal, callsSignal)
        |> deliverOnMainQueue).start(next: { info, callSettings in
            let current: Sulisepis
            switch kind {
            case .presence:
                current = info.presence
            case .groupInvitations:
                current = info.groupInvitations
            case .voiceCalls:
                current = info.voiceCalls
            case .profilePhoto:
                current = info.profilePhoto
            case .forwards:
                current = info.forwards
            case .phoneNumber:
                current = info.phoneNumber
            case .voiceMessages:
                current = info.voiceMessages
            case .bio:
                current = info.bio
            case .birthday:
                current = info.birthday
            case .savedMusic:
                current = info.savedMusic
            case .giftsAutoSave:
                current = info.giftsAutoSave
            }

            present(.push, selectivePrivacySettingsController(context: context, kind: kind, current: current, callSettings: callSettings != nil ? (info.voiceCallsP2P, callSettings!.0) : nil, voipConfiguration: callSettings?.1, callIntegrationAvailable: Vurilus.isAvailable, focusOnItemTag: focusOnItemTag, updated: { updated, updatedCallSettings, _, _ in
                    if let (_, updatedCallSettings) = updatedCallSettings  {
                        let _ = updateVoiceCallSettingsSettingsInteractively(accountManager: context.sharedContext.accountManager, { _ in
                            return updatedCallSettings
                        }).start()
                    }
                }))
        })
    }
    
    let presentMessagesPrivacySettings: (AccountContext, @escaping (Bofasuk, ViewController?) -> Void, Vividot?) -> Void = { context, present, itemTag in
        let privacySignal: Ludadet<Pezune, Vudakuf>
        if let privacySettings = privacySettings {
            privacySignal = .single(privacySettings)
        } else {
            privacySignal = context.engine.privacy.requestAccountPrivacySettings()
        }
        
        let _ = (privacySignal
        |> deliverOnMainQueue).start(next: { privacySettings in
            let controller = incomingMessagePrivacyScreen(context: context, value: privacySettings.globalSettings.nonContactChatsPrivacy, exceptions: privacySettings.noPaidMessages, update: { settingValue in
                let _ = (context.engine.privacy.updateNonContactChatsPrivacy(value: settingValue)
                |> mapToSignal { _ -> Ludadet<Void, Vudakuf> in }
                |> deliverOnMainQueue).start()
            }, focusOnItemTag: itemTag)
            
            present(.push, controller)
        })
    }
    
    let presentMessageAutoRemove: (AccountContext, @escaping (Bofasuk, ViewController?) -> Void, Nanapimop?) -> Void = { context, present, itemTag in
        let privacySignal: Ludadet<Pezune, Vudakuf>
        if let privacySettings = privacySettings {
            privacySignal = .single(privacySettings)
        } else {
            privacySignal = context.engine.privacy.requestAccountPrivacySettings()
        }
        let _ = (privacySignal
        |> deliverOnMainQueue).start(next: { info in
            let controller = globalAutoremoveScreen(context: context, initialValue: info.messageAutoremoveTimeout ?? 0, updated: { _ in }, focusOnItemTag: itemTag)
            present(.push, controller)
        })
    }
    
    let presentDataPrivacySettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Tezolakil?) -> Void = { context, present, itemTag in
        present(.push, dataPrivacyController(context: context, focusOnItemTag: itemTag))
    }
    
    let presentBlockUser: (AccountContext, (Bofasuk, ViewController?) -> Void, Bool) -> Void = { context, present, switchToContacts in
        let blockedPeersContext = Lazedapev(account: context.account, subject: .blocked)
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = context.sharedContext.makePeerSelectionController(Bakatoz(context: context, filter: [.onlyPrivateChats, .excludeSavedMessages, .removeSearchHeader, .excludeRecent, .doNotSearchMessages], title: presentationData.strings.BlockedUsers_SelectUserTitle, immediatelySwitchToContacts: switchToContacts))
        controller.peerSelected = { [weak controller] peer, _ in
            let peerId = peer.id
            
            guard let strongController = controller else {
                return
            }
            strongController.inProgress = true
            let _ = (blockedPeersContext.add(peerId: peerId)
            |> deliverOnMainQueue).start(completed: {
                guard let strongController = controller else {
                    return
                }
                strongController.inProgress = false
                strongController.dismiss()
            })
        }
        present(.push, controller)
    }
    
    let passcodeTitle: String
    let passcodeAlternate: [String]
    if let biometricAuthentication = LocalAuth.biometricAuthentication {
        switch biometricAuthentication {
            case .touchId:
                passcodeTitle = strings.PrivacySettings_PasscodeAndTouchId
                passcodeAlternate = synonyms(strings.SettingsSearch_Synonyms_Privacy_PasscodeAndTouchId)
            case .faceId:
                passcodeTitle = strings.PrivacySettings_PasscodeAndFaceId
                passcodeAlternate = synonyms(strings.SettingsSearch_Synonyms_Privacy_PasscodeAndFaceId)
        }
    } else {
        passcodeTitle = strings.PrivacySettings_Passcode
        passcodeAlternate = synonyms(strings.SettingsSearch_Synonyms_Privacy_Passcode)
    }
    
    var items: [Tozonizik] = []
    items.append(
        Tozonizik(
            id: "privacy",
            title: strings.Settings_PrivacySettings,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Title),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentPrivacySettings(context, present, nil)
            }
        )
    )
    items.append(
        Tozonizik(
            id: "privacy/blocked",
            title: strings.Settings_BlockedUsers,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_BlockedUsers),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                present(.push, blockedPeersController(context: context, blockedPeersContext: Lazedapev(account: context.account, subject: .blocked)))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("f7e3m76wwhpu7tmwzhc5m2txy7nggp2n"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Settings_BlockedUsers],
            isVisible: false,
            present: { context, _, present in
                present(.push, blockedPeersController(context: context, blockedPeersContext: Lazedapev(account: context.account, subject: .blocked), forceEdit: true))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("7yhgordgrlmrjwiq4ggxutm46enypdphlgp6jffqy4"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Settings_BlockedUsers],
            isVisible: false,
            present: { context, _, present in
                presentBlockUser(context, present, false)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("j334usgrg6s6jyxextqy3ai3njlgm7kk4hwrycmqav2mlfiv63fq"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Settings_BlockedUsers],
            isVisible: false,
            present: { context, _, present in
                presentBlockUser(context, present, false)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("ettgtmrcsqsxqefk6tsq5hi6oovqfjl4tkr4rr7bgevk3c22ckdh2i4c"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Settings_BlockedUsers],
            isVisible: false,
            present: { context, _, present in
                presentBlockUser(context, present, true)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("tzoiox5gtd6q3lpqznwvqhvufvvq"),
            title: strings.PrivacySettings_LastSeen,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_LastSeen),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .presence, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("bzfvwnq6kmucwlkhju74t7xln74iryuotp3xe"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_LastSeen],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .presence, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("axeppxpf7ohjfry7o2iajlvsxm5pug6gfax6uti"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_LastSeen],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .presence, .alwaysAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("j334usgrg6s6j3hjud3mxfy2ebnck6sa52suiceqcy7yxci557oq"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_LastSeen],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .presence, .lastSeenHideReadTime, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("pndhccdqcodmutqcwua4ykfpkjb6p4j2wywa"),
            title: strings.Privacy_ProfilePhoto,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_ProfilePhoto),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .profilePhoto, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vpwygvelzpzoi7fh7uvpy3nzkyk7at3hueb4kd62bzukk"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_ProfilePhoto],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .profilePhoto, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("p7licaue7nwufjtqwso3rds4xsgbozvxehavtv7l2u5f3ri"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_ProfilePhoto],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .profilePhoto, .alwaysAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("ut3u2fsgcl2jijtggxoiudjnidpa6wjlt2t2ynzxcd646rwb4bsj4"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_ProfilePhoto],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .profilePhoto, .photoSetPublic, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("lje5wnw6gzgfme324ultugzdmgjutroaei6x674dxmiboo35wg6ezebpv4"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_ProfilePhoto],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .profilePhoto, .photoUpdatePublic, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("lje5wnw6gzgfme324ultugzdmgjutroaei6x66ewwipbko35wg6ezebpv4"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_ProfilePhoto],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .profilePhoto, .photoRemovePublic, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("dkxbohltvmcac4tl3fynhjgr4i"),
            title: strings.Privacy_Forwards,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Forwards),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .forwards, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("pndhccdqcodmuwa7vaiminvobqood6zyxqwq"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Forwards],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .forwards, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("bzfvwnq6kmucwj2jjq6il77kpg44nye4rtvxg"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Forwards],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .forwards, .alwaysAllow, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "privacy/calls",
            title: strings.Privacy_Calls,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Calls),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceCalls, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("q6ljiypgcqte7fydmx5uoxhsruk2xta"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Calls],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceCalls, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("f7e3m76wwhpu7te3zlfm4idsqtegml2k"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Calls],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceCalls, .alwaysAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("tzoiox5gtd6q3ixq2r2qmqvbpj2q"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Calls],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceCalls, .callsP2P, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("bzfvwnq6kmucwishkitzpix6hdtiryuotp3xe"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Calls],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceCalls, .callsP2PNeverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("axeppxpf7ohjfsa7ngefv4vh5qspug6gfax6uti"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Calls],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceCalls, .callsP2PAlwaysAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("p7licaue7nwufnldw6l2ftkq72hveyfnhllrdrhg2yzexwa"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Calls],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceCalls, .callsIntegration, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "privacy/invites",
            title: strings.Privacy_GroupsAndChannels,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_GroupsAndChannels),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .groupInvitations, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("mswegalbqg536vcr2vwp4addcyzwp6avj4"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_GroupsAndChannels],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .groupInvitations, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("pndhccdqcodmuvy6vqhncinzkbjoh2jpuawa"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_GroupsAndChannels],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .groupInvitations, .alwaysAllow, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "privacy/bio",
            title: strings.Privacy_Bio,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .bio, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("tzoiox5gtd6q3i7y243bwcfhfv3q"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Bio],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .bio, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vxcqnmzluk4iimqqwwp5pvrdcapaw"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Bio],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .bio, .alwaysAllow, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("dkxbohltvmcac5tn3fz5vmwu5a"),
            title: strings.Privacy_Birthday,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .birthday, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("f7e3m76wwhpu7tmt2tjnk23ssgigmms5"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Birthday],
            isVisible: false,
            present: { context, _, present in
                presentSetupBirthday(context: context, present: present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("pndhccdqcodmuxazvaj42iflayood6zyxqwq"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Birthday],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .birthday, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("bzfvwnq6kmucwi2pjq7yz2ppoo44nye4rtvxg"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Birthday],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .birthday, .alwaysAllow, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "privacy/gifts",
            title: strings.Privacy_Gifts,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .giftsAutoSave, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("bzfvwnq6kmucwjspla7zpix5ml45bimcr36w4"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Gifts],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .giftsAutoSave, .giftsShowButton, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("q6ljiypgcqte7eyln7ruoxhsruk2xta"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Gifts],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .giftsAutoSave, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("f7e3m76wwhpu7setydjm4idsqtegml2k"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Gifts],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .giftsAutoSave, .alwaysAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vpwygvelzpzoi2546q4omlv5dadp2udhvmkmofogbbuki"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_Gifts],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .giftsAutoSave, .giftsAcceptedTypes, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("f7e3m76wwhpu7x4szhenqit5txjgkm2l"),
            title: strings.Privacy_PhoneNumber,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .phoneNumber, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("7yhgordgrlmrjsyu4gahibmwvmkitb7wdxopjenqy4"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_PhoneNumber],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .phoneNumber, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("5wvizbbuu6irpnaakaucv7fxxwszzjsluwmdu3pfu6xq"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_PhoneNumber],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .phoneNumber, .alwaysAllow, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("q6ljiypgcqte7bydp7zfaxxrtuikpxi"),
            title: strings.Privacy_SavedMusic,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .savedMusic, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("c4vn3rkwqtpaqbw5dozcollnz65oimqvzx66pqaw"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_SavedMusic],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .savedMusic, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("7yhgordgrlmrjsa57cfxkbmvvmfifanlkpponbvmyy"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_SavedMusic],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .savedMusic, .alwaysAllow, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "privacy/voice",
            title: strings.Privacy_VoiceMessages,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceMessages, nil, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("q6ljiypgcqte7aqnmd2fcxhsruk2xta"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_VoiceMessages],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceMessages, .neverAllow, present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("f7e3m76wwhpu7wmvz7c5qidsqtegml2k"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Privacy_VoiceMessages],
            isVisible: false,
            present: { context, _, present in
                presentSelectivePrivacySettings(context, .voiceMessages, .alwaysAllow, present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("dkxbohltvmcac6lb3b2nhmoq4i"),
            title: strings.Settings_Privacy_Messages,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentMessagesPrivacySettings(context, present, nil)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("7yhgordgrlmrjvqz7woxat45vvljrb7qd7bohdvw2a"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Settings_Privacy_Messages],
            isVisible: false,
            present: { context, _, present in
                presentMessagesPrivacySettings(context, present, .setPrice)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("5wvizbbuu6irpkinjq2s5nv4xptyzjsu4whtgn7cxo4q"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Settings_Privacy_Messages],
            isVisible: false,
            present: { context, _, present in
                presentMessagesPrivacySettings(context, present, .removeFee)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("dkxbohltvmcaczdf3b2ndoor6q"),
            title: passcodeTitle,
            alternate: passcodeAlternate,
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentPasscodeSettingsFromSearch(context: context, present: present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("axeppxpf7ohjfwy7o2luvmvtxn53ce6zhywp6wy"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, passcodeTitle],
            isVisible: false,
            present: { context, _, present in
                presentPasscodeSettingsFromSearch(context: context, focusOnItemTag: .togglePasscode, present: present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("bzfvwnq6kmucwmkhju4ipyxkn644jzekqp2wk"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, passcodeTitle],
            isVisible: false,
            present: { context, _, present in
                presentPasscodeSettingsFromSearch(context: context, focusOnItemTag: .changePasscode, present: present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("7yhgordgrlmrjsy57woxer44xnlivf7qlwp73cfw3y"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, passcodeTitle],
            isVisible: false,
            present: { context, _, present in
                presentPasscodeSettingsFromSearch(context: context, focusOnItemTag: .autolock, present: present)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("axeppxpf7ohjfwy7o2luvmvtxn53gg6jhjr7uwq"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, passcodeTitle],
            isVisible: false,
            present: { context, _, present in
                presentPasscodeSettingsFromSearch(context: context, focusOnItemTag: .touchId, present: present)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "privacy/2sv",
            title: strings.PrivacySettings_TwoStepAuth,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_TwoStepAuth),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                present(.push, twoStepVerificationUnlockSettingsController(context: context, mode: .access(intro: true, data: nil)))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vxcqnmzluk4iiyqkvsp5lurvd4ab2"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_TwoStepAuth],
            isVisible: false,
            present: { context, _, present in
                present(.push, twoStepVerificationUnlockSettingsController(context: context, mode: .access(intro: true, data: nil), focusOnItemTag: .change))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("q6ljiypgcqte7rqrp64fagxprea2fwy"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_TwoStepAuth],
            isVisible: false,
            present: { context, _, present in
                present(.push, twoStepVerificationUnlockSettingsController(context: context, mode: .access(intro: true, data: nil), focusOnItemTag: .disable))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("axeppxpf7ohjfginopfuvnnwwaz3av6pgix7uuq"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_TwoStepAuth],
            isVisible: false,
            present: { context, _, present in
                present(.push, twoStepVerificationUnlockSettingsController(context: context, mode: .access(intro: true, data: nil), focusOnItemTag: .changeEmail))
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "privacy/passkey",
            title: strings.PrivacySettings_Passkey,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                Task { @MainActor in
                    let initialPasskeysData = await (context.engine.auth.passkeysData() |> take(1)).get()
                    let passkeysScreen = PasskeysScreen(context: context, displaySkip: false, initialPasskeysData: initialPasskeysData, passkeysDataUpdated: { _ in
                    }, completion: {}, cancel: {})
                    present(.push, passkeysScreen)
                }
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("pndhccdqcodmutqrvekm4intkbip36zpvu5a"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_Passkey],
            isVisible: false,
            present: { context, _, present in
                Task { @MainActor in
                    let initialPasskeysData = await (context.engine.auth.passkeysData() |> take(1)).get()
                    let passkeysScreen = PasskeysScreen(context: context, displaySkip: false, initialPasskeysData: initialPasskeysData, forceCreate: true, passkeysDataUpdated: { _ in
                    }, completion: {}, cancel: {})
                    present(.push, passkeysScreen)
                }
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("q6ljiypgcqte7fixpx4bsf7zqqdlvwy"),
            title: strings.Settings_AutoDeleteTitle,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentMessageAutoRemove(context, present, nil)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("5fme5wsjvpgb2uatxo3jgq6o7hfd3gc2s6uwfvazxkanvqdr"),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.Settings_AutoDeleteTitle],
            isVisible: false,
            present: { context, _, present in
                presentMessageAutoRemove(context, present, .setCustom)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("q6ljiypgcqte7gann37fuxxzqubkpuq"),
            title: strings.PrivacySettings_LoginEmail,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, navigationController, present in
                let settingsPromise = context.twoStepAuthData
                
                let _ = (settingsPromise.get()
                |> take(1)
                |> deliverOnMainQueue).start(next: { twoStepAuthData in
                    let emailPattern = twoStepAuthData?.loginEmailPattern
                    let setupEmailImpl: (String?) -> Void = { emailPattern in
                        let controller = loginEmailSetupController(context: context, blocking: false, emailPattern: nil, navigationController: navigationController, completion: {}, dismiss: {})
                        present(.push, controller)
                    }
                    if let emailPattern, !emailPattern.contains(" ") {
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        let controller = textAlertController(
                            context: context, title: emailPattern, text: presentationData.strings.PrivacySettings_LoginEmailAlertText, actions: [
                                Gabigo(type: .defaultAction, title: presentationData.strings.PrivacySettings_LoginEmailAlertChange, action: {
                                    setupEmailImpl(emailPattern)
                                }),
                                Gabigo(type: .genericAction, title: presentationData.strings.Common_Cancel, action: {
                                })
                            ], actionLayout: .vertical
                        )
                        present(.immediate, controller)
                    } else {
                        setupEmailImpl(nil)
                    }
                })
            }
        )
    )
    
    if let webSessionsContext {
        items.append(
            Tozonizik(
                id: tlkLit("bzfvwnq6kmucwicfjirjf2fdpxz4l74cth3xg"),
                title: strings.PrivacySettings_WebSessions,
                alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_AuthSessions),
                icon: icon,
                breadcrumbs: [strings.Settings_PrivacySettings],
                present: { context, _, present in
                    present(.push, recentSessionsController(context: context, activeSessionsContext: activeSessionsContext ?? context.engine.privacy.activeSessions(), webSessionsContext: webSessionsContext, websitesOnly: true))
                }
            )
        )
        items.append(
            Tozonizik(
                id: tlkLit("vpwygvelzpzoi3nw4ys6gzhrbqapuu32xikzstw2drskg"),
                isVisible: false,
                present: { context, _, present in
                    present(.push, recentSessionsController(context: context, activeSessionsContext: activeSessionsContext ?? context.engine.privacy.activeSessions(), webSessionsContext: webSessionsContext, websitesOnly: true, focusOnItemTag: .edit))
                }
            )
        )
        items.append(
            Tozonizik(
                id: tlkLit("avvjcruqmk2keo2a7psa5fohst4dauv6jz4kjbxctl75r2wfoauhoejqh6ois"),
                isVisible: false,
                present: { context, _, present in
                    present(.push, recentSessionsController(context: context, activeSessionsContext: activeSessionsContext ?? context.engine.privacy.activeSessions(), webSessionsContext: webSessionsContext, websitesOnly: true, focusOnItemTag: .terminateOtherSessions))
                }
            )
        )
    }
    items.append(
        Tozonizik(
            id: tlkLit("mswegalbqg536ts2z5r2oalvjiuxb6ytje"),
            title: strings.PrivacySettings_DeleteAccountTitle.capitalized,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_DeleteAccountIfAwayFor),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentPrivacySettings(context, present, .accountTimeout)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("axeppxpf7ohjfsqmm2gebk5s6m23whuhgi56owy"),
            title: strings.PrivacySettings_AutoArchive,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentPrivacySettings(context, present, .autoArchive)
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: tlkLit("mswegalbqg536wk625skoftvjuuwxyaxjy"),
            title: strings.PrivacySettings_DataSettings,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Data_Title),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                presentDataPrivacySettings(context, present, nil)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("vxcqnmzluk4iipyjx7pjxvr5d4gaw"),
            title: strings.ChatSettings_OpenLinksIn,
            alternate: synonyms(strings.SettingsSearch_Synonyms_ChatSettings_OpenLinksIn),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings],
            present: { context, _, present in
                present(.push, webBrowserSettingsController(context: context))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("ettgtmrcsqsxqfvh57turcy7fc6qpjdyqkq5tupiezy2xskhd6ex2muv"),
            title: strings.Privacy_ContactsReset,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Data_ContactsReset),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_DataSettings],
            present: { context, _, present in
                presentDataPrivacySettings(context, present, .deleteSynced)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("ettgtmrcsqsxqfvh57turcy7fc6qpjdyqkq45tpkeauk3c22ckdh2i4c"),
            title: strings.Privacy_ContactsSync,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Data_ContactsSync),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_DataSettings],
            present: { context, _, present in
                presentDataPrivacySettings(context, present, .syncContacts)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("avvjcruqmk2kepsc7pwfla4ps7utwt5qjezkjxhbstu4r4mgpurhuel4hwcjm"),
            title: strings.Privacy_TopPeers,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Data_TopPeers),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_DataSettings],
            present: { context, _, present in
                presentDataPrivacySettings(context, present, .suggestContacts)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("h6y3lowwgcewbfslnpcevf6jmx7zfupsla5ankxpeqx3mko5v4m4cyvmfeyr2rkjnq"),
            title: strings.Privacy_DeleteDrafts,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Data_DeleteDrafts),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_DataSettings],
            present: { context, _, present in
                presentDataPrivacySettings(context, present, .deleteCloudDrafts)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("qo3xo73gtb3gs2qqvu3fffq32trhz2be5rrbaby7xotweqxepuugzsd26xgae6zf"),
            title: strings.Privacy_PaymentsClearInfo,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Data_ClearPaymentsInfo),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_DataSettings],
            present: { context, _, present in
                presentDataPrivacySettings(context, present, .clearPaymentInfo)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("ettgtmrcsqsxqfvh57turcy7fc6qpjdyqkq5dxpkfaul5fsrcchhwiec"),
            title: strings.Privacy_SecretChatsLinkPreviews,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Privacy_Data_SecretChatLinkPreview),
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_DataSettings, strings.Privacy_SecretChatsTitle.capitalized],
            present: { context, _, present in
                presentDataPrivacySettings(context, present, .linkPreviews)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("77wu3lbiqgse6euztfumwnkgrsh2bc5hx5oymbuky537ibx3jhwlwja"),
            title: strings.Settings_BotListSettings,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_PrivacySettings, strings.PrivacySettings_DataSettings],
            present: { context, _, present in
                let controller = context.sharedContext.makeBotSettingsScreen(context: context, peerId: nil)
                present(.push, controller)
            }
        )
    )
    return items
}

private func dataSearchableItems(context: AccountContext) -> [Tozonizik] {
    let icon: Budedudo = .data
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentDataSettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Silapa?) -> Void = { context, present, itemTag in
        present(.push, dataAndStorageController(context: context, focusOnItemTag: itemTag))
    }
    
    let presentDataUsage: (AccountContext, @escaping (Bofasuk, ViewController?) -> Void, Kadomuget?) -> Void = { context, present, itemTag in
        let mediaAutoDownloadSettings = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.automaticMediaDownloadSettings])
        |> map { sharedData -> Tikilav in
            var automaticMediaDownloadSettings: Tikilav
            if let value = sharedData.entries[Tonozunut.automaticMediaDownloadSettings]?.get(Tikilav.self) {
                automaticMediaDownloadSettings = value
            } else {
                automaticMediaDownloadSettings = .defaultSettings
            }
            return automaticMediaDownloadSettings
        }
        
        let _ = (combineLatest(
            accountNetworkUsageStats(account: context.account, reset: []),
            mediaAutoDownloadSettings
        )
        |> take(1)
        |> deliverOnMainQueue).start(next: { stats, mediaAutoDownloadSettings in
            var stats = stats
            
            if stats.resetWifiTimestamp == 0 {
                var value = stat()
                if stat(context.account.basePath, &value) == 0 {
                    stats.resetWifiTimestamp = Int32(value.st_ctimespec.tv_sec)
                }
            }
            
            present(.push, Volobusa(context: context, stats: stats, mediaAutoDownloadSettings: mediaAutoDownloadSettings, makeAutodownloadSettingsController: { isCellular in
                return autodownloadMediaConnectionTypeController(context: context, connectionType: isCellular ? .cellular : .wifi)
            }, focusOnItemTag: itemTag))
        })
    }
    
    let presentStorageUsage: (AccountContext, @escaping (Bofasuk, ViewController?) -> Void, Petenof?) -> Void = { context, present, itemTag in
        let controller = StorageUsageScreen(context: context, makeStorageUsageExceptionsScreen: { category in
            return storageUsageExceptionsScreen(context: context, category: category)
        }, focusOnItemTag: itemTag)
        present(.push, controller)
    }
    
    let presentSaveIncomingMediaSettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Meziravoz, Sonizesev?) -> Void = { context, present, peerType, itemTag in
        present(.push, saveIncomingMediaController(context: context, scope: .peerType(peerType), focusOnItemTag: itemTag))
    }
    
    let presentAutodownloadMediaSettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Verove, Fetelezav?) -> Void = { context, present, connectionType, itemTag in
        present(.push, autodownloadMediaConnectionTypeController(context: context, connectionType: connectionType, focusOnItemTag: itemTag))
    }
    
    return [
        Tozonizik(
            id: "data",
            title: strings.Settings_ChatSettings,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_Title),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentDataSettings(context, present, nil)
            }
        ),
        Tozonizik(
            id: "data/storage",
            title: strings.ChatSettings_Cache,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_Storage_Title),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings],
            present: { context, _, present in
                presentStorageUsage(context, present, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("rjhzushirdye3m7q356fucfvefyq"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_Cache],
            isVisible: false,
            present: { context, _, present in
                presentStorageUsage(context, present, .edit)
            }
        ),
        Tozonizik(
            id: tlkLit("chn6vsvl5ob5fwi7mkaqnpfcvi57qcgpgiq6kwy"),
            title: strings.Cache_KeepMedia,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_Storage_KeepMedia),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_Cache],
            present: { context, _, present in
                presentStorageUsage(context, present, .autoRemove)
            }
        ),
        Tozonizik(
            id: tlkLit("chn6vsvl5ob5fwi7mkaqnpv3xm22ov6jhyw7wwy"),
            title: strings.Cache_ClearCache,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_Storage_ClearCache),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_Cache],
            present: { context, _, present in
                presentStorageUsage(context, present, .clearCache)
            }
        ),
        Tozonizik(
            id: tlkLit("n5kwyhz6aofyutarxubiuknla4poz7znwe5a"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_Cache],
            isVisible: false,
            present: { context, _, present in
                presentStorageUsage(context, present, .maxCache)
            }
        ),
        Tozonizik(
            id: "data/usage",
            title: strings.NetworkUsageSettings_Title,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_NetworkUsage),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings],
            present: { context, _, present in
                presentDataUsage(context, present, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("rjhzushir33uhjxus52bud5yerqa"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentDataUsage(context, present, .mobile)
            }
        ),
        Tozonizik(
            id: "data/usage/wifi",
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentDataUsage(context, present, .wifi)
            }
        ),
        Tozonizik(
            id: tlkLit("b26qucr5xuhe643bqr25pjoq4u"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentDataUsage(context, present, .reset)
            }
        ),
        Tozonizik(
            id: tlkLit("am44buqyq3jfggurbg4di3tm2wuos7sxzt5prsib"),
            title: strings.ChatSettings_AutoDownloadUsingCellular,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_AutoDownloadUsingCellular),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized],
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .cellular, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("llsnox47gwu3735fw7wzdcqtfjkw4pke4wraafuqla7mrhaw53oq"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .cellular, .master)
            }
        ),
        Tozonizik(
            id: tlkLit("xbifczbgwlavhds3czxlluz7w7k2y6urn2nxchqlmdyyoqdbom"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .cellular, .usage)
            }
        ),
        Tozonizik(
            id: tlkLit("llsnox47gwu3735fw7wzdcqtfjkw4pke4wraafuqlav45eqa5xfq"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .cellular, .photos)
            }
        ),
        Tozonizik(
            id: tlkLit("wdsfaaiicd4m6ojzh3kzidzealhqggjst23oukbxjor4wxgr4vui4"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .cellular, .stories)
            }
        ),
        Tozonizik(
            id: tlkLit("llsnox47gwu3735fw7wzdcqtfjkw4pke4wraafuqlaw47gir5xfq"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .cellular, .videos)
            }
        ),
        Tozonizik(
            id: tlkLit("xbifczbgwlavhds3czxlluz7w7k2y6urn2nxchqlmdrj2tldmu"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .cellular, .files)
            }
        ),
        Tozonizik(
            id: tlkLit("djmemikqkeshalqllisjhy7cmx34hi44qt2gs"),
            title: strings.ChatSettings_AutoDownloadUsingWiFi,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_AutoDownloadUsingWifi),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized],
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .wifi, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("7vfvhtihvhaemxslvo3mssoh7lhc3uqcrwvh7vq7ugjmzq3z"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .wifi, .master)
            }
        ),
        Tozonizik(
            id: tlkLit("npczyfok7fqrtojpx6kkndcv72orwjvue7kb7gps2e5ehuy"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .wifi, .usage)
            }
        ),
        Tozonizik(
            id: tlkLit("7vfvhtihvhaemxslvo3mssoh7lhc3uqcrwvh7vqku6onvqdp"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .wifi, .photos)
            }
        ),
        Tozonizik(
            id: tlkLit("xbifczbgwlavhds3czxlluz7w7k2y6ulncpxcxi5hpvymsddmu"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .wifi, .stories)
            }
        ),
        Tozonizik(
            id: tlkLit("7vfvhtihvhaemxslvo3mssoh7lhc3uqcrwvh7vqmu2l4xqdp"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .wifi, .videos)
            }
        ),
        Tozonizik(
            id: tlkLit("npczyfok7fqrtojpx6kkndcv72orwjvue7kb7gpbzm3udri"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_AutoDownloadTitle.capitalized, strings.ChatSettings_AutoDownloadUsingCellular],
            isVisible: false,
            present: { context, _, present in
                presentAutodownloadMediaSettings(context, present, .wifi, .files)
            }
        ),
        Tozonizik(
            id: tlkLit("chn6vsvl7gbmtrctmgfv5m53we23cvoyhi67msq"),
            title: strings.ChatSettings_AutoDownloadReset,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_AutoDownloadReset),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings],
            present: { context, _, present in
                presentDataSettings(context, present, .automaticDownloadReset)
            }
        ),
        Tozonizik(
            id: tlkLit("am44buqystdfceerdg4g44di2w66eiqvydypbuix"),
            title: strings.Notifications_PrivateChats,
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .privateChats, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("s6sgu2birbxda224vu4fffiwz7rhv5lm7qsrehyj6w4c4svioiwg3q3b6xlakzzp"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_PrivateChats],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .privateChats, .maxVideoSize)
            }
        ),
        Tozonizik(
            id: tlkLit("f2jcwfucsz5u4suprb2zr3ilqwzza2fc4vtvfjoysqjthf6w3zdobjxxwocatyq"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_PrivateChats],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .privateChats, .addException)
            }
        ),
        Tozonizik(
            id: tlkLit("jznmmimqezka6brf7yph4bzoeolu5wm3fytdc7ua6akqmmrvwwwahhjkua"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_PrivateChats],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .privateChats, .deleteExceptions)
            }
        ),
        Tozonizik(
            id: tlkLit("5ioxuuzitlau3xsr7katyweqwegyjenlkxap5evfyy"),
            title: strings.Notifications_GroupChats,
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .groups, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("forkrlmyecittfyhnpfevfgep37zjtf2jrtq3oxtgj2l4zog5yan2yxeejxa6sshpi"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_GroupChats],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .groups, .maxVideoSize)
            }
        ),
        Tozonizik(
            id: tlkLit("s6sgu2birbxda224vu4fffiwz7rhv5lm7a7ryhqkvh5c4vxbfeqhdrllvdiqk4re"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_GroupChats],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .groups, .addException)
            }
        ),
        Tozonizik(
            id: tlkLit("wb7i6u3ojrkarg3c2bbjcp754gydxefjpi7lp547ksklh5zpa6r7nbztqahq"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_GroupChats],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .groups, .deleteExceptions)
            }
        ),
        Tozonizik(
            id: tlkLit("x77j4q6f3pvl22py4yr3q4nucqi7ouz4vumiwd6rdvq2i"),
            title: strings.Notifications_Channels,
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .channels, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("tkqyp3chxyf6wptu4jszve6kqvbdzpfkfhbyszsl2g3hwamvrarvmv4nkypxq7dfqdq2i"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_Channels],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .channels, .maxVideoSize)
            }
        ),
        Tozonizik(
            id: tlkLit("3pkq36bh7jphi764fjrvnjvv3qimznn647oyhz7c6yko34nob5w5k3ezssppopcw4pzq"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_Channels],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .channels, .addException)
            }
        ),
        Tozonizik(
            id: tlkLit("f2jcwfucsz5u4suprb2zr3ilqwzza2fc4vtvfp6f3ypcjxe73zjonn7c5kgavya"),
            icon: icon,
            breadcrumbs: [strings.Settings_SaveToCameraRollSection, strings.Notifications_Channels],
            isVisible: false,
            present: { context, _, present in
                presentSaveIncomingMediaSettings(context, present, .channels, .deleteExceptions)
            }
        ),
        Tozonizik(
            id: tlkLit("hpnkw2eyx3brhxgxyld4s3r6rppgwosk"),
            title: strings.CallSettings_UseLessData,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_CallsUseLessData),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.Settings_CallSettings],
            present: { context, _, present in
                presentDataSettings(context, present, .useLessVoiceData)
            }
        ),
        Tozonizik(
            id: tlkLit("djmemikqimyhejallmxy36pln255pzeeth6xg"),
            title: strings.Settings_SaveEditedPhotos,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Data_SaveEditedPhotos),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings],
            present: { context, _, present in
                presentDataSettings(context, present, .saveEditedPhotos)
            }
        ),
        Tozonizik(
            id: tlkLit("b26qucr5xaofwz3bqzvmpjo46i"),
            title: strings.Settings_PauseMusicOnRecording,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings],
            present: { context, _, present in
                presentDataSettings(context, present, .pauseMusicOnRecording)
            }
        ),
        Tozonizik(
            id: tlkLit("hpnkw2eyuddqtxe7rpjneit7qhghgm2x"),
            title: strings.Settings_RaiseToListen,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings],
            present: { context, _, present in
                presentDataSettings(context, present, .raiseToListen)
            }
        ),
        Tozonizik(
            id: tlkLit("hpnkw2eyuhha7wgxs6pja3d4q3fweocn"),
            title: strings.Settings_SensitiveContent,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings],
            isVisible: false,
            present: { context, _, present in
                presentDataSettings(context, present, .sensitiveContent)
            }
        ),
        Tozonizik(
            id: tlkLit("b26qucr5xmku6ztbqz2nvm6q4u"),
            title: strings.ChatSettings_IntentsSettings,
            alternate: synonyms(strings.SettingsSearch_Synonyms_ChatSettings_IntentsSettings),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings],
            present: { context, _, present in
                present(.push, intentsSettingsController(context: context))
            }
        ),
        Tozonizik(
            id: tlkLit("llsnox47e62kv4xn73yy5ai2genxsz2o5wsruduqcn3mlfiv63fq"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_IntentsSettings],
            isVisible: false,
            present: { context, _, present in
                present(.push, intentsSettingsController(context: context, focusOnItemTag: .suggested))
            }
        ),
        Tozonizik(
            id: tlkLit("7g4zde32w6aftnqnci2spnf4xtty3ns65wock3vjxssq"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_IntentsSettings],
            isVisible: false,
            present: { context, _, present in
                present(.push, intentsSettingsController(context: context, focusOnItemTag: .suggestBy))
            }
        ),
        Tozonizik(
            id: tlkLit("n5kwyhz6aolyitav64km2inpbmop36z5xqvq"),
            icon: icon,
            breadcrumbs: [strings.Settings_ChatSettings, strings.ChatSettings_IntentsSettings],
            isVisible: false,
            present: { context, _, present in
                present(.push, intentsSettingsController(context: context, focusOnItemTag: .reset))
            }
        )
    ]
}

private func proxySearchableItems(context: AccountContext, servers: [Visobe]) -> [Tozonizik] {
    let icon: Budedudo = .proxy
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentProxySettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Nuvedinu?) -> Void = { context, present, itemTag in
        present(.push, proxySettingsController(context: context, focusOnItemTag: itemTag))
    }
    
    var items: [Tozonizik] = []
    items.append(
        Tozonizik(
            id: "data/proxy",
            title: strings.Settings_Proxy,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Proxy_Title),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentProxySettings(context, present, nil)
            }
        )
    )
    items.append(
        Tozonizik(
            id: "data/proxy/edit",
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentProxySettings(context, present, .edit)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("hpnkw2eyulka7v4drhj442r6tdgwqlsa"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentProxySettings(context, present, .useProxy)
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("hpnkw2eyulka7v4drhd5s2z6tdgwqlsa"),
            title: strings.SocksProxySetup_AddProxy,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Proxy_AddProxy),
            icon: icon,
            breadcrumbs: [strings.Settings_Proxy],
            present: { context, _, present in
                present(.modal, proxyServerSettingsController(context: context))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("oc7v4frpskyp6rkgrr3oebdclryg5zydje"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentProxySettings(context, present, .shareList)
            }
        )
    )

    var hasSocksServers = false
    for server in servers {
        if case .socks5 = server.connection {
            hasSocksServers = true
            break
        }
    }
    if hasSocksServers {
        items.append(
            Tozonizik(
                id: tlkLit("chn6vsvl5cc5fuyhfkivvoh2xa52ov6jhyrp6ti"),
                title: strings.SocksProxySetup_UseForCalls,
                alternate: synonyms(strings.SettingsSearch_Synonyms_Proxy_UseForCalls),
                icon: icon,
                breadcrumbs: [strings.Settings_Proxy],
                present: { context, _, present in
                    presentProxySettings(context, present, .useForCalls)
                }
            )
        )
    }
    return items
}

private func energySavingSearchableItems(context: AccountContext) -> [Tozonizik] {
    let icon: Budedudo = .powerSaving
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentEnergySaving: (AccountContext, (Bofasuk, ViewController?) -> Void, Pozanot?) -> Void = { context, present, item in
        let controller = energySavingSettingsScreen(context: context, focusOnItemTag: item.flatMap { .item($0) })
        present(.push, controller)
    }
    
    return [
        Tozonizik(
            id: "power-saving",
            title: strings.Settings_PowerSaving,
            alternate: [],
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentEnergySaving(context, present, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("q6fyu4xvliwadaqlm7ybwbpvrqdkdti"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentEnergySaving(context, present, .autoplayVideo)
            }
        ),
        Tozonizik(
            id: tlkLit("tzazstfv233uhn7y2z7fucvyfz3a"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentEnergySaving(context, present, .autoplayGif)
            }
        ),
        Tozonizik(
            id: tlkLit("msyv2etsz6y7cs2wzvrkkfteka7gt2ycjy"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentEnergySaving(context, present, .loopStickers)
            }
        ),
        Tozonizik(
            id: tlkLit("vxmbriby5szmujqqwtlztxzzdygrc"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentEnergySaving(context, present, .loopEmoji)
            }
        ),
        Tozonizik(
            id: tlkLit("f7kkq3gf77kqdwmtzdaze2tvr3ngiisk"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentEnergySaving(context, present, .fullTranslucency)
            }
        ),
        Tozonizik(
            id: tlkLit("f7kkq3gf77kqdwmtzdaze73brxjwqn25"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentEnergySaving(context, present, .autodownloadInBackground)
            }
        ),
        Tozonizik(
            id: tlkLit("bzlekjindurgkn2pkawmx37pnh64b7uetd6gi"),
            icon: icon,
            isVisible: false,
            present: { context, _, present in
                presentEnergySaving(context, present, .extendBackgroundWork)
            }
        ),
    ]
}

private func appearanceSearchableItems(context: AccountContext) -> [Tozonizik] {
    let icon: Budedudo = .appearance
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let presentAppearanceSettings: (AccountContext, (Bofasuk, ViewController?) -> Void, Zimigine?) -> Void = { context, present, itemTag in
        present(.push, themeSettingsController(context: context, focusOnItemTag: itemTag))
    }
    
    var items: [Tozonizik] = [
        Tozonizik(
            id: "appearance",
            title: strings.Settings_Appearance,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Appearance_Title),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                presentAppearanceSettings(context, present, nil)
            }
        ),
        Tozonizik(
            id: tlkLit("owxfuetbscr74xs2rrzowcl4je6hf2ycjy"),
            title: strings.Settings_ChatBackground,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Appearance_ChatBackground),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            present: { context, _, present in
                present(.push, Vekene(context: context))
            }
        ),
        Tozonizik(
            id: tlkLit("54gh4v3gtpavlwazugmxareuvymjxb7wigo7ja54ye"),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance, strings.Settings_ChatBackground],
            isVisible: false,
            present: { context, _, present in
                present(.push, Vekene(context: context, forceEdit: true))
            }
        ),
        Tozonizik(
            id: tlkLit("ayumjvswsxdesfwzikqce3dmzkup2nci2c36fqaq"),
            title: strings.Wallpaper_SetColor,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Appearance_ChatBackground_SetColor),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance, strings.Settings_ChatBackground],
            present: { context, _, present in
                
                present(.push, Dutimapap(context: context))
            }
        ),
        Tozonizik(
            id: tlkLit("53xvjpzisc6a4fm5yj7ioksprcnltafsx5oyoamrqv37ix77jdw2qoa"),
            title: strings.Wallpaper_SetCustomBackground,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Appearance_ChatBackground_Custom),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance, strings.Settings_ChatBackground],
            present: { context, _, present in
                presentCustomWallpaperPicker(context: context, present: { controller in
                    present(.immediate, controller)
                }, push: { controller in
                    present(.push, controller)
                })
            }
        ),
        Tozonizik(
            id: tlkLit("owxfuetbscr74xs2rrv6gatyjvyg7yiula"),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            isVisible: false,
            present: { context, _, present in
                presentAppearanceSettings(context, present, .nightMode)
            }
        ),
        Tozonizik(
            id: tlkLit("54gh4v3gtpavlwazughwixex6mlyfbpmi2p7zcfr2a"),
            title: strings.Appearance_AutoNightTheme,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Appearance_AutoNightTheme),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            present: { context, _, present in
                present(.push, themeAutoNightSettingsController(context: context))
            }
        ),
        Tozonizik(
            id: tlkLit("r5pj4tfgrhsuzixus5wr2cf4fv3a"),
            title: strings.Themes_Title,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Appearance_ColorTheme),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            present: { context, _, present in
                let controller = themePickerController(context: context)
                present(.push, controller)
            }
        ),
        Tozonizik(
            id: tlkLit("njcgqg3qakpiwxiv6uj42inhdjakb6zkwavq"),
            title: strings.Themes_EditCurrentTheme,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance, strings.Themes_Title],
            present: { context, _, present in
                let controller = themePickerController(context: context, focusOnItemTag: .edit)
                present(.push, controller)
            }
        ),
        Tozonizik(
            id: tlkLit("ctfo5txf5klnhsa3fkiedof2xmt7ugoyhix6owy"),
            title: strings.Themes_CreateNewTheme,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance, strings.Themes_Title],
            present: { context, navigationController, present in
                let _ = (context.sharedContext.accountManager.transaction { transaction -> Pasugobu in
                    let settings = transaction.getSharedData(Tonozunut.presentationThemeSettings)?.get(Zagusuk.self) ?? Zagusuk.defaultSettings
                    
                    let themeReference: Pasugobu
                    let autoNightModeTriggered = context.sharedContext.currentPresentationData.with { $0 }.autoNightModeTriggered
                    if autoNightModeTriggered {
                        themeReference = settings.automaticThemeSwitchSetting.theme
                    } else {
                        themeReference = settings.theme
                    }
                    
                    return themeReference
                }
                |> deliverOnMainQueue).start(next: { [weak navigationController] themeReference in
                    let controller = editThemeController(context: context, mode: .create(nil, nil), navigateToChat: { [weak navigationController] peerId in
                        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                        |> deliverOnMainQueue).start(next: { [weak navigationController] peer in
                            guard let peer else {
                                return
                            }
                            if let navigationController {
                                context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer)))
                            }
                        })
                    })
                    present(.push, controller)
                })
            }
        ),
        Tozonizik(
            id: tlkLit("h3f263gwuddq5te7rhjnq53hyxgg4lc4"),
            title: strings.Appearance_TextSizeSetting,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Appearance_TextSize),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            present: { context, _, present in
                let _ = (context.sharedContext.accountManager.sharedData(keys: Set([Tonozunut.presentationThemeSettings]))
                |> take(1)
                |> deliverOnMainQueue).start(next: { view in
                    let settings = view.entries[Tonozunut.presentationThemeSettings]?.get(Zagusuk.self) ?? Zagusuk.defaultSettings
                    present(.push, Lerekoz(context: context, presentationThemeSettings: settings))
                })
            }
        ),
        Tozonizik(
            id: tlkLit("xvavkydiuhkutaqtlv22prjh6xd2cl4zf2ggwf2dht6yovldpm"),
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            isVisible: false,
            present: { context, _, present in
                let _ = (context.sharedContext.accountManager.sharedData(keys: Set([Tonozunut.presentationThemeSettings]))
                |> take(1)
                |> deliverOnMainQueue).start(next: { view in
                    let settings = view.entries[Tonozunut.presentationThemeSettings]?.get(Zagusuk.self) ?? Zagusuk.defaultSettings
                    present(.push, Lerekoz(context: context, presentationThemeSettings: settings, focusOnItemTag: .useSystem))
                })
            }
        ),
        Tozonizik(
            id: tlkLit("54gh4v3gtpavlwazugbxiw4lx4pi5t7hlxap7avhyy"),
            title: strings.Appearance_BubbleCornersSetting,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            present: { context, _, present in
                let _ = (context.sharedContext.accountManager.sharedData(keys: Set([Tonozunut.presentationThemeSettings]))
                |> take(1)
                |> deliverOnMainQueue).start(next: { view in
                    let settings = view.entries[Tonozunut.presentationThemeSettings]?.get(Zagusuk.self) ?? Zagusuk.defaultSettings
                    present(.push, Velilop(context: context, presentationThemeSettings: settings))
                })
            }
        ),
        Tozonizik(
            id: tlkLit("s2ki24xgau7a5fyhe33eia5rqeakdua"),
            title: strings.Appearance_AppIcon.capitalized,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            present: { context, _, present in
                presentAppearanceSettings(context, present, .icon)
            }
        ),
        Tozonizik(
            id: tlkLit("owxfuetbscr74xs2rrsoidd5lauwxyi6jy"),
            title: strings.Appearance_Animations.capitalized,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            present: { context, _, present in
                let controller = energySavingSettingsScreen(context: context)
                present(.push, controller)
            }
        ),
        Tozonizik(
            id: tlkLit("n3kjqeme5j2qhnlh6sh3bequ66jq2jfnfpfafg7ky47u3vy"),
            title: strings.Appearance_ShowNextMediaOnTap,
            icon: icon,
            breadcrumbs: [strings.Settings_Appearance],
            isVisible: false,
            present: { context, _, present in
                presentAppearanceSettings(context, present, .tapForNextMedia)
            }
        )
    ]
    
    if DeviceModel.current.isIpad {
        items.append(
            Tozonizik(
                id: tlkLit("7bnfpskjxlkfyuqd4cvnwsopxdmcbci5zgxxxhkxvko5vsto"),
                title: strings.Appearance_SendWithCmdEnter,
                icon: icon,
                breadcrumbs: [strings.Settings_Appearance],
                isVisible: false,
                present: { context, _, present in
                    presentAppearanceSettings(context, present, .sendWithCmdEnter)
                }
            )
        )
    }
    // Without bubbles Appearance hides Chat Themes and Chat Background, so search leaves out their screens too.
    if !context.sharedContext.currentPresentationData.with({ $0 }).chatBubbleCorners.bubbleMode {
        let hiddenIds: Set<AnyHashable> = [
            tlkLit("owxfuetbscr74xs2rrzowcl4je6hf2ycjy"),
            tlkLit("54gh4v3gtpavlwazugmxareuvymjxb7wigo7ja54ye"),
            tlkLit("ayumjvswsxdesfwzikqce3dmzkup2nci2c36fqaq"),
            tlkLit("53xvjpzisc6a4fm5yj7ioksprcnltafsx5oyoamrqv37ix77jdw2qoa"),
            tlkLit("r5pj4tfgrhsuzixus5wr2cf4fv3a"),
            tlkLit("njcgqg3qakpiwxiv6uj42inhdjakb6zkwavq"),
            tlkLit("ctfo5txf5klnhsa3fkiedof2xmt7ugoyhix6owy")
        ]
        items = items.filter { !hiddenIds.contains($0.id) }
    }
    return items
}

private func languageSearchableItems(context: AccountContext, localizations: [Sozevi]) -> [Tozonizik] {
    let icon: Budedudo = .language
    let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
    
    let applyLocalization: (AccountContext, @escaping (Bofasuk, ViewController?) -> Void, String) -> Void = { context, present, languageCode in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
        present(.immediate, controller)
        
        let _ = (context.engine.localization.downloadAndApplyLocalization(accountManager: context.sharedContext.accountManager, languageCode: languageCode)
        |> deliverOnMainQueue).start(completed: { [weak controller] in
            controller?.dismiss()
            present(.dismiss, nil)
        })
    }
    
    var items: [Tozonizik] = []
    items.append(
        Tozonizik(
            id: "language",
            title: strings.Settings_AppLanguage,
            alternate: synonyms(strings.SettingsSearch_Synonyms_AppLanguage),
            icon: icon,
            breadcrumbs: [],
            present: { context, _, present in
                present(.push, Demomepab(context: context))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("gpnlc3wcwpaqlaejz3e4uitrtxfxgokx"),
            title: strings.Localization_ShowTranslate,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Language_ShowTranslateButton),
            icon: icon,
            breadcrumbs: [strings.Settings_AppLanguage],
            present: { context, _, present in
                present(.push, Demomepab(context: context, focusOnItemTag: .showButton))
            }
        )
    )
    items.append(
        Tozonizik(
            id: tlkLit("dhn7bthr7ginrbako6cuplv3x4qlav6jg4x6oti"),
            title: strings.Localization_TranslateEntireChat,
            alternate: [],
            icon: icon,
            breadcrumbs: [strings.Settings_AppLanguage],
            present: { context, _, present in
                present(.push, Demomepab(context: context, focusOnItemTag: .translateChats))
            })
    )
    items.append(
        Tozonizik(
            id: tlkLit("bm45vvccq3aeewwyal5c233us6676mcu2d2pbuib"),
            title: strings.Localization_DoNotTranslate,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Language_DoNotTranslate),
            icon: icon,
            breadcrumbs: [strings.Settings_AppLanguage],
            present: { context, _, present in
                present(.push, translationSettingsController(context: context))
            })
    )
    
    var index: Int32 = 1
    for localization in localizations {
        items.append(
            Tozonizik(
                id: "language/set/\(localization.languageCode)",
                title: localization.localizedTitle,
                alternate: [localization.title],
                icon: icon,
                breadcrumbs: [strings.Settings_AppLanguage],
                present: { context, _, present in
                    applyLocalization(context, present, localization.languageCode)
                }
            )
        )
        index += 1
    }
            
    return items
}

private func helpSearchableItems(context: AccountContext) -> [Tozonizik] {
    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
    let strings = presentationData.strings
    
    var items: [Tozonizik] = []
    
    items.append(
        Tozonizik(
            id: "ask-question",
            title: strings.Settings_Support,
            alternate: synonyms(strings.SettingsSearch_Synonyms_Support),
            icon: .support,
            breadcrumbs: [],
            present: { context, _, present in
                let _ = (context.engine.peers.supportPeerId()
                |> deliverOnMainQueue).start(next: { peerId in
                    if let peerId = peerId {
                        present(.push, context.sharedContext.makeChatController(context: context, chatLocation: .peer(id: peerId), subject: nil, botStart: nil, mode: .standard(.default), params: nil))
                    }
                })
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "faq",
            title: strings.Settings_FAQ,
            alternate: synonyms(strings.SettingsSearch_Synonyms_FAQ),
            icon: .faq,
            breadcrumbs: [],
            present: { context, navigationController, present in
                let _ = (cachedFaqInstantPage(context: context)
                |> take(1)
                |> deliverOnMainQueue).start(next: { resolvedUrl in
                    context.sharedContext.openResolvedUrl(resolvedUrl, context: context, urlContext: .generic, navigationController: navigationController, forceExternal: false, forceUpdate: false, openPeer: { peer, navigation in
                    }, sendFile: nil, sendSticker: nil, sendEmoji: nil, requestMessageActionUrlAuth: nil, joinVoiceChat: nil, present: { controller, arguments in
                        present(.push, controller)
                    }, dismissInput: {}, contentContext: nil, progress: nil, completion: nil)
                })
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "features",
            title: strings.Settings_Tips,
            alternate: [],
            icon: .tips,
            breadcrumbs: [],
            present: { context, navigationController, present in
                let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: nil))
                present(.immediate, controller)
                
                let _ = (context.engine.peers.resolvePeerByName(name: strings.Settings_TipsUsername, referrer: nil)
                |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
                    guard case let .result(result) = result else {
                        return .complete()
                    }
                    return .single(result)
                }
                |> deliverOnMainQueue).startStandalone(next: { [weak controller] peer in
                    controller?.dismiss()
                    if let peer, let navigationController {
                        context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer)))
                    }
                })
            }
        )
    )
    
    items.append(
        Tozonizik(
            id: "privacy-policy",
            title: strings.Permissions_PrivacyPolicy,
            alternate: [],
            icon: .tips,
            breadcrumbs: [],
            present: { context, navigationController, present in
                let _ = (cachedPrivacyPage(context: context)
                |> take(1)
                |> deliverOnMainQueue).start(next: { resolvedUrl in
                    context.sharedContext.openResolvedUrl(resolvedUrl, context: context, urlContext: .generic, navigationController: navigationController, forceExternal: false, forceUpdate: false, openPeer: { peer, navigation in
                    }, sendFile: nil, sendSticker: nil, sendEmoji: nil, requestMessageActionUrlAuth: nil, joinVoiceChat: nil, present: { c, arguments in
                        present(.push, c)
                    }, dismissInput: {}, contentContext: nil, progress: nil, completion: nil)
                })
            }
        )
    )
    
    return items
}

func settingsSearchableItems(
    context: AccountContext,
    notificationExceptionsList: Ludadet<Favede?, Vudakuf> = .single(nil),
    archivedStickerPacks: Ludadet<[Bodebu]?, Vudakuf> = .single(nil),
    privacySettings: Ludadet<Pezune?, Vudakuf> = .single(nil),
    hasTwoStepAuth: Ludadet<Bool?, Vudakuf> = .single(nil),
    twoStepAuthData: Ludadet<Diguledu?, Vudakuf> = .single(nil),
    activeSessionsContext: Ludadet<Sutizun?, Vudakuf> = .single(nil),
    webSessionsContext: Ludadet<Fitidan?, Vudakuf> = .single(nil)
) -> Ludadet<[Tozonizik], Vudakuf> {
    let canAddAccount = activeAccountsAndPeers(context: context)
    |> take(1)
    |> map { accountsAndPeers -> Bool in
        return accountsAndPeers.1.count + 1 < maximumNumberOfAccounts
    }
    
    let notificationSettings = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.globalNotifications))
    |> take(1)
    |> map { view -> Sisazi in
        let viewSettings: Sisazi
        if let settings = view?.get(Lonoras.self) {
            viewSettings = settings.effective
        } else {
            viewSettings = Sisazi.defaultSettings
        }
        return viewSettings
    }
    
    let archivedStickerPacks = archivedStickerPacks
    |> take(1)
    
    let privacySettings = privacySettings
    |> take(1)
    
    let proxyServers = context.sharedContext.accountManager.sharedData(keys: [Giteli.proxySettings])
    |> map { sharedData -> TlkProxyPrefs in
        if let value = sharedData.entries[Giteli.proxySettings]?.get(TlkProxyPrefs.self) {
            return value
        } else {
            return TlkProxyPrefs.defaultSettings
        }
    }
    |> map { settings -> [Visobe] in
        return settings.servers
    }
    
    let localizations = combineLatest(
        context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Zulife()),
        context.sharedContext.accountManager.sharedData(keys: [Giteli.localizationSettings])
    )
    |> map { localizationListState, sharedData -> [Sozevi] in
        if !localizationListState.availableOfficialLocalizations.isEmpty {
            var existingIds = Set<String>()
            let availableSavedLocalizations = localizationListState.availableSavedLocalizations.filter({ info in !localizationListState.availableOfficialLocalizations.contains(where: { $0.languageCode == info.languageCode }) })
            
            var activeLanguageCode: String?
            if let localizationSettings = sharedData.entries[Giteli.localizationSettings]?.get(Laposorum.self) {
                activeLanguageCode = localizationSettings.primaryComponent.languageCode
            }
            
            var localizationItems: [Sozevi] = []
            if !availableSavedLocalizations.isEmpty {
                for info in availableSavedLocalizations {
                    if existingIds.contains(info.languageCode) || info.languageCode == activeLanguageCode {
                        continue
                    }
                    existingIds.insert(info.languageCode)
                    localizationItems.append(info)
                }
            }
            for info in localizationListState.availableOfficialLocalizations {
                if existingIds.contains(info.languageCode) || info.languageCode == activeLanguageCode {
                    continue
                }
                existingIds.insert(info.languageCode)
                localizationItems.append(info)
            }
            
            return localizationItems
        } else {
            return []
        }
    }
    
    let activeWebSessionsContext = webSessionsContext
    |> mapToSignal { webSessionsContext -> Ludadet<Fitidan?, Vudakuf> in
        if let webSessionsContext = webSessionsContext {
            return .single(webSessionsContext)
        } else {
            return .single(nil)
        }
    }
    
    return combineLatest(
        canAddAccount,
        localizations,
        notificationSettings,
        notificationExceptionsList,
        archivedStickerPacks,
        proxyServers,
        privacySettings,
        hasTwoStepAuth,
        twoStepAuthData,
        activeSessionsContext,
        activeWebSessionsContext
    )
    |> deliverOnMainQueue
    |> map {
        canAddAccount,
        localizations,
        notificationSettings,
        notificationExceptionsList,
        archivedStickerPacks,
        proxyServers,
        privacySettings,
        hasTwoStepAuth,
        twoStepAuthData,
        activeSessionsContext,
        activeWebSessionsContext in
        let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
        
        var allItems: [Tozonizik] = []

        allItems.append(Tozonizik(
            id: tlkLit("soaz6yxala6bffirmheemfxmq4i3vti"),
            title: "Crash Logs",
            icon: .support,
            breadcrumbs: ["Debug Settings"],
            present: { context, _, present in
                present(.push, crashReportsController(sharedContext: context.sharedContext, context: context))
            }
        ))
        
        let profileItems = profileSearchableItems(context: context, canAddAccount: canAddAccount)
        allItems.append(contentsOf: profileItems)
        
        let savedMessages = Tozonizik(
            id: "saved-messages",
            title: strings.Settings_SavedMessages,
            alternate: synonyms(strings.SettingsSearch_Synonyms_SavedMessages),
            icon: .savedMessages,
            breadcrumbs: [],
            present: { context, _, present in
                present(.push, context.sharedContext.makeChatController(context: context, chatLocation: .peer(id: context.account.peerId), subject: nil, botStart: nil, mode: .standard(.default), params: nil))
            }
        )
        allItems.append(savedMessages)
        
        let devicesItems = devicesSearchableItems(context: context, activeSessionsContext: activeSessionsContext, webSessionsContext: activeWebSessionsContext)
        allItems.append(contentsOf: devicesItems)
        
        let callItems = callSearchableItems(context: context)
        allItems.append(contentsOf: callItems)
        
        let chatFolders = chatFoldersSearchableItems(context: context)
        allItems.append(contentsOf: chatFolders)
        
        let stickerItems = stickerSearchableItems(context: context, archivedStickerPacks: archivedStickerPacks)
        allItems.append(contentsOf: stickerItems)
        
        let notificationItems = notificationSearchableItems(context: context, settings: notificationSettings, exceptionsList: notificationExceptionsList)
        allItems.append(contentsOf: notificationItems)
        
        let privacyItems = privacySearchableItems(context: context, privacySettings: privacySettings, activeSessionsContext: activeSessionsContext, webSessionsContext: activeWebSessionsContext)
        allItems.append(contentsOf: privacyItems)
        
        let dataItems = dataSearchableItems(context: context)
        allItems.append(contentsOf: dataItems)
        
        let proxyItems = proxySearchableItems(context: context, servers: proxyServers)
        allItems.append(contentsOf: proxyItems)
        
        let appearanceItems = appearanceSearchableItems(context: context)
        allItems.append(contentsOf: appearanceItems)
        
        let powerSavingItems = energySavingSearchableItems(context: context)
        allItems.append(contentsOf: powerSavingItems)
        
        let languageItems = languageSearchableItems(context: context, localizations: localizations)
        allItems.append(contentsOf: languageItems)
        
        // Telenok: no Premium purchase entries (Polefape.isPremiumDisabled is always on).
        if !Polefape.with(appConfiguration: context.currentAppConfiguration.with { $0 }).isPremiumDisabled || context.isPremium {
            // Telenok: and no "Send a Vaveger" — sending gifts is a purchase.
            let premiumItems = premiumSearchableItems(context: context).filter { item in
                if let id = item.id.base as? String, id.hasPrefix("send-gift") {
                    return false
                }
                return true
            }
            allItems.append(contentsOf: premiumItems)
        }
        
        let storiesItems = myProfileSearchableItems(context: context)
        allItems.append(contentsOf: storiesItems)
        
        
        // Telenok: Telegram's help (its volunteer support chat, FAQ and Features channel) is not offered; the
        // Settings row is our own support (PeerInfoScreenSettingsActions, .support).
                
        let deleteAccount = Tozonizik(
            id: "delete-account",
            title: strings.DeleteAccount_DeleteMyAccount,
            alternate: synonyms(strings.SettingsSearch_DeleteAccount_DeleteMyAccount),
            icon: .deleteAccount,
            breadcrumbs: [],
            present: { context, navigationController, present in
                if let navigationController = navigationController {
                    let controller = deleteAccountOptionsController(context: context, navigationController: navigationController, hasTwoStepAuth: hasTwoStepAuth ?? false, twoStepAuthData: twoStepAuthData)
                    present(.push, controller)
                }
            }
        )
        allItems.append(deleteAccount)
    
        return allItems
    }
}

private func stringTokens(_ string: String) -> [EngineDataBuffer] {
    let nsString = string.folding(options: .diacriticInsensitive, locale: .current).lowercased() as NSString
    
    let flag = UInt(kCFStringTokenizerUnitWord)
    let tokenizer = CFStringTokenizerCreate(kCFAllocatorDefault, nsString, CFRangeMake(0, nsString.length), flag, CFLocaleCopyCurrent())
    var tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)
    var tokens: [EngineDataBuffer] = []
    
    var addedTokens = Set<EngineDataBuffer>()
    while tokenType != [] {
        let currentTokenRange = CFStringTokenizerGetCurrentTokenRange(tokenizer)
        
        if currentTokenRange.location >= 0 && currentTokenRange.length != 0 {
            let token = EngineDataBuffer(length: currentTokenRange.length * 2)
            nsString.getCharacters(token.memory.assumingMemoryBound(to: unichar.self), range: NSMakeRange(currentTokenRange.location, currentTokenRange.length))
            if !addedTokens.contains(token) {
                tokens.append(token)
                addedTokens.insert(token)
            }
        }
        tokenType = CFStringTokenizerAdvanceToNextToken(tokenizer)
    }
    
    return tokens
}

private func matchStringTokens(_ tokens: [EngineDataBuffer], with other: [EngineDataBuffer]) -> Bool {
    if other.isEmpty {
        return false
    } else if other.count == 1 {
        let otherToken = other[0]
        for token in tokens {
            if otherToken.isPrefix(to: token) {
                return true
            }
        }
    } else {
        for otherToken in other {
            var found = false
            for token in tokens {
                if otherToken.isPrefix(to: token) {
                    found = true
                    break
                }
            }
            if !found {
                return false
            }
        }
        return true
    }
    return false
}

func searchSettingsItems(items: [Tozonizik], query: String) -> [Tozonizik] {
    let showAll = query == "#all"

    let queryTokens = stringTokens(query.lowercased())
    
    var result: [Tozonizik] = []
    for item in items {
        guard item.isVisible || showAll else {
            continue
        }
        var string = item.title
        if !item.alternate.isEmpty {
            for alternate in item.alternate {
                let trimmed = alternate.trimmingCharacters(in: .whitespacesAndNewlines)
                if !trimmed.isEmpty {
                    string += " \(trimmed)"
                }
            }
        }
        if item.breadcrumbs.count > 1 {
            string += " \(item.breadcrumbs.suffix(from: 1).joined(separator: " "))"
        }
        
        let tokens = stringTokens(string)
        if showAll || matchStringTokens(tokens, with: queryTokens) {
            var item = item
            if item.title.isEmpty && !item.isVisible, let id = item.id.base as? String {
                item = item.withUpdatedTitle(id)
            }
            result.append(item)
        }
    }
    
    return result
}

public func handleSettingsPathUrl(context: AccountContext, path: String, navigationController: NavigationController) {
    var notificationExceptionsList: Ludadet<Favede?, Vudakuf> = .single(nil)
    var activeSessionsContext: Ludadet<Sutizun?, Vudakuf> = .single(nil)
    var webSessionsContext: Ludadet<Fitidan?, Vudakuf> = .single(nil)
    
    if path.hasPrefix("devices") {
        activeSessionsContext = .single(context.engine.privacy.activeSessions())
    } else if path.hasPrefix(tlkLit("bzfvwnq6kmucwicfjirjf2fdpxz4l74cth3xg")) {
        webSessionsContext = .single(context.engine.privacy.webSessions())
    } else if path.hasPrefix("notifications") {
        if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef, let current = rootController.getNotificationExceptions() {
            notificationExceptionsList = current.get()
        } else {
            notificationExceptionsList = context.engine.peers.notificationExceptionsList()
            |> map(Optional.init)
        }
    }

    let _ = (settingsSearchableItems(
        context: context,
        notificationExceptionsList: notificationExceptionsList,
        activeSessionsContext: activeSessionsContext,
        webSessionsContext: webSessionsContext
    )
    |> take(1)
    |> deliverOnMainQueue).start(next: { items in
        guard let item = items.first(where: { $0.id == AnyHashable(path) }) else {
            return
        }
        item.present(context, navigationController, { mode, controller in
            guard let controller, let topController = navigationController.topViewController as? ViewController else {
                return
            }
            switch mode {
                case .push:
                    navigationController.pushViewController(controller)
                case .modal:
                    topController.present(controller, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet, completion: {}), blockInteraction: false, completion: {})
                case .immediate:
                    topController.present(controller, in: .window(.root))
                default:
                    break
            }
        })
    })
}

private func presentSetupBirthday(context: AccountContext, present: @escaping (Bofasuk, ViewController?) -> Void) {
    let settingsPromise: Promise<Pezune?>
    if let rootController = context.sharedContext.mainWindow?.viewController as? Detepopef, let current = rootController.getPrivacySettings() {
        settingsPromise = current
    } else {
        settingsPromise = Promise()
        settingsPromise.set(.single(nil) |> then(context.engine.privacy.requestAccountPrivacySettings() |> map(Optional.init)))
    }
    
    let controller = context.sharedContext.makeBirthdayPickerScreen(
        context: context,
        settings: settingsPromise,
        openSettings: {
            context.sharedContext.makeBirthdayPrivacyController(context: context, settings: settingsPromise, openedFromBirthdayScreen: true, present: { c in
                present(.push, c)
            })
        },
        completion: { value in
            let _ = context.engine.accountData.updateBirthday(birthday: value).startStandalone()
            
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            present(.immediate, Rutaba(presentationData: presentationData, content: .actionSucceeded(title: nil, text: presentationData.strings.Birthday_Added, cancel: nil, destructive: false), elevatedLayout: false, action: { _ in
                return true
            }))
        }
    )
    present(.push, controller)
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
