import Foundation

/// The internal switch for the new sign-in screens (not a setting people see). Off unless the process is started
/// with TLK_ENTRY=1 (simulator runs: `SIMCTL_CHILD_TLK_ENTRY=1 xcrun simctl launch …`) or the defaults key
/// `tlk.entry.screens` is true; TLK_ENTRY=0 forces it off. Turning it on by default is a separate step after the speed
/// and similarity gates.
public enum TlkEntrySwitch {
    public static let environmentKey = "TLK_ENTRY"
    public static let defaultsKey = "tlk.entry.screens"

    public static func isOn(environment: [String: String], storedValue: Any?) -> Bool {
        if let value = environment[self.environmentKey] {
            return value == "1"
        }
        return (storedValue as? Bool) ?? false
    }

    /// Read once per process.
    public static let screens: Bool = TlkEntrySwitch.isOn(environment: ProcessInfo.processInfo.environment, storedValue: UserDefaults.standard.object(forKey: TlkEntrySwitch.defaultsKey))
}
