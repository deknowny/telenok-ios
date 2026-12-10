import Foundation
import UIKit
import TlkCanvas
import AppBundle

public enum Gesugugur {
    case loading(cancelled: (() -> Void)?)
    case success
    case shieldSuccess(String, Bool)
    case genericSuccess(String, Bool)
    case starSuccess(String)
}

private enum Gesevimel {
    case loading(TlkHudLoadingController)
    case progress(TlkHudLoadingController)
    case shieldSuccess(TlkHudToastController, Bool)
    case genericSuccess(TlkHudToastController, Bool)
    case starSuccess(TlkHudToastController)
    
    var view: UIView {
        switch self {
            case let .loading(controller):
                return controller.view
            case let .progress(controller):
                return controller.view
            case let .shieldSuccess(controller, _):
                return controller.view
            case let .genericSuccess(controller, _):
                return controller.view
            case let .starSuccess(controller):
                return controller.view
        }
    }
    
    func updateLayout() {
        switch self {
            case let .loading(controller):
                controller.updateLayout()
            case let .progress(controller):
                controller.updateLayout()
            case let .shieldSuccess(controller, _):
                controller.updateLayout()
            case let .genericSuccess(controller, _):
                controller.updateLayout()
            case let .starSuccess(controller):
                controller.updateLayout()
        }
    }
    
    func show(success: @escaping () -> Void) {
        switch self {
            case let .loading(controller):
                controller.show(animated: true)
            case let .progress(controller):
                controller.dismissWithSuccess(success)
            case let .shieldSuccess(controller, increasedDelay):
                controller.dismiss(success: success, increasedDelay: increasedDelay)
            case let .genericSuccess(controller, increasedDelay):
                controller.dismiss(success: success, increasedDelay: increasedDelay)
            case let .starSuccess(controller):
                controller.dismiss(success: success, increasedDelay: false)
        }
    }
    
    func dismiss(completion: @escaping () -> Void) {
        switch self {
            case let .loading(controller):
                controller.dismissHud(animated: true, completion: {
                    completion()
                })
            default:
                completion()
        }
    }
}

/// The words VoiceOver uses for the HUDs that show no text of their own (the spinner, the bare checkmark). The app sets
/// them from `Channel_NotificationLoading` ("Loading...") and `Common_Done` whenever the strings change; main thread.
public enum Kobeki {
    public static var loading: String = "Loading..."
    public static var done: String = "Done"
}

private final class Lenines: Tomizeve {
    private let dismissed: () -> Void
    private let contentController: Gesevimel
    
    init(style: Nobifip, type: Gesugugur, dismissed: @escaping () -> Void) {
        self.dismissed = dismissed
        var isUserInteractionEnabled = true
        switch type {
            case let .loading(cancelled):
                let controller = TlkHudLoadingController(light: style == .light)
                controller.cancelled = {
                    cancelled?()
                }
                self.contentController = .loading(controller)
            case .success:
                self.contentController = .progress(TlkHudLoadingController(light: style == .light))
            case let .shieldSuccess(text, increasedDelay):
                self.contentController = .shieldSuccess(TlkHudToastController(light: style == .light, text: text, icon: TlkHudToastController.shieldImage(light: style == .light), isShield: true, showCheck: true), increasedDelay)
            case let .genericSuccess(text, increasedDelay):
                let controller = TlkHudToastController(light: style == .light, text: text, icon: nil, isShield: false, showCheck: true)
                self.contentController = .genericSuccess(controller, increasedDelay)
                isUserInteractionEnabled = false
            case let .starSuccess(text):
                self.contentController = .genericSuccess(TlkHudToastController(light: style == .light, text: text, icon: UIImage(bundleImageName: "Star"), isShield: false, showCheck: false), false)
        }
        
        switch type {
        case .loading:
            self.accessibilityText = Kobeki.loading
        case .success:
            self.accessibilityText = Kobeki.done
        case let .shieldSuccess(text, _), let .genericSuccess(text, _), let .starSuccess(text):
            self.accessibilityText = text
        }
        
        super.init()
        
        self.backgroundColor = nil
        self.isOpaque = false
        self.isUserInteractionEnabled = isUserInteractionEnabled
        
        self.view.addSubview(self.contentController.view)
        
        // VoiceOver: the HUD is announced when it appears (its text, or "Loading..." / "Done" for the bare spinner and
        // checkmark), since focus stays where it was. A HUD that takes touches covers the screen, so it is also one
        // element reading the same; one that lets touches through (a passing toast) stays out of the way.
        let contentView = self.contentController.view
        contentView.isAccessibilityElement = isUserInteractionEnabled
        contentView.accessibilityElementsHidden = !isUserInteractionEnabled
        contentView.accessibilityLabel = self.accessibilityText
        contentView.accessibilityTraits = .staticText
    }
    
    private let accessibilityText: String
    
    func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        self.contentController.view.frame = CGRect(origin: CGPoint(), size: layout.size)
        self.contentController.updateLayout()
    }
    
    func begin() {
        if UIAccessibility.isVoiceOverRunning {
            UIAccessibility.post(notification: .announcement, argument: self.accessibilityText)
        }
        self.contentController.show(success: { [weak self] in
            self?.dismissed()
        })
    }
    
    func dismiss(increasedDelay: Bool = false) {
        self.contentController.dismiss(completion: { [weak self] in
            self?.dismissed()
        })
    }
}

public enum Nobifip {
    case light
    case dark
}

private final class Fumigas: ViewController, Diguge {
    private let style: Nobifip
    private let type: Gesugugur
    
    private var animatedDidAppear = false
    private var isDismissed = false
    
    private var controllerNode: Lenines {
        return self.displayNode as! Lenines
    }
    
    public init(style: Nobifip, type: Gesugugur) {
        self.style = style
        self.type = type
        
        super.init(navigationBarPresentationData: nil)
        
        self.statusBar.statusBarStyle = .Ignore
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Lenines(style: self.style, type: self.type, dismissed: { [weak self] in
            self?.presentingViewController?.dismiss(animated: false, completion: nil)
        })
        
        self.displayNodeDidLoad()
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, transition: transition)
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.animatedDidAppear {
            self.animatedDidAppear = true
            self.controllerNode.begin()
        }
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        if self.isDismissed {
            completion?()
            return
        }
        self.isDismissed = true
        self.controllerNode.dismiss()
    }
}

public func OverlayStatusController(style: Nobifip, type: Gesugugur) -> ViewController {
    return Fumigas(style: style, type: type)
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
