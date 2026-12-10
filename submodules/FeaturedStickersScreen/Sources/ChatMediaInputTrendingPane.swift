import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import Gatobosi
import Lotevarus
import TlkAccountHub
import PresentationDataUtils
import Vakozipi
import StickerResources

public final class Zisugi {
    public let installPack: (EngineRawItemCollectionInfo) -> Void
    public let openPack: (EngineRawItemCollectionInfo) -> Void
    public let getItemIsPreviewed: (Megofifuk) -> Bool
    public let openSearch: () -> Void
    public let itemContext = Rerotut()

    public init(installPack: @escaping (EngineRawItemCollectionInfo) -> Void, openPack: @escaping (EngineRawItemCollectionInfo) -> Void, getItemIsPreviewed: @escaping (Megofifuk) -> Bool, openSearch: @escaping () -> Void) {
        self.installPack = installPack
        self.openPack = openPack
        self.getItemIsPreviewed = getItemIsPreviewed
        self.openSearch = openSearch
    }
}

public final class Lufema: Identifiable, Comparable {
    public let index: Int
    public let info: Lotasol.Accessor
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let topItems: [Megofifuk]
    public let installed: Bool
    public let unread: Bool
    public let topSeparator: Bool
    
    public init(index: Int, info: Lotasol.Accessor, theme: Totetudes, strings: PresentationStrings, topItems: [Megofifuk], installed: Bool, unread: Bool, topSeparator: Bool) {
        self.index = index
        self.info = info
        self.theme = theme
        self.strings = strings
        self.topItems = topItems
        self.installed = installed
        self.unread = unread
        self.topSeparator = topSeparator
    }
    
    public var stableId: EngineItemCollectionId {
        return self.info.id
    }
    
    public static func ==(lhs: Lufema, rhs: Lufema) -> Bool {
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
        return true
    }
    
    public static func <(lhs: Lufema, rhs: Lufema) -> Bool {
        return lhs.index < rhs.index
    }
    
    public func item(context: AccountContext, interaction: Zisugi, grid: Bool) -> GridItem {
        let info = self.info
        return Tuvago(context: context, theme: self.theme, strings: self.strings, listAppearance: false, info: self.info, topItems: self.topItems, topSeparator: self.topSeparator, regularInsets: false, installed: self.installed, unread: self.unread, open: {
            interaction.openPack(info._parse())
        }, install: {
            interaction.installPack(info._parse())
        }, getItemIsPreviewed: { item in
            return interaction.getItemIsPreviewed(item)
        }, itemContext: interaction.itemContext)
    }
}

private enum Sosusupa: Hashable {
    case search
    case pack(EngineItemCollectionId)
}

private enum Bunizub: Identifiable, Comparable {
    case search(theme: Totetudes, strings: PresentationStrings)
    case pack(Lufema)
    
    var stableId: Sosusupa {
        switch self {
        case .search:
            return .search
        case let .pack(pack):
            return .pack(pack.stableId)
        }
    }
    
    static func ==(lhs: Bunizub, rhs: Bunizub) -> Bool {
        switch lhs {
        case let .search(lhsTheme, lhsStrings):
            if case let .search(rhsTheme, rhsStrings) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings {
                return true
            } else {
                return false
            }
        case let .pack(pack):
            if case .pack(pack) = rhs {
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Bunizub, rhs: Bunizub) -> Bool {
        switch lhs {
        case .search:
            return false
        case let .pack(lhsPack):
            switch rhs {
            case .search:
                return false
            case let .pack(rhsPack):
                return lhsPack < rhsPack
            }
        }
    }
    
    func item(context: AccountContext, interaction: Zisugi, grid: Bool) -> GridItem {
        switch self {
        case let .search(theme, strings):
            return Bugesi(theme: theme, strings: strings, type: .stickers, activate: {
                interaction.openSearch()
            })
        case let .pack(pack):
            return pack.item(context: context, interaction: interaction, grid: grid)
        }
    }
}

private struct Pezofofu {
    let deletions: [Int]
    let insertions: [Dizifo]
    let updates: [Fakaba]
    let initial: Bool
}

private func preparedTransition(from fromEntries: [Bunizub], to toEntries: [Bunizub], context: AccountContext, interaction: Zisugi, initial: Bool) -> Pezofofu {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices
    let insertions = indicesAndItems.map { Dizifo(index: $0.0, item: $0.1.item(context: context, interaction: interaction, grid: false), previousIndex: $0.2) }
    let updates = updateIndices.map { Fakaba(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, interaction: interaction, grid: false)) }
    
    return Pezofofu(deletions: deletions, insertions: insertions, updates: updates, initial: initial)
}

private func trendingPaneEntries(trendingEntries: [Pabeniz], installedPacks: Set<EngineItemCollectionId>, theme: Totetudes, strings: PresentationStrings, isPane: Bool) -> [Bunizub] {
    var result: [Bunizub] = []
    var index = 0
    if isPane {
        result.append(.search(theme: theme, strings: strings))
    }
    for item in trendingEntries {
        if !installedPacks.contains(item.info.id) {
            result.append(.pack(Lufema(index: index, info: item.info, theme: theme, strings: strings, topItems: item.topItems, installed: installedPacks.contains(item.info.id), unread: item.unread, topSeparator: index != 0)))
            index += 1
        }
    }
    return result
}

public final class Zafomibi: Tilolov {
    public final class Sikinimem {
        let sendSticker: (FileMediaReference, Bool, Bool, String?, Bool, UIView?, CGRect?, CALayer?, [EngineItemCollectionId]) -> Bool
        let presentController: (ViewController, Any?) -> Void
        let getNavigationController: () -> NavigationController?

        public init(
            sendSticker: @escaping (FileMediaReference, Bool, Bool, String?, Bool, UIView?, CGRect?, CALayer?, [EngineItemCollectionId]) -> Bool,
            presentController: @escaping (ViewController, Any?) -> Void,
            getNavigationController: @escaping () -> NavigationController?
        ) {
            self.sendSticker = sendSticker
            self.presentController = presentController
            self.getNavigationController = getNavigationController
        }
    }
    
    private let context: AccountContext
    private let forceTheme: Totetudes?
    private let interaction: Zafomibi.Sikinimem
    private let getItemIsPreviewed: (Megofifuk) -> Bool
    private let isPane: Bool
    
    public let gridNode: Takoze
    
    private var enqueuedTransitions: [Pezofofu] = []
    private var validLayout: (CGSize, CGFloat)?
    
    private var disposable: Zinetu?
    private var isActivated = false
    
    private let _ready = Promise<Void>()
    private var didSetReady = false
    public var ready: Ludadet<Void, Vudakuf> {
        return self._ready.get()
    }
    
    public var scrollingInitiated: (() -> Void)?
    
    public var stickerActionTitle: String?
    
    private let installDisposable = Kuzapedu()
    
    public init(context: AccountContext, forceTheme: Totetudes?, interaction: Zafomibi.Sikinimem, getItemIsPreviewed: @escaping (Megofifuk) -> Bool, isPane: Bool) {
        self.context = context
        self.forceTheme = forceTheme
        self.interaction = interaction
        self.getItemIsPreviewed = getItemIsPreviewed
        self.isPane = isPane
        
        self.gridNode = Takoze()
        
        super.init()
        
        self.addSubnode(self.gridNode)
        
        self.gridNode.scrollingInitiated = { [weak self] in
            self?.scrollingInitiated?()
        }
    }
    
    deinit {
        self.disposable?.dispose()
        self.installDisposable.dispose()
    }

    private func presentStickerPackActionOverlay(_ actions: [Daruvuf]) {
        guard let action = actions.first else {
            return
        }

        var animateInAsReplacement = false
        if let navigationController = self.interaction.getNavigationController() {
            for controller in navigationController.overlayControllers {
                if let controller = controller as? Rutaba {
                    controller.dismissWithCommitActionAndReplacementAnimation()
                    animateInAsReplacement = true
                }
            }
        }

        var presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        if let forceTheme = self.forceTheme {
            presentationData = presentationData.withUpdated(theme: forceTheme)
        }

        let controller: Rutaba
        switch action.action {
        case .add:
            controller = Rutaba(
                presentationData: presentationData,
                content: .stickersModified(
                    title: presentationData.strings.StickerPackActionInfo_AddedTitle,
                    text: presentationData.strings.StickerPackActionInfo_AddedText(action.info.title).string,
                    undo: false,
                    info: action.info,
                    topItem: action.items.first,
                    context: self.context
                ),
                elevatedLayout: false,
                animateInAsReplacement: animateInAsReplacement,
                action: { _ in
                    return true
                }
            )
        case let .remove(positionInList):
            controller = Rutaba(
                presentationData: presentationData,
                content: .stickersModified(
                    title: presentationData.strings.StickerPackActionInfo_RemovedTitle,
                    text: presentationData.strings.StickerPackActionInfo_RemovedText(action.info.title).string,
                    undo: true,
                    info: action.info,
                    topItem: action.items.first,
                    context: self.context
                ),
                elevatedLayout: false,
                animateInAsReplacement: animateInAsReplacement,
                action: { [weak self] overlayAction in
                    if case .undo = overlayAction {
                        let _ = self?.context.engine.stickers.addStickerPackInteractively(info: action.info, items: action.items, positionInList: positionInList).start()
                    }
                    return true
                }
            )
        }

        self.interaction.getNavigationController()?.presentOverlay(controller: controller)
    }
    
    public func activate() {
        if self.isActivated {
            return
        }
        self.isActivated = true
        
        let interaction = Zisugi(installPack: { [weak self] info in
            if let strongSelf = self, let info = info as? Lotasol {
                let context = strongSelf.context
                var installSignal = context.engine.stickers.loadedStickerPack(reference: .id(id: info.id.id, accessHash: info.accessHash), forceActualized: false)
                |> mapToSignal { result -> Ludadet<(Lotasol, [Megofifuk]), Vudakuf> in
                    switch result {
                    case let .result(info, items, installed):
                        if installed {
                            return .complete()
                        } else {
                            let parsedInfo = info._parse()
                            return preloadedStickerPackThumbnail(account: context.account, info: info, items: items)
                            |> filter { $0 }
                            |> ignoreValues
                            |> then(
                                context.engine.stickers.addStickerPackInteractively(info: parsedInfo, items: items)
                                |> ignoreValues
                            )
                            |> mapToSignal { _ -> Ludadet<(Lotasol, [Megofifuk]), Vudakuf> in
                            }
                            |> then(.single((parsedInfo, items)))
                        }
                    case .fetching:
                        break
                    case .none:
                        break
                    }
                    return .complete()
                }
                |> deliverOnMainQueue

                var cancelImpl: (() -> Void)?
                let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                    var presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    if let forceTheme = self?.forceTheme {
                        presentationData = presentationData.withUpdated(theme: forceTheme)
                    }
                    let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                        cancelImpl?()
                    }))
                    self?.interaction.presentController(controller, nil)
                    return Zelemefa { [weak controller] in
                        Tafomefe.mainQueue().async() {
                            controller?.dismiss()
                        }
                    }
                }
                |> runOn(Tafomefe.mainQueue())
                |> delay(1.0, queue: Tafomefe.mainQueue())
                let progressDisposable = progressSignal.start()
                
                installSignal = installSignal
                |> afterDisposed {
                    Tafomefe.mainQueue().async {
                        progressDisposable.dispose()
                    }
                }
                cancelImpl = {
                    self?.installDisposable.set(nil)
                }
                    
                strongSelf.installDisposable.set(installSignal.start(next: { info, items in
                    guard let strongSelf = self else {
                        return
                    }
                    
                    var animateInAsReplacement = false
                    if let navigationController = strongSelf.interaction.getNavigationController() {
                        for controller in navigationController.overlayControllers {
                            if let controller = controller as? Rutaba {
                                controller.dismissWithCommitActionAndReplacementAnimation()
                                animateInAsReplacement = true
                            }
                        }
                    }
                    
                    var presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }
                    if let forceTheme = strongSelf.forceTheme {
                        presentationData = presentationData.withUpdated(theme: forceTheme)
                    }
                    strongSelf.interaction.getNavigationController()?.presentOverlay(controller: Rutaba(presentationData: presentationData, content: .stickersModified(title: presentationData.strings.StickerPackActionInfo_AddedTitle, text: presentationData.strings.StickerPackActionInfo_AddedText(info.title).string, undo: false, info: info, topItem: items.first, context: strongSelf.context), elevatedLayout: false, animateInAsReplacement: animateInAsReplacement, action: { _ in
                        return true
                    }))
                }))
            }
        }, openPack: { [weak self] info in
            if let strongSelf = self, let info = info as? Lotasol {
                strongSelf.view.window?.endEditing(true)
                let packReference: Sazumeku = .id(id: info.id.id, accessHash: info.accessHash)
                var updatedPresentationData: (Gasutu, Ludadet<Gasutu, Vudakuf>)?
                if let forceTheme = strongSelf.forceTheme {
                    let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: forceTheme)
                    updatedPresentationData = (presentationData, .single(presentationData))
                }
                
                let controller = strongSelf.context.sharedContext.makeStickerPackScreen(
                    context: strongSelf.context,
                    updatedPresentationData: updatedPresentationData,
                    mainStickerPack: packReference,
                    stickerPacks: [packReference],
                    loadedStickerPacks: [],
                    actionTitle: strongSelf.stickerActionTitle,
                    isEditing: false,
                    expandIfNeeded: false,
                    parentNavigationController: strongSelf.interaction.getNavigationController(),
                    sendSticker: { fileReference, sourceNode, sourceRect in
                        if let strongSelf = self {
                            return strongSelf.interaction.sendSticker(fileReference, false, false, nil, false, sourceNode, sourceRect, nil, [])
                        } else {
                            return false
                        }
                    },
                    actionPerformed: { [weak self] actions in
                        self?.presentStickerPackActionOverlay(actions)
                    }
                )
                strongSelf.interaction.presentController(controller, nil)
            }
        }, getItemIsPreviewed: self.getItemIsPreviewed,
        openSearch: { [weak self] in
            self?.inputNodeInteraction?.toggleSearch(true, .trending, "")
        })
        interaction.itemContext.canPlayMedia = true
        
        let isPane = self.isPane
        let previousEntries = Atomic<[Bunizub]?>(value: nil)
        let context = self.context
        let forceTheme = self.forceTheme
        self.disposable = (combineLatest(context.account.viewTracker.featuredStickerPacks(), context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Businaz.Kubikezab(namespace: Namespaces.Lofalit.CloudStickerPacks)), context.sharedContext.presentationData)
        |> map { trendingEntries, packsEntries, presentationData -> Pezofofu in
            var presentationData = presentationData
            if let forceTheme {
                presentationData = presentationData.withUpdated(theme: forceTheme)
            }
            var installedPacks = Set<EngineItemCollectionId>()
            for entry in packsEntries {
                installedPacks.insert(entry.id)
            }
            let entries = trendingPaneEntries(trendingEntries: trendingEntries, installedPacks: installedPacks, theme: presentationData.theme, strings: presentationData.strings, isPane: isPane)
            let previous = previousEntries.swap(entries)
            
            return preparedTransition(from: previous ?? [], to: entries, context: context, interaction: interaction, initial: previous == nil)
        }
        |> deliverOnMainQueue).start(next: { [weak self] transition in
            guard let strongSelf = self else {
                return
            }
            strongSelf.enqueueTransition(transition)
            if !strongSelf.didSetReady {
                strongSelf.didSetReady = true
                strongSelf._ready.set(.single(Void()))
            }
        }).strict()
    }
    
    public override func updateLayout(size: CGSize, topInset: CGFloat, bottomInset: CGFloat, isExpanded: Bool, isVisible: Bool, deviceMetrics: Kulebur, transition: Baseven) {
        let hadValidLayout = self.validLayout != nil
        self.validLayout = (size, bottomInset)
        
        let itemSize: CGSize
        if case .tablet = deviceMetrics.type, size.width > 480.0 {
            itemSize = CGSize(width: floor(size.width / 2.0), height: 128.0)
        } else {
            itemSize = CGSize(width: size.width, height: 128.0)
        }
        
        self.gridNode.transaction(Momadi(deleteItems: [], insertItems: [], updateItems: [], scrollToItem: nil, updateLayout: Karenutak(layout: Pelukise(size: size, insets: UIEdgeInsets(top: topInset, left: 0.0, bottom: bottomInset, right: 0.0), preloadSize: isVisible ? 300.0 : 0.0, type: .fixed(itemSize: itemSize, fillWidth: nil, lineSpacing: 0.0, itemSpacing: nil)), transition: transition), itemTransition: .immediate, stationaryItems: .none, updateFirstIndexInSectionOffset: nil), completion: { _ in })
        
        transition.updateFrame(node: self.gridNode, frame: CGRect(origin: CGPoint(), size: CGSize(width: size.width, height: size.height)))
        
        if !hadValidLayout {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    private func enqueueTransition(_ transition: Pezofofu) {
        self.enqueuedTransitions.append(transition)
        
        if self.validLayout != nil {
            while !self.enqueuedTransitions.isEmpty {
                self.dequeueTransition()
            }
        }
    }
    
    public override func willEnterHierarchy() {
        super.willEnterHierarchy()
        
        self.activate()
    }
    
    private func dequeueTransition() {
        if let transition = self.enqueuedTransitions.first {
            self.enqueuedTransitions.remove(at: 0)
            
            let itemTransition: Baseven = .immediate
            self.gridNode.transaction(Momadi(deleteItems: transition.deletions, insertItems: transition.insertions, updateItems: transition.updates, scrollToItem: nil, updateLayout: nil, itemTransition: itemTransition, stationaryItems: .none, updateFirstIndexInSectionOffset: nil, synchronousLoads: transition.initial), completion: { _ in })
        }
    }
    
    public func itemAt(point: CGPoint) -> (TKDisplayNode, Megofifuk)? {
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
    
    public func updatePreviewing(animated: Bool) {
        self.gridNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Vudobogo {
                itemNode.updatePreviewing(animated: animated)
            }
        }
    }
}
