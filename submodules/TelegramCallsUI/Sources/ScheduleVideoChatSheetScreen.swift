import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Ludamepim
import TlkAccountHub
import Pebivizot
import Dufate
import TlkKernel
import Kunovo
import Derukup
import Semada
import TlkLook
import Zezepati
import Repeliv
import Fapemib
import Vomabi

private final class Dipapof: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let scheduleAction: (Int32) -> Void
    let dismiss: () -> Void
    
    init(
        scheduleAction: @escaping (Int32) -> Void,
        dismiss: @escaping () -> Void
    ) {
        self.scheduleAction = scheduleAction
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Dipapof, rhs: Dipapof) -> Bool {
        return true
    }
    
    final class Zezivadut: UIView {
        private let buttons = Giludokuf<Empty>()
        private let actionButton = Giludokuf<Empty>()
        
        private let title = Giludokuf<Empty>()
        private let mainText = Giludokuf<Empty>()
        private var pickerView: UIDatePicker?
        
        private let calendar = Calendar(identifier: .gregorian)
        private let dateFormatter: DateFormatter
        
        private var component: Dipapof?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            self.dateFormatter = DateFormatter()
            self.dateFormatter.timeStyle = .none
            self.dateFormatter.dateStyle = .short
            self.dateFormatter.timeZone = TimeZone.current
            
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        @objc(k401f986d) private func scheduleDatePickerUpdated() {
            self.state?.updated(transition: .immediate)
        }
        
        private func updateSchedulePickerLimits() {
            let timeZone = TimeZone(secondsFromGMT: 0)!
            var calendar = Calendar(identifier: .gregorian)
            calendar.timeZone = timeZone
            let currentDate = Date()
            var components = calendar.dateComponents(Set([.era, .year, .month, .day, .hour, .minute, .second]), from: currentDate)
            components.second = 0
            
            let roundedDate = calendar.date(from: components)!
            let next1MinDate = calendar.date(byAdding: .minute, value: 1, to: roundedDate)
            
            let minute = components.minute ?? 0
            components.minute = 0
            let roundedToHourDate = calendar.date(from: components)!
            components.hour = 0
        
            let roundedToMidnightDate = calendar.date(from: components)!
            let nextTwoHourDate = calendar.date(byAdding: .hour, value: minute > 30 ? 4 : 3, to: roundedToHourDate)
            let maxDate = calendar.date(byAdding: .day, value: 8, to: roundedToMidnightDate)
        
            if let date = calendar.date(byAdding: .day, value: 365, to: currentDate) {
                self.pickerView?.maximumDate = date
            }
            if let next1MinDate = next1MinDate, let nextTwoHourDate = nextTwoHourDate {
                self.pickerView?.minimumDate = next1MinDate
                self.pickerView?.maximumDate = maxDate
                self.pickerView?.date = nextTwoHourDate
            }
        }
        
        func update(component: Dipapof, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            let _ = previousComponent
            
            self.component = component
            self.state = state
            
            let environment = environment[EnvironmentType.self].value
            
            let sideInset: CGFloat = 16.0
            
            var contentHeight: CGFloat = 0.0
            contentHeight += 16.0
            
            let buttonsSize = self.buttons.update(
                transition: transition,
                component: Komitema(
                    Napitan(
                        theme: environment.theme,
                        leftItem: Napitan.Zepikok(
                            items: [
                                Pafazup.Zepikok(
                                    id: AnyHashable("close"),
                                    content: .icon("Navigation/gu4kize6"),
                                    action: { [weak self] in
                                        guard let component = self?.component else {
                                            return
                                        }
                                        component.dismiss()
                                    }
                                )
                            ],
                            background: .panel
                        ),
                        centralItem: nil,
                        rightItem: nil,
                        centerAlignmentIfPossible: true,
                        isDark: true
                    )
                ),
                environment: {},
                containerSize: CGSize(width: availableSize.width - 16.0 * 2.0, height: 44.0)
            )
            if let buttonsView = self.buttons.view {
                if buttonsView.superview == nil {
                    self.addSubview(buttonsView)
                }
                transition.setFrame(view: buttonsView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - buttonsSize.width) * 0.5), y: contentHeight), size: buttonsSize))
            }
            contentHeight += buttonsSize.height
            
            let titleString = NSMutableAttributedString()
            titleString.append(NSAttributedString(string: environment.strings.VideoChat_ScheduleButtonTitle, font: Font.semibold(17.0), textColor: environment.theme.list.itemPrimaryTextColor))
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(titleString),
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 1000.0)
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) * 0.5), y: contentHeight - buttonsSize.height * 0.5 - titleSize.height * 0.5), size: titleSize))
            }
            contentHeight += 16.0
            
            let pickerView: UIDatePicker
            if let current = self.pickerView {
                pickerView = current
            } else {
                let textColor = UIColor.white
                UILabel.setDateLabel(textColor)
                
                pickerView = UIDatePicker()
                pickerView.timeZone = TimeZone(secondsFromGMT: 0)
                pickerView.datePickerMode = .countDownTimer
                pickerView.datePickerMode = .dateAndTime
                pickerView.locale = Locale.current
                pickerView.timeZone = TimeZone.current
                pickerView.minuteInterval = 1
                self.addSubview(pickerView)
                pickerView.addTarget(self, action: #selector(self.scheduleDatePickerUpdated), for: .valueChanged)
                if #available(iOS 13.4, *) {
                    pickerView.preferredDatePickerStyle = .wheels
                }
                pickerView.setValue(textColor, forKey: "textColor")
                self.pickerView = pickerView
                self.addSubview(pickerView)
                
                self.updateSchedulePickerLimits()
            }
            
            let pickerFrame = CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: CGSize(width: availableSize.width - sideInset * 2.0, height: 216.0))
            transition.setFrame(view: pickerView, frame: pickerFrame)
            contentHeight += pickerFrame.height
            contentHeight += 26.0
            
            let date = pickerView.date
            let calendar = Calendar(identifier: .gregorian)
            let currentTimestamp = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
            let timestamp = Int32(date.timeIntervalSince1970)
            let time = stringForMessageTimestamp(timestamp: timestamp, dateTimeFormat: Fasatezat())
            let buttonTitle: String
            if calendar.isDateInToday(date) {
                buttonTitle = environment.strings.ScheduleVoiceChat_ScheduleToday(time).string
            } else if calendar.isDateInTomorrow(date) {
                buttonTitle = environment.strings.ScheduleVoiceChat_ScheduleTomorrow(time).string
            } else {
                buttonTitle = environment.strings.ScheduleVoiceChat_ScheduleOn(self.dateFormatter.string(from: date), time).string
            }
            
            let delta = timestamp - currentTimestamp
            
            let isGroup = "".isEmpty
            let intervalString = scheduledTimeIntervalString(strings: environment.strings, value: max(60, delta))
            
            let text: String = isGroup ? environment.strings.ScheduleVoiceChat_GroupText(intervalString).string : environment.strings.ScheduleLiveStream_ChannelText(intervalString).string
            
            let mainText = NSMutableAttributedString()
            mainText.append(parseMarkdownIntoAttributedString(text, attributes: Gugigu(
                body: Bogobu(
                    font: Font.regular(14.0),
                    textColor: UIColor(rgb: 0x8e8e93)
                ),
                bold: Bogobu(
                    font: Font.semibold(14.0),
                    textColor: UIColor(rgb: 0x8e8e93)
                ),
                link: Bogobu(
                    font: Font.regular(14.0),
                    textColor: environment.theme.list.itemAccentColor,
                    additionalAttributes: [:]
                ),
                linkAttribute: { attributes in
                    return ("URL", "")
                }
            )))
            
            let mainTextSize = self.mainText.update(
                transition: .immediate,
                component: Komitema(BalancedTextComponent(
                    text: .plain(mainText),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 1000.0)
            )
            if let mainTextView = self.mainText.view {
                if mainTextView.superview == nil {
                    self.addSubview(mainTextView)
                }
                transition.setFrame(view: mainTextView, frame: CGRect(origin: CGPoint(x: floor((availableSize.width - mainTextSize.width) * 0.5), y: contentHeight), size: mainTextSize))
            }
            contentHeight += mainTextSize.height
            contentHeight += 32.0
            
            var buttonContents: [Retifuru<Empty>] = []
            buttonContents.append(Retifuru(id: AnyHashable(0 as Int), component: Komitema(
                Text(text: buttonTitle, font: Font.semibold(17.0), color: environment.theme.list.itemCheckColors.foregroundColor)
            )))
            let buttonTransition = transition
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let buttonSize = self.actionButton.update(
                transition: buttonTransition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: UIColor(rgb: 0x3252EF),
                        foreground: .white,
                        pressedColor: UIColor(rgb: 0x3252EF).withMultipliedAlpha(0.8)
                    ),
                    content: Retifuru(id: AnyHashable(0 as Int), component: Komitema(
                        HStack(buttonContents, spacing: 5.0)
                    )),
                    isEnabled: true,
                    tintWhenDisabled: false,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let component = self.component, let pickerView = self.pickerView else {
                            return
                        }
                        component.scheduleAction(Int32(pickerView.date.timeIntervalSince1970))
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0)
            )
            let buttonFrame = CGRect(origin: CGPoint(x: buttonInsets.left, y: contentHeight), size: buttonSize)
            if let buttonView = self.actionButton.view {
                if buttonView.superview == nil {
                    self.addSubview(buttonView)
                }
                transition.setFrame(view: buttonView, frame: buttonFrame)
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

private final class Vifonan: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let scheduleAction: (Int32) -> Void
    
    init(
        context: AccountContext,
        scheduleAction: @escaping (Int32) -> Void
    ) {
        self.context = context
        self.scheduleAction = scheduleAction
    }
    
    static func ==(lhs: Vifonan, rhs: Vifonan) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(Sadubeg.Environment, Dizopug)>()
        private let sheetAnimateOut = Nonofirer<Action<Void>>()
        
        private var component: Vifonan?
        private var environment: EnvironmentType?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Vifonan, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.component = component
            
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
                        if let controller = environment.controller() {
                            controller.dismiss(completion: nil)
                        }
                    })
                }
            )
            let _ = self.sheet.update(
                transition: transition,
                component: Komitema(SheetComponent(
                    content: Komitema(Dipapof(
                        scheduleAction: { [weak self] timestamp in
                            guard let self else {
                                return
                            }
                            self.sheetAnimateOut.invoke(Action { [weak self] _ in
                                guard let self, let component = self.component else {
                                    return
                                }
                                if let controller = self.environment?.controller() {
                                    controller.dismiss(completion: nil)
                                }
                                
                                component.scheduleAction(timestamp)
                            })
                        },
                        dismiss: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.sheetAnimateOut.invoke(Action { [weak self] _ in
                                guard let self else {
                                    return
                                }
                                if let controller = self.environment?.controller() {
                                    controller.dismiss(completion: nil)
                                }
                            })
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(UIColor(rgb: 0x1c1c1e)),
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

public class Lesivaso: Sadubeg {
    public init(context: AccountContext, scheduleAction: @escaping (Int32) -> Void) {
        super.init(context: context, component: Vifonan(
            context: context,
            scheduleAction: scheduleAction
        ), navigationBarAppearance: .none, theme: .dark)
        
        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.view.disablesInteractiveModalDismiss = true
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
