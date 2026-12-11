import Foundation
#if canImport(UIKit)
import UIKit
#endif

/// The proximity sensor as the manager sees it: UIDevice on iOS, a fake in the host tests.
protocol DeviceProximitySensor: AnyObject {
    var proximityState: Bool { get }
    var isMonitoringEnabled: Bool { get set }
}

/// Who holds the ear to the phone: subscribers (voice playback, calls) turn the sensor on, the screen goes dark while
/// the phone is at the ear, and every subscriber hears each change. The sensor stays on while there are subscribers
/// and the feature is globally enabled; it is turned off once the phone leaves the ear with nobody subscribed.
public final class DeviceProximityManager {
    private static let sharedInstance: DeviceProximityManager = {
        #if canImport(UIKit)
        return DeviceProximityManager(sensor: UIDeviceProximitySensor(), observeDevice: true)
        #else
        return DeviceProximityManager(sensor: NoProximitySensor(), observeDevice: false)
        #endif
    }()

    public static func shared() -> DeviceProximityManager {
        return sharedInstance
    }

    /// Called after the subscribers on every change (the app dims its windows with it).
    public var proximityChanged: ((Bool) -> Void)?

    private let sensor: DeviceProximitySensor
    private var subscribers: [(key: Int, f: (Bool) -> Void)] = []
    private var nextKey: Int = 0
    private var proximityState: Bool = false
    private var globallyEnabled: Bool = false
    private var observer: NSObjectProtocol?

    init(sensor: DeviceProximitySensor, observeDevice: Bool) {
        self.sensor = sensor
        #if canImport(UIKit)
        if observeDevice {
            self.observer = NotificationCenter.default.addObserver(forName: UIDevice.proximityStateDidChangeNotification, object: UIDevice.current, queue: OperationQueue.main, using: { [weak self] _ in
                self?.sensorChanged()
            })
        }
        #endif
    }

    deinit {
        if let observer = self.observer {
            NotificationCenter.default.removeObserver(observer)
        }
    }

    public func currentValue() -> Bool {
        return self.proximityState
    }

    public func setGloballyEnabled(_ value: Bool) {
        if self.globallyEnabled != value {
            self.globallyEnabled = value
            self.updateState(hasSubscribers: !self.subscribers.isEmpty, globallyEnabled: value)
        }
    }

    /// Subscribes `f`, calls it at once with the current state and returns the key for `remove(_:)`.
    public func add(_ f: @escaping (Bool) -> Void) -> Int {
        let wasEmpty = self.subscribers.isEmpty
        let key = self.nextKey
        self.nextKey += 1
        self.subscribers.append((key, f))
        f(self.proximityState)
        if wasEmpty {
            self.updateState(hasSubscribers: true, globallyEnabled: self.globallyEnabled)
        }
        return key
    }

    public func remove(_ index: Int) {
        let wasEmpty = self.subscribers.isEmpty
        if let position = self.subscribers.firstIndex(where: { $0.key == index }) {
            self.subscribers.remove(at: position)
        }
        if self.subscribers.isEmpty && !wasEmpty {
            self.updateState(hasSubscribers: false, globallyEnabled: self.globallyEnabled)
        }
    }

    /// The sensor reported a change (UIDevice.proximityStateDidChangeNotification).
    func sensorChanged() {
        let state = self.sensor.proximityState
        if self.proximityState != state {
            self.proximityState = state
            if !state && self.subscribers.isEmpty {
                self.sensor.isMonitoringEnabled = false
            }
            self.notify(state)
        } else if !state && self.subscribers.isEmpty {
            self.sensor.isMonitoringEnabled = false
        }
    }

    private func updateState(hasSubscribers: Bool, globallyEnabled: Bool) {
        if hasSubscribers && globallyEnabled {
            self.sensor.isMonitoringEnabled = true
            let state = self.sensor.proximityState
            if state != self.proximityState {
                self.proximityState = state
                self.notify(state)
            }
        } else if self.proximityState {
            // The sensor stays on until the phone leaves the ear (sensorChanged turns it off then).
            self.proximityState = false
            self.notify(false)
        } else {
            self.sensor.isMonitoringEnabled = false
        }
    }

    private func notify(_ state: Bool) {
        for (_, f) in self.subscribers {
            f(state)
        }
        self.proximityChanged?(state)
    }
}

#if canImport(UIKit)
private final class UIDeviceProximitySensor: DeviceProximitySensor {
    var proximityState: Bool {
        return UIDevice.current.proximityState
    }

    var isMonitoringEnabled: Bool {
        get {
            return UIDevice.current.isProximityMonitoringEnabled
        }
        set {
            UIDevice.current.isProximityMonitoringEnabled = newValue
        }
    }
}
#else
private final class NoProximitySensor: DeviceProximitySensor {
    let proximityState: Bool = false
    var isMonitoringEnabled: Bool = false
}
#endif
