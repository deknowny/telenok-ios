import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
@preconcurrency import TlkKit
@preconcurrency import TlkKitUI

/// A new screen inside the old navigation (the bridge "new → old"): an old-style screen whose whole content is a kit
/// screen (`TlkScreen`) or the kit's own container (`TlkNavigationContainer`). The old navigation bar, status bar,
/// swipe back and tab bar stay the app's; the kit screen gets the theme as a palette and the space under the bar as
/// insets, and opens screens through this host: kit screens get a host of their own, old screens are pushed as they
/// are (the bridge "old after new").
///
/// The same shape as the S1 chat list tab and the S4 settings panel hosts; they move onto this host in their step 2.
public final class TlkHostedScreen: ViewController, TlkNavigating {
    public let content: UIViewController
    public private(set) var presentationData: Gasutu
    private let updatedPresentationData: Ludadet<Gasutu, Vudakuf>
    private var presentationDataDisposable: Zinetu?
    /// The last layout the old navigation gave this screen: old screens shown inside the kit's container take
    /// theirs from it (`TlkLegacyScreen`).
    public private(set) var lastLayout: Vilenilo?

    public init(content: UIViewController, presentationData: Gasutu, updatedPresentationData: Ludadet<Gasutu, Vudakuf>) {
        self.content = content
        self.presentationData = presentationData
        self.updatedPresentationData = updatedPresentationData

        super.init(navigationBarPresentationData: Zitaralav(presentationData: presentationData))

        self.title = content.title
        self.statusBar.statusBarStyle = presentationData.theme.rootController.statusBarStyle.style
        if let screen = content as? TlkScreen {
            screen.navigation = self
        }
        self.applyPalette()

        self.scrollToTop = { [weak self] in
            guard let self else {
                return
            }
            if let screen = self.content as? TlkScreen {
                screen.scrollToTop()
            } else if let container = self.content as? TlkNavigationContainer, let top = container.top as? TlkScreen {
                top.scrollToTop()
            }
        }

        self.presentationDataDisposable = (updatedPresentationData
        |> deliverOnMainQueue).startStrict(next: { [weak self] presentationData in
            guard let self else {
                return
            }
            let previous = self.presentationData
            self.presentationData = presentationData
            if previous.theme !== presentationData.theme || previous.strings !== presentationData.strings || previous.listsFontSize != presentationData.listsFontSize {
                self.statusBar.statusBarStyle = presentationData.theme.rootController.statusBarStyle.style
                self.navigationBar?.updatePresentationData(Zitaralav(presentationData: presentationData), transition: .immediate)
                self.applyPalette()
            }
        })
    }

    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    deinit {
        self.presentationDataDisposable?.dispose()
    }

    private func applyPalette() {
        let palette = TlkThemeBridge.palette(self.presentationData)
        if let screen = self.content as? TlkScreen {
            screen.update(palette: palette)
        } else if let container = self.content as? TlkNavigationContainer {
            container.update(palette: palette)
        }
        if let screen = self.content as? TlkListScreen {
            screen.list.arrowImage = TlkThemeBridge.arrowImage(self.presentationData.theme)
        }
    }

    override public func loadDisplayNode() {
        self.displayNode = TKDisplayNode()
        self.displayNodeDidLoad()
        self.addChild(self.content)
        self.displayNode.view.insertSubview(self.content.view, at: 0)
        self.content.didMove(toParent: self)
    }

    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        self.lastLayout = layout
        transition.updateFrame(view: self.content.view, frame: CGRect(origin: CGPoint(), size: layout.size))
        let top = self.navigationLayout(layout: layout).navigationFrame.maxY
        let insets = UIEdgeInsets(top: top, left: layout.safeInsets.left, bottom: layout.intrinsicInsets.bottom, right: layout.safeInsets.right)
        if let screen = self.content as? TlkScreen {
            screen.update(insets: insets)
        } else if let container = self.content as? TlkNavigationContainer {
            container.extraInsets = UIEdgeInsets(top: top, left: 0.0, bottom: 0.0, right: 0.0)
        }
    }

    // MARK: TlkNavigating

    public func push(_ screen: UIViewController, animated: Bool) {
        guard let navigationController = self.navigationController as? NavigationController else {
            return
        }
        let controller: ViewController
        if let old = screen as? ViewController {
            controller = old
        } else {
            controller = TlkHostedScreen(content: screen, presentationData: self.presentationData, updatedPresentationData: self.updatedPresentationData)
        }
        navigationController.pushViewController(controller, animated: animated, completion: {})
    }

    public func pop(animated: Bool) {
        let _ = self.navigationController?.popViewController(animated: animated)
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
