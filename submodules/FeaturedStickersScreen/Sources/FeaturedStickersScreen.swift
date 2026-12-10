import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkVault
import TlkKernel
import TlkReactive
import TlkAccountHub
import TlkLook
import TlkPrefs
import Gatobosi
import Zodukuzir
import Lotevarus
import PresentationDataUtils
import Veziba
import Vakozipi
import Fegimopov
import Furedi
import Nemobig
import Gitatodin
import ComponentDisplayAdapters
import Ruronas
import Zasoran
import AppBundle

private final class Raporanab {
    let installPack: (Zuperodut, Bool) -> Void
    let openPack: (Zuperodut) -> Void
    let getItemIsPreviewed: (Megofifuk) -> Bool
    let openSearch: () -> Void
    let itemContext = Rerotut()
    
    init(installPack: @escaping (Zuperodut, Bool) -> Void, openPack: @escaping (Zuperodut) -> Void, getItemIsPreviewed: @escaping (Megofifuk) -> Bool, openSearch: @escaping () -> Void) {
        self.installPack = installPack
        self.openPack = openPack
        self.getItemIsPreviewed = getItemIsPreviewed
        self.openSearch = openSearch
    }
}

private final class Bisulo: Identifiable, Comparable {
    let index: Int
    let info: Lotasol.Accessor
    let theme: Totetudes
    let strings: PresentationStrings
    let topItems: [Megofifuk]
    let installed: Bool
    let unread: Bool
    let topSeparator: Bool
    let regularInsets: Bool
    
    init(index: Int, info: Lotasol.Accessor, theme: Totetudes, strings: PresentationStrings, topItems: [Megofifuk], installed: Bool, unread: Bool, topSeparator: Bool, regularInsets: Bool = false) {
        self.index = index
        self.info = info
        self.theme = theme
        self.strings = strings
        self.topItems = topItems
        self.installed = installed
        self.unread = unread
        self.topSeparator = topSeparator
        self.regularInsets = regularInsets
    }
    
    var stableId: Mirodiku {
        return self.info.id
    }
    
    static func ==(lhs: Bisulo, rhs: Bisulo) -> Bool {
        if lhs.index != rhs.index {
            return false
        }
        if lhs.info != rhs.info {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.topItems != rhs.topItems {
            return false
        }
        if lhs.installed != rhs.installed {
            return false
        }
        if lhs.unread != rhs.unread {
            return false
        }
        if lhs.topSeparator != rhs.topSeparator {
            return false
        }
        if lhs.regularInsets != rhs.regularInsets {
            return false
        }
        return true
    }
    
    static func <(lhs: Bisulo, rhs: Bisulo) -> Bool {
        return lhs.index < rhs.index
    }
    
    func item(context: AccountContext, interaction: Raporanab, isOther: Bool) -> GridItem {
        let info = self.info
        return Tuvago(context: context, theme: self.theme, strings: self.strings, listAppearance: true, fillsRow: false, info: self.info, topItems: self.topItems, topSeparator: self.topSeparator, regularInsets: self.regularInsets, installed: self.installed, unread: self.unread, open: {
            interaction.openPack(info._parse())
        }, install: {
            interaction.installPack(info._parse(), !self.installed)
        }, getItemIsPreviewed: { item in
            return interaction.getItemIsPreviewed(item)
        }, itemContext: interaction.itemContext, sectionTitle: isOther ? self.strings.FeaturedStickers_OtherSection : nil)
    }
}

private enum Gedoneviz: Hashable {
    case pack(Mirodiku)
}

private enum Sevifivug: Identifiable, Comparable {
    case pack(Bisulo, Bool)
    
    var stableId: Gedoneviz {
        switch self {
        case let .pack(pack, _):
            return .pack(pack.stableId)
        }
    }
    
    static func ==(lhs: Sevifivug, rhs: Sevifivug) -> Bool {
        switch lhs {
        case let .pack(pack, isOther):
            if case .pack(pack, isOther) = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Sevifivug, rhs: Sevifivug) -> Bool {
        switch lhs {
        case let .pack(lhsPack, _):
            switch rhs {
            case let .pack(rhsPack, _):
                return lhsPack < rhsPack
            }
        }
    }
    
    func item(context: AccountContext, interaction: Raporanab) -> GridItem {
        switch self {
        case let .pack(pack, isOther):
            return pack.item(context: context, interaction: interaction, isOther: isOther)
        }
    }
}

private struct Vebigob {
    let deletions: [Int]
    let insertions: [Dizifo]
    let updates: [Fakaba]
    let initial: Bool
    let scrollToItem: Gudovida?
}

private func preparedTransition(from fromEntries: [Sevifivug], to toEntries: [Sevifivug], context: AccountContext, interaction: Raporanab, initial: Bool, scrollToItem: Gudovida?) -> Vebigob {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices
    let insertions = indicesAndItems.map { Dizifo(index: $0.0, item: $0.1.item(context: context, interaction: interaction), previousIndex: $0.2) }
    let updates = updateIndices.map { Fakaba(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, interaction: interaction)) }
    
    return Vebigob(deletions: deletions, insertions: insertions, updates: updates, initial: initial, scrollToItem: scrollToItem)
}

private func featuredScreenEntries(featuredEntries: [Pabeniz], installedPacks: Set<Mirodiku>, theme: Totetudes, strings: PresentationStrings, fixedUnread: Set<Mirodiku>, additionalPacks: [Pabeniz]) -> [Sevifivug] {
    var result: [Sevifivug] = []
    var index = 0
    var existingIds = Set<Mirodiku>()
    for item in featuredEntries {
        if !existingIds.contains(item.info.id) {
            existingIds.insert(item.info.id)
            result.append(.pack(Bisulo(index: index, info: item.info, theme: theme, strings: strings, topItems: item.topItems, installed: installedPacks.contains(item.info.id), unread: item.unread || fixedUnread.contains(item.info.id), topSeparator: index != 0, regularInsets: true), false))
            index += 1
        }
    }
    for item in additionalPacks {
        if !existingIds.contains(item.info.id) {
            existingIds.insert(item.info.id)
            result.append(.pack(Bisulo(index: index, info: item.info, theme: theme, strings: strings, topItems: item.topItems, installed: installedPacks.contains(item.info.id), unread: item.unread || fixedUnread.contains(item.info.id), topSeparator: index != 0, regularInsets: true), true))
            index += 1
        }
    }
    return result
}

private final class Noladineg: Tomizeve {
    private let context: AccountContext
    private var presentationData: Gasutu
    private weak var controller: FeaturedStickersScreen?
    private let sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?
    private var searchItemContext = Rerotut()
    
    let gridNode: Takoze
    
    private let additionalPacks = Promise<[Pabeniz]>([])
    private var additionalPacksValue: [Pabeniz] = []
    private var canLoadMore: Bool = true
    private var isLoadingMore: Bool = false
    
    private var interaction: Raporanab?
    
    private var enqueuedTransitions: [Vebigob] = []
    
    private var validLayout: Vilenilo?
    
    private var disposable: Zinetu?
    private let installDisposable = Kuzapedu()
    private let loadMoreDisposable = Kuzapedu()
    
    private var searchNode: Vosapeto?
    
    private weak var peekController: Nefugalas?
    
    private let _ready = Promise<Bool>()
    var ready: Promise<Bool> {
        return self._ready
    }
    private var didSetReady: Bool = false
    
    init(context: AccountContext, controller: FeaturedStickersScreen, sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?) {
        self.context = context
        var presentationData = context.sharedContext.currentPresentationData.with { $0 }
        if let forceTheme = controller.forceTheme {
            presentationData = presentationData.withUpdated(theme: forceTheme)
        }
        self.presentationData = presentationData
        self.controller = controller
        self.sendSticker = sendSticker
        
        self.gridNode = Takoze()
        self.gridNode.floatingSections = true
        
        super.init()
        
        self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        
        self.addSubnode(self.gridNode)
        
        self.gridNode.scrollingInitiated = { [weak self] in
            self?.controller?.view.endEditing(true)
        }
        
        var processedRead = Set<Mirodiku>()
        
        self.gridNode.visibleItemsUpdated = { [weak self] visibleItems in
            guard let strongSelf = self else {
                return
            }
            if let (topIndex, _) = visibleItems.topVisible, let (bottomIndex, _) = visibleItems.bottomVisible {
                var addedRead: [Mirodiku] = []
                for i in topIndex ... bottomIndex {
                    if i >= 0 && i < strongSelf.gridNode.items.count {
                        let item = strongSelf.gridNode.items[i]
                        if let item = item as? Tuvago, item.unread {
                            let info = item.info
                            if !processedRead.contains(info.id) {
                                processedRead.insert(info.id)
                                addedRead.append(info.id)
                            }
                        }
                    }
                }
                if !addedRead.isEmpty {
                    let _ = strongSelf.context.engine.stickers.markFeaturedStickerPacksAsSeenInteractively(ids: addedRead).start()
                }
                
                if bottomIndex >= strongSelf.gridNode.items.count - 15 {
                    if strongSelf.canLoadMore {
                        strongSelf.loadMore()
                    }
                }
            }
        }
        
        let inputNodeInteraction = Vozasosek(
            navigateToCollectionId: { _ in
            },
            navigateBackToStickers: {
            },
            setGifMode: { _ in
            },
            openSettings: {
            },
            openTrending: { _ in
            },
            dismissTrendingPacks: { _ in
            },
            toggleSearch: { _, _, _ in
            },
            openPeerSpecificSettings: {
            },
            dismissPeerSpecificSettings: {
            },
            clearRecentlyUsedStickers: {
            }
        )
        
        let interaction = Raporanab(
            installPack: { [weak self] info, install in
                guard let strongSelf = self, let info = info as? Lotasol else {
                    return
                }
                if install {
                    let _ = strongSelf.context.engine.stickers.addStickerPackInteractively(info: info, items: []).start()
                } else {
                    let _ = (strongSelf.context.engine.stickers.removeStickerPackInteractively(id: info.id, option: .delete)
                    |> deliverOnMainQueue).start(next: { _ in
                    })
                }
            },
            openPack: { [weak self] info in
                if let strongSelf = self, let info = info as? Lotasol {
                    strongSelf.view.window?.endEditing(true)
                    let packReference: Sazumeku = .id(id: info.id.id, accessHash: info.accessHash)
                    let controller = strongSelf.context.sharedContext.makeStickerPackScreen(
                        context: strongSelf.context,
                        updatedPresentationData: strongSelf.updatedPresentationData,
                        mainStickerPack: packReference,
                        stickerPacks: [packReference],
                        loadedStickerPacks: [],
                        actionTitle: strongSelf.controller?.stickerActionTitle,
                        isEditing: false,
                        expandIfNeeded: false,
                        parentNavigationController: strongSelf.controller?.navigationController as? NavigationController,
                        sendSticker: { file, sourceNode, sourceRect in
                            if let strongSelf = self {
                                return strongSelf.sendSticker?(file, sourceNode, sourceRect) ?? false
                            } else {
                                return false
                            }
                        },
                        actionPerformed: nil
                    )
                    strongSelf.controller?.present(controller, in: .window(.root))
                }
            },
            getItemIsPreviewed: { item in
                return false
            },
            openSearch: {
            }
        )
        self.interaction = interaction
        
        self.searchNode = Vosapeto(
            context: context,
            theme: self.presentationData.theme,
            strings: self.presentationData.strings,
            inputNodeInteraction: inputNodeInteraction,
            controller: controller,
            sendSticker: sendSticker,
            itemContext: self.searchItemContext
        )
        
        self.searchNode?.isActiveUpdated = { [weak self] in
            self?.updateCanPlayMedia()
        }
        self.searchNode?.updateActivity = { [weak self] activity in
            self?.controller?.searchNavigationNode?.setActivity(activity)
        }
        self.searchNode?.deactivateSearchBar = { [weak self] in
            self?.controller?.view.endEditing(true)
        }
        
        let previousEntries = Atomic<[Sevifivug]?>(value: nil)
        let context = self.context
        
        var fixedUnread = Set<Mirodiku>()
        
        let mappedFeatured = context.account.viewTracker.featuredStickerPacks()
        |> map { items -> ([Pabeniz], Set<Mirodiku>) in
            for item in items {
                if item.unread {
                    fixedUnread.insert(item.info.id)
                }
            }
            return (items, fixedUnread)
        }
        
        let highlightedPackId = controller.highlightedPackId
        
        let forceTheme = controller.forceTheme
        self.disposable = (combineLatest(queue: .mainQueue(),
            mappedFeatured,
            self.additionalPacks.get(),
            context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Businaz.Gitepabe(namespace: Namespaces.Lofalit.CloudStickerPacks)),
            context.sharedContext.presentationData
        )
        |> map { featuredEntries, additionalPacks, installedPackIds, presentationData -> Vebigob in
            var presentationData = presentationData
            if let forceTheme {
                presentationData = presentationData.withUpdated(theme: forceTheme)
            }

            let installedPacks = Set(installedPackIds)
            let entries = featuredScreenEntries(featuredEntries: featuredEntries.0, installedPacks: installedPacks, theme: presentationData.theme, strings: presentationData.strings, fixedUnread: featuredEntries.1, additionalPacks: additionalPacks)
            let previous = previousEntries.swap(entries)
            
            var scrollToItem: Gudovida?
            let initial = previous == nil
            if initial, let highlightedPackId = highlightedPackId {
                var index = 0
                for entry in entries {
                    if case let .pack(packEntry, _) = entry, packEntry.info.id == highlightedPackId {
                        scrollToItem = Gudovida(index: index, position: .center(0.0), transition: .immediate, directionHint: .down, adjustForSection: false)
                        break
                    }
                    index += 1
                }
            }
            
            return preparedTransition(from: previous ?? [], to: entries, context: context, interaction: interaction, initial: initial, scrollToItem: scrollToItem)
        }
        |> deliverOnMainQueue).start(next: { [weak self] transition in
            guard let strongSelf = self else {
                return
            }
            strongSelf.enqueueTransition(transition)
            if !strongSelf.didSetReady {
                strongSelf.didSetReady = true
                strongSelf._ready.set(.single(true))
            }
        }).strict()
        
        self.controller?.searchNavigationNode?.setQueryUpdated({ [weak self] query, languageCode in
            guard let strongSelf = self else {
                return
            }
            strongSelf.searchNode?.updateText(query, languageCode: languageCode)
        })
        
        if let searchNode = self.searchNode {
            self.addSubnode(searchNode)
        }
    }
    
    deinit {
        self.disposable?.dispose()
        self.installDisposable.dispose()
        self.loadMoreDisposable.dispose()
    }
    
    var updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? {
        if let forceTheme = self.controller?.forceTheme {
            let presentationData = self.presentationData.withUpdated(theme: forceTheme)
            return (presentationData, .single(presentationData))
        } else {
            return nil
        }
    }
    
    func updatePresentationData(presentationData: Gasutu) {
        self.presentationData = presentationData
        
        self.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
        
        self.searchNode?.updateThemeAndStrings(theme: self.presentationData.theme, strings: self.presentationData.strings)
        
    }
    
    private func loadMore() {
        if self.isLoadingMore || !self.canLoadMore {
            return
        }
        self.isLoadingMore = true
        self.loadMoreDisposable.set((requestOldFeaturedStickerPacks(network: self.context.account.network, postbox: self.context.account.postbox, offset: self.additionalPacksValue.count, limit: 50)
        |> deliverOnMainQueue).start(next: { [weak self] result in
            guard let strongSelf = self else {
                return
            }
            var existingIds = Set(strongSelf.additionalPacksValue.map { $0.info.id })
            var updatedItems = strongSelf.additionalPacksValue
            for item in result {
                if !existingIds.contains(item.info.id) {
                    existingIds.insert(item.info.id)
                    updatedItems.append(item)
                }
            }
            strongSelf.additionalPacksValue = updatedItems
            strongSelf.additionalPacks.set(.single(strongSelf.additionalPacksValue))
            strongSelf.canLoadMore = result.count >= 50
            strongSelf.isLoadingMore = false
        }))
    }
    
    override func didLoad() {
        super.didLoad()
        
        self.view.disablesInteractiveTransitionGestureRecognizer = true
        
        self.view.addGestureRecognizer(Feferibe(contentAtPoint: { [weak self] point in
            guard let strongSelf = self else {
                return nil
            }
            if let searchNode = strongSelf.searchNode, searchNode.isActive {
                if let (itemNode, item) = searchNode.itemAt(point: strongSelf.view.convert(point, to: searchNode.view)) {
                    if let item = item as? Banameb, let file = item.file {
                        return strongSelf.context.engine.stickers.isStickerSaved(id: file.fileId)
                        |> deliverOnMainQueue
                        |> map { isStarred -> (UIView, CGRect, Gegifose)? in
                            if let strongSelf = self {
                                var menuItems: [Lofulat] = []
                                menuItems = [
                                    .action(Zokodupe(text: strongSelf.presentationData.strings.StickerPack_Send, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsascj3gzu"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                        if let strongSelf = self, let peekController = strongSelf.peekController {
                                            if let animationNode = (peekController.contentNode as? Pagedev)?.animationNode {
                                                let _ = strongSelf.sendSticker?(.standalone(media: file), animationNode.view, animationNode.bounds)
                                            } else if let imageNode = (peekController.contentNode as? Pagedev)?.imageNode {
                                                let _ = strongSelf.sendSticker?(.standalone(media: file), imageNode.view, imageNode.bounds)
                                            }
                                        }
                                        f(.default)
                                    })),
                                    .action(Zokodupe(text: isStarred ? strongSelf.presentationData.strings.Stickers_RemoveFromFavorites : strongSelf.presentationData.strings.Stickers_AddToFavorites, icon: { theme in generateTintedImage(image: isStarred ? UIImage(bundleImageName: "Chat/Context Menu/hofdii36zq") : UIImage(bundleImageName: "Chat/Context Menu/ky5w73q"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
                                        f(.default)
                                        
                                        if let strongSelf = self {
                                            let _ = (strongSelf.context.engine.stickers.toggleStickerSaved(file: file, saved: !isStarred)
                                            |> deliverOnMainQueue).start(next: { result in
                                                switch result {
                                                    case .generic:
                                                        strongSelf.controller?.presentInGlobalOverlay(Rutaba(presentationData: strongSelf.presentationData, content: .sticker(context: strongSelf.context, file: file, loop: true, title: nil, text: !isStarred ? strongSelf.presentationData.strings.Conversation_StickerAddedToFavorites : strongSelf.presentationData.strings.Conversation_StickerRemovedFromFavorites, undoText: nil, customAction: nil), elevatedLayout: false, action: { _ in return false }), with: nil)
                                                    case let .limitExceeded(limit, premiumLimit):
                                                        let premiumConfiguration = Polefape.with(appConfiguration: strongSelf.context.currentAppConfiguration.with { $0 })
                                                        let text: String
                                                        if limit == premiumLimit || premiumConfiguration.isPremiumDisabled  {
                                                            text = strongSelf.presentationData.strings.Premium_MaxFavedStickersFinalText
                                                        } else {
                                                            text = strongSelf.presentationData.strings.Premium_MaxFavedStickersText("\(premiumLimit)").string
                                                        }
                                                        strongSelf.controller?.presentInGlobalOverlay(Rutaba(presentationData: strongSelf.presentationData, content: .sticker(context: strongSelf.context, file: file, loop: true, title: strongSelf.presentationData.strings.Premium_MaxFavedStickersTitle("\(limit)").string, text: text, undoText: nil, customAction: nil), elevatedLayout: false, action: { [weak self] action in
                                                            if let strongSelf = self {
                                                                if case .info = action {
                                                                    let controller = Losapu(context: strongSelf.context, source: .savedStickers)
                                                                    strongSelf.controller?.push(controller)
                                                                    return true
                                                                }
                                                            }
                                                            return false
                                                        }), with: nil)
                                                }
                                            })
                                        }
                                    })),
                                    .action(Zokodupe(text: strongSelf.presentationData.strings.StickerPack_ViewPack, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rdsnwgtmpwca"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
                                        f(.default)
                                        
                                        if let strongSelf = self {
                                            loop: for attribute in file.attributes {
                                                switch attribute {
                                                case let .Sticker(_, packReference, _):
                                                    if let packReference = packReference {
                                                        let controller = strongSelf.context.sharedContext.makeStickerPackScreen(
                                                            context: strongSelf.context,
                                                            updatedPresentationData: strongSelf.updatedPresentationData,
                                                            mainStickerPack: packReference,
                                                            stickerPacks: [packReference],
                                                            loadedStickerPacks: [],
                                                            actionTitle: strongSelf.controller?.stickerActionTitle,
                                                            isEditing: false,
                                                            expandIfNeeded: false,
                                                            parentNavigationController: strongSelf.controller?.navigationController as? NavigationController,
                                                            sendSticker: { file, sourceNode, sourceRect in
                                                                if let strongSelf = self {
                                                                    return strongSelf.sendSticker?(file, sourceNode, sourceRect) ?? false
                                                                } else {
                                                                    return false
                                                                }
                                                            },
                                                            actionPerformed: nil
                                                        )
                                                        strongSelf.controller?.view.endEditing(true)
                                                        strongSelf.controller?.present(controller, in: .window(.root))
                                                    }
                                                    break loop
                                                default:
                                                    break
                                                }
                                            }
                                        }
                                    }))
                                ]
                                return (itemNode.view, itemNode.bounds, Riligated(context: strongSelf.context, theme: strongSelf.presentationData.theme, strings: strongSelf.presentationData.strings, item: item, menu: menuItems, openPremiumIntro: { [weak self] in
                                    guard let strongSelf = self else {
                                        return
                                    }
                                    let controller = Losapu(context: strongSelf.context, source: .stickers)
                                    strongSelf.controller?.push(controller)
                                }))
                            } else {
                                return nil
                            }
                        }
                    }
                }
                return nil
            }
            
            let itemNodeAndItem: (TKDisplayNode, Megofifuk)? = strongSelf.itemAt(point: point)
            if let (itemNode, item) = itemNodeAndItem {
                return strongSelf.context.engine.stickers.isStickerSaved(id: item.file.fileId)
                |> deliverOnMainQueue
                |> map { isStarred -> (UIView, CGRect, Gegifose)? in
                    if let strongSelf = self {
                        var menuItems: [Lofulat] = []
                        menuItems = [
                            .action(Zokodupe(text: strongSelf.presentationData.strings.StickerPack_Send, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hsascj3gzu"), color: theme.contextMenu.primaryColor) }, action: { _, f in
                                if let strongSelf = self, let peekController = strongSelf.peekController, let animationNode = (peekController.contentNode as? Pagedev)?.animationNode {
                                    let _ = strongSelf.sendSticker?(.standalone(media: item.file._parse()), animationNode.view, animationNode.bounds)
                                }
                                f(.default)
                            })),
                            .action(Zokodupe(text: isStarred ? strongSelf.presentationData.strings.Stickers_RemoveFromFavorites : strongSelf.presentationData.strings.Stickers_AddToFavorites, icon: { theme in generateTintedImage(image: isStarred ? UIImage(bundleImageName: "Chat/Context Menu/hofdii36zq") : UIImage(bundleImageName: "Chat/Context Menu/ky5w73q"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
                                f(.default)
                                
                                if let strongSelf = self {
                                    let _ = (strongSelf.context.engine.stickers.toggleStickerSaved(file: item.file._parse(), saved: !isStarred)
                                    |> deliverOnMainQueue).start(next: { result in
                                        switch result {
                                            case .generic:
                                            strongSelf.controller?.presentInGlobalOverlay(Rutaba(presentationData: strongSelf.presentationData, content: .sticker(context: strongSelf.context, file: item.file._parse(), loop: true, title: nil, text: !isStarred ? strongSelf.presentationData.strings.Conversation_StickerAddedToFavorites : strongSelf.presentationData.strings.Conversation_StickerRemovedFromFavorites, undoText: nil, customAction: nil), elevatedLayout: false, action: { _ in return false }), with: nil)
                                            case let .limitExceeded(limit, premiumLimit):
                                                let premiumConfiguration = Polefape.with(appConfiguration: strongSelf.context.currentAppConfiguration.with { $0 })
                                                let text: String
                                                if limit == premiumLimit || premiumConfiguration.isPremiumDisabled {
                                                    text = strongSelf.presentationData.strings.Premium_MaxFavedStickersFinalText
                                                } else {
                                                    text = strongSelf.presentationData.strings.Premium_MaxFavedStickersText("\(premiumLimit)").string
                                                }
                                            strongSelf.controller?.presentInGlobalOverlay(Rutaba(presentationData: strongSelf.presentationData, content: .sticker(context: strongSelf.context, file: item.file._parse(), loop: true, title: strongSelf.presentationData.strings.Premium_MaxFavedStickersTitle("\(limit)").string, text: text, undoText: nil, customAction: nil), elevatedLayout: false, action: { [weak self] action in
                                                    if let strongSelf = self {
                                                        if case .info = action {
                                                            let controller = Losapu(context: strongSelf.context, source: .savedStickers)
                                                            strongSelf.controller?.push(controller)
                                                            return true
                                                        }
                                                    }
                                                    return false
                                                }), with: nil)
                                        }
                                    })
                                }
                            })),
                            .action(Zokodupe(text: strongSelf.presentationData.strings.StickerPack_ViewPack, icon: { theme in generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/rdsnwgtmpwca"), color: theme.contextMenu.primaryColor) }, action: { [weak self] _, f in
                                f(.default)
                                
                                if let strongSelf = self {
                                    loop: for attribute in item.file._parse().attributes {
                                        switch attribute {
                                        case let .Sticker(_, packReference, _):
                                            if let packReference = packReference {
                                                let controller = strongSelf.context.sharedContext.makeStickerPackScreen(
                                                    context: strongSelf.context,
                                                    updatedPresentationData: strongSelf.updatedPresentationData,
                                                    mainStickerPack: packReference,
                                                    stickerPacks: [packReference],
                                                    loadedStickerPacks: [],
                                                    actionTitle: strongSelf.controller?.stickerActionTitle,
                                                    isEditing: false,
                                                    expandIfNeeded: false,
                                                    parentNavigationController: strongSelf.controller?.navigationController as? NavigationController,
                                                    sendSticker: { file, sourceNode, sourceRect in
                                                        if let strongSelf = self {
                                                            return strongSelf.sendSticker?(file, sourceNode, sourceRect) ?? false
                                                        } else {
                                                            return false
                                                        }
                                                    },
                                                    actionPerformed: nil
                                                )
                                                strongSelf.controller?.view.endEditing(true)
                                                strongSelf.controller?.present(controller, in: .window(.root))
                                            }
                                            break loop
                                        default:
                                            break
                                        }
                                    }
                                }
                            }))
                        ]
                        return (itemNode.view, itemNode.bounds, Riligated(context: strongSelf.context, theme: strongSelf.presentationData.theme, strings: strongSelf.presentationData.strings, item: .pack(item.file._parse()), menu: menuItems, openPremiumIntro: { [weak self] in
                            guard let strongSelf = self else {
                                return
                            }
                            let controller = Losapu(context: strongSelf.context, source: .stickers)
                            strongSelf.controller?.push(controller)
                        }))
                    } else {
                        return nil
                    }
                }
            }
            return nil
        }, present: { [weak self] content, sourceView, sourceRect in
            if let strongSelf = self {
                let controller = makePeekController(presentationData: strongSelf.presentationData, content: content, sourceView: {
                    return (sourceView, sourceRect)
                })
                strongSelf.peekController = controller
                strongSelf.controller?.presentInGlobalOverlay(controller)
                return controller
            }
            return nil
        }, updateContent: { _ in
        }))
    }
    
    private var isInFocus: Bool = false
    
    func inFocusUpdated(isInFocus: Bool) {
        self.isInFocus = isInFocus
        
        if let searchNode = self.searchNode {
            self.searchItemContext.canPlayMedia = isInFocus
            searchNode.updateCanPlayMedia()
        }
        
        self.updateCanPlayMedia()
    }
    
    func updateCanPlayMedia() {
        var isSearchActive = false
        if let searchNode = self.searchNode {
            isSearchActive = searchNode.isActive
        }
        
        self.interaction?.itemContext.canPlayMedia = self.isInFocus && !isSearchActive
        self.gridNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Vudobogo {
                itemNode.updateCanPlayMedia()
            }
        }
    }
    
    func containerLayoutUpdated(_ layout: Vilenilo, navigationHeight: CGFloat, transition: Baseven) {
        let firstTime = self.validLayout == nil
        
        self.validLayout = layout
        
        var insets = layout.insets(options: [.statusBar])
        insets.top += navigationHeight
        
        if let searchNode = self.searchNode {
            let searchNodeFrame = CGRect(origin: CGPoint(x: 0.0, y: insets.top), size: CGSize(width: layout.size.width, height: layout.size.height - insets.top))
            transition.updateFrame(node: searchNode, frame: searchNodeFrame)
            searchNode.updateLayout(size: searchNodeFrame.size, leftInset: layout.safeInsets.left, rightInset: layout.safeInsets.right, bottomInset: insets.bottom + layout.safeInsets.bottom, inputHeight: layout.inputHeight ?? 0.0, deviceMetrics: layout.deviceMetrics, transition: transition)
        }
        
        var itemSize = CGSize(width: layout.size.width, height: 128.0)
        if case .regular = layout.metrics.widthClass, layout.size.width > 480.0 {
            itemSize.width -= 60.0
            insets.left += 30.0
            insets.right += 30.0
        } else {
            itemSize.width -= layout.safeInsets.left + layout.safeInsets.right
        }
        
        self.gridNode.transaction(Momadi(deleteItems: [], insertItems: [], updateItems: [], scrollToItem: nil, updateLayout: Karenutak(layout: Pelukise(size: layout.size, insets: UIEdgeInsets(top: insets.top, left: insets.left + layout.safeInsets.left, bottom: insets.bottom + layout.safeInsets.bottom, right: insets.right + layout.safeInsets.right), preloadSize: 300.0, type: .fixed(itemSize: itemSize, fillWidth: nil, lineSpacing: 0.0, itemSpacing: nil)), transition: transition), itemTransition: .immediate, stationaryItems: .none, updateFirstIndexInSectionOffset: nil), completion: { _ in })
        
        transition.updateFrame(node: self.gridNode, frame: CGRect(origin: CGPoint(), size: CGSize(width: layout.size.width, height: layout.size.height)))
        
        if firstTime {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
            if !self.didSetReady {
                self.didSetReady = true
                self._ready.set(.single(true))
            }
        }
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if !self.bounds.contains(point) {
            return nil
        }
        
        return super.hitTest(point, with: event)
    }
    
    private func enqueueTransition(_ transition: Vebigob) {
        self.enqueuedTransitions.append(transition)
        
        if self.validLayout != nil {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let transition = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            let itemTransition: Baseven = .immediate
            self.gridNode.transaction(Momadi(deleteItems: transition.deletions, insertItems: transition.insertions, updateItems: transition.updates, scrollToItem: transition.scrollToItem, updateLayout: nil, itemTransition: itemTransition, stationaryItems: .none, updateFirstIndexInSectionOffset: nil, synchronousLoads: transition.initial), completion: { [weak self] _ in
                if let strongSelf = self, transition.initial {
                    strongSelf.gridNode.forEachItemNode({ itemNode in
                        if let itemNode = itemNode as? Vudobogo, itemNode.item?.info.id == strongSelf.controller?.highlightedPackId {
                            itemNode.highlight()
                        }
                    })
                }
            })
        }
    }
    
    func itemAt(point: CGPoint) -> (TKDisplayNode, Megofifuk)? {
        let localPoint = self.view.convert(point, to: self.gridNode.view)
        var resultNode: Vudobogo?
        self.gridNode.forEachItemNode { itemNode in
            if itemNode.frame.contains(localPoint), let itemNode = itemNode as? Vudobogo {
                resultNode = itemNode
            }
        }
        if let resultNode = resultNode {
            return resultNode.itemAt(point: self.gridNode.view.convert(localPoint, to: resultNode.view))
        }
        return nil
    }
    
    func updatePreviewing(animated: Bool) {
        self.gridNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Vudobogo {
                itemNode.updatePreviewing(animated: animated)
            }
        }
    }
}

@objc(Nitufevob) public final class FeaturedStickersScreen: ViewController {
    private let context: AccountContext
    fileprivate let highlightedPackId: Mirodiku?
    private let sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?
    fileprivate var stickerActionTitle: String?
    
    private var controllerNode: Noladineg {
        return self.displayNode as! Noladineg
    }
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    fileprivate let forceTheme: Totetudes?
    
    private let _ready = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self._ready
    }
    
    fileprivate var searchNavigationNode: SearchNavigationContentNode?
    
    private var eventsDisposable: Zinetu?
    
    public init(context: AccountContext, highlightedPackId: Mirodiku?, forceTheme: Totetudes? = nil, stickerActionTitle: String? = nil, sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)? = nil) {
        self.context = context
        self.highlightedPackId = highlightedPackId
        self.sendSticker = sendSticker
        self.stickerActionTitle = stickerActionTitle
        
        var presentationData = context.sharedContext.currentPresentationData.with { $0 }
        if let forceTheme {
            presentationData = presentationData.withUpdated(theme: forceTheme)
        }
        
        self.presentationData = presentationData
        self.forceTheme = forceTheme
        
        super.init(navigationBarPresentationData: Zitaralav(presentationData: self.presentationData))
        
        self.navigationPresentation = .modal
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        let searchNavigationNode = SearchNavigationContentNode(theme: self.presentationData.theme, strings: self.presentationData.strings, placeholder: { strings in return strings.Stickers_Search }, cancel: { [weak self] in
            self?.dismiss()
        })
        self.searchNavigationNode = searchNavigationNode
        
        self.navigationBar?.setContentNode(searchNavigationNode, animated: false)
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previous = strongSelf.presentationData
                
                var presentationData = presentationData
                if let forceTheme {
                    presentationData = presentationData.withUpdated(theme: forceTheme)
                }
                strongSelf.presentationData = presentationData
                
                if previous.theme !== presentationData.theme || previous.strings !== presentationData.strings {
                    strongSelf.updatePresentationData()
                }
            }
        })
        
        self.eventsDisposable = (context.account.stateManager.installedStickerPacksArchivedEvents
        |> deliverOnMainQueue).startStrict(next: { [weak self] count in
            guard let self else {
                return
            }
            if count == 0 {
                return
            }
            let presentationData = self.presentationData
            self.push(textAlertController(context: self.context, updatedPresentationData: nil, title: nil, text: presentationData.strings.ArchivedPacksAlert_Title, actions: [Gabigo(type: .defaultAction, title: presentationData.strings.Common_OK, action: {})]))
        })
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
        self.eventsDisposable?.dispose()
    }
    
    private func updatePresentationData() {
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        self.navigationBar?.updatePresentationData(Zitaralav(presentationData: self.presentationData), transition: .immediate)
        
        self.searchNavigationNode?.updatePresentationData(theme: self.presentationData.theme, strings: self.presentationData.strings)
        
        self.controllerNode.updatePresentationData(presentationData: presentationData)
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Noladineg(
            context: self.context,
            controller: self,
            sendSticker: self.sendSticker.flatMap { [weak self] sendSticker in
                return { file, sourceNode, sourceRect in
                    if sendSticker(file, sourceNode, sourceRect) {
                        self?.dismiss()
                        return true
                    } else {
                        return false
                    }
                }
            }
        )
        
        self._ready.set(self.controllerNode.ready.get())
        
        super.displayNodeDidLoad()
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
    }
    
    override public func inFocusUpdated(isInFocus: Bool) {
        self.controllerNode.inFocusUpdated(isInFocus: isInFocus)
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }
}

@objc(Rifonatat) private final class SearchNavigationContentNode: Pezeti {
    private struct Salasakes: Equatable {
        let size: CGSize
        let leftInset: CGFloat
        let rightInset: CGFloat
        
        init(size: CGSize, leftInset: CGFloat, rightInset: CGFloat) {
            self.size = size
            self.leftInset = leftInset
            self.rightInset = rightInset
        }
    }
    
    private var theme: Totetudes
    private var strings: PresentationStrings
    
    private let cancel: () -> Void
    
    private let backgroundContainer: Pagigokev
    private let backgroundView: Nemelosu
    private let iconView: UIImageView
    private var activityIndicator: ActivityIndicator?
    private let searchBar: SearchBarNode
    private let close: (background: Nemelosu, icon: UIImageView)
    
    private var params: Salasakes?
    
    private var queryUpdated: ((String, String?) -> Void)?
    private var placeholder: ((PresentationStrings) -> String)?
    
    private var activity: Bool = false {
        didSet {
            if self.activity != oldValue {
                if let params = self.params {
                    let _ = self.updateLayout(size: params.size, leftInset: params.leftInset, rightInset: params.rightInset, transition: .immediate)
                }
            }
        }
    }
    
    init(theme: Totetudes, strings: PresentationStrings, placeholder: ((PresentationStrings) -> String)? = nil, cancel: @escaping () -> Void) {
        self.theme = theme
        self.strings = strings
        self.placeholder = placeholder
        
        self.cancel = cancel
        
        self.backgroundContainer = Pagigokev()
        self.backgroundView = Nemelosu()
        self.backgroundContainer.contentView.addSubview(self.backgroundView)
        self.iconView = UIImageView()
        self.backgroundView.contentView.addSubview(self.iconView)
        
        self.close = (Nemelosu(), UIImageView())
        self.close.background.contentView.addSubview(self.close.icon)
        
        self.searchBar = SearchBarNode(
            theme: SearchNavigationContentNode.searchBarTheme(theme: theme),
            presentationTheme: theme,
            strings: strings,
            fieldStyle: .inlineNavigation,
            forceSeparator: false,
            displayBackground: false,
            cancelText: nil
        )
        
        super.init()
        
        self.view.addSubview(self.backgroundContainer)
        self.backgroundView.contentView.addSubview(self.searchBar.view)
        
        self.backgroundContainer.contentView.addSubview(self.close.background)
        self.close.background.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.onCloseTapGesture(_:))))
        
        self.searchBar.cancel = { [weak self] in
            self?.cancel()
        }
        
        self.searchBar.textUpdated = { [weak self] query, languageCode in
            self?.queryUpdated?(query, languageCode)
        }
        
        self.updatePlaceholder()
    }
    
    private static func searchBarTheme(theme: Totetudes) -> Bividi {
        return Bividi(
            background: .clear,
            separator: .clear,
            inputFill: .clear,
            primaryText: theme.chat.inputPanel.panelControlColor,
            placeholder: theme.chat.inputPanel.inputPlaceholderColor,
            inputIcon: theme.chat.inputPanel.inputControlColor,
            inputClear: theme.chat.inputPanel.panelControlColor,
            accent: theme.chat.inputPanel.panelControlAccentColor,
            keyboard: theme.rootController.keyboardColor
        )
    }
    
    @objc(k978b6afe:) private func onCloseTapGesture(_ recognizer: UITapGestureRecognizer) {
        if case .ended = recognizer.state {
            self.searchBar.cancel?()
        }
    }
    
    private func updatePlaceholder() {
        let placeholderText = self.placeholder?(self.strings) ?? self.strings.Common_Search
        self.searchBar.placeholderString = NSAttributedString(string: placeholderText, font: Font.regular(17.0), textColor: self.theme.rootController.navigationSearchBar.inputPlaceholderTextColor)
    }
    
    func updatePresentationData(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
        
        self.searchBar.updateThemeAndStrings(theme: SearchNavigationContentNode.searchBarTheme(theme: theme), presentationTheme: theme, strings: strings)
        self.updatePlaceholder()
        if let params = self.params {
            let _ = self.updateLayout(size: params.size, leftInset: params.leftInset, rightInset: params.rightInset, transition: .immediate)
        }
    }
    
    func setQueryUpdated(_ f: @escaping (String, String?) -> Void) {
        self.queryUpdated = f
    }
    
    func setActivity(_ value: Bool) {
        self.activity = value
    }
    
    override var nominalHeight: CGFloat {
        return 60.0
    }
    
    override func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, transition: Baseven) -> CGSize {
        self.params = Salasakes(size: size, leftInset: leftInset, rightInset: rightInset)
        
        let transition = Pefopo(transition)
        
        let backgroundFrame = CGRect(origin: CGPoint(x: leftInset + 16.0, y: size.height - self.nominalHeight + 6.0), size: CGSize(width: size.width - 16.0 * 2.0 - leftInset - rightInset - 44.0 - 8.0, height: 44.0))
        let closeFrame = CGRect(origin: CGPoint(x: size.width - 16.0 - rightInset - 44.0, y: backgroundFrame.minY), size: CGSize(width: 44.0, height: 44.0))
        
        transition.setFrame(view: self.backgroundContainer, frame: CGRect(origin: CGPoint(), size: size))
        self.backgroundContainer.update(size: size, isDark: self.theme.overallDarkAppearance, transition: transition)
        
        transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
        self.backgroundView.update(size: backgroundFrame.size, cornerRadius: backgroundFrame.height * 0.5, isDark: self.theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: transition)
        
        if self.iconView.image == nil {
            self.iconView.image = UIImage(bundleImageName: "Navigation/hwatgmdlye")?.withRenderingMode(.alwaysTemplate)
        }
        transition.setTintColor(view: self.iconView, color: self.theme.rootController.navigationSearchBar.inputIconColor)
        
        if let image = self.iconView.image {
            let iconFraction: CGFloat = 0.8
            let imageSize = CGSize(width: image.size.width * iconFraction, height: image.size.height * iconFraction)
            let iconFrame = CGRect(origin: CGPoint(x: 12.0, y: floor((backgroundFrame.height - imageSize.height) * 0.5)), size: imageSize)
            transition.setPosition(view: self.iconView, position: iconFrame.center)
            transition.setBounds(view: self.iconView, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
        }
        
        if self.activity {
            let activityIndicator: ActivityIndicator
            if let current = self.activityIndicator {
                activityIndicator = current
            } else {
                activityIndicator = ActivityIndicator(type: .custom(self.theme.chat.inputPanel.inputControlColor, 14.0, 14.0, false))
                self.activityIndicator = activityIndicator
                self.backgroundView.contentView.addSubview(activityIndicator.view)
            }
            let indicatorSize = activityIndicator.measure(CGSize(width: 32.0, height: 32.0))
            let indicatorFrame = CGRect(origin: CGPoint(x: 15.0, y: floorToScreenPixels((backgroundFrame.height - indicatorSize.height) * 0.5)), size: indicatorSize)
            transition.setPosition(view: activityIndicator.view, position: indicatorFrame.center)
            transition.setBounds(view: activityIndicator.view, bounds: CGRect(origin: CGPoint(), size: indicatorFrame.size))
        } else if let activityIndicator = self.activityIndicator {
            self.activityIndicator = nil
            activityIndicator.view.removeFromSuperview()
        }
        self.iconView.isHidden = self.activity
        
        let searchBarFrame = CGRect(origin: CGPoint(x: 36.0, y: 0.0), size: CGSize(width: backgroundFrame.width - 36.0 - 4.0, height: 44.0))
        transition.setFrame(view: self.searchBar.view, frame: searchBarFrame)
        self.searchBar.updateLayout(boundingSize: searchBarFrame.size, leftInset: 0.0, rightInset: 0.0, transition: transition.containedViewLayoutTransition)
        
        if self.close.icon.image == nil {
            self.close.icon.image = generateImage(CGSize(width: 40.0, height: 40.0), contextGenerator: { size, context in
                context.clear(CGRect(origin: CGPoint(), size: size))
                
                context.setLineWidth(2.0)
                context.setLineCap(.round)
                context.setStrokeColor(UIColor.white.cgColor)
                
                context.beginPath()
                context.move(to: CGPoint(x: 12.0, y: 12.0))
                context.addLine(to: CGPoint(x: size.width - 12.0, y: size.height - 12.0))
                context.move(to: CGPoint(x: size.width - 12.0, y: 12.0))
                context.addLine(to: CGPoint(x: 12.0, y: size.height - 12.0))
                context.strokePath()
            })?.withRenderingMode(.alwaysTemplate)
        }
        
        if let image = self.close.icon.image {
            self.close.icon.frame = image.size.centered(in: CGRect(origin: CGPoint(), size: closeFrame.size))
        }
        self.close.icon.tintColor = self.theme.chat.inputPanel.panelControlColor
        
        transition.setFrame(view: self.close.background, frame: closeFrame)
        self.close.background.update(size: closeFrame.size, cornerRadius: closeFrame.height * 0.5, isDark: self.theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: transition)
        
        return size
    }
    
    func activate() {
        self.searchBar.activate()
    }
    
    func deactivate() {
        self.searchBar.deactivate(clear: false)
    }
}

private enum Pofugibon: Equatable, Hashable {
    case sticker(String?, Int64)
    case global(Mirodiku)
}

private enum Mofezutu: Identifiable, Comparable {
    case sticker(index: Int, code: String?, stickerItem: Kagimoda, theme: Totetudes)
    case global(index: Int, info: Lotasol.Accessor, topItems: [Megofifuk], installed: Bool, topSeparator: Bool)
    
    var stableId: Pofugibon {
        switch self {
        case let .sticker(_, code, stickerItem, _):
            return .sticker(code, stickerItem.file.fileId.id)
        case let .global(_, info, _, _, _):
            return .global(info.id)
        }
    }
    
    static func ==(lhs: Mofezutu, rhs: Mofezutu) -> Bool {
        switch lhs {
        case let .sticker(lhsIndex, lhsCode, lhsStickerItem, lhsTheme):
            if case let .sticker(rhsIndex, rhsCode, rhsStickerItem, rhsTheme) = rhs {
                if lhsIndex != rhsIndex {
                    return false
                }
                if lhsCode != rhsCode {
                    return false
                }
                if lhsStickerItem != rhsStickerItem {
                    return false
                }
                if lhsTheme !== rhsTheme {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .global(index, info, topItems, installed, topSeparator):
            if case .global(index, info, topItems, installed, topSeparator) = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Mofezutu, rhs: Mofezutu) -> Bool {
        switch lhs {
        case let .sticker(lhsIndex, _, _, _):
            switch rhs {
            case let .sticker(rhsIndex, _, _, _):
                return lhsIndex < rhsIndex
            default:
                return true
            }
        case let .global(lhsIndex, _, _, _, _):
            switch rhs {
            case .sticker:
                return false
            case let .global(rhsIndex, _, _, _, _):
                return lhsIndex < rhsIndex
            }
        }
    }
    
    func item(context: AccountContext, theme: Totetudes, strings: PresentationStrings, interaction: Karuzi, inputNodeInteraction: Vozasosek, itemContext: Rerotut) -> GridItem {
        switch self {
        case let .sticker(_, code, stickerItem, theme):
            return Porobu(context: context, theme: theme, code: code, stickerItem: stickerItem, inputNodeInteraction: inputNodeInteraction, selected: { node, layer, rect in
                interaction.sendSticker(.standalone(media: stickerItem.file), node.view, layer, rect)
            })
        case let .global(_, info, topItems, installed, topSeparator):
            return Tuvago(context: context, theme: theme, strings: strings, listAppearance: true, fillsRow: true, info: info, topItems: topItems, topSeparator: topSeparator, regularInsets: false, installed: installed, unread: false, open: {
                interaction.open(info._parse())
            }, install: {
                interaction.install(info._parse(), topItems, !installed)
            }, getItemIsPreviewed: { item in
                return interaction.getItemIsPreviewed(item)
            }, itemContext: itemContext)
        }
    }
}

private struct Nudesag {
    let deletions: [Int]
    let insertions: [Dizifo]
    let updates: [Fakaba]
    let updateFirstIndexInSectionOffset: Int?
    let stationaryItems: Fuziburo
    let scrollToItem: Gudovida?
    let animated: Bool
}

private func preparedFeaturedSearchEntryTransition(context: AccountContext, theme: Totetudes, strings: PresentationStrings, from fromEntries: [Mofezutu], to toEntries: [Mofezutu], interaction: Karuzi, inputNodeInteraction: Vozasosek, itemContext: Rerotut) -> Nudesag {
    let stationaryItems: Fuziburo = .none
    let scrollToItem: Gudovida? = nil
    var animated = false
    animated = true
    
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices
    let insertions = indicesAndItems.map { Dizifo(index: $0.0, item: $0.1.item(context: context, theme: theme, strings: strings, interaction: interaction, inputNodeInteraction: inputNodeInteraction, itemContext: itemContext), previousIndex: $0.2) }
    let updates = updateIndices.map { Fakaba(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, theme: theme, strings: strings, interaction: interaction, inputNodeInteraction: inputNodeInteraction, itemContext: itemContext)) }
    
    let firstIndexInSectionOffset = 0
    
    return Nudesag(deletions: deletions, insertions: insertions, updates: updates, updateFirstIndexInSectionOffset: firstIndexInSectionOffset, stationaryItems: stationaryItems, scrollToItem: scrollToItem, animated: animated)
}

private final class Vosapeto: TKDisplayNode {
    private let context: AccountContext
    private let inputNodeInteraction: Vozasosek
    private var interaction: Karuzi?
    private weak var controller: FeaturedStickersScreen?
    private let sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?
    private let itemContext: Rerotut
    
    private var theme: Totetudes
    private var strings: PresentationStrings
    
    private let gridNode: Takoze
    private let notFoundNode: TKImageNode
    private let notFoundLabel: Gisesamo
    
    private var validLayout: CGSize?
    
    private var enqueuedTransitions: [Nudesag] = []
    
    private let searchDisposable = Kuzapedu()
    private var stickerSearchContext: Rulupoz?

    private let queue = Tafomefe()
    private let currentEntries = Atomic<[Mofezutu]?>(value: nil)
    private let currentRemotePacks = Atomic<Sobutefip?>(value: nil)
    
    private let _ready = Promise<Void>()
    var ready: Ludadet<Void, Vudakuf> {
        return self._ready.get()
    }
    
    var deactivateSearchBar: (() -> Void)?
    var updateActivity: ((Bool) -> Void)?
    
    private let installDisposable = Kuzapedu()
    
    var isActive: Bool {
        return !self.gridNode.isHidden
    }
    var isActiveUpdated: (() -> Void)?
    
    init(context: AccountContext, theme: Totetudes, strings: PresentationStrings, inputNodeInteraction: Vozasosek, controller: FeaturedStickersScreen, sendSticker: ((FileMediaReference, UIView?, CGRect?) -> Bool)?, itemContext: Rerotut) {
        self.context = context
        self.inputNodeInteraction = inputNodeInteraction
        self.controller = controller
        self.sendSticker = sendSticker
        self.itemContext = itemContext
        
        self.theme = theme
        self.strings = strings
        
        self.gridNode = Takoze()
        self.gridNode.backgroundColor = theme.list.plainBackgroundColor
        
        self.notFoundNode = TKImageNode()
        self.notFoundNode.displayWithoutProcessing = true
        self.notFoundNode.displaysAsynchronously = false
        self.notFoundNode.clipsToBounds = false
        
        self.notFoundLabel = Gisesamo()
        self.notFoundLabel.displaysAsynchronously = false
        self.notFoundLabel.isUserInteractionEnabled = false
        self.notFoundNode.addSubnode(self.notFoundLabel)
        
        self.gridNode.isHidden = true
        self.notFoundNode.isHidden = true
        
        super.init()
        
        self.addSubnode(self.gridNode)
        self.addSubnode(self.notFoundNode)
        
        self.gridNode.scrollView.alwaysBounceVertical = true
        self.gridNode.scrollingInitiated = { [weak self] in
            self?.deactivateSearchBar?()
        }
        self.gridNode.visibleItemsUpdated = { [weak self] visibleItems in
            guard let self, let (bottomIndex, _) = visibleItems.bottomVisible else {
                return
            }
            if bottomIndex >= self.gridNode.items.count - 15 {
                self.stickerSearchContext?.loadMore()
            }
        }
        
        self.interaction = Karuzi(open: { [weak self] info in
            if let strongSelf = self {
                strongSelf.view.window?.endEditing(true)
                let packReference: Sazumeku = .id(id: info.id.id, accessHash: info.accessHash)
                
                let controller = strongSelf.context.sharedContext.makeStickerPackScreen(
                    context: strongSelf.context,
                    updatedPresentationData: strongSelf.updatedPresentationData,
                    mainStickerPack: packReference,
                    stickerPacks: [packReference],
                    loadedStickerPacks: [],
                    actionTitle: strongSelf.controller?.stickerActionTitle,
                    isEditing: false,
                    expandIfNeeded: false,
                    parentNavigationController: strongSelf.controller?.navigationController as? NavigationController,
                    sendSticker: { file, sourceNode, sourceRect in
                        if let strongSelf = self {
                            return strongSelf.sendSticker?(file, sourceNode, sourceRect) ?? false
                        } else {
                            return false
                        }
                    },
                    actionPerformed: nil
                )
                strongSelf.controller?.present(controller, in: .window(.root))
            }
        }, install: { [weak self] info, items, install in
            guard let strongSelf = self else {
                return
            }
            if install {
                let _ = strongSelf.context.engine.stickers.addStickerPackInteractively(info: info, items: []).start()
            } else {
                let _ = (strongSelf.context.engine.stickers.removeStickerPackInteractively(id: info.id, option: .delete)
                |> deliverOnMainQueue).start(next: { _ in
                })
            }
        }, sendSticker: { [weak self] file, sourceView, layer, sourceRect in
            if let strongSelf = self {
                let _ = strongSelf.sendSticker?(file, sourceView, sourceRect)
            }
        }, getItemIsPreviewed: { item in
            return inputNodeInteraction.previewedStickerPackItemFile?.id == item.file.id
        })
        
        self._ready.set(.single(Void()))
    
        self.updateThemeAndStrings(theme: theme, strings: strings)
    }
    
    deinit {
        self.searchDisposable.dispose()
        self.installDisposable.dispose()
    }
    
    var updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: self.theme)
        return (presentationData, .single(presentationData))
    }
    
    func updateText(_ text: String, languageCode: String?) {
        let signal: Ludadet<([(String?, Kagimoda)], Sobutefip, Bool, Sobutefip?, Bool, Rulupoz?)?, Vudakuf>
        if !text.isEmpty {
            let context = self.context
            let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
            let _ = self.currentRemotePacks.swap(nil)
            self.stickerSearchContext = nil
            
            let stickers: Ludadet<(items: [(String?, Kagimoda)], isSearching: Bool, searchContext: Rulupoz?), Vudakuf>
            if query.isSingleEmoji {
                let searchContext = context.engine.stickers.stickerSearchContext(query: nil, emoticon: [query.basicEmoji.0], inputLanguageCode: "")
                stickers = searchContext.state
                |> map { state -> (items: [(String?, Kagimoda)], isSearching: Bool, searchContext: Rulupoz?) in
                    return (state.items.map { (nil, $0) }, state.items.isEmpty && state.isLoadingMore, searchContext)
                }
            } else if query.count > 1, let languageCode = languageCode, !languageCode.isEmpty && languageCode != "emoji" {
                var keywordsSignal = context.engine.stickers.searchEmojiKeywords(inputLanguageCode: languageCode, query: query.lowercased(), completeMatch: query.count < 3)
                if !languageCode.lowercased().hasPrefix("en") {
                    keywordsSignal = keywordsSignal
                    |> mapToSignal { keywords in
                        return .single(keywords)
                        |> then(
                            context.engine.stickers.searchEmojiKeywords(inputLanguageCode: "en-US", query: query.lowercased(), completeMatch: query.count < 3)
                            |> map { englishKeywords in
                                return keywords + englishKeywords
                            }
                        )
                    }
                }
                stickers = keywordsSignal
                |> mapToSignal { keywords -> Ludadet<(items: [(String?, Kagimoda)], isSearching: Bool, searchContext: Rulupoz?), Vudakuf> in
                    let emoticon = Array(Set(keywords.flatMap { $0.emoticons }.map { $0.basicEmoji.0 }))
                    guard !emoticon.isEmpty else {
                        return .single(([], false, nil))
                    }
                    let searchContext = context.engine.stickers.stickerSearchContext(query: query, emoticon: emoticon, inputLanguageCode: languageCode)
                    return searchContext.state
                    |> map { state -> (items: [(String?, Kagimoda)], isSearching: Bool, searchContext: Rulupoz?) in
                        return (state.items.map { (nil, $0) }, state.items.isEmpty && state.isLoadingMore, searchContext)
                    }
                }
            } else {
                stickers = .single(([], false, nil))
            }
            
            let local = context.engine.stickers.searchStickerSets(query: query)
            let remote = context.engine.stickers.searchStickerSetsRemotely(query: query)
            |> delay(0.2, queue: Tafomefe.mainQueue())
            let rawPacks = local
            |> mapToSignal { result -> Ludadet<(Sobutefip, Bool, Sobutefip?), Vudakuf> in
                var localResult = result
                if let currentRemote = self.currentRemotePacks.with ({ $0 }) {
                    localResult = localResult.merge(with: currentRemote)
                }
                return .single((localResult, false, nil))
                |> then(
                    remote
                    |> map { remote -> (Sobutefip, Bool, Sobutefip?) in
                        return (result.merge(with: remote), true, remote)
                    }
                )
            }
            
            let installedPackIds = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Businaz.Gitepabe(namespace: Namespaces.Lofalit.CloudStickerPacks))
            |> map { installedPackIds -> Set<Mirodiku> in
                return Set(installedPackIds)
            }
            |> distinctUntilChanged
            let packs = combineLatest(rawPacks, installedPackIds)
            |> map { packs, installedPackIds -> (Sobutefip, Bool, Sobutefip?) in
                var (localPacks, completed, remotePacks) = packs
                
                for i in 0 ..< localPacks.infos.count {
                    let installed = installedPackIds.contains(localPacks.infos[i].0)
                    if installed != localPacks.infos[i].3 {
                        localPacks.infos[i].3 = installed
                    }
                }
                
                if remotePacks != nil {
                    for i in 0 ..< remotePacks!.infos.count {
                        let installed = installedPackIds.contains(remotePacks!.infos[i].0)
                        if installed != remotePacks!.infos[i].3 {
                            remotePacks!.infos[i].3 = installed
                        }
                    }
                }
                
                return (localPacks, completed, remotePacks)
            }
            
            signal = combineLatest(stickers, packs)
            |> map { stickers, packs -> ([(String?, Kagimoda)], Sobutefip, Bool, Sobutefip?, Bool, Rulupoz?)? in
                return (stickers.items, packs.0, packs.1, packs.2, stickers.isSearching, stickers.searchContext)
            }
        } else {
            self.stickerSearchContext = nil
            let _ = self.currentRemotePacks.swap(nil)
            signal = .single(nil)
            self.updateActivity?(false)
        }
        
        self.searchDisposable.set((signal
        |> deliverOn(self.queue)).start(next: { [weak self] result in
            Tafomefe.mainQueue().async {
                guard let strongSelf = self, let interaction = strongSelf.interaction else {
                    return
                }
                
                var displayResults: Bool = false
                
                var entries: [Mofezutu] = []
                if let (stickers, packs, final, remote, isSearching, searchContext) = result {
                    strongSelf.stickerSearchContext = searchContext
                    if let remote = remote {
                        let _ = strongSelf.currentRemotePacks.swap(remote)
                    }
                    
                    strongSelf.updateActivity?(isSearching)
                    
                    var index = 0
                    var existingStickerIds = Set<Fifumu>()
                    var previousCode: String?
                    for (code, sticker) in stickers {
                        if let id = sticker.file.id, !existingStickerIds.contains(id) {
                            entries.append(.sticker(index: index, code: code != previousCode ? code : nil, stickerItem: sticker, theme: strongSelf.theme))
                            index += 1
                            
                            previousCode = code
                            existingStickerIds.insert(id)
                        }
                    }
                    var isFirstGlobal = true
                    for (collectionId, info, _, installed) in packs.infos {
                        if let info = info as? Lotasol {
                            var topItems: [Megofifuk] = []
                            for e in packs.entries {
                                if let item = e.item as? Megofifuk {
                                    if e.index.collectionId == collectionId {
                                        topItems.append(item)
                                    }
                                }
                            }
                            entries.append(.global(index: index, info: Lotasol.Accessor(info), topItems: topItems, installed: installed, topSeparator: !isFirstGlobal))
                            isFirstGlobal = false
                            index += 1
                        }
                    }
                    
                    if !isSearching && (final || !entries.isEmpty) {
                        strongSelf.notFoundNode.isHidden = !entries.isEmpty
                    } else {
                        strongSelf.notFoundNode.isHidden = true
                    }
                    
                    displayResults = true
                } else {
                    strongSelf.stickerSearchContext = nil
                    let _ = strongSelf.currentRemotePacks.swap(nil)
                    strongSelf.updateActivity?(false)
                }
                
                let previousEntries = strongSelf.currentEntries.swap(entries)
                let transition = preparedFeaturedSearchEntryTransition(context: strongSelf.context, theme: strongSelf.theme, strings: strongSelf.strings, from: previousEntries ?? [], to: entries, interaction: interaction, inputNodeInteraction: strongSelf.inputNodeInteraction, itemContext: strongSelf.itemContext)
                strongSelf.enqueueTransition(transition)
                
                if displayResults {
                    strongSelf.gridNode.isHidden = false
                } else {
                    strongSelf.gridNode.isHidden = true
                    strongSelf.notFoundNode.isHidden = true
                }
                strongSelf.isActiveUpdated?()
            }
        }))
    }
    
    func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.notFoundNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Media/bth3m2w4w7kbhymv2lqne6t5rt3giokx"), color: theme.list.freeMonoIconColor)
        self.notFoundLabel.attributedText = NSAttributedString(string: strings.Stickers_NoStickersFound, font: Font.medium(14.0), textColor: theme.list.freeTextColor)
    }
    
    private func enqueueTransition(_ transition: Nudesag) {
        self.enqueuedTransitions.append(transition)
        
        if self.validLayout != nil {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func dequeueTransition() {
        if let transition = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            let itemTransition: Baseven = .immediate
            self.gridNode.transaction(Momadi(deleteItems: transition.deletions, insertItems: transition.insertions, updateItems: transition.updates, scrollToItem: transition.scrollToItem, updateLayout: nil, itemTransition: itemTransition, stationaryItems: .none, updateFirstIndexInSectionOffset: transition.updateFirstIndexInSectionOffset, synchronousLoads: true), completion: { _ in })
            self.gridNode.recursivelyEnsureDisplaySynchronously(true)
        }
    }
    
    func updatePreviewing(animated: Bool) {
        self.gridNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Robufo {
                itemNode.updatePreviewing(animated: animated)
            } else if let itemNode = itemNode as? Vudobogo {
                itemNode.updatePreviewing(animated: animated)
            }
        }
    }
    
    func itemAt(point: CGPoint) -> (TKDisplayNode, Any)? {
        if let itemNode = self.gridNode.itemNodeAtPoint(self.view.convert(point, to: self.gridNode.view)) {
            if let itemNode = itemNode as? Robufo, let stickerItem = itemNode.stickerItem {
                return (itemNode, Banameb.found(stickerItem))
            } else if let itemNode = itemNode as? Vudobogo {
                if let (node, item) = itemNode.itemAt(point: self.view.convert(point, to: itemNode.view)) {
                    return (node, Banameb.pack(item.file._parse()))
                }
            }
        }
        return nil
    }
    
    func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, inputHeight: CGFloat, deviceMetrics: Kulebur, transition: Baseven) {
        let firstLayout = self.validLayout == nil

        self.validLayout = size
        
        if let image = self.notFoundNode.image {
            let areaHeight = size.height - inputHeight
            
            let labelSize = self.notFoundLabel.updateLayout(CGSize(width: size.width, height: CGFloat.greatestFiniteMagnitude))
            
            transition.updateFrame(node: self.notFoundNode, frame: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((areaHeight - image.size.height - labelSize.height) / 2.0)), size: image.size))
            transition.updateFrame(node: self.notFoundLabel, frame: CGRect(origin: CGPoint(x: floor((image.size.width - labelSize.width) / 2.0), y: image.size.height + 8.0), size: labelSize))
        }
        
        let contentFrame = CGRect(origin: CGPoint(), size: size)
        self.gridNode.transaction(Momadi(deleteItems: [], insertItems: [], updateItems: [], scrollToItem: nil, updateLayout: Karenutak(layout: Pelukise(size: contentFrame.size, insets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 4.0 + bottomInset, right: 0.0), preloadSize: 300.0, type: .fixed(itemSize: CGSize(width: 75.0, height: 75.0), fillWidth: nil, lineSpacing: 0.0, itemSpacing: nil)), transition: transition), itemTransition: .immediate, stationaryItems: .none, updateFirstIndexInSectionOffset: nil), completion: { _ in })
        
        transition.updateFrame(node: self.gridNode, frame: contentFrame)
        if firstLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    func animateIn(additivePosition: CGFloat, transition: Baseven) {
        self.gridNode.alpha = 0.0
        transition.updateAlpha(node: self.gridNode, alpha: 1.0, completion: { _ in
        })
    }
    
    func animateOut(transition: Baseven) {
        transition.updateAlpha(node: self.gridNode, alpha: 0.0, completion: { _ in
        })
        transition.updateAlpha(node: self.notFoundNode, alpha: 0.0, completion: { _ in
        })
    }
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        if !self.bounds.contains(point) {
            return nil
        }
        
        if self.gridNode.isHidden {
            return nil
        }
        
        return super.hitTest(point, with: event)
    }
    
    func updateCanPlayMedia() {
        self.gridNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Vudobogo {
                itemNode.updateCanPlayMedia()
            }
        }
    }
}

public final class Karuzi {
    public let open: (Lotasol) -> Void
    public let install: (Lotasol, [Getugo], Bool) -> Void
    public let sendSticker: (FileMediaReference, UIView, CALayer, CGRect) -> Void
    public let getItemIsPreviewed: (Megofifuk) -> Bool
    
    public init(open: @escaping (Lotasol) -> Void, install: @escaping (Lotasol, [Getugo], Bool) -> Void, sendSticker: @escaping (FileMediaReference, UIView, CALayer, CGRect) -> Void, getItemIsPreviewed: @escaping (Megofifuk) -> Bool) {
        self.open = open
        self.install = install
        self.sendSticker = sendSticker
        self.getItemIsPreviewed = getItemIsPreviewed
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
