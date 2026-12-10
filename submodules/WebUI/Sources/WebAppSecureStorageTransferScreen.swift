import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import Fapemib
import Repeliv
import TlkLook
import Zezepati
import Ludamepim
import Pebivizot
import Fimevuvi
import Derukup
import Dufate
import Refazatos
import Latebali
import TlkAccountHub
import Dedopageb
import Nivudolus

private final class Bibipefo: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peer: Borusedu
    let existingKeys: [Mopozi.Rekovam]
    let completion: (String) -> Void
    let dismiss: () -> Void
    
    init(
        context: AccountContext,
        peer: Borusedu,
        existingKeys: [Mopozi.Rekovam],
        completion: @escaping (String) -> Void,
        dismiss: @escaping () -> Void
    ) {
        self.context = context
        self.peer = peer
        self.existingKeys = existingKeys
        self.completion = completion
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Bibipefo, rhs: Bibipefo) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.existingKeys != rhs.existingKeys {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        var selectedUuid: String?
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(MultilineTextComponent.self)
        let avatar = Child(AvatarComponent.self)
        let text = Child(MultilineTextComponent.self)
        let keys = Child(ListSectionComponent.self)
        let button = Child(ButtonComponent.self)
                        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let component = context.component
            let state = context.state
            
            let theme = environment.theme.withModalBlocksBackground()
            let strings = environment.strings
            
            let sideInset: CGFloat = 16.0 + environment.safeInsets.left
            let textSideInset: CGFloat = 32.0 + environment.safeInsets.left
            
            let titleFont = Font.semibold(17.0)
            let textFont = Font.regular(13.0)
            let boldTextFont = Font.semibold(13.0)
            let textColor = theme.actionSheet.primaryTextColor
        
            var contentSize = CGSize(width: context.availableSize.width, height: 38.0)
        
            let closeButton = closeButton.update(
                component: GlassBarButtonComponent(
                    size: CGSize(width: 44.0, height: 44.0),
                    backgroundColor: nil,
                    isDark: theme.overallDarkAppearance,
                    state: .glass,
                    component: Retifuru(id: "close", component: Komitema(
                        BundleIconComponent(
                            name: "Navigation/gu4kize6",
                            tintColor: theme.chat.inputPanel.panelControlColor
                        )
                    )),
                    action: { _ in
                        component.dismiss()
                    }
                ),
                availableSize: CGSize(width: 44.0, height: 44.0),
                transition: .immediate
            )
            context.add(closeButton
                .position(CGPoint(x: 16.0 + closeButton.size.width / 2.0, y: 16.0 + closeButton.size.height / 2.0))
            )
                        
            let title = title.update(
                component: MultilineTextComponent(
                    text: .plain(NSAttributedString(string: strings.WebApp_ImportData_Title, font: titleFont, textColor: textColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 1,
                    lineSpacing: 0.1
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height))
            )
            contentSize.height += title.size.height
            contentSize.height += 16.0
            
            let avatar = avatar.update(
                component: AvatarComponent(
                    context: component.context,
                    peer: component.peer,
                    size: CGSize(width: 80.0, height: 80.0)
                ),
                availableSize: CGSize(width: 80.0, height: 80.0),
                transition: .immediate
            )
            context.add(avatar
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + avatar.size.height / 2.0))
            )
            contentSize.height += avatar.size.height
            contentSize.height += 22.0
            
            let text = text.update(
                component: MultilineTextComponent(
                    text: .markdown(
                        text: strings.WebApp_ImportData_Description(component.peer.compactDisplayTitle).string,
                        attributes: Gugigu(
                            body: Bogobu(font: textFont, textColor: textColor),
                            bold: Bogobu(font: boldTextFont, textColor: textColor),
                            link: Bogobu(font: textFont, textColor: textColor),
                            linkAttribute: { _ in return nil }
                        )
                    ),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 0,
                    lineSpacing: 0.2
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(text
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + text.size.height / 2.0))
            )
            contentSize.height += text.size.height
            contentSize.height += 29.0
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            
            var items: [Retifuru<Empty>] = []
            for key in component.existingKeys {
                var titleComponents: [Retifuru<Empty>] = []
                titleComponents.append(
                    Retifuru(id: AnyHashable(0), component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: key.accountName,
                            font: Font.semibold(presentationData.listsFontSize.itemListBaseFontSize),
                            textColor: environment.theme.list.itemPrimaryTextColor
                        )),
                        maximumNumberOfLines: 1
                    )))
                )
                titleComponents.append(
                    Retifuru(id: AnyHashable(1), component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: strings.WebApp_ImportData_CreatedOn(stringForMediumCompactDate(timestamp: key.timestamp, strings: strings, dateTimeFormat: environment.dateTimeFormat)).string,
                            font: Font.regular(floor(presentationData.listsFontSize.itemListBaseFontSize * 15.0 / 17.0)),
                            textColor: environment.theme.list.itemSecondaryTextColor
                        )),
                        maximumNumberOfLines: 1
                    )))
                )
                items.append(Retifuru(id: key.uuid, component: Komitema(ListActionItemComponent(
                    theme: theme,
                    style: .glass,
                    title: Komitema(VStack(titleComponents, alignment: .left, spacing: 3.0)),
                    contentInsets: UIEdgeInsets(top: 10.0, left: 0.0, bottom: 10.0, right: 0.0),
                    leftIcon: .check(ListActionItemComponent.Zodusana.Gulukibu(isSelected: key.uuid == state.selectedUuid, isEnabled: true, toggle: nil)),
                    accessory: nil,
                    action: { [weak state] _ in
                        if let state {
                            state.selectedUuid = key.uuid
                            state.updated(transition: .spring(duration: 0.3))
                        }
                    }
                ))))
            }
            
            let keys = keys.update(
                component: ListSectionComponent(
                    theme: environment.theme,
                    style: .glass,
                    header: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(
                            string: strings.WebApp_ImportData_AccountHeader.uppercased(),
                            font: Font.regular(presentationData.listsFontSize.itemListBaseHeaderFontSize),
                            textColor: environment.theme.list.freeTextColor
                        )),
                        maximumNumberOfLines: 0
                    )),
                    footer: nil,
                    items: items
                ),
                availableSize: CGSize(width: context.availableSize.width - sideInset * 2.0, height: 1000.0),
                transition: context.transition
            )
            context.add(keys
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + keys.size.height / 2.0))
            )
            contentSize.height += keys.size.height
            contentSize.height += 24.0
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 52.0, sideInset: 30.0)
            let button = button.update(
                component: ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: theme.list.itemCheckColors.fillColor,
                        foreground: theme.list.itemCheckColors.foregroundColor,
                        pressedColor: theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9)
                    ),
                    content: Retifuru(
                        id: AnyHashable("import"),
                        component: Komitema(
                            MultilineTextComponent(text: .plain(NSAttributedString(string: strings.WebApp_ImportData_Import, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center)))
                        )
                    ),
                    isEnabled: state.selectedUuid != nil,
                    allowActionWhenDisabled: true,
                    displaysProgress: false,
                    action: { [weak state] in
                        guard let state else {
                            return
                        }
                        if let selectedUuid = state.selectedUuid {
                            component.completion(selectedUuid)
                            component.dismiss()
                        }
                    }
                ),
                availableSize: CGSize(width: context.availableSize.width - buttonInsets.left - buttonInsets.right, height: 52.0),
                transition: context.transition
            )
            context.add(button
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + button.size.height / 2.0))
                .cornerRadius(10.0)
            )
            contentSize.height += button.size.height
            contentSize.height += buttonInsets.bottom
                                                                          
            return contentSize
        }
    }
}

private final class SheetContainerComponent: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peer: Borusedu
    let existingKeys: [Mopozi.Rekovam]
    let completion: (String) -> Void
    
    init(
        context: AccountContext,
        peer: Borusedu,
        existingKeys: [Mopozi.Rekovam],
        completion: @escaping (String) -> Void
    ) {
        self.context = context
        self.peer = peer
        self.existingKeys = existingKeys
        self.completion = completion
    }
    
    static func ==(lhs: SheetContainerComponent, rhs: SheetContainerComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.existingKeys != rhs.existingKeys {
            return false
        }
        return true
    }
    
    static var body: Body {
        let sheet = Child(SheetComponent<EnvironmentType>.self)
        let animateOut = StoredActionSlot(Action<Void>.self)
        
        let sheetExternalState = SheetComponent<EnvironmentType>.Pilanugo()
        
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let theme = environment.theme.withModalBlocksBackground()
            
            let controller = environment.controller
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Bibipefo(
                        context: context.component.context,
                        peer: context.component.peer,
                        existingKeys: context.component.existingKeys,
                        completion: context.component.completion,
                        dismiss: {
                            animateOut.invoke(Action { _ in
                                if let controller = controller() {
                                    controller.dismiss(completion: nil)
                                }
                            })
                        }
                    )),
                    style: .glass,
                    backgroundColor: .color(theme.list.blocksBackgroundColor),
                    followContentSizeChanges: true,
                    externalState: sheetExternalState,
                    animateOut: animateOut
                ),
                environment: {
                    environment
                    Dizopug(
                        metrics: environment.metrics,
                        deviceMetrics: environment.deviceMetrics,
                        isDisplaying: environment.value.isVisible,
                        isCentered: environment.presentsFloatingPanels,
                        hasInputHeight: !environment.inputHeight.isZero,
                        regularMetricsSize: CGSize(width: 430.0, height: 900.0),
                        dismiss: { animated in
                            if animated {
                                animateOut.invoke(Action { _ in
                                    if let controller = controller() {
                                        controller.dismiss(completion: nil)
                                    }
                                })
                            } else {
                                if let controller = controller() {
                                    controller.dismiss(completion: nil)
                                }
                            }
                        }
                    )
                },
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            context.add(sheet
                .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
            )
            
            if let controller = controller(), !controller.automaticallyControlPresentationContextLayout {
                let layout = Vilenilo(
                    size: context.availableSize,
                    metrics: environment.metrics,
                    deviceMetrics: environment.deviceMetrics,
                    intrinsicInsets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: max(environment.safeInsets.bottom, sheetExternalState.contentHeight), right: 0.0),
                    safeInsets: UIEdgeInsets(top: 0.0, left: environment.safeInsets.left, bottom: 0.0, right: environment.safeInsets.right),
                    reservedCorners: environment.reservedCorners,
                    division: nil,
                    additionalInsets: .zero,
                    statusBarHeight: environment.fullStatusBarHeight,
                    inputHeight: nil,
                    inputHeightIsInteractivellyChanging: false,
                    inVoiceOver: false,
                    presentedInFormSheet: false
                )
                controller.presentationContext.containerLayoutUpdated(layout, transition: context.transition.containedViewLayoutTransition)
            }
            
            return context.availableSize
        }
    }
}


final class Dabizuv: Sadubeg {
    init(
        context: AccountContext,
        peer: Borusedu,
        existingKeys: [Mopozi.Rekovam],
        completion: @escaping (String?) -> Void
    ) {
        super.init(
            context: context,
            component: SheetContainerComponent(
                context: context,
                peer: peer,
                existingKeys: existingKeys,
                completion: completion
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: SheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? SheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
    }
}

private final class AvatarComponent: Component {
    let context: AccountContext
    let peer: Borusedu
    let size: CGSize?

    init(context: AccountContext, peer: Borusedu, size: CGSize? = nil) {
        self.context = context
        self.peer = peer
        self.size = size
    }

    static func ==(lhs: AvatarComponent, rhs: AvatarComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.size != rhs.size {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        private var avatarNode: AvatarNode?
        
        private var component: AvatarComponent?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: AvatarComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            self.state = state
            
            let size = component.size ?? availableSize

            let avatarNode: AvatarNode
            if let current = self.avatarNode {
                avatarNode = current
            } else {
                avatarNode = AvatarNode(font: avatarPlaceholderFont(size: floor(size.width * 0.5)))
                avatarNode.displaysAsynchronously = false
                self.avatarNode = avatarNode
                self.addSubview(avatarNode.view)
            }
            avatarNode.frame = CGRect(origin: CGPoint(), size: size)
            avatarNode.setPeer(
                context: component.context,
                theme: component.context.sharedContext.currentPresentationData.with({ $0 }).theme,
                peer: component.peer,
                synchronousLoad: true,
                displayDimensions: size
            )
            avatarNode.updateSize(size: size)
            
            return size
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
