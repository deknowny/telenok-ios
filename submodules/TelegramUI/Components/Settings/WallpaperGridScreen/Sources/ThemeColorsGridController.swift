import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkKernel
import TlkReactive
import TlkLook
import TlkPrefs
import TlkAccountHub
import Betogeto
import Gireda
import Boregoro

private func availableGradients(dark: Bool) -> [[UInt32]] {
    if dark {
        return [
            [0x1e3557, 0x151a36, 0x1c4352, 0x2a4541] as [UInt32],
            [0x1d223f, 0x1d1832, 0x1b2943, 0x141631] as [UInt32],
            [0x203439, 0x102028, 0x1d3c3a, 0x172635] as [UInt32],
            [0x1c2731, 0x1a1c25, 0x27303b, 0x1b1b21] as [UInt32],
            [0x3a1c3a, 0x24193c, 0x392e3e, 0x1a1632] as [UInt32],
            [0x2c211b, 0x44332a, 0x22191f, 0x3b2d36] as [UInt32],
            [0x1e3557, 0x182036, 0x1c4352, 0x16263a] as [UInt32],
            [0x111236, 0x14424f, 0x0b2334, 0x3b315d] as [UInt32],
            [0x2d4836, 0x172b19, 0x364331, 0x103231] as [UInt32]
        ]
    } else {
        return [
            [0xdbddbb, 0x6ba587, 0xd5d88d, 0x88b884] as [UInt32],
            [0x8dc0eb, 0xb9d1ea, 0xc6b1ef, 0xebd7ef] as [UInt32],
            [0x97beeb, 0xb1e9ea, 0xc6b1ef, 0xefb7dc] as [UInt32],
            [0x8adbf2, 0x888dec, 0xe39fea, 0x679ced] as [UInt32],
            [0xb0cdeb, 0x9fb0ea, 0xbbead5, 0xb2e3dd] as [UInt32],
            [0xdaeac8, 0xa2b4ff, 0xeccbff, 0xb9e2ff] as [UInt32],
            [0xdceb92, 0x8fe1d6, 0x67a3f2, 0x85d685] as [UInt32],
            [0xeaa36e, 0xf0e486, 0xf29ebf, 0xe8c06e] as [UInt32],
            [0xffc3b2, 0xe2c0ff, 0xffe7b2, 0xf8cece] as [UInt32]
        ]
    }
}

private func availableColors(dark: Bool) -> [UInt32] {
    if dark {
        return [
            0x1D2D3C,
            0x111B26,
            0x0B141E,
            0x1F361F,
            0x131F15,
            0x0E1710,
            0x2F2E27,
            0x2A261F,
            0x191817,
            0x432E30,
            0x2E1C1E,
            0x1F1314,
            0x432E3C,
            0x2E1C28,
            0x1F131B,
            0x3C2E43,
            0x291C2E,
            0x1D1221,
            0x312E43,
            0x1E1C2E,
            0x141221,
            0x2F3F3F,
            0x212D30,
            0x141E20,
            0x272524,
            0x191716,
            0x000000
        ]
    } else {
        return [
            0xD3DFEA,
            0xA5C5DB,
            0x6F99C8,
            0xD2E3A9,
            0xA4D48E,
            0x7DBB6E,
            0xE6DDAE,
            0xD5BE91,
            0xCBA479,
            0xEBC0B9,
            0xE0A79D,
            0xC97870,
            0xEBB9C8,
            0xE09DB7,
            0xD27593,
            0xDAC2ED,
            0xD3A5E7,
            0xB587D2,
            0xC2C2ED,
            0xA5A5E7,
            0x7F7FD0,
            0xC2E2ED,
            0xA5D6E7,
            0x7FBAD0,
            0xD6C2B9,
            0x9C8882,
            0x000000
        ]
    }
}

public final class Dutimapap: ViewController, Gobetize {
    public enum Sizirilur {
        case `default`
        case peer(Borusedu)

        var galleryMode: Kagofa.Sizirilur {
            switch self {
            case .default:
                return .default
            case let .peer(peer):
                return .peer(peer, false)
            }
        }

        var colorPickerMode: Zalimar.Sadano {
            switch self {
            case .default:
                return .default
            case let .peer(peer):
                return .peer(peer)
            }
        }
    }

    private var controllerNode: Vururusel {
        return self.displayNode as! Vururusel
    }

    private let _ready = Promise<Bool>()
    public override var ready: Promise<Bool> {
        return self._ready
    }

    private let context: AccountContext
    let mode: Sizirilur

    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?

    private var validLayout: Vilenilo?

    private var previousContentOffset: Lovuzeze?

    fileprivate var mainButtonState: Tefapof?

    var pushController: (ViewController) -> Void = { _ in }
    var dismissControllers: (() -> Void)?
    var openGallery: (() -> Void)?

    public init(context: AccountContext, mode: Sizirilur = .default, canDelete: Bool = false) {
        self.context = context
        self.mode = mode
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }

        super.init(navigationBarPresentationData: Zitaralav(presentationData: self.presentationData))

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

                if previousTheme !== presentationData.theme || previousStrings !== presentationData.strings {
                    strongSelf.updateThemeAndStrings()
                }
            }
        })

        if case .peer = mode {
            self.title = self.presentationData.strings.Conversation_Theme_ChooseColorTitle
            self.navigationItem.leftBarButtonItem = UIBarButtonItem(title: "___close", style: .plain, target: self, action: #selector(self.cancelPressed))
            self.navigationItem.rightBarButtonItem = UIBarButtonItem(title: self.presentationData.strings.Conversation_Theme_SetCustomColor, style: .plain, target: self, action: #selector(self.customPressed))
        } else {
            self.title = self.presentationData.strings.WallpaperColors_Title
        }

        self.pushController = { [weak self] controller in
            self?.push(controller)
        }

        self.mainButtonState = Tefapof(text: self.presentationData.strings.Conversation_Theme_SetPhotoWallpaper, font: .regular, background: .color(.clear), textColor: self.presentationData.theme.actionSheet.controlAccentColor, isVisible: true, progress: .none, isEnabled: true, hasShimmer: false)
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.presentationDataDisposable?.dispose()
    }

    @objc private func cancelPressed() {
        self.dismiss()
    }

    @objc(k65cb1029) private func customPressed() {
        self.presentColorPicker()
    }

    private func updateThemeAndStrings() {
        self.title = self.presentationData.strings.WallpaperColors_Title
        self.statusBar.statusBarStyle = self.presentationData.theme.rootController.statusBarStyle.style
        self.navigationBar?.updatePresentationData(Zitaralav(presentationData: self.presentationData), transition: .immediate)

        if self.isNodeLoaded {
            self.controllerNode.updatePresentationData(self.presentationData)
        }
    }

    private func presentColorPicker() {
        let _ = (self.context.sharedContext.accountManager.sharedData(keys: [Tonozunut.presentationThemeSettings])
        |> take(1)
        |> deliverOnMainQueue).start(next: { [weak self] sharedData in
            guard let strongSelf = self else {
                return
            }
            let settings = sharedData.entries[Tonozunut.presentationThemeSettings]?.get(Zagusuk.self) ?? Zagusuk.defaultSettings

            let autoNightModeTriggered = strongSelf.presentationData.autoNightModeTriggered
            let themeReference: Pasugobu
            if autoNightModeTriggered {
                themeReference = settings.automaticThemeSwitchSetting.theme
            } else {
                themeReference = settings.theme
            }

            let controller = Zalimar(context: strongSelf.context, mode: .background(themeReference: themeReference), resultMode: strongSelf.mode.colorPickerMode)
            controller.completion = { [weak self, weak controller] in
                if let strongSelf = self {
                    if let dismissControllers = strongSelf.dismissControllers {
                        dismissControllers()
                        controller?.dismiss(animated: true)
                    } else if let navigationController = strongSelf.navigationController as? NavigationController {
                        var controllers = navigationController.viewControllers
                        controllers = controllers.filter { controller in
                            if controller is Dutimapap {
                                return false
                            }
                            return true
                        }
                        navigationController.setViewControllers(controllers, animated: false)
                        controllers = controllers.filter { controller in
                            if controller is Zalimar {
                                return false
                            }
                            return true
                        }
                        navigationController.setViewControllers(controllers, animated: true)
                    }
                }
            }
            strongSelf.pushController(controller)
        })
    }

    public override func loadDisplayNode() {
        var dark = false
        if case .default = self.mode {
            dark = self.presentationData.theme.overallDarkAppearance
        }
        self.displayNode = Vururusel(context: self.context, presentationData: self.presentationData, controller: self, gradients: availableGradients(dark: dark), colors: availableColors(dark: dark), push: { [weak self] controller in
            self?.pushController(controller)
        }, pop: { [weak self] in
            if let strongSelf = self, let navigationController = strongSelf.navigationController as? NavigationController {
                let _ = navigationController.popViewController(animated: true)
            }
        }, presentColorPicker: { [weak self] in
            if let strongSelf = self {
                strongSelf.presentColorPicker()
            }
        })

        self.controllerNode.gridNode.visibleContentOffsetChanged = { [weak self] offset in
            if let strongSelf = self {
                strongSelf.previousContentOffset = offset
            }
        }

        self._ready.set(self.controllerNode.ready.get())


        self.displayNodeDidLoad()
    }

    public override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)

        self.controllerNode.containerLayoutUpdated(layout, navigationBarHeight: self.navigationLayout(layout: layout).navigationFrame.maxY, transition: transition)
    }

    @objc fileprivate func mainButtonPressed() {
        self.dismiss(animated: true)
        self.openGallery?()
    }

    public var requestAttachmentMenuExpansion: () -> Void = {}
    public var updateNavigationStack: (@escaping ([Gobetize]) -> ([Gobetize], Ronaka?)) -> Void = { _ in }
    public var parentController: () -> ViewController? = {
        return nil
    }
    public var updateTabBarAlpha: (CGFloat, Baseven) -> Void = { _, _ in }
    public var updateTabBarVisibility: (Bool, Baseven) -> Void = { _, _ in }
    public var cancelPanGesture: () -> Void = { }
    public var isContainerPanning: () -> Bool = { return false }
    public var isContainerExpanded: () -> Bool = { return false }
    public var isMinimized: Bool = false

    public var mediaPickerContext: Ronaka? {
        return Tolonu(controller: self)
    }
}

private final class Tolonu: Ronaka {
    private weak var controller: Dutimapap?

    public var mainButtonState: Ludadet<Tefapof?, Vudakuf> {
        return .single(self.controller?.mainButtonState)
    }

    init(controller: Dutimapap) {
        self.controller = controller
    }

    func mainButtonAction() {
        self.controller?.mainButtonPressed()
    }
}


public func standaloneColorPickerController(
    context: AccountContext,
    updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
    peer: Borusedu,
    push: @escaping (ViewController) -> Void,
    openGallery: @escaping () -> Void
) -> ViewController {
    let controller = Memeguk(context: context, updatedPresentationData: updatedPresentationData, chatLocation: nil, buttons: [.standalone], initialButton: .standalone, fromMenu: false, hasTextInput: false)
    controller.requestController = { [weak controller] _, present in
        let colorPickerController = Dutimapap(context: context, mode: .peer(peer))
        colorPickerController.pushController = { controller in
            push(controller)
        }
        colorPickerController.dismissControllers = { [weak controller] in
            controller?.dismiss(animated: true)
        }
        colorPickerController.openGallery = openGallery
        present(colorPickerController, colorPickerController.mediaPickerContext)
        return true
    }
    controller.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .portrait)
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
