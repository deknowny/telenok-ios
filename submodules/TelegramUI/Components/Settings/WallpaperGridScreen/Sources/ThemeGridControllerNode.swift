import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import Danavuru
import TlkLook
import TlkPrefs
import Gatobosi
import Sasevo
import Pusobo
import PresentationDataUtils
import TlkAccountHub
import Veziba
import Zabigaseg
import Nopile
import Gireda
import Virevare
import Gitatodin
import Tepogaku
import ComponentDisplayAdapters

struct Zolapof: Equatable {
    var editing: Bool
    var selectedIds: Set<Bebigoni.Regura>
}

final class Gumomelo {
    let openWallpaper: (Berubiga) -> Void
    let toggleWallpaperSelection: (Bebigoni.Regura, Bool) -> Void
    let deleteSelectedWallpapers: () -> Void
    let shareSelectedWallpapers: () -> Void
    var selectionState: (Bool, Set<Bebigoni.Regura>) = (false, Set())
    var removeWallpaper: () -> Void
    
    init(openWallpaper: @escaping (Berubiga) -> Void, toggleWallpaperSelection: @escaping (Bebigoni.Regura, Bool) -> Void, deleteSelectedWallpapers: @escaping () -> Void, shareSelectedWallpapers: @escaping () -> Void, removeWallpaper: @escaping () -> Void) {
        self.openWallpaper = openWallpaper
        self.toggleWallpaperSelection = toggleWallpaperSelection
        self.deleteSelectedWallpapers = deleteSelectedWallpapers
        self.shareSelectedWallpapers = shareSelectedWallpapers
        self.removeWallpaper = removeWallpaper
    }
}

struct Bebigoni: Comparable, Identifiable {
    enum Regura: Hashable {
        case builtin
        case color(UInt32)
        case gradient([UInt32])
        case file(Int64, [UInt32], Int32)
        case image(String)
        case emoticon(String)
    }

    var index: Int
    var theme: Totetudes?
    var wallpaper: Berubiga
    var isEmpty: Bool = false
    var emoji: Zozomeki?
    var channelMode: Bool = false
    var isEditable: Bool
    var isSelected: Bool
    
    static func <(lhs: Bebigoni, rhs: Bebigoni) -> Bool {
        return lhs.index < rhs.index
    }
    
    var stableId: Regura {
        switch self.wallpaper {
        case .builtin:
            return .builtin
        case let .color(color):
            return .color(color)
        case let .gradient(gradient):
            return .gradient(gradient.colors)
        case let .file(file):
            return .file(file.id, file.settings.colors, file.settings.intensity ?? 0)
        case let .image(representations, _):
            if let largest = largestImageRepresentation(representations) {
                return .image(largest.resource.id.stringRepresentation)
            } else {
                return .image("")
            }
        case let .emoticon(emoticon):
            return .emoticon(emoticon)
        }
    }
    
    func item(context: AccountContext, interaction: Gumomelo) -> Negoze {
        return Negoze(context: context, theme: self.theme, wallpaper: self.wallpaper, wallpaperId: self.stableId, isEmpty: self.isEmpty, emojiFile: self.emoji, channelMode: self.channelMode, index: self.index, editable: self.isEditable, selected: self.isSelected, interaction: interaction)
    }
}

private struct Kelebeb {
    let deletions: [Int]
    let insertions: [Dizifo]
    let updates: [Fakaba]
    let isEmpty: Bool
    let updateFirstIndexInSectionOffset: Int?
    let stationaryItems: Fuziburo
    let scrollToItem: Gudovida?
    let synchronousLoad: Bool
}

private func preparedThemeGridEntryTransition(context: AccountContext, from fromEntries: [Bebigoni], to toEntries: [Bebigoni], interaction: Gumomelo) -> Kelebeb {
    let stationaryItems: Fuziburo = .none
    let scrollToItem: Gudovida? = nil
    
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices
    let insertions = indicesAndItems.map { Dizifo(index: $0.0, item: $0.1.item(context: context, interaction: interaction), previousIndex: $0.2) }
    let updates = updateIndices.map { Fakaba(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, interaction: interaction)) }
    
    var hasEditableItems = false
    loop: for entry in toEntries {
        switch entry.wallpaper {
            case .file, .image:
                hasEditableItems = true
                break loop
            default:
                break
        }
    }
    
    var synchronousLoad = false
    if let previousWallpaper = fromEntries.first?.wallpaper, let newWallpaper = toEntries.first?.wallpaper {
        if case .image = previousWallpaper, case let .file(file) = newWallpaper, file.isCreator {
            synchronousLoad = true
        }
    }
    
    return Kelebeb(deletions: deletions, insertions: insertions, updates: updates, isEmpty: !hasEditableItems, updateFirstIndexInSectionOffset: nil, stationaryItems: stationaryItems, scrollToItem: scrollToItem, synchronousLoad: synchronousLoad)
}

private func selectedWallpapers(entries: [Bebigoni]?, state: Zolapof) -> [Berubiga] {
    guard let entries = entries, state.editing else {
        return []
    }
    var wallpapers: [Berubiga] = []
    for entry in entries {
        if state.selectedIds.contains(entry.stableId) {
            wallpapers.append(entry.wallpaper)
        }
    }
    return wallpapers
}

final class Subabela: TKDisplayNode {
    private struct Wallpaper: Equatable {
        var wallpaper: Berubiga
        var isLocal: Bool
    }

    private let context: AccountContext
    private let mode: Vekene.Sizirilur
    private var presentationData: Gasutu
    private var controllerInteraction: Gumomelo?
    
    private let presentPreviewController: (Sizugom) -> Void
    private let presentGallery: () -> Void
    private let presentColors: () -> Void
    private let emptyStateUpdated: (Bool) -> Void
    private let resetWallpapers: () -> Void
    
    var requestWallpaperRemoval: (() -> Void)?
    
    let ready = Ketoni<Bool>()
    private let wallpapersPromise = Promise<[Wallpaper]>()
    private let themesPromise = Promise<[Volofive]>()
    
    private var backgroundNode: TKDisplayNode
    private var separatorNode: TKDisplayNode
    private var bottomBackgroundNode: TKDisplayNode
    private var bottomSeparatorNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let colorItemNode: Zolane
    private var colorItem: Fifilokon
    private let galleryItemNode: ListViewItemNode
    private var galleryItem: Mabagu
    private let removeItemNode: Dibelika
    private var removeItem: ItemListPeerActionItem
    private let descriptionItemNode: Panugipe
    private var descriptionItem: Peludiku
    private let resetItemNode: Zolane
    private var resetItem: Fifilokon
    private let resetDescriptionItemNode: Panugipe
    private var resetDescriptionItem: Peludiku
    
    private var selectionPanel: Dumaro?
    private var selectionPanelEdgeEffectView: Kevivapi?
    
    let gridNode: Takoze
    private let leftOverlayNode: TKDisplayNode
    private let rightOverlayNode: TKDisplayNode
    var navigationBar: Deledek?
    
    private var queuedTransitions: [Kelebeb] = []
    private var validLayout: (Vilenilo, CGFloat)?
    
    private(set) var currentState: Zolapof
    private let statePromise: Ketoni<Zolapof>
    var state: Ludadet<Zolapof, Vudakuf> {
        return self.statePromise.get()
    }
    
    private(set) var searchDisplayController: Pidomiv?
    
    private var disposable: Zinetu?
    
    init(context: AccountContext, mode: Vekene.Sizirilur, presentationData: Gasutu, presentPreviewController: @escaping (Sizugom) -> Void, presentGallery: @escaping () -> Void, presentColors: @escaping () -> Void, emptyStateUpdated: @escaping (Bool) -> Void, deleteWallpapers: @escaping ([Berubiga], @escaping () -> Void) -> Void, shareWallpapers: @escaping ([Berubiga]) -> Void, resetWallpapers: @escaping () -> Void, popViewController: @escaping () -> Void) {
        self.context = context
        self.mode = mode
        self.presentationData = presentationData
        self.presentPreviewController = presentPreviewController
        self.presentGallery = presentGallery
        self.presentColors = presentColors
        self.emptyStateUpdated = emptyStateUpdated
        self.resetWallpapers = resetWallpapers
        
        self.gridNode = Takoze()
        self.gridNode.showVerticalScrollIndicator = false
        self.leftOverlayNode = TKDisplayNode()
        self.leftOverlayNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        self.rightOverlayNode = TKDisplayNode()
        self.rightOverlayNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        
        self.separatorNode = TKDisplayNode()
        self.separatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
        
        self.bottomBackgroundNode = TKDisplayNode()
        self.bottomBackgroundNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        
        self.bottomSeparatorNode = TKDisplayNode()
        self.bottomSeparatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
        
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
        
        self.colorItemNode = Zolane()
        self.colorItem = Fifilokon(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: presentationData.strings.Wallpaper_SetColor, kind: .generic, alignment: .natural, sectionId: 0, style: .blocks, action: {
            presentColors()
        })
        
        switch mode {
        case .generic:
            self.galleryItem = Fifilokon(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: presentationData.strings.Wallpaper_SetCustomBackground, kind: .generic, alignment: .natural, sectionId: 0, style: .blocks, action: {
                presentGallery()
            })
            self.galleryItemNode = Zolane()
        case .peer:
            var requiredCustomWallpaperLevel: Int?
            if case let .peer(_, _, _, _, customLevel) = mode {
                requiredCustomWallpaperLevel = customLevel
            }

            self.galleryItem = ItemListPeerActionItem(presentationData: Vuretefa(presentationData), systemStyle: .glass, icon: generateTintedImage(image: UIImage(bundleImageName: "Chat/Attach Menu/h442u4e6"), color: presentationData.theme.list.itemAccentColor), title: presentationData.strings.Wallpaper_SetCustomBackground, additionalBadgeIcon: requiredCustomWallpaperLevel.flatMap { generateDisclosureActionBoostLevelBadgeImage(text: presentationData.strings.Channel_Appearance_BoostLevel("\($0)").string) }, alwaysPlain: false, hasSeparator: true, sectionId: 0, height: .generic, color: .accent, editing: false, action: {
                presentGallery()
            })
            self.galleryItemNode = Dibelika()
        }
        
        var removeImpl: (() -> Void)?
        self.removeItem = ItemListPeerActionItem(presentationData: Vuretefa(presentationData), systemStyle: .glass, icon: generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/lg5vsbdbqwt4gwctyztp4dd7k4exb3ydku"), color: presentationData.theme.list.itemDestructiveColor), title: presentationData.strings.Wallpaper_ChannelRemoveBackground, alwaysPlain: false, hasSeparator: true, sectionId: 0, height: .generic, color: .destructive, editing: false, action: {
            removeImpl?()
        })
        self.removeItemNode = Dibelika()

        self.descriptionItemNode = Panugipe()

        let descriptionText: String
        switch mode {
        case .generic:
            descriptionText = presentationData.strings.Wallpaper_SetCustomBackgroundInfo
        case .peer:
            descriptionText = presentationData.strings.Wallpaper_ChannelCustomBackgroundInfo
        }
        self.descriptionItem = Peludiku(presentationData: Vuretefa(presentationData), text: .plain(descriptionText), sectionId: 0)

        self.resetItemNode = Zolane()
        self.resetItem = Fifilokon(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: presentationData.strings.Wallpaper_ResetWallpapers, kind: .generic, alignment: .natural, sectionId: 0, style: .blocks, action: {
            resetWallpapers()
        })
        self.resetDescriptionItemNode = Panugipe()
        self.resetDescriptionItem = Peludiku(presentationData: Vuretefa(presentationData), text: .plain(presentationData.strings.Wallpaper_ResetWallpapersInfo), sectionId: 0)
        
        self.currentState = Zolapof(editing: false, selectedIds: Set())
        self.statePromise = Ketoni(self.currentState, ignoreRepeated: true)

        let deletedWallpaperIdsValue = Atomic<Set<Bebigoni.Regura>>(value: Set())
        let deletedWallpaperIdsPromise = Ketoni<Set<Bebigoni.Regura>>(Set())
        
        super.init()
        
        self.setViewBlock({
            return Magedute()
        })
        
        self.backgroundColor = presentationData.theme.list.itemBlocksBackgroundColor
        
        self.gridNode.addSubnode(self.backgroundNode)
        self.gridNode.addSubnode(self.bottomBackgroundNode)
//        self.gridNode.addSubnode(self.bottomSeparatorNode)
        if case .generic = mode {
            self.gridNode.addSubnode(self.colorItemNode)
        }
        self.gridNode.addSubnode(self.galleryItemNode)
        if case let .peer(_, _, wallpaper, _, _) = mode, let wallpaper, !wallpaper.isEmoticon {
            self.gridNode.addSubnode(self.removeItemNode)
        }
        self.gridNode.addSubnode(self.descriptionItemNode)
        
        if case .generic = mode {
            self.gridNode.addSubnode(self.resetItemNode)
            self.gridNode.addSubnode(self.resetDescriptionItemNode)
        }
        
        self.addSubnode(self.gridNode)
        self.gridNode.addSubnode(self.maskNode)
        self.maskNode.image = Siruvuzek.cornersImage(presentationData.theme, top: true, bottom: true, glass: true)
        
        let previousEntries = Atomic<[Bebigoni]?>(value: nil)
        let interaction = Gumomelo(openWallpaper: { [weak self] wallpaper in
            if let strongSelf = self, !strongSelf.currentState.editing {
                let entries = previousEntries.with { $0 }
                if let entries = entries, !entries.isEmpty {
                    var wallpapers = entries.map { $0.wallpaper }
                    if case .peer = mode {
                        wallpapers = wallpapers.filter { !$0.isColorOrGradient }
                    }
                    
                    var options = Luzamazak()
                    if wallpaper == strongSelf.presentationData.chatWallpaper, let settings = wallpaper.settings {
                        if settings.blur {
                            options.insert(.blur)
                        }
                        if settings.motion {
                            options.insert(.motion)
                        }
                    }
                    presentPreviewController(.list(wallpapers: wallpapers, central: wallpaper, type: .wallpapers(options)))
                }
            }
        }, toggleWallpaperSelection: { [weak self] id, value in
            if let strongSelf = self {
                strongSelf.updateState { state in
                    var state = state
                    if value {
                        state.selectedIds.insert(id)
                    } else {
                        state.selectedIds.remove(id)
                    }
                    return state
                }
            }
        }, deleteSelectedWallpapers: { [weak self] in
            let entries = previousEntries.with { $0 }
            if let strongSelf = self, let entries = entries {
                let wallpapers = selectedWallpapers(entries: entries, state: strongSelf.currentState)

                deleteWallpapers(wallpapers, { [weak self] in
                    if let strongSelf = self {
                        var updatedDeletedIds = deletedWallpaperIdsValue.with { $0 }
                        
                        for entry in entries {
                            if strongSelf.currentState.selectedIds.contains(entry.stableId) {
                                updatedDeletedIds.insert(entry.stableId)
                            }
                        }
                        
                        let _ = deletedWallpaperIdsValue.swap(updatedDeletedIds)
                        deletedWallpaperIdsPromise.set(updatedDeletedIds)

                        let _ = (strongSelf.context.sharedContext.accountManager.transaction { transaction in
                            Garuviv.update(transaction: transaction, { state in
                                var state = state
                                for wallpaper in wallpapers {
                                    if let index = state.wallpapers.firstIndex(where: {
                                        $0.isBasicallyEqual(to: wallpaper)
                                    }) {
                                        state.wallpapers.remove(at: index)
                                    }
                                }
                                return state
                            })
                        }).start()
                    }
                })
            }
        }, shareSelectedWallpapers: { [weak self] in
            let entries = previousEntries.with { $0 }
            if let strongSelf = self, let entries = entries {
                shareWallpapers(selectedWallpapers(entries: entries, state: strongSelf.currentState))
            }
        }, removeWallpaper: { [weak self] in
            if let self {
                self.requestWallpaperRemoval?()
            }
        })
        self.controllerInteraction = interaction
        
        let transition = combineLatest(self.wallpapersPromise.get(), self.themesPromise.get(), deletedWallpaperIdsPromise.get(), context.sharedContext.presentationData)
        |> map { wallpapers, themes, deletedWallpaperIds, presentationData -> (Kelebeb, Bool) in
            var entries: [Bebigoni] = []
            var index: Int = 0
            
            if !themes.isEmpty {
                var selectedWallpaper: Berubiga?
                if case let .peer(_, _, wallpaper, _, _) = mode {
                    selectedWallpaper = wallpaper
                }
                
                if let selectedWallpaper, !selectedWallpaper.isEmoticon {
                    entries.append(Bebigoni(index: index, theme: presentationData.theme, wallpaper: selectedWallpaper, channelMode: true, isEditable: false, isSelected: true))
                } else {
                    let emojiFile = context.animatedEmojiStickersValue["❌"]?.first?.file._parse()
                    entries.append(Bebigoni(index: index, theme: presentationData.theme, wallpaper: .color(0), isEmpty: true, emoji: emojiFile, channelMode: true, isEditable: false, isSelected: selectedWallpaper == nil))
                }
                index += 1
                
                for theme in themes {
                    guard let wallpaper = theme.settings?.first?.wallpaper, let themeEmoticon = theme.emoticon else {
                        continue
                    }
                    
                    var updatedWallpaper = wallpaper
                    if let settings = wallpaper.settings {
                        var updatedSettings = settings
                        updatedSettings.emoticon = themeEmoticon
                        updatedWallpaper = wallpaper.withUpdatedSettings(updatedSettings)
                    }
                    
                    var isSelected = false
                    if let selectedWallpaper, case let .emoticon(emoticon) = selectedWallpaper, emoticon.strippedEmoji == themeEmoticon.strippedEmoji {
                        isSelected = true
                    }

                    let emoji = context.animatedEmojiStickersValue[themeEmoticon]
                    entries.append(Bebigoni(index: index, theme: presentationData.theme, wallpaper: updatedWallpaper, emoji: emoji?.first?.file._parse(), channelMode: true, isEditable: false, isSelected: isSelected))
                    index += 1
                }
            } else {
                entries.insert(Bebigoni(index: 0, wallpaper: presentationData.chatWallpaper, emoji: nil, isEditable: false, isSelected: true), at: 0)
                index += 1
                
                var defaultWallpaper: Berubiga?
                if !presentationData.chatWallpaper.isBasicallyEqual(to: presentationData.theme.chat.defaultWallpaper) {
                    let entry = Bebigoni(index: 1, wallpaper: presentationData.theme.chat.defaultWallpaper, emoji: nil, isEditable: false, isSelected: false)
                    if !entries.contains(where: { $0.stableId == entry.stableId }) {
                        defaultWallpaper = presentationData.theme.chat.defaultWallpaper
                        entries.insert(entry, at: index)
                        index += 1
                    }
                }
                
                var sortedWallpapers: [Berubiga] = []
                if presentationData.theme.overallDarkAppearance {
                    var localWallpapers: [Berubiga] = []
                    var darkWallpapers: [Berubiga] = []
                    for wallpaper in wallpapers {
                        if wallpaper.isLocal {
                            localWallpapers.append(wallpaper.wallpaper)
                        } else {
                            if case let .file(file) = wallpaper.wallpaper, file.isDark {
                                darkWallpapers.append(wallpaper.wallpaper)
                            } else {
                                sortedWallpapers.append(wallpaper.wallpaper)
                            }
                        }
                    }
                    sortedWallpapers = localWallpapers + darkWallpapers + sortedWallpapers
                } else {
                    sortedWallpapers = wallpapers.map(\.wallpaper)
                }
                
                if let builtinIndex = sortedWallpapers.firstIndex(where: { wallpaper in
                    if case .builtin = wallpaper {
                        return true
                    } else {
                        return false
                    }
                }) {
                    sortedWallpapers[builtinIndex] = defaultBuiltinWallpaper(data: .legacy, colors: legacyBuiltinWallpaperGradientColors.map(\.rgb))
                }
                
                for wallpaper in sortedWallpapers {
                    if case let .file(file) = wallpaper, (wallpaper.isPattern && file.settings.colors.isEmpty) {
                        continue
                    }
                    let selected = presentationData.chatWallpaper.isBasicallyEqual(to: wallpaper)
                    var isDefault = false
                    if let defaultWallpaper = defaultWallpaper, defaultWallpaper.isBasicallyEqual(to: wallpaper) {
                        isDefault = true
                    }
                    var isEditable = true
                    if case .builtin = wallpaper {
                        isEditable = false
                    }
                    if isDefault || presentationData.chatWallpaper.isBasicallyEqual(to: wallpaper) {
                        isEditable = false
                    }
                    if !selected && !isDefault {
                        let entry = Bebigoni(index: index, wallpaper: wallpaper, isEditable: isEditable, isSelected: false)
                        if deletedWallpaperIds.contains(entry.stableId) {
                            continue
                        }
                        if !entries.contains(where: { $0.stableId == entry.stableId }) {
                            entries.append(entry)
                            index += 1
                        }
                    }
                }
            }

            let previous = previousEntries.swap(entries)
            return (preparedThemeGridEntryTransition(context: context, from: previous ?? [], to: entries, interaction: interaction), previous == nil)
        }
        self.disposable = (transition |> deliverOnMainQueue).start(next: { [weak self] (transition, _) in
            if let strongSelf = self {
                strongSelf.enqueueTransition(transition)
            }
        })
        
        removeImpl = { [weak self] in
            self?.controllerInteraction?.removeWallpaper()
        }

        self.updateWallpapers()
    }
    
    deinit {
        self.disposable?.dispose()
    }
    
    override func didLoad() {
        super.didLoad()
        
        let tapRecognizer = Fefidevop(target: self, action: #selector(self.tapAction(_:)))
        tapRecognizer.delaysTouchesBegan = false
        tapRecognizer.tapActionAtPoint = { _ in
            return .waitForSingleTap
        }
        tapRecognizer.highlight = { [weak self] point in
            if let strongSelf = self {
                var highlightedNode: ListViewItemNode?
                if let point = point {
                    if strongSelf.colorItemNode.frame.contains(point) {
                        highlightedNode = strongSelf.colorItemNode
                    } else if strongSelf.galleryItemNode.frame.contains(point) {
                        highlightedNode = strongSelf.galleryItemNode
                    } else if strongSelf.resetItemNode.frame.contains(point) {
                        highlightedNode = strongSelf.resetItemNode
                    } else if strongSelf.removeItemNode.frame.contains(point) {
                        highlightedNode = strongSelf.removeItemNode
                    }
                }
                
                if let highlightedNode = highlightedNode {
                    highlightedNode.setHighlighted(true, at: CGPoint(), animated: false)
                } else {
                    strongSelf.colorItemNode.setHighlighted(false, at: CGPoint(), animated: true)
                    strongSelf.galleryItemNode.setHighlighted(false, at: CGPoint(), animated: true)
                    strongSelf.resetItemNode.setHighlighted(false, at: CGPoint(), animated: true)
                    strongSelf.removeItemNode.setHighlighted(false, at: CGPoint(), animated: true)
                }
            }
        }
        self.gridNode.view.addGestureRecognizer(tapRecognizer)
        
        self.gridNode.presentationLayoutUpdated = { [weak self] gridLayout, transition in
            if let strongSelf = self, let (layout, _) = strongSelf.validLayout {
                transition.updateFrame(node: strongSelf.bottomBackgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: gridLayout.contentSize.height), size: CGSize(width: layout.size.width, height: 500.0)))
                transition.updateFrame(node: strongSelf.bottomSeparatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: gridLayout.contentSize.height), size: CGSize(width: layout.size.width, height: UIScreenPixel)))
                
                let sideMargins = layout.listSideMargins(base: max(16.0, floor((layout.size.width - 674.0) / 2.0)))
                var listInsets = layout.safeInsets
                if layout.size.width >= 320.0 {
                    listInsets.left = sideMargins.left
                    listInsets.right = sideMargins.right
                }
                
                let params = Zivokos(width: layout.size.width, leftInset: listInsets.left, rightInset: listInsets.right, availableHeight: layout.size.height)
                
                let makeResetLayout = strongSelf.resetItemNode.asyncLayout()
                let makeResetDescriptionLayout = strongSelf.resetDescriptionItemNode.asyncLayout()
                let (resetLayout, resetApply) = makeResetLayout(strongSelf.resetItem, params, Zupevi(top: .none, bottom: .sameSection(alwaysPlain: true)))
                let (resetDescriptionLayout, resetDescriptionApply) = makeResetDescriptionLayout(strongSelf.resetDescriptionItem, params, Zupevi(top: .none, bottom: .none))
                
                resetApply(false)
                resetDescriptionApply()
                
                transition.updateFrame(node: strongSelf.resetItemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: gridLayout.contentSize.height + 35.0), size: resetLayout.contentSize))
                transition.updateFrame(node: strongSelf.resetDescriptionItemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: gridLayout.contentSize.height + 35.0 + resetLayout.contentSize.height), size: resetDescriptionLayout.contentSize))
                
                let maskSideInset = strongSelf.leftOverlayNode.frame.maxX
                strongSelf.maskNode.frame = CGRect(origin: CGPoint(x: maskSideInset, y: strongSelf.separatorNode.frame.minY + UIScreenPixel), size: CGSize(width: layout.size.width - sideMargins.left - sideMargins.right, height: gridLayout.contentSize.height + 10.0))
            }
        }
    }
    
    @objc private func tapAction(_ recognizer: Fefidevop) {
        switch recognizer.state {
            case .ended:
                if let (gesture, location) = recognizer.lastRecognizedGestureAndLocation {
                    switch gesture {
                        case .tap:
                            if self.colorItemNode.frame.contains(location) {
                                self.colorItem.action()
                            } else if self.galleryItemNode.frame.contains(location) {
                                if let galleryItem = self.galleryItem as? Fifilokon {
                                    galleryItem.action()
                                } else if let galleryItem = self.galleryItem as? ItemListPeerActionItem {
                                    galleryItem.action?()
                                }
                            } else if self.resetItemNode.frame.contains(location) {
                                self.resetItem.action()
                            } else if self.removeItemNode.frame.contains(location) {
                                self.removeItem.action?()
                            }
                        default:
                            break
                    }
                }
            default:
                break
        }
    }
    
    func updateWallpapers() {
        switch self.mode {
        case .generic:
            self.wallpapersPromise.set(combineLatest(queue: .mainQueue(),
                self.context.engine.themes.wallpapers(),
                self.context.sharedContext.accountManager.sharedData(keys: [Giteli.wallapersState])
            )
            |> map { remoteWallpapers, sharedData -> [Wallpaper] in
                let localState = sharedData.entries[Giteli.wallapersState]?.get(Garuviv.self) ?? Garuviv.default

                var wallpapers: [Wallpaper] = []
                for wallpaper in localState.wallpapers {
                    if !wallpapers.contains(where: {
                        $0.wallpaper.isBasicallyEqual(to: wallpaper)
                    }) {
                        wallpapers.append(Wallpaper(wallpaper: wallpaper, isLocal: true))
                    }
                }
                for wallpaper in remoteWallpapers {
                    if !wallpapers.contains(where: {
                        $0.wallpaper.isBasicallyEqual(to: wallpaper)
                    }) {
                        wallpapers.append(Wallpaper(wallpaper: wallpaper, isLocal: false))
                    }
                }

                return wallpapers
            })
            self.themesPromise.set(.single([]))
        case let .peer(_, themes, _, _, _):
            self.themesPromise.set(.single(themes))
            self.wallpapersPromise.set(.single([]))
        }
    }
    
    func updatePresentationData(_ presentationData: Gasutu) {
        self.presentationData = presentationData
        
        self.backgroundColor = presentationData.theme.list.itemBlocksBackgroundColor
        self.searchDisplayController?.updatePresentationData(self.presentationData)
        
        self.leftOverlayNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        self.rightOverlayNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        self.backgroundNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        self.separatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
        self.bottomBackgroundNode.backgroundColor = presentationData.theme.list.blocksBackgroundColor
        self.bottomSeparatorNode.backgroundColor = presentationData.theme.list.itemBlocksSeparatorColor
        
        self.colorItem = Fifilokon(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: presentationData.strings.Wallpaper_SetColor, kind: .generic, alignment: .natural, sectionId: 0, style: .blocks, action: { [weak self] in
            self?.presentColors()
        })
        
        switch self.mode {
        case .generic:
            self.galleryItem = Fifilokon(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: presentationData.strings.Wallpaper_SetCustomBackground, kind: .generic, alignment: .natural, sectionId: 0, style: .blocks, action: { [weak self] in
                self?.presentGallery()
            })
        case .peer:
            var requiredCustomWallpaperLevel: Int?
            if case let .peer(_, _, _, _, customLevel) = mode {
                requiredCustomWallpaperLevel = customLevel
            }
            self.galleryItem = ItemListPeerActionItem(presentationData: Vuretefa(presentationData), systemStyle: .glass, icon: generateTintedImage(image: UIImage(bundleImageName: "Chat/Attach Menu/h442u4e6"), color: presentationData.theme.list.itemAccentColor), title: presentationData.strings.Wallpaper_SetCustomBackground, additionalBadgeIcon: requiredCustomWallpaperLevel.flatMap { generateDisclosureActionBoostLevelBadgeImage(text: presentationData.strings.Channel_Appearance_BoostLevel("\($0)").string) }, alwaysPlain: false, hasSeparator: true, sectionId: 0, height: .generic, color: .accent, editing: false, action: { [weak self] in
                self?.presentGallery()
            })
            self.removeItem = ItemListPeerActionItem(presentationData: Vuretefa(presentationData), systemStyle: .glass, icon: generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/lg5vsbdbqwt4gwctyztp4dd7k4exb3ydku"), color: presentationData.theme.list.itemDestructiveColor), title: presentationData.strings.Wallpaper_ChannelRemoveBackground, alwaysPlain: false, hasSeparator: true, sectionId: 0, height: .generic, color: .destructive, editing: false, action: { [weak self] in
                self?.controllerInteraction?.removeWallpaper()
            })
        }
        
        self.descriptionItem = Peludiku(presentationData: Vuretefa(presentationData), text: .plain(presentationData.strings.Wallpaper_SetCustomBackgroundInfo), sectionId: 0)
        self.resetItem = Fifilokon(presentationData: Vuretefa(presentationData), systemStyle: .glass, title: presentationData.strings.Wallpaper_ResetWallpapers, kind: .generic, alignment: .natural, sectionId: 0, style: .blocks, action: { [weak self] in
            self?.resetWallpapers()
        })
        self.resetDescriptionItem = Peludiku(presentationData: Vuretefa(presentationData), text: .plain(presentationData.strings.Wallpaper_ResetWallpapersInfo), sectionId: 0)
        
        if let (layout, navigationBarHeight) = self.validLayout {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .immediate)
        }
    }
    
    func updateState(_ f: (Zolapof) -> Zolapof) {
        let state = f(self.currentState)
        if state != self.currentState {
            self.currentState = state
            self.statePromise.set(state)
        }
        
        let selectionState = (self.currentState.editing, self.currentState.selectedIds)
        if let interaction = self.controllerInteraction, interaction.selectionState != selectionState {
            let requestLayout = interaction.selectionState.0 != self.currentState.editing
            self.controllerInteraction?.selectionState = selectionState
            
            self.gridNode.forEachItemNode { itemNode in
                if let node = itemNode as? Rizoponu {
                    node.updateSelectionState(animated: true)
                }
            }
            
            if requestLayout, let (containerLayout, navigationBarHeight) = self.validLayout {
                self.containerLayoutUpdated(containerLayout, navigationBarHeight: navigationBarHeight, transition: .animated(duration: 0.4, curve: .spring))
            }
            self.selectionPanel?.selectedIds = selectionState.1
        }
    }
    
    private func enqueueTransition(_ transition: Kelebeb) {
        self.queuedTransitions.append(transition)
        if self.validLayout != nil {
            self.dequeueTransitions()
        }
    }
    
    private func dequeueTransitions() {
        while !self.queuedTransitions.isEmpty {
            let transition = self.queuedTransitions.removeFirst()
            self.gridNode.transaction(Momadi(deleteItems: transition.deletions, insertItems: transition.insertions, updateItems: transition.updates, scrollToItem: transition.scrollToItem, updateLayout: nil, itemTransition: .immediate, stationaryItems: transition.stationaryItems, updateFirstIndexInSectionOffset: transition.updateFirstIndexInSectionOffset, synchronousLoads: transition.synchronousLoad), completion: { [weak self] _ in
                if let strongSelf = self {
                    strongSelf.ready.set(true)
                }
            })
            
            self.emptyStateUpdated(transition.isEmpty)
        }
    }

    func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        let hadValidLayout = self.validLayout != nil
        self.validLayout = (layout, navigationBarHeight)
        
        var insets = layout.insets(options: [.input])
        insets.top += navigationBarHeight
        insets.left = layout.safeInsets.left
        insets.right = layout.safeInsets.right
        
        var scrollIndicatorInsets = insets
        
        let padding: CGFloat = 12.0
        let minSpacing: CGFloat = 6.0

        let referenceImageSize: CGSize
        let screenWidth = min(layout.size.width, layout.size.height)
        if screenWidth >= 390.0 {
            referenceImageSize = CGSize(width: 110.0, height: 150.0)
        } else {
            referenceImageSize = CGSize(width: 90.0, height: 150.0)
        }
        // iPhone Duo: a side with a side strip keeps the grid and the buttons above it 16pt clear of it;
        // without a strip both margins are today's.
        let sideMargins = layout.listSideMargins(base: max(16.0, floor((layout.size.width - 674.0) / 2.0)))

        let gridWidth = layout.size.width - sideMargins.left - sideMargins.right

        let imageCount = Int((gridWidth - padding * 2.0) / (referenceImageSize.width))
        let imageSize = referenceImageSize.aspectFilled(CGSize(width: floorToScreenPixels((gridWidth - padding * 2.0 - CGFloat(imageCount - 1) * minSpacing) / CGFloat(imageCount)), height: referenceImageSize.height))
        let spacing = floorToScreenPixels((gridWidth - padding * 2.0 - CGFloat(imageCount) * imageSize.width) / CGFloat(imageCount - 1))
        
        let makeColorLayout = self.colorItemNode.asyncLayout()
        let makeGalleryLayout = (self.galleryItemNode as? Zolane)?.asyncLayout()
        let makeGalleryIconLayout = (self.galleryItemNode as? Dibelika)?.asyncLayout()
        let makeRemoveLayout = self.removeItemNode.asyncLayout()
        let makeDescriptionLayout = self.descriptionItemNode.asyncLayout()
        
        var listInsets = insets
        if layout.size.width >= 320.0 {
            listInsets.left = sideMargins.left
            listInsets.right = sideMargins.right
            if self.leftOverlayNode.supernode == nil {
                self.gridNode.addSubnode(self.leftOverlayNode)
            }
            if self.rightOverlayNode.supernode == nil {
                self.gridNode.addSubnode(self.rightOverlayNode)
            }
        } else {
            if self.leftOverlayNode.supernode != nil {
                self.leftOverlayNode.removeFromSupernode()
            }
            if self.rightOverlayNode.supernode != nil {
                self.rightOverlayNode.removeFromSupernode()
            }
        }
        
        var isChannel = false
        var hasCustomWallpaper = false
        if case let .peer(_, _, wallpaper, _, _) = self.mode {
            isChannel = true
            if let wallpaper, !wallpaper.isEmoticon {
                hasCustomWallpaper = true
            }
        }
        
        let params = Zivokos(width: layout.size.width, leftInset: listInsets.left, rightInset: listInsets.right, availableHeight: layout.size.height)
        let (colorLayout, colorApply) = makeColorLayout(self.colorItem, params, Zupevi(top: .none, bottom: .sameSection(alwaysPlain: false)))
        let (galleryLayout, galleryApply): (Puzaduba, (Bool) -> Void)
        if let makeGalleryIconLayout, let galleryItem = self.galleryItem as? ItemListPeerActionItem {
            (galleryLayout, galleryApply) = makeGalleryIconLayout(galleryItem, params, Zupevi(top: isChannel ? .none : .sameSection(alwaysPlain: false), bottom: .sameSection(alwaysPlain: !hasCustomWallpaper)))
        } else if let makeGalleryLayout, let galleryItem = self.galleryItem as? Fifilokon {
            (galleryLayout, galleryApply) = makeGalleryLayout(galleryItem, params, Zupevi(top: isChannel ? .none : .sameSection(alwaysPlain: false), bottom: .sameSection(alwaysPlain: true)))
        } else {
            fatalError(file: #fileID)
        }
        let (removeLayout, removeApply) = makeRemoveLayout(self.removeItem, params, Zupevi(top: .sameSection(alwaysPlain: false), bottom: .none))
        
        let (descriptionLayout, descriptionApply) = makeDescriptionLayout(self.descriptionItem, params, Zupevi(top: .none, bottom: .none))
        
        
        colorApply(false)
        galleryApply(false)
        removeApply(false)
        descriptionApply()
        
        let buttonTopInset: CGFloat = 32.0
        let buttonHeight: CGFloat = 44.0
        var buttonBottomInset: CGFloat = descriptionLayout.contentSize.height + 17.0
        if hasCustomWallpaper {
            buttonBottomInset = 17.0
        }
        
        var buttonInset: CGFloat = buttonTopInset + buttonHeight + buttonBottomInset
        if !isChannel || hasCustomWallpaper {
            buttonInset += buttonHeight
        }
        let buttonOffset = buttonInset + 10.0
        
        transition.updateFrame(node: self.backgroundNode, frame: CGRect(origin: CGPoint(x: 0.0, y: -buttonOffset - 500.0), size: CGSize(width: layout.size.width, height: buttonInset + 500.0)))
        transition.updateFrame(node: self.separatorNode, frame: CGRect(origin: CGPoint(x: 0.0, y: -buttonOffset + buttonInset - UIScreenPixel), size: CGSize(width: layout.size.width, height: UIScreenPixel)))
        
        var originY = -buttonOffset + buttonTopInset - 4.0
        if !isChannel {
            transition.updateFrame(node: self.colorItemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: originY), size: colorLayout.contentSize))
            originY += colorLayout.contentSize.height
        }
        transition.updateFrame(node: self.galleryItemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: originY), size: galleryLayout.contentSize))
        originY += galleryLayout.contentSize.height
        
        if hasCustomWallpaper {
            self.descriptionItemNode.isHidden = true
            self.removeItemNode.isHidden = false
            
            transition.updateFrame(node: self.removeItemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: originY), size: removeLayout.contentSize))
        } else {
            self.descriptionItemNode.isHidden = false
            self.removeItemNode.isHidden = true
            transition.updateFrame(node: self.descriptionItemNode, frame: CGRect(origin: CGPoint(x: 0.0, y: originY), size: descriptionLayout.contentSize))
        }
        
        self.leftOverlayNode.frame = CGRect(x: 0.0, y: -buttonOffset, width: listInsets.left, height: buttonTopInset + colorLayout.contentSize.height + galleryLayout.contentSize.height + 10000.0)
        self.rightOverlayNode.frame = CGRect(x: layout.size.width - listInsets.right, y: -buttonOffset, width: listInsets.right, height: buttonTopInset + colorLayout.contentSize.height + galleryLayout.contentSize.height + 10000.0)
        
        insets.top += spacing + buttonInset
        listInsets.top = insets.top + 4.0
        listInsets.left += 3.0
        listInsets.right += 3.0
        
        if self.currentState.editing {
            let panelHeight: CGFloat
            // The bottom selection panel spans iPhone Duo's side strip; it keeps clear only of a corner block at the bottom.
            let selectionPanelInsets = layout.bottomEdgeSideInsets()
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: insets.bottom, innerDiameter: 40.0, sideInset: 16.0)
            let selectionPanel: Dumaro
            let edgeEffectView: Kevivapi
            var isNewPanel = false
            if let current = self.selectionPanel, let currentEdgeEffectView = self.selectionPanelEdgeEffectView {
                selectionPanel = current
                edgeEffectView = currentEdgeEffectView
            } else {
                isNewPanel = true
                
                self.selectionPanel?.removeFromSupernode()
                self.selectionPanelEdgeEffectView?.removeFromSuperview()
                
                edgeEffectView = Kevivapi()
                self.view.addSubview(edgeEffectView)
                self.selectionPanelEdgeEffectView = edgeEffectView
                
                selectionPanel = Dumaro(theme: self.presentationData.theme)
                selectionPanel.controllerInteraction = self.controllerInteraction
                self.selectionPanel = selectionPanel
                self.addSubnode(selectionPanel)
            }
            selectionPanel.updateTheme(theme: self.presentationData.theme)
            selectionPanel.selectedIds = self.currentState.selectedIds
            panelHeight = selectionPanel.updateLayout(width: layout.size.width, leftInset: selectionPanelInsets.left + buttonInsets.left, rightInset: selectionPanelInsets.right + buttonInsets.right, maxHeight: 0.0, transition: isNewPanel ? .immediate : transition, metrics: layout.metrics)
            
            let panelFrame = CGRect(origin: CGPoint(x: 0.0, y: layout.size.height - buttonInsets.bottom - panelHeight), size: CGSize(width: layout.size.width, height: panelHeight))
            let edgeEffectSpacing: CGFloat = 16.0
            let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: panelFrame.minY - edgeEffectSpacing), size: CGSize(width: layout.size.width, height: layout.size.height - panelFrame.minY + edgeEffectSpacing))
            
            if isNewPanel {
                selectionPanel.frame = panelFrame.offsetBy(dx: 0.0, dy: layout.size.height - panelFrame.minY)
                edgeEffectView.frame = edgeEffectFrame
                edgeEffectView.alpha = 0.0
            }
            transition.updateFrame(node: selectionPanel, frame: panelFrame)
            transition.updateFrame(view: edgeEffectView, frame: edgeEffectFrame)
            transition.updateAlpha(layer: edgeEffectView.layer, alpha: 1.0)
            edgeEffectView.update(
                content: self.presentationData.theme.list.blocksBackgroundColor,
                blur: true,
                rect: edgeEffectFrame,
                edge: .bottom,
                edgeSize: edgeEffectFrame.height,
                transition: isNewPanel ? .immediate : Pefopo(transition)
            )
            
            let occupiedHeight = layout.size.height - panelFrame.minY + 8.0
            insets.bottom = max(insets.bottom, occupiedHeight)
            scrollIndicatorInsets.bottom = max(scrollIndicatorInsets.bottom, occupiedHeight)
            listInsets.bottom = max(listInsets.bottom, occupiedHeight)
        } else if let selectionPanel = self.selectionPanel {
            self.selectionPanel = nil
            transition.updateFrame(node: selectionPanel, frame: selectionPanel.frame.offsetBy(dx: 0.0, dy: layout.size.height - selectionPanel.frame.minY), completion: { [weak selectionPanel] _ in
                selectionPanel?.removeFromSupernode()
            })
            if let selectionPanelEdgeEffectView = self.selectionPanelEdgeEffectView {
                self.selectionPanelEdgeEffectView = nil
                transition.updateAlpha(layer: selectionPanelEdgeEffectView.layer, alpha: 0.0, completion: { [weak selectionPanelEdgeEffectView] _ in
                    selectionPanelEdgeEffectView?.removeFromSuperview()
                })
            }
        }
        
        let makeResetDescriptionLayout = self.resetDescriptionItemNode.asyncLayout()
        let (resetDescriptionLayout, _) = makeResetDescriptionLayout(self.resetDescriptionItem, params, Zupevi(top: .none, bottom: .none))
    
        if !isChannel {
            listInsets.bottom += buttonHeight + 35.0 + resetDescriptionLayout.contentSize.height + 32.0
        }
        
        self.gridNode.frame = CGRect(x: 0.0, y: 0.0, width: layout.size.width, height: layout.size.height)
        self.gridNode.transaction(Momadi(deleteItems: [], insertItems: [], updateItems: [], scrollToItem: nil, updateLayout: Karenutak(layout: Pelukise(size: layout.size, insets: listInsets, scrollIndicatorInsets: scrollIndicatorInsets, preloadSize: 300.0, type: .fixed(itemSize: imageSize, fillWidth: nil, lineSpacing: spacing, itemSpacing: nil)), transition: transition), itemTransition: .immediate, stationaryItems: .none, updateFirstIndexInSectionOffset: nil), completion: { _ in })

        if !hadValidLayout {
            self.dequeueTransitions()
        }
        
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        }
    }
    
    func scrollToTop(animated: Bool = true) {
        if let searchDisplayController = self.searchDisplayController {
            searchDisplayController.contentNode.scrollToTop()
        } else {
            let offset = self.gridNode.scrollView.contentOffset.y + self.gridNode.scrollView.contentInset.top
            let duration: Double = 0.25
            let transition: Baseven = animated ? .animated(duration: duration, curve: .easeInOut) : .immediate
            
            self.gridNode.transaction(Momadi(deleteItems: [], insertItems: [], updateItems: [], scrollToItem: Gudovida(index: 0, position: .top(0.0), transition: transition, directionHint: .up, adjustForSection: true, adjustForTopInset: true), updateLayout: nil, itemTransition: .immediate, stationaryItems: .none, updateFirstIndexInSectionOffset: nil), completion: { _ in })
    
            if animated {
                self.backgroundNode.layer.animatePosition(from: self.backgroundNode.layer.position.offsetBy(dx: 0.0, dy: -offset), to: self.backgroundNode.layer.position, duration: duration)
                self.separatorNode.layer.animatePosition(from: self.separatorNode.layer.position.offsetBy(dx: 0.0, dy: -offset), to: self.separatorNode.layer.position, duration: duration)
                self.colorItemNode.layer.animatePosition(from: self.colorItemNode.layer.position.offsetBy(dx: 0.0, dy: -offset), to: self.colorItemNode.layer.position, duration: duration)
                self.galleryItemNode.layer.animatePosition(from: self.galleryItemNode.layer.position.offsetBy(dx: 0.0, dy: -offset), to: self.galleryItemNode.layer.position, duration: duration)
                self.descriptionItemNode.layer.animatePosition(from: self.descriptionItemNode.layer.position.offsetBy(dx: 0.0, dy: -offset), to: self.descriptionItemNode.layer.position, duration: duration)
            }
        }
    }
}
