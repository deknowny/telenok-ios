import Foundation

/// Whether contacts, privacy, the block list and the account's profile run on the new core (K7). Off in builds; on
/// step 2, after the gates, `isOnInBuild` turns true. For a test run: `TLK_CIRCLE=1` in the app's environment
/// (`SIMCTL_CHILD_TLK_CIRCLE=1 xcrun simctl launch …`) or the defaults key `tlk.circle.core` = true; `TLK_CIRCLE=0`
/// forces it off.
///
/// With the settings root of S4 (`TlkPanelSwitch`, `TLK_PANEL`): the two switches are independent. The panel draws
/// rows; this switch decides where the rows' account data (`TlkCircleSummary`) comes from. Panel on + circle off =
/// the panel reads the old screen's data, as today; both on = the panel's bridge reads `TlkCircleSummary`.
public enum TlkCircleSwitch {
    public static let isOnInBuild = false
    public static let environmentKey = "TLK_CIRCLE"
    public static let defaultsKey = "tlk.circle.core"

    public static func isOn(environment: [String: String], stored: Bool?) -> Bool {
        switch environment[TlkCircleSwitch.environmentKey] {
        case "1":
            return true
        case "0":
            return false
        default:
            return stored ?? TlkCircleSwitch.isOnInBuild
        }
    }

    /// The switch in this process: its environment and the standard defaults. Read once.
    public static let isOnInProcess: Bool = TlkCircleSwitch.isOn(
        environment: ProcessInfo.processInfo.environment,
        stored: UserDefaults.standard.object(forKey: TlkCircleSwitch.defaultsKey) as? Bool
    )
}
