import Foundation

/// The internal switch for the profile's own rows (S3; not a setting people see). Off unless the process is started
/// with TLK_PROFILE=1 (simulator runs: `SIMCTL_CHILD_TLK_PROFILE=1 xcrun simctl launch …`) or the defaults key
/// `tlk.profile.fields` is true; TLK_PROFILE=0 forces it off. Turning it on by default is a separate step after the
/// speed and snapshot gates.
public enum TlkProfileSwitch {
    public static let environmentKey = "TLK_PROFILE"
    public static let defaultsKey = "tlk.profile.fields"

    public static func isOn(environment: [String: String], storedValue: Any?) -> Bool {
        if let value = environment[self.environmentKey] {
            return value == "1"
        }
        return (storedValue as? Bool) ?? false
    }

    /// Read once per process, so a screen never mixes old and new rows.
    public static let fields: Bool = TlkProfileSwitch.isOn(environment: ProcessInfo.processInfo.environment, storedValue: UserDefaults.standard.object(forKey: TlkProfileSwitch.defaultsKey))
}
