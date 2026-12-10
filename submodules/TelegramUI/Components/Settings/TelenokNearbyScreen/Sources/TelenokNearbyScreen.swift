import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import Ludamepim
import TlkAccountHub
import Pebivizot
import Dufate
import Rifetup
import Derukup
import TlkLook
import AppBundle
import Fimevuvi
import Fapemib
import TlkNearby

/// The sheet's content (OD-355): an icon, the title and three points, as ArchiveInfoScreen lays out its own. Once the
/// switch is on, the points give way to what the mode does right now: a status line and today's counters.
private final class NearbyInfoContent: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let dateTimeFormat: Fasatezat
    /// nil while the switch is off.
    let status: TlkNearbyStatus?

    init(theme: Totetudes, strings: PresentationStrings, dateTimeFormat: Fasatezat, status: TlkNearbyStatus?) {
        self.theme = theme
        self.strings = strings
        self.dateTimeFormat = dateTimeFormat
        self.status = status
    }

    static func ==(lhs: NearbyInfoContent, rhs: NearbyInfoContent) -> Bool {
        return lhs.theme === rhs.theme && lhs.strings === rhs.strings && lhs.dateTimeFormat == rhs.dateTimeFormat && lhs.status == rhs.status
    }

    private final class Zepikok {
        let icon = Giludokuf<Empty>()
        let text = Giludokuf<Empty>()
    }

    /// One row of the counters: its name on the left, the value on the right, as a Settings row.
    private final class StatRow {
        let title = Giludokuf<Empty>()
        let value = Giludokuf<Empty>()
        let separator = UIView()
    }

    final class Zezivadut: UIView {
        private let iconBackground = UIImageView()
        private let iconForeground = UIImageView()
        private let title = Giludokuf<Empty>()
        private var items: [Zepikok] = []
        private let statusText = Giludokuf<Empty>()
        private let statsBackground = UIView()
        private var rows: [StatRow] = []

        override init(frame: CGRect) {
            super.init(frame: frame)
            self.addSubview(self.iconBackground)
            self.addSubview(self.iconForeground)
            self.statsBackground.layer.cornerRadius = 26.0
            self.statsBackground.layer.cornerCurve = .continuous
            self.statsBackground.clipsToBounds = true
            self.addSubview(self.statsBackground)
        }

        required init?(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }

        func update(component: NearbyInfoContent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let sideInset: CGFloat = 16.0
            let sideIconInset: CGFloat = 40.0
            var contentHeight: CGFloat = 0.0

            let iconSize: CGFloat = 90.0
            if self.iconBackground.image == nil {
                let colors: NSArray = [component.theme.list.itemAccentColor.withMultipliedBrightnessBy(1.15).cgColor, component.theme.list.itemAccentColor.cgColor]
                self.iconBackground.image = generateGradientFilledCircleImage(diameter: iconSize, colors: colors)
            }
            let iconBackgroundFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - iconSize) * 0.5), y: contentHeight), size: CGSize(width: iconSize, height: iconSize))
            transition.setFrame(view: self.iconBackground, frame: iconBackgroundFrame)
            // The radio between phones, not the share arrow: SF Symbols' antenna, the same as the chat list's tip that
            // opens this sheet (ChatListNoticeItem).
            if self.iconForeground.image == nil, let image = UIImage(systemName: "antenna.radiowaves.left.and.right", withConfiguration: UIImage.SymbolConfiguration(pointSize: 40.0, weight: .semibold)) {
                self.iconForeground.image = image.withTintColor(.white, renderingMode: .alwaysOriginal)
                // Decorative: VoiceOver read the symbol's own name («сотовые данные»); the title below says it all.
                self.iconForeground.isAccessibilityElement = false
            }
            if let image = self.iconForeground.image {
                transition.setFrame(view: self.iconForeground, frame: CGRect(origin: CGPoint(x: iconBackgroundFrame.minX + floor((iconBackgroundFrame.width - image.size.width) * 0.5), y: iconBackgroundFrame.minY + floor((iconBackgroundFrame.height - image.size.height) * 0.5)), size: image.size))
            }
            contentHeight += iconSize
            contentHeight += 15.0

            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.Telenok_Nearby_Title, font: Font.semibold(19.0), textColor: component.theme.list.itemPrimaryTextColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 2
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 1000.0)
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) * 0.5), y: contentHeight), size: titleSize))
            }
            contentHeight += titleSize.height

            if let status = component.status {
                for item in self.items {
                    item.icon.view?.removeFromSuperview()
                    item.text.view?.removeFromSuperview()
                }
                self.items.removeAll()
                contentHeight = self.layoutStatus(component: component, status: status, availableSize: availableSize, contentHeight: contentHeight + 6.0, transition: transition)
                return CGSize(width: availableSize.width, height: contentHeight)
            }
            self.statusText.view?.isHidden = true
            self.statsBackground.isHidden = true
            contentHeight += 24.0

            let points: [(icon: String, text: String)] = [
                ("Chat/Context Menu/tx74adtgnkja", component.strings.Telenok_Nearby_Point1),
                ("Chat/Context Menu/lq2xvya", component.strings.Telenok_Nearby_Point2),
                ("Chat/Context Menu/fgld2n3y3i", component.strings.Telenok_Nearby_Point3)
            ]
            for (index, point) in points.enumerated() {
                if index != 0 {
                    contentHeight += 20.0
                }
                let item: Zepikok
                if self.items.count > index {
                    item = self.items[index]
                } else {
                    item = Zepikok()
                    self.items.append(item)
                }
                let iconSize = item.icon.update(
                    transition: .immediate,
                    component: Komitema(BundleIconComponent(
                        name: point.icon,
                        tintColor: component.theme.list.itemAccentColor
                    )),
                    environment: {},
                    containerSize: CGSize(width: 100.0, height: 100.0)
                )
                let textSize = item.text.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: point.text, font: Font.regular(15.0), textColor: component.theme.list.itemPrimaryTextColor)),
                        maximumNumberOfLines: 0,
                        lineSpacing: 0.18
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0 - sideIconInset, height: 1000.0)
                )
                if let iconView = item.icon.view {
                    if iconView.superview == nil {
                        self.addSubview(iconView)
                    }
                    transition.setFrame(view: iconView, frame: CGRect(origin: CGPoint(x: sideInset, y: contentHeight + floor((min(textSize.height, 40.0) - iconSize.height) * 0.5)), size: iconSize))
                }
                if let textView = item.text.view {
                    if textView.superview == nil {
                        self.addSubview(textView)
                    }
                    transition.setFrame(view: textView, frame: CGRect(origin: CGPoint(x: sideInset + sideIconInset, y: contentHeight), size: textSize))
                }
                contentHeight += textSize.height
            }
            return CGSize(width: availableSize.width, height: contentHeight)
        }

        /// The switch is on: a line on what happens now, then the phones around, what this phone carried for others
        /// today and what it may still send through them (the engine's day allowance, `MTRelayStatus`).
        private func layoutStatus(component: NearbyInfoContent, status: TlkNearbyStatus, availableSize: CGSize, contentHeight: CGFloat, transition: Pefopo) -> CGFloat {
            var contentHeight = contentHeight
            let sideInset: CGFloat = 16.0
            let theme = component.theme
            let strings = component.strings

            let statusLine: String
            if status.throughNeighbours {
                statusLine = strings.Telenok_Nearby_StatusThrough
            } else if status.phones > 0 {
                statusLine = strings.Telenok_Nearby_StatusReady
            } else {
                statusLine = strings.Telenok_Nearby_StatusSearching
            }
            let statusSize = self.statusText.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: statusLine, font: Font.regular(15.0), textColor: theme.list.itemSecondaryTextColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.18
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 1000.0)
            )
            if let statusView = self.statusText.view {
                if statusView.superview == nil {
                    self.addSubview(statusView)
                }
                statusView.isHidden = false
                transition.setFrame(view: statusView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - statusSize.width) * 0.5), y: contentHeight), size: statusSize))
            }
            contentHeight += statusSize.height
            contentHeight += 24.0

            let formatting = Fezato(decimalSeparator: component.dateTimeFormat.decimalSeparator, byte: strings.FileSize_B(_:), kilobyte: strings.FileSize_KB(_:), megabyte: strings.FileSize_MB(_:), gigabyte: strings.FileSize_GB(_:))
            let values: [(String, String)] = [
                (strings.Telenok_Nearby_Phones, "\(status.phones)"),
                (strings.Telenok_Nearby_Relayed, dataSizeString(Int64(clamping: status.relayed), formatting: formatting)),
                (strings.Telenok_Nearby_Left, dataSizeString(Int64(clamping: status.allowance), formatting: formatting))
            ]
            let rowHeight: CGFloat = 52.0
            let rowInset: CGFloat = 20.0
            let blockWidth = availableSize.width
            self.statsBackground.isHidden = false
            // A quiet fill over the sheet in either theme, as a grouped block on an iOS sheet.
            self.statsBackground.backgroundColor = theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.06)
            transition.setFrame(view: self.statsBackground, frame: CGRect(origin: CGPoint(x: 0.0, y: contentHeight), size: CGSize(width: blockWidth, height: rowHeight * CGFloat(values.count))))

            for (index, entry) in values.enumerated() {
                let row: StatRow
                if self.rows.count > index {
                    row = self.rows[index]
                } else {
                    row = StatRow()
                    self.rows.append(row)
                    self.statsBackground.addSubview(row.separator)
                }
                let valueSize = row.value.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: entry.1, font: Font.regular(17.0), textColor: theme.list.itemSecondaryTextColor)),
                        maximumNumberOfLines: 1
                    )),
                    environment: {},
                    containerSize: CGSize(width: blockWidth * 0.4, height: rowHeight)
                )
                let titleSize = row.title.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: entry.0, font: Font.regular(17.0), textColor: theme.list.itemPrimaryTextColor)),
                        truncationType: .end,
                        maximumNumberOfLines: 1
                    )),
                    environment: {},
                    containerSize: CGSize(width: blockWidth - rowInset * 2.0 - valueSize.width - 12.0, height: rowHeight)
                )
                let rowY = CGFloat(index) * rowHeight
                if let titleView = row.title.view {
                    if titleView.superview == nil {
                        self.statsBackground.addSubview(titleView)
                    }
                    transition.setFrame(view: titleView, frame: CGRect(origin: CGPoint(x: rowInset, y: rowY + floor((rowHeight - titleSize.height) * 0.5)), size: titleSize))
                }
                if let valueView = row.value.view {
                    if valueView.superview == nil {
                        self.statsBackground.addSubview(valueView)
                    }
                    transition.setFrame(view: valueView, frame: CGRect(origin: CGPoint(x: blockWidth - rowInset - valueSize.width, y: rowY + floor((rowHeight - valueSize.height) * 0.5)), size: valueSize))
                }
                row.separator.backgroundColor = theme.list.itemBlocksSeparatorColor
                row.separator.isHidden = index == 0
                transition.setFrame(view: row.separator, frame: CGRect(origin: CGPoint(x: rowInset, y: rowY), size: CGSize(width: blockWidth - rowInset, height: UIScreenPixel)))
            }
            contentHeight += rowHeight * CGFloat(values.count)
            return contentHeight
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

/// The sheet's body: the content and the "Turn On" button, "Done" once it is on.
private final class NearbySheetContent: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let status: TlkNearbyStatus?
    let turnOn: () -> Void
    let done: () -> Void

    init(status: TlkNearbyStatus?, turnOn: @escaping () -> Void, done: @escaping () -> Void) {
        self.status = status
        self.turnOn = turnOn
        self.done = done
    }

    static func ==(lhs: NearbySheetContent, rhs: NearbySheetContent) -> Bool {
        return lhs.status == rhs.status
    }

    final class Zezivadut: UIView {
        private let content = Giludokuf<Empty>()
        private let button = Giludokuf<Empty>()
        private var component: NearbySheetContent?

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        func update(component: NearbySheetContent, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.component = component
            let environment = environment[EnvironmentType.self].value
            let sideInset: CGFloat = 16.0
            let isOn = component.status != nil

            var contentHeight: CGFloat = 30.0
            let contentSize = self.content.update(
                transition: transition,
                component: Komitema(NearbyInfoContent(theme: environment.theme, strings: environment.strings, dateTimeFormat: environment.dateTimeFormat, status: component.status)),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: availableSize.height)
            )
            if let contentView = self.content.view {
                if contentView.superview == nil {
                    self.addSubview(contentView)
                }
                transition.setFrame(view: contentView, frame: CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: contentSize))
            }
            contentHeight += contentSize.height
            contentHeight += 30.0

            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let buttonSize = self.button.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: environment.theme.list.itemCheckColors.fillColor,
                        foreground: environment.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: environment.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.8)
                    ),
                    content: Retifuru(id: isOn ? "done" : "turnOn", component: Komitema(
                        Valarar(
                            text: isOn ? environment.strings.Common_Done : environment.strings.Telenok_Nearby_TurnOn,
                            badge: 0,
                            textColor: environment.theme.list.itemCheckColors.foregroundColor,
                            badgeBackground: environment.theme.list.itemCheckColors.foregroundColor,
                            badgeForeground: environment.theme.list.itemCheckColors.fillColor
                        )
                    )),
                    isEnabled: true,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let component = self?.component else {
                            return
                        }
                        if component.status != nil {
                            component.done()
                        } else {
                            component.turnOn()
                        }
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0)
            )
            if let buttonView = self.button.view {
                if buttonView.superview == nil {
                    self.addSubview(buttonView)
                }
                transition.setFrame(view: buttonView, frame: CGRect(origin: CGPoint(x: buttonInsets.left, y: contentHeight), size: buttonSize))
            }
            contentHeight += buttonSize.height
            contentHeight += buttonInsets.bottom
            return CGSize(width: availableSize.width, height: contentHeight)
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

/// What the sheet shows now: nil while the switch is off, else the state (TlkNearby.status: the engine's, or the
/// simulated one of the demo and the simulator hook).
private func nearbySheetStatus() -> TlkNearbyStatus? {
    let status = TlkNearby.status
    if TlkNearby.isEnabled() || (TlkNearby.isSimulated && status.enabled) {
        return status
    }
    return nil
}

private final class NearbySheet: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let context: AccountContext
    let turnedOn: (() -> Void)?

    init(context: AccountContext, turnedOn: (() -> Void)?) {
        self.context = context
        self.turnedOn = turnedOn
    }

    static func ==(lhs: NearbySheet, rhs: NearbySheet) -> Bool {
        return lhs.context === rhs.context
    }

    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(Sadubeg.Environment, Dizopug)>()
        private let sheetAnimateOut = Nonofirer<Action<Void>>()
        private var component: NearbySheet?
        private var environment: EnvironmentType?
        private weak var state: Ritovar?
        /// What the content shows; read again on the relay's notifications and every second while open (the
        /// counters move while neighbours carry traffic).
        private var status: TlkNearbyStatus? = nearbySheetStatus()
        private var observers: [NSObjectProtocol] = []
        private var refreshTimer: Timer?

        override init(frame: CGRect) {
            super.init(frame: frame)
            for name in [TlkNearby.stateNotification, TlkNearby.changedNotification] {
                self.observers.append(NotificationCenter.default.addObserver(forName: name, object: nil, queue: .main, using: { [weak self] _ in
                    self?.refreshStatus()
                }))
            }
            self.refreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true, block: { [weak self] _ in
                self?.refreshStatus()
            })
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        deinit {
            self.refreshTimer?.invalidate()
            for observer in self.observers {
                NotificationCenter.default.removeObserver(observer)
            }
        }

        private func refreshStatus() {
            let status = nearbySheetStatus()
            if status != self.status {
                let wasOn = self.status != nil
                self.status = status
                self.state?.updated(transition: wasOn == (status != nil) ? .immediate : .spring(duration: 0.4))
            }
        }

        func update(component: NearbySheet, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            let environment = environment[Sadubeg.Environment.self].value
            self.environment = environment

            let sheetEnvironment = Dizopug(
                metrics: environment.metrics,
                deviceMetrics: environment.deviceMetrics,
                isDisplaying: environment.isVisible,
                isCentered: environment.presentsFloatingPanels,
                hasInputHeight: !environment.inputHeight.isZero,
                regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                dismiss: { [weak self] _ in
                    guard let self, let environment = self.environment else {
                        return
                    }
                    self.sheetAnimateOut.invoke(Action { _ in
                        environment.controller()?.dismiss(completion: nil)
                    })
                }
            )
            let _ = self.sheet.update(
                transition: transition,
                component: Komitema(SheetComponent(
                    content: Komitema(NearbySheetContent(
                        status: self.status,
                        turnOn: { [weak self] in
                            guard let self else {
                                return
                            }
                            // On screen, so iOS asks for Bluetooth and the local network now (TN3179). The sheet stays
                            // and turns into what the mode does now (the phones around, today's counters).
                            TlkNearby.setEnabled(true)
                            self.refreshStatus()
                        },
                        done: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.sheetAnimateOut.invoke(Action { [weak self] _ in
                                environment.controller()?.dismiss(completion: nil)
                                self?.component?.turnedOn?()
                            })
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(environment.theme.actionSheet.opaqueItemBackgroundColor),
                    animateOut: self.sheetAnimateOut
                )),
                environment: {
                    environment
                    sheetEnvironment
                },
                containerSize: availableSize
            )
            if let sheetView = self.sheet.view {
                if sheetView.superview == nil {
                    self.addSubview(sheetView)
                }
                transition.setFrame(view: sheetView, frame: CGRect(origin: CGPoint(), size: availableSize))
            }
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

/// "Messages without internet" (OD-355): opened from the chat list notice; "Turn On" turns the switch on, after which
/// the notice is gone and the switch lives in Settings → Data and Storage.
public final class TelenokNearbyScreen: Sadubeg {
    public init(context: AccountContext, turnedOn: (() -> Void)? = nil) {
        super.init(context: context, component: NearbySheet(context: context, turnedOn: turnedOn), navigationBarAppearance: .none)
        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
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
