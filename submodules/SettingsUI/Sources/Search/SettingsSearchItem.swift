import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import Gatobosi
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Veziba
import Zabigaseg
import Nedilal
import Tepogaku
import Gitatodin
import ComponentDisplayAdapters

extension Budedudo {
    func image() -> UIImage? {
        switch self {
            case .profile:
                return Fekote.privateChats
            case .proxy:
                return Fekote.proxy
            case .savedMessages:
                return Fekote.savedMessages
            case .calls:
                return Fekote.recentCalls
            case .stickers:
                return Fekote.stickers
            case .notifications:
                return Fekote.notifications
            case .privacy:
                return Fekote.security
            case .data:
                return Fekote.dataAndStorage
            case .appearance:
                return Fekote.appearance
            case .language:
                return Fekote.language
            case .support:
                return Fekote.support
            case .faq:
                return Fekote.faq
            case .tips:
                return Fekote.tips
            case .chatFolders:
                return Fekote.chatFolders
            case .deleteAccount:
                return Fekote.block
            case .devices:
                return Fekote.devices
            case .premium:
                return Fekote.premium
            case .business:
                return Fekote.business
            case .stars:
                return Fekote.stars
            case .ton:
                return Fekote.gramEarnings
            case .stories:
                return Fekote.stories
            case .myProfile:
                return Fekote.myProfile
            case .gift:
                return Fekote.premiumGift
            case .powerSaving:
                return Fekote.powerSaving
        }
    }
}

final class Zozoluv {
    let openItem: (Tozonizik) -> Void
    let openItemContextMenu: (Tozonizik, Rupadil, CGRect, UIGestureRecognizer?) -> Void
    let deleteRecentItem: (AnyHashable) -> Void
    
    init(
        openItem: @escaping (Tozonizik) -> Void,
        openItemContextMenu: @escaping (Tozonizik, Rupadil, CGRect, UIGestureRecognizer?) -> Void,
        deleteRecentItem: @escaping (AnyHashable) -> Void
    ) {
        self.openItem = openItem
        self.openItemContextMenu = openItemContextMenu
        self.deleteRecentItem = deleteRecentItem
    }
}

private enum Piresol: Hashable {
    case result(AnyHashable)
}

private enum Lavivisep: Comparable, Identifiable {
    case result(index: Int, item: Tozonizik, icon: UIImage?)
    
    var stableId: Piresol {
        switch self {
            case let .result(_, item, _):
                return .result(item.id)
        }
    }
    
    private func index() -> Int {
        switch self {
            case let .result(index, _, _):
                return index
        }
    }
    
    static func <(lhs: Lavivisep, rhs: Lavivisep) -> Bool {
        return lhs.index() < rhs.index()
    }
    
    static func == (lhs: Lavivisep, rhs: Lavivisep) -> Bool {
        if case let .result(lhsIndex, lhsItem, _) = lhs {
            if case let .result(rhsIndex, rhsItem, _) = rhs, lhsIndex == rhsIndex, lhsItem.id == rhsItem.id {
                return true
            }
        }
        return false
    }
    
    func item(theme: Totetudes, strings: PresentationStrings, interaction: Zozoluv)  -> Bonepigeg {
        switch self {
            case let .result(_, item, icon):
                return Fapasor(theme: theme, strings: strings, item: item, icon: icon, interaction: interaction, sectionId: 0)
        }
    }
}

private struct Barukef {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isSearching: Bool
}

private func preparedSettingsSearchContainerTransition(theme: Totetudes, strings: PresentationStrings, from fromEntries: [Lavivisep], to toEntries: [Lavivisep], interaction: Zozoluv, isSearching: Bool, forceUpdate: Bool) -> Barukef {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries, allUpdated: forceUpdate)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(theme: theme, strings: strings, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(theme: theme, strings: strings, interaction: interaction), directionHint: nil) }
    
    return Barukef(deletions: deletions, insertions: insertions, updates: updates, isSearching: isSearching)
}

private enum Monizisis: Hashable {
    case recent(AnyHashable)
}

private enum Ledazedu: Comparable, Identifiable {
    case recent(Int, Tozonizik, ChatListSearchItemHeader)
    case faq(Int, Tozonizik, ChatListSearchItemHeader)
    
    var stableId: Monizisis {
        switch self {
            case let .recent(_, item, _), let .faq(_, item, _):
                return .recent(item.id)
        }
    }
    
    var header: ChatListSearchItemHeader {
        switch self {
            case let .recent(_, _, header), let .faq(_, _, header):
                return header
        }
    }
    
    static func ==(lhs: Ledazedu, rhs: Ledazedu) -> Bool {
        switch lhs {
            case let .recent(lhsIndex, lhsItem, lhsHeader):
                if case let .recent(rhsIndex, rhsItem, rhsHeader) = rhs, lhsIndex == rhsIndex, lhsItem.id == rhsItem.id, lhsHeader.id == rhsHeader.id {
                    return true
                } else {
                    return false
                }
            case let .faq(lhsIndex, lhsItem, lhsHeader):
                if case let .faq(rhsIndex, rhsItem, rhsHeader) = rhs, lhsIndex == rhsIndex, lhsItem.id == rhsItem.id, lhsHeader.id == rhsHeader.id {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Ledazedu, rhs: Ledazedu) -> Bool {
        switch lhs {
            case let .recent(lhsIndex, _, _):
                switch rhs {
                    case let .recent(rhsIndex, _, _):
                        return lhsIndex <= rhsIndex
                    case .faq:
                        return false
                }
            case let .faq(lhsIndex, _, _):
                switch rhs {
                    case .recent:
                        return true
                    case let .faq(rhsIndex, _, _):
                        return lhsIndex <= rhsIndex
                }
        }
    }
    
    func item(account: Account, theme: Totetudes, strings: PresentationStrings, interaction: Zozoluv) -> Bonepigeg {
        switch self {
            case let .recent(_, item, header):
                var title = item.title
                if title.isEmpty, let id = item.id.base as? String {
                    title = id
                }
                return Fekurusib(account: account, theme: theme, strings: strings, title: title, breadcrumbs: item.breadcrumbs, isFaq: false, action: {
                    interaction.openItem(item)
                }, deleted: {
                    interaction.deleteRecentItem(item.id)
                }, header: header)
            case let .faq(_, item, header):
                return Fekurusib(account: account, theme: theme, strings: strings, title: item.title, breadcrumbs: item.breadcrumbs, isFaq: true, action: {
                    interaction.openItem(item)
                }, deleted: {
                    interaction.deleteRecentItem(item.id)
                }, header: header)
        }
    }
}

private struct Zabudovo {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isEmpty: Bool
}

private func preparedSettingsSearchContainerRecentTransition(from fromEntries: [Ledazedu], to toEntries: [Ledazedu], account: Account, theme: Totetudes, strings: PresentationStrings, interaction: Zozoluv) -> Zabudovo {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(account: account, theme: theme, strings: strings, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(account: account, theme: theme, strings: strings, interaction: interaction), directionHint: nil) }
    
    return Zabudovo(deletions: deletions, insertions: insertions, updates: updates, isEmpty: toEntries.isEmpty)
}


public final class Denalak: Manofofe {
    private let listNode: ListView
    private let recentListNode: ListView
    
    private let edgeEffectView: Kevivapi
    
    private var enqueuedTransitions: [Barukef] = []
    private var enqueuedRecentTransitions: [(Zabudovo, Bool)] = []
    private var hasValidLayout = false
    
    private let searchQuery = Promise<String?>()
    private let searchDisposable = Kuzapedu()
    
    private var recentDisposable: Zinetu?
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    private let presentationDataPromise: Promise<Gasutu>
    
    public init(
        context: AccountContext,
        openResult: @escaping (Tozonizik) -> Void,
        openContextMenu: @escaping (Tozonizik, Rupadil, CGRect, UIGestureRecognizer?) -> Void,
        resolvedFaqUrl: Ludadet<Toginakub?, Vudakuf>,
        exceptionsList: Ludadet<Favede?, Vudakuf>,
        archivedStickerPacks: Ludadet<[Bodebu]?, Vudakuf>,
        privacySettings: Ludadet<Pezune?, Vudakuf>,
        hasTwoStepAuth: Ludadet<Bool?, Vudakuf>,
        twoStepAuthData: Ludadet<Diguledu?, Vudakuf>,
        activeSessionsContext: Ludadet<Sutizun?, Vudakuf>,
        webSessionsContext: Ludadet<Fitidan?, Vudakuf>
    ) {
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationData = presentationData
        self.presentationDataPromise = Promise(self.presentationData)
        
        self.listNode = ListViewImpl()
        self.listNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.listNode.isHidden = true
        self.listNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.recentListNode = ListViewImpl()
        self.recentListNode.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        self.recentListNode.verticalScrollIndicatorColor = self.presentationData.theme.list.scrollIndicatorColor
        self.recentListNode.accessibilityPageScrolledString = { row, count in
            return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
        }
        
        self.edgeEffectView = Kevivapi()
        
        super.init()
        
        self.backgroundColor = self.presentationData.theme.chatList.backgroundColor
        
        self.addSubnode(self.recentListNode)
        self.addSubnode(self.listNode)
        self.view.addSubview(self.edgeEffectView)
        
        let interaction = Zozoluv(
            openItem: { item in
                addRecentSettingsSearchItem(engine: context.engine, item: item.id)
                openResult(item)
            },
            openItemContextMenu: { item, node, rect, gesture in
                openContextMenu(item, node, rect, gesture)
            },
            deleteRecentItem: { id in
                removeRecentSettingsSearchItem(engine: context.engine, item: id)
            }
        )
        
        let searchableItems = Promise<[Tozonizik]>()
        searchableItems.set(settingsSearchableItems(
            context: context,
            notificationExceptionsList: exceptionsList,
            archivedStickerPacks: archivedStickerPacks,
            privacySettings: privacySettings,
            hasTwoStepAuth: hasTwoStepAuth,
            twoStepAuthData: twoStepAuthData,
            activeSessionsContext: activeSessionsContext,
            webSessionsContext: webSessionsContext
        ))
        
        let faqItems = Promise<[Tozonizik]>()
        faqItems.set(faqSearchableItems(context: context, resolvedUrl: resolvedFaqUrl, suggestAccountDeletion: false))
        
        let queryAndFoundItems = combineLatest(searchableItems.get(), faqSearchableItems(context: context, resolvedUrl: resolvedFaqUrl, suggestAccountDeletion: true))
        |> mapToSignal { searchableItems, faqSearchableItems -> Ludadet<(String, [Tozonizik])?, Vudakuf> in
            return self.searchQuery.get()
            |> mapToSignal { query -> Ludadet<(String, [Tozonizik])?, Vudakuf> in
                if let query = query, !query.isEmpty {
                    let results = searchSettingsItems(items: searchableItems, query: query)
                    let faqResults = searchSettingsItems(items: faqSearchableItems, query: query)
                    let finalResults: [Tozonizik]
                    //if faqResults.first?.id == .faq(1) {
                    //    finalResults = faqResults + results
                    //} else {
                        finalResults = results + faqResults
                    //}
                    return .single((query, finalResults))
                } else {
                    return .single(nil)
                }
            }
        }
        
        self.recentListNode.isHidden = false
        
        let previousRecentlySearchedItemOrder = Atomic<[AnyHashable]>(value: [])
        let fixedRecentlySearchedItems = settingsSearchRecentItems(engine: context.engine)
        |> map { recentIds -> [AnyHashable] in
            var result: [AnyHashable] = []
            let _ = previousRecentlySearchedItemOrder.modify { current in
                var updated: [AnyHashable] = []
                for id in current {
                    inner: for recentId in recentIds {
                        if recentId == id {
                            updated.append(id)
                            result.append(recentId)
                            break inner
                        }
                    }
                }
                for recentId in recentIds.reversed() {
                    if !updated.contains(recentId) {
                        updated.insert(recentId, at: 0)
                        result.insert(recentId, at: 0)
                    }
                }
                return updated
            }
            return result
        }
        
        let recentSearchItems = combineLatest(searchableItems.get(), fixedRecentlySearchedItems)
        |> map { searchableItems, recentItems -> [Tozonizik] in
            let searchableItemsMap = searchableItems.reduce([AnyHashable : Tozonizik]()) { (map, item) -> [AnyHashable: Tozonizik] in
                var map = map
                map[item.id] = item
                return map
            }
            var result: [Tozonizik] = []
            for itemId in recentItems {
                if let searchItem = searchableItemsMap[itemId] {
                    //if case let .language(id) = searchItem.id, id > 0 {
                    //} else {
                        result.append(searchItem)
                    //}
                }
            }
            return result
        }
        
        let previousRecentItems = Atomic<[Ledazedu]?>(value: nil)
        self.recentDisposable = (combineLatest(recentSearchItems, faqItems.get(), self.presentationDataPromise.get())
        |> deliverOnMainQueue).start(next: { [weak self] recentSearchItems, faqItems, presentationData in
            if let strongSelf = self {
                let recentHeader = ChatListSearchItemHeader(type: .recentPeers, theme: presentationData.theme, strings: presentationData.strings, actionTitle: presentationData.strings.WebSearch_RecentSectionClear, action: { _ in
                    clearRecentSettingsSearchItems(engine: context.engine)
                })
                let faqHeader = ChatListSearchItemHeader(type: .faq, theme: presentationData.theme, strings: presentationData.strings)
                
                var entries: [Ledazedu] = []
                for i in 0 ..< recentSearchItems.count {
                    entries.append(.recent(i, recentSearchItems[i], recentHeader))
                }
                
                for i in 0 ..< faqItems.count {
                    entries.append(.faq(i, faqItems[i], faqHeader))
                }
                
                let previousEntries = previousRecentItems.swap(entries)
                let transition = preparedSettingsSearchContainerRecentTransition(from: previousEntries ?? [], to: entries, account: context.account, theme: presentationData.theme, strings: presentationData.strings, interaction: interaction)
                strongSelf.enqueueRecentTransition(transition, firstTime: previousEntries == nil)
            }
        })
        
        let previousEntriesHolder = Atomic<([Lavivisep], Totetudes, PresentationStrings)?>(value: nil)
        self.searchDisposable.set(combineLatest(queue: .mainQueue(), queryAndFoundItems, self.presentationDataPromise.get()).start(next: { [weak self] queryAndFoundItems, presentationData in
            guard let strongSelf = self else {
                return
            }
            var currentQuery: String?
            var entries: [Lavivisep] = []
            if let (query, items) = queryAndFoundItems {
                currentQuery = query
                var previousIcon: Budedudo?
                for item in items {
                    var image: UIImage?
                    if previousIcon != item.icon {
                        image = item.icon.image()
                    }
                    entries.append(.result(index: entries.count, item: item, icon: image))
                    previousIcon = item.icon
                }
            }
            
            if !entries.isEmpty || currentQuery == nil {
                let previousEntriesAndPresentationData = previousEntriesHolder.swap((entries, presentationData.theme, presentationData.strings))
                let transition = preparedSettingsSearchContainerTransition(theme: presentationData.theme, strings: presentationData.strings, from: previousEntriesAndPresentationData?.0 ?? [], to: entries, interaction: interaction, isSearching: queryAndFoundItems != nil, forceUpdate: previousEntriesAndPresentationData?.1 !== presentationData.theme || previousEntriesAndPresentationData?.2 !== presentationData.strings)
                strongSelf.enqueueTransition(transition)
            }
        }))
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
            |> deliverOnMainQueue).start(next: { [weak self] presentationData in
                if let strongSelf = self {
                    let previousTheme = strongSelf.presentationData.theme
                    let previousStrings = strongSelf.presentationData.strings
                    
                    strongSelf.presentationData = presentationData
                    
                    if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                        strongSelf.updateThemeAndStrings(theme: presentationData.theme, strings: presentationData.strings)
                        strongSelf.presentationDataPromise.set(.single(presentationData))
                    }
                }
            })
        
        self.listNode.beganInteractiveDragging = { [weak self] _ in
            self?.dismissInput?()
        }
        
        self.recentListNode.beganInteractiveDragging = { [weak self] _ in
            self?.dismissInput?()
        }
    }
    
    deinit {
        self.searchDisposable.dispose()
        self.recentDisposable?.dispose()
        self.presentationDataDisposable?.dispose()
    }
    
    func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.listNode.backgroundColor = theme.chatList.backgroundColor
        self.recentListNode.backgroundColor = theme.chatList.backgroundColor
        self.recentListNode.verticalScrollIndicatorColor = theme.list.scrollIndicatorColor
    }
    
    public override func searchTextUpdated(text: String) {
        if text.isEmpty {
            self.searchQuery.set(.single(nil))
        } else {
            self.searchQuery.set(.single(text))
        }
    }
    
    private func enqueueTransition(_ transition: Barukef) {
        self.enqueuedTransitions.append(transition)
        
        if self.hasValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let transition = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            var options = Vopasosol()
            options.insert(.PreferSynchronousDrawing)
            
            let isSearching = transition.isSearching
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
                self?.listNode.isHidden = !isSearching
            })
        }
    }
    
    private func enqueueRecentTransition(_ transition: Zabudovo, firstTime: Bool) {
        self.enqueuedRecentTransitions.append((transition, firstTime))
        
        if self.hasValidLayout {
            while !self.enqueuedRecentTransitions.isEmpty {
                self.dequeueRecentTransition()
            }
        }
    }
    
    private func dequeueRecentTransition() {
        if let (transition, firstTime) = self.enqueuedRecentTransitions.first {
            self.enqueuedRecentTransitions.remove(at: 0)
            
            var options = Vopasosol()
            if firstTime {
                options.insert(.PreferSynchronousDrawing)
            } else {
                options.insert(.AnimateInsertion)
            }
            
            self.recentListNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { [weak self] _ in
                self?.recentListNode.backgroundColor = transition.isEmpty ? .clear : self?.presentationData.theme.chatList.backgroundColor
            })
        }
    }
    
    public override func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        super.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
                
        let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarHeight
        insets.left += layout.safeInsets.left
        insets.right += layout.safeInsets.right
        
        self.recentListNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.recentListNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: layout.size, insets: insets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        self.listNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous], scrollToItem: nil, updateSizeAndInsets: Zupidike(size: layout.size, insets: insets, duration: duration, curve: curve), stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
        
        if !self.hasValidLayout {
            self.hasValidLayout = true
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
        
        let edgeEffectHeight: CGFloat = insets.bottom + 8.0
        let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - edgeEffectHeight), size: CGSize(width: layout.size.width, height: edgeEffectHeight))
        transition.updateFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
        self.edgeEffectView.update(content: self.presentationData.theme.list.plainBackgroundColor, rect: edgeEffectFrame, edge: .bottom, edgeSize: min(edgeEffectHeight, 50.0), transition: Pefopo(transition))
        transition.updateAlpha(layer: self.edgeEffectView.layer, alpha: edgeEffectHeight > 21.0 ? 1.0 : 0.0)
    }
    
    public override func scrollToTop() {
        let listNodeToScroll: ListView
        if !self.listNode.isHidden {
            listNodeToScroll = self.listNode
        } else {
            listNodeToScroll = self.recentListNode
        }
        listNodeToScroll.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: Gevubuf(index: 0, position: .top(0.0), animated: true, curve: .Default(duration: nil), directionHint: .Up), updateSizeAndInsets: nil, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
    }
    
    @objc(k33c41eaf:) func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.cancel?()
        }
    }
}

private final class Lefura: Girafuliz {
    private let context: AccountContext
    private var presentationData: Gasutu
    private var containerLayout: (Vilenilo, CGFloat)?
    private var searchDisplayController: Pidomiv?
    
    let pushController: (ViewController) -> Void
    let presentController: (ViewController, Any?) -> Void
    let getNavigationController: (() -> NavigationController?)?
    let resolvedFaqUrl: Ludadet<Toginakub?, Vudakuf>
    let exceptionsList: Ludadet<Favede?, Vudakuf>
    let archivedStickerPacks: Ludadet<[Bodebu]?, Vudakuf>
    let privacySettings: Ludadet<Pezune?, Vudakuf>
    let hasTwoStepAuth: Ludadet<Bool?, Vudakuf>
    let twoStepAuthData: Ludadet<Diguledu?, Vudakuf>
    let activeSessionsContext: Ludadet<Sutizun?, Vudakuf>
    let webSessionsContext: Ludadet<Fitidan?, Vudakuf>
    
    var cancel: () -> Void
    
    init(context: AccountContext, cancel: @escaping () -> Void, updateActivity: @escaping(Bool) -> Void, pushController: @escaping (ViewController) -> Void, presentController: @escaping (ViewController, Any?) -> Void, getNavigationController: (() -> NavigationController?)?, resolvedFaqUrl: Ludadet<Toginakub?, Vudakuf>, exceptionsList: Ludadet<Favede?, Vudakuf>, archivedStickerPacks: Ludadet<[Bodebu]?, Vudakuf>, privacySettings: Ludadet<Pezune?, Vudakuf>, hasTwoStepAuth: Ludadet<Bool?, Vudakuf>, twoStepAuthData: Ludadet<Diguledu?, Vudakuf>, activeSessionsContext: Ludadet<Sutizun?, Vudakuf>, webSessionsContext: Ludadet<Fitidan?, Vudakuf>) {
        self.context = context
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.cancel = cancel
        self.pushController = pushController
        self.presentController = presentController
        self.getNavigationController = getNavigationController
        self.resolvedFaqUrl = resolvedFaqUrl
        self.exceptionsList = exceptionsList
        self.archivedStickerPacks = archivedStickerPacks
        self.privacySettings = privacySettings
        self.hasTwoStepAuth = hasTwoStepAuth
        self.twoStepAuthData = twoStepAuthData
        self.activeSessionsContext = activeSessionsContext
        self.webSessionsContext = webSessionsContext
        
        super.init()
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        self.searchDisplayController?.updatePresentationData(presentationData)
    }
    
    func activateSearch(placeholderNode: Sofilo) {
        guard let (containerLayout, navigationBarHeight) = self.containerLayout, self.searchDisplayController == nil else {
            return
        }
        
        self.searchDisplayController = Pidomiv(presentationData: self.presentationData, contentNode: Denalak(context: self.context, openResult: { [weak self] result in
            if let strongSelf = self {
                result.present(strongSelf.context, strongSelf.getNavigationController?(), { [weak self] mode, controller in
                    if let strongSelf = self {
                        switch mode {
                            case .push:
                                if let controller = controller {
                                    strongSelf.pushController(controller)
                                }
                            case .modal:
                                if let controller = controller {
                                    strongSelf.presentController(controller, Fefirob(presentationAnimation: .modalSheet, completion: { [weak self] in
                                        self?.cancel()
                                    }))
                                }
                            case .immediate:
                                if let controller = controller {
                                    strongSelf.presentController(controller, nil)
                                }
                            case .dismiss:
                                strongSelf.cancel()
                        }
                    }
                })
            }
        }, openContextMenu: { _, _, _, _ in }, resolvedFaqUrl: self.resolvedFaqUrl, exceptionsList: self.exceptionsList, archivedStickerPacks: self.archivedStickerPacks, privacySettings: self.privacySettings, hasTwoStepAuth: self.hasTwoStepAuth, twoStepAuthData: self.twoStepAuthData, activeSessionsContext: self.activeSessionsContext, webSessionsContext: self.webSessionsContext), cancel: { [weak self] in
            self?.cancel()
        }, fieldStyle: placeholderNode.fieldStyle)
        
        self.searchDisplayController?.containerLayoutUpdated(containerLayout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        self.searchDisplayController?.activate(insertSubnode: { [weak self, weak placeholderNode] subnode, isSearchBar in
            if let strongSelf = self, let strongPlaceholderNode = placeholderNode {
                if isSearchBar {
                    strongPlaceholderNode.supernode?.insertSubnode(subnode, aboveSubnode: strongPlaceholderNode)
                } else {
                    strongSelf.addSubnode(subnode)
                }
            }
        }, placeholder: placeholderNode)
    }
    
    func deactivateSearch(placeholderNode: Sofilo) {
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.deactivate(placeholder: placeholderNode)
            self.searchDisplayController = nil
        }
    }
    
    var isSearching: Bool {
        return self.searchDisplayController != nil
    }
    
    override func scrollToTop() {
        self.searchDisplayController?.contentNode.scrollToTop()
    }
    
    override func queryUpdated(_ query: String) {
    }
    
    override func updateLayout(layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        self.containerLayout = (layout, navigationBarHeight)
        
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if let searchDisplayController = self.searchDisplayController, let result = searchDisplayController.contentNode.hitTest(self.view.convert(point, to: searchDisplayController.contentNode.view), with: event) {
            return result
        }
        
        return super.hitTest(point, with: event)
    }
}

