import UIKit

@objc(Fofotul) class Application: UIApplication {
    override func sendEvent(_ event: UIEvent) {
        super.sendEvent(event)
    }
}

// The app's entry point: UIApplicationMain with the principal class "Application" and the delegate
// "AppDelegate", as the stock Telegram/Telegram-iOS/main.m@42591cffda did (that :Main objc_library goes).
@main
enum TelenokMain {
    @MainActor
    static func main() {
        autoreleasepool {
            _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, "Fofotul", "Sibimekap")
        }
    }
}
