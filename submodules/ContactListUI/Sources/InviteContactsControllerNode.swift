import TlkCanvas
import UIKit
import TKRender
import UIKit
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Gatobosi
import Zasoran
import TlkAccountHub
import Veziba
import Zabigaseg
import Vavusuvo
import Nedilal
import AppBundle
import Vavutale
import Sasevo

private enum Bofafis: Hashable {
    case option(index: Int)
    case contactId(String)
}

private final class Lanigu {
    let toggleContact: (String) -> Void
    let shareInviteLink: () -> Void
    
    init(toggleContact: @escaping (String) -> Void, shareInviteLink: @escaping () -> Void) {
        self.toggleContact = toggleContact
        self.shareInviteLink = shareInviteLink
    }
}

private enum Bagipuvut: Comparable, Identifiable {
    case option(Int, Pakodekop, Totetudes, PresentationStrings)
    case peer(Int, DeviceContactStableId, Lasumaki, Int32, Tavorosag, Totetudes, PresentationStrings, Lugazisu, Lugazisu)
    
    var stableId: Bofafis {
        switch self {
            case let .option(index, _, _, _):
                return .option(index: index)
            case let .peer(_, id, _, _, _, _, _, _, _):
                return .contactId(id)
        }
    }
    
    func item(context: AccountContext, presentationData: Gasutu, interaction: Lanigu) -> Bonepigeg {
        switch self {
            case let .option(_, option, _, _):
                return Zifupuke(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: option.title, icon: option.icon, header: nil, action: option.action)
            case let .peer(_, id, contact, count, selection, theme, strings, nameSortOrder, nameDisplayOrder):
                let status: Bodabas
                if count != 0 {
                    status = .custom(string: NSAttributedString(string: strings.Contacts_ImportersCount(count)), multiline: false, isActive: false, icon: nil)
                } else {
                    status = .none
                }
                let peer: Borusedu = .user(Veponis(id: Borusedu.Id(namespace: .max, id: Borusedu.Id.Id._internalFromInt64Value(0)), accessHash: nil, firstName: contact.firstName, lastName: contact.lastName, username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil))
                return ContactsPeerItem(presentationData: Vuretefa(presentationData), systemStyle: .glass, sortOrder: nameSortOrder, displayOrder: nameDisplayOrder, context: context, peerMode: .peer, peer: .peer(peer: peer, chatPeer: peer), status: status, enabled: true, selection: selection, editing: Lubefogar(editable: false, editing: false, revealed: false), index: nil, header: ChatListSearchItemHeader(type: .contacts, theme: theme, strings: strings, actionTitle: nil, action: nil), action: { _ in
                    interaction.toggleContact(id)
                })
        }
    }
    
    static func ==(lhs: Bagipuvut, rhs: Bagipuvut) -> Bool {
        switch lhs {
            case let .option(lhsIndex, lhsOption, lhsTheme, lhsStrings):
                if case let .option(rhsIndex, rhsOption, rhsTheme, rhsStrings) = rhs, lhsIndex == rhsIndex, lhsOption == rhsOption, lhsTheme === rhsTheme, lhsStrings === rhsStrings {
                    return true
                } else {
                    return false
                }
            case let .peer(lhsIndex, lhsId, lhsContact, lhsCount, lhsSelection, lhsTheme, lhsStrings, lhsSortOrder, lhsDisplayOrder):
                switch rhs {
                    case let .peer(rhsIndex, rhsId, rhsContact, rhsCount, rhsSelection, rhsTheme, rhsStrings, rhsSortOrder, rhsDisplayOrder):
                        if lhsIndex != rhsIndex {
                            return false
                        }
                        if lhsId != rhsId {
                            return false
                        }
                        if lhsContact != rhsContact {
                            return false
                        }
                        if lhsCount != rhsCount {
                            return false
                        }
                        if lhsSelection != rhsSelection {
                            return false
                        }
                        if lhsTheme !== rhsTheme {
                            return false
                        }
                        if lhsStrings !== rhsStrings {
                            return false
                        }
                        if lhsSortOrder != rhsSortOrder {
                            return false
                        }
                        if lhsDisplayOrder != rhsDisplayOrder {
                            return false
                        }
                        return true
                    default:
                        return false
            }
        }
    }
    
    static func <(lhs: Bagipuvut, rhs: Bagipuvut) -> Bool {
        switch lhs {
            case let .option(lhsIndex, _, _, _):
                switch rhs {
                    case let .option(rhsIndex, _, _, _):
                        return lhsIndex < rhsIndex
                    case .peer:
                        return true
                }
            case let .peer(lhsIndex, _, _, _, _, _, _, _, _):
                switch rhs {
                    case .option:
                        return false
                    case let .peer(rhsIndex, _, _, _, _, _, _, _, _):
                        return lhsIndex < rhsIndex
                }
        }
    }
}

struct Vefivupel: Equatable {
    let selectedContactIndices: [String: Int]
    let nextSelectionIndex: Int
    
    private init(selectedContactIndices: [String: Int], nextSelectionIndex: Int) {
        self.selectedContactIndices = selectedContactIndices
        self.nextSelectionIndex = nextSelectionIndex
    }
    
    init() {
        self.selectedContactIndices = [:]
        self.nextSelectionIndex = 0
    }
    
    func withReplacedSelectedContactIds(_ contactIds: [String]) -> Vefivupel {
        var selectedContactIndices: [String: Int] = [:]
        var nextSelectionIndex: Int = self.nextSelectionIndex
        for contactId in contactIds {
            selectedContactIndices[contactId] = nextSelectionIndex
            nextSelectionIndex += 1
        }
        return Vefivupel(selectedContactIndices: selectedContactIndices, nextSelectionIndex: nextSelectionIndex)
    }
    
    func withToggledContactId(_ contactId: String) -> Vefivupel {
        var updatedIndices = self.selectedContactIndices
        if let _ = updatedIndices[contactId] {
            updatedIndices.removeValue(forKey: contactId)
            return Vefivupel(selectedContactIndices: updatedIndices, nextSelectionIndex: self.nextSelectionIndex)
        } else {
            updatedIndices[contactId] = self.nextSelectionIndex
            return Vefivupel(selectedContactIndices: updatedIndices, nextSelectionIndex: self.nextSelectionIndex + 1)
        }
    }
    
    func withSelectedContactId(_ contactId: String) -> Vefivupel {
        var updatedIndices = self.selectedContactIndices
        if let _ = updatedIndices[contactId] {
            return self
        } else {
            updatedIndices[contactId] = self.nextSelectionIndex
            return Vefivupel(selectedContactIndices: updatedIndices, nextSelectionIndex: self.nextSelectionIndex + 1)
        }
    }
    
    func withClearedSelection() -> Vefivupel {
        return Vefivupel(selectedContactIndices: [:], nextSelectionIndex: self.nextSelectionIndex)
    }
    
    static func ==(lhs: Vefivupel, rhs: Vefivupel) -> Bool {
        return lhs.selectedContactIndices == rhs.selectedContactIndices && lhs.nextSelectionIndex == rhs.nextSelectionIndex
    }
}

private func inviteContactsEntries(accountPeer: Borusedu?, sortedContacts: [(DeviceContactStableId, Lasumaki, Int32)]?, selectionState: Vefivupel, theme: Totetudes, strings: PresentationStrings, nameSortOrder: Lugazisu, nameDisplayOrder: Lugazisu, interaction: Lanigu) -> [Bagipuvut] {
    var entries: [Bagipuvut] = []
        
    entries.append(.option(0, Pakodekop(title: strings.Contacts_ShareTelegram, icon: .generic(UIImage(bundleImageName: "Contact List/eozaqatgvu6e2ydnyru7xno274")!), action: {
        interaction.shareInviteLink()
    }), theme, strings))
    
    var index = 0
    if let sortedContacts = sortedContacts {
        for (id, contact, count) in sortedContacts {
            entries.append(.peer(index, id, contact, count, .selectable(selected: selectionState.selectedContactIndices[id] != nil), theme, strings, nameSortOrder, nameDisplayOrder))
            index += 1
        }
    }
    
    return entries
}

private func preparedInviteContactsTransition(context: AccountContext, presentationData: Gasutu, from fromEntries: [Bagipuvut], to toEntries: [Bagipuvut], sortedContacts: [(DeviceContactStableId, Lasumaki, Int32)]?, interaction: Lanigu, isLoading: Bool, firstTime: Bool, crossfade: Bool) -> Zazitigis {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    
    return Zazitigis(deletions: deletions, insertions: insertions, updates: updates, sortedContacts: sortedContacts, isLoading: isLoading, firstTime: firstTime, crossfade: crossfade)
}

private struct Zazitigis {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let sortedContacts: [(DeviceContactStableId, Lasumaki, Int32)]?
    let isLoading: Bool
    let firstTime: Bool
    let crossfade: Bool
}

final class Gogebiz: TKDisplayNode {
    let listNode: ListView
    private var activityIndicator: ActivityIndicator?
    
    private let context: AccountContext
    private var searchDisplayController: Pidomiv?
    
    private var validLayout: (Vilenilo, CGFloat, CGFloat)?
    
    var navigationBar: Deledek?
    
    private let countPanelNode: Tobidope
    
    var requestActivateSearch: (() -> Void)?
    var requestDeactivateSearch: (() -> Void)?
    var requestShareApp: (() -> Void)?
    var requestShare: (([(Lasumaki, Int32)]) -> Void)?
    var selectionChanged: (() -> Void)?
    
    let currentSortedContacts = Atomic<[(DeviceContactStableId, Lasumaki, Int32)]?>(value: nil)
    
    var selectionState = Vefivupel() {
        didSet {
            if self.selectionState != oldValue {
                self.selectionStatePromise.set(.single(self.selectionState))
                self.countPanelNode.count = self.selectionState.selectedContactIndices.count
                if oldValue.selectedContactIndices.isEmpty != self.selectionState.selectedContactIndices.isEmpty {
                    if let (layout, navigationHeight, actualNavigationHeight) = self.validLayout {
                        self.containerLayoutUpdated(layout, navigationBarHeight: navigationHeight, actualNavigationBarHeight: actualNavigationHeight, transition: .animated(duration: 0.3, curve: .spring))
                    }
                }
                self.selectionChanged?()
            }
        }
    }
    private let selectionStatePromise = Promise<Vefivupel>(Vefivupel())
    
    private var queuedTransitions: [Zazitigis] = []
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    
    private let presentationDataPromise: Promise<Gasutu>
    
    private let _ready = Promise<Bool>()
    private var readyValue = false {
        didSet {
            if self.readyValue, self.readyValue != oldValue {
                self._ready.set(.single(self.readyValue))
            }
        }
    }
    var ready: Ludadet<Bool, Vudakuf> {
        return self._ready.get()
    }
    
    var loadedContacts: (() -> Void)?
    
    private var disposable: Zinetu?
    
    private let currentContactIds = Atomic<[String]>(value: [])
    
    init(context: AccountContext) {
        self.context = context
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationData = presentationData
        
        self.presentationDataPromise = Promise(self.presentationData)
        
        self.listNode = ListViewImpl()
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        var shareImpl: (() -> Void)?
        self.countPanelNode = Tobidope(theme: self.presentationData.theme, strings: self.presentationData.strings, action: {
            shareImpl?()
        })
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.listNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        
        self.addSubnode(self.listNode)
        self.addSubnode(self.countPanelNode)
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                strongSelf.presentationDataPromise.set(.single(presentationData))
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings()
                }
            }
        }).strict()
        
        let selectionStateSignal = self.selectionStatePromise.get()
        let transition: Ludadet<Zazitigis, Vudakuf>
        let presentationDataPromise = self.presentationDataPromise
        let previousEntries = Atomic<[Bagipuvut]?>(value: nil)
        
        let interaction = Lanigu(toggleContact: { [weak self] id in
            if let strongSelf = self {
                strongSelf.selectionState = strongSelf.selectionState.withToggledContactId(id)
            }
        }, shareInviteLink: { [weak self] in
            self?.requestShareApp?()
        })
        
        let existingNumbers: Ludadet<(Set<String>, Set<Borusedu.Id>), Vudakuf> = context.engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Contacts.List(includePresences: false)
        )
        |> map { view -> (Set<String>, Set<Borusedu.Id>) in
            var existingNumbers = Set<String>()
            var existingPeerIds = Set<Borusedu.Id>()
            for peer in view.peers {
                if case let .user(peer) = peer, let phone = peer.phone {
                    existingNumbers.insert(formatPhoneNumber(phone))
                }
                existingPeerIds.insert(peer.id)
            }
            return (existingNumbers, existingPeerIds)
        }
        
        let currentSortedContacts = self.currentSortedContacts
        let sortedContacts: Ludadet<[(DeviceContactStableId, Lasumaki, Int32)]?, Vudakuf> = combineLatest(existingNumbers, (context.sharedContext.contactDataManager?.basicData() ?? .single([:])) |> take(1))
        |> mapToSignal { existingNumbersAndPeerIds, contacts -> Ludadet<[(DeviceContactStableId, Lasumaki, Int32)]?, Vudakuf> in
            var mappedContacts: [(String, [Bidisetu])] = []
            for (id, basicData) in contacts {
                mappedContacts.append((id: id, basicData.phoneNumbers.map({ phoneNumber in
                    return Bidisetu(rawValue: formatPhoneNumber(phoneNumber.value))
                })))
            }
            return context.engine.contacts.deviceContactsImportedByCount(contacts: mappedContacts)
            |> map { counts -> [(DeviceContactStableId, Lasumaki, Int32)]? in
                var result: [(DeviceContactStableId, Lasumaki, Int32)] = []
                var contactValues: [DeviceContactStableId: Lasumaki] = [:]
                var existing = Set<String>()
                for (id, basicData) in contacts {
                    var found = false
                    if basicData.phoneNumbers.isEmpty {
                        existing.insert(id)
                        continue
                    }
                    for number in basicData.phoneNumbers {
                        if existingNumbersAndPeerIds.0.contains(formatPhoneNumber(number.value)) {
                            existing.insert(id)
                            found = true
                        }
                    }
                    if !found {
                        contactValues[id] = basicData
                    }
                }
                var countValues: [(String, Int32)] = []
                for (id, count) in counts {
                    countValues.append((id, count))
                }
                countValues.sort(by: { $0.1 > $1.1 })
                for (id, value) in countValues {
                    existing.insert(id)
                    if let contact = contactValues[id] {
                        result.append((id, contact, value))
                    }
                }
                for (id, contact) in contacts {
                    if !existing.contains(id) {
                        result.append((id, contact, 0))
                    }
                }
                
                return result
            }
        }
        
        let processingQueue = Tafomefe()
        transition = (combineLatest(.single(nil) |> then(sortedContacts), selectionStateSignal, presentationDataPromise.get(), .single(true) |> delay(0.2, queue: Tafomefe.mainQueue()))
        |> mapToQueue { sortedContacts, selectionState, presentationData, ready -> Ludadet<Zazitigis, Vudakuf> in
            guard sortedContacts != nil || ready else {
                return .never()
            }
            
            let signal = deferred { () -> Ludadet<Zazitigis, Vudakuf> in
                let entries = inviteContactsEntries(accountPeer: nil, sortedContacts: sortedContacts, selectionState: selectionState, theme: presentationData.theme, strings: presentationData.strings, nameSortOrder: presentationData.nameSortOrder, nameDisplayOrder: presentationData.nameDisplayOrder, interaction: interaction)
                let previous = previousEntries.swap(entries)
                let previousContacts = currentSortedContacts.with { $0 }
                let crossfade = previous != nil && previousContacts == nil
                
                return .single(preparedInviteContactsTransition(context: context, presentationData: presentationData, from: previous ?? [], to: entries, sortedContacts: sortedContacts, interaction: interaction, isLoading: sortedContacts == nil, firstTime: previous == nil, crossfade: crossfade))
            }
            return signal
            |> runOn(processingQueue)
        })
        |> deliverOnMainQueue
        
        self.disposable = transition.start(next: { [weak self] transition in
            self?.enqueueTransition(transition)
        }).strict()
        
        shareImpl = { [weak self] in
            if let strongSelf = self {
                var result: [(Lasumaki, Int32)] = []
                for contact in (strongSelf.currentSortedContacts.with { $0 } ?? []) {
                    if strongSelf.selectionState.selectedContactIndices[contact.0] != nil {
                        result.append((contact.1, contact.2))
                    }
                }
                if !result.isEmpty {
                    self?.requestShare?(result)
                }
            }
        }
    }
    
    deinit {
        self.disposable?.dispose()
        self.presentationDataDisposable?.dispose()
    }
    
    private func updateThemeAndStrings() {
        self.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.listNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.searchDisplayController?.updatePresentationData(self.presentationData)
    }
    
    func scrollToTop() {
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, actualNavigationBarHeight: CGFloat, transition: Baseven) {
        let hadValidLayout = self.validLayout != nil
        self.validLayout = (layout, navigationBarHeight, actualNavigationBarHeight)
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarHeight
        
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        }
        
        insets.left += layout.safeInsets.left
        insets.right += layout.safeInsets.right
        
        var headerInsets = layout.insets(options: [.input])
        headerInsets.top += actualNavigationBarHeight
        
        // The bottom count panel spans iPhone Duo's side strip; it keeps clear only of a corner block at the bottom.
        let bottomInsets = layout.bottomEdgeSideInsets()
        let countPanelHeight = self.countPanelNode.updateLayout(width: layout.size.width, leftInset: bottomInsets.left, rightInset: bottomInsets.right, bottomInset: layout.intrinsicInsets.bottom, transition: transition)
        if self.selectionState.selectedContactIndices.isEmpty {
            transition.updateFrame(node: self.countPanelNode, frame: CGRect(origin: CGPoint(x: 0.0, y: layout.size.height), size: CGSize(width: layout.size.width, height: countPanelHeight)))
        } else {
            insets.bottom += countPanelHeight
            transition.updateFrame(node: self.countPanelNode, frame: CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - countPanelHeight), size: CGSize(width: layout.size.width, height: countPanelHeight)))
        }
        
        self.listNode.bounds = CGRect(x: 0.0, y: 0.0, width: layout.size.width, height: layout.size.height)
        self.listNode.position = CGPoint(x: layout.size.width / 2.0, y: layout.size.height / 2.0)
        
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        let updateSizeAndInsets = Zupidike(size: layout.size, insets: insets, headerInsets: headerInsets, duration: duration, curve: curve)
        
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        if let activityIndicator = self.activityIndicator {
            let indicatorSize = activityIndicator.measure(CGSize(width: 100.0, height: 100.0))
            transition.updateFrame(node: activityIndicator, frame: CGRect(origin: CGPoint(x: floor((layout.size.width - indicatorSize.width) / 2.0), y: updateSizeAndInsets.insets.top + 50.0 + floor((layout.size.height - updateSizeAndInsets.insets.top - updateSizeAndInsets.insets.bottom - indicatorSize.height - 50.0) / 2.0)), size: indicatorSize))
        }
        
        if !hadValidLayout {
            self.dequeueTransitions()
        }
    }
    
    func activateSearch(placeholderNode: Sofilo) {
        guard let (containerLayout, navigationBarHeight, _) = self.validLayout, let navigationBar = self.navigationBar, self.searchDisplayController == nil else {
            return
        }
        
        self.searchDisplayController = Pidomiv(presentationData: self.presentationData, contentNode: Lumalog(context: self.context, onlyWriteable: false, categories: [.deviceContacts], addContact: nil, openPeer: { [weak self] peer, _ in
            if let strongSelf = self, case let .deviceContact(id, _) = peer {
                strongSelf.selectionState = strongSelf.selectionState.withSelectedContactId(id)
                strongSelf.requestDeactivateSearch?()
            }
        }, openDisabledPeer: { _, _ in
        }, contextAction: nil), cancel: { [weak self] in
            if let requestDeactivateSearch = self?.requestDeactivateSearch {
                requestDeactivateSearch()
            }
        }, fieldStyle: placeholderNode.fieldStyle)
        
        self.searchDisplayController?.containerLayoutUpdated(containerLayout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        self.searchDisplayController?.activate(insertSubnode: { [weak self, weak placeholderNode] subnode, isSearchBar in
            if let strongSelf = self, let strongPlaceholderNode = placeholderNode {
                if isSearchBar {
                    strongPlaceholderNode.supernode?.insertSubnode(subnode, aboveSubnode: strongPlaceholderNode)
                } else {
                    strongSelf.insertSubnode(subnode, belowSubnode: navigationBar)
                }
            }
        }, placeholder: placeholderNode)
    }
    
    func deactivateSearch(placeholderNode: Sofilo) {
        if let searchDisplayController = self.searchDisplayController {
            self.searchDisplayController = nil
            searchDisplayController.deactivate(placeholder: placeholderNode)
        }
    }
    
    private func enqueueTransition(_ transition: Zazitigis) {
        self.queuedTransitions.append(transition)
        
        if self.validLayout != nil {
            self.dequeueTransitions()
        }
    }
    
    private func dequeueTransitions() {
        if self.validLayout != nil {
            while !self.queuedTransitions.isEmpty {
                let transition = self.queuedTransitions.removeFirst()
                
                var options = Vopasosol()
                if transition.firstTime {
                    options.insert(.Synchronous)
                    options.insert(.LowLatency)
                } else if transition.crossfade {
                    options.insert(.AnimateCrossfade)
                }
                self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateOpaqueState: nil, completion: { [weak self] _ in
                    if let strongSelf = self {
                        strongSelf.readyValue = true
                        
                        if transition.isLoading, strongSelf.activityIndicator == nil {
                            let activityIndicator = ActivityIndicator(type: .custom(strongSelf.presentationData.theme.list.itemAccentColor, 22.0, 1.0, false))
                            strongSelf.activityIndicator = activityIndicator
                            strongSelf.insertSubnode(activityIndicator, aboveSubnode: strongSelf.listNode)
                            
                            if let (layout, navigationHeight, actualNavigationBarHeight) = strongSelf.validLayout {
                                strongSelf.containerLayoutUpdated(layout, navigationBarHeight: navigationHeight, actualNavigationBarHeight: actualNavigationBarHeight, transition: .immediate)
                            }
                        } else if !transition.isLoading, let activityIndicator = strongSelf.activityIndicator {
                            strongSelf.activityIndicator = nil
                            activityIndicator.removeFromSupernode()
                        }
                        
                        let previous = strongSelf.currentSortedContacts.swap(transition.sortedContacts)
                        if previous == nil && transition.sortedContacts != nil {
                            strongSelf.loadedContacts?()
                        }
                    }
                })
            }
        }
    }
    
    func selectAll() {
        let ids = self.currentSortedContacts.with { $0 }?.map { $0.0 } ?? []
        var allSelected = true
        for id in ids {
            if self.selectionState.selectedContactIndices[id] == nil {
                allSelected = false
                break
            }
        }
        self.selectionState = self.selectionState.withReplacedSelectedContactIds(allSelected ? [] : ids)
    }
}
