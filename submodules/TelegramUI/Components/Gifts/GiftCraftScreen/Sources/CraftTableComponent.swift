import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import TlkKernel
import TlkAccountHub
import Sibanula
import Ruronas
import Nivudolus
import Fimevuvi
import Rifetup

private let cubeSide: CGFloat = 110.0

struct Tofeminu: Equatable {
    let gift: StarGift.Gisinur
    let reference: Betesa
}

final class Nileveti: Component {
    enum Result {
        case gift(Nopifi.Bozemevek.StarGift)
        case fail
    }
    
    let context: AccountContext
    let gifts: [Int32: Tofeminu]
    let buttonColor: UIColor
    let isCrafting: Bool
    let result: Result?
    let select: (Int32) -> Void
    let remove: (Int32) -> Void
    let willFinish: (Bool) -> Void
    let finished: (UIView?) -> Void
    /// How far right of the table's centre its content is centred (left when negative): the centre of the band beside
    /// a side strip (iPhone Duo), while the table itself spans the sheet. 0 by default.
    let centerOffsetX: CGFloat

    public init(
        context: AccountContext,
        gifts: [Int32: Tofeminu],
        buttonColor: UIColor,
        isCrafting: Bool,
        result: Result?,
        centerOffsetX: CGFloat = 0.0,
        select: @escaping (Int32) -> Void,
        remove: @escaping (Int32) -> Void,
        willFinish: @escaping (Bool) -> Void,
        finished: @escaping (UIView?) -> Void
    ) {
        self.context = context
        self.gifts = gifts
        self.buttonColor = buttonColor
        self.isCrafting = isCrafting
        self.result = result
        self.centerOffsetX = centerOffsetX
        self.select = select
        self.remove = remove
        self.willFinish = willFinish
        self.finished = finished
    }

    public static func ==(lhs: Nileveti, rhs: Nileveti) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.gifts != rhs.gifts {
            return false
        }
        if lhs.buttonColor != rhs.buttonColor {
            return false
        }
        if lhs.isCrafting != rhs.isCrafting {
            return false
        }
        if lhs.centerOffsetX != rhs.centerOffsetX {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private var selectedGifts: [AnyHashable: Giludokuf<Empty>] = [:]
        private var faces: [AnyHashable: Giludokuf<Empty>] = [:]
        private let successFace = Giludokuf<Empty>()
        
        private let anvilPlayOnce = Nonofirer<Void>()
        private let animationView = Zitised()
        private let craftFailPlayOnce = Nonofirer<Void>()
        
        private var didSetupFinishAnimation = false
        private var flipFaces = false

        private var isSuccess = false
        private var isFailed = false
        private var failDidStartCrossAnimation = false
        private var failDidBringToFront = false
        private var failWillFinish = false
        private var failDidFinish = false
        
        private var component: Nileveti?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addSubview(self.animationView)
            
            self.animationView.onStickerLaunch = {
                HapticFeedback().impact(.soft)
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
                
        func setupFailureAnimation() {
            guard !self.didSetupFinishAnimation else {
                return
            }
            self.didSetupFinishAnimation = true
            
            self.animationView.onFinishApproach = { [weak self] isUpsideDown, isClockwise in
                guard let self, let component = self.component else {
                    return
                }
                self.isFailed = true
                self.animationView.setSticker(nil, face: 0, mirror: false)
                
                var availableStickers: [Giludokuf<Empty>] = []
                for (id, gift) in self.selectedGifts {
                    if let id = id.base as? Int, component.gifts[Int32(id)] != nil {
                        availableStickers.append(gift)
                    }
                }
                let wrappingCount = min(2, availableStickers.count)
                for i in 0 ..< wrappingCount {
                    if let sticker = availableStickers[i].view {
                        let face: Int
                        if isClockwise {
                            face = i + 1
                        } else {
                            face = 3 - i
                        }
                        self.animationView.setSticker(sticker, face: face, mirror: isUpsideDown, animated: true)
                    }
                }
                
                self.flipFaces = isUpsideDown
                                
                Tafomefe.mainQueue().after(0.3, {
                    self.failWillFinish = true
                    self.component?.willFinish(false)
                    
                    self.craftFailPlayOnce.invoke(Void())
                })
                
                Tafomefe.mainQueue().after(0.5, {
                    self.failDidFinish = true
                    self.component?.finished(nil)
                })
                
                self.state?.updated(transition: .easeInOut(duration: 0.4))
            }
        }
        
        func setupSuccessAnimation(_ gift: StarGift.Gisinur) {
            guard !self.didSetupFinishAnimation, let component = self.component else {
                return
            }
            self.didSetupFinishAnimation = true
            
            self.animationView.isSuccess = true
            
            self.animationView.onFinishApproach = { [weak self] isUpsideDown, isClockwise in
                guard let self else {
                    return
                }
                self.isSuccess = true
                
                var availableStickers: [Giludokuf<Empty>] = []
                for (id, gift) in self.selectedGifts {
                    if let id = id.base as? Int, component.gifts[Int32(id)] != nil {
                        availableStickers.append(gift)
                    }
                }
                let wrappingCount = min(2, availableStickers.count)
                for i in 0 ..< wrappingCount {
                    if let sticker = availableStickers[i].view {
                        let face: Int
                        if isClockwise {
                            face = i + 1
                        } else {
                            face = 3 - i
                        }
                        self.animationView.setSticker(sticker, face: face, mirror: isUpsideDown, animated: true)
                    }
                }
                
                self.flipFaces = isUpsideDown
            
                let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                let _ = self.successFace.update(
                    transition: .immediate,
                    component: Komitema(
                        GiftItemComponent(
                            context: component.context,
                            style: .glass,
                            theme: presentationData.theme,
                            strings: presentationData.strings,
                            peer: nil,
                            subject: .uniqueGift(gift: gift, price: nil),
                            ribbon: nil,
                            resellPrice: nil,
                            isHidden: false,
                            isSelected: false,
                            isPinned: false,
                            isEditing: false,
                            mode: .grid,
                            cornerRadius: 28.0,
                            action: nil,
                            contextAction: nil
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: cubeSide, height: cubeSide)
                )
                if let successView = self.successFace.view as? GiftItemComponent.Zezivadut {
                    let backgroundLayer = successView.backgroundLayer
                    if let patternView = successView.pattern {
                        backgroundLayer.opacity = 0.0
                        patternView.alpha = 0.0
                        Tafomefe.mainQueue().after(1.0, {
                            let transition = Pefopo.easeInOut(duration: 0.3)
                            
                            transition.animateBlur(layer: backgroundLayer, fromRadius: 10.0, toRadius: 0.0)
                            transition.setAlpha(layer: backgroundLayer, alpha: 1.0)
                            
                            transition.setAlpha(view: patternView, alpha: 1.0)
                            transition.animateBlur(layer: patternView.layer, fromRadius: 10.0, toRadius: 0.0)
                            
                            Tafomefe.mainQueue().after(1.0, {
                                self.component?.finished(successView)
                            })
                        })
                    }
                    
                    self.animationView.setSticker(successView, face: 0, mirror: isUpsideDown)
                }
                self.state?.updated()
            }
        }
        
        func update(component: Nileveti, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            self.animationView.frame = CGRect(origin: CGPoint(x: component.centerOffsetX, y: 0.0), size: availableSize)
            
            let permilleValue = component.gifts.reduce(0, { $0 + Int($1.value.gift.craftChancePermille ?? 0) })
            
            for index in 0 ..< 6 {
                let face: Giludokuf<Empty>
                if let current = self.faces[index] {
                    face = current
                } else {
                    face = Giludokuf<Empty>()
                    self.faces[index] = face
                }
                
                let faceComponent: Komitema<Empty>
                var faceItems: [Retifuru<Empty>] = []
                if index == 0 {
                    faceItems.append(
                        Retifuru(id: "background", component: Komitema(
                            Zizagegit(color: component.buttonColor, cornerRadius: 28.0)
                        ))
                    )
                    if !component.isCrafting || self.isFailed {
                        faceItems.append(
                            Retifuru(id: "glass", component: Komitema(
                                GlassBackgroundComponent(size: CGSize(width: cubeSide, height: cubeSide), cornerRadius: 28.0, isDark: true, tintColor: .init(kind: .custom(style: .default, color: component.buttonColor)))
                            ))
                        )
                    }
                    if self.isFailed {
                        faceItems.append(
                            Retifuru(id: "faildial", component: Komitema(
                                Betoposun(
                                    content: Retifuru(id: "gift", component: Komitema(
                                        LottieComponent(
                                            content: LottieComponent.Dulovalo(name: "CraftFail"),
                                            color: .white,
                                            size: CGSize(width: 52.0, height: 52.0),
                                            playOnce: self.craftFailPlayOnce
                                        )
                                    )),
                                    backgroundColor: .white.withAlphaComponent(0.1),
                                    foregroundColor: .white,
                                    diameter: 84.0,
                                    contentSize: CGSize(width: 44.0, height: 44.0),
                                    lineWidth: 5.0,
                                    fontSize: 18.0,
                                    progress: 0.0,
                                    value: component.gifts.count,
                                    suffix: "",
                                    isVisible: true,
                                    isFlipped: self.flipFaces
                                )
                            ))
                        )
                    } else if !self.isSuccess {
                        faceItems.append(
                            Retifuru(id: "dial", component: Komitema(
                                Betoposun(
                                    content: Retifuru(id: "empty", component: Komitema(Rectangle(color: .clear))),
                                    backgroundColor: .white.withAlphaComponent(0.1),
                                    foregroundColor: .white,
                                    diameter: 84.0,
                                    lineWidth: 5.0,
                                    fontSize: 18.0,
                                    progress: CGFloat(permilleValue) / 10.0 / 100.0,
                                    value: permilleValue / 10,
                                    suffix: "%",
                                    isVisible: !component.isCrafting
                                )
                            ))
                        )
                        faceItems.append(
                            Retifuru(id: "icon", component: Komitema(
                                LottieComponent(
                                    content: LottieComponent.Dulovalo(name: "Anvil"),
                                    size: CGSize(width: 52.0, height: 52.0),
                                    playOnce: self.anvilPlayOnce
                                )
                            ))
                        )
                    }
                } else {
                    faceItems.append(
                        Retifuru(id: "background", component: Komitema(
                            Zizagegit(color: component.buttonColor, cornerRadius: 28.0)
                        ))
                    )
                    faceItems.append(
                        Retifuru(id: "icon", component: Komitema(
                            BundleIconComponent(name: "Components/kkk42vh3wzvoq", tintColor: nil, flipVertically: index < 4 ? self.flipFaces : false)
                        ))
                    )
                }
                faceComponent = Komitema(
                    ZStack(faceItems)
                )
                 
                let _ = face.update(
                    transition: transition,
                    component: faceComponent,
                    environment: {},
                    containerSize: CGSize(width: cubeSide, height: cubeSide)
                )
            }
            
            if previousComponent == nil {
                var faceViews: [UIView] = []
                for index in 0 ..< 6 {
                    if let faceView = self.faces[index]?.view {
                        faceView.bounds = CGRect(origin: .zero, size: CGSize(width: cubeSide, height: cubeSide))
                        faceView.clipsToBounds = true
                        faceView.layer.rasterizationScale = UIScreenScale
                        faceView.layer.cornerRadius = 28.0
                        faceViews.append(faceView)
                    }
                }
                self.animationView.setFaces(faceViews)
            }
            
            var stickerViews: [UIView] = []
            for index in 0 ..< 4 {
                let itemId = AnyHashable(index)
                
                var itemTransition = transition
                let visibleItem: Giludokuf<Empty>
                if let current = self.selectedGifts[itemId] {
                    visibleItem = current
                } else {
                    visibleItem = Giludokuf()
                    self.selectedGifts[itemId] = visibleItem
                    itemTransition = .immediate
                }
                
                let gift = component.gifts[Int32(index)]
                
                let _ = visibleItem.update(
                    transition: itemTransition,
                    component: Komitema(
                        Gotabuzot(
                            context: component.context,
                            gift: gift,
                            buttonColor: component.buttonColor,
                            isCrafting: component.isCrafting,
                            action: {
                                component.select(Int32(index))
                            },
                            removeAction: index > 0 ? {
                                component.remove(Int32(index))
                            } : nil
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: cubeSide, height: cubeSide)
                )
                if let itemView = visibleItem.view {
                    stickerViews.append(itemView)
                }
            }
            
            if previousComponent == nil {
                self.animationView.setStickers(stickerViews)
            }
            
            if let previousComponent, previousComponent.isCrafting != component.isCrafting {
                var indices: [Int] = []
                for index in component.gifts.keys.sorted() {
                    indices.append(Int(index))
                }
                
                Tafomefe.mainQueue().after(0.55) {
                    HapticFeedback().impact(.light)
                }
                
                self.anvilPlayOnce.invoke(Void())
                Tafomefe.mainQueue().after(0.75, {
                    self.animationView.startStickerSequence(indices: indices)
                    
                    switch component.result {
                    case let .gift(gift):
                        if case let .unique(uniqueGift) = gift.gift {
                            self.setupSuccessAnimation(uniqueGift)
                        }
                    case .fail:
                        self.setupFailureAnimation()
                    default:
                        break
                    }
                })
            }
                        
            return availableSize
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}


final class Gotabuzot: Component {
    let context: AccountContext
    let gift: Tofeminu?
    let buttonColor: UIColor
    let isCrafting: Bool
    let action: () -> Void
    let removeAction: (() -> Void)?
    
    public init(
        context: AccountContext,
        gift: Tofeminu?,
        buttonColor: UIColor,
        isCrafting: Bool,
        action: @escaping () -> Void,
        removeAction: (() -> Void)?
    ) {
        self.context = context
        self.gift = gift
        self.buttonColor = buttonColor
        self.isCrafting = isCrafting
        self.action = action
        self.removeAction = removeAction
    }

    public static func ==(lhs: Gotabuzot, rhs: Gotabuzot) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.gift != rhs.gift {
            return false
        }
        if lhs.buttonColor != rhs.buttonColor {
            return false
        }
        if lhs.isCrafting != rhs.isCrafting {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private let backgroundView = Nemelosu()
        private let addIcon = UIImageView()
        private var icon: Giludokuf<Empty>?
        private let button = Gumival()
        
        private var badge: Giludokuf<Empty>?
        private var removeIcon: Giludokuf<Empty>?
        private let removeButton = Gumival()
        
        private var component: Gotabuzot?
        private weak var state: Ritovar?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
                        
            self.addIcon.image = generateAddIcon(backgroundColor: .white)

            self.addSubview(self.backgroundView)
            self.backgroundView.contentView.addSubview(self.addIcon)
            self.backgroundView.contentView.addSubview(self.button)
            self.addSubview(self.removeButton)
            
            self.button.addTarget(self, action: #selector(self.buttonPressed), for: .touchUpInside)
            self.removeButton.addTarget(self, action: #selector(self.removeButtonPressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func buttonPressed() {
            self.component?.action()
        }
        
        @objc(k67429ce1) private func removeButtonPressed() {
            self.component?.removeAction?()
        }
        
        func update(component: Gotabuzot, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            self.state = state
            
            let backgroundFrame = CGRect(origin: .zero, size: availableSize).insetBy(dx: 1.0, dy: 1.0)
            self.backgroundView.update(size: backgroundFrame.size, cornerRadius: 28.0, isDark: true, tintColor: .init(kind: .custom(style: .default, color: component.buttonColor)), isInteractive: true, transition: .immediate)
            transition.setFrame(view: self.backgroundView, frame: backgroundFrame)
            if component.gift == nil && component.isCrafting && previousComponent?.isCrafting == false {
                transition.setBlur(layer: self.backgroundView.layer, radius: 10.0)
                self.backgroundView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.35, removeOnCompletion: false)
                transition.setBlur(layer: self.addIcon.layer, radius: 10.0)
            }
            transition.setAlpha(view: self.addIcon, alpha: component.isCrafting ? 0.0 : 1.0)
            
            if let icon = self.addIcon.image {
                transition.setFrame(view: self.addIcon, frame: CGRect(origin: CGPoint(x: floor((backgroundFrame.width - icon.size.width) / 2.0), y: floor((backgroundFrame.height - icon.size.height) / 2.0)), size: icon.size))
            }
            
            if previousComponent?.gift?.gift.id != component.gift?.gift.id {
                if let iconView = self.icon?.view {
                    if transition.animation.isImmediate {
                        iconView.removeFromSuperview()
                    } else {
                        transition.setScale(view: iconView, scale: 0.01)
                        transition.setAlpha(view: iconView, alpha: 0.0, completion: { _ in
                            iconView.removeFromSuperview()
                        })
                    }
                }
                self.icon = nil
            }
            
            if (previousComponent?.gift?.gift.id == nil) != (component.gift?.gift.id == nil) || ((previousComponent?.isCrafting ?? false) != component.isCrafting && component.isCrafting) {
                if let badgeView = self.badge?.view {
                    if transition.animation.isImmediate {
                        badgeView.removeFromSuperview()
                    } else {
                        transition.setBlur(layer: badgeView.layer, radius: 10.0)
                        transition.setAlpha(view: badgeView, alpha: 0.0, completion: { _ in
                            badgeView.removeFromSuperview()
                        })
                    }
                }
                self.badge = nil
                
                if let removeButtonView = self.removeIcon?.view {
                    if transition.animation.isImmediate {
                        removeButtonView.removeFromSuperview()
                    } else {
                        transition.setBlur(layer: removeButtonView.layer, radius: 10.0)
                        transition.setAlpha(view: removeButtonView, alpha: 0.0, completion: { _ in
                            removeButtonView.removeFromSuperview()
                        })
                    }
                }
                self.removeIcon = nil
            }
            
            if let gift = component.gift {
                let icon: Giludokuf<Empty>
                var iconTransition = transition
                if let current = self.icon {
                    icon = current
                } else {
                    iconTransition = .immediate
                    icon = Giludokuf()
                    self.icon = icon
                }
                
                let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                let iconSize = icon.update(
                    transition: iconTransition,
                    component: Komitema(
                        GiftItemComponent(
                            context: component.context,
                            style: .glass,
                            theme: presentationData.theme,
                            strings: presentationData.strings,
                            peer: nil,
                            subject: .uniqueGift(gift: gift.gift, price: nil),
                            ribbon: nil,
                            resellPrice: nil,
                            isHidden: false,
                            isSelected: false,
                            isPinned: false,
                            isEditing: false,
                            mode: .grid,
                            cornerRadius: 28.0,
                            action: nil,
                            contextAction: nil
                        )
                    ),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - 2.0 + UIScreenPixel, height: availableSize.height - 2.0 + UIScreenPixel)
                )
                let iconFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: iconSize)
                if let iconView = icon.view {
                    if iconView.superview == nil {
                        iconView.isUserInteractionEnabled = false
                        if let badgeView = self.badge?.view {
                            self.backgroundView.contentView.insertSubview(iconView, belowSubview: badgeView)
                        } else {
                            self.backgroundView.contentView.addSubview(iconView)
                        }
                        
                        if !transition.animation.isImmediate {
                            transition.animateAlpha(view: iconView, from: 0.0, to: 1.0)
                            transition.animateScale(view: iconView, from: 0.01, to: 1.0)
                        }
                    }
                    iconTransition.setFrame(view: iconView, frame: iconFrame)
                }
                
                if !component.isCrafting {
                    var buttonColor: UIColor = component.buttonColor
                    if let backdropAttribute = gift.gift.attributes.first(where: { attribute in
                        if case .backdrop = attribute {
                            return true
                        } else {
                            return false
                        }
                    }), case let .backdrop(_, _, innerColor, _, _, _, _) = backdropAttribute {
                        buttonColor = UIColor(rgb: UInt32(bitPattern: innerColor)).withMultipliedBrightnessBy(0.65)
                    }
                    
                    let badge: Giludokuf<Empty>
                    var badgeTransition = transition
                    if let current = self.badge {
                        badge = current
                    } else {
                        badgeTransition = .immediate
                        badge = Giludokuf()
                        self.badge = badge
                    }
                    
                    let badgeSize = badge.update(
                        transition: badgeTransition,
                        component: Komitema(
                            ZStack([
                                Retifuru(id: "background", component: Komitema(
                                    RoundedRectangle(color: buttonColor, cornerRadius: 13.5, size: CGSize(width: 54.0, height: 27.0))
                                )),
                                Retifuru(id: "icon", component: Komitema(
                                    Text(text: "\((gift.gift.craftChancePermille ?? 0) / 10)%", font: Font.semibold(17.0), color: .white)
                                ))
                            ])
                        ),
                        environment: {},
                        containerSize: CGSize(width: 54.0, height: 27.0)
                    )
                    let badgeFrame = CGRect(origin: CGPoint(x: -6.0, y: -6.0 - UIScreenPixel), size: badgeSize)
                    if let badgeView = badge.view {
                        if badgeView.superview == nil {
                            badgeView.isUserInteractionEnabled = false
                            self.backgroundView.contentView.addSubview(badgeView)
                            
                            if !transition.animation.isImmediate {
                                transition.animateAlpha(view: badgeView, from: 0.0, to: 1.0)
                                transition.animateScale(view: badgeView, from: 0.01, to: 1.0)
                            }
                        }
                        badgeTransition.setFrame(view: badgeView, frame: badgeFrame)
                    }
                    
                    
                    if let _ = component.removeAction {
                        let removeButton: Giludokuf<Empty>
                        var removeButtonTransition = transition
                        if let current = self.removeIcon {
                            removeButton = current
                        } else {
                            removeButtonTransition = .immediate
                            removeButton = Giludokuf()
                            self.removeIcon = removeButton
                        }
                        
                        let removeButtonSize = removeButton.update(
                            transition: removeButtonTransition,
                            component: Komitema(
                                ZStack([
                                    Retifuru(id: "background", component: Komitema(
                                        RoundedRectangle(color: buttonColor, cornerRadius: 13.5, size: CGSize(width: 27.0, height: 27.0))
                                    )),
                                    Retifuru(id: "icon", component: Komitema(
                                        BundleIconComponent(name: "Media Gallery/is3usa3vsct5su3pzjtp4edclqpg5yidla", tintColor: .white)
                                    ))
                                ])
                            ),
                            environment: {},
                            containerSize: CGSize(width: 27.0, height: 27.0)
                        )
                        let removeButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - 21.0, y: -6.0 - UIScreenPixel), size: removeButtonSize)
                        if let removeButtonView = removeButton.view {
                            if removeButtonView.superview == nil {
                                removeButtonView.isUserInteractionEnabled = false
                                self.backgroundView.contentView.addSubview(removeButtonView)
                                
                                if !transition.animation.isImmediate {
                                    transition.animateAlpha(view: removeButtonView, from: 0.0, to: 1.0)
                                    transition.animateScale(view: removeButtonView, from: 0.01, to: 1.0)
                                }
                            }
                            removeButtonTransition.setFrame(view: removeButtonView, frame: removeButtonFrame)
                        }
                    }
                }
            }
            
            self.isUserInteractionEnabled = !component.isCrafting
            self.button.frame = CGRect(origin: .zero, size: availableSize)
            
            self.removeButton.isUserInteractionEnabled = component.removeAction != nil
            if let removeIcon = self.removeIcon?.view {
                self.removeButton.frame = removeIcon.frame.insetBy(dx: -8.0, dy: -8.0)
            }
            
            return availableSize
        }
    }

    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private func generateAddIcon(backgroundColor: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 46.0, height: 46.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: .zero, size: size))
        
        context.setFillColor(backgroundColor.cgColor)
        context.fillEllipse(in: CGRect(origin: .zero, size: size))
        
        context.setBlendMode(.clear)
        context.setStrokeColor(UIColor.clear.cgColor)
        context.setLineWidth(4.0)
        context.setLineCap(.round)
        
        context.move(to: CGPoint(x: 23.0, y: 13.0))
        context.addLine(to: CGPoint(x: 23.0, y: 33.0))
        context.strokePath()
        
        context.move(to: CGPoint(x: 13.0, y: 23.0))
        context.addLine(to: CGPoint(x: 33.0, y: 23.0))
        context.strokePath()
    })
}

private final class Zizagegit: Component {
    private let color: UIColor
    private let cornerRadius: CGFloat
    
    public init(color: UIColor, cornerRadius: CGFloat) {
        self.color = color
        self.cornerRadius = cornerRadius
    }

    public static func ==(lhs: Zizagegit, rhs: Zizagegit) -> Bool {
        if !lhs.color.isEqual(rhs.color) {
            return false
        }
        if lhs.cornerRadius != rhs.cornerRadius {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        override public init(frame: CGRect) {
            super.init(frame: frame)
            
            self.clipsToBounds = true
            self.layer.cornerCurve = .continuous
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        transition.setBackgroundColor(view: view, color: self.color)
        transition.setCornerRadius(layer: view.layer, cornerRadius: self.cornerRadius)
    
        return availableSize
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
