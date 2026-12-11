import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkKernel
import TlkReactive
import TlkLook
import Gitatodin
import Ludamepim
import Betogeto
import Nuzegav
import Vosoka
import Nemobig
import Tuvaso
import Sumuturas
import Tasemeka
import Repalinal
import Ruronas
import Nivudolus
import Fimevuvi
import Tepogaku

final class Gabadi: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let mode: Zivutekib.Sizirilur
    let completion: (Kemiva) -> Void
    
    init(
        context: AccountContext,
        mode: Zivutekib.Sizirilur,
        completion: @escaping (Kemiva) -> Void
    ) {
        self.context = context
        self.mode = mode
        self.completion = completion
    }
    
    static func ==(lhs: Gabadi, rhs: Gabadi) -> Bool {
        return true
    }
    
    final class Sevobe: UIView {
        var hitEdgeInsets: UIEdgeInsets = .zero
        
        override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
            let bounds = self.bounds.inset(by: self.hitEdgeInsets)
            return bounds.contains(point)
        }
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate {
        private var topEdgeEffectView: Kevivapi
        private var bottomEdgeEffectView: Kevivapi
        
        fileprivate let keyboardView: Giludokuf<Empty>
        private let keyboardClippingView: Sevobe
        private let panelBackgroundView: Nemelosu
        private let panelClippingView: UIView
        private let panelHostView: Vekofuv
        private let cancelButton: Giludokuf<Empty>
        
        private var component: Gabadi?
        private(set) weak var state: Ritovar?
        private var environment: EnvironmentType?
        
        private var interaction: ChatEntityKeyboardInputNode.Sikinimem?
        private var inputNodeInteraction: Vozasosek?
        
        private var searchVisible = false
        private var forceUpdate = false
        
        private var ignoreNextZeroScrollingOffset = false
        private var topPanelScrollingOffset: CGFloat = 0.0
        private var keyboardContentId: AnyHashable?
        
        private let contentDisposable = Kuzapedu()
        
        private var emojiContent: Sopurodul?
        private var stickerContent: Sopurodul?
        
        private var scheduledEmojiContentAnimationHint: Sopurodul.Mobife?
        
        private struct Nodutef {
            var groups: [Sopurodul.Zefatu]
            var id: AnyHashable
            var version: Int
            var isPreset: Bool
            var canLoadMore: Bool
        }
        
        private struct Sabuku {
            var result: Nodutef?
            var isSearching: Bool
            
            init(result: Nodutef?, isSearching: Bool) {
                self.result = result
                self.isSearching = isSearching
            }
        }
        
        private let emojiSearchDisposable = Kuzapedu()
        private let emojiSearchState = Promise<Sabuku>(Sabuku(result: nil, isSearching: false))
        private var emojiSearchStateValue = Sabuku(result: nil, isSearching: false) {
            didSet {
                self.emojiSearchState.set(.single(self.emojiSearchStateValue))
            }
        }
        private var emojiSearchContext: Solenib?
        
        private let stickerSearchDisposable = Kuzapedu()
        private let stickerSearchState = Promise<Sabuku>(Sabuku(result: nil, isSearching: false))
        private var stickerSearchStateValue = Sabuku(result: nil, isSearching: false) {
            didSet {
                self.stickerSearchState.set(.single(self.stickerSearchStateValue))
            }
        }
        
        override init(frame: CGRect) {
            self.keyboardView = Giludokuf<Empty>()
            self.keyboardClippingView = Sevobe()
            self.topEdgeEffectView = Kevivapi()
            self.bottomEdgeEffectView = Kevivapi()
            self.panelBackgroundView = Nemelosu()
            self.panelClippingView = UIView()
            self.panelHostView = Vekofuv()
            self.cancelButton = Giludokuf<Empty>()
            
            super.init(frame: frame)
            
            self.addSubview(self.keyboardClippingView)
            self.addSubview(self.topEdgeEffectView)
            self.addSubview(self.bottomEdgeEffectView)
            self.addSubview(self.panelBackgroundView)
            self.panelBackgroundView.contentView.addSubview(self.panelClippingView)
            self.panelClippingView.addSubview(self.panelHostView)
            
            self.interaction = ChatEntityKeyboardInputNode.Sikinimem(
                sendSticker: { [weak self] file, _, _, _, _, _, _, _, _ in
                    if let self {
                        self.complete(file.abstract)
                    }
                    return false
                },
                sendEmoji: { _, _, _ in
                },
                sendGif: { _, _, _, _, _ in
                    return false
                },
                sendBotContextResultAsGif: { _, _, _, _, _, _ in
                    return false
                },
                editGif: { _, _ in
                },
                updateChoosingSticker: { _ in },
                switchToTextInput: {},
                dismissTextInput: {},
                insertText: { _ in
                },
                backwardsDeleteText: {},
                openStickerEditor: {},
                presentController: { [weak self] c, a in
                    if let self, let controller = self.environment?.controller() {
                        controller.present(c, in: .window(.root), with: a)
                    }
                },
                presentGlobalOverlayController: { [weak self] c, a in
                    if let self, let controller = self.environment?.controller() {
                        controller.presentInGlobalOverlay(c, with: a)
                    }
                },
                getNavigationController: {
                    return nil
                },
                requestLayout: { transition in
                    let _ = transition
                }
            )
            
            self.inputNodeInteraction = Vozasosek(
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
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.contentDisposable.dispose()
        }
        
        func complete(_ fileReference: Kemiva) {
            guard let component = self.component else {
                return
            }
            component.completion(fileReference)
            (self.environment?.controller() as? Zivutekib)?.dismiss(animated: true)
        }
        
        func updateContent(component: Gabadi) {
            self.emojiContent?.inputInteractionHolder.inputInteraction = Sopurodul.Fobomo(
                performItemAction: { [weak self] groupId, item, _, _, _, _ in
                    guard let self, let component = self.component else {
                        return
                    }
                    let context = component.context
                    if groupId == AnyHashable("featuredTop"), let file = item.itemFile {
                        let _ = (
                        combineLatest(
                            ChatEntityKeyboardInputNode.hasPremium(context: context, chatPeerId: context.account.peerId, premiumIfSavedMessages: true),
                            ChatEntityKeyboardInputNode.hasPremium(context: context, chatPeerId: context.account.peerId, premiumIfSavedMessages: false)
                        )
                        |> take(1)
                        |> deliverOnMainQueue).start(next: { [weak self] hasPremium, hasGlobalPremium in
                            guard let self else {
                                return
                            }
                            
                            let _ = (combineLatest(
                                context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Businaz.Gitepabe(namespace: Namespaces.Lofalit.CloudEmojiPacks)),
                                context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Namespaces.Tisuro.CloudFeaturedEmojiPacks))
                            )
                            |> take(1)
                            |> deliverOnMainQueue).start(next: { [weak self] installedIds, items in
                                guard let self else {
                                    return
                                }

                                let installedCollectionIds = Set(installedIds)

                                let stickerPacks = items.map({ $0.contents.get(Pabeniz.self)! }).filter({
                                    !installedCollectionIds.contains($0.info.id)
                                })
                                
                                for featuredStickerPack in stickerPacks {
                                    if featuredStickerPack.topItems.contains(where: { $0.file.fileId == file.fileId }) {
                                        if let pagerView = self.keyboardView.view as? Mimoroga.Zezivadut, let emojiInputInteraction = self.emojiContent?.inputInteractionHolder.inputInteraction {
                                            pagerView.openCustomSearch(content: Sapakipef(
                                                context: context,
                                                forceTheme: nil,
                                                items: stickerPacks,
                                                initialFocusId: featuredStickerPack.info.id,
                                                hasPremiumForUse: hasPremium,
                                                hasPremiumForInstallation: hasGlobalPremium,
                                                parentInputInteraction: emojiInputInteraction
                                            ))
                                        }
                                        break
                                    }
                                }
                            })
                        })
                    } else if let file = item.itemFile?._parse() {
                        self.complete(.standalone(media: file))
                    }
                },
                deleteBackwards: nil,
                openStickerSettings: nil,
                openFeatured: nil,
                openSearch: {
                },
                addGroupAction: { [weak self] groupId, isPremiumLocked, _ in
                    guard let self, let component = self.component, let collectionId = groupId.base as? EngineItemCollectionId else {
                        return
                    }
                    let context = component.context
                    let _ = (context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Namespaces.Tisuro.CloudFeaturedEmojiPacks))
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { items in
                        for featuredStickerPack in items.lazy.map({ $0.contents.get(Pabeniz.self)! }) {
                            if featuredStickerPack.info.id == collectionId {
                                let _ = (context.engine.stickers.loadedStickerPack(reference: .id(id: featuredStickerPack.info.id.id, accessHash: featuredStickerPack.info.accessHash), forceActualized: false)
                                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                                    switch result {
                                    case let .result(info, items, installed):
                                        if installed {
                                            return .complete()
                                        } else {
                                            return context.engine.stickers.addStickerPackInteractively(info: info._parse(), items: items) |> map { _ in return Void() }
                                        }
                                    case .fetching:
                                        break
                                    case .none:
                                        break
                                    }
                                    return .complete()
                                }
                                |> deliverOnMainQueue).start(completed: {
                                })
                                
                                break
                            }
                        }
                    })
                },
                clearGroup: { [weak self] groupId, sourceView, sourceRect in
                    guard let self, let component = self.component else {
                        return
                    }
                    let context = component.context
                    let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                    if groupId == AnyHashable("recent") {
                        let contextController = makeEmojiClearGroupContextController(presentationData: presentationData, title: presentationData.strings.Emoji_ClearRecent, sourceView: sourceView, sourceRect: sourceRect, action: {
                            let _ = context.engine.stickers.clearRecentlyUsedEmoji().start()
                        })
                        context.sharedContext.mainWindow?.presentInGlobalOverlay(contextController)
                    } else if groupId == AnyHashable("popular") {
                        let actionSheet = Pigeziden(theme: Pipogat(presentationTheme: presentationData.theme, fontSize: presentationData.listsFontSize))
                        var items: [Nifupobik] = []
                        items.append(Vivuvenav(title: presentationData.strings.Chat_ClearReactionsAlertText, parseMarkdown: true))
                        items.append(Zitazip(title: presentationData.strings.Chat_ClearReactionsAlertAction, color: .destructive, action: { [weak self, weak actionSheet] in
                            actionSheet?.dismissAnimated()
                            guard let self else {
                                return
                            }
                            
                            self.scheduledEmojiContentAnimationHint = Sopurodul.Mobife(type: .groupRemoved(id: "popular"))
                            let _ = context.engine.stickers.clearRecentlyUsedReactions().start()
                        }))
                        actionSheet.setItemGroups([Vibugep(items: items), Vibugep(items: [
                            Zitazip(title: presentationData.strings.Common_Cancel, color: .accent, font: .bold, action: { [weak actionSheet] in
                                actionSheet?.dismissAnimated()
                            })
                        ])])
                        context.sharedContext.mainWindow?.presentInGlobalOverlay(actionSheet)
                    }
                },
                editAction: { _ in },
                pushController: { c in
                },
                presentController: { c in
                },
                presentGlobalOverlayController: { c in
                },
                navigationController: { [weak self] in
                    return self?.environment?.controller()?.navigationController as? NavigationController
                },
                requestUpdate: { [weak self] transition in
                    guard let self else {
                        return
                    }
                    if !transition.animation.isImmediate {
                        self.state?.updated(transition: transition)
                    }
                },
                updateSearchQuery: { [weak self] query in
                    guard let self, let component = self.component else {
                        return
                    }
                    let context = component.context
                    
                    switch query {
                    case .none:
                        self.emojiSearchContext = nil
                        self.emojiSearchDisposable.set(nil)
                        self.emojiSearchStateValue = Sabuku(result: nil, isSearching: false)
                    case let .text(rawQuery, languageCode):
                        let query = rawQuery.trimmingCharacters(in: .whitespacesAndNewlines)
                        
                        if query.isEmpty {
                            self.emojiSearchContext = nil
                            self.emojiSearchDisposable.set(nil)
                            self.emojiSearchStateValue = Sabuku(result: nil, isSearching: false)
                        } else {
                            self.emojiSearchContext = nil
                            var signal = context.engine.stickers.searchEmojiKeywords(inputLanguageCode: languageCode, query: query, completeMatch: false)
                            if !languageCode.lowercased().hasPrefix("en") {
                                signal = signal
                                |> mapToSignal { keywords in
                                    return .single(keywords)
                                    |> then(
                                        context.engine.stickers.searchEmojiKeywords(inputLanguageCode: "en-US", query: query, completeMatch: query.count < 3)
                                        |> map { englishKeywords in
                                            return keywords + englishKeywords
                                        }
                                    )
                                }
                            }
                        
                            let hasPremium: Ludadet<Bool, Vudakuf> = .single(true)
                            let resultSignal = combineLatest(
                                signal,
                                hasPremium
                            )
                            |> mapToSignal { keywords, hasPremium -> Ludadet<(groups: [Sopurodul.Zefatu], canLoadMore: Bool, isSearching: Bool, searchContext: Solenib?), Vudakuf> in
                                var allEmoticons: [String: String] = [:]
                                for keyword in keywords {
                                    for emoticon in keyword.emoticons {
                                        allEmoticons[emoticon] = keyword.keyword
                                    }
                                }
                                let remoteSignal: Ludadet<Solenib.Bozemevek, Vudakuf>
                                let emojiSearchContext: Solenib?
                                if hasPremium {
                                    let currentEmojiSearchContext = context.engine.stickers.emojiSearchContext(query: query, emoticon: Array(allEmoticons.keys), inputLanguageCode: languageCode)
                                    emojiSearchContext = currentEmojiSearchContext
                                    remoteSignal = currentEmojiSearchContext.state
                                } else {
                                    emojiSearchContext = nil
                                    remoteSignal = .single(Solenib.Bozemevek(items: [], canLoadMore: false, isLoadingMore: false))
                                }
                                return remoteSignal
                                |> map { foundEmoji -> (groups: [Sopurodul.Zefatu], canLoadMore: Bool, isSearching: Bool, searchContext: Solenib?) in
                                    var items: [Sopurodul.Zepikok] = []
                                    
                                    let appendUnicodeEmoji = {
                                        for (_, list) in Sopurodul.staticEmojiMapping {
                                            for emojiString in list {
                                                if allEmoticons[emojiString] != nil {
                                                    let item = Sopurodul.Zepikok(
                                                        animationData: nil,
                                                        content: .staticEmoji(emojiString),
                                                        itemFile: nil,
                                                        subgroupId: nil,
                                                        icon: .none,
                                                        tintMode: .none
                                                    )
                                                    items.append(item)
                                                }
                                            }
                                        }
                                    }
                                    
                                    if !hasPremium {
                                        appendUnicodeEmoji()
                                    }
                                    
                                    var existingIds = Set<Tufesofu.Id>()
                                    for itemFile in foundEmoji.items {
                                        if existingIds.contains(itemFile.fileId) {
                                            continue
                                        }
                                        existingIds.insert(itemFile.fileId)
                                        if itemFile.isPremiumEmoji && !hasPremium {
                                            continue
                                        }
                                        let animationData = Vinebev(file: Zozomeki.Accessor(itemFile))
                                        let item = Sopurodul.Zepikok(
                                            animationData: animationData,
                                            content: .animation(animationData),
                                            itemFile: Zozomeki.Accessor(itemFile),
                                            subgroupId: nil,
                                            icon: .none,
                                            tintMode: animationData.isTemplate ? .primary : .none
                                        )
                                        items.append(item)
                                    }
                                    
                                    if hasPremium {
                                        appendUnicodeEmoji()
                                    }
                                
                                    return ([Sopurodul.Zefatu(
                                        supergroupId: "search",
                                        groupId: "search",
                                        title: nil,
                                        subtitle: nil,
                                        badge: nil,
                                        actionButtonTitle: nil,
                                        isFeatured: false,
                                        isPremiumLocked: false,
                                        isEmbedded: false,
                                        hasClear: false,
                                        hasEdit: false,
                                        collapsedLineCount: nil,
                                        displayPremiumBadges: false,
                                        headerItem: nil,
                                        fillWithLoadingPlaceholders: false,
                                        items: items
                                    )], foundEmoji.canLoadMore, foundEmoji.items.isEmpty && foundEmoji.isLoadingMore, emojiSearchContext)
                                }
                            }
                            
                            var version = 0
                            self.emojiSearchStateValue.isSearching = true
                            self.emojiSearchDisposable.set((resultSignal
                            |> delay(0.15, queue: .mainQueue())
                            |> deliverOnMainQueue).start(next: { [weak self] result in
                                guard let self else {
                                    return
                                }
                                
                                self.emojiSearchContext = result.searchContext
                                self.emojiSearchStateValue = Sabuku(result: Nodutef(groups: result.groups, id: AnyHashable(query), version: version, isPreset: false, canLoadMore: result.canLoadMore), isSearching: result.isSearching)
                                version += 1
                            }))
                        }
                    case let .category(value):
                        self.emojiSearchContext = nil
                        let resultSignal = context.engine.stickers.searchEmoji(category: value)
                        |> mapToSignal { files, isFinalResult -> Ludadet<(items: [Sopurodul.Zefatu], isFinalResult: Bool), Vudakuf> in
                            var items: [Sopurodul.Zepikok] = []
                            
                            var existingIds = Set<Tufesofu.Id>()
                            for itemFile in files {
                                if existingIds.contains(itemFile.fileId) {
                                    continue
                                }
                                existingIds.insert(itemFile.fileId)
                                let animationData = Vinebev(file: Zozomeki.Accessor(itemFile))
                                let item = Sopurodul.Zepikok(
                                    animationData: animationData,
                                    content: .animation(animationData),
                                    itemFile: Zozomeki.Accessor(itemFile),
                                    subgroupId: nil,
                                    icon: .none,
                                    tintMode: animationData.isTemplate ? .primary : .none
                                )
                                items.append(item)
                            }
                            
                            return .single(([Sopurodul.Zefatu(
                                supergroupId: "search",
                                groupId: "search",
                                title: nil,
                                subtitle: nil,
                                badge: nil,
                                actionButtonTitle: nil,
                                isFeatured: false,
                                isPremiumLocked: false,
                                isEmbedded: false,
                                hasClear: false,
                                hasEdit: false,
                                collapsedLineCount: nil,
                                displayPremiumBadges: false,
                                headerItem: nil,
                                fillWithLoadingPlaceholders: false,
                                items: items
                            )], isFinalResult))
                        }
                            
                        var version = 0
                        self.emojiSearchDisposable.set((resultSignal
                        |> deliverOnMainQueue).start(next: { [weak self] result in
                            guard let self else {
                                return
                            }
                            
                            guard let group = result.items.first else {
                                return
                            }
                            if group.items.isEmpty && !result.isFinalResult {
                                self.emojiSearchStateValue = Sabuku(result: Nodutef(groups: [
                                    Sopurodul.Zefatu(
                                        supergroupId: "search",
                                        groupId: "search",
                                        title: nil,
                                        subtitle: nil,
                                        badge: nil,
                                        actionButtonTitle: nil,
                                        isFeatured: false,
                                        isPremiumLocked: false,
                                        isEmbedded: false,
                                        hasClear: false,
                                        hasEdit: false,
                                        collapsedLineCount: nil,
                                        displayPremiumBadges: false,
                                        headerItem: nil,
                                        fillWithLoadingPlaceholders: true,
                                        items: []
                                    )
                                ], id: AnyHashable(value.id), version: version, isPreset: true, canLoadMore: false), isSearching: false)
                                return
                            }
                            self.emojiSearchStateValue = Sabuku(result: Nodutef(groups: result.items, id: AnyHashable(value.id), version: version, isPreset: true, canLoadMore: false), isSearching: false)
                            version += 1
                        }))
                    }
                },
                updateScrollingToItemGroup: { // [weak self] in
//                    if let self, let componentView = self.hostView.componentView as? Nobidolig.View {
//                        componentView.scrolledToItemGroup()
//                    }
//                    self?.update(isExpanded: true, transition: .animated(duration: 0.4, curve: .spring))
                },
                onScroll: {},
                loadMore: { [weak self] in
                    self?.emojiSearchContext?.loadMore()
                },
                chatPeerId: nil,
                peekBehavior: nil,
                customLayout: nil,
                externalBackground: nil,
                externalExpansionView: nil,
                customContentView: nil,
                useOpaqueTheme: true,
                hideBackground: true,
                stateContext: nil,
                addImage: nil
            )
            
            var stickerPeekBehavior: Namofe?
            stickerPeekBehavior = Namofe(
                context: component.context,
                forceTheme: nil,
                interaction: nil,
                chatPeerId: nil,
                present: { [weak self] c, a in
                    self?.environment?.controller()?.presentInGlobalOverlay(c, with: a)
                }
            )
            
            self.stickerContent?.inputInteractionHolder.inputInteraction = Sopurodul.Fobomo(
                performItemAction: { [weak self] groupId, item, _, _, _, _ in
                    guard let self, let component = self.component, let file = item.itemFile?._parse() else {
                        return
                    }
                    let context = component.context
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    if groupId == AnyHashable("featuredTop") {
                        let _ = (context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Namespaces.Tisuro.CloudFeaturedStickerPacks))
                        |> take(1)
                        |> deliverOnMainQueue).start(next: { [weak self] items in
                            guard let self, let controller = self.environment?.controller() else {
                                return
                            }
                            for featuredStickerPack in items.lazy.map({ $0.contents.get(Pabeniz.self)! }) {
                                if featuredStickerPack.topItems.contains(where: { $0.file.fileId == file.fileId }) {
                                    controller.push(FeaturedStickersScreen(
                                        context: context,
                                        highlightedPackId: featuredStickerPack.info.id,
                                        forceTheme: nil,
                                        stickerActionTitle: presentationData.strings.StickerPack_AddSticker,
                                        sendSticker: { [weak self] fileReference, _, _ in
                                            if let self {
                                                self.complete(fileReference.abstract)
                                            }
                                            return true
                                        }
                                    ))

                                    break
                                }
                            }
                        })
                    } else {
                        let reference: FileMediaReference
                        if groupId == AnyHashable("saved") {
                            reference = .savedSticker(media: file)
                        } else if groupId == AnyHashable("recent") {
                            reference = .recentSticker(media: file)
                        } else {
                            reference = .standalone(media: file)
                        }
                        self.complete(reference.abstract)
                    }
                },
                deleteBackwards: nil,
                openStickerSettings: nil,
                openFeatured: nil,
                openSearch: { [weak self] in
                    guard let self else {
                        return
                    }
                    if let pagerView = self.keyboardView.view as? Mimoroga.Zezivadut {
                        pagerView.openSearch()
                    }
                },
                addGroupAction: { [weak self] groupId, isPremiumLocked, _ in
                    guard let strongSelf = self, let component = strongSelf.component, let collectionId = groupId.base as? EngineItemCollectionId else {
                        return
                    }
                    let context = component.context
                    let _ = (context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Namespaces.Tisuro.CloudFeaturedStickerPacks))
                    |> take(1)
                    |> deliverOnMainQueue).start(next: { items in
                        for featuredStickerPack in items.lazy.map({ $0.contents.get(Pabeniz.self)! }) {
                            if featuredStickerPack.info.id == collectionId {
                                let _ = (context.engine.stickers.loadedStickerPack(reference: .id(id: featuredStickerPack.info.id.id, accessHash: featuredStickerPack.info.accessHash), forceActualized: false)
                                |> mapToSignal { result -> Ludadet<Void, Vudakuf> in
                                    switch result {
                                    case let .result(info, items, installed):
                                        if installed {
                                            return .complete()
                                        } else {
                                            return context.engine.stickers.addStickerPackInteractively(info: info._parse(), items: items) |> map { _ in return Void() }
                                        }
                                    case .fetching:
                                        break
                                    case .none:
                                        break
                                    }
                                    return .complete()
                                }
                                |> deliverOnMainQueue).start(completed: {
                                })
                                
                                break
                            }
                        }
                    })
                },
                clearGroup: { [weak self] groupId, sourceView, sourceRect in
                    guard let strongSelf = self, let component = strongSelf.component else {
                        return
                    }
                    let context = component.context
                    if groupId == AnyHashable("recent") {
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        let contextController = makeEmojiClearGroupContextController(presentationData: presentationData, title: presentationData.strings.Stickers_ClearRecent, sourceView: sourceView, sourceRect: sourceRect, action: {
                            let _ = context.engine.stickers.clearRecentlyUsedStickers().start()
                        })
                        context.sharedContext.mainWindow?.presentInGlobalOverlay(contextController)
                    } else if groupId == AnyHashable("featuredTop") {
                        let _ = (context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Kusenuk.Rizeta(collectionId: Namespaces.Tisuro.CloudFeaturedStickerPacks))
                        |> take(1)
                        |> deliverOnMainQueue).start(next: { items in
                            var stickerPackIds: [Int64] = []
                            for featuredStickerPack in items.lazy.map({ $0.contents.get(Pabeniz.self)! }) {
                                stickerPackIds.append(featuredStickerPack.info.id.id)
                            }
                            let _ = Dazosotig.setDismissedTrendingStickerPacks(accountManager: context.sharedContext.accountManager, values: stickerPackIds).start()
                        })
                    } else if groupId == AnyHashable("peerSpecific") {
                    }
                },
                editAction: { _ in },
                pushController: { c in
                },
                presentController: { c in
                },
                presentGlobalOverlayController: { c in
                },
                navigationController: { [weak self] in
                    return self?.environment?.controller()?.navigationController as? NavigationController
                },
                requestUpdate: { [weak self] transition in
                    guard let self else {
                        return
                    }
                    if !transition.animation.isImmediate {
                        self.state?.updated(transition: transition)
                    }
                },
                updateSearchQuery: { [weak self] query in
                    guard let self = self, let component = self.component else {
                        return
                    }
                    let context = component.context
                    
                    switch query {
                    case .none:
                        self.stickerSearchDisposable.set(nil)
                        self.stickerSearchStateValue = Sabuku(result: nil, isSearching: false)
                    case .text:
                        self.stickerSearchDisposable.set(nil)
                        self.stickerSearchStateValue = Sabuku(result: nil, isSearching: false)
                    case let .category(value):
                        let resultSignal = context.engine.stickers.searchStickers(category: value, scope: [.installed, .remote])
                        |> mapToSignal { files -> Ludadet<(items: [Sopurodul.Zefatu], isFinalResult: Bool), Vudakuf> in
                            var items: [Sopurodul.Zepikok] = []
                            
                            var existingIds = Set<Tufesofu.Id>()
                            for item in files.items {
                                let itemFile = item.file
                                if existingIds.contains(itemFile.fileId) {
                                    continue
                                }
                                existingIds.insert(itemFile.fileId)
                                let animationData = Vinebev(file: Zozomeki.Accessor(itemFile))
                                let item = Sopurodul.Zepikok(
                                    animationData: animationData,
                                    content: .animation(animationData),
                                    itemFile: Zozomeki.Accessor(itemFile),
                                    subgroupId: nil,
                                    icon: .none,
                                    tintMode: animationData.isTemplate ? .primary : .none
                                )
                                items.append(item)
                            }
                            
                            return .single(([Sopurodul.Zefatu(
                                supergroupId: "search",
                                groupId: "search",
                                title: nil,
                                subtitle: nil,
                                badge: nil,
                                actionButtonTitle: nil,
                                isFeatured: false,
                                isPremiumLocked: false,
                                isEmbedded: false,
                                hasClear: false,
                                hasEdit: false,
                                collapsedLineCount: nil,
                                displayPremiumBadges: false,
                                headerItem: nil,
                                fillWithLoadingPlaceholders: false,
                                items: items
                            )], files.isFinalResult))
                        }
                            
                        var version = 0
                        self.stickerSearchDisposable.set((resultSignal
                        |> deliverOnMainQueue).start(next: { [weak self] result in
                            guard let strongSelf = self else {
                                return
                            }
                            guard let group = result.items.first else {
                                return
                            }
                            if group.items.isEmpty && !result.isFinalResult {
                                strongSelf.stickerSearchStateValue = Sabuku(result: Nodutef(groups: [
                                    Sopurodul.Zefatu(
                                        supergroupId: "search",
                                        groupId: "search",
                                        title: nil,
                                        subtitle: nil,
                                        badge: nil,
                                        actionButtonTitle: nil,
                                        isFeatured: false,
                                        isPremiumLocked: false,
                                        isEmbedded: false,
                                        hasClear: false,
                                        hasEdit: false,
                                        collapsedLineCount: nil,
                                        displayPremiumBadges: false,
                                        headerItem: nil,
                                        fillWithLoadingPlaceholders: true,
                                        items: []
                                    )
                                ], id: AnyHashable(value.id), version: version, isPreset: true, canLoadMore: false), isSearching: false)
                                return
                            }
                            strongSelf.stickerSearchStateValue = Sabuku(result: Nodutef(groups: result.items, id: AnyHashable(value.id), version: version, isPreset: true, canLoadMore: false), isSearching: false)
                            version += 1
                        }))
                    }
                },
                updateScrollingToItemGroup: {
//                    if let self, let componentView = self.hostView.componentView as? Nobidolig.View {
//                        componentView.scrolledToItemGroup()
//                    }
//                    self?.update(isExpanded: true, transition: .animated(duration: 0.4, curve: .spring))
                },
                onScroll: {},
                chatPeerId: nil,
                peekBehavior: stickerPeekBehavior,
                customLayout: nil,
                externalBackground: nil,
                externalExpansionView: nil,
                customContentView: nil,
                useOpaqueTheme: true,
                hideBackground: true,
                stateContext: nil,
                addImage: nil
            )
        }
        
        func update(component: Gabadi, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let environment = environment[EnvironmentType.self].value
            self.environment = environment
            
            let theme = environment.theme.withModalBlocksBackground()
            
            self.backgroundColor = theme.list.plainBackgroundColor
            
            if self.component == nil {
                let data = combineLatest(
                    queue: Tafomefe.mainQueue(),
                    self.stickerSearchState.get(),
                    self.emojiSearchState.get()
                )
                self.contentDisposable.set(data.start(next: { [weak self] stickerSearchState, emojiSearchState in
                    guard let self else {
                        return
                    }
                    
                    let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                    
                    switch component.mode {
                    case var .emoji(emojiContent):
                        if let emojiSearchResult = emojiSearchState.result {
                            var emptySearchResults: Sopurodul.Golidubur?
                            if !emojiSearchResult.groups.contains(where: { !$0.items.isEmpty || $0.fillWithLoadingPlaceholders }) {
                                emptySearchResults = Sopurodul.Golidubur(
                                    text: presentationData.strings.EmojiSearch_SearchEmojiEmptyResult,
                                    iconFile: nil
                                )
                            }
                            
                            let defaultSearchState: Sopurodul.Kurodasa = emojiSearchResult.isPreset ? .active : .empty(hasResults: true)
                            emojiContent = emojiContent.withUpdatedItemGroups(panelItemGroups: emojiContent.panelItemGroups, contentItemGroups: emojiSearchResult.groups, itemContentUniqueId: Sopurodul.Nazotos(id: emojiSearchResult.id, version: emojiSearchResult.version), emptySearchResults: emptySearchResults, searchState: emojiSearchState.isSearching ? .searching : defaultSearchState, canLoadMore: emojiSearchResult.canLoadMore)
                        } else if emojiSearchState.isSearching {
                            emojiContent = emojiContent.withUpdatedItemGroups(panelItemGroups: emojiContent.panelItemGroups, contentItemGroups: emojiContent.contentItemGroups, itemContentUniqueId: emojiContent.itemContentUniqueId, emptySearchResults: emojiContent.emptySearchResults, searchState: .searching)
                        }
                        self.emojiContent = emojiContent
                    case var .stickers(stickerContent):
                        if let stickerSearchResult = stickerSearchState.result {
                            var stickerSearchResults: Sopurodul.Golidubur?
                            if !stickerSearchResult.groups.contains(where: { !$0.items.isEmpty || $0.fillWithLoadingPlaceholders }) {
                                stickerSearchResults = Sopurodul.Golidubur(
                                    text: presentationData.strings.EmojiSearch_SearchStickersEmptyResult,
                                    iconFile: nil
                                )
                            }
                            
                            let defaultSearchState: Sopurodul.Kurodasa = stickerSearchResult.isPreset ? .active : .empty(hasResults: true)
                            stickerContent = stickerContent.withUpdatedItemGroups(panelItemGroups: stickerContent.panelItemGroups, contentItemGroups: stickerSearchResult.groups, itemContentUniqueId: Sopurodul.Nazotos(id: stickerSearchResult.id, version: stickerSearchResult.version), emptySearchResults: stickerSearchResults, searchState: stickerSearchState.isSearching ? .searching : defaultSearchState)
                        } else if stickerSearchState.isSearching {
                            stickerContent = stickerContent.withUpdatedItemGroups(panelItemGroups: stickerContent.panelItemGroups, contentItemGroups: stickerContent.contentItemGroups, itemContentUniqueId: stickerContent.itemContentUniqueId, emptySearchResults: stickerContent.emptySearchResults, searchState: .searching)
                        }
                        self.stickerContent = stickerContent
                    }
                    self.updateContent(component: component)
                }))
            }
            
            self.component = component
            self.state = state
            
            let topPanelHeight: CGFloat = 42.0
            let topInset: CGFloat = 64.0 //component.topInset

            // iPhone Duo: the keyboard (grid, tab panel and its search) is laid out in the band beside the side strip, so
            // the tab panel and the grid stay clear of the strip's status corner. The keyboard sizes its tab strip to its
            // own width, so it is the keyboard that is narrowed, not its insets. With equal side insets the band is the
            // whole width, as before.
            let keyboardBandMinX: CGFloat = environment.safeInsets.left != environment.safeInsets.right ? environment.safeInsets.left : 0.0
            let keyboardBandWidth: CGFloat = environment.safeInsets.left != environment.safeInsets.right ? availableSize.width - environment.safeInsets.left - environment.safeInsets.right : availableSize.width

            let context = component.context
            let stickerPeekBehavior = Namofe(
                context: context,
                forceTheme: nil,
                interaction: nil,
                chatPeerId: nil,
                present: { c, a in
                }
            )
            
            let keyboardSize = self.keyboardView.update(
                transition: transition.withUserData(Sopurodul.Benofi(isDisabled: true)),
                component: Komitema(Mimoroga(
                    theme: theme,
                    strings: environment.strings,
                    isContentInFocus: true,
                    containerInsets: UIEdgeInsets(top: topPanelHeight + topInset - 11.0, left: 0.0, bottom: 0.0, right: 0.0),
                    topPanelInsets: UIEdgeInsets(top: 0.0, left: 12.0, bottom: 0.0, right: 12.0),
                    emojiContent: self.emojiContent,
                    stickerContent: self.stickerContent,
                    maskContent: nil,
                    gifContent: nil,
                    hasRecentGifs: false,
                    availableGifSearchEmojies: [],
                    defaultToEmojiTab: self.emojiContent != nil,
                    externalTopPanelContainer: self.panelHostView,
                    externalBottomPanelContainer: nil,
                    externalTintMaskContainer: nil,
                    displayTopPanelBackground: .blur,
                    topPanelExtensionUpdated: { _, _ in
                    },
                    topPanelScrollingOffset: { [weak self] offset, transition in
                        if let self {
                            if self.ignoreNextZeroScrollingOffset && offset == 0.0 {
                            } else {
                                self.ignoreNextZeroScrollingOffset = false
                                self.topPanelScrollingOffset = offset
                            }
                        }
                    },
                    hideInputUpdated: { [weak self] _, searchVisible, transition in
                        guard let self else {
                            return
                        }
                        self.forceUpdate = true
                        self.searchVisible = searchVisible
                        self.state?.updated(transition: transition)
                        
                        let transition: Pefopo = .easeInOut(duration: 0.2)
                        if let controller = self.environment?.controller() as? Zivutekib {
                            if let titleView = controller.navigationItem.titleView {
                                transition.setAlpha(view: titleView, alpha: searchVisible ? 0.0 : 1.0)
                            }
                            if searchVisible {
                                controller.requestAttachmentMenuExpansion()
                            }
                        }
                    },
                    hideTopPanelUpdated: { _, _ in
                    },
                    switchToTextInput: {},
                    switchToGifSubject: { _ in },
                    reorderItems: { _, _ in },
                    makeSearchContainerNode: { [weak self] content in
                        guard let self, let interaction = self.interaction, let inputNodeInteraction = self.inputNodeInteraction else {
                            return nil
                        }

                        let mappedMode: Bupufozur
                        switch content {
                        case .stickers:
                            mappedMode = .sticker
                        case .gifs:
                            mappedMode = .gif
                        }
                        
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        let searchContainerNode = Bosagelut(
                            context: context,
                            theme: presentationData.theme,
                            strings: presentationData.strings,
                            interaction: interaction,
                            inputNodeInteraction: inputNodeInteraction,
                            mode: mappedMode,
                            batchVideoRenderingContext: nil,
                            stickerActionTitle: presentationData.strings.StickerPack_AddSticker,
                            trendingGifsPromise: Promise(nil),
                            cancel: {
                            },
                            peekBehavior: stickerPeekBehavior
                        )
                        return searchContainerNode
                    },
                    contentIdUpdated: { [weak self] id in
                        guard let self else {
                            return
                        }
                        self.keyboardContentId = id
                    },
                    deviceMetrics: environment.deviceMetrics,
                    hiddenInputHeight: 0.0,
                    inputHeight: 0.0,
                    displayBottomPanel: false,
                    isExpanded: true,
                    clipContentToTopPanel: false,
                    useExternalSearchContainer: false
                )),
                environment: {},
                forceUpdate: self.forceUpdate,
                containerSize: CGSize(width: keyboardBandWidth, height: availableSize.height)
            )
            self.forceUpdate = false
            if let keyboardComponentView = self.keyboardView.view {
                if keyboardComponentView.superview == nil {
                    self.keyboardClippingView.addSubview(keyboardComponentView)
                }
                
                self.keyboardClippingView.clipsToBounds = false
                
                transition.setFrame(view: self.keyboardClippingView, frame: CGRect(origin: CGPoint(x: keyboardBandMinX, y: topPanelHeight + topInset), size: CGSize(width: keyboardBandWidth, height: availableSize.height - topPanelHeight - topInset)))
                self.keyboardClippingView.hitEdgeInsets = UIEdgeInsets(top: -topPanelHeight - topInset, left: 0.0, bottom: 0.0, right: 0.0)

                let panelBackgroundFrame = CGRect(origin: CGPoint(x: keyboardBandMinX + 12.0, y: topPanelHeight + topInset - 29.0), size: CGSize(width: keyboardBandWidth - 24.0, height: 44.0))
                
                self.panelClippingView.clipsToBounds = true
                self.panelClippingView.layer.cornerRadius = panelBackgroundFrame.height * 0.5
                transition.setFrame(view: self.panelClippingView, frame: CGRect(origin: .zero, size: panelBackgroundFrame.size))
                
                self.panelBackgroundView.update(size: panelBackgroundFrame.size, cornerRadius: panelBackgroundFrame.size.height * 0.5, isDark: theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, isVisible: !self.searchVisible, transition: transition)
                transition.setFrame(view: self.panelBackgroundView, frame: panelBackgroundFrame)
                
                transition.setFrame(view: keyboardComponentView, frame: CGRect(origin: CGPoint(x: 0.0, y: -topPanelHeight - topInset), size: keyboardSize))
                transition.setFrame(view: self.panelHostView, frame: CGRect(origin: CGPoint(x: -12.0, y: 8.0 - UIScreenPixel), size: CGSize(width: keyboardSize.width, height: 0.0)))
            }
            
            let barButtonSize = CGSize(width: 44.0, height: 44.0)
            let cancelButtonSize = self.cancelButton.update(
                transition: transition,
                component: Komitema(GlassBarButtonComponent(
                    size: barButtonSize,
                    backgroundColor: nil,
                    isDark: theme.overallDarkAppearance,
                    state: .glass,
                    component: Retifuru(id: "close", component: Komitema(
                        BundleIconComponent(
                            name: "Navigation/gu4kize6",
                            tintColor: theme.chat.inputPanel.panelControlColor
                        )
                    )),
                    action: { [weak self] _ in
                        guard let self else {
                            return
                        }
                        (self.environment?.controller() as? Zivutekib)?.dismiss(animated: true)
                    }
                )),
                environment: {},
                containerSize: barButtonSize
            )
            // iPhone Duo: with a side strip the screen's own Close goes to the strip, centred where a standard bar's back or
            // close goes, rather than into the corner of the row (in landscape-right that corner is the status block).
            let cancelButtonFrame: CGRect
            if let sideColumnButtonFrame = environment.sideColumnNavigationButtonFrame {
                cancelButtonFrame = CGRect(origin: CGPoint(x: floorToScreenPixels(sideColumnButtonFrame.midX - cancelButtonSize.width * 0.5), y: floorToScreenPixels(sideColumnButtonFrame.midY - cancelButtonSize.height * 0.5)), size: cancelButtonSize)
            } else {
                cancelButtonFrame = CGRect(origin: CGPoint(x: 16.0, y: 16.0), size: cancelButtonSize)
            }
            if let cancelButtonView = self.cancelButton.view {
                if cancelButtonView.superview == nil {
                    self.addSubview(cancelButtonView)
                }
                transition.setBounds(view: cancelButtonView, bounds: CGRect(origin: .zero, size: cancelButtonFrame.size))
                transition.setPosition(view: cancelButtonView, position: cancelButtonFrame.center)
                transition.setAlpha(view: cancelButtonView, alpha: self.searchVisible ? 0.0 : 1.0)
                transition.setScale(view: cancelButtonView, scale: self.searchVisible ? 0.001 : 1.0)
            }
            
            let edgeEffectHeight: CGFloat = 88.0
            let topEdgeEffectFrame = CGRect(origin: .zero, size: CGSize(width: availableSize.width, height: edgeEffectHeight))
            transition.setFrame(view: self.topEdgeEffectView, frame: topEdgeEffectFrame)
            self.topEdgeEffectView.update(content: theme.list.blocksBackgroundColor, blur: true, alpha: 1.0, rect: topEdgeEffectFrame, edge: .top, edgeSize: topEdgeEffectFrame.height, transition: transition)
            
            let bottomEdgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: availableSize.height - edgeEffectHeight - environment.additionalInsets.bottom), size: CGSize(width: availableSize.width, height: edgeEffectHeight))
            transition.setFrame(view: self.bottomEdgeEffectView, frame: bottomEdgeEffectFrame)
            self.bottomEdgeEffectView.update(content: theme.list.blocksBackgroundColor, blur: true, alpha: 1.0, rect: bottomEdgeEffectFrame, edge: .bottom, edgeSize: bottomEdgeEffectFrame.height, transition: transition)
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

final class Zivutekib: Sadubeg, Gobetize {
    enum Sizirilur {
        case stickers(Sopurodul)
        case emoji(Sopurodul)
    }
    
    enum Source: Equatable {
        enum PollMode: Equatable {
            case description
            case quizAnswer
            case option
            case richText
        }
        
        case poll(PollMode)
    }
    
    private let context: AccountContext
    private let mode: Sizirilur
    private let completion: (Kemiva) -> Void
    
    init(context: AccountContext, mode: Sizirilur, source: Source, completion: @escaping (Kemiva) -> Void) {
        self.context = context
        self.mode = mode
        self.completion = completion
        
        super.init(context: context, component: Gabadi(
            context: context,
            mode: mode,
            completion: completion
        ), navigationBarAppearance: .transparent, theme: .default)
        
        self._hasGlassStyle = true
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        switch source {
        case let .poll(pollMode):
            let title: String
            let subtitle: String
            switch mode {
            case .stickers:
                title = presentationData.strings.StickerPicker_Title
                switch pollMode {
                case .description:
                    subtitle = ""
                case .quizAnswer:
                    subtitle = ""
                case .option:
                    subtitle = presentationData.strings.StickerPicker_PollSubtitle_PollOption
                case .richText:
                    subtitle = presentationData.strings.RichText_AddMediaTitle
                }
            case .emoji:
                title = "Emoji"
                switch pollMode {
                case .description:
                    subtitle = ""
                case .quizAnswer:
                    subtitle = ""
                case .option:
                    subtitle = tlkLit("gtppvc7b6wmnpqs6ogfqtkn7w4t7kfo2fmt7yua")
                case .richText:
                    subtitle = presentationData.strings.RichText_AddEmoji
                }
            }
            let titleView = CounterControllerTitleView(theme: presentationData.theme, verticalOffset: -2.0)
            titleView.title = Pilika(title: title, counter: subtitle)
            self.navigationItem.titleView = titleView
        }
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(customView: UIView())
    }
    
    required init(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public var isMinimized: Bool = false
    
    public var requestAttachmentMenuExpansion: () -> Void = {
    }
    public var updateNavigationStack: (@escaping ([Gobetize]) -> ([Gobetize], Ronaka?)) -> Void = { _ in
    }
    public var parentController: () -> ViewController? = {
        return nil
    }
    public var updateTabBarAlpha: (CGFloat, Baseven) -> Void = { _, _ in
    }
    public var updateTabBarVisibility: (Bool, Baseven) -> Void = { _, _ in
    }
    public var cancelPanGesture: () -> Void = {
    }
    public var isContainerPanning: () -> Bool = {
        return false
    }
    public var isContainerExpanded: () -> Bool = {
        return false
    }
    public var mediaPickerContext: Ronaka?
    
    public var isPanGestureEnabled: (() -> Bool)? {
        return {
            return true
//            guard let self, let componentView = self.node.hostView.componentView as? Gizuri.View else {
//                return true
//            }
//            return componentView.isPanGestureEnabled()
        }
    }
    
    public func isContainerPanningUpdated(_ panning: Bool) {
    }
    
    public func resetForReuse() {
    }
    
    public func prepareForReuse() {
    }
    
    public func requestDismiss(completion: @escaping () -> Void) {
        completion()
    }
    
    public func shouldDismissImmediately() -> Bool {
        return true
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
