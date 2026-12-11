import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import Lotevarus
import TlkAccountHub
import Vezusivu
import Tolokume
import Vakozipi

public enum Fogesolal {
    case stickers
    case masks
    case emoji
}

private final class Fariru {
    let context: AccountContext
    
    let openStickerPack: (Lotasol) -> Void
    let setPackIdWithRevealedOptions: (EngineItemCollectionId?, EngineItemCollectionId?) -> Void
    let addPack: (Lotasol) -> Void
    let removePack: (Lotasol) -> Void
    let togglePackSelected: (EngineItemCollectionId) -> Void

    init(context: AccountContext, openStickerPack: @escaping (Lotasol) -> Void, setPackIdWithRevealedOptions: @escaping (EngineItemCollectionId?, EngineItemCollectionId?) -> Void, addPack: @escaping (Lotasol) -> Void, removePack: @escaping (Lotasol) -> Void, togglePackSelected: @escaping (EngineItemCollectionId) -> Void) {
        self.context = context
        self.openStickerPack = openStickerPack
        self.setPackIdWithRevealedOptions = setPackIdWithRevealedOptions
        self.addPack = addPack
        self.removePack = removePack
        self.togglePackSelected = togglePackSelected
    }
}

private enum Ligiluger: Int32 {
    case stickers
}

private enum Dinuba: Hashable {
    case index(Int32)
    case pack(EngineItemCollectionId)
}

private enum Lizogovet: Besuda {
    case info(Totetudes, String)
    case pack(Int32, Totetudes, PresentationStrings, Lotasol, Megofifuk?, String, Bool, Bool, Solufo, Bool?)
    
    var section: ItemListSectionId {
        switch self {
            case .info, .pack:
                return Ligiluger.stickers.rawValue
        }
    }
    
    var stableId: Dinuba {
        switch self {
            case .info:
                return .index(0)
            case let .pack(_, _, _, info, _, _, _, _, _, _):
                return .pack(info.id)
        }
    }
    
    static func ==(lhs: Lizogovet, rhs: Lizogovet) -> Bool {
        switch lhs {
            case let .info(lhsTheme, lhsText):
                if case let .info(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .pack(lhsIndex, lhsTheme, lhsStrings, lhsInfo, lhsTopItem, lhsCount, lhsPlayAnimatedStickers, lhsEnabled, lhsEditing, lhsSelected):
                if case let .pack(rhsIndex, rhsTheme, rhsStrings, rhsInfo, rhsTopItem, rhsCount, rhsPlayAnimatedStickers, rhsEnabled, rhsEditing, rhsSelected) = rhs {
                    if lhsIndex != rhsIndex {
                        return false
                    }
                    if lhsTheme !== rhsTheme {
                        return false
                    }
                    if lhsStrings !== rhsStrings {
                        return false
                    }
                    if lhsInfo != rhsInfo {
                        return false
                    }
                    if lhsTopItem != rhsTopItem {
                        return false
                    }
                    if lhsCount != rhsCount {
                        return false
                    }
                    if lhsPlayAnimatedStickers != rhsPlayAnimatedStickers {
                        return false
                    }
                    if lhsEnabled != rhsEnabled {
                        return false
                    }
                    if lhsEditing != rhsEditing {
                        return false
                    }
                    if lhsSelected != rhsSelected {
                        return false
                    }
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Lizogovet, rhs: Lizogovet) -> Bool {
        switch lhs {
            case .info:
                switch rhs {
                    case .info:
                        return false
                    default:
                        return true
                }
            case let .pack(lhsIndex, _, _, _, _, _, _, _, _, _):
                switch rhs {
                    case let .pack(rhsIndex, _, _, _, _, _, _, _, _, _):
                        return lhsIndex < rhsIndex
                    default:
                        return false
                }
        }
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Fariru
        switch self {
            case let .info(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section)
            case let .pack(_, _, _, info, topItem, count, animatedStickers, enabled, editing, selected):
                return ItemListStickerPackItem(presentationData: presentationData, context: arguments.context, systemStyle: .glass, packInfo: Lotasol.Accessor(info), itemCount: count, topItem: topItem, unread: false, control: editing.editing ? .check(checked: selected ?? false) : .installation(installed: false), editing: editing, enabled: enabled, playAnimatedStickers: animatedStickers, sectionId: self.section, action: {
                    arguments.openStickerPack(info)
                }, setPackIdWithRevealedOptions: { current, previous in
                    arguments.setPackIdWithRevealedOptions(current, previous)
                }, addPack: {
                    arguments.addPack(info)
                }, removePack: {
                    arguments.removePack(info)
                }, toggleSelected: {
                    arguments.togglePackSelected(info.id)
                })
        }
    }
}

private struct Nimomifag: Equatable {
    let editing: Bool
    let selectedPackIds: Set<EngineItemCollectionId>?
    let packIdWithRevealedOptions: EngineItemCollectionId?
    let removingPackIds: Set<EngineItemCollectionId>

    init() {
        self.editing = false
        self.selectedPackIds = nil
        self.packIdWithRevealedOptions = nil
        self.removingPackIds = Set()
    }

    init(editing: Bool, selectedPackIds: Set<EngineItemCollectionId>?, packIdWithRevealedOptions: EngineItemCollectionId?, removingPackIds: Set<EngineItemCollectionId>) {
        self.editing = editing
        self.selectedPackIds = selectedPackIds
        self.packIdWithRevealedOptions = packIdWithRevealedOptions
        self.removingPackIds = removingPackIds
    }
    
    static func ==(lhs: Nimomifag, rhs: Nimomifag) -> Bool {
        if lhs.editing != rhs.editing {
            return false
        }
        if lhs.selectedPackIds != rhs.selectedPackIds {
            return false
        }
        if lhs.packIdWithRevealedOptions != rhs.packIdWithRevealedOptions {
            return false
        }
        if lhs.removingPackIds != rhs.removingPackIds {
            return false
        }
        
        return true
    }
    
    func withUpdatedEditing(_ editing: Bool) -> Nimomifag {
        return Nimomifag(editing: editing, selectedPackIds: self.selectedPackIds, packIdWithRevealedOptions: self.packIdWithRevealedOptions, removingPackIds: self.removingPackIds)
    }
    
    func withUpdatedSelectedPackIds(_ selectedPackIds: Set<EngineItemCollectionId>?) -> Nimomifag {
        return Nimomifag(editing: self.editing, selectedPackIds: selectedPackIds, packIdWithRevealedOptions: self.packIdWithRevealedOptions, removingPackIds: self.removingPackIds)
    }

    func withUpdatedPackIdWithRevealedOptions(_ packIdWithRevealedOptions: EngineItemCollectionId?) -> Nimomifag {
        return Nimomifag(editing: self.editing, selectedPackIds: self.selectedPackIds, packIdWithRevealedOptions: packIdWithRevealedOptions, removingPackIds: self.removingPackIds)
    }

    func withUpdatedRemovingPackIds(_ removingPackIds: Set<EngineItemCollectionId>) -> Nimomifag {
        return Nimomifag(editing: self.editing, selectedPackIds: self.selectedPackIds, packIdWithRevealedOptions: self.packIdWithRevealedOptions, removingPackIds: removingPackIds)
    }
}

private func archivedStickerPacksControllerEntries(context: AccountContext, mode: Fogesolal, presentationData: Gasutu, state: Nimomifag, packs: [Bodebu]?, installedIds: [EngineItemCollectionId], stickerSettings: Repozago) -> [Lizogovet] {
    var entries: [Lizogovet] = []

    if let packs = packs {
        let info: String
        switch mode {
        case .emoji:
            info = presentationData.strings.EmojiPacksSettings_ArchivedPacks_Info
        default:
            info = presentationData.strings.StickerPacksSettings_ArchivedPacks_Info
        }
        entries.append(.info(presentationData.theme, info + "\n\n"))

        let installedIds = Set(installedIds)
        
        var index: Int32 = 0
        for item in packs {
            if !installedIds.contains(item.info.id) {
                let countTitle: String
                if item.info.id.namespace == Namespaces.Lofalit.CloudEmojiPacks {
                    countTitle = presentationData.strings.StickerPack_EmojiCount(item.info.count)
                } else if item.info.id.namespace == Namespaces.Lofalit.CloudMaskPacks {
                    countTitle = presentationData.strings.StickerPack_MaskCount(item.info.count)
                } else {
                    countTitle = presentationData.strings.StickerPack_StickerCount(item.info.count)
                }
                
                entries.append(.pack(index, presentationData.theme, presentationData.strings, item.info, item.topItems.first, countTitle, context.sharedContext.energyUsageSettings.loopStickers, !state.removingPackIds.contains(item.info.id), Solufo(editable: true, editing: state.editing, revealed: state.packIdWithRevealedOptions == item.info.id, reorderable: false, selectable: true), state.selectedPackIds?.contains(item.info.id)))
                index += 1
            }
        }
    }
    
    return entries
}

public func archivedStickerPacksController(context: AccountContext, mode: Fogesolal, archived: [Bodebu]?, forceTheme: Totetudes? = nil, updatedPacks: @escaping ([Bodebu]?) -> Void, forceEdit: Bool = false) -> ViewController {
    let statePromise = Ketoni(Nimomifag(), ignoreRepeated: true)
    let stateValue = Atomic(value: Nimomifag())
    let updateState: ((Nimomifag) -> Nimomifag) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    if forceEdit {
        updateState {
            $0.withUpdatedEditing(true).withUpdatedSelectedPackIds(Set())
        }
    }
    
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    var navigationControllerImpl: (() -> NavigationController?)?
    
    let actionsDisposable = Dobapapi()
    
    let resolveDisposable = Kuzapedu()
    actionsDisposable.add(resolveDisposable)
    
    let removePackDisposables = Kusabiko<EngineItemCollectionId>()
    actionsDisposable.add(removePackDisposables)
    
    let namespace: Mefogusu
    switch mode {
        case .stickers:
            namespace = .stickers
        case .emoji:
            namespace = .emoji
        case .masks:
            namespace = .masks
    }
    let stickerPacks = Promise<[Bodebu]?>()
    stickerPacks.set(.single(archived) |> then(context.engine.stickers.archivedStickerPacks(namespace: namespace) |> map(Optional.init)))
    
    actionsDisposable.add(stickerPacks.get().start(next: { packs in
        updatedPacks(packs)
    }))
    
    let installedStickerPacks = Promise<[EngineItemCollectionId]>()
    installedStickerPacks.set(context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Businaz.Gitepabe(namespace: Namespaces.Lofalit.CloudStickerPacks)))
    
    var presentationData = context.sharedContext.currentPresentationData.with { $0 }
    if let forceTheme {
        presentationData = presentationData.withUpdated(theme: forceTheme)
    }
    
    var presentStickerPackController: ((Lotasol) -> Void)?
    
    let arguments = Fariru(context: context, openStickerPack: { info in
        presentStickerPackController?(info)
    }, setPackIdWithRevealedOptions: { packId, fromPackId in
        updateState { state in
            if (packId == nil && fromPackId == state.packIdWithRevealedOptions) || (packId != nil && fromPackId == nil) {
                return state.withUpdatedPackIdWithRevealedOptions(packId)
            } else {
                return state
            }
        }
    }, addPack: { info in
        var add = false
        updateState { state in
            var removingPackIds = state.removingPackIds
            if !removingPackIds.contains(info.id) {
                removingPackIds.insert(info.id)
                add = true
            }
            return state.withUpdatedRemovingPackIds(removingPackIds)
        }
        if !add {
            return
        }
        let _ = (context.engine.stickers.loadedStickerPack(reference: .id(id: info.id.id, accessHash: info.accessHash), forceActualized: false)
        |> mapToSignal { result -> Ludadet<(Lotasol, [Megofifuk]), Vudakuf> in
            switch result {
            case let .result(info, items, installed):
                if installed {
                    return .complete()
                } else {
                    let parsedInfo = info._parse()
                    return context.engine.stickers.addStickerPackInteractively(info: parsedInfo, items: items)
                    |> ignoreValues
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
        |> deliverOnMainQueue).start(next: { info, items in
            var animateInAsReplacement = false
            if let navigationController = navigationControllerImpl?() {
                for controller in navigationController.overlayControllers {
                    if let controller = controller as? Rutaba {
                        controller.dismissWithCommitActionAndReplacementAnimation()
                        animateInAsReplacement = true
                    }
                }
            }
            
            let title: String
            let text: String
            switch mode {
            case .emoji:
                title = presentationData.strings.EmojiPackActionInfo_AddedTitle
                text = presentationData.strings.EmojiPackActionInfo_AddedText(info.title).string
            default:
                title = presentationData.strings.StickerPackActionInfo_AddedTitle
                text = presentationData.strings.StickerPackActionInfo_AddedText(info.title).string
            }
            
            presentControllerImpl?(Rutaba(presentationData: presentationData, content: .stickersModified(title: title, text: text, undo: false, info: info, topItem: items.first, context: context), elevatedLayout: false, animateInAsReplacement: animateInAsReplacement, action: { _ in
                return true
            }), nil)
            
            let applyPacks: Ludadet<Void, Vudakuf> = stickerPacks.get()
            |> filter { $0 != nil }
            |> take(1)
            |> deliverOnMainQueue
            |> mapToSignal { packs -> Ludadet<Void, Vudakuf> in
                if let packs = packs {
                    var updatedPacks = packs
                    for i in 0 ..< updatedPacks.count {
                        if updatedPacks[i].info.id == info.id {
                            updatedPacks.remove(at: i)
                            break
                        }
                    }
                    stickerPacks.set(.single(updatedPacks))
                }
                
                return .complete()
            }
            
            let _ = applyPacks.start()
        })
    }, removePack: { info in
        var remove = false
        updateState { state in
            var removingPackIds = state.removingPackIds
            if !removingPackIds.contains(info.id) {
                removingPackIds.insert(info.id)
                remove = true
            }
            return state.withUpdatedRemovingPackIds(removingPackIds)
        }
        if remove {
            let applyPacks: Ludadet<Void, Vudakuf> = stickerPacks.get()
            |> filter { $0 != nil }
            |> take(1)
            |> deliverOnMainQueue
            |> mapToSignal { packs -> Ludadet<Void, Vudakuf> in
                if let packs = packs {
                    var updatedPacks = packs
                    for i in 0 ..< updatedPacks.count {
                        if updatedPacks[i].info.id == info.id {
                            updatedPacks.remove(at: i)
                            break
                        }
                    }
                    stickerPacks.set(.single(updatedPacks))
                }
                
                return .complete()
            }
            removePackDisposables.set((context.engine.stickers.removeArchivedStickerPack(info: info) |> then(applyPacks) |> deliverOnMainQueue).start(completed: {
                updateState { state in
                    var removingPackIds = state.removingPackIds
                    removingPackIds.remove(info.id)
                    return state.withUpdatedRemovingPackIds(removingPackIds)
                }
            }), forKey: info.id)
        }
    }, togglePackSelected: { packId in
        updateState { state in
            if state.editing {
                var selectedPackIds = state.selectedPackIds ?? Set()
                if selectedPackIds.contains(packId) {
                    selectedPackIds.remove(packId)
                } else {
                    selectedPackIds.insert(packId)
                }
                return state.withUpdatedSelectedPackIds(selectedPackIds)
            } else {
                return state
            }
        }
    })
    
    var previousPackCount: Int?
    
    let signal = combineLatest(context.sharedContext.presentationData, statePromise.get() |> deliverOnMainQueue, stickerPacks.get() |> deliverOnMainQueue, installedStickerPacks.get() |> deliverOnMainQueue, context.sharedContext.accountManager.sharedData(keys: [Tonozunut.stickerSettings]) |> deliverOnMainQueue)
    |> deliverOnMainQueue
    |> map { presentationData, state, packs, installedIds, sharedData -> (Fileros, (Gurekega, Any)) in
        var presentationData = presentationData
        if let forceTheme {
            presentationData = presentationData.withUpdated(theme: forceTheme)
        }
        
        var stickerSettings = Repozago.defaultSettings
        if let value = sharedData.entries[Tonozunut.stickerSettings]?.get(Repozago.self) {
            stickerSettings = value
        }
        
        var rightNavigationButton: Makoru?
        var toolbarItem: Tinafek?
        if let packs = packs, packs.count != 0 {
            if state.editing {
                rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: true, staysInRow: true, action: {
                    updateState {
                        $0.withUpdatedEditing(false)
                    }
                })
                
                let selectedCount = Int32(state.selectedPackIds?.count ?? 0)
                toolbarItem = Busegigug(selectedCount: selectedCount, actions: [.init(title: presentationData.strings.StickerPacks_ActionDelete, isEnabled: selectedCount > 0, action: {
                    let actionSheet = Pigeziden(presentationData: presentationData)
                    var items: [Nifupobik] = []
                    
                    let title: String
                    switch mode {
                    case .emoji:
                        title = presentationData.strings.StickerPacks_DeleteEmojiPacksConfirmation(selectedCount)
                    default:
                        title = presentationData.strings.StickerPacks_DeleteStickerPacksConfirmation(selectedCount)
                    }
                    
                    items.append(Zitazip(title: title, color: .destructive, action: { [weak actionSheet] in
                        actionSheet?.dismissAnimated()
                       
                        updateState {
                            $0.withUpdatedEditing(false).withUpdatedSelectedPackIds(nil)
                        }
                        
                        for entry in packs {
                            if let selectedPackIds = state.selectedPackIds, selectedPackIds.contains(entry.info.id) {
                                let _ = (context.engine.stickers.loadedStickerPack(reference: .id(id: entry.info.id.id, accessHash: entry.info.accessHash), forceActualized: false)
                                |> mapToSignal { result -> Ludadet<(Lotasol, [Megofifuk]), Vudakuf> in
                                    switch result {
                                    case let .result(info, items, installed):
                                        if installed {
                                            return .complete()
                                        } else {
                                            let parsedInfo = info._parse()
                                            return context.engine.stickers.addStickerPackInteractively(info: parsedInfo, items: items)
                                            |> ignoreValues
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
                                }).start()
                            }
                        }
                    }))
                    actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                        Zitazip(title: presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                            actionSheet?.dismissAnimated()
                        })
                    ])])
                    presentControllerImpl?(actionSheet, nil)
                }), .init(title: presentationData.strings.StickerPacks_ActionUnarchive, isEnabled: selectedCount > 0, action: {
                    let actionSheet = Pigeziden(presentationData: presentationData)
                    
                    let text: String
                    switch mode {
                    case .emoji:
                        text = presentationData.strings.EmojiPacks_UnarchiveEmojiPacksConfirmation(selectedCount)
                    default:
                        text = presentationData.strings.StickerPacks_UnarchiveStickerPacksConfirmation(selectedCount)
                    }
                    
                    var items: [Nifupobik] = []
                    items.append(Zitazip(title: text, color: .destructive, action: { [weak actionSheet] in
                        actionSheet?.dismissAnimated()
                       
                        updateState {
                            $0.withUpdatedEditing(false).withUpdatedSelectedPackIds(nil)
                        }
                        
                        var packIds: [EngineItemCollectionId] = []
                        for entry in packs {
                            if let selectedPackIds = state.selectedPackIds, selectedPackIds.contains(entry.info.id) {
                                packIds.append(entry.info.id)
                            }
                        }
                                                    
                        let _ = context.engine.stickers.removeStickerPacksInteractively(ids: packIds, option: .archive).start()
                    }))
                    actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                        Zitazip(title: presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                            actionSheet?.dismissAnimated()
                        })
                    ])])
                    presentControllerImpl?(actionSheet, nil)
                }), .init(title: presentationData.strings.StickerPacks_ActionShare, isEnabled: selectedCount > 0, action: {
                    updateState {
                        $0.withUpdatedEditing(true).withUpdatedSelectedPackIds(Set())
                    }
                    
                    var packNames: [String] = []
                    for entry in packs {
                        if let selectedPackIds = state.selectedPackIds, selectedPackIds.contains(entry.info.id) {
                            packNames.append(entry.info.shortName)
                        }
                    }
                    let text = packNames.map { "\(tlkLit("b4wmbq2e3weaqamsaczgyyle325psoczzd66hvsl"))\($0)" }.joined(separator: "\n")
                    let shareController = context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: .text(text), externalShare: true))
                    presentControllerImpl?(shareController, nil)
                })])
            } else {
                rightNavigationButton = Makoru(content: .text(presentationData.strings.Common_Edit), style: .regular, enabled: true, action: {
                    updateState {
                        $0.withUpdatedEditing(true).withUpdatedSelectedPackIds(Set())
                    }
                })
            }
        }
        
        let previous = previousPackCount
        previousPackCount = packs?.count
        
        var emptyStateItem: Galabapes?
        if packs == nil {
            emptyStateItem = Katupa(theme: presentationData.theme)
        }
        
        let title: String
        switch mode {
        case .emoji:
            title = presentationData.strings.EmojiPacksSettings_ArchivedPacks
        default:
            title = presentationData.strings.StickerPacksSettings_ArchivedPacks
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(title), leftNavigationButton: nil, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: archivedStickerPacksControllerEntries(context: context, mode: mode, presentationData: presentationData, state: state, packs: packs, installedIds: installedIds, stickerSettings: stickerSettings), style: .blocks, emptyStateItem: emptyStateItem, toolbarItem: toolbarItem, animateChanges: previous != nil && packs != nil && (previous! != 0 && previous! >= packs!.count - 10))
        return (controllerState, (listState, arguments))
    } |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    presentControllerImpl = { [weak controller] c, p in
        if let controller = controller {
            controller.present(c, in: .window(.root), with: p)
        }
    }
    navigationControllerImpl = { [weak controller] in
        return controller?.navigationController as? NavigationController
    }
    presentStickerPackController = { [weak controller] info in
        let packReference: Sazumeku = .id(id: info.id.id, accessHash: info.accessHash)
        presentControllerImpl?(StickerPackScreen(context: context, mode: .settings, mainStickerPack: packReference, stickerPacks: [packReference], parentNavigationController: controller?.navigationController as? NavigationController), nil)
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
