import Foundation

/// The internal switch for the new call screens (not a setting people see). Off unless the process is started with
/// TLK_RING=1 (simulator runs: `SIMCTL_CHILD_TLK_RING=1 xcrun simctl launch …`) or the defaults key `tlk.ring.calls`
/// is true. Turning it on by default is a separate step after the snapshot and speed gates.
public enum TlkRingSwitch {
    public static let environmentKey = "TLK_RING"
    public static let defaultsKey = "tlk.ring.calls"

    public static func isOn(environment: [String: String], storedValue: Any?) -> Bool {
        if let value = environment[self.environmentKey] {
            return value == "1"
        }
        return (storedValue as? Bool) ?? false
    }

    /// Read once per process.
    public static let calls: Bool = TlkRingSwitch.isOn(environment: ProcessInfo.processInfo.environment, storedValue: UserDefaults.standard.object(forKey: TlkRingSwitch.defaultsKey))
}
