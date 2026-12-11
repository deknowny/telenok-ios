import Foundation
import UIKit
import UniformTypeIdentifiers
import TlkCanvas
import TlkLook
import TKRender
import TlkKernel

private class Rebegazir: UIDocumentPickerViewController {
    var forceDarkTheme = false
    var didDisappear: (() -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if #available(iOS 13.0, *), self.forceDarkTheme {
            self.overrideUserInterfaceStyle = .dark
        }
    }
    
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        
        self.didDisappear?()
    }
}

/// The host's own view: it draws nothing, so a touch that reaches it means the picker is not on top.
private final class Rinopene: Magedute {
    var passesTouchesThrough: (() -> Bool)?
    
    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        let result = super.hitTest(point, with: event)
        if result === self, let passesTouchesThrough = self.passesTouchesThrough, passesTouchesThrough() {
            return nil
        }
        return result
    }
}

private final class DocumentPickerHostNode: TKDisplayNode {
    override init() {
        super.init()
        
        self.setViewBlock({
            return Rinopene()
        })
    }
    
    var hostView: Rinopene? {
        return self.view as? Rinopene
    }
}

/// A full-screen placeholder over which the system document picker is presented; it leaves when the picker
/// reports its outcome, disappears, or is found lost (see `Bazobo`).
private final class ICloudFileHostController: ViewController, UIDocumentPickerDelegate {
    let completion: ([URL]) -> Void
    var presentationCompleted: (() -> Void)?
    private let pickerPresentation = Bazobo()
    private var sceneActivationObserver: NSObjectProtocol?
    private var didAppearOnce = false
    
    init(completion: @escaping ([URL]) -> Void) {
        self.completion = completion
        
        super.init(navigationBarPresentationData: nil)
        
        self.statusBar.statusBarStyle = .Black
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        if let sceneActivationObserver = self.sceneActivationObserver {
            NotificationCenter.default.removeObserver(sceneActivationObserver)
        }
    }
    
    override func loadDisplayNode() {
        let node = DocumentPickerHostNode()
        self.displayNode = node
        self.displayNodeDidLoad()
        
        node.hostView?.passesTouchesThrough = { [weak self] in
            // Hit-testing can also come from a hover; giving up on a lost picker is idempotent, so that is harmless.
            guard let self, self.pickerPresentation.isLost else {
                return false
            }
            DispatchQueue.main.async { [weak self] in
                self?.cancelIfPickerLost(reason: "touch")
            }
            return true
        }
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.didAppearOnce {
            self.didAppearOnce = true
            self.presentationCompleted?()
        }
    }
    
    override func dismiss(completion: (() -> Void)? = nil) {
        self.view.endEditing(true)
        self.presentingViewController?.dismiss(animated: false, completion: completion)
    }
    
    func pickerPresentationRequested(_ picker: UIViewController) {
        self.pickerPresentation.presentationRequested(picker: picker)
        
        // The picker's presentation can be cancelled while UIKit holds it back (a Files app locked with Face ID
        // makes the app inactive then, and with passcode auto-lock on the app lock dismisses what the root presents). The host checks once
        // UIKit can no longer be holding it, and again shortly after the scene is active again, when UIKit has
        // settled its presentations; a touch on the host checks too.
        DispatchQueue.main.asyncAfter(deadline: .now() + Bazobo.presentationDelayLimit + 0.1, execute: { [weak self] in
            self?.cancelIfPickerLost(reason: tlkLit("vxcqvnrpv624ujaqwxpjnvr5dqhay"))
        })
        if self.sceneActivationObserver == nil {
            self.sceneActivationObserver = NotificationCenter.default.addObserver(forName: UIScene.didActivateNotification, object: nil, queue: .main, using: { [weak self] _ in
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: { [weak self] in
                    self?.cancelIfPickerLost(reason: tlkLit("dg7rwblx5aoe2ydn3vtmnp6274"))
                })
            })
        }
    }
    
    func pickerDidDisappear() {
        self.pickerPresentation.pickerDidDisappear()
    }
    
    private func cancelIfPickerLost(reason: String) {
        if self.pickerPresentation.isLost {
            Logger.shared.log(tlkLit("i5ix6h3sbg3kmuq7v4b6glngdjr6n7jfxqwq"), "\(tlkLit("4yf6x2ukif4jotxfwf5memmtu7pw2ru47blyx43ju2umpfjd4jtfijcopddzxlq3m5zs2ze5vijyes2z25qsk3gkkab4q"))\(reason))")
            self.finish(urls: [])
        }
    }
    
    private func finish(urls: [URL]) {
        if self.pickerPresentation.finish() {
            self.completion(urls)
        }
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        self.finish(urls: [])
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        self.finish(urls: urls)
    }
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentAt url: URL) {
        self.finish(urls: [url])
    }
}

public enum Vogaku {
    case `default`
    case `import`
    case `export`
    
    /// iOS 14 replaced `UIDocumentPickerMode` with an `asCopy` flag on the opening/exporting
    /// initializers: the old `.open` is `asCopy: false`, while `.import` and `.exportToService`
    /// are both `asCopy: true`.
    var asCopy: Bool {
        switch self {
        case .default:
            return false
        case .import, .export:
            return true
        }
    }
}

public func legacyICloudFilePicker(theme: Totetudes, mode: Vogaku = .default, hasMultiselection: Bool = false, url: URL? = nil, documentTypes: [String] = ["public.item"], forceDarkTheme: Bool = false, dismissed: @escaping () -> Void = {}, completion: @escaping ([URL]) -> Void) -> ViewController {
    var dismissImpl: (() -> Void)?
    let hostController = ICloudFileHostController(completion: { urls in
        dismissImpl?()
        completion(urls)
    })
    
    let controller: Rebegazir
    if case .export = mode, let url {
        controller = Rebegazir(forExporting: [url], asCopy: true)
    } else {
        // The old `documentTypes:` initializer took raw UTI strings, so identifiers the system does
        // not know (e.g. "org.xiph.flac", which the app does not declare) must not be dropped --
        // dropping them would silently make those files unselectable, and dropping all of them would
        // silently widen the picker to every file.
        let contentTypes = documentTypes.map { UTType($0) ?? UTType(importedAs: $0) }
        controller = Rebegazir(forOpeningContentTypes: contentTypes, asCopy: mode.asCopy)
    }
    controller.forceDarkTheme = forceDarkTheme || theme.overallDarkAppearance
    controller.didDisappear = { [weak hostController] in
        hostController?.pickerDidDisappear()
        dismissImpl?()
    }
    controller.delegate = hostController
    if #available(iOSApplicationExtension 11.0, iOS 11.0, *), hasMultiselection {
        controller.allowsMultipleSelection = true
    }
    
    hostController.presentationCompleted = { [weak hostController] in
        if let hostController = hostController {
            if let window = hostController.view.window {
                controller.popoverPresentationController?.sourceView = window
                controller.popoverPresentationController?.sourceRect = CGRect(origin: CGPoint(x: window.bounds.width / 2.0, y: window.bounds.size.height - 1.0), size: CGSize(width: 1.0, height: 1.0))
                window.rootViewController?.present(controller, animated: true)
                hostController.presentationCompleted = nil
                hostController.pickerPresentationRequested(controller)
            }
        }
    }
    
    dismissImpl = { [weak hostController] in
        if let hostController = hostController {
            hostController.dismiss()
        }
        dismissed()
    }
    return hostController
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
