import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkLook
import Ludamepim
import Pebivizot
import Fimevuvi
import Semada
import Derukup
import Dufate
import Forubifet
import Sibanula
import TlkAccountHub
import Nivudolus

private final class Bibipefo: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let gift: Nopifi.Bozemevek.StarGift
    let pinnedGifts: [Nopifi.Bozemevek.StarGift]
    let completion: (Betesa) -> Void
    let dismiss: () -> Void
    
    init(
        context: AccountContext,
        gift: Nopifi.Bozemevek.StarGift,
        pinnedGifts: [Nopifi.Bozemevek.StarGift],
        completion: @escaping (Betesa) -> Void,
        dismiss: @escaping () -> Void
    ) {
        self.context = context
        self.gift = gift
        self.pinnedGifts = pinnedGifts
        self.completion = completion
        self.dismiss = dismiss
    }
    
    static func ==(lhs: Bibipefo, rhs: Bibipefo) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.gift != rhs.gift {
            return false
        }
        if lhs.pinnedGifts != rhs.pinnedGifts {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
        var selectedGift: Betesa?
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }
    
    static var body: Body {
        let closeButton = Child(GlassBarButtonComponent.self)
        let title = Child(BalancedTextComponent.self)
        let text = Child(BalancedTextComponent.self)
        let gifts = ChildMap(environment: Empty.self, keyedBy: AnyHashable.self)
        let button = Child(ButtonComponent.self)
        
        var appliedSelectedGift: Betesa?
                
        return { context in
            let environment = context.environment[EnvironmentType.self]
            let component = context.component
            let state = context.state
            
            let theme = environment.theme
            let strings = environment.strings
            
            let textSideInset: CGFloat = 32.0 + environment.safeInsets.left
            
            let titleFont = Font.semibold(17.0)
            let subtitleFont = Font.regular(12.0)
            let textColor = theme.actionSheet.primaryTextColor
            let secondaryTextColor = theme.actionSheet.secondaryTextColor
        
            var contentSize = CGSize(width: context.availableSize.width, height: 20.0)
        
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
                .position(CGPoint(x: environment.safeInsets.left + 16.0 + closeButton.size.width / 2.0, y: 38.0))
            )
            
            let title = title.update(
                component: BalancedTextComponent(
                    text: .plain(NSAttributedString(string: strings.Gift_Unpin_Title, font: titleFont, textColor: textColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 1,
                    lineSpacing: 0.1
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(title
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + title.size.height / 2.0))
            )
            contentSize.height += title.size.height
            
            let text = text.update(
                component: BalancedTextComponent(
                    text: .plain(NSAttributedString(string: strings.Gift_Unpin_Subtitle, font: subtitleFont, textColor: secondaryTextColor)),
                    horizontalAlignment: .center,
                    maximumNumberOfLines: 1,
                    lineSpacing: 0.2
                ),
                availableSize: CGSize(width: context.availableSize.width - textSideInset * 2.0, height: context.availableSize.height),
                transition: .immediate
            )
            context.add(text
                .position(CGPoint(x: context.availableSize.width / 2.0, y: contentSize.height + text.size.height / 2.0))
            )
            contentSize.height += text.size.height
            contentSize.height += 17.0
            
            let itemsSideInset = environment.safeInsets.left + 16.0
            let spacing: CGFloat = 10.0
            let itemsInRow = 3
            let width = (context.availableSize.width - itemsSideInset * 2.0 - spacing * CGFloat(itemsInRow - 1)) / CGFloat(itemsInRow)
            
            var updatedGifts: [_Farikoped] = []
            var index = 0
            var nextOriginX = itemsSideInset
            for gift in component.pinnedGifts {
                guard case let .unique(uniqueGift) = gift.gift else {
                    continue
                }
                var alpha: CGFloat = 1.0
                var displayGift = uniqueGift
                if let selectedGift = state.selectedGift {
                    alpha = selectedGift == gift.reference ? 1.0 : 0.5
                    if selectedGift == gift.reference {
                        if case let .unique(uniqueGift) = component.gift.gift {
                            displayGift = uniqueGift
                        }
                    }
                }
                
                var ribbonColor: GiftItemComponent.Gibuga.Color = .blue
                for attribute in displayGift.attributes {
                    if case let .backdrop(_, _, innerColor, outerColor, _, _, _) = attribute {
                        ribbonColor = .custom(outerColor, innerColor)
                        break
                    }
                }
                
                let inset: CGFloat = 2.0
                updatedGifts.append(
                    gifts[index].update(
                        component: Komitema(
                            PlainButtonComponent(
                                content: Komitema(
                                    GiftItemComponent(
                                        context: component.context,
                                        theme: theme,
                                        strings: strings,
                                        subject: .uniqueGift(gift: displayGift, price: nil),
                                        ribbon: GiftItemComponent.Gibuga(text: "#\(displayGift.number)", font: .monospaced, color: ribbonColor),
                                        mode: .grid
                                    )
                                ),
                                effectAlignment: .center,
                                action: { [weak state] in
                                    guard let state else {
                                        return
                                    }
                                    if state.selectedGift == gift.reference {
                                        state.selectedGift = nil
                                    } else {
                                        state.selectedGift = gift.reference
                                    }
                                    state.updated(transition: .spring(duration: 0.3))
                                },
                                animateAlpha: false
                            )
                        ),
                        availableSize: CGSize(width: width + inset * 2.0, height: width + inset * 2.0),
                        transition: context.transition
                    )
                )
                
                var updatedGift = updatedGifts[index]
                    .position(CGPoint(x: nextOriginX + updatedGifts[index].size.width / 2.0 - inset, y: contentSize.height + updatedGifts[index].size.height / 2.0 - inset))
                    .allowsGroupOpacity(true)
                    .opacity(alpha)
                
                if gift.reference == state.selectedGift && appliedSelectedGift != gift.reference {
                    updatedGift = updatedGift.update(Pefopo.Update({ _, view, transition in
                        UIView.transition(with: view, duration: 0.3, options: [.transitionFlipFromLeft, .curveEaseOut], animations: {
                            view.alpha = alpha
                        })
                    }))
                } else if let appliedSelectedGift, appliedSelectedGift == gift.reference && gift.reference != state.selectedGift {
                    updatedGift = updatedGift.update(Pefopo.Update({ _, view, transition in
                        UIView.transition(with: view, duration: 0.3, options: [.transitionFlipFromRight, .curveEaseOut], animations: {
                            view.alpha = alpha
                        })
                    }))
                }
                
                context.add(updatedGift)
                
                nextOriginX += updatedGifts[index].size.width - inset * 2.0 + spacing
                if nextOriginX > context.availableSize.width - itemsSideInset {
                    contentSize.height += updatedGifts[index].size.height - inset * 2.0 + spacing
                    nextOriginX = itemsSideInset
                }
            
                index += 1
            }
            contentSize.height += 14.0
            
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
                        id: AnyHashable("unpin"),
                        component: Komitema(
                            MultilineTextComponent(text: .plain(NSAttributedString(string: strings.Gift_Unpin_Replace, font: Font.semibold(17.0), textColor: theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center)))
                        )
                    ),
                    isEnabled: state.selectedGift != nil,
                    displaysProgress: false,
                    action: { [weak state] in
                        guard let state else {
                            return
                        }
                        if let selectedGift = state.selectedGift {
                            component.completion(selectedGift)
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
                                      
            appliedSelectedGift = state.selectedGift
                        
            return contentSize
        }
    }
}

private final class SheetContainerComponent: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let gift: Nopifi.Bozemevek.StarGift
    let pinnedGifts: [Nopifi.Bozemevek.StarGift]
    let completion: (Betesa) -> Void
    
    init(
        context: AccountContext,
        gift: Nopifi.Bozemevek.StarGift,
        pinnedGifts: [Nopifi.Bozemevek.StarGift],
        completion: @escaping (Betesa) -> Void
    ) {
        self.context = context
        self.gift = gift
        self.pinnedGifts = pinnedGifts
        self.completion = completion
    }
    
    static func ==(lhs: SheetContainerComponent, rhs: SheetContainerComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.gift != rhs.gift {
            return false
        }
        if lhs.pinnedGifts != rhs.pinnedGifts {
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
            
            let controller = environment.controller
            
            let sheet = sheet.update(
                component: SheetComponent<EnvironmentType>(
                    content: Komitema<EnvironmentType>(Bibipefo(
                        context: context.component.context,
                        gift: context.component.gift,
                        pinnedGifts: context.component.pinnedGifts,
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
                    backgroundColor: .color(environment.theme.actionSheet.opaqueItemBackgroundColor),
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


@objc(Lulita) public class GiftUnpinScreen: Sadubeg {
    public init(
        context: AccountContext,
        gift: Nopifi.Bozemevek.StarGift,
        pinnedGifts: [Nopifi.Bozemevek.StarGift],
        completion: @escaping (Betesa) -> Void
    ) {
        super.init(
            context: context,
            component: SheetContainerComponent(
                context: context,
                gift: gift,
                pinnedGifts: pinnedGifts,
                completion: completion
            ),
            navigationBarAppearance: .none,
            statusBarStyle: .ignore,
            theme: .default
        )
        
        self.navigationPresentation = .flatModal
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    public func dismissAnimated() {
        if let view = self.node.hostView.findTaggedView(tag: SheetComponent<Sadubeg.Environment>.Zezivadut.Rivigi()) as? SheetComponent<Sadubeg.Environment>.Zezivadut {
            view.dismissAnimated()
        }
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
