import UIKit

// The test apps' entry point (AnimationCacheTest, CallUITest, GlassCapture, TelegramCoreBuildTest,
// WidgetHarness, Display's accessibility test host): UIApplicationMain with the principal class
// "Application" and the delegate "AppDelegate", as the stock Tests/Common/Main/main.m@42591cffda did.
@main
enum TestAppMain {
    @MainActor
    static func main() {
        autoreleasepool {
            _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, "Application", "AppDelegate")
        }
    }
}
