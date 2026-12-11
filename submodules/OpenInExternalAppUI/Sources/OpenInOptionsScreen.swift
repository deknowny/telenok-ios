import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import MapKit
import TlkLook
import TlkAccountHub
import AppBundle
import Ludamepim
import Pebivizot
import Dufate
import Nivudolus
import Fimevuvi
import Derukup

public struct Fufufaze {
    public let title: String
    public let action: () -> Void
    
    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }
}

public final class Pubedakid: Sadubeg {
    public init(
        context: AccountContext,
        updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil,
        forceTheme: Totetudes? = nil,
        item: Beverimub,
        additionalAction: Fufufaze? = nil,
        openUrl: @escaping (String) -> Void
    ) {
        let invokeAction: (Pugasus) -> Void = { action in
            switch action {
            case let .openUrl(url):
                openUrl(url)
            case let .openLocation(latitude, longitude, directions):
                let placemark = MKPlacemark(coordinate: CLLocationCoordinate2DMake(latitude, longitude), addressDictionary: [:])
                let mapItem = MKMapItem(placemark: placemark)
                
                if let directions = directions {
                    let options = [MKLaunchOptionsDirectionsModeKey: directions.launchOptions]
                    MKMapItem.openMaps(with: [MKMapItem.forCurrentLocation(), mapItem], launchOptions: options)
                } else {
                    mapItem.openInMaps(launchOptions: nil)
                }
            default:
                break
            }
        }
        
        let effectiveUpdatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)?
        if let forceTheme {
            let initial = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
            let signal = updatedPresentationData?.signal ?? context.sharedContext.presentationData
            effectiveUpdatedPresentationData = (
                initial: initial.withUpdated(theme: forceTheme),
                signal: signal |> map { presentationData in
                    presentationData.withUpdated(theme: forceTheme)
                }
            )
        } else {
            effectiveUpdatedPresentationData = updatedPresentationData
        }
        
        super.init(
            context: context,
            component: Rokulude(
                context: context,
                options: availableOpenInOptions(context: context, item: item),
                additionalAction: additionalAction,
                invokeAction: invokeAction
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            updatedPresentationData: effectiveUpdatedPresentationData
        )
        
        self.blocksBackgroundWhenInOverlay = true
        self.navigationPresentation = .flatModal
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: SheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? SheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
    }
}

private final class Rokulude: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let options: [Sotemefiz]
    let additionalAction: Fufufaze?
    let invokeAction: (Pugasus) -> Void
    
    init(
        context: AccountContext,
        options: [Sotemefiz],
        additionalAction: Fufufaze?,
        invokeAction: @escaping (Pugasus) -> Void
    ) {
        self.context = context
        self.options = options
        self.additionalAction = additionalAction
        self.invokeAction = invokeAction
    }
    
    static func ==(lhs: Rokulude, rhs: Rokulude) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.options.map(\.identifier) != rhs.options.map(\.identifier) {
            return false
        }
        if lhs.additionalAction?.title != rhs.additionalAction?.title {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(Sadubeg.Environment, Dizopug)>()
        private let sheetAnimateOut = Nonofirer<Action<Void>>()
        
        private var environment: EnvironmentType?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private func dismiss(animated: Bool) {
            guard let controller = self.environment?.controller() else {
                return
            }
            
            if animated {
                self.sheetAnimateOut.invoke(Action { _ in
                    controller.dismiss(completion: nil)
                })
            } else {
                controller.dismiss(animated: false, completion: nil)
            }
        }
        
        func update(component: Rokulude, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment
            
            let sheetEnvironment = Dizopug(
                metrics: environment.metrics,
                deviceMetrics: environment.deviceMetrics,
                isDisplaying: environment.isVisible,
                isCentered: environment.presentsFloatingPanels,
                hasInputHeight: !environment.inputHeight.isZero,
                regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                dismiss: { [weak self] animated in
                    self?.dismiss(animated: animated)
                }
            )
            
            let _ = self.sheet.update(
                transition: transition,
                component: Komitema(SheetComponent(
                    content: Komitema(Fazila(
                        context: component.context,
                        options: component.options,
                        additionalAction: component.additionalAction,
                        invokeAction: component.invokeAction,
                        dismiss: { [weak self] in
                            self?.dismiss(animated: true)
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.actionSheet.opaqueItemBackgroundColor),
                    followContentSizeChanges: true,
                    clipsContent: true,
                    animateOut: self.sheetAnimateOut
                )),
                environment: {
                    environment
                    sheetEnvironment
                },
                containerSize: availableSize
            )
            
            if let sheetView = self.sheet.view {
                if sheetView.superview == nil {
                    self.addSubview(sheetView)
                }
                transition.setFrame(view: sheetView, frame: CGRect(origin: CGPoint(), size: availableSize))
            }
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Fazila: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let options: [Sotemefiz]
    let additionalAction: Fufufaze?
    let invokeAction: (Pugasus) -> Void
    let dismiss: () -> Void
    
    init(
        context: AccountContext,
        options: [Sotemefiz],
        additionalAction: Fufufaze?,
        invokeAction: @escaping (Pugasus) -> Void,
        dismiss: @escaping () -> Void
    ) {
        self.context = context
        self.options = options
        self.additionalAction = additionalAction
        self.invokeAction = invokeAction
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Fazila, rhs: Fazila) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.options.map(\.identifier) != rhs.options.map(\.identifier) {
            return false
        }
        if lhs.additionalAction?.title != rhs.additionalAction?.title {
            return false
        }
        return true
    }
    
    private final class Mipuren: UIScrollView {
        // The content of this scroll view is made of Dukeneme, which is a UIControl.
        // UIScrollView's default -touchesShouldCancelInContentView: returns NO for a UIControl, and
        // because delaysContentTouches is NO the control starts tracking the touch immediately — so
        // without this override a horizontal drag that begins on an app icon is never converted
        // into a scroll, and only the gaps between icons can be dragged.
        override func touchesShouldCancel(in view: UIView) -> Bool {
            return true
        }
    }
    
    final class Zezivadut: UIView {
        private let closeButton = Giludokuf<Empty>()
        private let title = Giludokuf<Empty>()
        private let scrollView: Mipuren
        private var optionViews: [String: Dukeneme] = [:]
        private var shareButton: Giludokuf<Empty>?
        
        override init(frame: CGRect) {
            self.scrollView = Mipuren()
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.clipsToBounds = false
            self.scrollView.scrollsToTop = false
            self.scrollView.delaysContentTouches = false
            self.scrollView.alwaysBounceHorizontal = true
            if #available(iOSApplicationExtension 11.0, iOS 11.0, *) {
                self.scrollView.contentInsetAdjustmentBehavior = .never
            }
            
            super.init(frame: frame)
            
            self.addSubview(self.scrollView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Fazila, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            let environment = environment[Sadubeg.Environment.self].value
            let theme = environment.theme
            let strings = environment.strings
            
            let closeButtonSize = self.closeButton.update(
                transition: transition,
                component: Komitema(GlassBarButtonComponent(
                    size: CGSize(width: 44.0, height: 44.0),
                    backgroundColor: nil,
                    isDark: theme.overallDarkAppearance,
                    state: .glass,
                    component: Retifuru(id: "close", component: Komitema(
                        BundleIconComponent(
                            name: "Navigation/gu4kize6",
                            tintColor: theme.chat.inputPanel.panelControlColor
                        )
                    )),
                    action: { _ in
                        component.dismiss()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: 44.0, height: 44.0)
            )
            if let closeButtonView = self.closeButton.view {
                if closeButtonView.superview == nil {
                    self.addSubview(closeButtonView)
                }
                transition.setFrame(view: closeButtonView, frame: CGRect(origin: CGPoint(x: 16.0, y: 16.0), size: closeButtonSize))
            }
            
            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: strings.Map_OpenIn,
                        font: Font.semibold(17.0),
                        textColor: theme.actionSheet.primaryTextColor,
                        paragraphAlignment: .center
                    )),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: max(1.0, availableSize.width - 32.0 - 60.0), height: CGFloat.greatestFiniteMagnitude)
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: CGRect(
                    origin: CGPoint(
                        x: floorToScreenPixels((availableSize.width - titleSize.width) / 2.0),
                        y: floorToScreenPixels(38.0 - titleSize.height / 2.0)
                    ),
                    size: titleSize
                ))
            }
            
            let optionInset: CGFloat = 2.0
            var optionSpacing: CGFloat = 8.0
            if component.options.count == 3 {
                optionSpacing = 32.0
            } else if component.options.count == 2 {
                optionSpacing = 64.0
            }
            
            let optionSize = CGSize(width: 80.0, height: 112.0)
            let scrollFrame = CGRect(origin: CGPoint(x: 0.0, y: 82.0), size: CGSize(width: availableSize.width, height: optionSize.height))
            transition.setFrame(view: self.scrollView, frame: scrollFrame)
            
            var validIds = Set<String>()
            for (index, option) in component.options.enumerated() {
                validIds.insert(option.identifier)
                
                let optionView: Dukeneme
                if let current = self.optionViews[option.identifier] {
                    optionView = current
                } else {
                    optionView = Dukeneme()
                    self.optionViews[option.identifier] = optionView
                    self.scrollView.addSubview(optionView)
                }
                
                optionView.update(context: component.context, theme: theme, option: option, action: {
                    component.invokeAction(option.action())
                    component.dismiss()
                })
                
                let optionOriginX: CGFloat
                if component.options.count < 5 {
                    optionOriginX = floorToScreenPixels(max(0.0, (availableSize.width - optionSize.width * CGFloat(component.options.count) - optionSpacing * CGFloat(component.options.count - 1)) / 2.0)) + CGFloat(index) * (optionSize.width + optionSpacing)
                } else {
                    optionOriginX = optionInset + CGFloat(index) * (optionSize.width + optionSpacing)
                }
                
                transition.setFrame(view: optionView, frame: CGRect(
                    origin: CGPoint(x: optionOriginX, y: 0.0),
                    size: optionSize
                ))
            }
            
            for id in Array(self.optionViews.keys) {
                if !validIds.contains(id) {
                    let optionView = self.optionViews.removeValue(forKey: id)
                    optionView?.removeFromSuperview()
                }
            }
            
            let optionsContentWidth: CGFloat
            if component.options.isEmpty {
                optionsContentWidth = availableSize.width
            } else {
                optionsContentWidth = optionInset * 2.0 + CGFloat(component.options.count) * (optionSize.width + optionSpacing) - optionSpacing
            }
            self.scrollView.contentSize = CGSize(width: max(availableSize.width, optionsContentWidth), height: optionSize.height)
            
            var contentHeight = scrollFrame.maxY + 22.0
            if let additionalAction = component.additionalAction {
                let shareButton: Giludokuf<Empty>
                if let current = self.shareButton {
                    shareButton = current
                } else {
                    shareButton = Giludokuf<Empty>()
                    self.shareButton = shareButton
                }
                
                let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
                let buttonSize = shareButton.update(
                    transition: transition,
                    component: Komitema(ButtonComponent(
                        background: ButtonComponent.Background(
                            style: .glass,
                            color: theme.list.itemCheckColors.fillColor,
                            foreground: theme.list.itemCheckColors.foregroundColor,
                            pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                        ),
                        content: Retifuru(
                            id: AnyHashable(additionalAction.title),
                            component: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(
                                    string: additionalAction.title,
                                    font: Font.semibold(17.0),
                                    textColor: theme.list.itemCheckColors.foregroundColor,
                                    paragraphAlignment: .center
                                )),
                                horizontalAlignment: .center,
                                maximumNumberOfLines: 1
                            ))
                        ),
                        action: {
                            additionalAction.action()
                            component.dismiss()
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0)
                )
                
                if let shareButtonView = shareButton.view {
                    if shareButtonView.superview == nil {
                        self.addSubview(shareButtonView)
                    }
                    transition.setFrame(view: shareButtonView, frame: CGRect(
                        origin: CGPoint(x: floorToScreenPixels((availableSize.width - buttonSize.width) / 2.0), y: contentHeight),
                        size: buttonSize
                    ))
                }
                contentHeight += buttonSize.height
                contentHeight += buttonInsets.bottom
            } else {
                if let shareButton = self.shareButton {
                    self.shareButton = nil
                    shareButton.view?.removeFromSuperview()
                }
                contentHeight += max(20.0, environment.safeInsets.bottom + 12.0)
            }
            
            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Dukeneme: UIControl {
    private let iconView: Lavoze
    private let titleLabel: UILabel
    
    private var currentIdentifier: String?
    private var action: (() -> Void)?
    
    override init(frame: CGRect) {
        self.iconView = Lavoze(frame: CGRect(origin: CGPoint(), size: CGSize(width: 64.0, height: 64.0)))
        self.iconView.isUserInteractionEnabled = false
        
        self.titleLabel = UILabel()
        self.titleLabel.isUserInteractionEnabled = false
        
        super.init(frame: frame)
        
        self.titleLabel.textAlignment = .center
        self.titleLabel.numberOfLines = 1
        self.titleLabel.adjustsFontSizeToFitWidth = true
        self.titleLabel.minimumScaleFactor = 0.75
        
        self.isAccessibilityElement = true
        
        self.addSubview(self.iconView)
        self.addSubview(self.titleLabel)
        
        self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
    }
    
    required init?(coder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func update(context: AccountContext, theme: Totetudes, option: Sotemefiz, action: @escaping () -> Void) {
        self.action = action
        self.accessibilityLabel = option.title
        self.titleLabel.attributedText = NSAttributedString(string: option.title, font: Font.medium(12.0), textColor: theme.actionSheet.primaryTextColor, paragraphAlignment: .center)
        
        let iconSize = CGSize(width: 64.0, height: 64.0)
        let makeLayout = self.iconView.asyncLayout()
        let applyLayout = makeLayout(Gusuzuli(corners: Fuliki(radius: 16.0), imageSize: iconSize, boundingSize: iconSize, intrinsicInsets: UIEdgeInsets()))
        applyLayout()
        
        if self.currentIdentifier != option.identifier {
            self.currentIdentifier = option.identifier
            
            switch option.application {
            case .safari:
                if let image = UIImage(bundleImageName: "Open In/hwctii32ya") {
                    self.iconView.setSignal(openInAppIcon(engine: context.engine, appIcon: .image(image: image)))
                }
            case .maps:
                if let image = UIImage(bundleImageName: "Open In/lu5wt6a") {
                    self.iconView.setSignal(openInAppIcon(engine: context.engine, appIcon: .image(image: image)))
                }
            case let .other(_, identifier, _, store):
                self.iconView.setSignal(openInAppIcon(engine: context.engine, appIcon: .resource(resource: Zivogu(appStoreId: identifier, store: store))))
            }
        }
    }
    
    @objc private func pressed() {
        self.action?()
    }
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        self.iconView.frame = CGRect(origin: CGPoint(x: 8.0, y: 12.0), size: CGSize(width: 64.0, height: 64.0))
        self.titleLabel.frame = CGRect(origin: CGPoint(x: 0.0, y: 80.0), size: CGSize(width: self.bounds.width, height: 16.0))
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
