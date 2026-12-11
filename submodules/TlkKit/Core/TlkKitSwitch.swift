import Foundation

/// The build switch of the S0 example screen (a settings block drawn by the kit). Off: nothing of the kit is on any
/// screen. It is never on in a build; in the simulator it is turned on with a launch argument for snapshots and
/// measurements (`xcrun simctl launch <device> <bundle> -tlk-kit-demo`).
public enum TlkKitSwitch {
    /// On in every build. Off: the kit has no screens of its own yet.
    public static let isOnInBuild = false

    /// `-tlk-kit-demo`: after the tabs appear, the example screen is pushed over them.
    public static let launchArgument = "-tlk-kit-demo"

    /// Whether the example screen is asked for, given the process's arguments and whether this is a simulator.
    public static func isOn(arguments: [String], isSimulator: Bool) -> Bool {
        if self.isOnInBuild {
            return true
        }
        return isSimulator && arguments.contains(self.launchArgument)
    }

    public static var isOn: Bool {
        #if targetEnvironment(simulator)
        return self.isOn(arguments: ProcessInfo.processInfo.arguments, isSimulator: true)
        #else
        return self.isOn(arguments: ProcessInfo.processInfo.arguments, isSimulator: false)
        #endif
    }
}
