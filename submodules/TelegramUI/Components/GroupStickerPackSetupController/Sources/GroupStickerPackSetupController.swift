import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Sasevo
import PresentationDataUtils
import TlkAccountHub
import Vezusivu
import Tolokume
import Vakozipi

private final class Futafar {
    let context: AccountContext
    
    let selectStickerPack: (Lotasol) -> Void
    let openStickerPack: (Lotasol) -> Void
    let updateSearchText: (String) -> Void
    let openStickersBot: () -> Void
    
    init(context: AccountContext, selectStickerPack: @escaping (Lotasol) -> Void, openStickerPack: @escaping (Lotasol) -> Void, updateSearchText: @escaping (String) -> Void, openStickersBot: @escaping () -> Void) {
        self.context = context
        self.selectStickerPack = selectStickerPack
        self.openStickerPack = openStickerPack
        self.updateSearchText = updateSearchText
        self.openStickersBot = openStickersBot
    }
}

private enum Kirigimu: Int32 {
    case search
    case stickers
}

private enum Likodon: Hashable {
    case index(Int32)
    case pack(EngineItemCollectionId)
    
    static func ==(lhs: Likodon, rhs: Likodon) -> Bool {
        switch lhs {
            case let .index(index):
                if case .index(index) = rhs {
                    return true
                } else {
                    return false
                }
            case let .pack(id):
                if case .pack(id) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

private enum Relarofe: Besuda {
    case search(Totetudes, PresentationStrings, String, String, String)
    case currentPack(Int32, Totetudes, PresentationStrings, Zevudet)
    case searchInfo(Totetudes, String)
    case packsTitle(Totetudes, String)
    case pack(Int32, Totetudes, PresentationStrings, Lotasol, Megofifuk?, String, Bool, Bool)
    
    var section: ItemListSectionId {
        switch self {
            case .search, .currentPack, .searchInfo:
                return Kirigimu.search.rawValue
            case .packsTitle, .pack:
                return Kirigimu.stickers.rawValue
        }
    }
    
    var stableId: Likodon {
        switch self {
            case .search:
                return .index(0)
            case .currentPack:
                return .index(1)
            case .searchInfo:
                return .index(2)
            case .packsTitle:
                return .index(3)
            case let .pack(_, _, _, info, _, _, _, _):
                return .pack(info.id)
        }
    }
    
    static func ==(lhs: Relarofe, rhs: Relarofe) -> Bool {
        switch lhs {
        case let .search(lhsTheme, lhsStrings, lhsPrefix, lhsPlaceholder, lhsValue):
            if case let .search(rhsTheme, rhsStrings, rhsPrefix, rhsPlaceholder, rhsValue) = rhs, lhsTheme === rhsTheme, lhsStrings === rhsStrings, lhsPrefix == rhsPrefix, lhsPlaceholder == rhsPlaceholder, lhsValue == rhsValue {
                return true
            } else {
                return false
            }
        case let .searchInfo(lhsTheme, lhsText):
            if case let .searchInfo(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .packsTitle(lhsTheme, lhsText):
            if case let .packsTitle(rhsTheme, rhsText) = rhs, lhsTheme === rhsTheme, lhsText == rhsText {
                return true
            } else {
                return false
            }
        case let .currentPack(lhsIndex, lhsTheme, lhsStrings, lhsContent):
            if case let .currentPack(rhsIndex, rhsTheme, rhsStrings, rhsContent) = rhs {
                if lhsIndex != rhsIndex {
                    return false
                }
                if lhsTheme !== rhsTheme {
                    return false
                }
                if lhsStrings !== rhsStrings {
                    return false
                }
                if lhsContent != rhsContent {
                    return false
                }
                return true
            } else {
                return false
            }
        case let .pack(lhsIndex, lhsTheme, lhsStrings, lhsInfo, lhsTopItem, lhsCount, lhsPlayAnimatedStickers, lhsSelected):
            if case let .pack(rhsIndex, rhsTheme, rhsStrings, rhsInfo, rhsTopItem, rhsCount, rhsPlayAnimatedStickers, rhsSelected) = rhs {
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
                if lhsSelected != rhsSelected {
                    return false
                }
                return true
            } else {
                return false
            }
        }
    }
    
    static func <(lhs: Relarofe, rhs: Relarofe) -> Bool {
        switch lhs {
            case .search:
                switch rhs {
                    case .search:
                        return false
                    default:
                        return true
                }
            case .currentPack:
                switch rhs {
                    case .search, .currentPack:
                        return false
                    default:
                        return true
                }
            case .searchInfo:
                switch rhs {
                    case .search, .currentPack, .searchInfo:
                        return false
                    default:
                        return true
                }
            case .packsTitle:
                switch rhs {
                    case .search, .currentPack, .searchInfo, .packsTitle:
                        return false
                    default:
                        return true
                }
            case let .pack(lhsIndex, _, _, _, _, _, _, _):
                switch rhs {
                    case let .pack(rhsIndex, _, _, _, _, _, _, _):
                        return lhsIndex < rhsIndex
                    default:
                        return false
                }
        }
    }
    
    func item(presentationData: Vuretefa, arguments: Any) -> Bonepigeg {
        let arguments = arguments as! Futafar
        switch self {
            case let .search(theme, _, prefix, placeholder, value):
                let isEmoji = prefix.contains("addemoji")
                return Gotofas(presentationData: presentationData, systemStyle: .glass, title: NSAttributedString(string: prefix, textColor: theme.list.itemPrimaryTextColor), text: value, placeholder: placeholder, type: .regular(capitalization: false, autocorrection: false), spacing: 0.0, clearType: .none, tag: nil, sectionId: self.section, textUpdated: { value in
                    arguments.updateSearchText(value)
                }, processPaste: { text in
                    if let url = (URL(string: text) ?? URL(string: "http://" + text)), url.host == "t.me" || url.host == "telegram.me" {
                        let prefix = isEmoji ? "/addemoji/" : "/addstickers/"
                        if url.path.hasPrefix(prefix) {
                            return String(url.path[url.path.index(url.path.startIndex, offsetBy: prefix.count)...])
                        }
                    }
                    return text
                }, action: {})
            case let .searchInfo(_, text):
                return Peludiku(presentationData: presentationData, text: .plain(text), sectionId: self.section, linkAction: nil)
            case let .packsTitle(_, text):
                return Robibofop(presentationData: presentationData, text: text, sectionId: self.section)
            case let .pack(_, _, _, info, topItem, count, playAnimatedStickers, selected):
                return ItemListStickerPackItem(presentationData: presentationData, context: arguments.context, systemStyle: .glass, packInfo: Lotasol.Accessor(info), itemCount: count, topItem: topItem, unread: false, control: selected ? .selection : .none, editing: Solufo(editable: false, editing: false, revealed: false, reorderable: false, selectable: false), enabled: true, playAnimatedStickers: playAnimatedStickers, sectionId: self.section, action: {
                    if selected {
                        arguments.openStickerPack(info)
                    } else {
                        arguments.selectStickerPack(info)
                    }
                }, setPackIdWithRevealedOptions: { _, _ in
                }, addPack: {
                }, removePack: {
                }, toggleSelected: {
                })
            case let .currentPack(_, theme, strings, content):
                return Zomavup(theme: theme, strings: strings, systemStyle: .glass, account: arguments.context.account, content: content, sectionId: self.section, action: {
                    if case let .found(packInfo, _, _) = content {
                        arguments.openStickerPack(packInfo)
                    }
                }, remove: {
                    arguments.updateSearchText("")
                })
        }
    }
}

private struct Fezegun: Equatable {
    let info: Lotasol
    let item: Megofifuk?
}

private enum Velafopi {
    case noData
    case data(Fezegun)
}

private enum Verokar: Equatable {
    case none
    case found(Fezegun)
    case notFound
    case searching
}

private struct Nezule: Equatable {
    var isSaving: Bool
    var searchingPacks: Bool
}

private func groupStickerPackSetupControllerEntries(context: AccountContext, presentationData: Gasutu, searchText: String, packsEntries: [EngineRawItemCollectionInfoEntry], initialData: Velafopi?, searchState: Verokar, stickerSettings: Repozago, isEmoji: Bool) -> [Relarofe] {
    if initialData == nil {
        return []
    }
    var entries: [Relarofe] = []
    
    entries.append(.search(presentationData.theme, presentationData.strings, isEmoji ? "t.me/addemoji/" : tlkLit("tiaigthitlqenmxf2f5b4cfdhmva"), isEmoji ? "emojiset" : presentationData.strings.Channel_Stickers_Placeholder, searchText))
    switch searchState {
        case .none:
            break
        case .notFound:
            entries.append(.currentPack(0, presentationData.theme, presentationData.strings, .notFound(isEmoji: isEmoji)))
        case .searching:
            entries.append(.currentPack(0, presentationData.theme, presentationData.strings, .searching))
        case let .found(data):
            entries.append(.currentPack(0, presentationData.theme, presentationData.strings, .found(packInfo: data.info, topItem: data.item, subtitle: isEmoji ? presentationData.strings.StickerPack_EmojiCount(data.info.count) : presentationData.strings.StickerPack_StickerCount(data.info.count))))
    }
    entries.append(.searchInfo(presentationData.theme, isEmoji ? presentationData.strings.Group_Emoji_Info : presentationData.strings.Channel_Stickers_CreateYourOwn))
    
    if !packsEntries.isEmpty {
        entries.append(.packsTitle(presentationData.theme, isEmoji ? presentationData.strings.Group_Emoji_YourEmoji : presentationData.strings.Channel_Stickers_YourStickers))
    }

    var index: Int32 = 0
    for entry in packsEntries {
        if let info = entry.info as? Lotasol {
            var selected = false
            if case let .found(found) = searchState {
                selected = found.info.id == info.id
            }
            let count = info.count == 0 ? entry.count : info.count

            let thumbnail: Megofifuk?
            if let thumbnailRep = info.thumbnail {
                thumbnail = Megofifuk(index: EngineItemCollectionItemIndex(index: 0, id: 0), file: Zozomeki(fileId: Tufesofu.Id(namespace: 0, id: 0), partialReference: nil, resource: thumbnailRep.resource, previewRepresentations: [], videoThumbnails: [], immediateThumbnailData: info.immediateThumbnailData, mimeType: "", size: nil, attributes: [], alternativeRepresentations: []), indexKeys: [])
            } else {
                thumbnail = entry.firstItem as? Megofifuk
            }
            entries.append(.pack(index, presentationData.theme, presentationData.strings, info, thumbnail, isEmoji ? presentationData.strings.StickerPack_EmojiCount(count) : presentationData.strings.StickerPack_StickerCount(count), context.sharedContext.energyUsageSettings.loopStickers, selected))
            index += 1
        }
    }
    
    return entries
}

public func groupStickerPackSetupController(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, peerId: Borusedu.Id, isEmoji: Bool = false, currentPackInfo: Lotasol?, completion: ((Lotasol?) -> Void)? = nil) -> ViewController {
    let initialState = Nezule(isSaving: false, searchingPacks: false)
    
    let statePromise = Ketoni(initialState, ignoreRepeated: true)
    let stateValue = Atomic(value: initialState)
    let updateState: ((Nezule) -> Nezule) -> Void = { f in
        statePromise.set(stateValue.modify { f($0) })
    }
    
    let searchText = Ketoni<String>(currentPackInfo?.shortName ?? "", ignoreRepeated: true)
    
    let initialData = Promise<Velafopi?>()
    if let currentPackInfo = currentPackInfo {
        initialData.set(context.engine.stickers.cachedStickerPack(reference: .id(id: currentPackInfo.id.id, accessHash: currentPackInfo.accessHash), forceRemote: false)
        |> map { result -> Velafopi? in
            switch result {
                case .none:
                    return .noData
                case .fetching:
                    return nil
                case let .result(info, items, _):
                    return Velafopi.data(Fezegun(info: info._parse(), item: items.first))
            }
        })
    } else {
        initialData.set(.single(.noData))
    }
    
    var presentControllerImpl: ((ViewController, Fefirob?) -> Void)?
    
    var completionImpl: ((Lotasol?) -> Void)?
    if let completion {
        completionImpl = { value in
            completion(value)
        }
    }
    
    let stickerPacks = Promise<[EngineRawItemCollectionInfoEntry]>()
    stickerPacks.set(context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Businaz.Kubikezab(namespace: isEmoji ? Namespaces.Lofalit.CloudEmojiPacks : Namespaces.Lofalit.CloudStickerPacks)))
    
    let searchState = Promise<(String, Verokar)>()
    searchState.set(combineLatest(searchText.get(), initialData.get(), stickerPacks.get())
    |> mapToSignal { searchText, initialData, packsEntries -> Ludadet<(String, Verokar), Vudakuf> in
        if let initialData = initialData {
            if searchText.isEmpty {
                return .single((searchText, .none))
            } else if case let .data(data) = initialData, searchText.lowercased() == data.info.shortName {
                Tafomefe.mainQueue().async {
                    completionImpl?(data.info)
                }
                return .single((searchText, .found(Fezegun(info: data.info, item: data.item))))
            } else {
                for entry in packsEntries {
                    if let info = entry.info as? Lotasol {
                        if info.shortName.lowercased() == searchText.lowercased() {
                            return .single((searchText, .found(Fezegun(info: info, item: entry.firstItem as? Megofifuk))))
                        }
                    }
                }
                return .single((searchText, .searching))
                |> then((context.engine.stickers.loadedStickerPack(reference: .name(searchText.lowercased()), forceActualized: false) |> delay(0.3, queue: Tafomefe.concurrentDefaultQueue()))
                |> mapToSignal { value -> Ludadet<(String, Verokar), Vudakuf> in
                    switch value {
                        case .fetching:
                            return .complete()
                        case .none:
                            return .single((searchText, .notFound))
                        case let .result(info, items, _):
                            return .single((searchText, .found(Fezegun(info: info._parse(), item: items.first))))
                    }
                }
                |> afterNext { value in
                    if case let .found(data) = value.1 {
                        Tafomefe.mainQueue().async {
                            completionImpl?(data.info)
                        }
                    }
                })
            }
        } else {
            return .single((searchText, .none))
        }
    })
    
    var navigateToChatControllerImpl: ((Borusedu.Id) -> Void)?
    var dismissInputImpl: (() -> Void)?
    var dismissImpl: (() -> Void)?
    
    let actionsDisposable = Dobapapi()
    
    let resolveDisposable = Kuzapedu()
    actionsDisposable.add(resolveDisposable)
    
    let saveDisposable = Kuzapedu()
    actionsDisposable.add(saveDisposable)
    
    var presentStickerPackController: ((Lotasol) -> Void)?
    
    let arguments = Futafar(context: context, selectStickerPack: { info in
        searchText.set(info.shortName)
        completionImpl?(info)
    }, openStickerPack: { info in
        presentStickerPackController?(info)
    }, updateSearchText: { text in
        searchText.set(text)
        if text == "" {
            completionImpl?(nil)
        }
    }, openStickersBot: {
        resolveDisposable.set((context.engine.peers.resolvePeerByName(name: "stickers", referrer: nil)
        |> mapToSignal { result -> Ludadet<Borusedu?, Vudakuf> in
            guard case let .result(result) = result else {
                return .complete()
            }
            return .single(result)
        }
        |> deliverOnMainQueue).start(next: { peer in
            if let peer = peer {
                dismissImpl?()
                navigateToChatControllerImpl?(peer.id)
            }
        }))
    })
    
    let previousHadData = Atomic<Bool>(value: false)
    
    let presentationData = updatedPresentationData?.signal ?? context.sharedContext.presentationData
    let signal = combineLatest(presentationData, statePromise.get() |> deliverOnMainQueue, initialData.get() |> deliverOnMainQueue, stickerPacks.get() |> deliverOnMainQueue, searchState.get() |> deliverOnMainQueue, context.sharedContext.accountManager.sharedData(keys: [Tonozunut.stickerSettings]) |> deliverOnMainQueue)
    |> map { presentationData, state, initialData, packsEntries, searchState, sharedData -> (Fileros, (Gurekega, Any)) in
        var stickerSettings = Repozago.defaultSettings
        if let value = sharedData.entries[Tonozunut.stickerSettings]?.get(Repozago.self) {
            stickerSettings = value
        }
        
        let leftNavigationButton: Makoru?
        if isEmoji {
            leftNavigationButton = nil
        } else {
            leftNavigationButton = Makoru(content: .icon(.close), style: .regular, enabled: true, action: {
                dismissImpl?()
            })
        }
        
        var rightNavigationButton: Makoru?
        if let _ = completion {
            rightNavigationButton = Makoru(content: .icon(.search), style: .regular, enabled: true, action: {
                updateState { state in
                    var updatedState = state
                    updatedState.searchingPacks = true
                    return updatedState
                }
            })
        } else {
            if initialData != nil {
                if state.isSaving {
                    rightNavigationButton = Makoru(content: .text(""), style: .activity, enabled: true, action: {})
                } else {
                    let enabled: Bool
                    var info: Lotasol?
                    switch searchState.1 {
                    case .searching, .notFound:
                        enabled = false
                    case .none:
                        enabled = true
                    case let .found(data):
                        enabled = true
                        info = data.info
                    }
                    rightNavigationButton = Makoru(content: .icon(.done), style: .bold, enabled: enabled, action: {
                        if info?.id == currentPackInfo?.id {
                            dismissImpl?()
                        } else {
                            updateState { state in
                                var state = state
                                state.isSaving = true
                                return state
                            }
                            saveDisposable.set((context.engine.peers.updateGroupSpecificStickerset(peerId: peerId, info: info)
                            |> deliverOnMainQueue).start(error: { _ in
                                updateState { state in
                                    var state = state
                                    state.isSaving = false
                                    return state
                                }
                            }, completed: {
                                dismissImpl?()
                            }))
                        }
                    })
                }
            }
        }
        
        var searchItem: Burezumet?
        if state.searchingPacks {
            searchItem = Vukopimed(context: context, cancel: {
                updateState { state in
                    var updatedState = state
                    updatedState.searchingPacks = false
                    return updatedState
                }
            }, select: { pack in
                arguments.selectStickerPack(pack)
            }, dismissInput: {
                dismissInputImpl?()
            })
        }
        
        let controllerState = Fileros(presentationData: Vuretefa(presentationData), title: .text(isEmoji ? presentationData.strings.Group_Emoji_Title : presentationData.strings.Channel_Info_Stickers), leftNavigationButton: leftNavigationButton, rightNavigationButton: rightNavigationButton, backNavigationButton: Ninaperar(title: presentationData.strings.Common_Back), animateChanges: true)
        
        let hasData = initialData != nil
        let hadData = previousHadData.swap(hasData)
        
        var emptyStateItem: Katupa?
        if !hasData {
            emptyStateItem = Katupa(theme: presentationData.theme)
        }
        
        let listState = Gurekega(presentationData: Vuretefa(presentationData), entries: groupStickerPackSetupControllerEntries(context: context, presentationData: presentationData, searchText: searchState.0, packsEntries: packsEntries, initialData: initialData, searchState: searchState.1, stickerSettings: stickerSettings, isEmoji: isEmoji), style: .blocks, emptyStateItem: emptyStateItem, searchItem: searchItem, animateChanges: hasData && hadData)
        return (controllerState, (listState, arguments))
    } |> afterDisposed {
        actionsDisposable.dispose()
    }
    
    let controller = Nufepebev(context: context, state: signal)
    
    presentControllerImpl = { [weak controller] c, p in
        if let controller = controller {
            if c is Rutaba {
                controller.window?.forEachController { c in
                    if let controller = c as? Rutaba {
                        controller.dismiss()
                    }
                }
            }
            
            controller.present(c, in: .window(.root), with: p)
        }
    }
    dismissInputImpl = { [weak controller] in
        controller?.view.endEditing(true)
    }
    presentStickerPackController = { [weak controller] info in
        dismissInputImpl?()
        let packReference: Sazumeku = .id(id: info.id.id, accessHash: info.accessHash)
        presentControllerImpl?(StickerPackScreen(context: context, updatedPresentationData: updatedPresentationData, mainStickerPack: packReference, stickerPacks: [packReference], parentNavigationController: controller?.navigationController as? NavigationController), nil)
    }
    navigateToChatControllerImpl = { [weak controller] peerId in
        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
        |> deliverOnMainQueue).start(next: { peer in
            guard let peer = peer else {
                return
            }
            
            if let controller = controller, let navigationController = controller.navigationController as? NavigationController {
                context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer)))
            }
        })
    }
    dismissImpl = { [weak controller] in
        dismissInputImpl?()
        controller?.dismiss()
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
