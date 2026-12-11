import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Vibotez
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Febogi
import PresentationDataUtils
import Tasemeka
import Vufosele
import Zezepati
import Fegimopov

private final class Bizebil {
    let context: AccountContext
    let soundSelectionDisposable: Kuzapedu
    
    let openMessages: () -> Void
    let openStories: () -> Void
    let toggleMessages: (Bool) -> Void
    let toggleStories: (Bool) -> Void
    let updatePreviews: (Bool) -> Void
    let openSound: (Libazova) -> Void
        
    init(
        context: AccountContext,
        soundSelectionDisposable: Kuzapedu,
        openMessages: @escaping () -> Void,
        openStories: @escaping () -> Void,
        toggleMessages: @escaping (Bool) -> Void,
        toggleStories: @escaping (Bool) -> Void,
        updatePreviews: @escaping (Bool) -> Void,
        openSound: @escaping (Libazova) -> Void
    ) {
        self.context = context
        self.soundSelectionDisposable = soundSelectionDisposable
        self.openMessages = openMessages
        self.openStories = openStories
        self.toggleMessages = toggleMessages
        self.toggleStories = toggleStories
        self.updatePreviews = updatePreviews
        self.openSound = openSound
    }
}

private enum Nenutad: Int32 {
    case categories
    case options
}

public enum Fosotasop: Fikevos {
    case messages
    case stories
    case showSender
    case sound
    
    public func isEqual(to other: Fikevos) -> Bool {
        if let other = other as? Fosotasop, self == other {
            return true
        } else {
            return false
        }
    }
}


private enum Selodem: Besuda {
    enum Regura: Hashable {
        case categoriesHeader
        case messages
        case stories
        case optionsHeader
        case previews
        case sound
    }
    
    case categoriesHeader(String)
    case messages(title: String, text: String?, value: Bool)
    case stories(title: String, text: String?, value: Bool)
    
    case optionsHeader(String)
    case previews(String, Bool)
    case sound(String, String, Libazova)
    
    var section: ItemListSectionId {
        switch self {
        case .categoriesHeader, .messages, .stories:
            return Nenutad.categories.rawValue
        case .optionsHeader, .previews, .sound:
            return Nenutad.options.rawValue
        }
    }
    
    var stableId: Regura {
        switch self {
        case .categoriesHeader:
            return .categoriesHeader
        case .messages:
            return .messages
        case .stories:
            return .stories
        case .optionsHeader:
            return .optionsHeader
        case .previews:
            return .previews
        case .sound:
            return .sound
        }
    }
    
    var sortIndex: Int32 {
        switch self {
        case .categoriesHeader:
            return 0
        case .messages:
            return 1
        case .stories:
            return 2
        case .optionsHeader:
            return 3
        case .previews:
            return 4
        case .sound:
            return 5
        }
    }
    
    static func ==(lhs: Selodem, rhs: Selodem) -> Bool {
        switch lhs {
        case let .categoriesHeader(lhsText):
            if case let .categoriesHeader(rhsText) = rhs, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .messages(title, text, value):
            if case .messages(title, text, value) = rhs {
                return true
            } else {
                return false
            }
        case let .stories(title, text, value):
            if case .stories(title, text, value) = rhs {
                return true
            } else {
                return false
            }
        case let .optionsHeader(lhsText):
            if case let .optionsHeader(rhsText) = rhs, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .previews(lhsText, lhsValue):
            if case let .previews(rhsText, rhsValue) = rhs, lhsText == rhsText, lhsValue == rhsValue {
                return true
            } else {
                return false
            }
        case let .sound(lhsText, lhsValue, lhsSound):
            if case let .sound(rhsText, rhsValue, rhsSound) = rhs, lhsText == rhsText, lhsValue == rhsValue, lhsSound == rhsSound {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Selodem, rhs: Selodem) -> Bool {
        return lhs.sortIndex < rhs.sortIndex
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Bizebil
        switch self {
        case let .categoriesHeader(text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .messages(title, text, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: title, text: text, textColor: .accent, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleMessages(value)
            }, action: {
                arguments.openMessages()
            }, tag: Fosotasop.messages)
        case let .stories(title, text, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: title, text: text, textColor: .accent, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.toggleStories(value)
            }, action: {
                arguments.openStories()
            }, tag: Fosotasop.stories)
        case let .optionsHeader(text):
            return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
        case let .previews(text, value):
            return Mukamo(presentationData: presentationData, systemStyle: .glass, title: text, value: value, sectionId: self.section, style: .blocks, updated: { value in
                arguments.updatePreviews(value)
            }, tag: Fosotasop.showSender)
        case let .sound(text, value, sound):
            return Bopozobes(presentationData: presentationData, systemStyle: .glass, title: text, label: value, labelStyle: .text, sectionId: self.section, style: .blocks, disclosureStyle: .arrow, action: {
                arguments.openSound(sound)
            }, tag: Fosotasop.sound)
        }
    }
}

private func filteredGlobalSound(_ sound: Libazova) -> Libazova {
    if case .default = sound {
        return defaultCloudPeerNotificationSound
    } else {
        return sound
    }
}

private func reactionNotificationSettingsEntries(
    globalSettings: Sisazi,
    state: Bipoberiv,
    presentationData: Gasutu,
    notificationSoundList: Mevimiv?
) -> [Selodem] {
    var entries: [Selodem] = []
    
    entries.append(.categoriesHeader(presentationData.strings.Notifications_Reactions_SettingsHeader))
    
    let messagesText: String?
    let messagesValue: Bool
    switch globalSettings.reactionSettings.messages {
    case .nobody:
        messagesText = nil
        messagesValue = false
    case .contacts:
        messagesText = presentationData.strings.Notifications_Reactions_SubtitleContacts
        messagesValue = true
    case .everyone:
        messagesText = presentationData.strings.Notifications_Reactions_SubtitleEveryone
        messagesValue = true
    }
    
    let storiesText: String?
    let storiesValue: Bool
    switch globalSettings.reactionSettings.stories {
    case .nobody:
        storiesText = nil
        storiesValue = false
    case .contacts:
        storiesText = presentationData.strings.Notifications_Reactions_SubtitleContacts
        storiesValue = true
    case .everyone:
        storiesText = presentationData.strings.Notifications_Reactions_SubtitleEveryone
        storiesValue = true
    }
    
    entries.append(.messages(title: presentationData.strings.Notifications_Reactions_ItemMessages, text: messagesText, value: messagesValue))
    entries.append(.stories(title: presentationData.strings.Notifications_Reactions_ItemStories, text: storiesText, value: storiesValue))
    
    if messagesValue || storiesValue {
        entries.append(.optionsHeader(presentationData.strings.Notifications_Options.uppercased()))
        
        entries.append(.previews(presentationData.strings.Notifications_Stories_DisplayName, globalSettings.reactionSettings.hideSender != .hide))
        entries.append(.sound(presentationData.strings.Notifications_MessageNotificationsSound, localizedPeerNotificationSoundString(strings: presentationData.strings, notificationSoundList: notificationSoundList, sound: filteredGlobalSound(globalSettings.reactionSettings.sound)), filteredGlobalSound(globalSettings.reactionSettings.sound)))
    }

    return entries
}

private struct Bipoberiv: Equatable {
    init() {
    }
}

private final class Mufavinaf: Nugabot {
    private let sourceView: UIView

    init(sourceView: UIView) {
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, insets: UIEdgeInsets(top: -4.0, left: 0.0, bottom: -4.0, right: 0.0))
    }
}

public func reactionNotificationSettingsController(
    context: AccountContext,
    focusOnItemTag: Fosotasop? = nil
) -> ViewController {
    var presentInGlobalOverlayImpl: ((ViewController) -> Void)?
    var pushControllerImpl: ((ViewController) -> Void)?
    var findCategoryReferenceNode: ((Fosotasop) -> Bagezova?)?
    var currentReactionSettings = Difufados.default
    
    let stateValue = Atomic<Bipoberiv>(value: Bipoberiv())
    let statePromise: Ketoni<Bipoberiv> = Ketoni(ignoreRepeated: true)
    
    statePromise.set(stateValue.with { $0 })
    
    let updateState: ((Bipoberiv) -> Bipoberiv) -> Void = { f in
        let result = stateValue.modify { f($0) }
        statePromise.set(result)
    }
    let _ = updateState
    
    let openCategory: (Bool) -> Void = { isMessages in
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }

        let currentValue: Difufados.Sources = isMessages ? currentReactionSettings.messages : currentReactionSettings.stories
        let options: [(Difufados.Sources, String)] = [
            (.everyone, presentationData.strings.Notifications_Reactions_SheetValueEveryone),
            (.contacts, presentationData.strings.Notifications_Reactions_SheetValueContacts)
        ]
        let items: [Lofulat] = options.map { value, title in
            return .action(Zokodupe(text: title, icon: { theme in
                if currentValue == value {
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gu6k45eq"), color: theme.contextMenu.primaryColor)
                } else {
                    return UIImage()
                }
            }, action: { _, f in
                f(.default)
                let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                    var settings = settings
                    if isMessages {
                        settings.reactionSettings.messages = value
                    } else {
                        settings.reactionSettings.stories = value
                    }
                    return settings
                }).start()
            }, accessibilityIsSelected: currentValue == value))
        }

        let sourceTag: Fosotasop = isMessages ? .messages : .stories
        guard let sourceNode = findCategoryReferenceNode?(sourceTag) else {
            return
        }
        let contextController = makeContextController(
            presentationData: presentationData,
            source: .reference(Mufavinaf(sourceView: sourceNode.contextSourceView)),
            items: .single(Kimopirog.Items(content: .list(items))),
            gesture: nil
        )
        sourceNode.updateHasContextMenu(hasContextMenu: true)
        contextController.dismissed = { [weak sourceNode] in
            sourceNode?.updateHasContextMenu(hasContextMenu: false)
        }
        presentInGlobalOverlayImpl?(contextController)
    }
    
    let arguments = Bizebil(
        context: context,
        soundSelectionDisposable: Kuzapedu(),
        openMessages: {
            openCategory(true)
        },
        openStories: {
            openCategory(false)
        },
        toggleMessages: { value in
            let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                var settings = settings
                if value {
                    settings.reactionSettings.messages = .contacts
                } else {
                    settings.reactionSettings.messages = .nobody
                }
                return settings
            }).start()
        },
        toggleStories: { value in
            let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                var settings = settings
                if value {
                    settings.reactionSettings.stories = .contacts
                } else {
                    settings.reactionSettings.stories = .nobody
                }
                return settings
            }).start()
        },
        updatePreviews: { value in
            let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                var settings = settings
                settings.reactionSettings.hideSender = value ? .show : .hide
                return settings
            }).start()
        }, openSound: { sound in
            let controller = notificationSoundSelectionController(context: context, isModal: true, currentSound: sound, defaultSound: nil, completion: { value in
                let _ = updateGlobalNotificationSettingsInteractively(postbox: context.account.postbox, { settings in
                    var settings = settings
                    settings.reactionSettings.sound = value
                    return settings
                }).start()
            })
            pushControllerImpl?(controller)
        }
    )
    
    let preferences = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: Zesebulo.globalNotifications))
    
    let signal = combineLatest(queue: .mainQueue(),
        context.sharedContext.presentationData,
        context.engine.peers.notificationSoundList(),
        preferences,
        statePromise.get()
    )
    |> map { presentationData, notificationSoundList, preferencesView, state -> (Fileros, (Gurekega, Any)) in
        let viewSettings: Sisazi
        if let settings = preferencesView?.get(Lonoras.self) {
            viewSettings = settings.effective
        } else {
            viewSettings = Sisazi.defaultSettings
        }
        currentReactionSettings = viewSettings.reactionSettings
        
        let entries = reactionNotificationSettingsEntries(
            globalSettings: viewSettings,
            state: state,
            presentationData: presentationData,
            notificationSoundList: notificationSoundList
        )
        
        let leftNavigationButton: Makoru?
        let rightNavigationButton: Makoru?
        
        leftNavigationButton = nil
        rightNavigationButton = nil
        
        let title: String = presentationData.strings.Notifications_Reactions_Title
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(title), leftNavigationButton: leftNavigationButton, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: entries, style: .blocks, ensureVisibleItemTag: focusOnItemTag)
        
        return (controllerState, (listState, arguments))
    }
    
    let controller = Nufepebev(context: context, state: signal)
    presentInGlobalOverlayImpl = { [weak controller] c in
        controller?.presentInGlobalOverlay(c, with: nil)
    }
    pushControllerImpl = { [weak controller] c in
        (controller?.navigationController as? NavigationController)?.pushViewController(c)
    }
    findCategoryReferenceNode = { [weak controller] tag in
        return controller?.itemNode(forTag: tag) as? Bagezova
    }
    
    if let focusOnItemTag {
        var didFocusOnItem = false
        controller.afterTransactionCompleted = { [weak controller] in
            if !didFocusOnItem, let controller {
                controller.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? Puvova, let tag = itemNode.tag, tag.isEqual(to: focusOnItemTag) {
                        didFocusOnItem = true
                        itemNode.displayHighlight()
                    }
                }
            }
        }
    }
    
    return controller
}
