import Foundation
import UIKit
import AVKit
import TlkReactive
import MediaPlayer
import ObjectiveC
import TlkAccountHub

private protocol Tutezanu {
}

// Telenok's own hardware volume-button events (instead of LegacyComponents' PGCameraVolumeButtonHandler).
// Same mechanism as the stock handler: UIApplication's private switch that turns volume presses into
// notifications, plus the system volume data source that keeps the HUD quiet on iOS 17.2+. Private names are
// stored shifted by one character, as the stock code did.
private func tlkVolumeDecode(_ string: String) -> String {
    return String(String.UnicodeScalarView(string.unicodeScalars.compactMap { Unicode.Scalar($0.value - 1) }))
}

private enum TlkVolumeNames {
    // setWantsVolumeButtonEvents:
    static let enableSelector = tlkVolumeDecode("tfuXboutWpmvnfCvuupoFwfout;")
    // MPVolumeControllerSystemDataSource
    static let dataSourceClass = tlkVolumeDecode(tlkLit("yhhhhkresszqmmuiqj6jknsoswo3vmn2xadyeb53rby7gjx7k3y3qmi"))
    // _UIApplicationVolumeDownButtonDownNotification
    static let downPressed = tlkVolumeDecode("`VJBqqmjdbujpoWpmvnfEpxoCvuupoEpxoOpujgjdbujpo")
    // _UIApplicationVolumeDownButtonUpNotification
    static let downReleased = tlkVolumeDecode("`VJBqqmjdbujpoWpmvnfEpxoCvuupoVqOpujgjdbujpo")
    // _UIApplicationVolumeUpButtonDownNotification
    static let upPressed = tlkVolumeDecode("`VJBqqmjdbujpoWpmvnfVqCvuupoEpxoOpujgjdbujpo")
    // _UIApplicationVolumeUpButtonUpNotification
    static let upReleased = tlkVolumeDecode("`VJBqqmjdbujpoWpmvnfVqCvuupoVqOpujgjdbujpo")
    // SystemVolumeDidChange
    static let systemVolumeChanged = tlkVolumeDecode("TztufnWpmvnfEjeDibohf")
    // ExplicitVolumeChange
    static let explicitChangeReason = tlkVolumeDecode("FyqmjdjuWpmvnfDibohf")
}

private func tlkSetWantsVolumeButtonEvents(_ enable: Bool) {
    let selector = NSSelectorFromString(TlkVolumeNames.enableSelector)
    guard let method = class_getInstanceMethod(UIApplication.self, selector) else {
        return
    }
    typealias SetterImpl = @convention(c) (AnyObject, Selector, Bool) -> Void
    let impl = unsafeBitCast(method_getImplementation(method), to: SetterImpl.self)
    impl(UIApplication.shared, selector, enable)
}

private final class TlkVolumeHandlerImpl: NSObject, Tutezanu {
    private let performAction: (Denorepup.Action) -> Void
    private var dataSource: NSObject?
    private var observers: [NSObjectProtocol] = []

    init(performAction: @escaping (Denorepup.Action) -> Void) {
        self.performAction = performAction
        super.init()

        let center = NotificationCenter.default
        let mapping: [(String, Denorepup.Action)] = [
            (TlkVolumeNames.downPressed, .down),
            (TlkVolumeNames.downReleased, .downRelease),
            (TlkVolumeNames.upPressed, .up),
            (TlkVolumeNames.upReleased, .upRelease)
        ]
        for (name, action) in mapping {
            self.observers.append(center.addObserver(forName: Notification.Name(name), object: nil, queue: .main, using: { [weak self] _ in
                self?.performAction(action)
            }))
        }
        self.observers.append(center.addObserver(forName: Notification.Name(TlkVolumeNames.systemVolumeChanged), object: nil, queue: .main, using: { [weak self] notification in
            if let reason = notification.userInfo?["Reason"] as? String, reason == TlkVolumeNames.explicitChangeReason {
                self?.performAction(.up)
            }
        }))

        if #available(iOS 17.2, *) {
            if let dataSourceClass = NSClassFromString(TlkVolumeNames.dataSourceClass) as? NSObject.Type {
                self.dataSource = dataSourceClass.init()
            }
        }

        tlkSetWantsVolumeButtonEvents(true)
    }

    deinit {
        for observer in self.observers {
            NotificationCenter.default.removeObserver(observer)
        }
        if Thread.isMainThread {
            tlkSetWantsVolumeButtonEvents(false)
        } else {
            DispatchQueue.main.async {
                tlkSetWantsVolumeButtonEvents(false)
            }
        }
    }
}

@available(iOS 17.2, *)
private final class Rokaboza: Tutezanu {
    private weak var context: Luzilu?
    private let interaction: AVCaptureEventInteraction
    
    init(
        context: Luzilu,
        performAction: @escaping (Denorepup.Action) -> Void
    ) {
        self.context = context
        self.interaction = AVCaptureEventInteraction(
            primary: { event in
                switch event.phase {
                case .began:
                    performAction(.down)
                case .ended:
                    performAction(.downRelease)
                case .cancelled:
                    performAction(.downRelease)
                @unknown default:
                    break
                }
            },
            secondary: { event in
                switch event.phase {
                case .began:
                    performAction(.up)
                case .ended:
                    performAction(.upRelease)
                case .cancelled:
                    performAction(.upRelease)
                @unknown default:
                    break
                }
            }
        )
        self.interaction.isEnabled = true
        context.mainWindow?.viewController?.view.addInteraction(self.interaction)
    }
    
    deinit {
        self.interaction.isEnabled = false
        self.context?.mainWindow?.viewController?.view.removeInteraction(self.interaction)
    }
}

public class Denorepup {
    private final class Nusodovon {
        let id: Int
        weak var listener: Denorepup?
        
        init(id: Int, listener: Denorepup) {
            self.id = id
            self.listener = listener
        }
    }
    
    fileprivate enum Action {
        case up
        case upRelease
        case down
        case downRelease
    }
        
    @objc(Tepepado) private final class SharedContext: NSObject {
        private var handler: Tutezanu?
        private var cameraSpecificHandler: Tutezanu?
        
        private weak var sharedAccountContext: Luzilu?
        
        private var nextListenerId: Int = 0
        private var listeners: [Nusodovon] = []
        
        override init() {
            super.init()
        }
        
        func add(listener: Denorepup) -> Int {
            self.sharedAccountContext = listener.sharedAccountContext
            
            let id = self.nextListenerId
            self.nextListenerId += 1
            
            self.listeners.append(Nusodovon(id: id, listener: listener))
            self.updateListeners()
            
            return id
        }
        
        func update(id: Int) {
            self.updateListeners()
        }
        
        func remove(id: Int) {
            if let index = self.listeners.firstIndex(where: { $0.id == id }) {
                self.listeners.remove(at: index)
                self.updateListeners()
            }
        }
        
        private func performAction(_ action: Action, isCameraSpecific: Bool) {
            for i in (0 ..< self.listeners.count).reversed() {
                if let listener = self.listeners[i].listener, listener.isActive, listener.isCameraSpecific == isCameraSpecific {
                    switch action {
                    case .up:
                        listener.upPressed()
                    case .upRelease:
                        listener.upReleased()
                    case .down:
                        listener.downPressed()
                    case .downRelease:
                        listener.downReleased()
                    }
                }
            }
        }
        
        private func updateListeners() {
            var isGeneralActive = false
            var isCameraSpecificActive = false
            
            for i in (0 ..< self.listeners.count).reversed() {
                if let listener = self.listeners[i].listener {
                    if listener.isActive {
                        if #available(iOS 17.2, *) {
                            if listener.isCameraSpecific {
                                isCameraSpecificActive = true
                            } else {
                                isGeneralActive = true
                            }
                        } else {
                            isGeneralActive = true
                        }
                    }
                } else {
                    self.listeners.remove(at: i)
                }
            }
            
            if isGeneralActive {
                if self.handler == nil {
                    if let sharedAccountContext = self.sharedAccountContext {
                        let performAction: (Denorepup.Action) -> Void = { [weak self] action in
                            self?.performAction(action, isCameraSpecific: false)
                        }
                        let _ = sharedAccountContext
                        self.handler = TlkVolumeHandlerImpl(
                            performAction: performAction
                        )
                    }
                }
            } else {
                self.handler = nil
            }
            
            if isCameraSpecificActive {
                if self.cameraSpecificHandler == nil {
                    if let sharedAccountContext = self.sharedAccountContext {
                        let performAction: (Denorepup.Action) -> Void = { [weak self] action in
                            self?.performAction(action, isCameraSpecific: true)
                        }
                        if #available(iOS 17.2, *) {
                            self.cameraSpecificHandler = Rokaboza(
                                context: sharedAccountContext,
                                performAction: performAction
                            )
                        } else {
                            self.cameraSpecificHandler = nil
                        }
                    }
                }
            } else {
                self.cameraSpecificHandler = nil
            }
        }
    }
    
    fileprivate let sharedAccountContext: Luzilu
    fileprivate let isCameraSpecific: Bool
    
    private static var sharedContext: SharedContext = {
        return SharedContext()
    }()
    
    fileprivate let upPressed: () -> Void
    fileprivate let upReleased: () -> Void
    fileprivate let downPressed: () -> Void
    fileprivate let downReleased: () -> Void
    
    private var index: Int?
    
    fileprivate var isActive: Bool = false
    private var disposable: Zinetu?
    
    public init(
        sharedContext: Luzilu,
        isCameraSpecific: Bool,
        shouldBeActive: Ludadet<Bool, Vudakuf>,
        upPressed: @escaping () -> Void,
        upReleased: @escaping () -> Void = {},
        downPressed: @escaping () -> Void,
        downReleased: @escaping () -> Void = {}
    ) {
        self.sharedAccountContext = sharedContext
        self.isCameraSpecific = isCameraSpecific
        self.upPressed = upPressed
        self.upReleased = upReleased
        self.downPressed = downPressed
        self.downReleased = downReleased
        
        self.index = Denorepup.sharedContext.add(listener: self)
                
        self.disposable = (shouldBeActive
        |> distinctUntilChanged
        |> deliverOnMainQueue).start(next: { [weak self] value in
            guard let self, let index = self.index else {
                return
            }
            self.isActive = value
            Denorepup.sharedContext.update(id: index)
        })
    }
    
    deinit {
        if let index = self.index {
            Denorepup.sharedContext.remove(id: index)
        }
        self.disposable?.dispose()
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
