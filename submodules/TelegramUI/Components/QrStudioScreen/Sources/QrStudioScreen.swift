import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import TlkAccountHub
import Gitatodin
import Ludamepim
import Fimevuvi
import Nivudolus
import Mogubupug
import TlkPrefs
import Fegimopov
import Ruronas
import Nopile
import Photos
import Vibotez

final class Sibakizag: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let context: AccountContext
    let peer: Borusedu
    let threadId: Int64?
    let temporary: Bool

    init(context: AccountContext, peer: Borusedu, threadId: Int64?, temporary: Bool) {
        self.context = context
        self.peer = peer
        self.threadId = threadId
        self.temporary = temporary
    }

    static func ==(lhs: Sibakizag, rhs: Sibakizag) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.threadId != rhs.threadId {
            return false
        }
        if lhs.temporary != rhs.temporary {
            return false
        }
        return true
    }

    final class Zezivadut: UIView, UIGestureRecognizerDelegate {
        private let stage = Nibulebu()
        private let sheetView = Mofigo()
        private var cardRestCenter = CGPoint()
        private var cardSize = CGSize()
        private var pendingKindWorkItem: DispatchWorkItem?
        private var colorsTab: Tozugemi?
        private var giftsTab: Lovuzogid?
        private var emojiTab: Lufopobeg?

        private let codePill = Numumuvu()
        private let emojiStripView = Vameto()
        private var emojiStripRestCenter = CGPoint()
        private let toastView = Lizepogup()
        private var pendingCodeAction: Vufofi?
        private var themesDisposable: Zinetu?
        private var codePillSize = CGSize()
        private var codeState = Teveler()
        private var paidPrice: Int64?
        private var didLoadPaidPrice = false
        private var privacyDisposable: Zinetu?
        private var noPaidToken: ExportedNoPaidMessagesToken?
        private let noPaidTokenDisposable = Kuzapedu()
        private var isRequestingNoPaidToken = false
        private var isRevokingNoPaidToken = false
        private var revokedNoPaidToken: ExportedNoPaidMessagesToken?
        private var temporaryNoPaidToken: ExportedNoPaidMessagesToken?
        private let temporaryNoPaidTokenDisposable = Kuzapedu()
        private var isRequestingTemporaryNoPaidToken = false
        private var temporaryNoPaidTokenGeneration = 0
        private var lastTemporaryNoPaidTokenRequest: Double = -100.0
        private var didApplyCodeSettings = false
        private let card = Giludokuf<Empty>()
        private let closeButton = Zesepu()
        private let shareButtonView = Zesepu()
        private let scanButton = Zesepu()
        private let saveButton = Zesepu()

        private var component: Sibakizag?
        private weak var state: Ritovar?
        private var environment: EnvironmentType?

        private var look = Dovusabog()
        private var contactToken: ExportedContactToken?
        private let contactTokenDisposable = Kuzapedu()
        private var contactTokenGeneration = 0
        private var contactTokenStaleAttempt = 0
        private lazy var placeholderContactLink: String = {
            let alphabet = Array(tlkLit("r6hcxpyly4ktyye27iqr6cuqg37amot4pskua5v4v5lznifnp3w4afyh2g3zwjewhsvtpmfwsvmfx5b7haw3zpvd5ikz2oupn3ja"))
            return tlkLit("psvf4b3t3dw36sirzzqkkbt7k4uwh3ieci") + String((0 ..< 32).map { _ in alphabet.randomElement()! })
        }()
        private var didRequestContactToken = false

        private let pan = Seroruraz()
        private let drift = Lemiti()
        private let deviceTilt = Zopikipo()
        private var displayLink: Gisumar.Link?
        private var displayLinkIsFullRate = false
        private var isVisible = false
        private var isUpdating = false

        private var lookDisposable: Zinetu?
        private var isLookLoaded = false
        private var rawSettings: Vozazin?
        private var customEmojiFiles: [Int64: Zozomeki] = [:]
        private var isLookModified = false
        private let codeMenuCooldown = Ralavimu()
        private let shareMenuCooldown = Ralavimu()
        private var syncedServerLook: Latava?
        private var pendingServerLook: Latava?
        private var shareThemeDisposable: Zinetu?
        private var didReceiveServerLook = false
        private var isResolvingCustomEmoji = false
        private var didResolveServerEmoji = false
        private let serverEmojiDisposable = Kuzapedu()
        private var isResolvingServerEmoji = false

        private func resolveServerEmoji(context: AccountContext, fileIds: [Int64]) {
            guard !self.isResolvingServerEmoji else {
                return
            }
            self.isResolvingServerEmoji = true
            self.serverEmojiDisposable.set((context.engine.stickers.resolveInlineStickers(fileIds: fileIds)
            |> take(1)
            |> deliverOnMainQueue).startStrict(next: { [weak self] files in
                guard let self else {
                    return
                }
                for (id, file) in files {
                    self.customEmojiFiles[id] = file
                }
                self.didResolveServerEmoji = true
                self.isResolvingServerEmoji = false
                self.applyServerLookIfNeeded()
                self.revealIfReady()
            }, completed: { [weak self] in
                guard let self, !self.didResolveServerEmoji else {
                    return
                }
                self.didResolveServerEmoji = true
                self.isResolvingServerEmoji = false
                self.applyServerLookIfNeeded()
                self.revealIfReady()
            }))
        }
        private var serverGift: Pafopoved?
        private var localGift: Pafopoved?
        private var loadedGifts: [Pafopoved]?
        private var pinnedGiftId: Int64?
        private var didDecideGiftPin = false
        private var selectionRevealTab: Dovusabog.Lebuvome?
        private var backdropsDisposable: Zinetu?
        private var areBackdropsLoaded = false
        private var emojiFilesDisposable: Zinetu?
        private var customEmojiDisposable: Zinetu?
        private var savedSettings: Vozazin?
        private var saveWorkItem: DispatchWorkItem?
        private var unicodeEmojiFiles: [String: Zozomeki] = [:]
        private var giftsContext: Nopifi?
        private var giftsDisposable: Zinetu?

        override init(frame: CGRect) {
            super.init(frame: frame)

            self.alpha = 0.0
            self.addSubview(self.presentationContainer)
            self.prepareAnimateIn()

            self.disablesInteractiveTransitionGestureRecognizerNow = { [weak self] in
                guard let self else {
                    return false
                }
                return self.look.kind != .color && !self.lastHitIsInsideCode
            }

            self.stage.makeContent = { [weak self] backdrop in
                switch backdrop {
                case let .color(palette):
                    return Gifivevid(palette: palette)
                case let .emoji(items, palette):
                    if let context = self?.component?.context {
                        return Sovinaz(context: context, files: items.map { $0.file }, palette: palette)
                    }
                    return Gifivevid(palette: Nubafero.fallback)
                case let .gift(gift):
                    if let context = self?.component?.context {
                        return Rotubuv(context: context, gift: gift)
                    }
                    return Gifivevid(palette: Nubafero.fallback)
                case let .theme(theme):
                    if let context = self?.component?.context {
                        return Rokuro(context: context, theme: theme)
                    }
                    return Gifivevid(palette: Nubafero.fallback)
                }
            }
            self.stage.updateContent = { content, backdrop in
                if case let .emoji(items, _) = backdrop, let content = content as? Sovinaz {
                    content.updateFiles(items.map { $0.file }, at: Remamafum.now)
                }
            }
            self.presentationContainer.addSubview(self.stage)

            let panRecognizer = UIPanGestureRecognizer(target: self, action: #selector(self.handlePan(_:)))
            panRecognizer.cancelsTouchesInView = false
            self.stage.addGestureRecognizer(panRecognizer)

            self.stage.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.handleStageTap(_:))))

            self.codePill.tapPaid = { [weak self] in
                self?.codeMenuCooldown.perform { [weak self] in
                    guard let self else {
                        return
                    }
                    self.codePill.animatePourBump()
                    self.performCodeAction(.expire)
                }
            }
            self.codePill.openMenu = { [weak self] sourceView in
                self?.codeMenuCooldown.perform { [weak self, weak sourceView] in
                    if let self, let sourceView {
                        self.openCodeMenu(sourceView: sourceView)
                    }
                }
            }
            self.codePill.needsNextCode = { [weak self] in
                guard let self, let component = self.component else {
                    return
                }
                self.requestTemporaryNoPaidToken(context: component.context, revoke: false)
            }

            self.sheetView.requestOpenTab = { [weak self] kind in
                self?.openTab(kind)
            }
            self.sheetView.progressUpdated = { [weak self] in
                self?.applySheetProgress()
            }
            self.sheetView.progressAnimated = { [weak self] samples, duration in
                self?.animateSheetProgress(samples: samples, duration: duration)
            }
            self.sheetView.progressInterrupted = { [weak self] in
                self?.removeSheetProgressAnimations()
                self?.applySheetProgress()
            }
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        deinit {
            self.themesDisposable?.dispose()
            self.contactTokenDisposable.dispose()
            self.lookDisposable?.dispose()
            self.emojiFilesDisposable?.dispose()
            self.privacyDisposable?.dispose()
            self.noPaidTokenDisposable.dispose()
            self.temporaryNoPaidTokenDisposable.dispose()
            self.shareThemeDisposable?.dispose()
            self.backdropsDisposable?.dispose()
            self.customEmojiDisposable?.dispose()
            self.giftsDisposable?.dispose()
            self.serverEmojiDisposable.dispose()
        }

        private func loadGifts(component: Sibakizag) {
            guard self.giftsContext == nil, self.canEdit(component) else {
                return
            }
            let giftsContext = Nopifi(account: component.context.account, peerId: component.peer.id, filter: [.unique, .displayed, .hidden])
            self.giftsContext = giftsContext
            self.giftsDisposable = (giftsContext.state
            |> deliverOnMainQueue).startStrict(next: { [weak self] state in
                guard let self else {
                    return
                }
                var gifts: [Pafopoved] = []
                for item in state.filteredGifts {
                    guard case let .unique(gift) = item.gift, let studioGift = qrStudioGift(gift, reference: item.reference) else {
                        continue
                    }
                    gifts.append(studioGift)
                }
                guard case .ready = state.dataState else {
                    return
                }
                self.loadedGifts = gifts
                self.applyLoadedGifts()
            })
        }

        private static let giftsFirstPageSize = 30

        private func mergedGifts(_ loadedGifts: [Pafopoved], isComplete: Bool) -> [Pafopoved] {
            var gifts = loadedGifts
            for extra in isComplete ? [] : [self.localGift, self.serverGift] {
                if let extra, !gifts.contains(where: { $0.id == extra.id }) {
                    gifts.append(extra)
                }
            }
            if let pinnedGiftId = self.pinnedGiftId, let index = gifts.firstIndex(where: { $0.id == pinnedGiftId }), index != 0 {
                gifts.insert(gifts.remove(at: index), at: 0)
            }
            return gifts
        }

        private static let unpinnedGiftCount = 6

        private var rememberedGiftId: Int64? {
            if case let .gift(giftId) = self.pendingServerLook {
                return giftId
            }
            return self.rawSettings?.giftId ?? self.look.giftId
        }

        private func pinGiftIfNeeded(_ giftId: Int64?) {
            guard !self.didDecideGiftPin, self.isLookLoaded, let giftId, let loadedGifts = self.loadedGifts else {
                return
            }
            self.didDecideGiftPin = true
            if let index = loadedGifts.firstIndex(where: { $0.id == giftId }), index < Sibakizag.Zezivadut.unpinnedGiftCount {
                return
            }
            self.pinnedGiftId = giftId
        }

        private func applyExtraGifts() {
            if self.loadedGifts != nil {
                self.applyLoadedGifts()
                return
            }
            let gifts = self.mergedGifts([], isComplete: false)
            if !gifts.isEmpty, self.look.gifts != gifts {
                self.look.gifts = gifts
            }
        }

        private func applyLoadedGifts() {
            guard let loadedGifts = self.loadedGifts else {
                return
            }
            self.pinGiftIfNeeded(self.rememberedGiftId)
            let isListLoaded = self.component.flatMap { self.canEdit($0) } ?? false
            let gifts = self.mergedGifts(loadedGifts, isComplete: isListLoaded && loadedGifts.count < Sibakizag.Zezivadut.giftsFirstPageSize)
            let wasLoaded = self.areGiftsLoaded
            self.areGiftsLoaded = true
            if self.look.gifts != gifts {
                let previousBackdrop = self.look.backdrop
                self.look.gifts(gifts)
                let backdropChanged = previousBackdrop != self.look.backdrop
                self.requestUpdate(transition: (backdropChanged && !self.isLookModified) || !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.45))
            } else if !wasLoaded {
                self.requestUpdate(transition: !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.45))
            }
            if !wasLoaded {
                self.revealIfReady()
                self.applyServerLookIfNeeded()
            }
        }

        private static let defaultEmoji: [String] = ["❤", "🔥", "🎉"]
        private var didPickEmoji = false

        private var isEmojiPlaceholder: Bool {
            return !self.didPickEmoji && self.look.emoji.map { $0.unicode ?? "" } == Sibakizag.Zezivadut.defaultEmoji
        }

        private func unicodeEmojiItem(_ emoji: String) -> Nepabuf? {
            let stripped = emoji.replacingOccurrences(of: "\u{FE0F}", with: "")
            for candidate in [emoji, stripped, stripped + "\u{FE0F}"] {
                if let file = self.unicodeEmojiFiles[candidate] {
                    return Nepabuf(file: file, unicode: emoji)
                }
            }
            return nil
        }

        private func ensureEmojiSelection() {
            guard self.look.emoji.isEmpty else {
                return
            }
            self.look.emoji = Sibakizag.Zezivadut.defaultEmoji.compactMap { self.unicodeEmojiItem($0) }
        }

        private func applyRawSettings(context: AccountContext) {
            guard let settings = self.rawSettings, !self.isLookModified else {
                return
            }
            let hasPremium = context.isPremium || self.component.flatMap { !self.canEdit($0) } ?? false
            let allowedCustomFiles = self.customEmojiFiles.filter { hasPremium || !$0.value.isPremiumEmoji }
            let resolved = settings.resolve(unicodeFiles: self.unicodeEmojiFiles, customFiles: allowedCustomFiles, giftIds: nil, hasPremium: true)
            var look = self.look
            look.colorId = settings.colorId
            look.backdropId = settings.backdropId
            look.emoji = resolved.emoji.map { setting, file -> Nepabuf in
                if case let .unicode(unicode) = setting {
                    return Nepabuf(file: file, unicode: unicode)
                }
                return Nepabuf(file: file, unicode: nil)
            }
            look.giftId = resolved.giftId
            look.themeId = nil
            look.kind = Dovusabog.Lebuvome(rawValue: resolved.kind) ?? .color
            if look.kind == .gift, !look.gifts.isEmpty, look.selectedGift == nil {
                look.giftId = nil
                look.kind = .color
            }
            self.look = look
            if self.look.kind == .emoji {
                self.ensureEmojiSelection()
            }
            if !self.didApplyCodeSettings, let codeRemoveFee = settings.codeRemoveFee, codeRemoveFee {
                self.codeState.removeFee = true
                self.codeState.expires = (self.component?.temporary ?? false) || (settings.codeExpires ?? false)
                self.codeState.issuedAt = Remamafum.now
                self.codeState.pourFrom = 0.0
            }
            self.didApplyCodeSettings = true
            self.savedSettings = self.currentSettings()
        }

        private func loadThemes(context: AccountContext) {
            guard self.themesDisposable == nil else {
                return
            }
            let classic = makeDefaultPresentationTheme(reference: .dayClassic, serviceBackgroundColor: nil)
            let defaultWallpaper = classic.chat.defaultWallpaper
            self.look.themes = [Zeruroso(id: Zeruroso.defaultId, reference: .builtin(.dayClassic), wallpaper: defaultWallpaper, colors: qrStudioWallpaperColors(defaultWallpaper))]
            self.themesDisposable = (context.engine.themes.getChatThemes(accountManager: context.sharedContext.accountManager)
            |> deliverOnMainQueue).startStrict(next: { [weak self] cloudThemes in
                guard let self else {
                    return
                }
                var themes = [self.look.themes[0]]
                for cloudTheme in cloudThemes {
                    guard let emoticon = cloudTheme.emoticon, emoticon != Zeruroso.defaultId, let presentationTheme = makePresentationTheme(cloudTheme: cloudTheme, dark: false) else {
                        continue
                    }
                    let wallpaper = presentationTheme.chat.defaultWallpaper
                    themes.append(Zeruroso(id: emoticon, reference: .cloud(Zoterot(theme: cloudTheme, resolvedWallpaper: nil, creatorAccountId: nil)), wallpaper: wallpaper, colors: qrStudioWallpaperColors(wallpaper)))
                }
                if themes != self.look.themes {
                    self.look.themes = themes
                    let isPending = !self.didStartAnimateIn
                    self.requestUpdate(transition: isPending || !self.isLookModified ? .immediate : .easeInOut(duration: 0.35))
                    self.revealIfReady()
                }
            })
        }

        private func canEdit(_ component: Sibakizag) -> Bool {
            if component.peer.id == component.context.account.peerId {
                return true
            }
            guard case let .channel(channel) = component.peer, let addressName = channel.addressName, !addressName.isEmpty else {
                return false
            }
            return channel.flags.contains(.isCreator) || channel.hasPermission(.changeInfo)
        }

        private func lookSettingsKey() -> EngineDataBuffer? {
            guard let component = self.component, self.canEdit(component) else {
                return nil
            }
            if component.peer.id == component.context.account.peerId {
                return Purolobem.qrStudioLook
            }
            return Purolobem.qrStudioPeerLook(peerId: component.peer.id)
        }

        private func storeLookSettings(_ settings: Vozazin) {
            guard let component = self.component, let key = self.lookSettingsKey() else {
                return
            }
            let _ = component.context.engine.preferences.update(id: key, { _ in
                return EnginePreferencesEntry(settings)
            }).startStandalone()
        }

        private func loadShareTheme(component: Sibakizag) {
            guard self.shareThemeDisposable == nil else {
                return
            }
            let isReadOnly = !self.canEdit(component)
            self.shareThemeDisposable = (component.context.engine.peers.getShareTheme(peerId: component.peer.id)
            |> deliverOnMainQueue).startStrict(next: { [weak self] theme in
                guard let self else {
                    return
                }
                guard let theme else {
                    if isReadOnly {
                        self.didReceiveServerLook = true
                        self.revealIfReady()
                    }
                    return
                }
                let serverLook: Latava
                switch theme {
                case .default:
                    serverLook = .default
                case let .emojiBackdrop(reactions, backdropId):
                    let emoji = (reactions ?? []).compactMap { reaction -> Vozazin.Emoji? in
                        switch reaction {
                        case let .builtin(value):
                            return .unicode(value)
                        case let .custom(fileId):
                            return .custom(fileId)
                        case .stars:
                            return nil
                        }
                    }
                    if emoji.isEmpty && backdropId == nil {
                        serverLook = .default
                    } else {
                        serverLook = .emojiBackdrop(emoji: emoji.isEmpty ? nil : emoji, backdropId: backdropId)
                    }
                case let .gift(gift):
                    if case let .unique(uniqueGift) = gift {
                        serverLook = .gift(uniqueGift.id)
                        self.serverGift = qrStudioGift(uniqueGift, reference: nil)
                        if isReadOnly {
                            self.loadedGifts = []
                        } else if !self.isLookModified {
                            self.pinGiftIfNeeded(uniqueGift.id)
                        }
                        self.applyExtraGifts()
                    } else {
                        serverLook = .default
                    }
                }
                self.didReceiveServerLook = true
                self.syncedServerLook = serverLook
                self.pendingServerLook = serverLook
                self.applyLoadedGifts()
                self.applyServerLookIfNeeded()
            })
        }

        private func applyServerLookIfNeeded() {
            guard let component = self.component, let serverLook = self.pendingServerLook, self.isLookLoaded else {
                return
            }
            if case let .gift(giftId) = serverLook, !self.areGiftsLoaded, !self.look.gifts.contains(where: { $0.id == giftId }) {
                return
            }
            if case .emojiBackdrop(_, .some) = serverLook, !self.areBackdropsLoaded {
                return
            }
            if !self.canEdit(component), case let .emojiBackdrop(emoji?, _) = serverLook {
                if emoji.contains(where: { if case .unicode = $0 { return true } else { return false } }), self.unicodeEmojiFiles.isEmpty {
                    return
                }
                let missingFileIds = emoji.compactMap { item -> Int64? in
                    if case let .custom(fileId) = item, self.customEmojiFiles[fileId] == nil {
                        return fileId
                    }
                    return nil
                }
                if !missingFileIds.isEmpty && !self.didResolveServerEmoji {
                    self.resolveServerEmoji(context: component.context, fileIds: missingFileIds)
                    return
                }
            }
            self.pendingServerLook = nil
            guard !self.isLookModified else {
                return
            }
            let context = component.context
            let current = self.currentSettings()
            guard current.serverLook(hasPremium: context.isPremium) != serverLook else {
                return
            }
            let settings = current.applying(serverLook)
            self.rawSettings = settings
            self.applyRawSettings(context: context)
            if self.look.kind == .emoji {
                self.ensureEmojiSelection()
            }
            self.resolveMissingCustomEmoji(context: context)
            let storedSettings = self.currentSettings()
            self.savedSettings = storedSettings
            self.storeLookSettings(storedSettings)
            self.requestUpdate(transition: !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.45))
            self.revealIfReady()
        }

        private func resolveMissingCustomEmoji(context: AccountContext) {
            guard let settings = self.rawSettings else {
                return
            }
            let missingFileIds = settings.customFileIds.filter { self.customEmojiFiles[$0] == nil }
            guard !missingFileIds.isEmpty else {
                return
            }
            self.isResolvingCustomEmoji = true
            self.customEmojiDisposable?.dispose()
            self.customEmojiDisposable = (context.engine.stickers.resolveInlineStickers(fileIds: missingFileIds)
            |> take(1)
            |> deliverOnMainQueue).startStrict(next: { [weak self] files in
                guard let self else {
                    return
                }
                self.isResolvingCustomEmoji = false
                for (id, file) in files {
                    self.customEmojiFiles[id] = file
                }
                if !files.isEmpty {
                    self.applyRawSettings(context: context)
                    self.requestUpdate(transition: !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.45))
                }
                self.revealIfReady()
            }, completed: { [weak self] in
                guard let self, self.isResolvingCustomEmoji else {
                    return
                }
                self.isResolvingCustomEmoji = false
                self.revealIfReady()
            })
        }

        private func pushShareThemeIfNeeded() {
            guard let component = self.component, self.canEdit(component), self.isLookLoaded else {
                return
            }
            let context = component.context
            let settings = self.currentSettings()
            let local = settings.serverLook(hasPremium: context.isPremium)
            guard local != self.syncedServerLook else {
                return
            }
            let update: Bovobos
            switch local {
            case .default:
                update = .default
            case let .emojiBackdrop(emoji, backdropId):
                update = .emojiBackdrop(emojis: emoji?.map { item -> Dofodatad.Reaction in
                    switch item {
                    case let .unicode(value):
                        return .builtin(value)
                    case let .custom(fileId):
                        return .custom(fileId)
                    }
                }, backdropId: backdropId)
            case let .gift(giftId):
                guard let gift = self.look.gifts.first(where: { $0.id == giftId }) else {
                    return
                }
                update = .gift(gift: gift.gift, reference: gift.reference ?? .slug(slug: gift.gift.slug))
            }
            self.syncedServerLook = local
            self.pendingServerLook = nil
            let _ = (context.engine.peers.setShareTheme(peerId: component.peer.id, theme: update)
            |> deliverOnMainQueue).startStandalone(error: { [weak self] _ in
                guard let self, self.syncedServerLook == local else {
                    return
                }
                self.syncedServerLook = nil
            })
            self.saveWorkItem?.perform()
            self.saveWorkItem?.cancel()
            self.saveWorkItem = nil
        }

        private func loadLook(context: AccountContext) {
            guard self.lookDisposable == nil else {
                return
            }
            self.look.palettes = qrStudioProfilePalettes(context.peerNameColors)
            self.backdropsDisposable = (context.engine.peers.shareThemeBackdrops()
            |> deliverOnMainQueue).startStrict(next: { [weak self] backdrops in
                guard let self else {
                    return
                }
                func rgb(_ value: Int32) -> UInt32 {
                    return UInt32(bitPattern: value) & 0xffffff
                }
                let palettes = backdrops.map { Nubafero.backdrop(id: $0.id, center: rgb($0.centerColor), edge: rgb($0.edgeColor), pattern: rgb($0.patternColor), text: rgb($0.textColor)) }
                let wasLoaded = self.areBackdropsLoaded
                self.areBackdropsLoaded = true
                if self.look.backdrops != palettes {
                    self.look.backdrops = palettes
                    self.requestUpdate(transition: !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.45))
                }
                if !wasLoaded {
                    self.applyServerLookIfNeeded()
                    self.revealIfReady()
                }
            })
            let settings: Ludadet<Vozazin?, Vudakuf>
            if let key = self.lookSettingsKey() {
                settings = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Configuration.Migukum(key: key))
                |> map { entry -> Vozazin? in
                    return entry?.get(Vozazin.self)
                }
            } else {
                settings = .single(nil)
            }
            let localCustomFiles = settings
            |> mapToSignal { settings -> Ludadet<[Int64: Zozomeki], Vudakuf> in
                guard let settings, !settings.customFileIds.isEmpty else {
                    return .single([:])
                }
                return context.engine.stickers.resolveInlineStickersLocal(fileIds: settings.customFileIds)
                |> take(1)
            }
            self.lookDisposable = (combineLatest(settings, localCustomFiles)
            |> take(1)
            |> deliverOnMainQueue).startStrict(next: { [weak self] settings, customFiles in
                guard let self else {
                    return
                }
                self.rawSettings = settings
                self.customEmojiFiles = customFiles
                if let settings, let gift = settings.gift, gift.id == settings.giftId {
                    self.localGift = qrStudioGift(gift, reference: settings.giftReference)
                    self.applyExtraGifts()
                }
                self.applyRawSettings(context: context)
                self.isLookLoaded = true
                self.applyExtraGifts()
                self.requestUpdate(transition: .immediate)
                self.revealIfReady()
                self.resolveMissingCustomEmoji(context: context)
                self.applyServerLookIfNeeded()
            })

            self.emojiFilesDisposable = (context.animatedEmojiStickers
            |> deliverOnMainQueue).startStrict(next: { [weak self] stickers in
                guard let self, !stickers.isEmpty else {
                    return
                }
                var unicodeFiles: [String: Zozomeki] = [:]
                for (emoji, items) in stickers {
                    if let item = items.first {
                        unicodeFiles[emoji] = item.file._parse()
                    }
                }
                let wasEmpty = self.unicodeEmojiFiles.isEmpty
                self.unicodeEmojiFiles = unicodeFiles
                if wasEmpty && self.pendingServerLook != nil {
                    self.applyServerLookIfNeeded()
                }
                if wasEmpty && self.isLookLoaded {
                    self.applyRawSettings(context: context)
                    if self.look.kind == .emoji {
                        self.ensureEmojiSelection()
                    }
                    self.requestUpdate(transition: !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.45))
                    self.revealIfReady()
                }
            })
        }

        private func currentSettings() -> Vozazin {
            var settings = self.look.settings
            settings.codeRemoveFee = self.codeState.removeFee
            settings.codeExpires = self.codeState.expires
            return settings
        }

        private func loadPaidPrice(component: Sibakizag) {
            guard self.privacyDisposable == nil, component.peer.id == component.context.account.peerId else {
                return
            }
            let _ = component.context.engine.privacy.updateGlobalPrivacySettings().startStandalone()
            self.privacyDisposable = (component.context.engine.data.subscribe(Tinufate.Zamusezus.Zepikok.Configuration.Sifegidog())
            |> deliverOnMainQueue).startStrict(next: { [weak self] settings in
                guard let self else {
                    return
                }
                var price: Int64?
                if case let .paidMessages(amount) = settings.nonContactChatsPrivacy, amount.value > 0 {
                    price = amount.value
                }
                let wasLoaded = self.didLoadPaidPrice
                self.didLoadPaidPrice = true
                if self.paidPrice != price {
                    self.paidPrice = price
                    self.requestUpdate(transition: !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.35))
                }
                if !wasLoaded {
                    self.revealIfReady()
                }
            })
        }

        private func syncNoPaidToken(context: AccountContext) {
            guard self.codeState.removeFee, self.paidPrice != nil else {
                return
            }
            if self.codeState.expires {
                if self.temporaryNoPaidToken == nil {
                    self.requestTemporaryNoPaidToken(context: context, revoke: false)
                }
                return
            }
            guard self.noPaidToken == nil, !self.isRequestingNoPaidToken, !self.isRevokingNoPaidToken else {
                return
            }
            if let token = self.revokedNoPaidToken {
                self.revokedNoPaidToken = nil
                self.noPaidToken = token
                return
            }
            self.requestNoPaidToken(context: context, revoke: false)
        }

        private func requestNoPaidToken(context: AccountContext, revoke: Bool) {
            self.isRequestingNoPaidToken = true
            self.noPaidTokenDisposable.set((context.engine.peers.exportNoPaidMessagesToken(revoke: revoke, temporary: false)
            |> deliverOnMainQueue).startStrict(next: { [weak self] token in
                guard let self else {
                    return
                }
                self.isRequestingNoPaidToken = false
                if let token {
                    self.noPaidToken = token
                } else if self.noPaidToken == nil {
                    self.codeState.perform(.restore, at: Remamafum.now)
                    self.presentNoPaidTokenError()
                }
                self.requestUpdate(transition: !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.3))
                self.revealIfReady()
            }))
        }

        private func requestTemporaryNoPaidToken(context: AccountContext, revoke: Bool) {
            let time = Remamafum.now
            guard revoke || (!self.isRequestingTemporaryNoPaidToken && time - self.lastTemporaryNoPaidTokenRequest >= 2.0) else {
                return
            }
            self.isRequestingTemporaryNoPaidToken = true
            self.lastTemporaryNoPaidTokenRequest = time
            self.temporaryNoPaidTokenGeneration += 1
            let generation = self.temporaryNoPaidTokenGeneration
            self.temporaryNoPaidTokenDisposable.set((context.engine.peers.exportNoPaidMessagesToken(revoke: revoke, temporary: true)
            |> deliverOnMainQueue).startStrict(next: { [weak self] token in
                guard let self, self.temporaryNoPaidTokenGeneration == generation else {
                    return
                }
                self.isRequestingTemporaryNoPaidToken = false
                guard self.codeState.removeFee, self.codeState.expires else {
                    return
                }
                guard let token, let expires = token.expires else {
                    if self.temporaryNoPaidToken == nil {
                        self.codeState.perform(.restore, at: Remamafum.now)
                        self.presentNoPaidTokenError()
                        self.requestUpdate(transition: .easeInOut(duration: 0.3))
                        self.revealIfReady()
                    }
                    return
                }
                let now = Remamafum.now
                let remaining = Double(expires) - Double(context.account.network.getApproximateRemoteTimestamp())
                if let current = self.temporaryNoPaidToken, current.token == token.token, current.expires == token.expires {
                    return
                }
                self.temporaryNoPaidToken = token
                self.codeState.adopt(deadline: now + max(1.0, remaining), at: now)
                self.requestUpdate(transition: !self.didStartAnimateIn ? .immediate : .easeInOut(duration: 0.3))
                self.revealIfReady()
            }))
        }

        private func revokeNoPaidToken(context: AccountContext) {
            self.isRevokingNoPaidToken = true
            self.revokedNoPaidToken = nil
            let _ = (context.engine.peers.exportNoPaidMessagesToken(revoke: true, temporary: false)
            |> deliverOnMainQueue).startStandalone(next: { [weak self] token in
                guard let self else {
                    return
                }
                self.isRevokingNoPaidToken = false
                self.revokedNoPaidToken = token
                if token == nil {
                    self.presentNoPaidTokenError()
                }
                self.requestUpdate(transition: .easeInOut(duration: 0.3))
            })
        }

        private func presentNoPaidTokenError() {
            guard let component = self.component else {
                return
            }
            let strings = component.context.sharedContext.currentPresentationData.with { $0 }.strings
            self.showToast(.image("Chat/Context Menu/le2h7za"), strings.QrStudio_Toast_Failed)
        }

        private func showToast(_ icon: Nabumanib, _ text: String, action: Bovida.Action? = nil) {
            self.presentationContainer.addSubview(self.toastView)
            self.toastView.show(Bovida(icon: icon, text: text, action: action), isLight: self.look.backdrop.isLight, glassTint: Godibibuz.tint(self.look.backdrop))
            self.layoutToast()
        }

        private func layoutToast() {
            guard self.toastView.superview != nil else {
                return
            }
            if let follow = self.sheetFollow(sample: self.sheetView.presentedSample) {
                self.toastView.center = follow.toastCenter
            } else {
                self.toastView.center = CGPoint(x: self.bounds.midX, y: self.shareButtonView.frame.minY - 16.0 - self.toastView.bounds.height * 0.5)
            }
        }

        private struct Vufofi {
            let action: Gunoruni
            let wasFree: Bool
            let shatterLevel: Double?
        }

        private func applyCodeActionState(_ action: Gunoruni, transition: Pefopo = .immediate) -> Vufofi {
            let time = Remamafum.now
            let shatterLevel: Double? = Meroso.shatters(self.codeState, action: action) ? Meroso.level(self.codeState, at: time) : nil
            let wasFree = self.codeState.removeFee
            self.codeState.perform(action, at: time)
            self.requestUpdate(transition: transition)
            return Vufofi(action: action, wasFree: wasFree, shatterLevel: shatterLevel)
        }

        private func finishPendingCodeAction() {
            guard let pending = self.pendingCodeAction else {
                return
            }
            self.pendingCodeAction = nil
            self.finishCodeAction(pending)
        }

        private func performCodeAction(_ action: Gunoruni) {
            self.finishCodeAction(self.applyCodeActionState(action, transition: .easeInOut(duration: 0.45)))
        }

        private func finishCodeAction(_ pending: Vufofi) {
            guard let component = self.component else {
                return
            }
            let action = pending.action
            let wasFree = pending.wasFree
            let time = Remamafum.now
            if self.codeState.expires {
                self.codeState.issuedAt = time
            }
            if let level = pending.shatterLevel {
                self.codePill.startShatter(at: time, level: level)
                UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 1.0)
            } else if action == .expire || (action == .renew && self.codeState.expires) {
                let generator = UIImpactFeedbackGenerator(style: .medium)
                generator.impactOccurred(intensity: 0.65)
                DispatchQueue.main.asyncAfter(deadline: .now() + Meroso.refill, execute: {
                    UIImpactFeedbackGenerator(style: .heavy).impactOccurred(intensity: 1.0)
                })
            } else {
                UISelectionFeedbackGenerator().selectionChanged()
            }
            self.codePill.setTaken(false, animated: false)
            let strings = component.context.sharedContext.currentPresentationData.with { $0 }.strings
            switch action {
            case .expire:
                if wasFree {
                    self.showToast(.timer, strings.QrStudio_Toast_Expires)
                } else {
                    self.showToast(.timer, strings.QrStudio_Toast_FeeRemoved)
                }
            case .permanent:
                self.showToast(.clock, strings.QrStudio_Toast_Permanent)
            case .renew:
                self.showToast(.success, strings.QrStudio_Toast_NewCode)
            case .restore:
                self.showToast(.star, strings.QrStudio_Toast_FeeRestored)
            }
            switch action {
            case .expire:
                self.temporaryNoPaidToken = nil
                self.requestTemporaryNoPaidToken(context: component.context, revoke: false)
            case .permanent:
                self.temporaryNoPaidToken = nil
                self.temporaryNoPaidTokenDisposable.set(nil)
                self.isRequestingTemporaryNoPaidToken = false
                self.syncNoPaidToken(context: component.context)
            case .renew:
                if self.codeState.expires {
                    self.requestTemporaryNoPaidToken(context: component.context, revoke: true)
                } else if !self.isRevokingNoPaidToken {
                    self.requestNoPaidToken(context: component.context, revoke: true)
                }
            case .restore:
                self.temporaryNoPaidToken = nil
                self.temporaryNoPaidTokenDisposable.set(nil)
                self.isRequestingTemporaryNoPaidToken = false
                self.noPaidToken = nil
                self.isRequestingNoPaidToken = false
                self.noPaidTokenDisposable.set(nil)
                self.revokeNoPaidToken(context: component.context)
            }
            self.requestUpdate(transition: .easeInOut(duration: 0.45))
        }

        private func sheetTheme(_ theme: Totetudes) -> Totetudes {
            if theme.overallDarkAppearance {
                return theme
            }
            return theme
        }

        private func menuPresentationData(context: AccountContext) -> Gasutu {
            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
            let isDark = Godibibuz.glassIsDark(!self.look.backdrop.isLight, tint: Godibibuz.tint(self.look.backdrop))
            if presentationData.theme.overallDarkAppearance == isDark {
                return presentationData
            }
            return presentationData.withUpdated(theme: isDark ? defaultDarkColorPresentationTheme : defaultPresentationTheme)
        }

        private func openCodeMenu(sourceView: UIView) {
            guard let component = self.component, let controller = self.environment?.controller() as? ViewController else {
                return
            }
            let presentationData = self.menuPresentationData(context: component.context)
            let strings = presentationData.strings
            var items: [Lofulat] = []
            let sections = Meroso.menu(for: self.codeState, allowsPermanent: !component.temporary)
            for (index, section) in sections.enumerated() {
                if index != 0 {
                    items.append(.separator)
                }
                for action in section {
                    let title: String
                    let icon: String
                    var textLayout: Mugomi = .singleLine
                    switch action {
                    case .renew:
                        title = strings.QrStudio_Menu_Reset
                        icon = "Chat/Context Menu/hsat4lljzu"
                    case .permanent:
                        title = strings.QrStudio_Menu_DisableTimer
                        icon = "Chat/Context Menu/ei62m4uj"
                        textLayout = .secondLineWithValue(strings.QrStudio_Menu_DisableTimerInfo)
                    case .expire:
                        title = strings.QrStudio_Menu_Expire
                        icon = "Chat/Context Menu/ei62m4uj"
                    case .restore:
                        title = strings.QrStudio_Menu_Restore
                        icon = "Chat/Context Menu/euqkuzmi"
                    }
                    items.append(.action(Zokodupe(text: title, textLayout: textLayout, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: icon), color: theme.contextMenu.primaryColor)
                    }, action: { [weak self] c, f in
                        guard let self else {
                            f(.default)
                            return
                        }
                        self.pendingCodeAction = self.applyCodeActionState(action)
                        let delay = self.codeMenuCooldown.dismissDelay
                        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
                            if let c {
                                c.dismiss(result: .default, completion: {
                                    self?.finishPendingCodeAction()
                                })
                            } else {
                                f(.default)
                            }
                        }
                    })))
                }
            }
            let contextController = makeContextController(presentationData: presentationData, source: .reference(Viguke(controller: controller, sourceView: sourceView, centersActions: true)), items: .single(Kimopirog.Items(content: .list(items), usesClearGlass: Godibibuz.isClear(Godibibuz.tint(self.look.backdrop)), glassBlurRadius: Godibibuz.blurRadius(Godibibuz.tint(self.look.backdrop)))), gesture: nil)
            self.codePill.setTaken(true)
            self.codeMenuCooldown.markOpened()
            self.pendingCodeAction = nil
            contextController.dismissed = { [weak self] in
                guard let self else {
                    return
                }
                self.codeMenuCooldown.markClosed()
                if self.pendingCodeAction != nil {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35, execute: { [weak self] in
                        self?.finishPendingCodeAction()
                    })
                } else {
                    self.codePill.setTaken(false)
                }
            }
            controller.presentInGlobalOverlay(contextController)
        }

        private func scheduleSaveLook(context: AccountContext) {
            guard self.isLookLoaded else {
                return
            }
            let settings = self.currentSettings()
            guard settings != self.savedSettings else {
                return
            }
            self.savedSettings = settings
            self.rawSettings = settings
            self.saveWorkItem?.cancel()
            let workItem = DispatchWorkItem { [weak self] in
                self?.storeLookSettings(settings)
            }
            self.saveWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
        }

        func updateVisibility(_ isVisible: Bool) {
            guard self.isVisible != isVisible else {
                return
            }
            self.isVisible = isVisible
            self.stage.setVisible(isVisible)
            if isVisible {
                if let component = self.component, component.temporary, let token = self.contactToken, qrStudioTokenIsExpired(expires: Double(token.expires), now: Double(component.context.account.network.getApproximateRemoteTimestamp())) {
                    self.requestContactToken(context: component.context)
                }
                self.deviceTilt.start()
            } else {
                self.pushShareThemeIfNeeded()
                self.deviceTilt.stop()
            }
            self.updateDisplayLink()
        }

        private let presentationContainer = UIView()
        private var presentationOffset: CGFloat = 0.0
        private var isAnimatingIn = false
        private var areGiftsLoaded = false
        private var pendingAnimateIn: DispatchWorkItem?
        private var isDismissing = false
        private var cardDismissRecognizer: UIPanGestureRecognizer?

        private var screenCornerRadius: CGFloat {
            return self.environment?.deviceMetrics.screenCornerRadius ?? 0.0
        }

        private func setPresentationRounded(_ rounded: Bool) {
            let layer = self.presentationContainer.layer
            layer.cornerCurve = .continuous
            layer.cornerRadius = rounded ? self.screenCornerRadius : 0.0
            layer.masksToBounds = rounded
        }

        private func setPresentationOffset(_ offset: CGFloat) {
            self.presentationOffset = offset
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            self.presentationContainer.layer.transform = CATransform3DMakeTranslation(0.0, offset, 0.0)
            CATransaction.commit()
        }

        func prepareAnimateIn() {
            self.setPresentationRounded(true)
            self.setPresentationOffset(max(self.bounds.height, UIScreen.main.bounds.height))
        }

        private var isLookReady: Bool {
            guard self.isLookLoaded else {
                return false
            }
            if self.look.themeId != nil && self.look.selectedTheme == nil && self.look.kind == .color {
                return false
            }
            if self.look.kind == .gift, self.look.selectedGift == nil, !self.areGiftsLoaded {
                return false
            }
            if let component = self.component, self.rawSettings?.kind == Dovusabog.Lebuvome.gift.rawValue, !self.areGiftsLoaded, self.look.selectedGift == nil, self.canEdit(component) {
                return false
            }
            if let component = self.component, !self.canEdit(component), !self.didReceiveServerLook || self.pendingServerLook != nil {
                return false
            }
            if let component = self.component, !self.canEdit(component), let settings = self.rawSettings, settings.kind == Dovusabog.Lebuvome.emoji.rawValue {
                let hasUnicode = settings.emoji.contains(where: { if case .unicode = $0 { return true } else { return false } })
                if hasUnicode && self.unicodeEmojiFiles.isEmpty {
                    return false
                }
                if self.isResolvingCustomEmoji {
                    return false
                }
            }
            if self.look.kind == .color, self.look.backdropId != nil, !self.areBackdropsLoaded {
                return false
            }
            if let component = self.component, component.peer.id == component.context.account.peerId, self.codeState.removeFee {
                if !self.didLoadPaidPrice {
                    return false
                }
                if self.paidPrice != nil {
                    let hasToken: Bool
                    if component.temporary {
                        hasToken = self.temporaryNoPaidToken != nil
                    } else if self.codeState.expires {
                        hasToken = self.temporaryNoPaidToken != nil || self.noPaidToken != nil
                    } else {
                        hasToken = self.noPaidToken != nil
                    }
                    if !hasToken {
                        return false
                    }
                }
            }
            return true
        }

        private var expansionReadyHandler: (() -> Void)?

        func whenReadyForExpansion(_ f: @escaping () -> Void) {
            if self.isLookReady {
                f()
                return
            }
            self.expansionReadyHandler = f
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: { [weak self] in
                self?.fireExpansionReady()
            })
        }

        private func fireExpansionReady() {
            let handler = self.expansionReadyHandler
            self.expansionReadyHandler = nil
            handler?()
        }

        private func revealIfReady() {
            if self.expansionReadyHandler != nil, self.isLookReady {
                DispatchQueue.main.async { [weak self] in
                    self?.fireExpansionReady()
                }
            }
            guard self.pendingAnimateIn != nil, self.isLookReady else {
                return
            }
            DispatchQueue.main.async { [weak self] in
                self?.runPendingAnimateIn()
            }
        }

        func animateIn() {
            if !self.isLookReady && self.pendingAnimateIn == nil {
                let item = DispatchWorkItem { [weak self] in
                    self?.runPendingAnimateIn()
                }
                self.pendingAnimateIn = item
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: item)
                return
            }
            self.startAnimateIn()
        }

        private func runPendingAnimateIn() {
            guard let item = self.pendingAnimateIn else {
                return
            }
            item.cancel()
            self.pendingAnimateIn = nil
            self.startAnimateIn()
        }

        private var didStartAnimateIn = false

        private func updateStatusBar() {
            guard !self.isDismissing, self.isLookReady || self.didStartAnimateIn, let controller = self.environment?.controller() as? QrStudioScreen else {
                return
            }
            let statusBarStyle: Vedugek = self.look.backdrop.isLight ? .Black : .White
            if controller.statusBar.statusBarStyle != statusBarStyle {
                Tafomefe.mainQueue().justDispatch { [weak controller] in
                    controller?.statusBar.updateStatusBarStyle(statusBarStyle, animated: true)
                }
            }
        }

        private func startAnimateIn() {
            self.alpha = 1.0
            self.didStartAnimateIn = true
            self.updateStatusBar()
            self.setPresentationRounded(true)
            self.isAnimatingIn = true
            (self.card.view as? Zorukabez.Zezivadut)?.playCodeReveal(delay: 0.03)
            let from = self.presentationOffset
            self.setPresentationOffset(0.0)
            self.presentationContainer.layer.animate(from: from as NSNumber, to: 0.0 as NSNumber, keyPath: tlkLit("bjfvglqmky7hmlaiji4yly75m335hzmeqo6hs"), timingFunction: kCAMediaTimingFunctionSpring, duration: Vudomi.openDuration, additive: true, completion: { [weak self] _ in
                guard let self else {
                    return
                }
                self.isAnimatingIn = false
                if !self.isDismissing, self.presentationOffset == 0.0 {
                    self.setPresentationRounded(false)
                }
            })
        }

        func animateOut(velocity: CGFloat?, completion: @escaping () -> Void) {
            guard !self.isDismissing else {
                return
            }
            self.isDismissing = true
            self.pushShareThemeIfNeeded()
            (self.environment?.controller() as? QrStudioScreen)?.restoreUnderlyingStatusBar()
            self.isUserInteractionEnabled = false
            self.setPresentationRounded(true)
            let from = self.presentationOffset
            let distance = max(self.bounds.height, 1.0)
            self.setPresentationOffset(distance)
            if let velocity, velocity > 0.0 {
                let remaining = max(1.0, distance - from)
                self.presentationContainer.layer.animateSpring(from: (from - distance) as NSNumber, to: 0.0 as NSNumber, keyPath: tlkLit("bjfvglqmky7hmlaiji4yly75m335hzmeqo6hs"), duration: 0.45, initialVelocity: velocity / remaining, damping: 124.0, removeOnCompletion: false, additive: true, completion: { _ in
                    completion()
                })
            } else {
                self.presentationContainer.layer.animate(from: (from - distance) as NSNumber, to: 0.0 as NSNumber, keyPath: tlkLit("bjfvglqmky7hmlaiji4yly75m335hzmeqo6hs"), timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, duration: Vudomi.closeDuration, removeOnCompletion: false, additive: true, completion: { _ in
                    completion()
                })
            }
        }

        private var expansionBackgroundView: UIView?
        private var lastHitIsInsideCode = false

        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if let cardView = self.card.view, cardView.superview != nil {
                self.lastHitIsInsideCode = cardView.point(inside: self.convert(point, to: cardView), with: event)
            } else {
                self.lastHitIsInsideCode = false
            }
            return super.hitTest(point, with: event)
        }

        struct Merevone {
            let background: [UIView]
            let card: [UIView]
            let controls: [UIView]
            let closeButton: UIView
            let screenCornerRadii: Motuman
        }

        func beginExpansionAppearance() {
            guard !self.didStartAnimateIn else {
                return
            }
            self.pendingAnimateIn?.cancel()
            self.pendingAnimateIn = nil
            self.alpha = 1.0
            self.didStartAnimateIn = true
            self.updateVisibility(true)
            self.setPresentationOffset(0.0)
            self.setPresentationRounded(false)
            self.updateStatusBar()
            (self.card.view as? Zorukabez.Zezivadut)?.playCodeReveal(delay: 0.03)
        }

        /// VoiceOver order, top to bottom as the screen reads: Close, Scan, the code card (its username), the fee pill,
        /// Share, the style tabs (or the open sheet), Save, and a toast when one shows. The background is decoration.
        override var accessibilityElements: [Any]? {
            get {
                func isShown(_ view: UIView?) -> Bool {
                    guard let view else {
                        return false
                    }
                    return view.superview != nil && !view.isHidden && view.alpha > 0.01
                }
                // The open style sheet covers the bottom row (Share, Save).
                let isSheetOpen = self.sheetView.isOpen
                let candidates: [UIView?] = [self.closeButton, self.scanButton, self.card.view, self.codePill, isSheetOpen ? nil : self.shareButtonView, self.emojiStripView, self.sheetView, isSheetOpen ? nil : self.saveButton, self.toastView]
                return candidates.compactMap({ $0 }).filter({ isShown($0) })
            } set(value) {
            }
        }
        
        func lendForExpansion(isOpening: Bool) -> Merevone {
            let backgroundView = UIView(frame: self.presentationContainer.bounds)
            backgroundView.isUserInteractionEnabled = false
            backgroundView.backgroundColor = self.presentationContainer.backgroundColor
            self.presentationContainer.backgroundColor = .clear
            self.presentationContainer.insertSubview(backgroundView, at: 0)
            self.expansionBackgroundView = backgroundView
            let background: [UIView] = isOpening ? [backgroundView] : [backgroundView, self.stage]
            func isShown(_ view: UIView) -> Bool {
                return view.superview != nil && !view.isHidden && view.alpha == 1.0
            }
            let buttons = [self.codePill, self.closeButton, self.scanButton, self.shareButtonView, self.saveButton, self.emojiStripView, self.sheetView].filter(isShown)
            var controls: [UIView] = isOpening && isShown(self.stage) ? [self.stage] : []
            var card: [UIView] = []
            if let cardView = self.card.view, isShown(cardView) {
                card.append(cardView)
                card.append(contentsOf: buttons)
            } else {
                controls.append(contentsOf: buttons)
            }
            return Merevone(background: background, card: card, controls: controls, closeButton: self.closeButton, screenCornerRadii: self.environment?.screenCornerRadii ?? Motuman(uniform: self.screenCornerRadius))
        }

        func returnFromExpansion() {
            if let backgroundView = self.expansionBackgroundView {
                self.expansionBackgroundView = nil
                self.presentationContainer.backgroundColor = backgroundView.backgroundColor
                backgroundView.removeFromSuperview()
            }
        }

        func prepareExpansionDismiss() {
            self.codeMenuCooldown.cancel()
            self.shareMenuCooldown.cancel()
            self.sheetView.close()
        }

        override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard gestureRecognizer === self.cardDismissRecognizer, let recognizer = gestureRecognizer as? UIPanGestureRecognizer else {
                return super.gestureRecognizerShouldBegin(gestureRecognizer)
            }
            if self.sheetView.isOpen || self.isDismissing {
                return false
            }
            let velocity = recognizer.velocity(in: self)
            return velocity.y > 0.0 && abs(velocity.y) > abs(velocity.x)
        }

        private weak var expansionPopNavigationController: NavigationController?

        private func handleExpansionPop(_ recognizer: UIPanGestureRecognizer, controller: QrStudioScreen) {
            if recognizer.state == .began {
                guard let navigationController = controller.navigationController as? NavigationController else {
                    return
                }
                let location = recognizer.location(in: navigationController.view)
                let translation = recognizer.translation(in: navigationController.view)
                guard navigationController.beginVerticalExpansionPop(from: controller, anchor: CGPoint(x: location.x - translation.x, y: location.y - translation.y)) else {
                    return
                }
                self.expansionPopNavigationController = navigationController
                self.codeMenuCooldown.cancel()
                self.shareMenuCooldown.cancel()
                navigationController.updateVerticalExpansionPop(translation: translation)
                return
            }
            guard let navigationController = self.expansionPopNavigationController else {
                return
            }
            let translation = recognizer.translation(in: navigationController.view)
            switch recognizer.state {
            case .changed:
                navigationController.updateVerticalExpansionPop(translation: translation)
            case .ended, .cancelled, .failed:
                self.expansionPopNavigationController = nil
                navigationController.endVerticalExpansionPop(translation: translation, velocity: recognizer.velocity(in: navigationController.view), isCancelled: recognizer.state != .ended)
            default:
                break
            }
        }

        @objc(k543243ad:) private func handleCardDismissPan(_ recognizer: UIPanGestureRecognizer) {
            guard !self.isDismissing else {
                return
            }
            if let controller = self.environment?.controller() as? QrStudioScreen {
                if controller.opensByExpansion {
                    self.handleExpansionPop(recognizer, controller: controller)
                    return
                }
                if controller.opensAsModal {
                    return
                }
            }
            let translation = recognizer.translation(in: self).y
            switch recognizer.state {
            case .began:
                self.setPresentationRounded(true)
                self.setPresentationOffset(Vudomi.offset(translation: translation))
            case .changed:
                self.setPresentationOffset(Vudomi.offset(translation: translation))
            case .ended, .cancelled, .failed:
                let velocity = recognizer.state == .ended ? recognizer.velocity(in: self).y : 0.0
                if Vudomi.shouldDismiss(offset: self.presentationOffset, velocity: velocity, height: self.bounds.height) {
                    self.animateOut(velocity: velocity, completion: { [weak self] in
                        self?.environment?.controller()?.dismiss(animated: false)
                    })
                } else {
                    let from = self.presentationOffset
                    self.setPresentationOffset(0.0)
                    self.presentationContainer.layer.animateSpring(from: from as NSNumber, to: 0.0 as NSNumber, keyPath: tlkLit("bjfvglqmky7hmlaiji4yly75m335hzmeqo6hs"), duration: 0.45, initialVelocity: 0.0, damping: 88.0, additive: true, completion: { [weak self] _ in
                        guard let self, !self.isDismissing, self.presentationOffset == 0.0 else {
                            return
                        }
                        self.setPresentationRounded(false)
                    })
                }
            default:
                break
            }
        }

        @objc private func handlePan(_ recognizer: UIPanGestureRecognizer) {
            let time = Remamafum.now
            let translation = recognizer.translation(in: self)
            let size = CGSize(width: translation.x, height: translation.y)
            switch recognizer.state {
            case .began:
                self.pan.begin(at: time)
                self.pan.update(translation: size)
            case .changed:
                self.pan.update(translation: size)
            case .ended:
                let velocity = recognizer.velocity(in: self)
                self.pan.end(translation: size, velocity: CGSize(width: velocity.x, height: velocity.y), at: time)
            case .cancelled, .failed:
                self.pan.cancel(at: time)
            default:
                break
            }
            self.updateDisplayLink()
        }

        private func requestUpdate(transition: Pefopo) {
            guard !self.isUpdating else {
                return
            }
            self.state?.updated(transition: transition)
        }

        private func updateDisplayLink() {
            guard self.isVisible else {
                self.displayLink = nil
                return
            }
            let isFullRate = self.pan.isActive(at: Remamafum.now) || self.stage.isRevealing || self.stage.wantsFullFrameRate
            if self.displayLink != nil && self.displayLinkIsFullRate == isFullRate {
                return
            }
            self.displayLinkIsFullRate = isFullRate
            self.displayLink = Gisumar.shared.add(framesPerSecond: isFullRate ? .fps(60) : .fps(30), { [weak self] _ in
                guard let self else {
                    return
                }
                self.tick()
            })
        }

        private func tick() {
            let time = Remamafum.now
            self.stage.tick(time: time, pan: self.pan, drift: self.drift, tilt: self.deviceTilt.value())
            self.updateDisplayLink()
        }

        private func openTab(_ kind: Dovusabog.Lebuvome) {
            let wasOpen = self.sheetView.isOpen
            self.sheetView.open(tab: kind)
            self.selectionRevealTab = kind
            self.requestUpdate(transition: .immediate)

            self.pendingKindWorkItem?.cancel()
            guard self.look.kind != kind else {
                return
            }
            let workItem = DispatchWorkItem { [weak self] in
                guard let self, self.sheetView.isOpen, self.sheetView.currentTab == kind else {
                    return
                }
                self.isLookModified = true
                self.look.select(kind)
                if kind == .emoji {
                    self.ensureEmojiSelection()
                }
                self.requestUpdate(transition: .easeInOut(duration: 0.45))
            }
            self.pendingKindWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + (wasOpen ? 0.16 : 0.45), execute: workItem)
        }

        private func updateTabs(component: Sibakizag, environment: EnvironmentType) {
            let sheetSize = self.sheetView.sheetSize
            guard sheetSize.width > 0.0, sheetSize.height > 0.0 else {
                return
            }

            let colorsTab: Tozugemi
            if let current = self.colorsTab {
                colorsTab = current
            } else {
                colorsTab = Tozugemi()
                colorsTab.tintMaskContainer = self.sheetView.tintMaskContainer(for: .color)
                colorsTab.selected = { [weak self] id in
                    guard let self else {
                        return
                    }
                    self.isLookModified = true
                    self.look.selectPalette(id: id)
                    self.requestUpdate(transition: .easeInOut(duration: 0.35))
                }
                colorsTab.selectedTheme = { [weak self] id in
                    guard let self else {
                        return
                    }
                    self.isLookModified = true
                    self.look.selectTheme(id: id)
                    self.requestUpdate(transition: .easeInOut(duration: 0.35))
                }
                let context = component.context
                colorsTab.themeImage = { theme, pixelSide in
                    let side = CGFloat(pixelSide) / UIScreenScale
                    return themeIconImage(account: context.account, accountManager: context.sharedContext.accountManager, theme: theme.reference, color: nil, wallpaper: theme.wallpaper, nightMode: false, plain: true)
                    |> map { generator -> CGImage? in
                        let size = CGSize(width: side, height: side)
                        return generator(Gusuzuli(corners: Fuliki(radius: side * 0.5), imageSize: size, boundingSize: size, intrinsicInsets: UIEdgeInsets()))?.generateImage()?.cgImage
                    }
                }
                self.colorsTab = colorsTab
                self.sheetView.setContent(colorsTab, for: .color)
                self.sheetView.attachScrollView(colorsTab.scrollView)
            }
            let revealTab = self.selectionRevealTab
            self.selectionRevealTab = nil
            let shownTab: Dovusabog.Lebuvome? = self.sheetView.isOpen || revealTab != nil ? self.sheetView.currentTab : nil
            let colorsSelection: Fisapef?
            if self.look.kind == .color {
                if let theme = self.look.selectedTheme {
                    colorsSelection = .theme(theme.id)
                } else {
                    colorsSelection = self.look.palette.id.map { .palette($0) }
                }
            } else if shownTab == .color, let backdropId = self.look.backdropId, self.look.backdrops.contains(where: { $0.id == .backdrop(backdropId) }) {
                colorsSelection = .palette(.backdrop(backdropId))
            } else if shownTab == .color, self.look.themeId == nil, let paletteId = self.look.palette.id {
                colorsSelection = .palette(paletteId)
            } else {
                colorsSelection = nil
            }
            colorsTab.update(size: sheetSize, theme: self.sheetTheme(environment.theme), strings: environment.strings, themes: self.look.themes, palettes: self.look.backdrops, selection: colorsSelection, revealSelection: revealTab == .color)

            let emojiTab: Lufopobeg
            if let current = self.emojiTab {
                emojiTab = current
            } else {
                emojiTab = Lufopobeg(context: component.context, tintMaskContainer: self.sheetView.tintMaskContainer(for: .emoji))
                emojiTab.resolveUnicode = { [weak self] emoji in
                    return self?.unicodeEmojiItem(emoji)
                }
                emojiTab.isAnimatedUnicode = { [weak self] emoji in
                    return self?.unicodeEmojiItem(emoji) != nil
                }
                emojiTab.toggle = { [weak self] item in
                    guard let self else {
                        return false
                    }
                    if self.isEmojiPlaceholder {
                        self.look.emoji = [item]
                        self.look.kind = .emoji
                    } else {
                        guard self.look.toggleEmoji(item) else {
                            return false
                        }
                    }
                    self.didPickEmoji = true
                    self.isLookModified = true
                    self.requestUpdate(transition: .easeInOut(duration: 0.35))
                    return true
                }
                emojiTab.push = { [weak self] controller in
                    (self?.environment?.controller() as? ViewController)?.push(controller)
                }
                emojiTab.premiumRequired = { [weak self] in
                    self?.presentPremiumEmojiToast()
                }
                emojiTab.requestLayout = { [weak self] in
                    self?.requestUpdate(transition: .immediate)
                }
                emojiTab.scrollViewFound = { [weak self] scrollView in
                    self?.sheetView.attachScrollView(scrollView)
                }
                self.emojiTab = emojiTab
                self.sheetView.setContent(emojiTab, for: .emoji)
            }
            emojiTab.update(size: sheetSize, theme: self.sheetTheme(environment.theme), strings: environment.strings, deviceMetrics: environment.deviceMetrics, selected: self.isEmojiPlaceholder ? [] : self.look.emoji, animatedCount: self.unicodeEmojiFiles.count)

            let giftsTab: Lovuzogid
            if let current = self.giftsTab {
                giftsTab = current
            } else {
                giftsTab = Lovuzogid()
                giftsTab.tintMaskContainer = self.sheetView.tintMaskContainer(for: .gift)
                giftsTab.selected = { [weak self] id in
                    guard let self else {
                        return
                    }
                    self.isLookModified = true
                    self.look.selectGift(id: id)
                    self.requestUpdate(transition: .easeInOut(duration: 0.35))
                }
                giftsTab.loadMore = { [weak self] in
                    self?.giftsContext?.loadMore()
                }
                giftsTab.browse = { [weak self] in
                    self?.openGiftShop()
                }
                self.giftsTab = giftsTab
                self.sheetView.setContent(giftsTab, for: .gift)
                self.sheetView.attachScrollView(giftsTab.scrollView)
            }
            giftsTab.update(size: sheetSize, context: component.context, theme: self.sheetTheme(environment.theme), strings: environment.strings, gifts: self.look.gifts, isLoaded: self.areGiftsLoaded, selectedId: self.look.kind == .gift || shownTab == .gift ? self.look.giftId : nil, revealSelection: revealTab == .gift, scrollsToSelection: self.pinnedGiftId == nil || self.look.giftId != self.pinnedGiftId)
        }

        private func presentPremiumEmojiToast() {
            guard let component = self.component else {
                return
            }
            let context = component.context
            let strings = context.sharedContext.currentPresentationData.with { $0 }.strings
            self.showToast(.star, strings.QrStudio_Toast_PremiumEmoji, action: Bovida.Action(title: strings.QrStudio_Toast_Subscribe, perform: { [weak self] in
                guard let controller = self?.environment?.controller() as? ViewController else {
                    return
                }
                controller.push(context.sharedContext.makePremiumIntroController(context: context, source: .animatedEmoji, forceDark: false, dismissed: nil))
            }))
        }

        private var emojiStripItems: [Nepabuf] {
            return self.isEmojiPlaceholder ? [] : self.look.emoji
        }

        private func updateEmojiStripVisibility() {
            let isShown = self.sheetView.isOpen && self.sheetView.currentTab == .emoji && (self.environment?.inputHeight ?? 0.0) <= 0.0 && !self.emojiStripItems.isEmpty
            self.emojiStripView.setShown(isShown, animated: true)
        }

        private func updateEmojiStrip(component: Sibakizag, environment: EnvironmentType, transition: Pefopo) {
            if self.emojiStripView.superview == nil {
                self.emojiStripView.tap = { [weak self] item in
                    guard let self else {
                        return
                    }
                    guard self.look.toggleEmoji(item) else {
                        UINotificationFeedbackGenerator().notificationOccurred(.error)
                        return
                    }
                    UISelectionFeedbackGenerator().selectionChanged()
                    self.didPickEmoji = true
                    self.isLookModified = true
                    self.requestUpdate(transition: .easeInOut(duration: 0.35))
                }
                self.presentationContainer.insertSubview(self.emojiStripView, aboveSubview: self.sheetView)
            }
            guard let geometry = self.sheetView.geometry else {
                return
            }
            let items = self.emojiStripItems
            let size = CGSize(width: Vameto.width(count: max(1, items.count)), height: Vameto.height)
            self.emojiStripRestCenter = CGPoint(x: geometry.capsule.midX, y: geometry.capsule.midY)
            let stripTransition: Pefopo = self.emojiStripView.isShown ? .spring(duration: 0.4) : .immediate
            stripTransition.setBounds(view: self.emojiStripView, bounds: CGRect(origin: CGPoint(), size: size))
            if let follow = self.sheetFollow(sample: self.sheetView.presentedSample) {
                self.emojiStripView.center = follow.stripCenter
            } else {
                self.emojiStripView.center = self.emojiStripRestCenter
            }
            self.emojiStripView.update(context: component.context, emoji: items, isDark: !self.look.backdrop.isLight, glassTint: Godibibuz.tint(self.look.backdrop), size: size, transition: stripTransition)
            self.updateEmojiStripVisibility()
        }

        private func openGiftShop() {
            guard let component = self.component, let controller = self.environment?.controller() else {
                return
            }
            let context = component.context
            let giftsController = context.sharedContext.makeGiftCollectiblesController(context: context, peerId: context.account.peerId)
            controller.push(giftsController)
        }

        /// VoiceOver's escape closes the open style sheet, as a tap beside it does (with the keyboard up, it ends
        /// editing first, as that tap does). With the sheet closed the screen's own dismissal applies.
        override func accessibilityPerformEscape() -> Bool {
            guard self.sheetView.isOpen else {
                return false
            }
            if let environment = self.environment, environment.inputHeight > 0.0 {
                self.endEditing(true)
            } else {
                self.sheetView.close()
            }
            return true
        }
        
        @objc(k2343c348:) private func handleStageTap(_ recognizer: UITapGestureRecognizer) {
            guard case .ended = recognizer.state, self.sheetView.isOpen else {
                return
            }
            if let environment = self.environment, environment.inputHeight > 0.0 {
                self.endEditing(true)
            } else {
                self.sheetView.close()
            }
        }

        private struct Kodogetin {
            var cardCenter: CGPoint
            var cardScale: CGFloat
            var pillCenter: CGPoint
            var buttonsAlpha: CGFloat
            var toastCenter: CGPoint
            var stripCenter: CGPoint
        }

        private static let sheetFollowKey = "qrSheetFollow"

        private func sheetFollow(sample: Lirinatu.Sample) -> Kodogetin? {
            guard let geometry = self.sheetView.geometry, self.cardSize.height > 0.0 else {
                return nil
            }
            let openness = sample.openness(travel: geometry.sheet.height)
            let search = sample.search
            let groupY = self.cardRestCenter.y - self.cardSize.height * 0.5 + (self.cardSize.height + Rakogi.pillReserve) * 0.5
            let panelTop = geometry.sheetFrame(height: sample.height).minY
            let rest = Zagonagol.raise(card: self.cardSize.height, groupY: groupY, panelTop: panelTop, gap: 35.0)
            let lifted = Zagonagol.raise(card: self.cardSize.height, groupY: groupY, panelTop: panelTop - geometry.searchLift(keyboard: self.sheetView.keyboardHeight), gap: 14.0)
            let fit = rest.fit + (lifted.fit - rest.fit) * search
            let lift = rest.lift + (lifted.lift - rest.lift) * search
            let scale = 1.0 + (fit - 1.0) * openness
            let cardCenter = CGPoint(x: self.cardRestCenter.x, y: self.cardRestCenter.y + lift * openness + self.cardSize.height * (1.0 - scale) * 0.5)
            let pillCenter = CGPoint(x: cardCenter.x, y: cardCenter.y + self.cardSize.height * scale * 0.5 + 16.0 + Numumuvu.height * 0.5)
            let t = min(1.0, max(0.0, openness / 0.55))
            let toastHalfHeight = self.toastView.bounds.height * 0.5
            var toastY = self.shareButtonView.frame.minY - 16.0 - toastHalfHeight
            if let windowFrame = self.sheetView.windowFrame(sample: sample) {
                toastY = min(toastY, windowFrame.minY - 16.0 - toastHalfHeight)
            }
            return Kodogetin(cardCenter: cardCenter, cardScale: scale, pillCenter: pillCenter, buttonsAlpha: 1.0 - t * t * (3.0 - 2.0 * t), toastCenter: CGPoint(x: self.bounds.midX, y: toastY), stripCenter: CGPoint(x: self.emojiStripRestCenter.x, y: self.emojiStripRestCenter.y + max(0.0, sample.pull)))
        }

        private func liftedCardCenter() -> CGPoint {
            return self.sheetFollow(sample: self.sheetView.presentedSample)?.cardCenter ?? self.cardRestCenter
        }

        private func applySheetProgress(updateButtons: Bool = true) {
            guard let follow = self.sheetFollow(sample: self.sheetView.modelSample) else {
                return
            }
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            if let cardView = self.card.view {
                cardView.center = follow.cardCenter
                cardView.transform = CGAffineTransform(scaleX: follow.cardScale, y: follow.cardScale)
                (cardView as? Zorukabez.Zezivadut)?.updateFillPosition()
            }
            if self.codePillSize.width > 0.0 {
                self.codePill.center = follow.pillCenter
                self.codePill.isUserInteractionEnabled = !self.sheetView.isOpen
                self.codePill.isActive = self.paidPrice != nil
            }
            self.saveButton.isUserInteractionEnabled = !self.sheetView.isOpen
            self.shareButtonView.isUserInteractionEnabled = !self.sheetView.isOpen
            self.updateEmojiStripVisibility()
            if self.toastView.superview != nil {
                self.toastView.center = follow.toastCenter
            }
            if self.emojiStripView.superview != nil {
                self.emojiStripView.center = follow.stripCenter
            }
            CATransaction.commit()
            if updateButtons {
                self.setButtonsOpacity([NSNumber(value: Float(follow.buttonsAlpha))], duration: 0.0)
            }
        }

        private static let buttonsOpacityKey = tlkLit("doxdyhtgxqjeaz2l3ntndp6b5a")

        private var buttonsOpacityTarget: Float?

        private func setButtonsOpacity(_ values: [NSNumber], duration: Double) {
            let target = values.last?.floatValue
            if values.count == 1, target == self.buttonsOpacityTarget {
                return
            }
            self.buttonsOpacityTarget = target
            for layer in [self.saveButton.layer, self.shareButtonView.layer] {
                let animation: CAAnimation
                if values.count > 1 {
                    let keyframes = CAKeyframeAnimation(keyPath: "opacity")
                    keyframes.values = values
                    keyframes.calculationMode = .linear
                    keyframes.duration = duration
                    animation = keyframes
                } else {
                    let basic = CABasicAnimation(keyPath: "opacity")
                    basic.fromValue = values.first
                    basic.toValue = values.first
                    basic.duration = 0.001
                    animation = basic
                }
                animation.fillMode = .forwards
                animation.isRemovedOnCompletion = false
                layer.add(animation, forKey: Sibakizag.Zezivadut.buttonsOpacityKey)
            }
        }

        private func addSheetKeyframes(_ layer: CALayer, _ keyPath: String, _ values: [Any], duration: Double) {
            let animation = CAKeyframeAnimation(keyPath: keyPath)
            animation.values = values
            animation.duration = duration
            animation.calculationMode = .linear
            layer.add(animation, forKey: Sibakizag.Zezivadut.sheetFollowKey + "." + keyPath)
        }

        private func removeSheetProgressAnimations() {
            var layers: [CALayer] = [self.codePill.layer, self.toastView.layer, self.emojiStripView.layer]
            if let cardView = self.card.view {
                layers.append(cardView.layer)
            }
            for layer in layers {
                for key in layer.animationKeys() ?? [] where key.hasPrefix(Sibakizag.Zezivadut.sheetFollowKey) {
                    layer.removeAnimation(forKey: key)
                }
            }
        }

        private func animateSheetProgress(samples: [Lirinatu.Sample], duration: Double) {
            self.removeSheetProgressAnimations()
            let follows = samples.compactMap { self.sheetFollow(sample: $0) }
            guard follows.count == samples.count, follows.count > 1 else {
                self.applySheetProgress()
                return
            }
            self.applySheetProgress(updateButtons: false)
            if let cardView = self.card.view {
                self.addSheetKeyframes(cardView.layer, "position", follows.map { NSValue(cgPoint: $0.cardCenter) }, duration: duration)
                self.addSheetKeyframes(cardView.layer, "transform.scale", follows.map { NSNumber(value: Double($0.cardScale)) }, duration: duration)
            }
            if self.codePillSize.width > 0.0 {
                self.addSheetKeyframes(self.codePill.layer, "position", follows.map { NSValue(cgPoint: $0.pillCenter) }, duration: duration)
            }
            if self.toastView.superview != nil {
                self.addSheetKeyframes(self.toastView.layer, "position", follows.map { NSValue(cgPoint: $0.toastCenter) }, duration: duration)
            }
            if self.emojiStripView.superview != nil {
                self.addSheetKeyframes(self.emojiStripView.layer, "position", follows.map { NSValue(cgPoint: $0.stripCenter) }, duration: duration)
            }
            self.setButtonsOpacity(follows.map { NSNumber(value: Float($0.buttonsAlpha)) }, duration: duration)
        }

        private func link(component: Sibakizag) -> String {
            if self.codeState.removeFee && self.paidPrice != nil {
                let token: ExportedNoPaidMessagesToken?
                if component.temporary {
                    token = self.temporaryNoPaidToken
                } else if self.codeState.expires {
                    token = self.temporaryNoPaidToken ?? self.noPaidToken
                } else {
                    token = self.noPaidToken
                }
                if let token, !token.url.isEmpty {
                    return token.url
                }
            }
            if component.temporary {
                return self.contactToken?.url ?? ""
            }
            let peer = component.peer
            var link: String
            if let addressName = peer.addressName, !addressName.isEmpty {
                link = "https://t.me/\(addressName)"
            } else if case let .user(user) = peer {
                link = "https://t.me/+\(user.phone ?? "")"
            } else if case .channel = peer {
                link = "https://t.me/c/\(peer.id.id._internalGetInt64Value())"
            } else {
                link = ""
            }
            if let threadId = component.threadId, !link.isEmpty {
                link += "/\(threadId)"
            }
            return link
        }

        private func requestContactToken(context: AccountContext) {
            self.contactTokenGeneration += 1
            let generation = self.contactTokenGeneration
            self.contactTokenDisposable.set((context.engine.peers.exportContactToken()
            |> deliverOnMainQueue).startStrict(next: { [weak self] token in
                guard let self, self.contactTokenGeneration == generation else {
                    return
                }
                let now = Double(context.account.network.getApproximateRemoteTimestamp())
                let delay: Double
                if let token, !qrStudioTokenIsExpired(expires: Double(token.expires), now: now) {
                    self.contactTokenStaleAttempt = 0
                    if self.contactToken?.url != token.url || self.contactToken?.expires != token.expires {
                        self.contactToken = token
                        self.requestUpdate(transition: .easeInOut(duration: 0.3))
                    }
                    delay = qrStudioTokenRefreshDelay(expires: Double(token.expires), now: now, staleAttempt: 0)
                } else {
                    if self.contactToken == nil, let token {
                        self.contactToken = token
                        self.requestUpdate(transition: .easeInOut(duration: 0.3))
                    }
                    delay = qrStudioTokenRefreshDelay(expires: Double(token?.expires ?? 0), now: now, staleAttempt: self.contactTokenStaleAttempt)
                    self.contactTokenStaleAttempt += 1
                }
                Tafomefe.mainQueue().after(delay, { [weak self] in
                    guard let self, self.contactTokenGeneration == generation, let component = self.component else {
                        return
                    }
                    self.requestContactToken(context: component.context)
                })
            }))
        }

        private func dismiss() {
            self.codeMenuCooldown.cancel()
            self.shareMenuCooldown.cancel()
            self.sheetView.close()
            self.environment?.controller()?.dismiss()
        }

        private func openShareMenu(sourceView: UIView) {
            guard let component = self.component, let controller = self.environment?.controller() as? ViewController else {
                return
            }
            let presentationData = self.menuPresentationData(context: component.context)
            let strings = presentationData.strings
            var items: [Lofulat] = []
            func add(_ title: String, _ icon: String, _ action: @escaping () -> Void) {
                items.append(.action(Zokodupe(text: title, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: icon), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] _, f in
                    let delay = self?.shareMenuCooldown.dismissDelay ?? 0.0
                    DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                        f(.default)
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.42, execute: action)
                    }
                })))
            }
            add(strings.QrStudio_Share_CopyLink, "Chat/Context Menu/lqzxpya", { [weak self] in
                self?.copyLink()
            })
            add(strings.QrStudio_Share_Share, "Chat/Context Menu/eu6kuzm6", { [weak self] in
                self?.shareImage()
            })
            let contextController = makeContextController(presentationData: presentationData, source: .reference(Viguke(controller: controller, sourceView: sourceView)), items: .single(Kimopirog.Items(content: .list(items), usesClearGlass: Godibibuz.isClear(Godibibuz.tint(self.look.backdrop)), glassBlurRadius: Godibibuz.blurRadius(Godibibuz.tint(self.look.backdrop)))), gesture: nil)
            self.shareMenuCooldown.markOpened()
            contextController.dismissed = { [weak self] in
                self?.shareMenuCooldown.markClosed()
            }
            controller.presentInGlobalOverlay(contextController)
        }

        private func copyLink() {
            guard let component = self.component else {
                return
            }
            let link = self.link(component: component)
            guard !link.isEmpty else {
                return
            }
            UIPasteboard.general.string = link
            let strings = component.context.sharedContext.currentPresentationData.with { $0 }.strings
            self.showToast(.copy, strings.QrStudio_Toast_LinkCopied)
        }

        private func exportCardImage(scale: CGFloat, staticPlane: Bool) -> (image: CGImage, screenCard: CGRect, planeRect: CGRect)? {
            guard let cardView = self.card.view as? Zorukabez.Zezivadut, let result = cardView.exportImage(scale: scale, staticPlane: staticPlane) else {
                return nil
            }
            let size = cardView.bounds.size
            let center = self.cardRestCenter
            return (result.image, CGRect(x: center.x - size.width * 0.5, y: center.y - size.height * 0.5, width: size.width, height: size.height), result.planeRect)
        }

        private func makeExportScene(canvas: Mevopunas, completion: @escaping (Zeneguv?) -> Void) -> Zinetu {
            guard let component = self.component, !self.link(component: component).isEmpty, let (cardImage, screenCard, _) = self.exportCardImage(scale: canvas.scale * 1.5, staticPlane: true) else {
                completion(nil)
                return EmptyDisposable
            }
            let screenSize = self.bounds.size
            let backdrop = self.look.backdrop
            let isLight = backdrop.isLight
            let ink = self.look.ink.uiColor
            let context = component.context
            switch backdrop {
            case let .color(palette):
                completion(Zeneguv(background: .mesh(palette.colors), card: cardImage, screenSize: screenSize, screenCard: screenCard, isLight: isLight))
                return EmptyDisposable
            case .theme:
                var snapshot: CGImage?
                self.stage.forEachContent { content in
                    if let view = content as? Rokuro {
                        snapshot = view.snapshotImage(scale: canvas.scale)
                    }
                }
                guard let snapshot else {
                    completion(nil)
                    return EmptyDisposable
                }
                completion(Zeneguv(background: .image(snapshot), card: cardImage, screenSize: screenSize, screenCard: screenCard, isLight: isLight))
                return EmptyDisposable
            case let .emoji(items, palette):
                let side = Int(56.0 * canvas.scale)
                let patternItems = Sovinaz.canonicalExportItems(size: screenSize, fileCount: items.count)
                let signals = items.map { qrStudioDecodeExportSticker(context: context, file: $0.file, pixelSide: side, tint: $0.isTemplate ? ink : nil, firstFrameOnly: true) }
                return (combineLatest(signals)
                |> take(1)
                |> deliverOnMainQueue).startStandalone(next: { stickers in
                    let loaded = stickers.map { $0 ?? Gufotad(frames: [], period: 0.0) }
                    completion(Zeneguv(background: .emoji(colors: palette.colors, stickers: loaded, items: patternItems), card: cardImage, screenSize: screenSize, screenCard: screenCard, isLight: isLight))
                })
            case let .gift(gift):
                let symbol = qrStudioDecodeExportSticker(context: context, file: gift.pattern, pixelSide: Int(28.0 * canvas.scale), tint: gift.patternColor.uiColor.withAlphaComponent(0.42), firstFrameOnly: true)
                let model = qrStudioDecodeExportSticker(context: context, file: gift.model, pixelSide: Int(94.0 * canvas.scale), tint: nil, firstFrameOnly: true)
                let patternItems = Rotubuv.canonicalExportItems(size: screenSize)
                return (combineLatest(symbol, model)
                |> take(1)
                |> deliverOnMainQueue).startStandalone(next: { symbol, model in
                    completion(Zeneguv(background: .gift(inner: gift.inner, outer: gift.outer, symbol: symbol?.frames.first, model: model, items: patternItems), card: cardImage, screenSize: screenSize, screenCard: screenCard, isLight: isLight))
                })
            }
        }

        private func shareImage() {
            guard let component = self.component else {
                return
            }
            let canvas = Mevopunas.screen(size: self.bounds.size, scale: UIScreenScale)
            let _ = self.makeExportScene(canvas: canvas, completion: { [weak self] scene in
                guard let self, let scene else {
                    return
                }
                DispatchQueue.global(qos: .userInitiated).async {
                    let image = qrStudioExportImage(scene, canvas: canvas)
                    DispatchQueue.main.async {
                        guard let data = image?.jpegData(compressionQuality: 0.92) else {
                            return
                        }
                        let url = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("qr-code.jpg")
                        try? FileManager.default.removeItem(at: url)
                        guard (try? data.write(to: url)) != nil else {
                            return
                        }
                        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)
                        if let popover = controller.popoverPresentationController {
                            popover.sourceView = self.shareButtonView
                            popover.sourceRect = self.shareButtonView.bounds
                        }
                        component.context.sharedContext.applicationBindings.presentNativeController(controller)
                    }
                }
            })
        }

        private func saveImage() {
            guard let component = self.component else {
                return
            }
            let strings = component.context.sharedContext.currentPresentationData.with { $0 }.strings
            let _ = self.makeExportScene(canvas: .story, completion: { [weak self] scene in
                guard let self else {
                    return
                }
                guard let scene else {
                    self.showToast(.image("Chat/Context Menu/le2h7za"), strings.QrStudio_Toast_Failed)
                    return
                }
                DispatchQueue.global(qos: .userInitiated).async {
                    let image = qrStudioExportImage(scene, canvas: .story)
                    DispatchQueue.main.async {
                        guard let image else {
                            self.showToast(.image("Chat/Context Menu/le2h7za"), strings.QrStudio_Toast_Failed)
                            return
                        }
                        self.saveToPhotos(image: image, completion: { success in
                            UINotificationFeedbackGenerator().notificationOccurred(success ? .success : .error)
                            if success {
                                self.showToast(.save, strings.QrStudio_Toast_ImageSaved)
                            } else {
                                self.showToast(.image("Chat/Context Menu/le2h7za"), strings.QrStudio_Toast_Failed)
                            }
                        })
                    }
                }
            })
        }

        private func saveToPhotos(image: UIImage, completion: @escaping (_ success: Bool) -> Void) {
            guard let component = self.component else {
                completion(false)
                return
            }
            let context = component.context
            DeviceAccess.authorizeAccess(to: .mediaLibrary(.save), presentationData: context.sharedContext.currentPresentationData.with { $0 }, present: { c, a in
                context.sharedContext.presentGlobalController(c, a)
            }, openSettings: context.sharedContext.applicationBindings.openSettings, { authorized in
                guard authorized else {
                    return
                }
                PHPhotoLibrary.shared().performChanges({
                    PHAssetChangeRequest.creationRequestForAsset(from: image)
                }, completionHandler: { success, _ in
                    DispatchQueue.main.async {
                        completion(success)
                    }
                })
            })
        }

        private func scan() {
            guard let component = self.component, let controller = self.environment?.controller() as? ViewController else {
                return
            }
            controller.push(Lefomozen(context: component.context, subject: .peer))
        }

        private func updateGlassButton(_ button: Zesepu, icon: String? = nil, title: String? = nil, accessibilityLabel: String? = nil, isDark: Bool, glassTint: Nemelosu.Sasuleb, frame: CGRect, transition: Pefopo, action: @escaping () -> Void) {
            if button.superview == nil {
                self.presentationContainer.addSubview(button)
                button.action = { _ in
                    action()
                }
            }
            transition.setFrame(view: button, frame: frame)
            button.update(size: frame.size, isDark: isDark, glassTint: glassTint, icon: icon, title: title, accessibilityLabel: accessibilityLabel, transition: transition)
        }

        func update(component: Sibakizag, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }

            let environment = environment[EnvironmentType.self].value
            self.component = component
            self.state = state
            self.environment = environment
            self.presentationContainer.bounds = CGRect(origin: CGPoint(), size: availableSize)
            if let expansionBackgroundView = self.expansionBackgroundView {
                expansionBackgroundView.backgroundColor = self.look.backdrop.baseColor.uiColor
            } else {
                self.presentationContainer.backgroundColor = self.look.backdrop.baseColor.uiColor
            }
            self.presentationContainer.center = CGPoint(x: availableSize.width * 0.5, y: availableSize.height * 0.5)

            if component.temporary && !self.didRequestContactToken {
                self.didRequestContactToken = true
                self.requestContactToken(context: component.context)
            }

            self.loadLook(context: component.context)
            self.loadShareTheme(component: component)
            self.loadGifts(component: component)
            self.loadPaidPrice(component: component)
            self.syncNoPaidToken(context: component.context)

            let backdrop = self.look.backdrop
            let isDark = !backdrop.isLight
            let glassTint = Godibibuz.tint(backdrop)
            let ink = self.look.ink
            var link = self.link(component: component)
            if link.isEmpty && component.temporary {
                link = self.placeholderContactLink
            }

            var username: String?
            if let addressName = component.peer.addressName, !addressName.isEmpty {
                username = addressName
            }

            self.updateStatusBar()

            let linkExpires = username == nil && component.temporary ? self.contactToken.flatMap { token -> Int32 in
                let skew = Int32(Date().timeIntervalSince1970) - component.context.account.network.getApproximateRemoteTimestamp()
                return token.expires + skew
            } : nil
            let reservesTimer = username == nil && component.temporary
            let cardCenterY = Rakogi.cardCenterY(screenHeight: availableSize.height, showsUsername: username != nil || linkExpires != nil || reservesTimer)
            let cardCenter = CGPoint(x: environment.safeInsets.left + (availableSize.width - environment.safeInsets.left - environment.safeInsets.right) * 0.5, y: cardCenterY)
            self.cardRestCenter = cardCenter

            let rowInset: CGFloat = 34.0
            let rowSide: CGFloat = 44.0
            let topRowY: CGFloat
            let bottomInset: CGFloat
            if environment.metrics.widthClass == .regular {
                topRowY = 16.0
                bottomInset = rowInset
            } else if environment.reservedCorners == .none {
                topRowY = max(64.0, environment.statusBarHeight + 8.0)
                bottomInset = rowInset
            } else {
                if environment.navigationBarTrailingButtonsInset > 0.0 {
                    topRowY = environment.statusBarHeight + 31.0 - rowSide * 0.5
                } else {
                    topRowY = max(environment.statusBarHeight, environment.safeInsets.top) + 16.0
                }
                bottomInset = max(topRowY, environment.safeInsets.bottom)
            }
            self.sheetView.frame = CGRect(origin: CGPoint(), size: availableSize)
            self.sheetView.isHidden = !self.canEdit(component)
            self.sheetView.compactHeights[.gift] = self.areGiftsLoaded ? Lovuzogid.compactHeight(count: self.look.gifts.count, width: availableSize.width, bottomInset: environment.safeInsets.bottom) : nil
            self.sheetView.tabAccessibilityLabels = [
                .color: environment.strings.QrStudio_Colors_Profile,
                .emoji: environment.strings.EmojiInput_TabEmoji,
                .gift: environment.strings.QrStudio_Gifts_Title
            ]
            self.sheetView.update(
                size: availableSize,
                safeBottom: bottomInset,
                bottomCornerRadius: max(24.0, environment.deviceMetrics.screenCornerRadius) - 2.0,
                inputHeight: environment.inputHeight,
                kinds: self.look.availableKinds,
                isDark: !self.look.backdrop.isLight,
                glassTint: Godibibuz.tint(self.look.backdrop),
                theme: self.sheetTheme(environment.theme)
            )

            self.stage.frame = CGRect(origin: CGPoint(), size: availableSize)
            if self.isLookLoaded {
                self.stage.update(backdrop: backdrop, size: availableSize, revealCenter: self.cardSize.height > 0.0 ? self.liftedCardCenter() : cardCenter, animated: !transition.animation.isImmediate)
                self.scheduleSaveLook(context: component.context)
                let inkColor = ink.uiColor
                self.stage.forEachContent { content in
                    (content as? Sovinaz)?.templateTintColor = inkColor
                }
            }

            var fillSource: Rokuro?
            if case let .theme(theme) = backdrop {
                self.stage.forEachContent { content in
                    if let view = content as? Rokuro, view.theme.id == theme.id {
                        fillSource = view
                    }
                }
            }
            let cardSize = self.card.update(
                transition: transition,
                component: Komitema(Zorukabez(
                    link: link,
                    username: username,
                    expires: linkExpires,
                    reservesTimer: reservesTimer,
                    animatesLinkChange: self.didStartAnimateIn,
                    ink: ink,
                    isLight: backdrop.isLight,
                    bounceToken: backdrop.cardSignature + link,
                    fillSource: fillSource
                )),
                environment: {},
                containerSize: availableSize
            )
            if let cardView = self.card.view {
                if cardView.superview == nil {
                    self.presentationContainer.addSubview(cardView)
                    let recognizer = UIPanGestureRecognizer(target: self, action: #selector(self.handleCardDismissPan(_:)))
                    recognizer.delegate = self
                    cardView.addGestureRecognizer(recognizer)
                    self.cardDismissRecognizer = recognizer
                    cardView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.handleStageTap(_:))))
                }
                cardView.bounds = CGRect(origin: CGPoint(), size: cardSize)
            }
            self.cardSize = cardSize

            let buttonSide = rowSide
            let closeTop = topRowY
            let closeFrame: CGRect
            if let sideColumnFrame = environment.sideColumnNavigationButtonFrame {
                closeFrame = CGRect(x: sideColumnFrame.midX - buttonSide * 0.5, y: sideColumnFrame.midY - buttonSide * 0.5, width: buttonSide, height: buttonSide)
            } else {
                closeFrame = CGRect(x: 16.5 + environment.safeInsets.left, y: closeTop, width: buttonSide, height: buttonSide)
            }
            self.updateGlassButton(
                self.closeButton,
                icon: "Navigation/gu4kize6",
                accessibilityLabel: environment.strings.Common_Close,
                isDark: isDark,
                glassTint: glassTint,
                frame: closeFrame,
                transition: transition,
                action: { [weak self] in
                    self?.dismiss()
                }
            )

            let scanTitle = environment.strings.PeerInfo_QRCode_Scan
            let scanWidth = Zesepu.width(title: scanTitle, height: buttonSide)
            self.updateGlassButton(
                self.scanButton,
                title: scanTitle,
                isDark: isDark,
                glassTint: glassTint,
                frame: CGRect(x: availableSize.width - 16.5 - environment.safeInsets.right - environment.navigationBarTrailingButtonsInset - scanWidth, y: closeTop, width: scanWidth, height: buttonSide),
                transition: transition,
                action: { [weak self] in
                    self?.scan()
                }
            )

            let bottomRowY = availableSize.height - bottomInset - buttonSide
            let sideInset = rowInset
            let bottomSideInsets = environment.bottomEdgeSideInsets()
            if self.shareButtonView.superview == nil {
                self.presentationContainer.addSubview(self.shareButtonView)
                self.shareButtonView.action = { [weak self] sourceView in
                    self?.shareMenuCooldown.perform { [weak self, weak sourceView] in
                        if let self, let sourceView {
                            self.openShareMenu(sourceView: sourceView)
                        }
                    }
                }
            }
            transition.setFrame(view: self.shareButtonView, frame: CGRect(x: sideInset + bottomSideInsets.left, y: bottomRowY, width: buttonSide, height: buttonSide))
            self.shareButtonView.update(size: CGSize(width: buttonSide, height: buttonSide), isDark: isDark, glassTint: glassTint, icon: "Navigation/eu6kuzm6", accessibilityLabel: environment.strings.Conversation_ContextMenuShare, transition: transition)
            self.updateGlassButton(
                self.saveButton,
                icon: tlkLit("m64baftsscw6oe23zrzois3ekzzw5zy6la"),
                accessibilityLabel: environment.strings.Gallery_SaveImage,
                isDark: isDark,
                glassTint: glassTint,
                frame: CGRect(x: availableSize.width - sideInset - bottomSideInsets.right - buttonSide, y: bottomRowY, width: buttonSide, height: buttonSide),
                transition: transition,
                action: { [weak self] in
                    self?.saveImage()
                }
            )

            if self.sheetView.superview == nil {
                self.presentationContainer.addSubview(self.sheetView)
            }
            if self.isLookLoaded {
                self.updateTabs(component: component, environment: environment)
            }
            if self.canEdit(component) {
                self.updateEmojiStrip(component: component, environment: environment, transition: transition)
            }
            if let price = self.paidPrice {
                let isAppearing = self.codePill.superview == nil
                let pillTransition: Pefopo = (isAppearing && (self.isAnimatingIn || self.presentationOffset != 0.0)) ? .immediate : transition
                let codePillSize = self.codePill.update(
                    state: self.codeState,
                    price: price,
                    ink: ink,
                    isLight: backdrop.isLight,
                    glassTint: glassTint,
                    texts: Numumuvu.Piluzinig(
                        free: environment.strings.QrStudio_Pill_Free,
                        removeFee: qrStudioRemoveFeeParts(environment.strings),
                        permanent: environment.strings.QrStudio_Pill_Permanent,
                        expiresIn: { [strings = environment.strings] value in
                            return strings.QrStudio_Pill_ExpiresIn(value).string
                        }
                    ),
                    transition: isAppearing ? .immediate : transition
                )
                if isAppearing {
                    self.presentationContainer.insertSubview(self.codePill, belowSubview: self.sheetView)
                    self.codePill.alpha = pillTransition.animation.isImmediate ? 1.0 : 0.0
                }
                pillTransition.setAlpha(view: self.codePill, alpha: 1.0)
                if self.codePillSize != codePillSize {
                    let previousWidth = self.codePillSize.width
                    self.codePillSize = codePillSize
                    let pillBounds = CGRect(origin: CGPoint(), size: codePillSize)
                    if previousWidth == 0.0 || pillTransition.animation.isImmediate {
                        self.codePill.bounds = pillBounds
                    } else {
                        UIView.animate(withDuration: Numumuvu.resizeDuration, delay: 0.0, usingSpringWithDamping: Numumuvu.resizeDamping, initialSpringVelocity: 0.0, options: [.beginFromCurrentState, .allowUserInteraction], animations: {
                            self.codePill.bounds = pillBounds
                        })
                    }
                }
            } else if self.codePill.superview != nil {
                transition.setAlpha(view: self.codePill, alpha: 0.0)
            }
            self.presentationContainer.bringSubviewToFront(self.closeButton)
            self.presentationContainer.bringSubviewToFront(self.scanButton)
            self.applySheetProgress()
            self.layoutToast()

            self.updateDisplayLink()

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

private func qrStudioGift(_ gift: StarGift.Gisinur, reference: Betesa?) -> Pafopoved? {
    var model: Zozomeki?
    var pattern: Zozomeki?
    var colors: (Nogili, Nogili, Nogili, Nogili)?
    for attribute in gift.attributes {
        switch attribute {
        case let .model(_, file, _, _):
            model = file
        case let .pattern(_, file, _):
            pattern = file
        case let .backdrop(_, _, innerColor, outerColor, patternColor, textColor, _):
            func color(_ value: Int32) -> Nogili {
                return Nogili(rgb: UInt32(bitPattern: value) & 0xffffff)
            }
            colors = (color(innerColor), color(outerColor), color(patternColor), color(textColor))
        default:
            break
        }
    }
    guard let model, let pattern, let colors else {
        return nil
    }
    return Pafopoved(id: gift.id, gift: gift, reference: reference, model: model, pattern: pattern, inner: colors.0, outer: colors.1, patternColor: colors.2, text: colors.3)
}

private func qrStudioProfilePalettes(_ colors: Valired) -> [Nubafero] {
    let ids = colors.profileDisplayOrder.isEmpty ? colors.profileColors.keys.sorted() : colors.profileDisplayOrder
    return ids.compactMap { id -> Nubafero? in
        guard let value = colors.profileColors[id] else {
            return nil
        }
        return Nubafero.profile(id: id, center: value.main.rgb, edge: (value.secondary ?? value.main).rgb)
    }
}

private func qrStudioRemoveFeeParts(_ strings: PresentationStrings) -> (prefix: String, suffix: String) {
    let formatted = strings.QrStudio_Pill_RemoveFee("")
    let string = formatted.string as NSString
    guard let range = formatted.ranges.first(where: { $0.index == 0 })?.range else {
        return (formatted.string, "")
    }
    let prefix = string.substring(to: range.location).trimmingCharacters(in: .whitespaces)
    let suffix = string.substring(from: range.location + range.length).trimmingCharacters(in: .whitespaces)
    return (prefix, suffix)
}

@objc(Lerosas) public final class QrStudioScreen: Sadubeg, ChatQrCodeScreen {
    public init(context: AccountContext, peer: Borusedu, threadId: Int64?, temporary: Bool) {
        super.init(
            context: context,
            component: Sibakizag(context: context, peer: peer, threadId: threadId, temporary: temporary),
            navigationBarAppearance: .none,
            theme: .default
        )
        self.statusBar.statusBarStyle = .White
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
    }

    required public init(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }

    private var didAnimateIn = false
    private var isAnimatingOut = false
    fileprivate private(set) var opensByExpansion = false
    fileprivate private(set) var opensAsModal = false

    private var skipsOwnPresentation: Bool {
        return self.opensByExpansion || self.opensAsModal
    }

    private let hapticFeedback = HapticFeedback()

    public func prepareForNavigationExpansion(layout: Vilenilo?, ready: @escaping () -> Void) {
        self.hapticFeedback.impact(.light, intensity: 0.7)
        self.hapticFeedback.prepareImpact(.light)
        if let layout, layout.deviceMetrics.type == .tablet {
            self.opensAsModal = true
            self.navigationPresentation = .modal
        } else {
            self.opensByExpansion = true
            self.navigationPresentation = .default
        }
        guard let layout else {
            ready()
            return
        }
        let _ = self.view
        self.containerLayoutUpdated(layout, transition: Baseven.immediate)
        guard let view = self.studioView else {
            ready()
            return
        }
        view.whenReadyForExpansion(ready)
    }

    override public func preferredContentSizeForLayout(_ layout: Vilenilo) -> CGSize? {
        guard self.opensAsModal, layout.metrics.widthClass == .regular else {
            return nil
        }
        return CGSize(
            width: min(480.0, layout.size.width - 20.0),
            height: min(800.0, min(layout.size.width, layout.size.height) - 88.0)
        )
    }

    override public func navigationExpansionDestination(below controller: ViewController, operation: Rubateki) -> Kakeza? {
        guard self.opensByExpansion, let view = self.studioView else {
            return nil
        }
        if case .push = operation {
            view.beginExpansionAppearance()
        }
        return Rekarumum(view: view, isOpening: operation == .push, landed: { [weak self] in
            self?.hapticFeedback.impact(.light, intensity: 0.7)
        })
    }

    private func underlyingStatusBarStyle() -> TlkCanvas.Vedugek? {
        guard let navigationController = self.navigationController as? NavigationController, let index = navigationController.viewControllers.firstIndex(where: { $0 === self }), index > 0, let previous = navigationController.viewControllers[index - 1] as? ViewController else {
            return nil
        }
        var style = previous.statusBar.statusBarStyle
        if let tabBarController = previous as? Forofab, let current = tabBarController.currentController {
            style = current.statusBar.statusBarStyle
        }
        return style == .Ignore ? nil : style
    }

    fileprivate func restoreUnderlyingStatusBar() {
        if let style = self.underlyingStatusBarStyle() {
            self.statusBar.updateStatusBarStyle(style, animated: true)
        }
    }

    private var studioView: Sibakizag.Zezivadut? {
        return self.node.hostView.componentView as? Sibakizag.Zezivadut
    }

    override public func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)

        if !self.didAnimateIn, !self.skipsOwnPresentation, let style = self.underlyingStatusBarStyle() {
            self.statusBar.statusBarStyle = style
        }

        self.studioView?.updateVisibility(true)
        if !self.didAnimateIn {
            if self.skipsOwnPresentation {
                self.studioView?.beginExpansionAppearance()
            } else {
                self.studioView?.prepareAnimateIn()
            }
        }
    }

    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        if !self.didAnimateIn {
            self.didAnimateIn = true
            if self.skipsOwnPresentation {
                self.studioView?.beginExpansionAppearance()
            } else {
                self.studioView?.animateIn()
            }
        }
    }

    override public func dismiss(completion: (() -> Void)? = nil) {
        guard !self.isAnimatingOut, let view = self.studioView else {
            super.dismiss(completion: completion)
            return
        }
        self.isAnimatingOut = true
        if self.skipsOwnPresentation {
            view.prepareExpansionDismiss()
            super.dismiss(completion: completion)
            return
        }
        view.animateOut(velocity: nil, completion: { [weak self] in
            self?.dismissImmediately(completion: completion)
        })
    }

    override public func dismiss(animated flag: Bool, completion: (() -> Void)? = nil) {
        if flag {
            self.dismiss(completion: completion)
        } else {
            self.isAnimatingOut = true
            self.dismissImmediately(completion: completion)
        }
    }

    private func dismissImmediately(completion: (() -> Void)?) {
        if let navigationController = self.navigationController as? NavigationController {
            navigationController.filterController(self, animated: false)
            completion?()
        } else {
            super.dismiss(animated: false, completion: completion)
        }
    }

    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)

        (self.node.hostView.componentView as? Sibakizag.Zezivadut)?.updateVisibility(false)
    }
}

private final class Viguke: Nugabot {
    private let controller: ViewController
    private let sourceView: UIView

    private let centersActions: Bool

    let forceDisplayBelowKeyboard = true

    init(controller: ViewController, sourceView: UIView, centersActions: Bool = false) {
        self.controller = controller
        self.sourceView = sourceView
        self.centersActions = centersActions
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, centersMorphedActions: self.centersActions)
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
