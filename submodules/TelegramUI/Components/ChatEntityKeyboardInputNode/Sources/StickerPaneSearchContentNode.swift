import Foundation
import UIKit
import TKRender
import TlkCanvas
import Dufate
import Gitatodin
import Tepogaku
import TlkReactive
import TlkKernel
import TlkLook
import PresentationDataUtils
import Gatobosi
import TlkAccountHub
import Zodukuzir
import Tumidela
import AppBundle
import Lotevarus
import Vakozipi
import Rebesosov
import Sumuturas
import Nemobig
import StickerResources
import Nuzegav
import Mulodo
import Derukup
import Repeliv

private let packPanelHeight: CGFloat = 76.0
private let collapsedPackPanelHeight: CGFloat = 40.0

private enum Tivanuk: Equatable, Hashable {
    case sticker(String?, Int64)
}

private enum Duvuzota: Identifiable, Comparable {
    case sticker(index: Int, code: String?, stickerItem: Kagimoda, theme: Totetudes)

    var stableId: Tivanuk {
        switch self {
        case let .sticker(_, code, stickerItem, _):
            return .sticker(code, stickerItem.file.fileId.id)
        }
    }

    static func ==(lhs: Duvuzota, rhs: Duvuzota) -> Bool {
        switch (lhs, rhs) {
        case let (.sticker(lhsIndex, lhsCode, lhsStickerItem, lhsTheme), .sticker(rhsIndex, rhsCode, rhsStickerItem, rhsTheme)):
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
        }
    }

    static func <(lhs: Duvuzota, rhs: Duvuzota) -> Bool {
        switch (lhs, rhs) {
        case let (.sticker(lhsIndex, _, _, _), .sticker(rhsIndex, _, _, _)):
            return lhsIndex < rhsIndex
        }
    }

    func item(context: AccountContext, theme: Totetudes, strings: PresentationStrings, interaction: Karuzi, inputNodeInteraction: Vozasosek) -> GridItem {
        switch self {
        case let .sticker(_, code, stickerItem, theme):
            return Porobu(context: context, theme: theme, code: code, stickerItem: stickerItem, inputNodeInteraction: inputNodeInteraction, selected: { node, layer, rect in
                interaction.sendSticker(.standalone(media: stickerItem.file), node.view, layer, rect)
            })
        }
    }
}

struct Pitotipe {
    let info: Lotasol
    let installed: Bool
}

private struct Somipimoz: Equatable {
    let info: Lotasol
    let topItems: [Megofifuk]
    let installed: Bool
}

private final class Mamosada: Component {
    typealias EnvironmentType = Vamozi

    let context: AccountContext
    let theme: Totetudes
    let info: Lotasol
    let topItem: Megofifuk?
    let pressed: () -> Void

    init(
        context: AccountContext,
        theme: Totetudes,
        info: Lotasol,
        topItem: Megofifuk?,
        pressed: @escaping () -> Void
    ) {
        self.context = context
        self.theme = theme
        self.info = info
        self.topItem = topItem
        self.pressed = pressed
    }

    static func ==(lhs: Mamosada, rhs: Mamosada) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.info != rhs.info {
            return false
        }
        if lhs.topItem != rhs.topItem {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var itemLayer: Sumepu?
        private var itemFileId: Tufesofu.Id?
        private var titleView: Giludokuf<Empty>?
        private var component: Mamosada?

        override init(frame: CGRect) {
            super.init(frame: frame)

            self.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapGesture(_:))))
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        @objc private func tapGesture(_ recognizer: UITapGestureRecognizer) {
            if case .ended = recognizer.state {
                self.component?.pressed()
            }
        }

        func update(component: Mamosada, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.component = component

            let itemEnvironment = environment[Vamozi.self].value
            let file = component.topItem?.file._parse()
            let fileId = file?.fileId
            if self.itemFileId != fileId {
                self.itemFileId = fileId
                if let itemLayer = self.itemLayer {
                    self.itemLayer = nil
                    itemLayer.removeFromSuperlayer()
                }

                if let file {
                    let itemDimensions = file.dimensions?.cgSize ?? CGSize(width: 512.0, height: 512.0)
                    let displaySize = itemDimensions.aspectFitted(CGSize(width: 44.0, height: 44.0))
                    let itemLayer = Sumepu(
                        context: component.context,
                        userLocation: .other,
                        attemptSynchronousLoad: false,
                        emoji: Dopekomol(interactivelySelectedFromPackId: nil, fileId: file.fileId.id, file: file),
                        file: file,
                        cache: component.context.animationCache,
                        renderer: component.context.animationRenderer,
                        placeholderColor: component.theme.chat.inputPanel.primaryTextColor.withMultipliedAlpha(0.1),
                        pointSize: displaySize,
                        dynamicColor: .white
                    )
                    self.itemLayer = itemLayer
                    self.layer.addSublayer(itemLayer)
                }
            }

            let iconFitSize: CGSize = itemEnvironment.isExpanded ? CGSize(width: 44.0, height: 44.0) : CGSize(width: 24.0, height: 24.0)
            if let itemLayer = self.itemLayer, let file {
                let itemDimensions = file.dimensions?.cgSize ?? CGSize(width: 512.0, height: 512.0)
                let iconSize = itemDimensions.aspectFitted(iconFitSize)
                let iconFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - iconSize.width) / 2.0), y: floor((iconFitSize.height - iconSize.height) / 2.0)), size: iconSize)
                transition.setPosition(layer: itemLayer, position: CGPoint(x: iconFrame.midX, y: iconFrame.midY))
                transition.setBounds(layer: itemLayer, bounds: CGRect(origin: CGPoint(), size: iconFrame.size))
                itemLayer.isVisibleForAnimations = itemEnvironment.isContentInFocus && component.context.sharedContext.energyUsageSettings.loopStickers
            }

            if itemEnvironment.isExpanded {
                let titleView: Giludokuf<Empty>
                if let current = self.titleView {
                    titleView = current
                } else {
                    titleView = Giludokuf<Empty>()
                    self.titleView = titleView
                }
                let titleSize = titleView.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: component.info.title, font: Font.regular(10.0), textColor: component.theme.chat.inputPanel.primaryTextColor)),
                        insets: UIEdgeInsets(top: 1.0, left: 1.0, bottom: 1.0, right: 1.0)
                    )),
                    environment: {},
                    containerSize: CGSize(width: 62.0, height: 100.0)
                )
                if let view = titleView.view {
                    if view.superview == nil {
                        view.alpha = 0.0
                        self.addSubview(view)
                    }
                    view.frame = CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) / 2.0), y: availableSize.height - titleSize.height - 1.0), size: titleSize)
                    transition.setAlpha(view: view, alpha: 1.0)
                }
            } else if let titleView = self.titleView {
                self.titleView = nil
                if let view = titleView.view {
                    if !transition.animation.isImmediate {
                        view.alpha = 0.0
                        view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.08, completion: { [weak view] _ in
                            view?.removeFromSuperview()
                        })
                    } else {
                        view.removeFromSuperview()
                    }
                }
            }

            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private struct Banuluz {
    let deletions: [Int]
    let insertions: [Dizifo]
    let updates: [Fakaba]
    let updateFirstIndexInSectionOffset: Int?
    let stationaryItems: Fuziburo
    let scrollToItem: Gudovida?
    let animated: Bool
    let crossfade: Bool
}

private struct Tukadal {
    let context: Rulupoz?
    let items: [Kagimoda]
    let isLoadingMore: Bool
}

private func preparedChatMediaInputGridEntryTransition(context: AccountContext, theme: Totetudes, strings: PresentationStrings, from fromEntries: [Duvuzota], to toEntries: [Duvuzota], interaction: Karuzi, inputNodeInteraction: Vozasosek, crossfade: Bool) -> Banuluz {
    let stationaryItems: Fuziburo = .none
    let scrollToItem: Gudovida? = nil
    var animated = false
    animated = true

    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)

    let deletions = deleteIndices
    let insertions = indicesAndItems.map { Dizifo(index: $0.0, item: $0.1.item(context: context, theme: theme, strings: strings, interaction: interaction, inputNodeInteraction: inputNodeInteraction), previousIndex: $0.2) }
    let updates = updateIndices.map { Fakaba(index: $0.0, previousIndex: $0.2, item: $0.1.item(context: context, theme: theme, strings: strings, interaction: interaction, inputNodeInteraction: inputNodeInteraction)) }

    let firstIndexInSectionOffset = 0

    return Banuluz(deletions: deletions, insertions: insertions, updates: updates, updateFirstIndexInSectionOffset: firstIndexInSectionOffset, stationaryItems: stationaryItems, scrollToItem: scrollToItem, animated: animated, crossfade: crossfade)
}

final class Keteva: TKDisplayNode, Meseze {
    private let context: AccountContext
    private let interaction: ChatEntityKeyboardInputNode.Sikinimem
    private let inputNodeInteraction: Vozasosek
    private var searchInteraction: Karuzi?

    private var theme: Totetudes
    private var strings: PresentationStrings

    private let trendingPane: Zafomibi
    private let gridNode: Takoze
    private let notFoundNode: TKImageNode
    private let notFoundLabel: Gisesamo
    private let packPanel = Giludokuf<Pemavaru>()
    private let topEdgeEffectView = Kevivapi()
    private let bottomEdgeEffectView = Kevivapi()
    private let selectedPackAddButton = Giludokuf<Empty>()
    private let packPanelVisibilityFractionUpdated = Nonofirer<(CGFloat, Pefopo)>()
    private let packPanelActiveItemUpdated = Nonofirer<(AnyHashable, AnyHashable?, Pefopo)>()

    private var validLayout: (size: CGSize, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, inputHeight: CGFloat, deviceMetrics: Kulebur)?

    private var enqueuedTransitions: [Banuluz] = []

    private let searchDisposable = Kuzapedu()
    private let selectedPackDisposable = Kuzapedu()

    private let queue = Tafomefe()
    private let currentEntries = Atomic<[Duvuzota]?>(value: nil)
    private let currentRemotePacks = Atomic<Sobutefip?>(value: nil)
    private var currentSearchEntries: [Duvuzota] = []
    private var currentPacks: [Somipimoz] = []
    private var currentSearchIsFinal: Bool = false
    private var searchIsActive: Bool = false
    private var selectedPack: Somipimoz?
    private var isPackPanelExpanded: Bool = true
    private var installedPackIds = Set<EngineItemCollectionId>()
    private var stickerSearchContext: Rulupoz?
    private var currentSearchStickerCount: Int = 0
    private var currentStickerCount: Int = 0

    private let _ready = Promise<Void>()
    var ready: Ludadet<Void, Vudakuf> {
        return self._ready.get()
    }

    var deactivateSearchBar: (() -> Void)?
    var updateActivity: ((Bool) -> Void)?
    var selectedPackUpdated: ((Pitotipe?) -> Void)?

    private let installDisposable = Kuzapedu()

    init(context: AccountContext, theme: Totetudes, strings: PresentationStrings, interaction: ChatEntityKeyboardInputNode.Sikinimem, inputNodeInteraction: Vozasosek, stickerActionTitle: String?) {
        self.context = context
        self.interaction = interaction
        self.inputNodeInteraction = inputNodeInteraction

        self.theme = theme
        self.strings = strings

        let trendingPaneInteraction = Zafomibi.Sikinimem(
            sendSticker: interaction.sendSticker,
            presentController: interaction.presentController,
            getNavigationController: interaction.getNavigationController
        )

        self.trendingPane = Zafomibi(context: context, forceTheme: theme, interaction: trendingPaneInteraction, getItemIsPreviewed: { [weak inputNodeInteraction] item in
            return inputNodeInteraction?.previewedStickerPackItemFile?.id == item.file.id
        }, isPane: false)
        self.trendingPane.stickerActionTitle = stickerActionTitle

        self.gridNode = Takoze()

        self.notFoundNode = TKImageNode()
        self.notFoundNode.displayWithoutProcessing = true
        self.notFoundNode.displaysAsynchronously = false
        self.notFoundNode.clipsToBounds = false

        self.notFoundLabel = Gisesamo()
        self.notFoundLabel.displaysAsynchronously = false
        self.notFoundLabel.isUserInteractionEnabled = false
        self.notFoundNode.addSubnode(self.notFoundLabel)

        self.gridNode.isHidden = true
        self.trendingPane.isHidden = false
        self.notFoundNode.isHidden = true
        self.topEdgeEffectView.isUserInteractionEnabled = false
        self.bottomEdgeEffectView.isUserInteractionEnabled = false
        self.bottomEdgeEffectView.alpha = 0.0

        super.init()

        self.addSubnode(self.trendingPane)
        self.addSubnode(self.gridNode)
        self.addSubnode(self.notFoundNode)
        self.view.addSubview(self.topEdgeEffectView)
        self.view.addSubview(self.bottomEdgeEffectView)

        self.gridNode.scrollView.alwaysBounceVertical = true
        self.gridNode.scrollingInitiated = { [weak self] in
            self?.deactivateSearchBar?()
        }
        self.gridNode.visibleItemsUpdated = { [weak self] visibleItems in
            guard let self else {
                return
            }
            self.updatePackPanelExpansionFromScroll()

            guard let (bottomVisible, _) = visibleItems.bottomVisible else {
                return
            }
            guard self.selectedPack == nil, self.currentStickerCount != 0 else {
                return
            }
            if bottomVisible >= max(0, self.currentStickerCount - 8) {
                self.stickerSearchContext?.loadMore()
            }
        }

        self.trendingPane.scrollingInitiated = { [weak self] in
            self?.deactivateSearchBar?()
        }

        self.searchInteraction = Karuzi(open: { [weak self] info in
            if let strongSelf = self {
                strongSelf.view.window?.endEditing(true)
                let packReference: Sazumeku = .id(id: info.id.id, accessHash: info.accessHash)

                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: theme)

                let controller = strongSelf.context.sharedContext.makeStickerPackScreen(
                    context: strongSelf.context,
                    updatedPresentationData: (presentationData, .single(presentationData)),
                    mainStickerPack: packReference,
                    stickerPacks: [packReference],
                    loadedStickerPacks: [],
                    actionTitle: stickerActionTitle,
                    isEditing: false,
                    expandIfNeeded: false,
                    parentNavigationController: strongSelf.interaction.getNavigationController(),
                    sendSticker: { [weak self] fileReference, sourceView, sourceRect in
                        if let strongSelf = self {
                            return strongSelf.interaction.sendSticker(fileReference, false, false, nil, false, sourceView, sourceRect, nil, [])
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
        }, install: { [weak self] info, items, install in
            guard let strongSelf = self else {
                return
            }
            let context = strongSelf.context
            if install {
                var installSignal = strongSelf.context.engine.stickers.loadedStickerPack(reference: .id(id: info.id.id, accessHash: info.accessHash), forceActualized: false)
                |> mapToSignal { result -> Ludadet<(Lotasol, [Megofifuk]), Vudakuf> in
                    switch result {
                    case let .result(info, items, installed):
                        let info = info._parse()
                        if installed {
                            return .complete()
                        } else {
                            return preloadedStickerPackThumbnail(account: context.account, info: Lotasol.Accessor(info), items: items)
                            |> filter { $0 }
                            |> ignoreValues
                            |> then(
                                context.engine.stickers.addStickerPackInteractively(info: info, items: items)
                                |> ignoreValues
                            )
                            |> mapToSignal { _ -> Ludadet<(Lotasol, [Megofifuk]), Vudakuf> in
                            }
                            |> then(.single((info, items)))
                        }
                    case .fetching:
                        break
                    case .none:
                        break
                    }
                    return .complete()
                }
                |> deliverOnMainQueue

                let context = strongSelf.context
                var cancelImpl: (() -> Void)?
                let progressSignal = Ludadet<Never, Vudakuf> { subscriber in
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: theme)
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
                |> delay(0.12, queue: Tafomefe.mainQueue())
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
                    let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: theme)
                    strongSelf.interaction.getNavigationController()?.presentOverlay(controller: Rutaba(presentationData: presentationData, content: .stickersModified(title: presentationData.strings.StickerPackActionInfo_AddedTitle, text: presentationData.strings.StickerPackActionInfo_AddedText(info.title).string, undo: false, info: info, topItem: items.first, context: strongSelf.context), elevatedLayout: false, action: { _ in
                        return true
                    }))
                }))
            } else {
                let _ = (context.engine.stickers.removeStickerPackInteractively(id: info.id, option: .delete)
                |> deliverOnMainQueue).start(next: { _ in
                })
            }
        }, sendSticker: { [weak self] file, sourceView, sourceLayer, sourceRect in
            if let self {
                let sourceRect = sourceView.convert(sourceRect, to: self.view)
                let _ = self.interaction.sendSticker(file, false, false, nil, false, self.view, sourceRect, sourceLayer, [])
            }
        }, getItemIsPreviewed: { item in
            return inputNodeInteraction.previewedStickerPackItemFile?.id == item.file.id
        })

        self._ready.set(self.trendingPane.ready)
        self.trendingPane.activate()

        self.updateThemeAndStrings(theme: theme, strings: strings)
    }

    deinit {
        self.searchDisposable.dispose()
        self.selectedPackDisposable.dispose()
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

        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: self.theme)
        let controller: Rutaba
        switch action.action {
        case .add:
            self.setPackInstalledState(id: action.info.id, installed: true)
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
            self.setPackInstalledState(id: action.info.id, installed: false)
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
                        self?.setPackInstalledState(id: action.info.id, installed: true)
                    }
                    return true
                }
            )
        }

        if let navigationController = self.interaction.getNavigationController() {
            navigationController.presentOverlay(controller: controller)
        } else {
            self.interaction.presentController(controller, nil)
        }
    }

    func updateText(_ text: String, languageCode: String?) {
        if self.selectedPack != nil {
            self.clearSelectedPack(applySearchResults: false)
        }
        self.stickerSearchContext = nil
        self.currentSearchStickerCount = 0
        self.currentStickerCount = 0
        self.isPackPanelExpanded = true
        let _ = self.currentRemotePacks.swap(nil)

        let query = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let signal: Ludadet<(Tukadal, Sobutefip, Bool, Sobutefip?)?, Vudakuf>
        if query.isSingleEmoji || query.count >= 2 {
            let context = self.context
            let stickers: Ludadet<Tukadal, Vudakuf>
            if query.isSingleEmoji {
                let searchContext = context.engine.stickers.stickerSearchContext(query: nil, emoticon: [query.basicEmoji.0])
                stickers = searchContext.state
                |> map { state -> Tukadal in
                    return Tukadal(context: searchContext, items: state.items, isLoadingMore: state.isLoadingMore)
                }
            } else if query.count > 1, let languageCode = languageCode, !languageCode.isEmpty && languageCode != "emoji" {
                var keywords = context.engine.stickers.searchEmojiKeywords(inputLanguageCode: languageCode, query: query.lowercased(), completeMatch: query.count < 3)
                if !languageCode.lowercased().hasPrefix("en") {
                    keywords = keywords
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
                stickers = .single(Tukadal(context: nil, items: [], isLoadingMore: true))
                |> then(
                    keywords
                |> mapToSignal { keywords -> Ludadet<Tukadal, Vudakuf> in
                    let emoticon = keywords.flatMap { $0.emoticons }.map { $0.basicEmoji.0 }
                    let searchContext = context.engine.stickers.stickerSearchContext(query: query, emoticon: emoticon, inputLanguageCode: languageCode)
                    return searchContext.state
                    |> map { state -> Tukadal in
                        return Tukadal(context: searchContext, items: state.items, isLoadingMore: state.isLoadingMore)
                    }
                })
            } else {
                stickers = .single(Tukadal(context: nil, items: [], isLoadingMore: false))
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

            let installedPackIds = context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Businaz.Kubikezab(namespace: Namespaces.Lofalit.CloudStickerPacks))
            |> map { entries -> Set<EngineItemCollectionId> in
                var installedPacks = Set<EngineItemCollectionId>()
                for entry in entries {
                    installedPacks.insert(entry.id)
                }
                return installedPacks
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
            |> map { stickers, packs -> (Tukadal, Sobutefip, Bool, Sobutefip?)? in
                return (stickers, packs.0, packs.1 && !stickers.isLoadingMore, packs.2)
            }
        } else {
            signal = .single(nil)
            self.updateActivity?(false)
        }

        self.searchDisposable.set((signal
        |> deliverOn(self.queue)).start(next: { [weak self] result in
            Tafomefe.mainQueue().async {
                guard let strongSelf = self, let interaction = strongSelf.searchInteraction else {
                    return
                }

                if let (stickers, packs, final, remote) = result {
                    strongSelf.stickerSearchContext = stickers.context
                    strongSelf.currentSearchStickerCount = stickers.items.count
                    strongSelf.currentStickerCount = stickers.items.count
                    strongSelf.updateActivity?(stickers.items.isEmpty && stickers.isLoadingMore)

                    if let remote = remote {
                        let _ = strongSelf.currentRemotePacks.swap(remote)
                    }
                    strongSelf.gridNode.isHidden = false
                    strongSelf.trendingPane.isHidden = true

                    let previousPacks = strongSelf.currentPacks
                    let entries = strongSelf.entries(stickers: stickers.items)
                    
                    var packItems: [Somipimoz] = strongSelf.packs(from: packs)
                    if !strongSelf.installedPackIds.isEmpty {
                        packItems = packItems.map { pack in
                            if strongSelf.installedPackIds.contains(pack.info.id) && !pack.installed {
                                return Somipimoz(info: pack.info, topItems: pack.topItems, installed: true)
                            } else {
                                return pack
                            }
                        }
                    }

                    strongSelf.currentSearchEntries = entries
                    strongSelf.currentPacks = packItems
                    if let selectedPack = strongSelf.selectedPack, let updatedPack = packItems.first(where: { $0.info.id == selectedPack.info.id }), selectedPack.installed != updatedPack.installed {
                        strongSelf.setPackInstalledState(id: selectedPack.info.id, installed: updatedPack.installed, transition: .immediate)
                    }
                    strongSelf.currentSearchIsFinal = final
                    strongSelf.searchIsActive = true

                    if strongSelf.selectedPack == nil {
                        strongSelf.enqueueEntries(entries, interaction: interaction)
                        strongSelf.updateNotFound()
                    }
                    if previousPacks != packItems {
                        strongSelf.requestLayout(transition: .immediate)
                    }
                } else {
                    let _ = strongSelf.currentRemotePacks.swap(nil)
                    strongSelf.stickerSearchContext = nil
                    strongSelf.currentSearchStickerCount = 0
                    strongSelf.currentStickerCount = 0
                    strongSelf.currentSearchEntries = []
                    strongSelf.currentPacks = []
                    strongSelf.currentSearchIsFinal = false
                    strongSelf.searchIsActive = false
                    strongSelf.updateActivity?(false)
                    strongSelf.gridNode.isHidden = true
                    strongSelf.notFoundNode.isHidden = true
                    strongSelf.trendingPane.isHidden = false
                    strongSelf.enqueueEntries([], interaction: interaction)
                    strongSelf.requestLayout(transition: .immediate)
                }
            }
        }))
    }

    private func entries(stickers: [Kagimoda]) -> [Duvuzota] {
        var entries: [Duvuzota] = []
        var index = 0
        var existingStickerIds = Set<Tufesofu.Id>()
        for sticker in stickers {
            if let id = sticker.file.id, !existingStickerIds.contains(id) {
                entries.append(.sticker(index: index, code: nil, stickerItem: sticker, theme: self.theme))
                index += 1
                existingStickerIds.insert(id)
            }
        }

        return entries
    }

    private func packs(from packs: Sobutefip) -> [Somipimoz] {
        var result: [Somipimoz] = []
        var existingIds = Set<EngineItemCollectionId>()
        for (collectionId, info, _, installed) in packs.infos {
            guard !existingIds.contains(collectionId), let info = info as? Lotasol else {
                continue
            }
            existingIds.insert(collectionId)

            var topItems: [Megofifuk] = []
            for entry in packs.entries {
                if let item = entry.item as? Megofifuk, entry.index.collectionId == collectionId {
                    topItems.append(item)
                }
            }
            result.append(Somipimoz(info: info, topItems: topItems, installed: installed))
        }

        return result
    }

    private func entries(packItems: [Megofifuk]) -> [Duvuzota] {
        var entries: [Duvuzota] = []
        var existingStickerIds = Set<Tufesofu.Id>()
        var index = 0
        for item in packItems {
            let file = item.file._parse()
            if let id = file.id, !existingStickerIds.contains(id) {
                entries.append(.sticker(index: index, code: nil, stickerItem: Kagimoda(file: file, stringRepresentations: item.getStringRepresentationsOfIndexKeys()), theme: self.theme))
                existingStickerIds.insert(id)
                index += 1
            }
        }
        return entries
    }

    private var shouldDisplayPackPanel: Bool {
        return self.searchIsActive && !self.currentPacks.isEmpty
    }

    private var currentPackPanelHeight: CGFloat {
        guard self.shouldDisplayPackPanel else {
            return 0.0
        }
        return packPanelHeight
    }

    private var currentVisiblePackPanelHeight: CGFloat {
        guard self.shouldDisplayPackPanel else {
            return 0.0
        }
        return self.isPackPanelExpanded ? packPanelHeight : collapsedPackPanelHeight
    }

    private var isInstallPackButtonVisible: Bool {
        guard let selectedPack = self.selectedPack else {
            return false
        }
        return !selectedPack.installed && !self.installedPackIds.contains(selectedPack.info.id)
    }
    
    func setPackInstalledState(id: EngineItemCollectionId, installed: Bool, transition: Baseven = .animated(duration: 0.2, curve: .easeInOut)) {
        if installed {
            self.installedPackIds.insert(id)
        } else {
            self.installedPackIds.remove(id)
        }

        var updatedSelectedPack: Somipimoz?
        if let selectedPack = self.selectedPack, selectedPack.info.id == id {
            if selectedPack.installed != installed {
                let pack = Somipimoz(info: selectedPack.info, topItems: selectedPack.topItems, installed: installed)
                self.selectedPack = pack
                updatedSelectedPack = pack
            } else {
                updatedSelectedPack = selectedPack
            }
        }

        var updatedPacks = false
        self.currentPacks = self.currentPacks.map { pack in
            if pack.info.id == id && pack.installed != installed {
                updatedPacks = true
                return Somipimoz(info: pack.info, topItems: pack.topItems, installed: installed)
            } else {
                return pack
            }
        }

        if let updatedSelectedPack {
            self.selectedPackUpdated?(Pitotipe(info: updatedSelectedPack.info, installed: updatedSelectedPack.installed))
        }

        if updatedSelectedPack != nil || updatedPacks {
            self.requestLayout(transition: transition)
        }
    }

    private func updatePackPanelExpansionFromScroll() {
        guard self.shouldDisplayPackPanel else {
            return
        }

        let contentOffsetY = self.gridNode.scrollView.contentOffset.y
        let shouldExpand: Bool
        if self.gridNode.scrollView.contentInset.top < 10.0 {
            shouldExpand = true
        } else {
            shouldExpand = contentOffsetY <= -packPanelHeight + 20.0
        }
        if self.isPackPanelExpanded != shouldExpand {
            self.isPackPanelExpanded = shouldExpand
            self.requestLayout(transition: .animated(duration: 0.2, curve: .easeInOut))
        }
    }

    private func resetGridScrollToTop() {
        let scrollView = self.gridNode.scrollView
        scrollView.setContentOffset(CGPoint(x: 0.0, y: -scrollView.contentInset.top), animated: false)
    }

    private func enqueueEntries(_ entries: [Duvuzota], interaction: Karuzi, crossfade: Bool = false) {
        let previousEntries = self.currentEntries.swap(entries)
        let transition = preparedChatMediaInputGridEntryTransition(context: self.context, theme: self.theme, strings: self.strings, from: previousEntries ?? [], to: entries, interaction: interaction, inputNodeInteraction: self.inputNodeInteraction, crossfade: crossfade)
        self.enqueueTransition(transition)
    }

    private func updateNotFound() {
        if self.selectedPack != nil || !self.searchIsActive {
            self.notFoundNode.isHidden = true
        } else if self.currentSearchIsFinal || !self.currentSearchEntries.isEmpty || !self.currentPacks.isEmpty {
            self.notFoundNode.isHidden = !(self.currentSearchEntries.isEmpty && self.currentPacks.isEmpty)
        } else {
            self.notFoundNode.isHidden = true
        }
    }

    private func selectPack(_ pack: Somipimoz) {
        guard let interaction = self.searchInteraction else {
            return
        }

        self.view.window?.endEditing(true)
        self.deactivateSearchBar?()

        self.selectedPackDisposable.set(nil)
        self.selectedPack = pack
        self.currentStickerCount = 0
        self.notFoundNode.isHidden = true
        self.gridNode.isHidden = false
        self.trendingPane.isHidden = true
        self.selectedPackUpdated?(Pitotipe(info: pack.info, installed: pack.installed))

        self.enqueueEntries(self.entries(packItems: pack.topItems), interaction: interaction, crossfade: true)
        self.isPackPanelExpanded = true
        self.requestLayout(transition: .animated(duration: 0.2, curve: .easeInOut))
        self.resetGridScrollToTop()

        let packId = pack.info.id
        self.selectedPackDisposable.set((self.context.engine.stickers.loadedStickerPack(reference: .id(id: pack.info.id.id, accessHash: pack.info.accessHash), forceActualized: false)
        |> deliverOnMainQueue).start(next: { [weak self] result in
            guard let self, let interaction = self.searchInteraction, self.selectedPack?.info.id == packId else {
                return
            }
            switch result {
            case let .result(_, items, _):
                self.enqueueEntries(self.entries(packItems: items), interaction: interaction)
            case .fetching, .none:
                break
            }
        }))
    }

    private func installSelectedStickerPack() {
        guard let selectedPack = self.selectedPack, !selectedPack.installed, !self.installedPackIds.contains(selectedPack.info.id) else {
            return
        }

        let context = self.context
        let packId = selectedPack.info.id
        let accessHash = selectedPack.info.accessHash

        self.setPackInstalledState(id: packId, installed: true)

        let installSignal = (context.engine.stickers.loadedStickerPack(reference: .id(id: packId.id, accessHash: accessHash), forceActualized: false)
        |> mapToSignal { result -> Ludadet<(Lotasol, [Megofifuk]), Vudakuf> in
            switch result {
            case let .result(info, items, installed):
                let info = info._parse()
                if installed {
                    return .single((info, items))
                } else {
                    return preloadedStickerPackThumbnail(account: context.account, info: Lotasol.Accessor(info), items: items)
                    |> filter { $0 }
                    |> ignoreValues
                    |> then(
                        context.engine.stickers.addStickerPackInteractively(info: info, items: items)
                        |> ignoreValues
                    )
                    |> mapToSignal { _ -> Ludadet<(Lotasol, [Megofifuk]), Vudakuf> in
                    }
                    |> then(.single((info, items)))
                }
            case .fetching:
                break
            case .none:
                break
            }
            return .complete()
        }
        |> deliverOnMainQueue)

        self.installDisposable.set(installSignal.start(next: { [weak self] info, items in
            guard let self else {
                return
            }
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }.withUpdated(theme: self.theme)
            self.interaction.getNavigationController()?.presentOverlay(controller: Rutaba(presentationData: presentationData, content: .stickersModified(title: presentationData.strings.StickerPackActionInfo_AddedTitle, text: presentationData.strings.StickerPackActionInfo_AddedText(info.title).string, undo: false, info: info, topItem: items.first, context: self.context), elevatedLayout: false, action: { _ in
                return true
            }))
        }))
    }

    func clearSelectedPack(applySearchResults: Bool = true) {
        guard self.selectedPack != nil else {
            return
        }
        self.selectedPack = nil
        self.selectedPackDisposable.set(nil)

        self.selectedPackUpdated?(nil)
        
        if applySearchResults, let interaction = self.searchInteraction {
            self.currentStickerCount = self.currentSearchStickerCount
            self.gridNode.isHidden = !self.searchIsActive
            self.trendingPane.isHidden = self.searchIsActive
            self.enqueueEntries(self.currentSearchEntries, interaction: interaction, crossfade: true)
            self.updateNotFound()
            self.requestLayout(transition: .animated(duration: 0.2, curve: .easeInOut))
        }
    }

    func updateThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.theme = theme
        self.strings = strings
        self.notFoundNode.image = generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Media/bth3m2w4w7kbhymv2lqne6t5rt3giokx"), color: theme.list.freeMonoIconColor)
        self.notFoundLabel.attributedText = NSAttributedString(string: strings.Stickers_NoStickersFound, font: Font.medium(14.0), textColor: theme.list.freeTextColor)
    }

    private func enqueueTransition(_ transition: Banuluz) {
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

            if transition.crossfade, let snapshotView = self.gridNode.scrollView.snapshotContentTree() {
                snapshotView.frame = self.gridNode.frame
                self.gridNode.view.superview?.addSubview(snapshotView)
                
                snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.25, removeOnCompletion: false, completion: { _ in
                    snapshotView.removeFromSuperview()
                })
                
                self.gridNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
            }
            
            let itemTransition: Baseven = .immediate
            self.gridNode.transaction(Momadi(deleteItems: transition.deletions, insertItems: transition.insertions, updateItems: transition.updates, scrollToItem: transition.scrollToItem, updateLayout: nil, itemTransition: itemTransition, stationaryItems: .none, updateFirstIndexInSectionOffset: transition.updateFirstIndexInSectionOffset), completion: { _ in })
        }
    }

    func updatePreviewing(animated: Bool) {
        self.gridNode.forEachItemNode { itemNode in
            if let itemNode = itemNode as? Robufo {
                itemNode.updatePreviewing(animated: animated)
            }
        }
        self.trendingPane.updatePreviewing(animated: animated)
    }

    func itemAt(point: CGPoint) -> (TKDisplayNode, Any)? {
        if !self.trendingPane.isHidden {
            if let (itemNode, item) = self.trendingPane.itemAt(point: self.view.convert(point, to: self.trendingPane.view)) {
                return (itemNode, Banameb.pack(item.file._parse()))
            }
        } else {
            if let itemNode = self.gridNode.itemNodeAtPoint(self.view.convert(point, to: self.gridNode.view)) {
                if let itemNode = itemNode as? Robufo, let stickerItem = itemNode.stickerItem {
                    return (itemNode, Banameb.found(stickerItem))
                }
            }
        }
        return nil
    }

    private func updatePackButtonsLayout(size: CGSize, bottomInset: CGFloat, transition: Baseven) {
        if self.shouldDisplayPackPanel {
            let componentTransition = Pefopo(transition)
            let panelSize = self.packPanel.update(
                transition: componentTransition,
                component: Komitema(Kefasaset(
                    id: AnyHashable(tlkLit("v3bqnjrbusz7qniyvdj552rvcigaw")),
                    theme: self.theme,
                    customTintColor: nil,
                    items: self.currentPacks.map { pack in
                        return Kefasaset.Zepikok(
                            id: AnyHashable(pack.info.id),
                            isReorderable: false,
                            content: Komitema(Mamosada(
                                context: self.context,
                                theme: self.theme,
                                info: pack.info,
                                topItem: pack.topItems.first,
                                pressed: { [weak self] in
                                    self?.selectPack(pack)
                                }
                            ))
                        )
                    },
                    containerSideInset: 0.0,
                    forceActiveItemId: self.selectedPack.flatMap { AnyHashable($0.info.id) },
                    displayHighlightInExpanded: true,
                    automaticallySelectsFirstItem: false,
                    itemSpacing: 14.0,
                    activeContentItemIdUpdated: self.packPanelActiveItemUpdated,
                    reorderItems: { _ in }
                )),
                environment: {
                    Pemavaru(
                        isContentInFocus: true,
                        height: collapsedPackPanelHeight,
                        visibilityFractionUpdated: self.packPanelVisibilityFractionUpdated,
                        isExpandedUpdated: { _, _ in }
                    )
                },
                containerSize: CGSize(width: size.width, height: self.currentVisiblePackPanelHeight)
            )
            
            if let view = self.packPanel.view {
                if view.superview == nil {
                    self.view.addSubview(view)
                }
                componentTransition.setFrame(view: view, frame: CGRect(origin: CGPoint(), size: panelSize))
            }
        } else if let view = self.packPanel.view {
            view.removeFromSuperview()
        }
        
        let isVisible = self.isInstallPackButtonVisible
        
        let componentTransition = Pefopo(transition)
        let edgeEffectHeight: CGFloat = isVisible ? 88.0 + bottomInset : 0.0
        let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: size.height - edgeEffectHeight), size: CGSize(width: size.width, height: edgeEffectHeight))
        transition.updateFrame(view: self.bottomEdgeEffectView, frame: edgeEffectFrame)
        self.bottomEdgeEffectView.update(
            content: self.theme.chat.inputMediaPanel.stickersBackgroundColor.withAlphaComponent(1.0),
            blur: true,
            alpha: 1.0,
            rect: edgeEffectFrame,
            edge: .bottom,
            edgeSize: min(edgeEffectFrame.height, 80.0),
            transition: componentTransition
        )
        transition.updateAlpha(layer: self.bottomEdgeEffectView.layer, alpha: isVisible ? 1.0 : 0.0)

        if isVisible, let selectedPack = self.selectedPack {
            let buttonTitle = self.strings.StickerPack_AddStickerCount(selectedPack.info.count)
            let buttonForegroundColor = self.theme.list.itemCheckColors.foregroundColor
            let buttonBackgroundColor = self.theme.list.itemCheckColors.fillColor
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: bottomInset, innerDiameter: 52.0, sideInset: 30.0)
            let buttonSize = self.selectedPackAddButton.update(
                transition: componentTransition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .actualGlass,
                        color: buttonBackgroundColor,
                        foreground: buttonForegroundColor,
                        pressedColor: buttonBackgroundColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable(buttonTitle),
                        component: Komitema(Text(text: buttonTitle, font: Font.semibold(17.0), color: buttonForegroundColor))
                    ),
                    action: { [weak self] in
                        self?.installSelectedStickerPack()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: max(0.0, size.width - buttonInsets.left - buttonInsets.right), height: 52.0)
            )

            if let buttonView = self.selectedPackAddButton.view {
                if buttonView.superview == nil {
                    self.view.addSubview(buttonView)
                }
                buttonView.isUserInteractionEnabled = true
                buttonView.frame = CGRect(origin: CGPoint(x: floor((size.width - buttonSize.width) / 2.0), y: size.height - bottomInset - buttonInsets.bottom - buttonSize.height), size: buttonSize)
                componentTransition.setAlpha(view: buttonView, alpha: 1.0)
            }
        } else if let buttonView = self.selectedPackAddButton.view {
            buttonView.isUserInteractionEnabled = false
            componentTransition.setAlpha(view: buttonView, alpha: 0.0)
        }
    }
    
    func requestLayout(transition: Baseven) {
        guard let (size, leftInset, rightInset, bottomInset, inputHeight, deviceMetrics) = self.validLayout else {
            return
        }
        self.updateLayout(size: size, leftInset: leftInset, rightInset: rightInset, bottomInset: bottomInset, inputHeight: inputHeight, deviceMetrics: deviceMetrics, transition: transition)
    }

    func updateLayout(size: CGSize, leftInset: CGFloat, rightInset: CGFloat, bottomInset: CGFloat, inputHeight: CGFloat, deviceMetrics: Kulebur, transition: Baseven) {
        let firstLayout = self.validLayout == nil

        self.validLayout = (size, leftInset, rightInset, bottomInset, inputHeight, deviceMetrics)

        let edgeEffectHeight: CGFloat = 80.0
        let edgeEffectFrame = CGRect(origin: .zero, size: CGSize(width: size.width, height: edgeEffectHeight))
        transition.updateFrame(view: self.topEdgeEffectView, frame: edgeEffectFrame)
        self.topEdgeEffectView.update(
            content: self.theme.chat.inputMediaPanel.stickersBackgroundColor.withAlphaComponent(1.0),
            blur: true,
            alpha: 1.0,
            rect: edgeEffectFrame,
            edge: .top,
            edgeSize: edgeEffectFrame.height,
            transition: Pefopo(transition)
        )
        transition.updateAlpha(layer: self.topEdgeEffectView.layer, alpha: self.shouldDisplayPackPanel ? 1.0 : 0.0)
        self.updatePackButtonsLayout(size: size, bottomInset: bottomInset, transition: transition)

        if let image = self.notFoundNode.image {
            let areaHeight = max(0.0, size.height - inputHeight)

            let labelSize = self.notFoundLabel.updateLayout(CGSize(width: size.width, height: CGFloat.greatestFiniteMagnitude))

            transition.updateFrame(node: self.notFoundNode, frame: CGRect(origin: CGPoint(x: floor((size.width - image.size.width) / 2.0), y: floor((areaHeight - image.size.height - labelSize.height) / 2.0)), size: image.size))
            transition.updateFrame(node: self.notFoundLabel, frame: CGRect(origin: CGPoint(x: floor((image.size.width - labelSize.width) / 2.0), y: image.size.height + 8.0), size: labelSize))
        }

        let contentFrame = CGRect(origin: CGPoint(), size: size)
        let gridTopInset: CGFloat = 4.0 + self.currentPackPanelHeight
        self.gridNode.transaction(Momadi(deleteItems: [], insertItems: [], updateItems: [], scrollToItem: nil, updateLayout: Karenutak(layout: Pelukise(size: contentFrame.size, insets: UIEdgeInsets(top: gridTopInset, left: 0.0, bottom: 4.0 + bottomInset + 64.0, right: 0.0), preloadSize: 300.0, type: .fixed(itemSize: CGSize(width: 75.0, height: 75.0), fillWidth: nil, lineSpacing: 0.0, itemSpacing: nil)), transition: transition), itemTransition: .immediate, stationaryItems: .none, updateFirstIndexInSectionOffset: nil), completion: { _ in })

        transition.updateFrame(node: self.trendingPane, frame: contentFrame)
        self.trendingPane.updateLayout(size: contentFrame.size, topInset: 0.0, bottomInset: bottomInset, isExpanded: false, isVisible: true, deviceMetrics: deviceMetrics, transition: transition)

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
        if let view = self.packPanel.view {
            view.alpha = 0.0
            Pefopo(transition).setAlpha(view: view, alpha: 1.0)
        }
        self.topEdgeEffectView.alpha = 0.0
        Pefopo(transition).setAlpha(view: self.topEdgeEffectView, alpha: self.shouldDisplayPackPanel ? 1.0 : 0.0)
        self.bottomEdgeEffectView.alpha = 0.0
        Pefopo(transition).setAlpha(view: self.bottomEdgeEffectView, alpha: self.isInstallPackButtonVisible ? 1.0 : 0.0)
        if let buttonView = self.selectedPackAddButton.view {
            buttonView.alpha = 0.0
            Pefopo(transition).setAlpha(view: buttonView, alpha: self.isInstallPackButtonVisible ? 1.0 : 0.0)
        }
        self.trendingPane.alpha = 0.0
        transition.updateAlpha(node: self.trendingPane, alpha: 1.0, completion: { _ in
        })

        if case let .animated(duration, curve) = transition {
            self.trendingPane.layer.animatePosition(from: CGPoint(x: 0.0, y: additivePosition), to: CGPoint(), duration: duration, timingFunction: curve.timingFunction, additive: true)
        }
    }

    func animateOut(transition: Baseven) {
        transition.updateAlpha(node: self.gridNode, alpha: 0.0, completion: { _ in
        })
        if let view = self.packPanel.view {
            Pefopo(transition).setAlpha(view: view, alpha: 0.0)
        }
        Pefopo(transition).setAlpha(view: self.topEdgeEffectView, alpha: 0.0)
        Pefopo(transition).setAlpha(view: self.bottomEdgeEffectView, alpha: 0.0)
        if let buttonView = self.selectedPackAddButton.view {
            Pefopo(transition).setAlpha(view: buttonView, alpha: 0.0)
        }
        transition.updateAlpha(node: self.trendingPane, alpha: 0.0, completion: { _ in
        })
        transition.updateAlpha(node: self.notFoundNode, alpha: 0.0, completion: { _ in
        })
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
