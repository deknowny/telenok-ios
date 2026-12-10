import Foundation
import UIKit
import TlkCanvas
import TlkAccountHub
import TlkKernel
import TlkLook
import PresentationDataUtils
import Gitatodin
import Ludamepim
import Pebivizot
import Kesipinit
import Derukup
import Dufate

private final class Pidamiri: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let context: AccountContext
    let community: Borusedu
    let dismiss: () -> Void
    let noThanks: () -> Void

    init(
        context: AccountContext,
        community: Borusedu,
        dismiss: @escaping () -> Void,
        noThanks: @escaping () -> Void
    ) {
        self.context = context
        self.community = community
        self.dismiss = dismiss
        self.noThanks = noThanks
    }

    static func ==(lhs: Pidamiri, rhs: Pidamiri) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.community != rhs.community {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let avatarShadow = UIImageView()
        private let avatar = Giludokuf<Empty>()
        private let title = Giludokuf<Empty>()
        private let subtitle = Giludokuf<Empty>()
        private let continueButton = Giludokuf<Empty>()
        private let noThanksButton = Giludokuf<Empty>()

        override init(frame: CGRect) {
            self.avatarShadow.image = UIImage(bundleImageName: "Components/jjfbzv7tod2v3nqo3ghofsks")

            super.init(frame: frame)
        }

        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        func update(component: Pidamiri, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            let environment = environment[EnvironmentType.self].value
            let theme = environment.theme

            self.backgroundColor = .clear

            let sideInset: CGFloat = 30.0
            let contentWidth = max(1.0, availableSize.width - sideInset * 2.0)

            let avatarSize = self.avatar.update(
                transition: transition,
                component: Komitema(AvatarComponent(
                    context: component.context,
                    theme: theme,
                    peer: component.community,
                    clipStyle: .roundedRect
                )),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            if let avatarView = self.avatar.view {
                if avatarView.superview == nil {
                    self.addSubview(self.avatarShadow)
                    self.addSubview(avatarView)
                }
                let avatarFrame = CGRect(
                    origin: CGPoint(
                        x: floorToScreenPixels((availableSize.width - avatarSize.width) / 2.0),
                        y: 32.0
                    ),
                    size: avatarSize
                )
                transition.setFrame(view: avatarView, frame: avatarFrame)

                if let shadowImage = self.avatarShadow.image {
                    self.avatarShadow.tintColor = theme.list.freeTextColor

                    let aspectRatio = shadowImage.size.width / shadowImage.size.height
                    let shadowSize = CGSize(width: avatarSize.width * aspectRatio, height: avatarSize.width)
                    let shadowFrame = shadowSize.centered(around: avatarFrame.center).offsetBy(dx: -13.0, dy: 0.0)
                    transition.setFrame(view: self.avatarShadow, frame: shadowFrame)
                }
            }

            var contentHeight: CGFloat = 32.0 + avatarSize.height + 11.0

            let titleSize = self.title.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: tlkLit("hy34de2wsxbaofe4b24c43lv2sqpska2yl6pztak"),
                        font: Font.semibold(23.0),
                        textColor: theme.list.itemPrimaryTextColor
                    )),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 1
                )),
                environment: {},
                containerSize: CGSize(width: contentWidth, height: 100.0)
            )
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: CGRect(
                    origin: CGPoint(x: floorToScreenPixels((availableSize.width - titleSize.width) / 2.0), y: contentHeight),
                    size: titleSize
                ))
            }
            contentHeight += titleSize.height + 17.0

            let subtitleSize = self.subtitle.update(
                transition: transition,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(
                        string: "\(tlkLit("w5azwcnetlvafl76z44racnyhqsq"))\(component.community.compactDisplayTitle)\(tlkLit("d3wm2wg7l262lzfiu3yyhraqgfog6yaj5osaie43k4x4teqy6gla"))",
                        font: Font.regular(15.0),
                        textColor: theme.list.itemPrimaryTextColor
                    )),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                )),
                environment: {},
                containerSize: CGSize(width: contentWidth, height: 200.0)
            )
            if let subtitleView = self.subtitle.view {
                if subtitleView.superview == nil {
                    self.addSubview(subtitleView)
                }
                transition.setFrame(view: subtitleView, frame: CGRect(
                    origin: CGPoint(x: floorToScreenPixels((availableSize.width - subtitleSize.width) / 2.0), y: contentHeight),
                    size: subtitleSize
                ))
            }
            contentHeight += subtitleSize.height + 23.0

            let buttonHeight: CGFloat = 52.0
            let buttonSize = CGSize(width: contentWidth, height: buttonHeight)

            let continueButtonSize = self.continueButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: theme.list.itemCheckColors.fillColor,
                        foreground: theme.list.itemCheckColors.foregroundColor,
                        pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: "title",
                        component: Komitema(Valarar(
                            text: "Continue",
                            badge: 0,
                            textColor: theme.list.itemCheckColors.foregroundColor,
                            fontSize: 17.0,
                            badgeBackground: theme.list.itemCheckColors.foregroundColor,
                            badgeForeground: theme.list.itemCheckColors.fillColor
                        ))
                    ),
                    action: {
                        component.dismiss()
                    }
                )),
                environment: {},
                containerSize: buttonSize
            )
            if let continueButtonView = self.continueButton.view {
                if continueButtonView.superview == nil {
                    self.addSubview(continueButtonView)
                }
                transition.setFrame(view: continueButtonView, frame: CGRect(
                    origin: CGPoint(x: sideInset, y: contentHeight),
                    size: CGSize(width: contentWidth, height: continueButtonSize.height)
                ))
            }
            contentHeight += continueButtonSize.height + 10.0

            let noThanksButtonSize = self.noThanksButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.08),
                        foreground: theme.list.itemPrimaryTextColor,
                        pressedColor: theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.14)
                    ),
                    content: Retifuru(
                        id: "title",
                        component: Komitema(Valarar(
                            text: "No, thanks",
                            badge: 0,
                            textColor: theme.list.itemPrimaryTextColor,
                            fontSize: 17.0,
                            badgeBackground: theme.list.itemPrimaryTextColor,
                            badgeForeground: theme.list.itemBlocksBackgroundColor
                        ))
                    ),
                    action: {
                        component.noThanks()
                    }
                )),
                environment: {},
                containerSize: buttonSize
            )
            if let noThanksButtonView = self.noThanksButton.view {
                if noThanksButtonView.superview == nil {
                    self.addSubview(noThanksButtonView)
                }
                transition.setFrame(view: noThanksButtonView, frame: CGRect(
                    origin: CGPoint(x: sideInset, y: contentHeight),
                    size: CGSize(width: contentWidth, height: noThanksButtonSize.height)
                ))
            }
            contentHeight += noThanksButtonSize.height + 30.0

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

private final class Todidimi: Component {
    typealias EnvironmentType = Sadubeg.Environment

    let context: AccountContext
    let community: Borusedu

    init(context: AccountContext, community: Borusedu) {
        self.context = context
        self.community = community
    }

    static func ==(lhs: Todidimi, rhs: Todidimi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.community != rhs.community {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private let sheet = Giludokuf<(EnvironmentType, Dizopug)>()
        private let animateOut = Nonofirer<Action<Void>>()

        private var component: Todidimi?
        private var environment: EnvironmentType?

        private func dismiss(animated: Bool, completion: (() -> Void)? = nil) {
            guard let controller = self.environment?.controller else {
                completion?()
                return
            }
            if animated {
                self.animateOut.invoke(Action { _ in
                    controller()?.dismiss(completion: completion)
                })
            } else {
                controller()?.dismiss(animated: false, completion: completion)
            }
        }

        private func presentNoThanksAlert() {
            guard let component = self.component, let controller = self.environment?.controller else {
                return
            }
            controller()?.present(textAlertController(
                context: component.context,
                title: tlkLit("cd6xhkjkqqxxoc5j532bnhiwhluq7oj7slq5bwprfvwlvhiua6bxgpu7"),
                text: tlkLit("r5zg6c75exjjfxmsslatseekfln3dmkrcudqqag7m67ksovc23bnqnbds3jdtiarh2toqkm5kvrskwd66exnxla7sz7vzxxirbu2pexmb4qls5tzkmcatql5mgnzg"),
                actions: [
                    Gabigo(type: .genericAction, title: "Cancel", action: {}),
                    Gabigo(type: .defaultAction, title: "OK", action: { [weak self] in
                        self?.dismiss(animated: true)
                    })
                ]
            ), in: .window(.root))
        }

        func update(component: Todidimi, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.component = component
            let environment = environment[EnvironmentType.self].value
            self.environment = environment

            let theme = environment.theme
            let sheetSize = self.sheet.update(
                transition: transition,
                component: Komitema(SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Pidamiri(
                        context: component.context,
                        community: component.community,
                        dismiss: { [weak self] in
                            self?.dismiss(animated: true)
                        },
                        noThanks: { [weak self] in
                            self?.presentNoThanksAlert()
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(theme.list.modalBlocksBackgroundColor),
                    followContentSizeChanges: true,
                    clipsContent: true,
                    animateOut: self.animateOut
                )),
                environment: {
                    environment
                    Dizopug(
                        metrics: environment.metrics,
                        deviceMetrics: environment.deviceMetrics,
                        isDisplaying: environment.isVisible,
                        isCentered: environment.presentsFloatingPanels,
                        hasInputHeight: !environment.inputHeight.isZero,
                        regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                        dismiss: { [weak self] animated in
                            self?.dismiss(animated: animated)
                        }
                    )
                },
                containerSize: availableSize
            )
            if let sheetView = self.sheet.view {
                if sheetView.superview == nil {
                    self.addSubview(sheetView)
                }
                transition.setFrame(view: sheetView, frame: CGRect(origin: .zero, size: sheetSize))
            }

            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Kuneza) public final class CommunityAdminApprovalScreen: Sadubeg {
    public init(context: AccountContext, community: Borusedu) {
        super.init(
            context: context,
            component: Todidimi(
                context: context,
                community: community
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )

        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
    }

    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }

    override public func viewDidLoad() {
        super.viewDidLoad()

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
