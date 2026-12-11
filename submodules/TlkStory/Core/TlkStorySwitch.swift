import Foundation

/// The internal switch for the stories' own code (S6a; not a setting people see): the stories row's order, grid and
/// rings, and the viewer's progress bar and taps. Off unless the process is started with TLK_STORY=1 (simulator runs:
/// `SIMCTL_CHILD_TLK_STORY=1 xcrun simctl launch …`) or the defaults key `tlk.story.own` is true; TLK_STORY=0 forces
/// it off. Turning it on by default is a separate step after the speed and snapshot gates.
public enum TlkStorySwitch {
    public static let environmentKey = "TLK_STORY"
    public static let defaultsKey = "tlk.story.own"

    public static func isOn(environment: [String: String], storedValue: Any?) -> Bool {
        if let value = environment[self.environmentKey] {
            return value == "1"
        }
        return (storedValue as? Bool) ?? false
    }

    /// Read once per process, so the row and the viewer never mix old and new code.
    public static let isOn: Bool = TlkStorySwitch.isOn(environment: ProcessInfo.processInfo.environment, storedValue: UserDefaults.standard.object(forKey: TlkStorySwitch.defaultsKey))
}
