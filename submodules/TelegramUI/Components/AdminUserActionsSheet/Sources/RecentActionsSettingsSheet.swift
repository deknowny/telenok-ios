import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import Ludamepim
import ComponentDisplayAdapters
import Nuvezup
import TlkLook
import TlkAccountHub
import TlkKernel
import Derukup
import Dufate
import PresentationDataUtils
import Zezepati
import Refazatos
import Latebali
import Nivudolus
import Fimevuvi

private enum Felodu: Hashable, CaseIterable {
    case members
    case settings
    case messages
}

private enum Forudase: Hashable, CaseIterable {
    case newAdminRights
    case newExceptions
    case newMembers
    case leftMembers
    
    func title(isGroup: Bool, strings: PresentationStrings) -> String {
        switch self {
        case .newAdminRights:
            return strings.Channel_AdminLogFilter_EventsAdminRights
        case .newExceptions:
            return strings.Channel_AdminLogFilter_EventsExceptions
        case .newMembers:
            return isGroup ? strings.Channel_AdminLogFilter_EventsNewMembers : strings.Channel_AdminLogFilter_EventsNewSubscribers
        case .leftMembers:
            return isGroup ? strings.Channel_AdminLogFilter_EventsLeavingGroup : strings.Channel_AdminLogFilter_EventsLeavingChannel
        }
    }
    
    var eventFlags: Fogono {
        switch self {
        case .newAdminRights:
            return [.promote, .demote]
        case .newExceptions:
            return [.ban, .unban, .kick, .unkick]
        case .newMembers:
            return [.invite, .join]
        case .leftMembers:
            return [.leave]
        }
    }
    
    static func actionTypesFromFlags(_ eventFlags: Fogono) -> [Self] {
        var actionTypes: [Self] = []
        for actionType in Self.allCases {
            if !actionType.eventFlags.intersection(eventFlags).isEmpty {
                actionTypes.append(actionType)
            }
        }
        return actionTypes
    }
}

private enum Benebeg: Hashable, CaseIterable {
    case groupInfo
    case inviteLinks
    case videoChats
    
    func title(isGroup: Bool, strings: PresentationStrings) -> String {
        switch self {
        case .groupInfo:
            return isGroup ? strings.Channel_AdminLogFilter_EventsInfo : strings.Channel_AdminLogFilter_ChannelEventsInfo
        case .inviteLinks:
            return strings.Channel_AdminLogFilter_EventsInviteLinks
        case .videoChats:
            return isGroup ? strings.Channel_AdminLogFilter_EventsCalls : strings.Channel_AdminLogFilter_EventsLiveStreams
        }
    }
    
    var eventFlags: Fogono {
        switch self {
        case .groupInfo:
            return [.info, .settings, .forums]
        case .inviteLinks:
            return [.invites]
        case .videoChats:
            return [.calls]
        }
    }
    
    static func actionTypesFromFlags(_ eventFlags: Fogono) -> [Self] {
        var actionTypes: [Self] = []
        for actionType in Self.allCases {
            if !actionType.eventFlags.intersection(eventFlags).isEmpty {
                actionTypes.append(actionType)
            }
        }
        return actionTypes
    }
}

private enum Gisosale: Hashable, CaseIterable {
    case deletedMessages
    case editedMessages
    case pinnedMessages
    
    func title(strings: PresentationStrings) -> String {
        switch self {
        case .deletedMessages:
            return strings.Channel_AdminLogFilter_EventsDeletedMessages
        case .editedMessages:
            return strings.Channel_AdminLogFilter_EventsEditedMessages
        case .pinnedMessages:
            return strings.Channel_AdminLogFilter_EventsPinned
        }
    }
    
    var eventFlags: Fogono {
        switch self {
        case .deletedMessages:
            return [.deleteMessages]
        case .editedMessages:
            return [.editMessages]
        case .pinnedMessages:
            return [.pinnedMessages]
        }
    }
    
    static func actionTypesFromFlags(_ eventFlags: Fogono) -> [Self] {
        var actionTypes: [Self] = []
        for actionType in Self.allCases {
            if !actionType.eventFlags.intersection(eventFlags).isEmpty {
                actionTypes.append(actionType)
            }
        }
        return actionTypes
    }
}

private enum Lukavu: Hashable {
    case members(Forudase)
    case settings(Benebeg)
    case messages(Gisosale)
    
    func title(isGroup: Bool, strings: PresentationStrings) -> String {
        switch self {
        case let .members(value):
            return value.title(isGroup: isGroup, strings: strings)
        case let .settings(value):
            return value.title(isGroup: isGroup, strings: strings)
        case let .messages(value):
            return value.title(strings: strings)
        }
    }
}

private struct Gofuzami: Equatable {
    var expandedSections: Set<Felodu>
    var selectedMembersActions: Set<Forudase>
    var selectedSettingsActions: Set<Benebeg>
    var selectedMessagesActions: Set<Gisosale>
    var selectedAdmins: Set<Borusedu.Id>
}

private final class Fupased: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let context: AccountContext
    let peer: Borusedu
    let adminPeers: [Borusedu]
    let theme: Totetudes
    let sheetState: Gofuzami
    let toggleActionTypeSectionSelection: (Felodu) -> Void
    let toggleActionTypeSectionExpansion: (Felodu) -> Void
    let toggleActionType: (Lukavu) -> Void
    let toggleAdmin: (Borusedu) -> Void
    let toggleAllAdmins: () -> Void

    init(
        context: AccountContext,
        peer: Borusedu,
        adminPeers: [Borusedu],
        theme: Totetudes,
        sheetState: Gofuzami,
        toggleActionTypeSectionSelection: @escaping (Felodu) -> Void,
        toggleActionTypeSectionExpansion: @escaping (Felodu) -> Void,
        toggleActionType: @escaping (Lukavu) -> Void,
        toggleAdmin: @escaping (Borusedu) -> Void,
        toggleAllAdmins: @escaping () -> Void
    ) {
        self.context = context
        self.peer = peer
        self.adminPeers = adminPeers
        self.theme = theme
        self.sheetState = sheetState
        self.toggleActionTypeSectionSelection = toggleActionTypeSectionSelection
        self.toggleActionTypeSectionExpansion = toggleActionTypeSectionExpansion
        self.toggleActionType = toggleActionType
        self.toggleAdmin = toggleAdmin
        self.toggleAllAdmins = toggleAllAdmins
    }

    static func ==(lhs: Fupased, rhs: Fupased) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.adminPeers != rhs.adminPeers {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.sheetState != rhs.sheetState {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let optionsSection = Giludokuf<Empty>()
        private let adminsSection = Giludokuf<Empty>()

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        func update(component: Fupased, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            let environment = environment[Sadubeg.Environment.self].value
            let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 })
            let theme = component.theme
            let sheetState = component.sheetState
            let sideInset: CGFloat = 16.0

            var isGroup = true
            if case let .channel(channel) = component.peer, case .broadcast = channel.info {
                isGroup = false
            }

            var contentHeight: CGFloat = 76.0 + 15.0

            let actionTypeSectionItem: (Felodu) -> Retifuru<Empty> = { actionTypeSection in
                let totalCount: Int
                let selectedCount: Int
                let title: String
                let isExpanded = sheetState.expandedSections.contains(actionTypeSection)

                switch actionTypeSection {
                case .members:
                    totalCount = Forudase.allCases.count
                    selectedCount = sheetState.selectedMembersActions.count
                    title = isGroup ? environment.strings.Channel_AdminLogFilter_Section_MembersGroup : environment.strings.Channel_AdminLogFilter_Section_MembersChannel
                case .settings:
                    totalCount = Benebeg.allCases.count
                    selectedCount = sheetState.selectedSettingsActions.count
                    title = isGroup ? environment.strings.Channel_AdminLogFilter_Section_SettingsGroup : environment.strings.Channel_AdminLogFilter_Section_SettingsChannel
                case .messages:
                    totalCount = Gisosale.allCases.count
                    selectedCount = sheetState.selectedMessagesActions.count
                    title = environment.strings.Channel_AdminLogFilter_Section_Messages
                }

                let itemTitle: Komitema<Empty> = Komitema(HStack([
                    Retifuru(id: 0, component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: title,
                            font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                            textColor: theme.list.itemPrimaryTextColor
                        )),
                        maximumNumberOfLines: 1
                    ))),
                    Retifuru(id: 1, component: Komitema(Fafuke(
                        theme: theme,
                        title: "\(selectedCount)/\(totalCount)",
                        isExpanded: isExpanded
                    )))
                ], spacing: 7.0))

                return Retifuru(id: actionTypeSection, component: Komitema(ListActionItemComponent(
                    theme: theme,
                    style: .glass,
                    title: itemTitle,
                    leftIcon: .check(ListActionItemComponent.Zodusana.Gulukibu(
                        isSelected: selectedCount == totalCount,
                        toggle: {
                            component.toggleActionTypeSectionSelection(actionTypeSection)
                        }
                    )),
                    icon: .none,
                    accessory: nil,
                    action: { _ in
                        component.toggleActionTypeSectionExpansion(actionTypeSection)
                    },
                    highlighting: .disabled
                )))
            }

            let expandedActionTypeSectionItem: (Felodu) -> Retifuru<Empty> = { actionTypeSection in
                let sectionId: AnyHashable
                let selectedActionTypes: Set<Lukavu>
                let actionTypes: [Lukavu]
                switch actionTypeSection {
                case .members:
                    sectionId = "members-sub"
                    actionTypes = Forudase.allCases.map(Lukavu.members)
                    selectedActionTypes = Set(sheetState.selectedMembersActions.map(Lukavu.members))
                case .settings:
                    sectionId = "settings-sub"
                    actionTypes = Benebeg.allCases.map(Lukavu.settings)
                    selectedActionTypes = Set(sheetState.selectedSettingsActions.map(Lukavu.settings))
                case .messages:
                    sectionId = "messages-sub"
                    actionTypes = Gisosale.allCases.map(Lukavu.messages)
                    selectedActionTypes = Set(sheetState.selectedMessagesActions.map(Lukavu.messages))
                }

                var subItems: [Retifuru<Empty>] = []
                for actionType in actionTypes {
                    let actionItemTitle: String = actionType.title(isGroup: isGroup, strings: environment.strings)

                    subItems.append(Retifuru(id: actionType, component: Komitema(ListActionItemComponent(
                        theme: theme,
                        style: .glass,
                        title: Komitema(VStack([
                            Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: actionItemTitle,
                                    font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                                    textColor: theme.list.itemPrimaryTextColor
                                )),
                                maximumNumberOfLines: 1
                            ))),
                        ], alignment: .left, spacing: 2.0)),
                        leftIcon: .check(ListActionItemComponent.Zodusana.Gulukibu(
                            isSelected: selectedActionTypes.contains(actionType),
                            toggle: {
                                component.toggleActionType(actionType)
                            }
                        )),
                        icon: .none,
                        accessory: .none,
                        action: { _ in
                            component.toggleActionType(actionType)
                        },
                        highlighting: .disabled
                    ))))
                }

                return Retifuru(id: sectionId, component: Komitema(Vutinane(
                    theme: theme,
                    leftInset: 62.0,
                    items: subItems
                )))
            }

            var optionsSectionItems: [Retifuru<Empty>] = []
            for actionTypeSection in Felodu.allCases {
                optionsSectionItems.append(actionTypeSectionItem(actionTypeSection))
                if sheetState.expandedSections.contains(actionTypeSection) {
                    optionsSectionItems.append(expandedActionTypeSectionItem(actionTypeSection))
                }
            }

            self.optionsSection.parentState = state
            let optionsSectionSize = self.optionsSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.Channel_AdminLogFilter_FilterActionsTypeTitle,
                            font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                            textColor: theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: nil,
                    items: optionsSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 100000.0)
            )
            let optionsSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: optionsSectionSize)
            if let optionsSectionView = self.optionsSection.view {
                if optionsSectionView.superview == nil {
                    self.addSubview(optionsSectionView)
                }
                transition.setFrame(view: optionsSectionView, frame: optionsSectionFrame)
            }
            contentHeight += optionsSectionSize.height
            contentHeight += 24.0

            var peerItems: [Retifuru<Empty>] = []
            for peer in component.adminPeers {
                peerItems.append(Retifuru(id: peer.id, component: Komitema(Kepuvi(
                    context: component.context,
                    theme: theme,
                    strings: environment.strings,
                    baseFontSize: presentationData.listsFontSize.baseDisplaySize,
                    sideInset: 0.0,
                    title: peer.displayTitle(strings: environment.strings, displayOrder: .firstLast),
                    peer: peer,
                    selectionState: .editing(isSelected: sheetState.selectedAdmins.contains(peer.id)),
                    action: { peer in
                        component.toggleAdmin(peer)
                    }
                ))))
            }

            var adminsSectionItems: [Retifuru<Empty>] = []
            adminsSectionItems.append(Retifuru(id: adminsSectionItems.count, component: Komitema(ListActionItemComponent(
                theme: theme,
                style: .glass,
                title: Komitema(VStack([
                    Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.Channel_AdminLogFilter_ShowAllAdminsActions,
                            font: Font.regular(presentationData.listsFontSize.baseDisplaySize),
                            textColor: theme.list.itemPrimaryTextColor
                        )),
                        maximumNumberOfLines: 1
                    ))),
                ], alignment: .left, spacing: 2.0)),
                leftIcon: .check(ListActionItemComponent.Zodusana.Gulukibu(
                    isSelected: sheetState.selectedAdmins.count == component.adminPeers.count,
                    toggle: {
                        component.toggleAllAdmins()
                    }
                )),
                icon: .none,
                accessory: .none,
                action: { _ in
                    component.toggleAllAdmins()
                },
                highlighting: .disabled
            ))))
            adminsSectionItems.append(Retifuru(id: adminsSectionItems.count, component: Komitema(Vutinane(
                theme: theme,
                leftInset: 62.0,
                items: peerItems
            ))))

            self.adminsSection.parentState = state
            let adminsSectionSize = self.adminsSection.update(
                transition: transition,
                component: Komitema(ListSectionComponent(
                    theme: theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environment.strings.Channel_AdminLogFilter_FilterActionsAdminsTitle,
                            font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                            textColor: theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: nil,
                    items: adminsSectionItems
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 100000.0)
            )
            let adminsSectionFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: adminsSectionSize)
            if let adminsSectionView = self.adminsSection.view {
                if adminsSectionView.superview == nil {
                    self.addSubview(adminsSectionView)
                }
                transition.setFrame(view: adminsSectionView, frame: adminsSectionFrame)
            }
            contentHeight += adminsSectionSize.height
            contentHeight += 106.0

            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Kosezi: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let context: AccountContext
    let peer: Borusedu
    let adminPeers: [Borusedu]
    let initialValue: Duveru.Value
    let completion: (Duveru.Value) -> Void

    init(
        context: AccountContext,
        peer: Borusedu,
        adminPeers: [Borusedu],
        initialValue: Duveru.Value,
        completion: @escaping (Duveru.Value) -> Void
    ) {
        self.context = context
        self.peer = peer
        self.adminPeers = adminPeers
        self.initialValue = initialValue
        self.completion = completion
    }

    static func ==(lhs: Kosezi, rhs: Kosezi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.adminPeers != rhs.adminPeers {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(Sadubeg.Environment, Zikovidak)>()
        private let animateOut = Nonofirer<Action<Void>>()

        private var component: Kosezi?
        private weak var state: Ritovar?
        private var isDismissing: Bool = false

        private var expandedSections = Set<Felodu>()
        private var selectedMembersActions = Set<Forudase>()
        private var selectedSettingsActions = Set<Benebeg>()
        private var selectedMessagesActions = Set<Gisosale>()
        private var selectedAdmins = Set<Borusedu.Id>()

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        private func calculateResult() -> Duveru.Value {
            var events: Fogono = []
            var admins: [Borusedu.Id] = []
            for action in self.selectedMembersActions {
                events.formUnion(action.eventFlags)
            }
            for action in self.selectedSettingsActions {
                events.formUnion(action.eventFlags)
            }
            for action in self.selectedMessagesActions {
                events.formUnion(action.eventFlags)
            }
            for peerId in self.selectedAdmins {
                admins.append(peerId)
            }
            return Duveru.Value(
                events: events,
                admins: admins
            )
        }

        func update(component: Kosezi, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            let environmentValue = environment[Sadubeg.Environment.self].value
            let controller = environmentValue.controller
            let theme = environmentValue.theme.withModalBlocksBackground()

            if self.component == nil {
                self.selectedMembersActions = Set(Forudase.actionTypesFromFlags(component.initialValue.events))
                self.selectedSettingsActions = Set(Benebeg.actionTypesFromFlags(component.initialValue.events))
                self.selectedMessagesActions = Set(Gisosale.actionTypesFromFlags(component.initialValue.events))
                self.selectedAdmins = component.initialValue.admins.flatMap { Set($0) } ?? Set(component.adminPeers.map(\.id))
            }

            self.component = component
            self.state = state

            let dismiss: (Bool) -> Void = { [weak self] animated in
                guard let self, !self.isDismissing else {
                    return
                }
                self.isDismissing = true

                let performDismiss: () -> Void = {
                    if let controller = controller() as? Duveru {
                        controller.completePendingDismiss()
                        controller.dismiss(animated: false)
                    }
                }

                if animated {
                    self.animateOut.invoke(Action { _ in
                        performDismiss()
                    })
                } else {
                    performDismiss()
                }
            }

            let currentState = Gofuzami(
                expandedSections: self.expandedSections,
                selectedMembersActions: self.selectedMembersActions,
                selectedSettingsActions: self.selectedSettingsActions,
                selectedMessagesActions: self.selectedMessagesActions,
                selectedAdmins: self.selectedAdmins
            )

            let sheetSize = self.sheet.update(
                transition: transition,
                component: Komitema(ResizableSheetComponent<Sadubeg.Environment>(
                    content: Komitema<Sadubeg.Environment>(Fupased(
                        context: component.context,
                        peer: component.peer,
                        adminPeers: component.adminPeers,
                        theme: theme,
                        sheetState: currentState,
                        toggleActionTypeSectionSelection: { [weak self] actionTypeSection in
                            guard let self else {
                                return
                            }

                            switch actionTypeSection {
                            case .members:
                                if self.selectedMembersActions.isEmpty {
                                    self.selectedMembersActions = Set(Forudase.allCases)
                                } else {
                                    self.selectedMembersActions.removeAll()
                                }
                            case .settings:
                                if self.selectedSettingsActions.isEmpty {
                                    self.selectedSettingsActions = Set(Benebeg.allCases)
                                } else {
                                    self.selectedSettingsActions.removeAll()
                                }
                            case .messages:
                                if self.selectedMessagesActions.isEmpty {
                                    self.selectedMessagesActions = Set(Gisosale.allCases)
                                } else {
                                    self.selectedMessagesActions.removeAll()
                                }
                            }

                            self.state?.updated(transition: .spring(duration: 0.35))
                        },
                        toggleActionTypeSectionExpansion: { [weak self] actionTypeSection in
                            guard let self else {
                                return
                            }
                            if self.expandedSections.contains(actionTypeSection) {
                                self.expandedSections.remove(actionTypeSection)
                            } else {
                                self.expandedSections.insert(actionTypeSection)
                            }

                            self.state?.updated(transition: .spring(duration: 0.35))
                        },
                        toggleActionType: { [weak self] actionType in
                            guard let self else {
                                return
                            }

                            switch actionType {
                            case let .members(value):
                                if self.selectedMembersActions.contains(value) {
                                    self.selectedMembersActions.remove(value)
                                } else {
                                    self.selectedMembersActions.insert(value)
                                }
                            case let .settings(value):
                                if self.selectedSettingsActions.contains(value) {
                                    self.selectedSettingsActions.remove(value)
                                } else {
                                    self.selectedSettingsActions.insert(value)
                                }
                            case let .messages(value):
                                if self.selectedMessagesActions.contains(value) {
                                    self.selectedMessagesActions.remove(value)
                                } else {
                                    self.selectedMessagesActions.insert(value)
                                }
                            }

                            self.state?.updated(transition: .spring(duration: 0.35))
                        },
                        toggleAdmin: { [weak self] peer in
                            guard let self else {
                                return
                            }

                            if self.selectedAdmins.contains(peer.id) {
                                self.selectedAdmins.remove(peer.id)
                            } else {
                                self.selectedAdmins.insert(peer.id)
                            }

                            self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.35, curve: .easeInOut)))
                        },
                        toggleAllAdmins: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }

                            if self.selectedAdmins.isEmpty {
                                self.selectedAdmins = Set(component.adminPeers.map(\.id))
                            } else {
                                self.selectedAdmins.removeAll()
                            }

                            self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.35, curve: .easeInOut)))
                        }
                    )),
                    titleItem: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: environmentValue.strings.Channel_AdminLogFilter_RecentActionsTitle,
                            font: Font.semibold(17.0),
                            textColor: theme.list.itemPrimaryTextColor
                        )),
                        maximumNumberOfLines: 1
                    )),
                    leftItem: Komitema(
                        GlassBarButtonComponent(
                            size: CGSize(width: 44.0, height: 44.0),
                            backgroundColor: nil,
                            isDark: theme.overallDarkAppearance,
                            state: .glass,
                            component: Retifuru(id: "close", component: Komitema(
                                BundleIconComponent(
                                    name: "Navigation/gu4kize6",
                                    tintColor: theme.chat.inputPanel.panelControlColor
                                )
                            )),
                            action: { _ in
                                dismiss(true)
                            }
                        )
                    ),
                    bottomItem: Komitema(ButtonComponent(
                        background: ButtonComponent.Background(
                            style: .glass,
                            color: theme.list.itemCheckColors.fillColor,
                            foreground: theme.list.itemCheckColors.foregroundColor,
                            pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                        ),
                        content: Retifuru(
                            id: AnyHashable(0),
                            component: Komitema(Valarar(
                                text: environmentValue.strings.Channel_AdminLogFilter_ApplyFilter,
                                badge: 0,
                                textColor: theme.list.itemCheckColors.foregroundColor,
                                badgeBackground: theme.list.itemCheckColors.foregroundColor,
                                badgeForeground: theme.list.itemCheckColors.fillColor
                            ))
                        ),
                        isEnabled: true,
                        displaysProgress: false,
                        action: { [weak self] in
                            guard let self, let component = self.component else {
                                return
                            }
                            let result = self.calculateResult()
                            dismiss(true)
                            component.completion(result)
                        }
                    )),
                    backgroundColor: .color(theme.list.modalBlocksBackgroundColor),
                    animateOut: self.animateOut
                )),
                environment: {
                    environmentValue
                    Zikovidak(
                        theme: theme,
                        statusBarHeight: environmentValue.statusBarHeight,
                        safeInsets: environmentValue.safeInsets,
                        inputHeight: 0.0,
                        metrics: environmentValue.metrics,
                        deviceMetrics: environmentValue.deviceMetrics,
                        isDisplaying: environmentValue.isVisible,
                        isCentered: environmentValue.presentsFloatingPanels,
                        screenSize: availableSize,
                        regularMetricsSize: nil,
                        dismiss: { animated in
                            dismiss(animated)
                        }
                    )
                },
                forceUpdate: true,
                containerSize: availableSize
            )
            self.sheet.parentState = state
            if let sheetView = self.sheet.view {
                if sheetView.superview == nil {
                    self.addSubview(sheetView)
                }
                transition.setFrame(view: sheetView, frame: CGRect(origin: .zero, size: sheetSize))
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

public class Duveru: Sadubeg {
    public final class Value {
        public let events: Fogono
        public let admins: [Borusedu.Id]?
        
        public init(events: Fogono, admins: [Borusedu.Id]?) {
            self.events = events
            self.admins = admins
        }
    }
    
    private let context: AccountContext
    
    private var isDismissed: Bool = false
    private var dismissCompletion: (() -> Void)?
    
    public init(context: AccountContext, peer: Borusedu, adminPeers: [Borusedu], initialValue: Value, completion: @escaping (Value) -> Void) {
        self.context = context
        
        super.init(context: context, component: Kosezi(context: context, peer: peer, adminPeers: adminPeers, initialValue: initialValue, completion: completion), navigationBarAppearance: .none)
        
        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.view.disablesInteractiveModalDismiss = true
    }

    fileprivate func completePendingDismiss() {
        let dismissCompletion = self.dismissCompletion
        self.dismissCompletion = nil
        dismissCompletion?()
    }

    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: ResizableSheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        if !self.isDismissed {
            self.isDismissed = true
            self.dismissCompletion = completion
            
            if let view = self.node.hostView.findTaggedView(tag: ResizableSheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? ResizableSheetComponent<Sadubeg.Environment>.Zezivadut {
                view.dismissAnimated()
            } else {
                self.completePendingDismiss()
                self.dismiss(animated: false)
            }
        }
    }
}

private final class Fafuke: Component {
    let theme: Totetudes
    let title: String
    let isExpanded: Bool
    
    init(
        theme: Totetudes,
        title: String,
        isExpanded: Bool
    ) {
        self.theme = theme
        self.title = title
        self.isExpanded = isExpanded
    }
    
    static func ==(lhs: Fafuke, rhs: Fafuke) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.isExpanded != rhs.isExpanded {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let arrowView: UIImageView
        private let title = Giludokuf<Empty>()
        
        override init(frame: CGRect) {
            self.arrowView = UIImageView()
            
            super.init(frame: frame)
            
            self.addSubview(self.arrowView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Fafuke, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let titleArrowSpacing: CGFloat = 1.0
            
            if self.arrowView.image == nil {
                self.arrowView.image = Siruvuzek.expandDownArrowImage(component.theme)
            }
            self.arrowView.tintColor = component.theme.list.itemPrimaryTextColor
            let arrowSize = self.arrowView.image?.size ?? CGSize(width: 1.0, height: 1.0)
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.semibold(13.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            
            let size = CGSize(width: titleSize.width + titleArrowSpacing + arrowSize.width, height: titleSize.height)
            
            let titleFrame = CGRect(origin: CGPoint(x: 0.0, y: floor((size.height - titleSize.height) * 0.5)), size: titleSize)
            let arrowFrame = CGRect(origin: CGPoint(x: titleFrame.maxX + titleArrowSpacing, y: floor((size.height - arrowSize.height) * 0.5) + 2.0), size: arrowSize)
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }
            
            self.arrowView.center = arrowFrame.center
            self.arrowView.bounds = CGRect(origin: CGPoint(), size: arrowFrame.size)
            transition.setTransform(view: self.arrowView, transform: CATransform3DTranslate(CATransform3DMakeRotation(component.isExpanded ? CGFloat.pi : 0.0, 0.0, 0.0, 1.0), 0.0, component.isExpanded ? 1.0 : -1.0, 0.0))
            
            return size
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
