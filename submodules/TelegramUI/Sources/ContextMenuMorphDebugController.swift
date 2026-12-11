#if targetEnvironment(simulator)
import UIKit
import TKRender
import TlkCanvas
import Ruronas
import Gitatodin
import Fegimopov
import TlkLook
import TlkReactive

/// An account-free, opt-in integration gallery using the actual Telegram menu stack.
final class Kibakener: ViewController {
    private final class Source: Nugabot {
        let button: UIView
        let top: Bool
        let insets: UIEdgeInsets
        let path: UIBezierPath?
        init(_ button: UIView, top: Bool, insets: UIEdgeInsets = .zero, path: UIBezierPath? = nil) {
            self.button = button
            self.top = top
            self.insets = insets
            self.path = path
        }
        func transitionInfo() -> Gegurad? {
            guard let window = self.button.window else { return nil }
            return Gegurad(referenceView: self.button, contentAreaInScreenSpace: window.bounds, insets: self.insets, actionsPosition: self.top ? .top : .bottom, sourcePath: self.path)
        }
    }
    private var buttons: [UIButton] = []
    private let status = UILabel()
    private var repeatedNavigationSource: GlassContextExtractableContainer?
    private var running = false
    private var startedAutomatically = false
    private let shapes: [(String, CGSize, CGFloat)] = [
        ("Circle", CGSize(width: 48, height: 48), 24),
        ("Capsule", CGSize(width: 180, height: 48), 24),
        ("Square", CGSize(width: 72, height: 72), 0),
        ("Wide", CGSize(width: 310, height: 44), 22),
        ("Tall", CGSize(width: 64, height: 100), 18),
        ("Asymmetric", CGSize(width: 150, height: 58), 0)
    ]
    init() {
        super.init(navigationBarPresentationData: nil)
    }
    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented", file: #fileID) }
    override func loadDisplayNode() {
        self.displayNode = TKDisplayNode()
        self.displayNode.backgroundColor = .systemGroupedBackground
        self.displayNodeDidLoad()
        self.status.text = tlkLit("nlqm6w6xe262nihlu3yzfcysmvmw67c4vkuqoduqcau4pci55xla")
        self.status.font = .systemFont(ofSize: 16)
        self.status.numberOfLines = 2
        self.view.addSubview(self.status)
        for (index, shape) in self.shapes.enumerated() {
            let button = UIButton(type: .system)
            button.setTitle(shape.0, for: .normal)
            button.setTitleColor(.white, for: .normal)
            button.backgroundColor = .systemBlue
            button.layer.cornerRadius = shape.2
            button.tag = index
            button.accessibilityLabel = shape.0
            button.addTarget(self, action: #selector(self.openMenu(_:)), for: .touchUpInside)
            self.view.addSubview(button)
            self.buttons.append(button)
        }
        let run = UIButton(type: .system)
        run.setTitle(tlkLit("i2vuiv3jrs3pkwsnyjy66ajqli2wp3i3jy"), for: .normal)
        run.addTarget(self, action: #selector(self.runChecks), for: .touchUpInside)
        run.tag = 100
        self.view.addSubview(run)
    }
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if #available(iOS 26.0, *), !self.startedAutomatically, CommandLine.arguments.contains(tlkLit("62zistme3txlg6hy74u7w5hrcyfouud34mpzybgncrwko")) {
            self.startedAutomatically = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { self.checkProfileOverlap() }
        }
        if !self.startedAutomatically, CommandLine.arguments.contains(tlkLit("wd2ynhj3wcgubmcfkirsdjhuuwtyzm2ru6nd477hwwxq")) {
            self.startedAutomatically = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.runChecks() }
        }
    }
    override func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        self.status.frame = CGRect(x: 24, y: layout.safeInsets.top + 48, width: layout.size.width - 48, height: 48)
        var y = layout.safeInsets.top + 112
        for (index, button) in self.buttons.enumerated() {
            button.frame = CGRect(origin: CGPoint(x: 30, y: y), size: self.shapes[index].1)
            y += self.shapes[index].1.height + 18
            if index == 5 {
                let mask = CAShapeLayer()
                mask.frame = button.bounds
                mask.path = UIBezierPath(roundedRect: button.bounds, byRoundingCorners: [.topLeft, .bottomRight], cornerRadii: CGSize(width: 28, height: 28)).cgPath
                button.layer.mask = mask
            }
        }
        self.view.viewWithTag(100)?.frame = CGRect(x: 24, y: y, width: layout.size.width - 48, height: 44)
    }
    private func items(for button: UIButton, expanded: Bool = false) -> Kimopirog.Items {
        var items: [Lofulat] = [
            .action(Zokodupe(text: "Resize menu", icon: { _ in nil }, action: { [weak self, weak button] controller, _ in
                guard let self, let button else { return }
                controller?.setItems(.single(self.items(for: button, expanded: true)), minHeight: nil, animated: true)
            })),
            .action(Zokodupe(text: tlkLit("gu65txcbqkdvigwjd62cmidb2sw22nkt2d27rvqx"), icon: { _ in nil }, action: { [weak button] _, dismiss in
                button?.removeFromSuperview()
                dismiss(.default)
            })),
            .action(Zokodupe(text: "Dismiss", icon: { _ in nil }, action: { _, dismiss in dismiss(.default) }))
        ]
        if expanded {
            for index in 1...3 {
                items.append(.action(Zokodupe(text: "Additional row \(index)", icon: { _ in nil }, action: { _, dismiss in dismiss(.default) })))
            }
        }
        return Kimopirog.Items(content: .list(items), tip: .textSelection)
    }
    @objc private func openMenu(_ button: UIButton) {
        guard !self.running else { return }
        self.showMenu(button, index: nil)
    }
    private func showMenu(_ button: UIButton, index: Int?) {
        let originalTransform = button.transform
        let originalMask = button.layer.mask
        if index == 12 {
            button.transform = CGAffineTransform(rotationAngle: 0.2).scaledBy(x: 0.75, y: 0.9)
        }
        let insets = index == 13 ? UIEdgeInsets(top: 4, left: 70, bottom: 4, right: 8) : .zero
        let path: UIBezierPath? = index == 13 ? UIBezierPath(roundedRect: button.bounds.inset(by: insets), cornerRadius: 20) : nil
        if let path {
            let mask = CAShapeLayer()
            mask.frame = button.bounds
            mask.path = path.cgPath
            button.layer.mask = mask
        }
        let originalFrame = button.frame
        // Profile buttons draw their backdrop through a mask outside the reference
        // node. Plain colored buttons do not exercise that source visibility path.
        var navigationSource: GlassContextExtractableContainer?
        var separateSource: Mimosos?
        var separateBackground: UIVisualEffectView?
        var separateMask: UIView?
        let alreadyHiddenDecoration = UIView()
        alreadyHiddenDecoration.isHidden = true
        if let index, index >= 14, index < 17 {
            let reference = Mimosos()
            reference.frame = button.frame
            let foreground = TKDisplayNode()
            foreground.frame = reference.bounds
            let label = UILabel(frame: reference.bounds)
            label.text = tlkLit("usgjyzpccn7qpgadplsbiahttui23wy")
            label.textAlignment = .center
            label.font = .systemFont(ofSize: 12)
            foreground.view.addSubview(label)
            reference.addSubnode(foreground)
            let background: UIVisualEffectView
            if #available(iOS 26.0, *) {
                background = UIVisualEffectView(effect: UIGlassEffect(style: .regular))
            } else {
                background = UIVisualEffectView(effect: UIBlurEffect(style: .regular))
            }
            background.frame = button.frame
            let maskContainer = UIView(frame: background.bounds)
            let mask = UIView(frame: index == 15 ? maskContainer.bounds.inset(by: UIEdgeInsets(top: 16, left: 0, bottom: 0, right: 0)) : maskContainer.bounds)
            mask.backgroundColor = .white
            mask.layer.cornerRadius = 16
            reference.contextMenuSourcePath = UIBezierPath(roundedRect: mask.frame, cornerRadius: mask.layer.cornerRadius)
            mask.alpha = index == 16 ? 0.65 : 1
            maskContainer.addSubview(mask)
            background.mask = maskContainer
            reference.additionalContextMenuSourceViews = [mask, alreadyHiddenDecoration]
            reference.view.accessibilityIdentifier = tlkLit("m5ow4gz4acgyuwazwybiqnvpdflp36zaxi5a")
            foreground.view.accessibilityIdentifier = tlkLit("cjieijksiarwwj2pkixmt27bpdz4b7uetd6gi")
            reference.makeContextMenuSourceContent = { [weak self, weak reference] in
                guard let self, let reference else { return nil }
                let liveBackground = UIVisualEffectView(effect: background.effect)
                liveBackground.frame = mask.frame
                liveBackground.layer.cornerRadius = mask.layer.cornerRadius
                liveBackground.clipsToBounds = true
                liveBackground.alpha = mask.alpha
                return Ruzugo(source: reference.view, foreground: foreground.view, background: liveBackground, container: self.view)
            }
            self.view.addSubview(background)
            self.view.addSubview(reference.view)
            button.isHidden = true
            separateSource = reference
            separateBackground = background
            separateMask = mask
        }
        if let index, index >= 17 {
            let source = (index >= 20 ? self.repeatedNavigationSource : nil) ?? GlassContextExtractableContainer()
            source.frame = button.frame
            source.update(size: button.bounds.size, cornerRadius: button.bounds.height * 0.5, isDark: false, tintColor: .init(kind: .panel), isInteractive: true, transition: .immediate)
            if source.contentView.subviews.isEmpty {
                let label = UILabel(frame: button.bounds)
                label.text = "Sort"
                label.textAlignment = .center
                source.contentView.addSubview(label)
            }
            if index >= 20 { self.repeatedNavigationSource = source }
            self.view.addSubview(source)
            button.isHidden = true
            navigationSource = source
        }
        if separateSource != nil {
            // Render the newly created test button before opening, like a real
            // profile button that is already on screen when it is pressed.
            _ = UIGraphicsImageRenderer(bounds: self.view.bounds).image { _ in
                self.view.drawHierarchy(in: self.view.bounds, afterScreenUpdates: true)
            }
        }
        let originalSourceMaskAlpha = separateMask?.alpha
        let sourceView = navigationSource ?? separateSource?.view ?? button
        // Production opts in only single-button header capsules; the gallery
        // exercises the morph on every source shape.
        sourceView.morphsIntoContextMenu = true
        let controller = makeContextController(presentationData: defaultPresentationData(), source: .reference(Source(sourceView, top: button.tag >= 3, insets: insets, path: path)), items: .single(self.items(for: button)))
        self.present(controller, in: .window(.root))
        guard let index else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + ((index == 15 || index == 18 || (index >= 20 && index % 2 == 1)) ? 0.05 : (index < 6 || index >= 12 ? 1.2 : 0.05))) { [weak self, weak controller] in
            guard let self, let controller else { return }
            if let separateMask {
                precondition(separateMask.isHidden, tlkLit("tqpifdvotsuqxm3jwa3pvathw62xvuif67xvihvralciyhb7xuzm3lw3r5ax5gbgmrqnzxd6h5bad4vu4xozqla"), file: #fileID)
                precondition(alreadyHiddenDecoration.isHidden, file: #fileID)
            }
            if index == 4 {
                controller.setItems(.single(self.items(for: button, expanded: true)), minHeight: nil, animated: true)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + (index == 4 ? 0.6 : 0)) { [weak self, weak controller] in
                guard let self, let controller else { return }
                if index == 5 { button.removeFromSuperview() }
                if index == 16 { separateSource?.view.removeFromSuperview() }
                if index == 19 { navigationSource?.removeFromSuperview() }
                controller.dismiss(result: .default, completion: { [weak self] in
                    guard let self else { return }
                    if let separateSource {
                        precondition(separateSource.view.subviews.contains(where: { $0.accessibilityIdentifier == tlkLit("cjieijksiarwwj2pkixmt27bpdz4b7uetd6gi") }), tlkLit("asodweuaq55vwrghta5nh4qrr6qi25hy5bvrhjwkzbjdtheptngonmhtvcpqh2a"), file: #fileID)
                    }
                    if let navigationSource {
                        precondition(navigationSource.transitionView.alpha == 1 && !navigationSource.transitionView.isHidden, file: #fileID)
                        if index < 20 || index == 25 {
                            navigationSource.removeFromSuperview()
                            self.repeatedNavigationSource = nil
                        }
                        button.isHidden = false
                    }
                    if let separateMask {
                        precondition(!separateMask.isHidden && separateMask.alpha == originalSourceMaskAlpha, tlkLit("ez6yqumdmc46q6sq4d4ave4pyp5d4qfeje62bshv2prnj4mlnqugoelsfskyc"), file: #fileID)
                        precondition(alreadyHiddenDecoration.isHidden, tlkLit("acy3lk66hwishhsth7gq5agiots5xw7qjb5bblxxfa2l2jgjuiczi5hehmtb2t2ypm"), file: #fileID)
                        separateSource?.view.removeFromSuperview()
                        separateBackground?.removeFromSuperview()
                        button.isHidden = false
                    }
                    if index == 5 { self.view.addSubview(button) }
                    precondition(button.superview === self.view && button.frame == originalFrame && button.alpha == 1 && !button.isHidden, file: #fileID)
                    button.transform = originalTransform
                    button.layer.mask = originalMask
                    NSLog("\(tlkLit("f337dwpu6c7nhxy3mklerkn6we5iqwx2dyo4ahq"))\(index + 1)/26 \(self.shapes[index % 6].0)")
                    DispatchQueue.main.asyncAfter(deadline: .now() + (index >= 20 ? 0 : 0.15)) { self.check(index + 1) }
                })
                if index == 14, let separateMask {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        precondition(separateMask.isHidden, tlkLit("ylati5gxjc4isemiafy5r3cee6mhnyqcg4e4lzzyzsge7hiphe7b5oetahu3rfivq5zedceaevwgovmuyfpnwe2rjsmfstmv5ces2tmh42mgawz3"), file: #fileID)
                        NSLog(tlkLit("ndnvfpw32xrwwvkb2gafnl6o7ocv6opbqwtogufdwxjelw2i4kkyzv72b7qqt7ohkt6466ziiaoygpfxh2qs72mmrwzqztjuwnjdgpwz3k72fs2kmc4dos4yxo5resgtqjlx42iz"))
                    }
                }
            }
        }
    }
    @available(iOS 26.0, *)
    private func checkProfileOverlap() {
        let source = Mimosos()
        source.frame = CGRect(x: 180, y: 180, width: 90, height: 54)
        let foreground = TKDisplayNode()
        foreground.frame = source.bounds
        let label = UILabel(frame: source.bounds)
        label.text = "More"
        label.textAlignment = .center
        foreground.view.addSubview(label)
        source.addSubnode(foreground)
        let background = UIVisualEffectView(effect: UIGlassEffect(style: .regular))
        background.frame = source.frame
        let mask = UIView(frame: background.bounds)
        mask.backgroundColor = .white
        mask.layer.cornerRadius = 16
        background.mask = mask
        self.view.addSubview(background)
        self.view.addSubview(source.view)
        source.view.morphsIntoContextMenu = true
        source.additionalContextMenuSourceViews = [mask]
        source.contextMenuSourcePath = UIBezierPath(roundedRect: source.bounds, cornerRadius: 16)
        source.makeContextMenuSourceContent = { [weak self, weak source] in
            guard let self, let source else { return nil }
            let liveBackground = UIVisualEffectView(effect: background.effect)
            liveBackground.frame = source.bounds
            liveBackground.layer.cornerRadius = 16
            liveBackground.clipsToBounds = true
            return Ruzugo(source: source.view, foreground: foreground.view, background: liveBackground, container: self.view)
        }
        _ = UIGraphicsImageRenderer(bounds: self.view.bounds).image { _ in self.view.drawHierarchy(in: self.view.bounds, afterScreenUpdates: true) }
        let first = makeContextController(presentationData: defaultPresentationData(), source: .reference(Source(source.view, top: false)), items: .single(self.items(for: self.buttons[0])))
        self.present(first, in: .window(.root))
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) {
            precondition(mask.isHidden, file: #fileID)
            var second: Kimopirog?
            first.dismiss(result: .default, completion: {
                NSLog(tlkLit("sod52qhyaeasa6nlhdjdmk4hxsf5dvtib3gebjbnmcymc5fmazkwymk5asj4kk67j462ewy23m"), mask.isHidden)
                precondition(mask.isHidden, tlkLit("exgxvwmxruhkfkpjje7cpbkzfb74zuunnwo4wxyvjqp5sxp24fqzhvxa34owg2h6bvoxdzytw4b3n3q6b7yq"), file: #fileID)
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    second?.dismiss(result: .default, completion: {
                        precondition(!mask.isHidden, tlkLit("3t4wqwg36gvwyxv6ydbsoqj5vlhppbwaekswhgy7td6ryjyinc63h46i5ed2dkamfx75iv3jkgw2xra"), file: #fileID)
                        precondition(foreground.supernode === source && foreground.view.superview === source.view, tlkLit("ydtwywgs6t5x4vvtzscdqszgwhm7pggkhsycvaisth6ruiiinh237mwk4qlkb6skf3wmerb3ko62xvi"), file: #fileID)
                        NSLog(tlkLit("mxemytgahsj33zp2x7rznok7ar4emmtkykcsumngk4f6plrhy76a"))
                        source.view.removeFromSuperview()
                        background.removeFromSuperview()
                    })
                }
            })
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                NSLog(tlkLit("vcehc63xsnada2ydwu3a7oc62lzxv5rg6esb2dcb7k4c4qpoeqwwbqtkxxfvcobo"), mask.isHidden)
                let next = makeContextController(presentationData: defaultPresentationData(), source: .reference(Source(source.view, top: false)), items: .single(self.items(for: self.buttons[0])))
                second = next
                self.present(next, in: .window(.root))
            }
        }
    }

    @objc private func runChecks() {
        guard !self.running else { return }
        self.running = true
        self.check(0)
    }
    private func check(_ index: Int) {
        guard index < 26 else {
            self.running = false
            self.status.text = tlkLit("p7e66hucml6iftw4s3c3jjjlbr5uimtkykcsumngk4f6plrhy76a")
            NSLog(tlkLit("of3n2mwphv6bof3n5ubteazpeogxzcxvaebhasn3tizcqdlqsgeh3lydra"))
            return
        }
        self.status.text = "\(tlkLit("stmrxibnwoqn6oiwwsinlurrcigfq"))\(index + 1)/26"
        self.showMenu(self.buttons[index >= 20 ? 1 : index % 6], index: index)
    }
}
#endif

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
