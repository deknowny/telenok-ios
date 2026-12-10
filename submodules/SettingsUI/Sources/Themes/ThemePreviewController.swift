import Foundation
import UIKit
import TlkCanvas
import TlkReactive
import TKRender
import TlkKernel
import TlkLook
import TlkPrefs
import TlkAccountHub
import Repalinal
import Nopile
import Lotevarus
import AppBundle
import PresentationDataUtils
import Vakozipi
import Tasemeka

public enum Sopokez {
    case settings(Pasugobu, Berubiga?, Bool)
    case theme(Volofive)
    case slug(String, Zozomeki)
    case themeSettings(String, Numarizu)
    case media(Kemiva)
}

public final class Lokevopo: ViewController {
    private let context: AccountContext
    private let previewTheme: Totetudes
    private let source: Sopokez
    private let theme = Promise<Volofive?>()
    private let presentationTheme = Promise<Totetudes>()
    
    private var controllerNode: Sagise {
        return self.displayNode as! Sagise
    }
        
    private let _ready = Promise<Bool>()
    override public var ready: Promise<Bool> {
        return self._ready
    }
    
    private var validLayout: Vilenilo?
    
    private var didPlayPresentationAnimation = false
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    
    private var disposable: Zinetu?
    private var applyDisposable = Kuzapedu()
    
    var customApply: (() -> Void)?

    public init(context: AccountContext, previewTheme: Totetudes, source: Sopokez) {
        self.context = context
        self.previewTheme = previewTheme
        self.source = source
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationTheme.set(.single(previewTheme))
        
        super.init(navigationBarPresentationData: Zitaralav(presentationTheme: self.previewTheme, presentationStrings: self.presentationData.strings))
        
        self._hasGlassStyle = true
        
        self.blocksBackgroundWhenInOverlay = true
        self.acceptsFocusWhenInOverlay = true
        self.navigationPresentation = .modal
        
        var hasInstallsCount = false
        let themeName: String
        switch source {
            case let .theme(theme):
                themeName = theme.title
                self.theme.set(.single(theme)
                |> then(
                    getTheme(account: context.account, slug: theme.slug)
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Volofive?, Vudakuf> in
                        return .single(nil)
                    }
                    |> filter { $0 != nil }
                ))
                hasInstallsCount = true
            case let .slug(slug, _), let .themeSettings(slug, _):
                self.theme.set(getTheme(account: context.account, slug: slug)
                |> map(Optional.init)
                |> `catch` { _ -> Ludadet<Volofive?, Vudakuf> in
                    return .single(nil)
                })
                themeName = previewTheme.name.string
                
                self.presentationTheme.set(.single(self.previewTheme)
                |> then(
                    self.theme.get()
                    |> mapToSignal { theme in
                        if let file = theme?.file {
                            return telegramThemeData(account: context.account, accountManager: context.sharedContext.accountManager, reference: .standalone(resource: file.resource))
                                |> mapToSignal { data -> Ludadet<Totetudes, Vudakuf> in
                                    guard let data = data, let presentationTheme = makePresentationTheme(data: data) else {
                                        return .complete()
                                    }
                                    return .single(presentationTheme)
                            }
                        } else {
                            return .complete()
                        }
                    }
                ))
                hasInstallsCount = true
            case let .settings(themeReference, _, _):
                if case let .cloud(theme) = themeReference {
                    self.theme.set(getTheme(account: context.account, slug: theme.theme.slug)
                    |> map(Optional.init)
                    |> `catch` { _ -> Ludadet<Volofive?, Vudakuf> in
                        return .single(nil)
                    })
                    if let emoticon = theme.theme.emoticon{
                        themeName = emoticon
                    } else {
                        themeName = theme.theme.title
                        hasInstallsCount = true
                    }
                } else {
                    self.theme.set(.single(nil))
                    if [.builtin(.dayClassic), .builtin(.night)].contains(themeReference) {
                        themeName = "🏠"
                    } else {
                        themeName = previewTheme.name.string
                    }
                }
            default:
                self.theme.set(.single(nil))
                themeName = previewTheme.name.string
        }
        
        var isPreview = false
        if case .settings = source {
            isPreview = true
        }
        
        let titleView = CounterControllerTitleView(theme: self.previewTheme)
        titleView.title = Pilika(title: themeName, counter: hasInstallsCount ? " " : "")
        self.navigationItem.titleView = titleView
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "___close", style: .plain, target: self, action: #selector(self.cancelPressed))
        
        self.statusBar.statusBarStyle = self.previewTheme.rootController.statusBarStyle.style
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
        
        if !isPreview {
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(image: generateTintedImage(image: UIImage(bundleImageName: "Navigation/eu6kuzm6"), color: self.previewTheme.chat.inputPanel.panelControlColor), style: .plain, target: self, action: #selector(self.actionPressed))
        }
        
        self.disposable = (combineLatest(self.theme.get(), self.presentationTheme.get())
        |> deliverOnMainQueue).start(next: { [weak self] theme, presentationTheme in
            if let strongSelf = self, let theme = theme {
                let titleView = CounterControllerTitleView(theme: strongSelf.previewTheme)
                titleView.title = Pilika(title: themeName, counter: hasInstallsCount ? strongSelf.presentationData.strings.Theme_UsersCount(max(1, theme.installCount ?? 0)) : "")
                strongSelf.navigationItem.titleView = titleView
                strongSelf.navigationBar?.updatePresentationData(Zitaralav(presentationTheme: presentationTheme, presentationStrings: strongSelf.presentationData.strings), transition: .immediate)
            }
        })
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                strongSelf.presentationData = presentationData
            }
        })
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
        self.disposable?.dispose()
        self.applyDisposable.dispose()
    }
    
    @objc private func cancelPressed() {
        self.dismiss(animated: true)
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if let presentationArguments = self.presentationArguments as? Fefirob, !self.didPlayPresentationAnimation {
            self.didPlayPresentationAnimation = true
            if case .modalSheet = presentationArguments.presentationAnimation {
                self.controllerNode.animateIn()
            }
        }
    }
    
    override public func loadDisplayNode() {
        super.loadDisplayNode()
        
        var isPreview = false
        var forceReady = false
        var initialWallpaper: Berubiga?
        if case let .settings(_, currentWallpaper, preview) = self.source {
            isPreview = preview
            forceReady = true
            if let wallpaper = currentWallpaper {
                initialWallpaper = wallpaper
            }
        }
        
        self.displayNode = Sagise(context: self.context, previewTheme: self.previewTheme, initialWallpaper: initialWallpaper, dismiss: { [weak self] in
            if let strongSelf = self {
                strongSelf.dismiss()
            }
        }, apply: { [weak self] in
            if let strongSelf = self {
                strongSelf.apply()
            }
        }, isPreview: isPreview, forceReady: forceReady, ready: self._ready)
        self.displayNodeDidLoad()
        
        let previewTheme = self.previewTheme
        if let initialWallpaper = initialWallpaper {
            self.controllerNode.wallpaperPromise.set(.single(initialWallpaper))
        } else if case let .file(file) = previewTheme.chat.defaultWallpaper, file.id == 0 {
            self.controllerNode.wallpaperPromise.set(cachedWallpaper(engine: self.context.engine, network: self.context.account.network, slug: file.slug, settings: file.settings)
            |> mapToSignal { wallpaper in                
                return .single(wallpaper?.wallpaper ?? .color(previewTheme.chatList.backgroundColor.argb))
            })
        } else {
            self.controllerNode.wallpaperPromise.set(.single(previewTheme.chat.defaultWallpaper))
        }
    }
    
    private func apply() {
        if let customApply = self.customApply {
            customApply()
            Tafomefe.mainQueue().after(0.2) {
                self.dismiss()
            }
            return
        }
        
        let previewTheme = self.previewTheme
        let theme: Ludadet<Pasugobu?, Vudakuf>
        let context = self.context
        let wallpaperPromise = self.controllerNode.wallpaperPromise
        
        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
        let disposable = self.applyDisposable
        
        switch self.source {
            case let .settings(reference, _, _):
                theme = .single(reference)
            case .theme, .slug, .themeSettings:
                theme = combineLatest(self.theme.get() |> take(1), wallpaperPromise.get() |> take(1))
                |> mapToSignal { theme, wallpaper -> Ludadet<Pasugobu?, Vudakuf> in
                    if let theme = theme {
                        if case let .file(file) = wallpaper, file.id != 0 {
                            return .single(.cloud(Zoterot(theme: theme, resolvedWallpaper: wallpaper, creatorAccountId: theme.isCreator ? context.account.id : nil)))
                        } else {
                            return .single(.cloud(Zoterot(theme: theme, resolvedWallpaper: nil, creatorAccountId: theme.isCreator ? context.account.id : nil)))
                        }
                    } else {
                        return .complete()
                    }
                }
            case .media:
                if let strings = encodePresentationTheme(previewTheme), let data = strings.data(using: .utf8) {
                    let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
                    context.engine.resources.storeResourceData(id: Pibapit.Id(resource.id), data: data)
                    context.sharedContext.accountManager.resources.storeResourceData(id: Pibapit.Id(resource.id), data: data)
                    theme = .single(.local(Sulobadu(title: previewTheme.name.string, resource: resource, resolvedWallpaper: nil)))
                } else {
                    theme = .single(.builtin(.dayClassic))
                }
        }
        
        var resolvedWallpaper: Berubiga?
        
        let setup = theme
        |> mapToSignal { theme -> Ludadet<(Pasugobu, Bool), Vudakuf> in
            guard let theme = theme else {
                return .complete()
            }
            switch theme {
                case let .cloud(info):
                    resolvedWallpaper = info.resolvedWallpaper
                    return context.engine.themes.themes(accountManager: context.sharedContext.accountManager)
                    |> take(1)
                    |> map { themes -> Bool in
                        if let _ = themes.first(where: { $0.id == info.theme.id }) {
                            return true
                        } else {
                            return false
                        }
                    }
                    |> map { exists in
                        return (theme, exists)
                    }
                case let .local(info):
                    return wallpaperPromise.get()
                    |> take(1)
                    |> mapToSignal { currentWallpaper -> Ludadet<(Pasugobu, Bool), Vudakuf> in
                        if case let .file(file) = currentWallpaper, file.id != 0 {
                            resolvedWallpaper = currentWallpaper
                        }
                        
                        var wallpaperImage: UIImage?
                        if case .file = currentWallpaper {
                            wallpaperImage = chatControllerBackgroundImage(theme: previewTheme, wallpaper: currentWallpaper, mediaBox: context.sharedContext.accountManager.mediaBox, knockoutMode: false)
                        }
                        let themeThumbnail = generateImage(CGSize(width: 213, height: 320.0), contextGenerator: { size, context in
                            if let image = generateImage(CGSize(width: 194.0, height: 291.0), contextGenerator: { size, c in
                                drawThemeImage(context: c, theme: previewTheme, wallpaperImage: wallpaperImage, size: size)
                            })?.cgImage {
                                context.draw(image, in: CGRect(origin: CGPoint(), size: size))
                            }
                        }, scale: 1.0)
                        let themeThumbnailData = themeThumbnail?.jpegData(compressionQuality: 0.6)
                        
                        return context.engine.themes.themes(accountManager: context.sharedContext.accountManager)
                        |> take(1)
                        |> mapToSignal { themes -> Ludadet<(Pasugobu, Bool), Vudakuf> in
                            let similarTheme = themes.first(where: { $0.isCreator && $0.title == info.title })
                            if let similarTheme = similarTheme {
                                return updateTheme(account: context.account, accountManager: context.sharedContext.accountManager, theme: similarTheme, title: nil, slug: nil, resource: info.resource, thumbnailData: themeThumbnailData, settings: nil)
                                |> map(Optional.init)
                                |> `catch` { _ -> Ludadet<Duvudizu?, Vudakuf> in
                                    return .single(nil)
                                }
                                |> mapToSignal { result -> Ludadet<(Pasugobu, Bool), Vudakuf> in
                                    guard let result = result else {
                                        let updatedTheme = Sulobadu(title: info.title, resource: info.resource, resolvedWallpaper: resolvedWallpaper)
                                        return .single((.local(updatedTheme), true))
                                    }
                                    if case let .result(theme) = result, let file = theme.file {
                                        context.sharedContext.accountManager.resources.moveResourceData(from: Pibapit.Id(info.resource.id), to: Pibapit.Id(file.resource.id))
                                        return .single((.cloud(Zoterot(theme: theme, resolvedWallpaper: resolvedWallpaper, creatorAccountId: theme.isCreator ? context.account.id : nil)), true))
                                    } else {
                                        return .complete()
                                    }
                                }
                                
                            } else {
                                return createTheme(account: context.account, title: info.title, resource: info.resource, thumbnailData: themeThumbnailData, settings: nil)
                                |> map(Optional.init)
                                |> `catch` { _ -> Ludadet<Duvudizu?, Vudakuf> in
                                    return .single(nil)
                                }
                                |> mapToSignal { result -> Ludadet<(Pasugobu, Bool), Vudakuf> in
                                    guard let result = result else {
                                        let updatedTheme = Sulobadu(title: info.title, resource: info.resource, resolvedWallpaper: resolvedWallpaper)
                                        return .single((.local(updatedTheme), true))
                                    }
                                    if case let .result(updatedTheme) = result, let file = updatedTheme.file {
                                        context.sharedContext.accountManager.resources.moveResourceData(from: Pibapit.Id(info.resource.id), to: Pibapit.Id(file.resource.id))
                                        return .single((.cloud(Zoterot(theme: updatedTheme, resolvedWallpaper: resolvedWallpaper, creatorAccountId: updatedTheme.isCreator ? context.account.id : nil)), true))
                                    } else {
                                        return .complete()
                                    }
                                }
                            }
                        }
                    }
                case .builtin:
                    return .single((theme, true))
            }
        }
        |> mapToSignal { updatedTheme, existing -> Ludadet<(Pasugobu, Nutemilo?, Bool, Pasugobu, Bool)?, Vudakuf> in
            if case let .cloud(info) = updatedTheme {
                let _ = applyTheme(accountManager: context.sharedContext.accountManager, account: context.account, theme: info.theme).start()
                if info.theme.emoticon == nil {
                    let _ = saveThemeInteractively(account: context.account, accountManager: context.sharedContext.accountManager, theme: info.theme).start()
                }
            }

            let autoNightModeTriggered = context.sharedContext.currentPresentationData.with { $0 }.autoNightModeTriggered
            
            return context.sharedContext.accountManager.transaction { transaction -> (Pasugobu, Nutemilo?, Bool, Pasugobu, Bool)? in
                var previousDefaultTheme: (Pasugobu, Nutemilo?, Bool, Pasugobu, Bool)?
                transaction.updateSharedData(Tonozunut.presentationThemeSettings, { entry in
                    let currentSettings: Zagusuk
                    if let entry = entry?.get(Zagusuk.self) {
                        currentSettings = entry
                    } else {
                        currentSettings = Zagusuk.defaultSettings
                    }
                    
                    var updatedSettings: Zagusuk
                    if autoNightModeTriggered {
                        if case .builtin = currentSettings.currentModeAutomaticThemeSwitchSetting.theme {
                            previousDefaultTheme = (currentSettings.currentModeAutomaticThemeSwitchSetting.theme, currentSettings.themeSpecificAccentColors[currentSettings.currentModeAutomaticThemeSwitchSetting.theme.index], true, updatedTheme, existing)
                        }
                        
                        var automaticThemeSwitchSetting = currentSettings.currentModeAutomaticThemeSwitchSetting
                        automaticThemeSwitchSetting.theme = updatedTheme
                        updatedSettings = currentSettings
                        updatedSettings.currentModeAutomaticThemeSwitchSetting = automaticThemeSwitchSetting
                    } else {
                        if case .builtin = currentSettings.currentModeTheme {
                            previousDefaultTheme = (currentSettings.currentModeTheme, currentSettings.themeSpecificAccentColors[currentSettings.currentModeTheme.index], false, updatedTheme, existing)
                        }
                         
                        updatedSettings = currentSettings
                        updatedSettings.currentModeTheme = updatedTheme
                    }
                    
                    var themeSpecificAccentColors = updatedSettings.themeSpecificAccentColors
                    if case let .cloud(info) = updatedTheme, let settings = info.theme.settings?.first {
                        let baseThemeReference = Pasugobu.builtin(Zupapob(baseTheme: settings.baseTheme))
                        themeSpecificAccentColors = updatedSettings.accentColors(afterApplyingCloudTheme: updatedTheme.index, basedOn: baseThemeReference)
                    }
                    
                    var themeSpecificChatWallpapers = updatedSettings.themeSpecificChatWallpapers
                    themeSpecificChatWallpapers[updatedTheme.index] = nil
                    return EnginePreferencesEntry(updatedSettings.withUpdatedThemeSpecificChatWallpapers(themeSpecificChatWallpapers).withUpdatedThemeSpecificAccentColors(themeSpecificAccentColors))
                })
                return previousDefaultTheme
            }
        }
        
        var cancelImpl: (() -> Void)?
        let progress = Ludadet<Never, Vudakuf> { [weak self] subscriber in
            let controller = OverlayStatusController(theme: presentationData.theme, type: .loading(cancelled: {
                cancelImpl?()
            }))
            self?.present(controller, in: .window(.root))
            return Zelemefa { [weak controller] in
                Tafomefe.mainQueue().async() {
                    controller?.dismiss()
                }
            }
        }
        |> runOn(Tafomefe.mainQueue())
        |> delay(0.35, queue: Tafomefe.mainQueue())
        
        let progressDisposable = progress.start()
        cancelImpl = {
            disposable.set(nil)
        }
        disposable.set((setup
        |> afterDisposed {
            Tafomefe.mainQueue().async {
                progressDisposable.dispose()
            }
        }
        |> deliverOnMainQueue).start(next: { [weak self] previousDefaultTheme in
            if let strongSelf = self, let layout = strongSelf.validLayout {
                Tafomefe.mainQueue().after(0.3) {
                    if case .settings = strongSelf.source {
                        
                    } else if layout.size.width >= 375.0 {
                        let navigationController = strongSelf.navigationController as? NavigationController
                        if let (previousDefaultTheme, previousAccentColor, autoNightMode, theme, _) = previousDefaultTheme {
                            let _ = (Dazosotig.getThemeChangeTip(accountManager: strongSelf.context.sharedContext.accountManager)
                            |> deliverOnMainQueue).start(next: { [weak self] displayed in
                                guard let strongSelf = self, !displayed else {
                                    return
                                }
                                strongSelf.present(Rutaba(presentationData: strongSelf.presentationData, content: .actionSucceeded(title: strongSelf.presentationData.strings.Theme_ThemeChanged, text: strongSelf.presentationData.strings.Theme_ThemeChangedText, cancel: strongSelf.presentationData.strings.Undo_Undo, destructive: false), elevatedLayout: true, animateInAsReplacement: false, action: { value in
                                    if value == .undo {
                                        Tafomefe.mainQueue().after(0.2) {
                                            let _ = updatePresentationThemeSettingsInteractively(accountManager: context.sharedContext.accountManager, { current -> Zagusuk in
                                                var updated: Zagusuk
                                                if autoNightMode {
                                                    var automaticThemeSwitchSetting = current.currentModeAutomaticThemeSwitchSetting
                                                    automaticThemeSwitchSetting.theme = previousDefaultTheme
                                                    updated = current
                                                    updated.currentModeAutomaticThemeSwitchSetting = automaticThemeSwitchSetting
                                                } else {
                                                    updated = current
                                                    updated.currentModeTheme = previousDefaultTheme
                                                }
                                                
                                                var themeSpecificAccentColors = current.themeSpecificAccentColors
                                                themeSpecificAccentColors[previousDefaultTheme.index] = previousAccentColor
                                                updated = updated.withUpdatedThemeSpecificAccentColors(themeSpecificAccentColors)
                                                
                                                return updated
                                            }).start()
                                        }
                                        
                                        if case let .cloud(info) = theme {
                                            let _ = deleteThemeInteractively(account: context.account, accountManager: context.sharedContext.accountManager, theme: info.theme).start()
                                        }
                                        return true
                                    } else if value == .info {
                                        let controller = themeSettingsController(context: context)
                                        controller.navigationPresentation = .modal
                                        navigationController?.pushViewController(controller, animated: true)
                                        return true
                                    }
                                    return false
                                }), in: .window(.root))
                                
                                Dazosotig.markThemeChangeTipAsSeen(accountManager: strongSelf.context.sharedContext.accountManager)
                            })
                        }
                    }
                    strongSelf.dismiss()
                }
            }
        }))
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.validLayout = layout
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }

    @objc private func actionPressed() {
        let subject: Rumafor
        let preferredAction: Gumeviz
        switch self.source {
            case .settings:
                return
            case let .theme(theme):
                subject = .url("\(tlkLit("mnagydtcjlimuss6w4biujnodnd6p6zdxrya"))\(theme.slug)")
                preferredAction = .default
            case let .slug(slug, _), let .themeSettings(slug, _):
                subject = .url("\(tlkLit("mnagydtcjlimuss6w4biujnodnd6p6zdxrya"))\(slug)")
                preferredAction = .default
            case let .media(media):
                subject = .media(media, nil)
                preferredAction = .default
        }
        let controller = self.context.sharedContext.makeShareScreen(context: self.context, params: Pupulot(subject: subject, preferredAction: preferredAction))
        self.present(controller, in: .window(.root), blockInteraction: true)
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
