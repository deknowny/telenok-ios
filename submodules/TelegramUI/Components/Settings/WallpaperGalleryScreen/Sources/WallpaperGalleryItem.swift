import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import TlkPrefs
import Tatufin
import Ramakolag
import TlkAccountHub
import Remeze
import Tatene
import Savavira
import Zipatela
import Nopile
import AppBundle
import Vivuzo
import Repeliv
import Sudased
import Tasemeka
import Gitatodin
import Vomabi

struct Maloti {
    let colorPreview: Bool
    let isColorsList: Bool
    let patternEnabled: Bool
    let toolbarHeight: CGFloat
    let toolbarDoneButtonType: Risisi
    let toolbarRequiredLevel: Int?
    
    init(colorPreview: Bool = false, isColorsList: Bool = false, patternEnabled: Bool = false, toolbarHeight: CGFloat = 66.0, toolbarDoneButtonType: Risisi = .set, toolbarRequiredLevel: Int? = nil) {
        self.colorPreview = colorPreview
        self.isColorsList = isColorsList
        self.patternEnabled = patternEnabled
        self.toolbarHeight = toolbarHeight
        self.toolbarDoneButtonType = toolbarDoneButtonType
        self.toolbarRequiredLevel = toolbarRequiredLevel
    }
}

class Kekari: Manofag {
    var id: AnyHashable {
        return self.index
    }
    
    let index: Int
    
    let context: AccountContext
    let entry: Sivetoval
    let arguments: Maloti
    let source: Sizugom
    let mode: Kagofa.Sizirilur
    let interaction: Reditol
    
    init(context: AccountContext, index: Int, entry: Sivetoval, arguments: Maloti, source: Sizugom, mode: Kagofa.Sizirilur, interaction: Reditol) {
        self.context = context
        self.index = index
        self.entry = entry
        self.arguments = arguments
        self.source = source
        self.mode = mode
        self.interaction = interaction
    }
    
    func node(synchronous: Bool) -> Lifuse {
        let node = Pogalave(context: self.context)
        node.setEntry(self.entry, arguments: self.arguments, source: self.source, mode: self.mode, interaction: self.interaction)
        return node
    }
    
    func updateNode(node: Lifuse, synchronous: Bool) {
        if let node = node as? Pogalave {
            node.setEntry(self.entry, arguments: self.arguments, source: self.source, mode: self.mode, interaction: self.interaction)
        }
    }
    
    func thumbnailItem() -> (Int64, Fuvaren)? {
        return nil
    }
}

private let progressDiameter: CGFloat = 50.0
private let motionAmount: CGFloat = 32.0

private func reference(for resource: Zobanuvel, media: EngineRawMedia, message: EngineRawMessage?, slug: String?) -> Gizelok {
    if let message = message {
        return .media(media: .message(message: MessageReference(message), media: media), resource: resource)
    }
    return .wallpaper(wallpaper: slug.flatMap(Kafefal.slug), resource: resource)
}

final class Pogalave: Lifuse {
    private let context: AccountContext
    private var presentationData: Gasutu
    
    var entry: Sivetoval?
    var source: Sizugom?
    var mode: Kagofa.Sizirilur?
    private var colorPreview: Bool = false
    private var contentSize: CGSize?
    private var arguments = Maloti()
    private var interaction: Reditol?
    
    let wrapperNode: TKDisplayNode
    let imageNode: Napesuz
    private let temporaryImageNode: TKImageNode
    let nativeNode: WallpaperBackgroundNode
    let brightnessNode: TKDisplayNode
    private let statusNode: RadialStatusNode
    private let blurredNode: Gunulov
    let cropNode: Fasazo
    
    private let topButtons: Giludokuf<Empty>
    private let sideColumnCloseButton = Giludokuf<Empty>()
    private var topCanShare = false
    private var topCanSwitchTheme = false
    private var topCanEdit = false
    private var controlsGlassIsDark = true
    
    private let buttonsContainerNode: Fimedel
    private let blurButtonNode: Dasuma
    private let motionButtonNode: Dasuma
    private let patternButtonNode: Dasuma
    private let colorsButtonNode: Dasuma
    private let playButtonNode: Komipi
    private let sliderNode: Fovoged
    private let toolbarNode: Pinano
    private var toolbarDoneEnabled = true
    
    private let messagesContainerNode: TKDisplayNode
    private var messageNodes: [ListViewItemNode]?
    private var validMessages: [String]?
    
    private let serviceBackgroundNode: Gogalug
    
    fileprivate let _ready = Promise<Void>()
    private let fetchDisposable = Kuzapedu()
    private let statusDisposable = Kuzapedu()
    private let colorDisposable = Kuzapedu()
    
    let subtitle = Promise<String?>(nil)
    let status = Promise<Pibapit.Dasobifed>(.Local)
    let actionButton = Promise<UIBarButtonItem?>(nil)
    var action: (() -> Void)?
    var requestPatternPanel: ((Bool, Berubiga) -> Void)?
    var toggleColorsPanel: (([UIColor]?) -> Void)?
    var requestRotateGradient: ((Int32) -> Void)?
    
    private var validLayout: (Vilenilo, CGFloat)?
    private var validToolbarLayout: (Vilenilo, CGFloat)?
    private var validOffset: CGFloat?

    private var initialWallpaper: Berubiga?

    private let playButtonPlayImage: UIImage?
    private let playButtonRotateImage: UIImage?

    private var isReadyDisposable: Zinetu?
    
    private var isDarkAppearance: Bool = false
    private var didChangeAppearance: Bool = false
    private var darkAppearanceIntensity: CGFloat = 0.8
    
    init(context: AccountContext) {
        self.context = context
        self.presentationData = context.sharedContext.currentPresentationData.with { $0 }
        
        self.isDarkAppearance = self.presentationData.theme.overallDarkAppearance
        
        self.wrapperNode = TKDisplayNode()
        self.imageNode = Napesuz()
        self.imageNode.contentAnimations = .subsequentUpdates
        self.temporaryImageNode = TKImageNode()
        self.temporaryImageNode.isUserInteractionEnabled = false
        self.nativeNode = createWallpaperBackgroundNode(context: context, forChatDisplay: false)
        self.cropNode = Fasazo()
        self.statusNode = RadialStatusNode(backgroundNodeColor: UIColor(white: 0.0, alpha: 0.6))
        self.statusNode.frame = CGRect(x: 0.0, y: 0.0, width: progressDiameter, height: progressDiameter)
        self.statusNode.isUserInteractionEnabled = false
        
        self.blurredNode = Gunulov()
        self.brightnessNode = TKDisplayNode()
        self.brightnessNode.alpha = 0.0
        
        self.messagesContainerNode = TKDisplayNode()
        self.messagesContainerNode.transform = CATransform3DMakeScale(1.0, -1.0, 1.0)
        self.messagesContainerNode.isUserInteractionEnabled = false
        
        self.topButtons = Giludokuf<Empty>()
        self.buttonsContainerNode = Fimedel()
        self.blurButtonNode = Dasuma(title: self.presentationData.strings.WallpaperPreview_Blurred, value: .check(false))
        self.blurButtonNode.setEnabled(false)
        self.motionButtonNode = Dasuma(title: self.presentationData.strings.WallpaperPreview_Motion, value: .check(false))
        self.motionButtonNode.setEnabled(false)
        self.patternButtonNode = Dasuma(title: self.presentationData.strings.WallpaperPreview_Pattern, value: .check(false))
        self.patternButtonNode.setEnabled(false)
        
        self.serviceBackgroundNode = Gogalug(color: UIColor(rgb: 0x333333, alpha: 0.35))
        
        var sliderValueChangedImpl: ((CGFloat) -> Void)?
        self.sliderNode = Fovoged(minValue: 0.0, maxValue: 1.0, value: 0.7, valueChanged: { value, _ in
            sliderValueChangedImpl?(value)
        })

        self.colorsButtonNode = Dasuma(title: self.presentationData.strings.WallpaperPreview_WallpaperColors, value: .colors(false, [.clear]))
        self.toolbarNode = Pinano(theme: self.presentationData.theme, strings: self.presentationData.strings)

        self.playButtonPlayImage = generateImage(CGSize(width: 48.0, height: 48.0), rotatedContext: { size, context in
            context.clear(CGRect(origin: CGPoint(), size: size))
            context.setFillColor(UIColor.white.cgColor)

            let diameter = size.width

            let factor = diameter / 50.0

            let size = CGSize(width: 15.0, height: 18.0)
            context.translateBy(x: (diameter - size.width) / 2.0 + 1.5, y: (diameter - size.height) / 2.0)
            if (diameter < 40.0) {
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.scaleBy(x: factor, y: factor)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
            }
            let _ = try? drawSvgPath(context, path: TlkDrawBlobs.b5882a3076588)
            context.fillPath()
            if (diameter < 40.0) {
                context.translateBy(x: size.width / 2.0, y: size.height / 2.0)
                context.scaleBy(x: 1.0 / 0.8, y: 1.0 / 0.8)
                context.translateBy(x: -size.width / 2.0, y: -size.height / 2.0)
            }
            context.translateBy(x: -(diameter - size.width) / 2.0 - 1.5, y: -(diameter - size.height) / 2.0)
        })

        self.playButtonRotateImage = generateTintedImage(image: UIImage(bundleImageName: "Settings/bpj3uzgssheqzqei6te4s3thrx3giokx"), color: .white)

        self.playButtonNode = Komipi(content: .icon(image: self.playButtonPlayImage, size: CGSize(width: 48.0, height: 48.0)), dark: true)
        
        super.init()
        
        self.clipsToBounds = true
        self.backgroundColor = .black
        
        self.imageNode.imageUpdated = { [weak self] image in
            if image != nil {
                self?._ready.set(.single(Void()))
            }
        }
        self.isReadyDisposable = (self.nativeNode.isReady
        |> filter { $0 }
        |> take(1)
        |> deliverOnMainQueue).start(next: { [weak self] _ in
            self?._ready.set(.single(Void()))
        })
        
        self.imageNode.view.contentMode = .scaleAspectFill
        self.imageNode.clipsToBounds = true
        
        self.addSubnode(self.wrapperNode)
        self.addSubnode(self.temporaryImageNode)
        //self.addSubnode(self.statusNode)
        self.addSubnode(self.serviceBackgroundNode)
        self.addSubnode(self.messagesContainerNode)
        self.addSubnode(self.buttonsContainerNode)
        
        self.buttonsContainerNode.addSubnode(self.blurButtonNode)
        self.buttonsContainerNode.addSubnode(self.motionButtonNode)
        self.buttonsContainerNode.addSubnode(self.patternButtonNode)
        self.buttonsContainerNode.addSubnode(self.colorsButtonNode)
        self.buttonsContainerNode.addSubnode(self.playButtonNode)
        self.buttonsContainerNode.addSubnode(self.sliderNode)
        self.buttonsContainerNode.addSubnode(self.toolbarNode)
        
        self.imageNode.addSubnode(self.brightnessNode)
        
        self.blurButtonNode.addTarget(self, action: #selector(self.toggleBlur), forControlEvents: .touchUpInside)
        self.motionButtonNode.addTarget(self, action: #selector(self.toggleMotion), forControlEvents: .touchUpInside)
        self.patternButtonNode.addTarget(self, action: #selector(self.togglePattern), forControlEvents: .touchUpInside)
        self.colorsButtonNode.addTarget(self, action: #selector(self.toggleColors), forControlEvents: .touchUpInside)
        self.playButtonNode.addTarget(self, action: #selector(self.togglePlay), forControlEvents: .touchUpInside)
        
        sliderValueChangedImpl = { [weak self] value in
            if let self {
                self.updateIntensity(transition: .immediate)
            }
        }
    }
    
    deinit {
        self.fetchDisposable.dispose()
        self.statusDisposable.dispose()
        self.colorDisposable.dispose()
        self.isReadyDisposable?.dispose()
    }
    
    var cropRect: CGRect? {
        guard let entry = self.entry else {
            return nil
        }
        switch entry {
            case .asset, .contextResult:
                return self.cropNode.cropRect
            default:
                return nil
        }
    }
    
    var editedCropRect: CGRect? {
        guard let cropRect = self.cropRect, let contentSize = self.contentSize else {
            return nil
        }
        if let editedFullSizeImage = self.editedFullSizeImage {
            let scale = editedFullSizeImage.size.height / contentSize.height
            return CGRect(origin: CGPoint(x: cropRect.minX * scale, y: cropRect.minY * scale), size: CGSize(width: cropRect.width * scale, height: cropRect.height * scale))
        } else {
            return cropRect
        }
    }
    
    var brightness: CGFloat? {
        guard let entry = self.entry else {
            return nil
        }
        switch entry {
        case .asset, .contextResult:
            return 1.0 - self.sliderNode.value
        default:
            return nil
        }
    }
    
    override func ready() -> Ludadet<Void, Vudakuf> {
        return self._ready.get()
    }
    
    @objc private func actionPressed() {
        self.action?()
    }
    
    private func switchTheme() {
        if let messageNodes = self.messageNodes {
            for messageNode in messageNodes.prefix(2) {
                if let snapshotView = messageNode.view.snapshotContentTree(keepPortals: true) {
                    messageNode.view.addSubview(snapshotView)
                    snapshotView.frame = messageNode.bounds
                    snapshotView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.35, removeOnCompletion: false, completion: { [weak snapshotView] _ in
                        snapshotView?.removeFromSuperview()
                    })
                }
            }
        }
        let themeSettings = self.context.sharedContext.accountManager.sharedData(keys: [Tonozunut.presentationThemeSettings])
        |> map { sharedData -> Zagusuk in
            let themeSettings: Zagusuk
            if let current = sharedData.entries[Tonozunut.presentationThemeSettings]?.get(Zagusuk.self) {
                themeSettings = current
            } else {
                themeSettings = Zagusuk.defaultSettings
            }
            return themeSettings
        }
        
        let _ = (themeSettings
        |> take(1)
        |> deliverOnMainQueue).start(next: { [weak self] themeSettings in
            guard let strongSelf = self else {
                return
            }
            var presentationData = strongSelf.presentationData
            
            let lightTheme: Totetudes
            let lightWallpaper: Berubiga
            
            let darkTheme: Totetudes
            let darkWallpaper: Berubiga
            
            if !strongSelf.isDarkAppearance {
                darkTheme = presentationData.theme
                darkWallpaper = presentationData.chatWallpaper
                
                var currentColors = themeSettings.themeSpecificAccentColors[themeSettings.theme.index]
                if let colors = currentColors, colors.baseColor == .theme {
                    currentColors = nil
                }
                
                let themeSpecificWallpaper = (themeSettings.themeSpecificChatWallpapers[coloredThemeIndex(reference: themeSettings.theme, accentColor: currentColors)] ?? themeSettings.themeSpecificChatWallpapers[themeSettings.theme.index])
                
                if let themeSpecificWallpaper = themeSpecificWallpaper {
                    lightWallpaper = themeSpecificWallpaper
                } else {
                    let theme = makePresentationTheme(mediaBox: strongSelf.context.sharedContext.accountManager.mediaBox, themeReference: themeSettings.theme, accentColor: currentColors?.color, bubbleColors: currentColors?.customBubbleColors ?? [], wallpaper: currentColors?.wallpaper, baseColor: currentColors?.baseColor, preview: true) ?? defaultPresentationTheme
                    lightWallpaper = theme.chat.defaultWallpaper
                }
                
                var preferredBaseTheme: Nisulanu?
                if let baseTheme = themeSettings.themePreferredBaseTheme[themeSettings.theme.index], [.classic, .day].contains(baseTheme) {
                    preferredBaseTheme = baseTheme
                }
                
                lightTheme = makePresentationTheme(mediaBox: strongSelf.context.sharedContext.accountManager.mediaBox, themeReference: themeSettings.theme, baseTheme: preferredBaseTheme, accentColor: currentColors?.color, bubbleColors: currentColors?.customBubbleColors ?? [], wallpaper: currentColors?.wallpaper, baseColor: currentColors?.baseColor, serviceBackgroundColor: defaultServiceBackgroundColor) ?? defaultPresentationTheme
            } else {
                lightTheme = presentationData.theme
                lightWallpaper = presentationData.chatWallpaper
                
                let automaticTheme = themeSettings.automaticThemeSwitchSetting.theme
                let effectiveColors = themeSettings.themeSpecificAccentColors[automaticTheme.index]
                let themeSpecificWallpaper = (themeSettings.themeSpecificChatWallpapers[coloredThemeIndex(reference: automaticTheme, accentColor: effectiveColors)] ?? themeSettings.themeSpecificChatWallpapers[automaticTheme.index])
                
                var preferredBaseTheme: Nisulanu?
                if let baseTheme = themeSettings.themePreferredBaseTheme[automaticTheme.index], [.night, .tinted].contains(baseTheme) {
                    preferredBaseTheme = baseTheme
                } else {
                    preferredBaseTheme = .night
                }
                
                darkTheme = makePresentationTheme(mediaBox: strongSelf.context.sharedContext.accountManager.mediaBox, themeReference: automaticTheme, baseTheme: preferredBaseTheme, accentColor: effectiveColors?.color, bubbleColors: effectiveColors?.customBubbleColors ?? [], wallpaper: effectiveColors?.wallpaper, baseColor: effectiveColors?.baseColor, serviceBackgroundColor: defaultServiceBackgroundColor) ?? fallbackPresentationTheme(autoNightModeTriggered: true, serviceBackgroundColor: defaultServiceBackgroundColor)
                
                if let themeSpecificWallpaper = themeSpecificWallpaper {
                    darkWallpaper = themeSpecificWallpaper
                } else {
                    switch lightWallpaper {
                        case .builtin, .color, .gradient:
                            darkWallpaper = darkTheme.chat.defaultWallpaper
                        case .file:
                            if lightWallpaper.isPattern {
                                darkWallpaper = darkTheme.chat.defaultWallpaper
                            } else {
                                darkWallpaper = lightWallpaper
                            }
                        default:
                            darkWallpaper = lightWallpaper
                    }
                }
            }
            
            if strongSelf.isDarkAppearance {
                darkTheme.forceSync = true
                Tafomefe.mainQueue().after(1.0, {
                    darkTheme.forceSync = false
                })
                presentationData = presentationData.withUpdated(theme: darkTheme).withUpdated(chatWallpaper: darkWallpaper)
            } else {
                lightTheme.forceSync = true
                Tafomefe.mainQueue().after(1.0, {
                    lightTheme.forceSync = false
                })
                presentationData = presentationData.withUpdated(theme: lightTheme).withUpdated(chatWallpaper: lightWallpaper)
            }
            
            strongSelf.presentationData = presentationData
            
            if let (layout, _) = strongSelf.validLayout {
                strongSelf.updateMessagesLayout(layout: layout, offset: CGPoint(), transition: .animated(duration: 0.3, curve: .easeInOut))
            }
        })
    }
    
    @objc(k15d91bb9) private func dayNightPressed() {
        self.isDarkAppearance = !self.isDarkAppearance
                
        if let layout = self.validLayout?.0 {
            let offset = CGPoint(x: self.validOffset ?? 0.0, y: 0.0)
            let transition: Baseven = .animated(duration: 0.4, curve: .spring)
            self.updateButtonsLayout(layout: layout, offset: offset, transition: transition)
            self.updateMessagesLayout(layout: layout, offset: offset, transition: transition)
            
            if !self.didChangeAppearance {
                self.didChangeAppearance = true
                self.animateIntensityChange(delay: 0.15)
            } else {
                self.updateIntensity(transition: .animated(duration: 0.3, curve: .easeInOut))
            }
        }
        
        self.switchTheme()
    }
    
    @objc(k88ddf79a) private func editPressed() {
        guard let image = self.imageNode.image, case let .asset(asset) = self.entry else {
            return
        }
        let originalImage = self.originalImage ?? image
        guard let cropRect = self.cropRect else {
            return
        }
        self.interaction?.editMedia(asset, originalImage, cropRect, self.currentAdjustments, self.cropNode.view, { [weak self] result, adjustments in
            guard let self else {
                return
            }
            self.originalImage = originalImage
            self.editedImage = result
            self.currentAdjustments = adjustments
            
            self.imageNode.setSignal(.single({ arguments in
                let context = DrawingContext(size: arguments.drawingSize, opaque: false)
                context?.withFlippedContext({ context in
                    let image = result ?? originalImage
                    if let cgImage = image.cgImage {
                        context.draw(cgImage, in: CGRect(origin: .zero, size: arguments.drawingSize))
                    }
                })
                return context
            }))

            Tafomefe.mainQueue().after(0.1) { [weak self] in
                guard let self else {
                    return
                }

                self.brightnessNode.isHidden = false
                self.temporaryImageNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, delay: 0.2, removeOnCompletion: false, completion: { [weak self] _ in
                    self?.temporaryImageNode.image = nil
                    self?.temporaryImageNode.layer.removeAllAnimations()
                })
            }
        }, { [weak self] image in
            guard let self else {
                return
            }
            self.editedFullSizeImage = image
            
            self.temporaryImageNode.frame = self.imageNode.view.convert(self.imageNode.bounds, to: self.view)
            self.temporaryImageNode.image = image ?? originalImage
            
            if self.cropNode.isHidden {
                self.temporaryImageNode.alpha = 0.0
            }
        })
        
        self.beginTransitionToEditor()
    }
    
    private var originalImage: UIImage?
    public private(set) var editedImage: UIImage?
    public private(set) var editedFullSizeImage: UIImage?
    private var currentAdjustments: Any?
    
    func beginTransitionToEditor() {
        self.cropNode.isHidden = true
        
        let transition: Baseven = .animated(duration: 0.3, curve: .easeInOut)
        transition.updateAlpha(node: self.messagesContainerNode, alpha: 0.0)
        transition.updateAlpha(node: self.buttonsContainerNode, alpha: 0.0)
        transition.updateAlpha(node: self.serviceBackgroundNode, alpha: 0.0)
        
        self.interaction?.beginTransitionToEditor()
    }
    
    func beginTransitionFromEditor(saving: Bool) {
        if saving {
            self.brightnessNode.isHidden = true
        }
        let transition: Baseven = .animated(duration: 0.3, curve: .easeInOut)
        transition.updateAlpha(node: self.messagesContainerNode, alpha: 1.0)
        transition.updateAlpha(node: self.buttonsContainerNode, alpha: 1.0)
        transition.updateAlpha(node: self.serviceBackgroundNode, alpha: 1.0)
    }
    
    func finishTransitionFromEditor() {
        self.cropNode.isHidden = false
        self.temporaryImageNode.alpha = 1.0
    }
    
    private func animateIntensityChange(delay: Double) {
        let targetValue: CGFloat = self.sliderNode.value
        self.sliderNode.internalUpdateLayout(size: self.sliderNode.frame.size, value: 1.0)
        self.sliderNode.ignoreUpdates = true
        Tafomefe.mainQueue().after(delay, {
            self.brightnessNode.backgroundColor = UIColor(rgb: 0x000000)
            
            self.sliderNode.ignoreUpdates = false
            let transition: Baseven = .animated(duration: 0.35, curve: .easeInOut)
            self.sliderNode.animateValue(from: 1.0, to: targetValue, transition: transition)
            self.updateIntensity(transition: transition)
        })
    }
    
    private func updateIntensity(transition: Baseven) {
        let value = self.isDarkAppearance ? self.sliderNode.value : 1.0
        if value < 1.0 {
            self.brightnessNode.backgroundColor = UIColor(rgb: 0x000000)
            transition.updateAlpha(node: self.brightnessNode, alpha: 1.0 - value)
        } else {
            transition.updateAlpha(node: self.brightnessNode, alpha: 0.0)
        }
    }
    
    @objc private func cancelPressed() {
        self.dismiss()
    }
    
    func setEntry(_ entry: Sivetoval, arguments: Maloti, source: Sizugom, mode: Kagofa.Sizirilur, interaction: Reditol) {
        let previousArguments = self.arguments
        self.arguments = arguments
        self.source = source
        self.mode = mode
        self.interaction = interaction

        self.toolbarNode.doneButtonType = arguments.toolbarDoneButtonType
        self.toolbarNode.requiredLevel = arguments.toolbarRequiredLevel
        self.updateToolbarThemeAndStrings(theme: self.presentationData.theme, strings: self.presentationData.strings)
        self.toolbarNode.cancel = { [weak self] in
            if let interaction = self?.interaction {
                interaction.toolbarCancel()
            }
        }
        self.toolbarNode.done = { [weak self] forBoth in
            if let interaction = self?.interaction {
                interaction.toolbarDone(forBoth)
            }
        }
        
        if self.arguments.colorPreview != previousArguments.colorPreview {
            if self.arguments.colorPreview {
                self.imageNode.contentAnimations = []
            } else {
                self.imageNode.contentAnimations = .subsequentUpdates
            }
        }
        
        var showPreviewTooltip = false
        
        if self.entry != entry || self.arguments.colorPreview != previousArguments.colorPreview {
            self.entry = entry

            self.colorsButtonNode.colors = self.calculateGradientColors() ?? defaultBuiltinWallpaperGradientColors
            
            let imagePromise = Promise<UIImage?>()
            
            let signal: Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf>
            let fetchSignal: Ludadet<EngineFetchResourceSourceType, EngineFetchResourceError>
            let statusSignal: Ludadet<Pibapit.Dasobifed, Vudakuf>
            let subtitleSignal: Ludadet<String?, Vudakuf>
            var actionSignal: Ludadet<UIBarButtonItem?, Vudakuf> = .single(nil)
            var colorSignal: Ludadet<UIColor, Vudakuf> = serviceColor(from: imagePromise.get())
            var patternArguments: Kivefon?
            
            let displaySize: CGSize
            let contentSize: CGSize
            
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            let defaultAction = UIBarButtonItem(image: generateTintedImage(image: UIImage(bundleImageName: "Chat/Input/Accessory Panels/gnoecmy6k42fojcklmujbzhbmtimr7u4rtqgi"), color: presentationData.theme.rootController.navigationBar.accentTextColor), style: .plain, target: self, action: #selector(self.actionPressed))
            let progressAction = UIBarButtonItem(customDisplayNode: ProgressNavigationButtonNode(color: presentationData.theme.rootController.navigationBar.accentTextColor))
            
            var isBlurrable = true
            
            self.nativeNode.updateBubbleTheme(bubbleTheme: presentationData.theme, bubbleCorners: presentationData.chatBubbleCorners)

            var isColor = false
            switch entry {
            case let .wallpaper(wallpaper, _):
                Tafomefe.mainQueue().justDispatch {
                    self.nativeNode.update(wallpaper: wallpaper, animated: false)
                }

                if case let .file(file) = wallpaper, file.isPattern {
                    self.nativeNode.isHidden = false
                    self.patternButtonNode.isSelected = file.isPattern

                    if file.settings.colors.count >= 3 {
                        self.playButtonNode.setIcon(self.playButtonPlayImage)
                    } else {
                        self.playButtonNode.setIcon(self.playButtonRotateImage)
                    }
                    isColor = true
                } else if case let .gradient(gradient) = wallpaper {
                    self.nativeNode.isHidden = false
                    self.nativeNode.update(wallpaper: wallpaper, animated: false)
                    self.patternButtonNode.isSelected = false

                    if gradient.colors.count >= 3 {
                        self.playButtonNode.setIcon(self.playButtonPlayImage)
                    } else {
                        self.playButtonNode.setIcon(self.playButtonRotateImage)
                    }
                    isColor = true
                } else if case .color = wallpaper {
                    self.nativeNode.isHidden = false
                    self.nativeNode.update(wallpaper: wallpaper, animated: false)
                    self.patternButtonNode.isSelected = false
                    isColor = true
                } else {
                    self.nativeNode._internalUpdateIsSettingUpWallpaper()
                    self.nativeNode.isHidden = true
                    self.patternButtonNode.isSelected = false
                    self.playButtonNode.setIcon(self.playButtonRotateImage)
                }
                
                if let settings = wallpaper.settings {
                    if settings.blur {
                        self.blurButtonNode.setSelected(true, animated: false)
                        self.setBlurEnabled(true, animated: false)
                    }
                    if settings.motion {
                        self.motionButtonNode.setSelected(true, animated: false)
                        self.setMotionEnabled(true, animated: false)
                    }
                    if case let .file(file) = wallpaper, !file.isPattern, let intensity = file.settings.intensity {
                        self.sliderNode.value = (1.0 - CGFloat(intensity) / 100.0)
                        self.updateIntensity(transition: .immediate)
                    }
                }
            case .asset:
                self.nativeNode._internalUpdateIsSettingUpWallpaper()
                self.nativeNode.isHidden = true
                self.patternButtonNode.isSelected = false
                self.playButtonNode.setIcon(self.playButtonRotateImage)
            default:
                self.nativeNode.isHidden = true
                self.patternButtonNode.isSelected = false
                self.playButtonNode.setIcon(self.playButtonRotateImage)
            }
            
            self.patternButtonNode.backgroundNode.enableSaturation = isColor
            self.blurButtonNode.backgroundNode.enableSaturation = isColor
            self.motionButtonNode.backgroundNode.enableSaturation = isColor
            self.colorsButtonNode.backgroundNode.enableSaturation = isColor
            self.playButtonNode.enableSaturation = isColor

            let controlsGlassIsDark = self.presentationData.theme.overallDarkAppearance //!isColor
            self.controlsGlassIsDark = controlsGlassIsDark
            self.patternButtonNode.backgroundNode.isDark = controlsGlassIsDark
            self.blurButtonNode.backgroundNode.isDark = controlsGlassIsDark
            self.motionButtonNode.backgroundNode.isDark = controlsGlassIsDark
            self.colorsButtonNode.backgroundNode.isDark = controlsGlassIsDark
            self.playButtonNode.dark = controlsGlassIsDark
            self.toolbarNode.dark = controlsGlassIsDark
            self.blurButtonNode.dark = controlsGlassIsDark
            self.motionButtonNode.dark = controlsGlassIsDark
            self.patternButtonNode.dark = controlsGlassIsDark
            self.colorsButtonNode.dark = controlsGlassIsDark
            
            var canShare = false
            var canSwitchTheme = false
            var canEdit = false
            
            switch entry {
                case let .wallpaper(wallpaper, message):
                    self.initialWallpaper = wallpaper

                    switch wallpaper {
                        case .builtin, .emoticon:
                            displaySize = CGSize(width: 1308.0, height: 2688.0).fitted(CGSize(width: 1280.0, height: 1280.0)).dividedByScreenScale().integralFloor
                            contentSize = displaySize
                            signal = settingsBuiltinWallpaperImage()
                            fetchSignal = .complete()
                            statusSignal = .single(.Local)
                            subtitleSignal = .single(nil)
                            colorSignal = chatServiceBackgroundColor(wallpaper: wallpaper, mediaBox: self.context.account.postbox.mediaBox)
                            isBlurrable = false
                        case .color:
                            displaySize = CGSize(width: 1.0, height: 1.0)
                            contentSize = displaySize
                            signal = .single({ _ in nil })
                            fetchSignal = .complete()
                            statusSignal = .single(.Local)
                            subtitleSignal = .single(nil)
                            actionSignal = .single(defaultAction)
                            colorSignal = chatServiceBackgroundColor(wallpaper: wallpaper, mediaBox: self.context.account.postbox.mediaBox)
                            isBlurrable = false
                            canShare = true
                        case .gradient:
                            displaySize = CGSize(width: 1.0, height: 1.0)
                            contentSize = displaySize
                            signal = .single({ _ in nil })
                            fetchSignal = .complete()
                            statusSignal = .single(.Local)
                            subtitleSignal = .single(nil)
                            actionSignal = .single(defaultAction)
                            colorSignal = chatServiceBackgroundColor(wallpaper: wallpaper, mediaBox: self.context.account.postbox.mediaBox)
                            isBlurrable = false
                            canShare = true
                        case let .file(file):
                            let dimensions = file.file.dimensions ?? Vomigeto(width: 2000, height: 4000)
                            contentSize = dimensions.cgSize
                            displaySize = dimensions.cgSize.dividedByScreenScale().integralFloor
                            var convertedRepresentations: [Rologiz] = []
                            for representation in file.file.previewRepresentations {
                                convertedRepresentations.append(Rologiz(representation: representation, reference: reference(for: representation.resource, media: file.file, message: message, slug: file.slug)))
                            }
                            convertedRepresentations.append(Rologiz(representation: .init(dimensions: dimensions, resource: file.file.resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false), reference: reference(for: file.file.resource, media: file.file, message: message, slug: file.slug)))
                            
                            if wallpaper.isPattern {
                                var patternColors: [UIColor] = []
                                var patternColor = UIColor(rgb: 0xd6e2ee, alpha: 0.5)
                                var patternIntensity: CGFloat = 0.5
                                
                                if !file.settings.colors.isEmpty {
                                    if let intensity = file.settings.intensity {
                                        patternIntensity = CGFloat(intensity) / 100.0
                                    }
                                    patternColor = UIColor(rgb: file.settings.colors[0], alpha: patternIntensity)
                                    patternColors.append(patternColor)
                                    
                                    if file.settings.colors.count >= 2 {
                                        patternColors.append(UIColor(rgb: file.settings.colors[1], alpha: patternIntensity))
                                    }
                                }
       
                                patternArguments = Kivefon(colors: patternColors, rotation: file.settings.rotation, preview: self.arguments.colorPreview)
                                
                                self.backgroundColor = patternColor.withAlphaComponent(1.0)
                                
                                self.colorPreview = self.arguments.colorPreview

                                signal = .single({ _ in nil })

                                colorSignal = chatServiceBackgroundColor(wallpaper: wallpaper, mediaBox: self.context.account.postbox.mediaBox)
                                
                                isBlurrable = false
                            } else {
                                let fileReference: FileMediaReference
                                if let message = message {
                                    fileReference = .message(message: MessageReference(message), media: file.file)
                                } else {
                                    fileReference = .standalone(media: file.file)
                                }
                                signal = wallpaperImage(account: context.account, accountManager: context.sharedContext.accountManager, fileReference: fileReference, representations: convertedRepresentations, alwaysShowThumbnailFirst: true, autoFetchFullSize: false)
                            }
                            fetchSignal = context.engine.resources.fetch(reference: convertedRepresentations[convertedRepresentations.count - 1].reference, userLocation: .other, userContentType: .other)
                            let engine = self.context.engine
                            statusSignal = self.context.sharedContext.accountManager.resources.status(resource: Pibapit(file.file.resource))
                            |> take(1)
                            |> mapToSignal { status -> Ludadet<Pibapit.Dasobifed, Vudakuf> in
                                if case .Local = status {
                                    return .single(status)
                                } else {
                                    return engine.resources.status(resource: Pibapit(file.file.resource))
                                }
                            }
                            if let fileSize = file.file.size {
                                subtitleSignal = .single(dataSizeString(fileSize, formatting: Fezato(presentationData: self.presentationData)))
                            } else {
                                subtitleSignal = .single(nil)
                            }
                            if file.slug.isEmpty {
                                actionSignal = .single(nil)
                            } else {
                                actionSignal = .single(defaultAction)
                                canShare = true
                            }
                            colorSignal = .single(UIColor(rgb: 0x000000, alpha: 0.3))
                        case let .image(representations, _):
                            if let largestSize = largestImageRepresentation(representations) {
                                contentSize = largestSize.dimensions.cgSize
                                displaySize = largestSize.dimensions.cgSize.dividedByScreenScale().integralFloor
                                
                                let convertedRepresentations: [Rologiz] = representations.map({ Rologiz(representation: $0, reference: .wallpaper(wallpaper: nil, resource: $0.resource)) })
                                signal = wallpaperImage(account: context.account, accountManager: context.sharedContext.accountManager, representations: convertedRepresentations, alwaysShowThumbnailFirst: true, autoFetchFullSize: false)
                                
                                if let largestIndex = convertedRepresentations.firstIndex(where: { $0.representation == largestSize }) {
                                    fetchSignal = context.engine.resources.fetch(reference: convertedRepresentations[largestIndex].reference, userLocation: .other, userContentType: .other)
                                } else {
                                    fetchSignal = .complete()
                                }
                                let engine = context.engine
                                statusSignal = context.sharedContext.accountManager.resources.status(resource: Pibapit(largestSize.resource))
                                |> take(1)
                                |> mapToSignal { status -> Ludadet<Pibapit.Dasobifed, Vudakuf> in
                                    if case .Local = status {
                                        return .single(status)
                                    } else {
                                        return engine.resources.status(resource: Pibapit(largestSize.resource))
                                    }
                                }
                                if let fileSize = largestSize.resource.size {
                                    subtitleSignal = .single(dataSizeString(fileSize, formatting: Fezato(presentationData: self.presentationData)))
                                } else {
                                    subtitleSignal = .single(nil)
                                }
                                
                                actionSignal = self.context.wallpaperUploadManager!.stateSignal()
                                |> filter { state in
                                    return state.wallpaper == wallpaper
                                }
                                |> map { state in
                                    switch state {
                                        case .uploading:
                                            return progressAction
                                        case .uploaded:
                                            return defaultAction
                                        default:
                                            return nil
                                    }
                                }
                            } else {
                                displaySize = CGSize(width: 1.0, height: 1.0)
                                contentSize = displaySize
                                signal = .never()
                                fetchSignal = .complete()
                                statusSignal = .single(.Local)
                                subtitleSignal = .single(nil)
                            }
                            colorSignal = .single(UIColor(rgb: 0x000000, alpha: 0.3))
                    }
                    self.cropNode.removeFromSupernode()
                case let .asset(asset):
                    let dimensions = CGSize(width: asset.pixelWidth, height: asset.pixelHeight)
                    contentSize = dimensions
                    displaySize = dimensions.aspectFittedOrSmaller(CGSize(width: 2048.0, height: 2048.0))
                    signal = photoWallpaper(photoLibraryResource: Nidiziv(localIdentifier: asset.localIdentifier, uniqueId: Int64.random(in: Int64.min ... Int64.max)))
                    fetchSignal = .complete()
                    statusSignal = .single(.Local)
                    subtitleSignal = .single(nil)
                    colorSignal = .single(UIColor(rgb: 0x000000, alpha: 0.3))
                    self.wrapperNode.addSubnode(self.cropNode)
                    showPreviewTooltip = true
                    canSwitchTheme = true
                    canEdit = true
                case let .contextResult(result):
                    var imageDimensions: CGSize?
                    var imageResource: Zobanuvel?
                    var thumbnailDimensions: CGSize?
                    var thumbnailResource: Zobanuvel?
                    switch result {
                    case let .externalReference(externalReference):
                        if let content = externalReference.content {
                            imageResource = content.resource
                        }
                        if let thumbnail = externalReference.thumbnail {
                            thumbnailResource = thumbnail.resource
                            thumbnailDimensions = thumbnail.dimensions?.cgSize
                        }
                        if let dimensions = externalReference.content?.dimensions {
                            imageDimensions = dimensions.cgSize
                        }
                    case let .internalReference(internalReference):
                        if let image = internalReference.image {
                            if let imageRepresentation = imageRepresentationLargerThan(image.representations, size: Vomigeto(width: 1000, height: 800)) {
                                imageDimensions = imageRepresentation.dimensions.cgSize
                                imageResource = imageRepresentation.resource
                            }
                            if let thumbnailRepresentation = smallestImageRepresentation(image.representations) {
                                thumbnailDimensions = thumbnailRepresentation.dimensions.cgSize
                                thumbnailResource = thumbnailRepresentation.resource
                            }
                        }
                    }
                    
                    if let imageResource = imageResource, let imageDimensions = imageDimensions {
                        contentSize = imageDimensions
                        displaySize = imageDimensions.aspectFittedOrSmaller(CGSize(width: 2048.0, height: 2048.0))
                        
                        var representations: [Vorolasak] = []
                        if let thumbnailResource = thumbnailResource, let thumbnailDimensions = thumbnailDimensions {
                            representations.append(Vorolasak(dimensions: Vomigeto(thumbnailDimensions), resource: thumbnailResource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
                        }
                        representations.append(Vorolasak(dimensions: Vomigeto(imageDimensions), resource: imageResource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false))
                        let tmpImage = Pelagif(imageId: Tufesofu.Id(namespace: 0, id: 0), representations: representations, immediateThumbnailData: nil, reference: nil, partialReference: nil, flags: [])
                        
                        signal = chatMessagePhoto(postbox: context.account.postbox, userLocation: .other, photoReference: .standalone(media: tmpImage))
                        fetchSignal = context.engine.resources.fetch(reference: .media(media: .standalone(media: tmpImage), resource: imageResource), userLocation: .other, userContentType: .other)
                        statusSignal = context.engine.resources.status(resource: Pibapit(imageResource))
                    } else {
                        displaySize = CGSize(width: 1.0, height: 1.0)
                        contentSize = displaySize
                        signal = .never()
                        fetchSignal = .complete()
                        statusSignal = .single(.Local)
                    }
                    colorSignal = .single(UIColor(rgb: 0x000000, alpha: 0.3))
                    subtitleSignal = .single(nil)
                    self.wrapperNode.addSubnode(self.cropNode)
                    showPreviewTooltip = true
                    canSwitchTheme = true
            }
            self.contentSize = contentSize
            
            if case .wallpaper = source {
                canSwitchTheme = true
            } else if case let .list(_, _, type) = source, case .colors = type {
                canSwitchTheme = true
            }
            
            self.topCanSwitchTheme = canSwitchTheme
            self.topCanShare = canShare
            self.topCanEdit = canEdit
            
            if self.cropNode.supernode == nil {
                self.imageNode.contentMode = .scaleAspectFill
                self.wrapperNode.addSubnode(self.imageNode)
                self.wrapperNode.addSubnode(self.nativeNode)
            } else {
                self.wrapperNode.insertSubnode(self.nativeNode, at: 0)
                self.imageNode.contentMode = .scaleToFill
            }
            
            self.imageNode.setSignal(signal, dispatchOnDisplayLink: false)
            self.imageNode.asyncLayout()(Gusuzuli(corners: Fuliki(), imageSize: displaySize, boundingSize: displaySize, intrinsicInsets: UIEdgeInsets(), custom: patternArguments))()
            self.imageNode.imageUpdated = { [weak self] image in
                if let strongSelf = self {
                    if image != nil {
                        strongSelf._ready.set(.single(Void()))
                    }
                    var image = isBlurrable ? image : nil
                    if let imageToScale = image {
                        let actualSize = CGSize(width: imageToScale.size.width * imageToScale.scale, height: imageToScale.size.height * imageToScale.scale)
                        if actualSize.width > 960.0 || actualSize.height > 960.0 {
                            image = wallpaperScaleImageToPixelSize(imageToScale, actualSize.fitted(CGSize(width: 960.0, height: 960.0)))
                        }
                    }
                    strongSelf.blurredNode.image = image
                    imagePromise.set(.single(image))
                    
                    if case .asset = entry, let image, let data = image.jpegData(compressionQuality: 0.5) {
                        let resource = Noduvudu(fileId: Int64.random(in: Int64.min ... Int64.max))
                        strongSelf.context.sharedContext.accountManager.resources.storeResourceData(id: Pibapit.Id(resource.id), data: data, synchronous: true)
                        
                        let wallpaper: Berubiga = .image([Vorolasak(dimensions: Vomigeto(image.size), resource: resource, progressiveSizes: [], immediateThumbnailData: nil, hasVideo: false, isPersonal: false)], Dasunopop())
                        strongSelf.nativeNode.update(wallpaper: wallpaper, animated: false)
                    }
                }
            }
            self.fetchDisposable.set(fetchSignal.start())
            
            let statusForegroundColor = UIColor.white
            self.statusDisposable.set((statusSignal
            |> deliverOnMainQueue).start(next: { [weak self] status in
                if let strongSelf = self {
                    let state: Sesipido
                    var local = false
                    switch status {
                        case let .Fetching(_, progress):
                            let adjustedProgress = max(progress, 0.027)
                            state = .progress(color: statusForegroundColor, lineWidth: nil, value: CGFloat(adjustedProgress), cancelEnabled: false, animateRotation: true)
                        case .Local:
                            state = .none
                            local = true
                        case .Remote, .Paused:
                            state = .progress(color: statusForegroundColor, lineWidth: nil, value: 0.027, cancelEnabled: false, animateRotation: true)
                    }
                    strongSelf.statusNode.transitionToState(state, completion: {})
                    
                    strongSelf.blurButtonNode.setEnabled(local)
                    strongSelf.motionButtonNode.setEnabled(local)
                    strongSelf.patternButtonNode.setEnabled(local)
                    strongSelf.setToolbarDoneEnabled(local)
                }
            }))
            
            self.subtitle.set(subtitleSignal |> deliverOnMainQueue)
            self.status.set(statusSignal |> deliverOnMainQueue)
            self.actionButton.set(actionSignal |> deliverOnMainQueue)
            
            self.colorDisposable.set((colorSignal
            |> deliverOnMainQueue).start(next: { [weak self] color in
                guard let strongSelf = self else {
                    return
                }
                strongSelf.statusNode.backgroundNodeColor = color
            }))
        } else if self.arguments.patternEnabled != previousArguments.patternEnabled {
            self.patternButtonNode.isSelected = self.arguments.patternEnabled
        }

        if let (layout, _) = self.validLayout {
            self.updateButtonsLayout(layout: layout, offset: CGPoint(), transition: .immediate)
            self.updateMessagesLayout(layout: layout, offset: CGPoint(), transition: .immediate)
        }
        
        if showPreviewTooltip {
            Tafomefe.mainQueue().after(0.35) {
                self.maybePresentPreviewTooltip()
            }
            if self.isDarkAppearance && !self.didChangeAppearance {
                Tafomefe.mainQueue().justDispatch {
                    self.didChangeAppearance = true
                    self.animateIntensityChange(delay: 0.35)
                }
            }
        }
    }
    
    override func screenFrameUpdated(_ frame: CGRect) {
        let offset = -frame.minX
        guard self.validOffset != offset else {
            return
        }
        self.validOffset = offset
        if let (layout, _) = self.validLayout {
            self.updateWrapperLayout(layout: layout, offset: offset, transition: .immediate)
            self.updateButtonsLayout(layout: layout, offset: CGPoint(x: offset, y: 0.0), transition: .immediate)
            self.updateMessagesLayout(layout: layout, offset: CGPoint(x: offset, y: 0.0), transition:.immediate)
        }
        if let (layout, toolbarHeight) = self.validToolbarLayout {
            self.updateToolbarLayout(layout: layout, toolbarHeight: toolbarHeight, offset: CGPoint(x: offset, y: 0.0), transition: .immediate)
        }
    }
    
    func updateDismissTransition(_ value: CGFloat) {
        if let (layout, _) = self.validLayout {
            self.updateButtonsLayout(layout: layout, offset: CGPoint(x: 0.0, y: value), transition: .immediate)
            self.updateMessagesLayout(layout: layout, offset: CGPoint(x: 0.0, y: value), transition: .immediate)
        }
        if let (layout, toolbarHeight) = self.validToolbarLayout {
            self.updateToolbarLayout(layout: layout, toolbarHeight: toolbarHeight, offset: CGPoint(x: self.validOffset ?? 0.0, y: value), transition: .immediate)
        }
    }
    
    var options: Luzamazak {
        get {
            var options: Luzamazak = []
            if self.blurButtonNode.isSelected {
                options.insert(.blur)
            }
            if self.motionButtonNode.isSelected {
                options.insert(.motion)
            }
            return options
        }
        set {
            self.setBlurEnabled(newValue.contains(.blur), animated: false)
            self.blurButtonNode.isSelected = newValue.contains(.blur)
            
            self.setMotionEnabled(newValue.contains(.motion), animated: false)
            self.motionButtonNode.isSelected = newValue.contains(.motion)

            if let (layout, _) = self.validLayout {
                self.updateButtonsLayout(layout: layout, offset: CGPoint(), transition: .immediate)
            }
        }
    }

    var colors: [UInt32]? {
        return self.calculateGradientColors()?.map({ $0.rgb })
    }

    func updateIsColorsPanelActive(_ value: Bool, animated: Bool) {
        self.colorsButtonNode.setSelected(value, animated: false)
    }
    
    @objc(kdb0193f6) func toggleBlur() {
        guard !self.animatingBlur else {
            return
        }
        let value = !self.blurButtonNode.isSelected
        self.blurButtonNode.setSelected(value, animated: true)
        self.setBlurEnabled(value, animated: true)
    }
    
    private var animatingBlur = false
    func setBlurEnabled(_ enabled: Bool, animated: Bool) {
        let blurRadius: CGFloat = 30.0
        
        var animated = animated
        if animated, let (layout, _) = self.validLayout {
            animated = min(layout.size.width, layout.size.height) > 321.0
        } else {
            animated = false
        }
        
        if enabled {
            if self.blurredNode.supernode == nil {
                self.blurredNode.frame = self.imageNode.bounds
                self.imageNode.insertSubnode(self.blurredNode, at: 0)
            }
            
            if animated {
                self.animatingBlur = true
                self.blurredNode.blurView.blurRadius = 0.0
                UIView.animate(withDuration: 0.3, delay: 0.0, options: UIView.AnimationOptions(rawValue: 7 << 16), animations: {
                    self.blurredNode.blurView.blurRadius = blurRadius
                }, completion: { _ in
                    self.animatingBlur = false
                })
            } else {
                self.blurredNode.blurView.blurRadius = blurRadius
            }
        } else {
            if self.blurredNode.supernode != nil {
                if animated {
                    self.animatingBlur = true
                    UIView.animate(withDuration: 0.3, delay: 0.0, options: UIView.AnimationOptions(rawValue: 7 << 16), animations: {
                        self.blurredNode.blurView.blurRadius = 0.0
                    }, completion: { finished in
                        self.animatingBlur = false
                        if finished {
                            self.blurredNode.removeFromSupernode()
                        }
                    })
                } else {
                    self.blurredNode.removeFromSupernode()
                }
            }
        }
    }
    
    @objc(ke94e8a1f) private func toggleMotion() {
        let value = !self.motionButtonNode.isSelected
        self.motionButtonNode.setSelected(value, animated: true)
        self.setMotionEnabled(value, animated: true)

        if let (layout, navigationBarHeight) = self.validLayout {
            self.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: .animated(duration: 0.2, curve: .easeInOut))
        }
    }
    
    var isPatternEnabled: Bool {
        return self.patternButtonNode.isSelected
    }
    
    @objc(k000e25f9) private func togglePattern() {
        guard let initialWallpaper = self.initialWallpaper else {
            return
        }

        let value = !self.patternButtonNode.isSelected
        self.patternButtonNode.setSelected(value, animated: false)
        
        self.requestPatternPanel?(value, initialWallpaper)
    }

    func calculateGradientColors() -> [UIColor]? {
        guard let entry = self.entry else {
            return nil
        }
        switch entry {
        case let .wallpaper(wallpaper, _):
            switch wallpaper {
            case let .file(file):
                if file.isPattern {
                    if file.settings.colors.isEmpty {
                        return nil
                    } else {
                        return file.settings.colors.map(UIColor.init(rgb:))
                    }
                } else {
                    return nil
                }
            case let .gradient(gradient):
                return gradient.colors.map(UIColor.init(rgb:))
            case let .color(color):
                return [UIColor(rgb: color)]
            default:
                return nil
            }
        default:
            return nil
        }
    }

    @objc(kabb3451c) private func toggleColors() {
        guard let currentGradientColors = self.calculateGradientColors() else {
            return
        }
        self.toggleColorsPanel?(currentGradientColors)
    }

    @objc(k6225a773) private func togglePlay() {
        guard let entry = self.entry, case let .wallpaper(wallpaper, _) = entry else {
            return
        }
        switch wallpaper {
        case let .gradient(gradient):
            if gradient.colors.count >= 3 {
                self.nativeNode.animateEvent(transition: .animated(duration: 0.5, curve: .spring), extendAnimation: false)
            } else {
                let rotation = gradient.settings.rotation ?? 0
                self.requestRotateGradient?((rotation + 90) % 360)
            }
        case let .file(file):
            if file.isPattern {
                if file.settings.colors.count >= 3 {
                    self.nativeNode.animateEvent(transition: .animated(duration: 0.5, curve: .spring), extendAnimation: false)
                } else {
                    let rotation = file.settings.rotation ?? 0
                    self.requestRotateGradient?((rotation + 90) % 360)
                }
            }
        default:
            break
        }
    }
    
    func setMotionEnabled(_ enabled: Bool, animated: Bool) {
        if enabled {
            let horizontal = UIInterpolatingMotionEffect(keyPath: "center.x", type: .tiltAlongHorizontalAxis)
            horizontal.minimumRelativeValue = motionAmount
            horizontal.maximumRelativeValue = -motionAmount
            
            let vertical = UIInterpolatingMotionEffect(keyPath: "center.y", type: .tiltAlongVerticalAxis)
            vertical.minimumRelativeValue = motionAmount
            vertical.maximumRelativeValue = -motionAmount
            
            let group = UIMotionEffectGroup()
            group.motionEffects = [horizontal, vertical]
            self.wrapperNode.view.addMotionEffect(group)
            
            let scale = (self.frame.width + motionAmount * 2.0) / self.frame.width
            if animated {
                self.wrapperNode.layer.animateScale(from: 1.0, to: scale, duration: 0.2, removeOnCompletion: false)
            } else {
                self.wrapperNode.transform = CATransform3DMakeScale(scale, scale, 1.0)
            }
        } else {
            let position = self.wrapperNode.layer.presentation()?.position
            
            for effect in self.wrapperNode.view.motionEffects {
                self.wrapperNode.view.removeMotionEffect(effect)
            }
            
            let scale = (self.frame.width + motionAmount * 2.0) / self.frame.width
            if animated {
                self.wrapperNode.layer.animateScale(from: scale, to: 1.0, duration: 0.2, removeOnCompletion: false)
                if let position = position {
                    self.wrapperNode.layer.animatePosition(from: position, to: self.wrapperNode.layer.position, duration: 0.2)
                }
            } else {
                self.wrapperNode.transform = CATransform3DIdentity
            }
        }
    }
    
    func updateWrapperLayout(layout: Vilenilo, offset: CGFloat, transition: Baseven) {
        var appliedOffset: CGFloat = 0.0
        if self.arguments.isColorsList {
            appliedOffset = offset
        }
        transition.updatePosition(node: self.wrapperNode, position: CGPoint(x: layout.size.width / 2.0 + appliedOffset, y: layout.size.height / 2.0))
    }

    func setToolbarDoneEnabled(_ enabled: Bool) {
        self.toolbarDoneEnabled = enabled
        self.toolbarNode.setDoneEnabled(enabled)
    }

    func setToolbarDoneIsSolid(_ isSolid: Bool, transition: Baseven) {
        self.toolbarNode.setDoneIsSolid(isSolid, transition: transition)
    }

    func updateToolbarThemeAndStrings(theme: Totetudes, strings: PresentationStrings) {
        self.toolbarNode.updateThemeAndStrings(theme: theme, strings: strings)
        self.toolbarNode.setDoneEnabled(self.toolbarDoneEnabled)
    }

    func updateToolbarLayout(layout: Vilenilo, toolbarHeight: CGFloat, transition: Baseven) {
        self.validToolbarLayout = (layout, toolbarHeight)
        self.updateToolbarLayout(layout: layout, toolbarHeight: toolbarHeight, offset: CGPoint(x: self.validOffset ?? 0.0, y: 0.0), transition: transition)
    }

    private func updateToolbarLayout(layout: Vilenilo, toolbarHeight: CGFloat, offset: CGPoint, transition: Baseven) {
        let toolbarFrame = CGRect(
            origin: CGPoint(x: offset.x, y: layout.size.height - toolbarHeight - layout.intrinsicInsets.bottom + offset.y),
            size: CGSize(width: layout.size.width, height: toolbarHeight + layout.intrinsicInsets.bottom)
        )
        transition.updateFrame(node: self.toolbarNode, frame: toolbarFrame)
        self.toolbarNode.updateLayout(size: CGSize(width: layout.size.width, height: toolbarHeight), layout: layout, transition: transition)
    }
    
    func updateButtonsLayout(layout: Vilenilo, offset: CGPoint, transition: Baseven) {
        let patternButtonSize = self.patternButtonNode.measure(layout.size)
        let blurButtonSize = self.blurButtonNode.measure(layout.size)
        let motionButtonSize = self.motionButtonNode.measure(layout.size)
        let colorsButtonSize = self.colorsButtonNode.measure(layout.size)
        let playButtonSize = CGSize(width: 48.0, height: 48.0)
        
        let maxButtonWidth = max(patternButtonSize.width, max(blurButtonSize.width, motionButtonSize.width))
        let buttonSize = CGSize(width: maxButtonWidth, height: 30.0)
        let alpha = 1.0 - min(1.0, max(0.0, abs(offset.y) / 50.0))
        
        var additionalYOffset: CGFloat = 0.0
        var canEditIntensity = false
        if let source = self.source {
            switch source {
            case .asset, .contextResult:
                canEditIntensity = true
            case let .wallpaper(wallpaper, _, _, _, _, _):
                if case let .file(file) = wallpaper, !file.isPattern {
                    canEditIntensity = true
                }
            default:
                break
            }
        }
        if canEditIntensity && self.isDarkAppearance {
            additionalYOffset -= 44.0
        }

        let buttonSpacing: CGFloat = 18.0
        
        let toolbarHeight = self.arguments.toolbarHeight
        
        // The buttons center over the toolbar: in its band when the side insets differ (iPhone Duo's strip, which a
        // bottom toolbar spans, keeping clear only of a corner block at the bottom), the screen's center otherwise.
        let toolbarBottomInsets = layout.bottomEdgeSideInsets()
        let buttonsCenterX: CGFloat = layout.safeInsets.left != layout.safeInsets.right ? toolbarBottomInsets.left + (layout.size.width - toolbarBottomInsets.left - toolbarBottomInsets.right) / 2.0 : layout.size.width / 2.0
        let leftButtonFrame = CGRect(origin: CGPoint(x: floor(buttonsCenterX - buttonSize.width - buttonSpacing) + offset.x, y: layout.size.height - toolbarHeight - layout.intrinsicInsets.bottom - 54.0 + offset.y + additionalYOffset), size: buttonSize)
        let centerButtonFrame = CGRect(origin: CGPoint(x: floor(buttonsCenterX - buttonSize.width / 2.0) + offset.x, y: layout.size.height - toolbarHeight - layout.intrinsicInsets.bottom - 54.0 + offset.y + additionalYOffset), size: buttonSize)
        let rightButtonFrame = CGRect(origin: CGPoint(x: ceil(buttonsCenterX + buttonSpacing) + offset.x, y: layout.size.height - toolbarHeight - layout.intrinsicInsets.bottom - 54.0 + offset.y + additionalYOffset), size: buttonSize)
        
        var patternAlpha: CGFloat = 0.0
        var patternFrame = centerButtonFrame
        
        var blurAlpha: CGFloat = 0.0
        var blurFrame = centerButtonFrame
        
        var motionFrame = centerButtonFrame
        var motionAlpha: CGFloat = 0.0
        
        var colorsFrame = CGRect(origin: CGPoint(x: rightButtonFrame.maxX - colorsButtonSize.width, y: rightButtonFrame.minY), size: colorsButtonSize)
        var colorsAlpha: CGFloat = 0.0

        let playFrame = CGRect(origin: CGPoint(x: centerButtonFrame.midX - playButtonSize.width / 2.0, y: centerButtonFrame.midY - playButtonSize.height / 2.0), size: playButtonSize)
        var playAlpha: CGFloat = 0.0
        
        let sliderSize = CGSize(width: 268.0, height: 30.0)
        var sliderFrame = CGRect(origin: CGPoint(x: floor((layout.size.width - sliderSize.width) / 2.0) + offset.x, y: layout.size.height - toolbarHeight - layout.intrinsicInsets.bottom - 52.0 + offset.y), size: sliderSize)
        var sliderAlpha: CGFloat = 0.0
        var sliderScale: CGFloat = 0.2
        if !additionalYOffset.isZero {
            sliderAlpha = 1.0
            sliderScale = 1.0
        } else {
            sliderFrame = sliderFrame.offsetBy(dx: 0.0, dy: 22.0)
        }

        var topCanShare = self.topCanShare
        
        let centerOffset: CGFloat = 32.0

        var isPattern = false
        if let entry = self.entry {
            switch entry {
                case .asset:
                    blurAlpha = 1.0
                    blurFrame = leftButtonFrame
                    motionAlpha = 1.0
                    motionFrame = rightButtonFrame
                case .contextResult:
                    blurAlpha = 1.0
                    blurFrame = leftButtonFrame
                    motionAlpha = 1.0
                    motionFrame = rightButtonFrame
                case let .wallpaper(wallpaper, _):
                    switch wallpaper {
                        case .builtin, .emoticon:
                            motionAlpha = 1.0
                            motionFrame = centerButtonFrame
                        case .color:
                            motionAlpha = 0.0
                            patternAlpha = 1.0

                            patternFrame = leftButtonFrame
                            playAlpha = 0.0

                            colorsAlpha = 1.0
                        case .image:
                            blurAlpha = 1.0
                            blurFrame = leftButtonFrame
                            motionAlpha = 1.0
                            motionFrame = rightButtonFrame
                        case let .gradient(gradient):
                            motionAlpha = 0.0
                            patternAlpha = 1.0

                            if gradient.colors.count >= 2 {
                                playAlpha = 1.0
                                patternFrame = leftButtonFrame.offsetBy(dx: -centerOffset, dy: 0.0)
                                colorsFrame = colorsFrame.offsetBy(dx: centerOffset, dy: 0.0)
                            } else {
                                playAlpha = 0.0
                                patternFrame = leftButtonFrame
                            }

                            colorsAlpha = 1.0
                        case let .file(file):
                            if file.isPattern {
                                isPattern = true
                                
                                motionAlpha = 0.0
                                patternAlpha = 1.0

                                if file.settings.colors.count >= 2 {
                                    playAlpha = 1.0
                                    patternFrame = leftButtonFrame.offsetBy(dx: -centerOffset, dy: 0.0)
                                    colorsFrame = colorsFrame.offsetBy(dx: centerOffset, dy: 0.0)
                                } else {
                                    playAlpha = 0.0
                                    patternFrame = leftButtonFrame
                                }

                                colorsAlpha = 1.0
                            } else {
                                if wallpaper.isPattern {
                                    motionAlpha = 1.0
                                    if self.arguments.isColorsList {
                                        patternAlpha = 1.0
                                        if self.patternButtonNode.isSelected {
                                            patternFrame = leftButtonFrame
                                        }
                                        motionFrame = rightButtonFrame
                                    }
                                } else {
                                    blurAlpha = 1.0
                                    blurFrame = leftButtonFrame
                                    motionAlpha = 1.0
                                    motionFrame = rightButtonFrame
                                }
                            }
                    }
            }
        }
        
        if let mode = self.mode, case let .peer(peer, _) = mode, case .channel = peer {
            motionAlpha = 0.0
            if isPattern {
                patternAlpha = 0.0
                colorsAlpha = 0.0
                blurAlpha = 0.0
                playAlpha = 0.0
                topCanShare = false
            }
            blurFrame = centerButtonFrame
        }
        
        transition.updateFrame(node: self.patternButtonNode, frame: patternFrame)
        transition.updateAlpha(node: self.patternButtonNode, alpha: patternAlpha * alpha)
        
        transition.updateFrame(node: self.blurButtonNode, frame: blurFrame)
        transition.updateAlpha(node: self.blurButtonNode, alpha: blurAlpha * alpha)
        
        transition.updateFrame(node: self.motionButtonNode, frame: motionFrame)
        transition.updateAlpha(node: self.motionButtonNode, alpha: motionAlpha * alpha)

        transition.updateFrame(node: self.colorsButtonNode, frame: colorsFrame)
        transition.updateAlpha(node: self.colorsButtonNode, alpha: colorsAlpha * alpha)

        transition.updateFrame(node: self.playButtonNode, frame: playFrame)
        transition.updateAlpha(node: self.playButtonNode, alpha: playAlpha * alpha)
        transition.updateSublayerTransformScale(node: self.playButtonNode, scale: max(0.1, playAlpha))
        
        transition.updateFrameAsPositionAndBounds(node: self.sliderNode, frame: sliderFrame)
        transition.updateAlpha(node: self.sliderNode, alpha: sliderAlpha * alpha)
        transition.updateTransformScale(node: self.sliderNode, scale: sliderScale)
        self.sliderNode.updateLayout(size: sliderFrame.size)
        
        let leftControlItems: [Pafazup.Zepikok] = [
            Pafazup.Zepikok(
                id: AnyHashable("close"),
                content: .icon("Navigation/gu4kize6"),
                action: { [weak self] in
                    self?.cancelPressed()
                }
            )
        ]
        var rightControlItems: [Pafazup.Zepikok] = []
        if self.topCanEdit {
            rightControlItems.append(Pafazup.Zepikok(
                id: AnyHashable("edit"),
                content: .icon("Settings/bdnlgzohwplalxn3ylgmq7dhqxngsisk"),
                action: { [weak self] in
                    self?.editPressed()
                }
            ))
        }
        if self.topCanSwitchTheme {
            rightControlItems.append(Pafazup.Zepikok(
                id: AnyHashable("dayNight"),
                content: .animation(self.isDarkAppearance ? tlkLit("bozbobsnxmeeas3wzzy5pjgg6q") : "anim_sun"),
                action: { [weak self] in
                    self?.dayNightPressed()
                }
            ))
        } else if topCanShare {
            rightControlItems.append(Pafazup.Zepikok(
                id: AnyHashable("share"),
                content: .icon("Navigation/eu6kuzm6"),
                action: { [weak self] in
                    self?.actionPressed()
                }
            ))
        }

        // iPhone Duo: with a side strip the close button goes in the strip, as every screen's back / close does; the
        // top row keeps the other controls.
        let sideColumnCloseFrame = layout.sideColumnNavigationButtonFrame

        let topButtonSideInset: CGFloat = 16.0
        let topButtonsSize = self.topButtons.update(
            transition: Pefopo(transition),
            component: Komitema(Napitan(
                theme: self.controlsGlassIsDark ? defaultDarkPresentationTheme : self.presentationData.theme,
                leftItem: sideColumnCloseFrame != nil ? nil : Napitan.Zepikok(
                    items: leftControlItems,
                    background: .panel
                ),
                centralItem: nil,
                rightItem: rightControlItems.isEmpty ? nil : Napitan.Zepikok(
                    items: rightControlItems,
                    background: .panel
                ),
                centerAlignmentIfPossible: true,
                isDark: self.controlsGlassIsDark
            )),
            environment: {},
            containerSize: CGSize(width: layout.size.width - topButtonSideInset * 2.0 - layout.safeInsets.left - layout.safeInsets.right, height: 44.0)
        )
        let topButtonsFrame = CGRect(origin: CGPoint(x: topButtonSideInset + layout.safeInsets.left + offset.x, y: topButtonSideInset), size: topButtonsSize)
        if let topButtonsView = self.topButtons.view {
            if topButtonsView.superview == nil {
                self.buttonsContainerNode.view.addSubview(topButtonsView)
            }
            transition.updateFrame(view: topButtonsView, frame: topButtonsFrame)
        }

        if let sideColumnCloseFrame {
            let closeButtonSize = self.sideColumnCloseButton.update(
                transition: Pefopo(transition),
                component: Komitema(Napitan(
                    theme: self.controlsGlassIsDark ? defaultDarkPresentationTheme : self.presentationData.theme,
                    leftItem: Napitan.Zepikok(
                        items: leftControlItems,
                        background: .panel
                    ),
                    centralItem: nil,
                    rightItem: nil,
                    isDark: self.controlsGlassIsDark
                )),
                environment: {},
                containerSize: CGSize(width: 44.0, height: 44.0)
            )
            let closeButtonFrame = CGRect(origin: CGPoint(x: sideColumnCloseFrame.midX - closeButtonSize.width / 2.0 + offset.x, y: sideColumnCloseFrame.midY - closeButtonSize.height / 2.0), size: closeButtonSize)
            if let closeButtonView = self.sideColumnCloseButton.view {
                if closeButtonView.superview == nil {
                    self.buttonsContainerNode.view.addSubview(closeButtonView)
                }
                transition.updateFrame(view: closeButtonView, frame: closeButtonFrame)
            }
        } else if let closeButtonView = self.sideColumnCloseButton.view, closeButtonView.superview != nil {
            closeButtonView.removeFromSuperview()
        }
    }
    
    private func updateMessagesLayout(layout: Vilenilo, offset: CGPoint, transition: Baseven) {
        self.nativeNode.updateBubbleTheme(bubbleTheme: self.presentationData.theme, bubbleCorners: self.presentationData.chatBubbleCorners)
        
        var bottomInset: CGFloat = 132.0
        if let mode = self.mode, case let .peer(peer, _) = mode {
            if case .user = peer {
                bottomInset += 58.0
            } else if case .channel = peer, let entry = self.entry, case let .wallpaper(wallpaper, _) = entry, case let .file(file) = wallpaper, file.isPattern {
                bottomInset -= 42.0
            }
        }

        var items: [Bonepigeg] = []
        var peerId = Borusedu.Id(namespace: Namespaces.Peer.CloudUser, id: Borusedu.Id.Id._internalFromInt64Value(1))
        let otherPeerId = self.context.account.peerId
        var peers = EngineSimpleDictionary<Borusedu.Id, EngineRawPeer>()
        var messages = EngineSimpleDictionary<Zinulunug.Id, EngineRawMessage>()
        
        let replyAuthor = self.presentationData.strings.Appearance_ThemePreview_Chat_2_ReplyName
        
        var messageAuthor: EngineRawPeer = Veponis(id: peerId, accessHash: nil, firstName: self.presentationData.strings.Appearance_PreviewReplyAuthor, lastName: "", username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: .preset(.blue), backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
        let otherAuthor = Veponis(id: otherPeerId, accessHash: nil, firstName: replyAuthor, lastName: "", username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: .preset(.blue), backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
        peers[otherPeerId] = otherAuthor
        
        var messageAttributes: [Zinulunug.Attribute] = []
        if let mode = self.mode, case let .peer(peer, _) = mode, case .channel = peer {
            peerId = peer.id
            messageAuthor = peer._asPeer()
            
            let replyMessageId = Zinulunug.Id(peerId: peerId, namespace: 0, id: 3)
            messages[replyMessageId] = EngineRawMessage(stableId: 3, stableVersion: 0, id: replyMessageId, globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66000, flags: [], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: messageAuthor, text: self.presentationData.strings.WallpaperPreview_ChannelReplyText, attributes: [], media: [], peers: peers, associatedMessages: EngineSimpleDictionary(), associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
            messageAttributes = [Mozulivam(messageId: replyMessageId, threadMessageId: nil, quote: nil, isQuote: false, innerSubject: nil)]
        }
        
        peers[peerId] = messageAuthor

        var topMessageText = ""
        var bottomMessageText = ""
        var serviceMessageText: String?
        var currentWallpaper: Berubiga = self.presentationData.chatWallpaper
        if let entry = self.entry, case let .wallpaper(wallpaper, _) = entry {
            currentWallpaper = wallpaper
        }
        
        var canEditIntensity = false
        if let source = self.source {
            switch source {
                case .slug, .wallpaper:
                    topMessageText = presentationData.strings.WallpaperPreview_PreviewTopText
                    bottomMessageText = presentationData.strings.WallpaperPreview_PreviewBottomText

                    var hasAnimatableGradient = false
                    switch currentWallpaper {
                    case let .file(file) where file.isPattern:
                        if file.settings.colors.count >= 3 {
                            hasAnimatableGradient = true
                        }
                    case let .gradient(gradient):
                        if gradient.colors.count >= 3 {
                            hasAnimatableGradient = true
                        }
                    default:
                        break
                    }
                    if hasAnimatableGradient {
                        bottomMessageText = presentationData.strings.WallpaperPreview_PreviewBottomTextAnimatable
                    }
                
                    if case let .wallpaper(wallpaper, _, _, _, _, _) = source, case let .file(file) = wallpaper, !file.isPattern {
                        canEditIntensity = true
                    }
                case let .list(_, _, type):
                    switch type {
                        case .wallpapers:
                            topMessageText = presentationData.strings.WallpaperPreview_SwipeTopText
                            bottomMessageText = presentationData.strings.WallpaperPreview_SwipeBottomText

                            var hasAnimatableGradient = false
                            switch currentWallpaper {
                            case let .file(file) where file.isPattern:
                                if file.settings.colors.count >= 3 {
                                    hasAnimatableGradient = true
                                }
                            case let .gradient(gradient):
                                if gradient.colors.count >= 3 {
                                    hasAnimatableGradient = true
                                }
                            default:
                                break
                            }
                            if hasAnimatableGradient {
                                bottomMessageText = presentationData.strings.WallpaperPreview_PreviewBottomTextAnimatable
                            }
                        case .colors:
                            topMessageText = presentationData.strings.WallpaperPreview_SwipeColorsTopText
                            bottomMessageText = presentationData.strings.WallpaperPreview_SwipeColorsBottomText
                }
                case .asset, .contextResult:
                    topMessageText = presentationData.strings.WallpaperPreview_CropTopText
                    bottomMessageText = presentationData.strings.WallpaperPreview_CropBottomText
                    canEditIntensity = true
                case .customColor:
                    topMessageText = presentationData.strings.WallpaperPreview_CustomColorTopText
                    bottomMessageText = presentationData.strings.WallpaperPreview_CustomColorBottomText
            }
        }
        
        if let mode = self.mode, case let .peer(peer, existing) = mode {
            if case let .channel(channel) = peer {
                topMessageText = presentationData.strings.WallpaperPreview_ChannelTopText
                bottomMessageText = ""
                switch channel.info {
                case .group:
                    serviceMessageText = presentationData.strings.WallpaperPreview_GroupHeader
                case .broadcast:
                    serviceMessageText = presentationData.strings.WallpaperPreview_ChannelHeader
                }
            } else {
                topMessageText = presentationData.strings.WallpaperPreview_ChatTopText
                bottomMessageText = presentationData.strings.WallpaperPreview_ChatBottomText
                if !existing {
                    serviceMessageText = presentationData.strings.WallpaperPreview_NotAppliedInfo(peer.compactDisplayTitle).string
                }
            }
        }

        if canEditIntensity && self.isDarkAppearance {
            bottomInset += 44.0
        }
        
        let theme = self.presentationData.theme
                   
        if !bottomMessageText.isEmpty {
            let message1 = EngineRawMessage(stableId: 2, stableVersion: 0, id: Zinulunug.Id(peerId: peerId, namespace: 0, id: 2), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66001, flags: [], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: peers[otherPeerId], text: bottomMessageText, attributes: [], media: [], peers: peers, associatedMessages: messages, associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
            items.append(self.context.sharedContext.makeChatMessagePreviewItem(context: self.context, messages: [Zinulunug(message1)], theme: theme, strings: self.presentationData.strings, wallpaper: currentWallpaper, fontSize: self.presentationData.chatFontSize, chatBubbleCorners: self.presentationData.chatBubbleCorners, dateTimeFormat: self.presentationData.dateTimeFormat, nameOrder: self.presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: self.nativeNode, availableReactions: nil, accountPeer: nil, isCentered: false, isPreview: true, isStandalone: false, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil))
        }
    
        
        let message2 = EngineRawMessage(stableId: 1, stableVersion: 0, id: Zinulunug.Id(peerId: peerId, namespace: 0, id: 1), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66000, flags: [.Incoming], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: peers[peerId], text: topMessageText, attributes: messageAttributes, media: [], peers: peers, associatedMessages: messages, associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
        items.append(self.context.sharedContext.makeChatMessagePreviewItem(context: self.context, messages: [Zinulunug(message2)], theme: theme, strings: self.presentationData.strings, wallpaper: currentWallpaper, fontSize: self.presentationData.chatFontSize, chatBubbleCorners: self.presentationData.chatBubbleCorners, dateTimeFormat: self.presentationData.dateTimeFormat, nameOrder: self.presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: self.nativeNode, availableReactions: nil, accountPeer: nil, isCentered: false, isPreview: true, isStandalone: false, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil))
        
        if let serviceMessageText {
            let attributedText = convertMarkdownToAttributes(NSAttributedString(string: serviceMessageText))
            let entities = generateChatInputTextEntities(attributedText)
            
            let message3 = EngineRawMessage(stableId: 0, stableVersion: 0, id: Zinulunug.Id(peerId: peerId, namespace: 0, id: 0), globallyUniqueId: nil, groupingKey: nil, groupInfo: nil, threadId: nil, timestamp: 66002, flags: [.Incoming], tags: [], globalTags: [], localTags: [], customTags: [], forwardInfo: nil, author: peers[peerId], text: "", attributes: [], media: [Vavilozu(action: .customText(text: attributedText.string, entities: entities, additionalAttributes: nil))], peers: peers, associatedMessages: messages, associatedMessageIds: [], associatedMedia: [:], associatedThreadInfo: nil, associatedStories: [:])
            items.append(self.context.sharedContext.makeChatMessagePreviewItem(context: self.context, messages: [Zinulunug(message3)], theme: theme, strings: self.presentationData.strings, wallpaper: currentWallpaper, fontSize: self.presentationData.chatFontSize, chatBubbleCorners: self.presentationData.chatBubbleCorners, dateTimeFormat: self.presentationData.dateTimeFormat, nameOrder: self.presentationData.nameDisplayOrder, forcedResourceStatus: nil, tapMessage: nil, clickThroughMessage: nil, backgroundNode: self.nativeNode, availableReactions: nil, accountPeer: nil, isCentered: false, isPreview: true, isStandalone: false, rank: nil, rankRole: nil, isGiftMessageComposerPreview: false, activateGiftMessageInput: nil))
        }
        
        let params = Zivokos(width: layout.size.width, leftInset: layout.safeInsets.left, rightInset: layout.safeInsets.right, availableHeight: layout.size.height)
        if let messageNodes = self.messageNodes {
            for i in 0 ..< items.count {
                items[i].updateNode(async: { f in f() }, node: { return messageNodes[i] }, params: params, neighbors: Nelemafi(previous: i == 0 ? nil : items[i - 1].neighborDescriptor, next: i == (items.count - 1) ? nil : items[i + 1].neighborDescriptor), animation: .None) { layout, apply in
                    let nodeFrame = CGRect(origin: messageNodes[i].frame.origin, size: CGSize(width: layout.size.width, height: layout.size.height))

                    messageNodes[i].contentSize = layout.contentSize
                    messageNodes[i].insets = layout.insets
                    messageNodes[i].frame = nodeFrame

                    apply(Minirir())
                }
            }
        } else {
            self.validMessages = [topMessageText, bottomMessageText]
            var messageNodes: [ListViewItemNode] = []
            for i in 0 ..< items.count {
                var itemNode: ListViewItemNode?
                items[i].nodeConfiguredForParams(async: { $0() }, params: params, synchronousLoads: false, neighbors: Nelemafi(previous: i == 0 ? nil : items[i - 1].neighborDescriptor, next: i == (items.count - 1) ? nil : items[i + 1].neighborDescriptor), completion: { node, apply in
                    itemNode = node
                    apply().1(Minirir())
                })
                itemNode!.subnodeTransform = CATransform3DMakeScale(-1.0, 1.0, 1.0)
                itemNode!.isUserInteractionEnabled = false
                messageNodes.append(itemNode!)
                self.messagesContainerNode.addSubnode(itemNode!)
            }
            self.messageNodes = messageNodes
        }
                
        let alpha = 1.0 - min(1.0, max(0.0, abs(offset.y) / 50.0))
        
        if let messageNodes = self.messageNodes {
            var bottomOffset: CGFloat = 9.0 + bottomInset + layout.intrinsicInsets.bottom
            for itemNode in messageNodes {
                transition.updateFrame(node: itemNode, frame: CGRect(origin: CGPoint(x: offset.x, y: bottomOffset - offset.y), size: itemNode.frame.size))
                bottomOffset += itemNode.frame.height
                itemNode.updateFrame(itemNode.frame, within: layout.size)
                transition.updateAlpha(node: itemNode, alpha: alpha)
            }
        }
        
        if let _ = serviceMessageText, let messageNodes = self.messageNodes, let node = messageNodes.last {
            if let backgroundNode = node.subnodes?.first?.subnodes?.first?.subnodes?.first?.subnodes?.first, let backdropNode = node.subnodes?.first?.subnodes?.first?.subnodes?.first?.subnodes?.last?.subnodes?.last?.subnodes?.first {
                if !(backdropNode is Vefamed) {
                    backdropNode.isHidden = true
                }
                let serviceBackgroundFrame = backgroundNode.view.convert(backgroundNode.bounds, to: self.view).offsetBy(dx: 0.0, dy: -1.0).insetBy(dx: 0.0, dy: -1.0)
                transition.updateFrame(node: self.serviceBackgroundNode, frame: serviceBackgroundFrame)
                self.serviceBackgroundNode.update(size: serviceBackgroundFrame.size, cornerRadius: serviceBackgroundFrame.height / 2.0, transition: transition)
            }
        }
    }
    
    override func containerLayoutUpdated(_ layout: Vilenilo, navigationBarHeight: CGFloat, transition: Baseven) {
        super.containerLayoutUpdated(layout, navigationBarHeight: navigationBarHeight, transition: transition)
        
        var offset: CGFloat = 0.0
        if let validOffset = self.validOffset {
            offset = validOffset
        }
        
        self.wrapperNode.bounds = CGRect(origin: CGPoint(), size: layout.size)
        self.updateWrapperLayout(layout: layout, offset: offset, transition: transition)
        self.messagesContainerNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.buttonsContainerNode.frame = CGRect(origin: CGPoint(), size: layout.size)
        
        if self.cropNode.supernode == nil {
            self.imageNode.frame = self.wrapperNode.bounds
            self.nativeNode.frame = self.wrapperNode.bounds
            
            let displayMode: Dediki
            if case .regular = layout.metrics.widthClass {
                displayMode = .aspectFit
            } else {
                displayMode = .aspectFill
            }
            
            self.nativeNode.updateLayout(size: self.nativeNode.bounds.size, displayMode: displayMode, transition: .immediate)
            self.blurredNode.frame = self.imageNode.frame
        } else {
            self.cropNode.frame = self.wrapperNode.bounds
            self.cropNode.containerLayoutUpdated(layout, transition: transition)
            
            if self.cropNode.supernode != nil, let contentSize = self.contentSize, self.cropNode.zoomableContent == nil {
                let fittedSize = wallpaperScaleToFit(self.cropNode.bounds.size, contentSize)
                self.cropNode.zoomableContent = (contentSize, self.imageNode)
                self.cropNode.zoom(to: CGRect(x: (contentSize.width - fittedSize.width) / 2.0, y: (contentSize.height - fittedSize.height) / 2.0, width: fittedSize.width, height: fittedSize.height))
            }
            self.blurredNode.frame = self.imageNode.bounds
            
            let displayMode: Dediki
            if case .regular = layout.metrics.widthClass {
                displayMode = .aspectFit
            } else {
                displayMode = .aspectFill
            }
            
            self.nativeNode.frame = self.wrapperNode.bounds
            self.nativeNode.updateLayout(size: self.nativeNode.bounds.size, displayMode: displayMode, transition: .immediate)
        }
        self.brightnessNode.frame = self.imageNode.bounds
        
        let additionalYOffset: CGFloat = 0.0
        
        self.statusNode.frame = CGRect(x: layout.safeInsets.left + floorToScreenPixels((layout.size.width - layout.safeInsets.left - layout.safeInsets.right - progressDiameter) / 2.0), y: floorToScreenPixels((layout.size.height + additionalYOffset - progressDiameter) / 2.0), width: progressDiameter, height: progressDiameter)
        
        self.updateButtonsLayout(layout: layout, offset: CGPoint(x: offset, y: 0.0), transition: transition)
        self.updateMessagesLayout(layout: layout, offset: CGPoint(x: offset, y: 0.0), transition: transition)
        self.updateToolbarLayout(layout: layout, toolbarHeight: self.arguments.toolbarHeight, transition: transition)
        
        self.validLayout = (layout, navigationBarHeight)
    }
    
    override func visibilityUpdated(isVisible: Bool) {
        super.visibilityUpdated(isVisible: isVisible)
    }

    func animateWallpaperAppeared() {
        self.nativeNode.animateEvent(transition: .animated(duration: 2.0, curve: .spring), extendAnimation: true)
    }
    
    private var displayedPreviewTooltip = false
    private func maybePresentPreviewTooltip() {
        guard !self.displayedPreviewTooltip else {
            return
        }
        
        guard let controlsView = self.topButtons.view as? Napitan.Zezivadut, let dayNightView = controlsView.rightItemView?.itemView(id: AnyHashable("dayNight")) else {
            return
        }

        let frame = dayNightView.convert(dayNightView.bounds, to: self.view)
        let currentTimestamp = Int32(Date().timeIntervalSince1970)
        
        let isDark = self.isDarkAppearance
        
        let signal: Ludadet<(Int32, Int32), Vudakuf>
        if isDark {
            signal = Dazosotig.getChatWallpaperLightPreviewTip(accountManager: self.context.sharedContext.accountManager)
        } else {
            signal = Dazosotig.getChatWallpaperDarkPreviewTip(accountManager: self.context.sharedContext.accountManager)
        }
        
        let _ = (signal
        |> deliverOnMainQueue).start(next: { [weak self] count, timestamp in
            if let strongSelf = self, (count < 2 && currentTimestamp > timestamp + 24 * 60 * 60) {
                strongSelf.displayedPreviewTooltip = true
                
                let controller = Ronobo(account: strongSelf.context.account, sharedContext: strongSelf.context.sharedContext, text: .plain(text: isDark ? strongSelf.presentationData.strings.WallpaperPreview_PreviewInDayMode : strongSelf.presentationData.strings.WallpaperPreview_PreviewInNightMode), style: .customBlur(UIColor(rgb: 0x333333, alpha: 0.35), 0.0), icon: nil, location: .point(frame.offsetBy(dx: 1.0, dy: 6.0), .bottom), displayDuration: .custom(3.0), inset: 3.0, shouldDismissOnTouch: { _, _ in
                    return .dismiss(consume: false)
                })
                strongSelf.galleryController()?.present(controller, in: .current)

                if isDark {
                    let _ = Dazosotig.incrementChatWallpaperLightPreviewTip(accountManager: strongSelf.context.sharedContext.accountManager, timestamp: currentTimestamp).start()
                } else {
                    let _ = Dazosotig.incrementChatWallpaperDarkPreviewTip(accountManager: strongSelf.context.sharedContext.accountManager, timestamp: currentTimestamp).start()
                }
            }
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
