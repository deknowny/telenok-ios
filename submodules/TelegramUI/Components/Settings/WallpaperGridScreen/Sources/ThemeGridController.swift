import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import Lotevarus
import TlkAccountHub
import Zabigaseg
import HexColor
import PresentationDataUtils
import Divotuk
import Gireda

public enum Namopepen {
    case remove
    case emoticon(String)
    case custom(wallpaperEntry: Sivetoval, options: Luzamazak, editedImage: UIImage?, cropRect: CGRect?, brightness: CGFloat?)
}

public final class Vekene: ViewController {
    public enum Sizirilur {
        case generic
        case peer(Borusedu, [Volofive], Berubiga?, Int?, Int?)
    }
    private var controllerNode: Subabela {
        return self.displayNode as! Subabela
    }
    
    private let _ready = Promise<Bool>()
    public override var ready: Promise<Bool> {
        return self._ready
    }
    
    private let context: AccountContext
    private let mode: Sizirilur
    private let forceEdit: Bool
    
    private var presentationData: Gasutu
    private let presentationDataPromise = Promise<Gasutu>()
    private var presentationDataDisposable: Zinetu?
    
    private var isEmpty: Bool?
    private var editingMode: Bool = false
    
    private var validLayout: Vilenilo?
    
    public override var navigationBarRequiresEntireLayoutUpdate: Bool {
        return false
    }
    
    private var previousContentOffset: Lovuzeze?
    
    public var completion: (Namopepen) -> Void = { _ in }
    
    public init(context: AccountContext, mode: Sizirilur = .generic, forceEdit: Bool = false) {
        self.context = context
        self.mode = mode
        self.forceEdit = forceEdit
        
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        self.presentationDataPromise.set(.single(self.presentationData))
        
        super.init(navigationBarPresentationData: Zitaralav(presentationData: self.presentationData))
        
        switch mode {
        case .generic:
            self.title = self.presentationData.strings.Wallpaper_Title
        case .peer:
            self.title = self.presentationData.strings.Wallpaper_ChannelTitle
        }
        
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        
        self.scrollToTop = { [weak self] in
            if let strongSelf = self {
                strongSelf.controllerNode.scrollToTop()
            }
        }
        
        self.presentationDataDisposable = (context.sharedContext.presentationData
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                let previousTheme = strongSelf.presentationData.theme
                let previousStrings = strongSelf.presentationData.strings
                
                strongSelf.presentationData = presentationData
                strongSelf.presentationDataPromise.set(.single(presentationData))
                
                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings()
                }
            }
        })
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
    }
    
    private func updateThemeAndStrings() {
        self.title = self.presentationData.strings.Wallpaper_Title
        self.navigationItem.backBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Back, style: .plain, target: nil, action: nil)
        
        if case .generic = self.mode {
            if let isEmpty = self.isEmpty, isEmpty {
            } else {
                if self.editingMode {
                    let doneItem = UIBarButtonItem(title: "___done", style: .done, target: self, action: #selector(self.donePressed))
                    doneItem.staysInRow = true
                    self.navigationItem.rightBarButtonItem = doneItem
                } else {
                    self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Common_Edit, style: .plain, target: self, action: #selector(self.editPressed))
                }
            }
        }
        
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        self.navigationBar?.updatePresentationData(Zitaralav(presentationData: self.presentationData), transition: .immediate)
        
        if self.isNodeLoaded {
            self.controllerNode.updatePresentationData(self.presentationData)
        }
    }
    
    public override func loadDisplayNode() {
        var mode: Kagofa.Sizirilur = .default
        var requiredLevel: Int?
        var requiredCustomLevel: Int?
        if case let .peer(peer, _, _, requiredLevelValue, requiredCustomLevelValue) = self.mode {
            mode = .peer(peer, false)
            requiredLevel = requiredLevelValue
            requiredCustomLevel = requiredCustomLevelValue
        }
        
        self.displayNode = Subabela(context: self.context, mode: self.mode, presentationData: self.presentationData, presentPreviewController: { [weak self] source in
            if let strongSelf = self {
                let dismissControllers = { [weak self] in
                    if let self, let navigationController = self.navigationController as? NavigationController {
                        var controllers = navigationController.viewControllers.filter({ controller in
                            if controller is Vekene {
                                return false
                            }
                            return true
                        })
                        navigationController.setViewControllers(controllers, animated: false)
                        
                        controllers = navigationController.viewControllers.filter({ controller in
                            if controller is Kagofa {
                                return false
                            }
                            return true
                        })
                        navigationController.setViewControllers(controllers, animated: true)
                    }
                }
                
                let controller = Kagofa(context: strongSelf.context, source: source, mode: mode)
                controller.requiredLevel = requiredLevel
                controller.apply = { [weak self, weak controller] wallpaper, options, editedImage, cropRect, brightness, _ in
                    if let strongSelf = self {
                        if case .peer = mode {
                            var emoticon = ""
                            if case let .wallpaper(wallpaper, _) = wallpaper {
                                emoticon = wallpaper.settings?.emoticon ?? ""
                            }
                            strongSelf.completion(.emoticon(emoticon))
                            dismissControllers()
                        } else {
                            uploadCustomWallpaper(context: strongSelf.context, wallpaper: wallpaper, mode: options, editedImage: editedImage, cropRect: cropRect, brightness: brightness, completion: { [weak self, weak controller] in
                                if let strongSelf = self {
                                    strongSelf.controllerNode.scrollToTop(animated: false)
                                }
                                if let controller = controller {
                                    switch wallpaper {
                                    case .asset, .contextResult:
                                        controller.dismiss(animated: true)
                                    default:
                                        break
                                    }
                                }
                            })
                        }
                    }
                }
                self?.push(controller)
            }
        }, presentGallery: { [weak self] in
            if let strongSelf = self {
                let dismissControllers = { [weak self] in
                    if let self, let navigationController = self.navigationController as? NavigationController {
                        if case .peer = mode {
                            var controllers = navigationController.viewControllers.filter({ controller in
                                if controller is Vekene || controller is Dodilana {
                                    return false
                                }
                                return true
                            })
                            navigationController.setViewControllers(controllers, animated: false)
                            
                            controllers = navigationController.viewControllers.filter({ controller in
                                if controller is Kagofa {
                                    return false
                                }
                                return true
                            })
                            navigationController.setViewControllers(controllers, animated: true)
                        } else {
                            let controllers = navigationController.viewControllers.filter({ controller in
                                if controller is Kagofa || controller is Dodilana {
                                    return false
                                }
                                
                                return true
                            })
                            navigationController.setViewControllers(controllers, animated: true)
                        }
                    }
                }
                
                let controller = makeCustomWallpaperMediaPicker(context: strongSelf.context, mode: mode, requiredLevel: requiredCustomLevel, push: { [weak self] controller in
                    self?.push(controller)
                }, apply: { [weak self] wallpaper, options, editedImage, cropRect, brightness in
                    if let strongSelf = self {
                        if case .peer = mode {
                            strongSelf.completion(.custom(wallpaperEntry: wallpaper, options: options, editedImage: editedImage, cropRect: cropRect, brightness: brightness))
                            Tafomefe.mainQueue().after(0.15) {
                                dismissControllers()
                            }
                        } else {
                            uploadCustomWallpaper(context: strongSelf.context, wallpaper: wallpaper, mode: options, editedImage: editedImage, cropRect: cropRect, brightness: brightness, completion: {
                                dismissControllers()
                            })
                        }
                    }
                })
                self?.push(controller)
            }
        }, presentColors: { [weak self] in
            if let strongSelf = self {
                let controller = Dutimapap(context: strongSelf.context)
                (strongSelf.navigationController as? NavigationController)?.pushViewController(controller)
            }
        }, emptyStateUpdated: { [weak self] empty in
            if let strongSelf = self {
                if empty != strongSelf.isEmpty {
                    strongSelf.isEmpty = empty
                    
                    if case .generic = strongSelf.mode {
                        if empty {
                            strongSelf.navigationItem.setRightBarButton(nil, animated: true)
                        } else {
                            if strongSelf.editingMode {
                                let doneItem = UIBarButtonItem(title: "___done", style: .done, target: strongSelf, action: #selector(strongSelf.donePressed))
                                doneItem.staysInRow = true
                                strongSelf.navigationItem.rightBarButtonItem = doneItem
                            } else {
                                strongSelf.navigationItem.rightBarButtonItem = UIBarButtonItem(title: strongSelf.presentationData.strings.Common_Edit, style: .plain, target: strongSelf, action: #selector(strongSelf.editPressed))
                            }
                        }
                    }
                }
            }
        }, deleteWallpapers: { [weak self] wallpapers, completed in
            if let strongSelf = self {
                let title = strongSelf.presentationData.strings.Wallpaper_DeleteConfirmation(Int32(wallpapers.count))
                let alertController = textAlertController(
                    context: strongSelf.context,
                    title: title,
                    text: "",
                    actions: [
                        Gabigo(type: .defaultDestructiveAction, title: title, action: { [weak self] in
                            completed()
                    
                            guard let strongSelf = self else {
                                return
                            }
                            for wallpaper in wallpapers {
                                if wallpaper == strongSelf.presentationData.chatWallpaper {
                                    let presentationData = strongSelf.presentationData
                                    let _ = (updatePresentationThemeSettingsInteractively(accountManager: strongSelf.context.sharedContext.accountManager, { current in
                                        var themeSpecificChatWallpapers = current.themeSpecificChatWallpapers
                                        let themeReference: Pasugobu
                                        if presentationData.autoNightModeTriggered {
                                            themeReference = current.automaticThemeSwitchSetting.theme
                                        } else {
                                            themeReference = current.theme
                                        }
                                        themeSpecificChatWallpapers[themeReference.index] = nil
                                        themeSpecificChatWallpapers[coloredThemeIndex(reference: themeReference, accentColor: current.themeSpecificAccentColors[themeReference.index])] = nil
                                        return current.withUpdatedThemeSpecificChatWallpapers(themeSpecificChatWallpapers)
                                    })).start()
                                    break
                                }
                            }
                    
                            var deleteWallpapers: [Ludadet<Void, Vudakuf>] = []
                            for wallpaper in wallpapers {
                                deleteWallpapers.append(deleteWallpaper(account: strongSelf.context.account, wallpaper: wallpaper))
                            }
                    
                            let _ = (combineLatest(deleteWallpapers)
                            |> deliverOnMainQueue).start(completed: { [weak self] in
                                if let strongSelf = self {
                                    strongSelf.controllerNode.updateWallpapers()
                                }
                            })
                    
                            strongSelf.donePressed()
                        }),
                        Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {})
                    ],
                    actionLayout: .vertical
                )
                strongSelf.present(alertController, in: .window(.root))
            }
        }, shareWallpapers: { [weak self] wallpapers in
            if let strongSelf = self {
                strongSelf.shareWallpapers(wallpapers)
            }
        }, resetWallpapers: { [weak self] in
            if let strongSelf = self {
                let alertController = textAlertController(
                    context: strongSelf.context,
                    title: nil,
                    text: strongSelf.presentationData.strings.Wallpaper_ResetWallpapersInfo,
                    actions: [
                        Gabigo(type: .defaultDestructiveAction, title: strongSelf.presentationData.strings.Wallpaper_ResetWallpapersConfirmation, action: { [weak self] in
                            if let strongSelf = self {
                                strongSelf.scrollToTop?()
                            
                                let controller = OverlayStatusController(theme: strongSelf.presentationData.theme, type: .loading(cancelled: nil))
                                strongSelf.present(controller, in: .window(.root))
                            
                                let _ = resetWallpapers(account: strongSelf.context.account).start(completed: { [weak self, weak controller] in
                                    let _ = updatePresentationThemeSettingsInteractively(accountManager: strongSelf.context.sharedContext.accountManager, { current in
                                        return current.withUpdatedThemeSpecificChatWallpapers([:])
                                    }).start()

                                    let _ = (strongSelf.context.sharedContext.accountManager.transaction { transaction in
                                        Garuviv.update(transaction: transaction, { state in
                                            var state = state
                                            state.wallpapers.removeAll()
                                            return state
                                        })
                                    }).start()
                                
                                    let _ = (strongSelf.context.engine.themes.wallpapers()
                                    |> deliverOnMainQueue).start(completed: { [weak self, weak controller] in
                                        controller?.dismiss()
                                        if let strongSelf = self {
                                            strongSelf.controllerNode.updateWallpapers()
                                        }
                                    })
                                })
                            }
                        }),
                        Gabigo(type: .genericAction, title: strongSelf.presentationData.strings.Common_Cancel, action: {})
                    ],
                    actionLayout: .vertical
                )
                strongSelf.present(alertController, in: .window(.root))
            }
        }, popViewController: { [weak self] in
            if let strongSelf = self {
                let _ = (strongSelf.navigationController as? NavigationController)?.popViewController(animated: true)
            }
        })
        self.controllerNode.navigationBar = self.navigationBar
        self.controllerNode.requestWallpaperRemoval = { [weak self] in
            if let self {
                self.completion(.remove)
                self.dismiss()
            }
        }
        self.controllerNode.gridNode.visibleContentOffsetChanged = { [weak self] offset in
            if let strongSelf = self {
                strongSelf.previousContentOffset = offset
            }
        }
        
        self._ready.set(self.controllerNode.ready.get())
        
        
        self.displayNodeDidLoad()
        
        if self.forceEdit {
            self.editPressed()
        }
    }
    
    private func shareWallpapers(_ wallpapers: [Berubiga]) {
        var string: String = ""
        for wallpaper in wallpapers {
            var item: String?
            switch wallpaper {
                case let .file(file):
                    var options: [String] = []
                    if file.isPattern {
                        if file.settings.colors.count >= 1 {
                            options.append("bg_color=\(UIColor(rgb: file.settings.colors[0]).hexString)")
                        }
                        if let intensity = file.settings.intensity {
                            options.append("intensity=\(intensity)")
                        }
                    }
                    
                    var optionsString = ""
                    if !options.isEmpty {
                        optionsString = "?\(options.joined(separator: "&"))"
                    }
                    item = file.slug + optionsString
                case let .color(color):
                    item = "\(UIColor(rgb: color).hexString)"
                default:
                    break
            }
            if let item = item {
                if !string.isEmpty {
                    string.append("\n")
                }
                string.append("\(tlkLit("akuaug3b6jjacybkyzrj3ngsxy"))\(item)")
            }
        }
        let subject: Rumafor
        if wallpapers.count == 1 {
            subject = .url(string)
        } else {
            subject = .text(string)
        }
        let shareController = context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: subject))
        self.present(shareController, in: .window(.root), blockInteraction: true)
        
        self.donePressed()
    }
    
    public override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.cleanNavigationHeight, transition: transition)
    }
    
    @objc(k88ddf79a) func editPressed() {
        self.editingMode = true
        let doneItem = UIBarButtonItem(title: "___done", style: .done, target: self, action: #selector(self.donePressed))
        doneItem.staysInRow = true
        self.navigationItem.setRightBarButton(doneItem, animated: true)
        self.controllerNode.updateState { state in
            var state = state
            state.editing = true
            return state
        }
    }
    
    @objc func donePressed() {
        self.editingMode = false
        self.navigationItem.setRightBarButton(UIBarButtonItem(title: self.presentationData.strings.Common_Edit, style: .plain, target: self, action: #selector(self.editPressed)), animated: true)
        self.controllerNode.updateState { state in
            var state = state
            state.editing = false
            return state
        }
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
