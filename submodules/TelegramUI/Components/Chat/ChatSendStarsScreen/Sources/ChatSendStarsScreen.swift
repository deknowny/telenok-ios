import Foundation
import UIKit
import TKRender
import TlkLook
import Nemobig
import Gitatodin
import TlkAccountHub
import Ludamepim
import TlkKernel
import TlkReactive
import TlkCanvas
import Derukup
import Dufate
import Forubifet
import Fapemib
import Vulusefe
import Kegebi
import RoundedRectWithTailPath
import Dedopageb
import Fimevuvi
import Tevilun
import Repeliv
import Zuraziro
import Fegimopov
import Tenelu
import Zezepati
import Vedimas
import Pomabunok

private final class BadgeComponent: Component {
    let theme: Totetudes
    let title: String
    let color: UIColor
    
    init(
        theme: Totetudes,
        title: String,
        color: UIColor
    ) {
        self.theme = theme
        self.title = title
        self.color = color
    }
    
    static func ==(lhs: BadgeComponent, rhs: BadgeComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.color != rhs.color {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let badgeView: UIView
        private let badgeMaskView: UIView
        private let badgeShapeLayer = Sukisenu()
        
        private let badgeForeground: Pevomuga
        let badgeIcon: UIImageView
        private let badgeLabel: BadgeLabelView
        private let badgeLabelMaskView = UIImageView()
        
        private var badgeTailPosition: CGFloat = 0.0
        private var badgeShapeArguments: (Double, Double, CGSize, CGFloat, CGFloat)?
        
        private var component: BadgeComponent?
        private var isUpdating: Bool = false
        
        private var previousAvailableSize: CGSize?
        
        override init(frame: CGRect) {
            self.badgeView = UIView()
            self.badgeView.alpha = 0.0
            
            self.badgeShapeLayer.fillColor = UIColor.white.cgColor
            self.badgeShapeLayer.transform = CATransform3DMakeScale(1.0, -1.0, 1.0)
            
            self.badgeMaskView = UIView()
            self.badgeMaskView.layer.addSublayer(self.badgeShapeLayer)
            self.badgeView.mask = self.badgeMaskView
            
            self.badgeForeground = Pevomuga()
            self.badgeForeground.anchorPoint = CGPoint()
            
            self.badgeIcon = UIImageView()
            self.badgeIcon.contentMode = .center
                        
            self.badgeLabel = BadgeLabelView()
            let _ = self.badgeLabel.update(value: "0", transition: .immediate)
            self.badgeLabel.mask = self.badgeLabelMaskView
            
            super.init(frame: frame)
            
            self.addSubview(self.badgeView)
            self.badgeView.layer.addSublayer(self.badgeForeground)
            self.badgeView.addSubview(self.badgeIcon)
            self.badgeView.addSubview(self.badgeLabel)
            
            self.badgeLabelMaskView.contentMode = .scaleToFill
            self.badgeLabelMaskView.image = generateImage(CGSize(width: 2.0, height: 36.0), rotatedContext: { size, context in
                let bounds = CGRect(origin: .zero, size: size)
                context.clear(bounds)
                
                let colorsArray: [CGColor] = [
                    UIColor(rgb: 0xffffff, alpha: 0.0).cgColor,
                    UIColor(rgb: 0xffffff).cgColor,
                    UIColor(rgb: 0xffffff).cgColor,
                    UIColor(rgb: 0xffffff, alpha: 0.0).cgColor,
                ]
                var locations: [CGFloat] = [0.0, 0.24, 0.76, 1.0]
                let gradient = CGGradient(colorsSpace: deviceColorSpace, colors: colorsArray as CFArray, locations: &locations)!

                context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: 0.0, y: size.height), options: CGGradientDrawingOptions())
            })
            
            self.isUserInteractionEnabled = false
        }
        
        required init(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if self.isUserInteractionEnabled && self.badgeView.frame.contains(point) {
                return self
            } else {
                return nil
            }
        }
                
        func update(component: BadgeComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            if self.component == nil {
                self.badgeIcon.image = UIImage(bundleImageName: "Premium/fvofyjbmiqyhmmtvjivjnxxcmpzmf7vcr36w4")?.withRenderingMode(.alwaysTemplate)
            }
             
            let previousComponent = self.component
            self.component = component
            self.badgeIcon.tintColor = .white
            
            self.badgeLabel.color = .white
                
            let badgeLabelSize = self.badgeLabel.update(value: component.title, transition: .easeInOut(duration: 0.12))
            let countWidth: CGFloat = badgeLabelSize.width + 3.0
            let badgeWidth: CGFloat = countWidth + 54.0
            
            let badgeSize = CGSize(width: badgeWidth, height: 48.0)
            let badgeFullSize = CGSize(width: badgeWidth, height: 48.0 + 12.0)
            self.badgeMaskView.frame = CGRect(origin: .zero, size: badgeFullSize)
            self.badgeShapeLayer.frame = CGRect(origin: CGPoint(x: 0.0, y: -4.0), size: badgeFullSize)
            
            self.badgeView.bounds = CGRect(origin: .zero, size: badgeFullSize)
            
            self.badgeForeground.bounds = CGRect(origin: CGPoint(), size: CGSize(width: 600.0, height: badgeFullSize.height + 10.0))
    
            self.badgeIcon.frame = CGRect(x: 10.0, y: 9.0, width: 30.0, height: 30.0)
            self.badgeLabelMaskView.frame = CGRect(x: 0.0, y: 0.0, width: 100.0, height: 36.0)
            
            self.badgeView.alpha = 1.0
            
            let size = badgeSize
            transition.setFrame(view: self.badgeLabel, frame: CGRect(origin: CGPoint(x: 14.0 + floorToScreenPixels((badgeFullSize.width - badgeLabelSize.width) / 2.0), y: 5.0), size: badgeLabelSize))
            
            if self.previousAvailableSize != availableSize || previousComponent?.color != component.color {
                self.previousAvailableSize = availableSize
                
                let activeColors: [UIColor] = [
                    component.color,
                    component.color
                ]
                
                var locations: [CGFloat] = []
                let delta = 1.0 / CGFloat(activeColors.count - 1)
                for i in 0 ..< activeColors.count {
                    locations.append(delta * CGFloat(i))
                }
                
                let gradient = generateGradientImage(size: CGSize(width: 200.0, height: 60.0), colors: activeColors, locations: locations, direction: .horizontal)
                self.badgeForeground.contentsGravity = .resizeAspectFill
                self.badgeForeground.contents = gradient?.cgImage
                
                self.setupGradientAnimations()
            }
            
            return size
        }
        
        func adjustTail(size: CGSize, overflowWidth: CGFloat) {
            var tailPosition = size.width * 0.5
            tailPosition += overflowWidth
            tailPosition = max(0.0, min(size.width, tailPosition))
            
            let tailPositionFraction = tailPosition / size.width
            self.badgeShapeLayer.path = generateRoundedRectWithTailPath(rectSize: size, tailPosition: tailPositionFraction).cgPath
            
            let transition: Baseven = .immediate
            transition.updateAnchorPoint(layer: self.badgeView.layer, anchorPoint: CGPoint(x: tailPositionFraction, y: 1.0))
            transition.updatePosition(layer: self.badgeView.layer, position: CGPoint(x: (tailPositionFraction - 0.5) * size.width, y: 0.0))
        }
        
        func updateBadgeAngle(angle: CGFloat) {
            let transition: Baseven = .immediate
            transition.updateTransformRotation(view: self.badgeView, angle: angle)
        }
        
        private func setupGradientAnimations() {
            guard let _ = self.component else {
                return
            }
            if let _ = self.badgeForeground.animation(forKey: "movement") {
            } else {
                CATransaction.begin()
                
                let badgePreviousValue = self.badgeForeground.position.x
                let badgeNewValue: CGFloat
                if self.badgeForeground.position.x == -300.0 {
                    badgeNewValue = 0.0
                } else {
                    badgeNewValue = -300.0
                }
                self.badgeForeground.position = CGPoint(x: badgeNewValue, y: 0.0)
                
                let badgeAnimation = CABasicAnimation(keyPath: "position.x")
                badgeAnimation.duration = 4.5
                badgeAnimation.fromValue = badgePreviousValue
                badgeAnimation.toValue = badgeNewValue
                badgeAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
                
                CATransaction.setCompletionBlock { [weak self] in
                    self?.setupGradientAnimations()
                }
                self.badgeForeground.add(badgeAnimation, forKey: "movement")
                
                CATransaction.commit()
            }
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class PeerBadgeComponent: Component {
    let theme: Totetudes
    let title: String
    let color: UIColor
    
    init(
        theme: Totetudes,
        title: String,
        color: UIColor
    ) {
        self.theme = theme
        self.title = title
        self.color = color
    }
    
    static func ==(lhs: PeerBadgeComponent, rhs: PeerBadgeComponent) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.title != rhs.title {
            return false
        }
        if lhs.color != rhs.color {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private let backgroundMaskLayer = Pevomuga()
        private let backgroundLayer = Pevomuga()
        private let title = Giludokuf<Empty>()
        private let icon = Giludokuf<Empty>()

        private var component: PeerBadgeComponent?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.layer.addSublayer(self.backgroundMaskLayer)
            self.layer.addSublayer(self.backgroundLayer)
        }
        
        required init(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        func update(component: PeerBadgeComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            let iconSize = self.icon.update(
                transition: .immediate,
                component: Komitema(BundleIconComponent(
                    name: "Premium/3umwavsutxautsbm5ofwg2uzxipi5mpqkpanrbf23m",
                    tintColor: .white)
                ),
                environment: {},
                containerSize: CGSize(width: 100.0, height: 100.0)
            )
            
            let sideInset: CGFloat = 3.0
            let titleSpacing: CGFloat = 1.0
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.bold(9.0), textColor: .white))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0 - titleSpacing - iconSize.width, height: 100.0)
            )
            
            let contentSize = CGSize(width: iconSize.width + titleSpacing + titleSize.width, height: titleSize.height)
            let size = CGSize(width: contentSize.width + sideInset * 2.0, height: contentSize.height + 3.0 * 2.0)
            
            self.backgroundMaskLayer.backgroundColor = component.theme.overallDarkAppearance ? component.theme.list.blocksBackgroundColor.cgColor : component.theme.list.plainBackgroundColor.cgColor
            self.backgroundLayer.backgroundColor = component.color.cgColor
            
            let backgroundFrame = CGRect(origin: CGPoint(), size: size)
            self.backgroundLayer.frame = backgroundFrame
            
            let badkgroundMaskFrame = backgroundFrame.insetBy(dx: -1.0 - UIScreenPixel, dy: -1.0 - UIScreenPixel)
            self.backgroundMaskLayer.frame = badkgroundMaskFrame
            
            self.backgroundLayer.cornerRadius = backgroundFrame.height * 0.5
            self.backgroundMaskLayer.cornerRadius = badkgroundMaskFrame.height * 0.5
            
            let titleFrame = CGRect(origin: CGPoint(x: backgroundFrame.minX + sideInset + iconSize.width + titleSpacing, y: floor((backgroundFrame.height - titleSize.height) * 0.5)), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }
            
            let iconFrame = CGRect(origin: CGPoint(x: backgroundFrame.minX + sideInset + 1.0, y: floor((backgroundFrame.height - iconSize.height) * 0.5)), size: iconSize)
            if let iconView = self.icon.view {
                if iconView.superview == nil {
                    self.addSubview(iconView)
                }
                iconView.frame = iconFrame
            }
            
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

private final class Pemavosa: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let peer: Borusedu?
    let count: String
    let topPlace: Int?
    let color: UIColor
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        peer: Borusedu?,
        count: String,
        topPlace: Int?,
        color: UIColor
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.peer = peer
        self.count = count
        self.topPlace = topPlace
        self.color = color
    }
    
    static func ==(lhs: Pemavosa, rhs: Pemavosa) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if lhs.count != rhs.count {
            return false
        }
        if lhs.topPlace != rhs.topPlace {
            return false
        }
        if lhs.color != rhs.color {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        private var avatarNode: AvatarNode?
        private let badge = Giludokuf<Empty>()
        private var crownIcon: UIImageView?
        private let title = Giludokuf<Empty>()

        private var component: Pemavosa?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init(coder: NSCoder) {
            preconditionFailure(file: #fileID)
        }
        
        func update(component: Pemavosa, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let previousComponent = self.component
            self.component = component
            
            let avatarNode: AvatarNode
            if let current = self.avatarNode {
                avatarNode = current
            } else {
                avatarNode = AvatarNode(font: avatarPlaceholderFont(size: 24.0))
                self.avatarNode = avatarNode
                self.addSubview(avatarNode.view)
            }
            
            let avatarSize = CGSize(width: 60.0, height: 60.0)
            let avatarFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: avatarSize)
            avatarNode.frame = avatarFrame
            if let peer = component.peer {
                avatarNode.setPeer(context: component.context, theme: component.theme, peer: peer, synchronousLoad: true)
            } else {
                avatarNode.setPeer(context: component.context, theme: component.theme, peer: nil, overrideImage: .anonymousSavedMessagesIcon(isColored: false), synchronousLoad: true)
            }
            avatarNode.updateSize(size: avatarFrame.size)
            
            let badgeSize = self.badge.update(
                transition: .immediate,
                component: Komitema(PeerBadgeComponent(
                    theme: component.theme,
                    title: component.count,
                    color: component.color
                )),
                environment: {},
                containerSize: CGSize(width: 200.0, height: 200.0)
            )
            let badgeFrame = CGRect(origin: CGPoint(x: avatarFrame.minX + floor((avatarFrame.width - badgeSize.width) * 0.5), y: avatarFrame.maxY - badgeSize.height + 3.0), size: badgeSize)
            if let badgeView = self.badge.view {
                if badgeView.superview == nil {
                    self.addSubview(badgeView)
                }
                badgeView.frame = badgeFrame
            }
            
            if let topPlace = component.topPlace {
                let crownIcon: UIImageView
                if let current = self.crownIcon {
                    crownIcon = current
                } else {
                    crownIcon = UIImageView()
                    self.crownIcon = crownIcon
                    self.addSubview(crownIcon)
                }
                
                if topPlace != previousComponent?.topPlace || previousComponent?.color != component.color {
                    crownIcon.image = StoryLiveChatMessageComponent.generateCrownImage(place: topPlace, backgroundColor: component.color, foregroundColor: .white, borderColor: component.theme.actionSheet.opaqueItemBackgroundColor)
                }
                if let image = crownIcon.image {
                    let crownIconFrame = CGRect(origin: CGPoint(x: avatarFrame.minX + floor((avatarFrame.width - image.size.width) * 0.5), y: avatarFrame.minY - 13.0), size: image.size)
                    crownIcon.frame = crownIconFrame
                }
            } else {
                if let crownIcon = self.crownIcon {
                    self.crownIcon = nil
                    crownIcon.removeFromSuperview()
                }
            }
            
            let titleSpacing: CGFloat = 8.0
            
            let peerTitle: String
            if let peer = component.peer {
                peerTitle = peer.compactDisplayTitle
            } else {
                peerTitle = component.strings.SendStarReactions_UserLabelAnonymous
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: peerTitle, font: Font.regular(11.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: avatarSize.width + 10.0 * 2.0, height: 100.0)
            )
            let titleFrame = CGRect(origin: CGPoint(x: floor((avatarSize.width - titleSize.width) * 0.5), y: avatarSize.height + titleSpacing), size: titleSize)
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }
            
            return CGSize(width: avatarSize.width, height: avatarSize.height + titleSpacing + titleSize.height)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Matopezu: Component {
    let theme: Totetudes
    let strings: PresentationStrings
    let value: CGFloat
    let topCutoff: CGFloat?
    let color: UIColor
    
    init(
        theme: Totetudes,
        strings: PresentationStrings,
        value: CGFloat,
        topCutoff: CGFloat?,
        color: UIColor
    ) {
        self.theme = theme
        self.strings = strings
        self.value = value
        self.topCutoff = topCutoff
        self.color = color
    }
    
    static func ==(lhs: Matopezu, rhs: Matopezu) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.value != rhs.value {
            return false
        }
        if lhs.topCutoff != rhs.topCutoff {
            return false
        }
        if lhs.color != rhs.color {
            return false
        }
        return true
    }
    
    private enum Megusof {
        case left
        case center
        case right
        
        func animates(from: Megusof) -> Bool {
            switch self {
            case .left:
                return false
            case .center:
                switch from {
                case .left:
                    return false
                case .center:
                    return false
                case .right:
                    return true
                }
            case .right:
                switch from {
                case .left:
                    return false
                case .center:
                    return true
                case .right:
                    return false
                }
            }
        }
    }
    
    final class Zezivadut: UIView {
        private let sliderBackground = UIView()
        private let sliderForeground = UIView()
        private let sliderStars = Bebavid()
        
        private let topForegroundLine = Pevomuga()
        private let topBackgroundLine = Pevomuga()
        private let topForegroundText = Giludokuf<Empty>()
        private let topBackgroundText = Giludokuf<Empty>()
        
        private var topTextOverflowState: Megusof?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.sliderBackground.clipsToBounds = true
            
            self.sliderForeground.clipsToBounds = true
            self.sliderForeground.addSubview(self.sliderStars)
            
            self.addSubview(self.sliderBackground)
            self.addSubview(self.sliderForeground)
            
            self.sliderBackground.layer.addSublayer(self.topBackgroundLine)
            self.sliderForeground.layer.addSublayer(self.topForegroundLine)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Matopezu, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.sliderBackground.backgroundColor = component.theme.list.itemPrimaryTextColor.withMultipliedAlpha(component.theme.overallDarkAppearance ? 0.2 : 0.07)
            self.sliderForeground.backgroundColor = component.color
            self.topForegroundLine.backgroundColor = component.theme.list.plainBackgroundColor.cgColor
            self.topBackgroundLine.backgroundColor = component.theme.list.plainBackgroundColor.cgColor
            
            transition.setFrame(view: self.sliderBackground, frame: CGRect(origin: CGPoint(), size: availableSize))
            
            let sliderMinWidth = availableSize.height
            let sliderAreaWidth: CGFloat = availableSize.width - sliderMinWidth
            let sliderForegroundFrame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: sliderMinWidth + floorToScreenPixels(sliderAreaWidth * component.value), height: availableSize.height))
            transition.setFrame(view: self.sliderForeground, frame: sliderForegroundFrame)
            
            self.sliderBackground.layer.cornerRadius = availableSize.height * 0.5
            self.sliderForeground.layer.cornerRadius = availableSize.height * 0.5
            
            self.sliderStars.frame = CGRect(origin: .zero, size: availableSize)
            self.sliderStars.update(size: availableSize, value: component.value)
            
            self.sliderForeground.isHidden = sliderForegroundFrame.width <= sliderMinWidth
            
            let topCutoff = component.topCutoff ?? 0.0
            
            let topX = floorToScreenPixels(sliderAreaWidth * topCutoff)
            let topLineAvoidDistance = 6.0
            let knobWidth: CGFloat = 30.0
            let topLineClosestEdge = min(abs(sliderForegroundFrame.maxX - topX), abs(sliderForegroundFrame.maxX - knobWidth - topX))
            var topLineOverlayFactor = topLineClosestEdge / topLineAvoidDistance
            topLineOverlayFactor = max(0.0, min(1.0, topLineOverlayFactor))
            if sliderForegroundFrame.maxX - knobWidth <= topX && sliderForegroundFrame.maxX >= topX {
                topLineOverlayFactor = 0.0
            }
            
            let topLineHeight: CGFloat = availableSize.height
            let topLineAlpha: CGFloat = topLineOverlayFactor * topLineOverlayFactor
            
            let topLineFrameTransition = transition
            let topLineAlphaTransition = transition
            /*if transition.userData(Bedogid.Kupove.self) != nil {
                topLineFrameTransition = .easeInOut(duration: 0.12)
                topLineAlphaTransition = .easeInOut(duration: 0.12)
            }*/
            
            let topLineFrame = CGRect(origin: CGPoint(x: topX, y: (availableSize.height - topLineHeight) * 0.5), size: CGSize(width: 1.0, height: topLineHeight))
            
            topLineFrameTransition.setFrame(layer: self.topForegroundLine, frame: topLineFrame)
            topLineAlphaTransition.setAlpha(layer: self.topForegroundLine, alpha: topLineAlpha)
            topLineFrameTransition.setFrame(layer: self.topBackgroundLine, frame: topLineFrame)
            topLineAlphaTransition.setAlpha(layer: self.topBackgroundLine, alpha: topLineAlpha)
            
            let topTextSize = self.topForegroundText.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.SendStarReactions_SliderTop, font: Font.semibold(15.0), textColor: UIColor(white: 1.0, alpha: 0.4)))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 100.0)
            )
            let _ = self.topBackgroundText.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.strings.SendStarReactions_SliderTop, font: Font.semibold(15.0), textColor: component.theme.overallDarkAppearance ? UIColor(white: 1.0, alpha: 0.22) : UIColor(white: 0.0, alpha: 0.2)))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width, height: 100.0)
            )
            
            var topTextFrame = CGRect(origin: CGPoint(x: topLineFrame.maxX + 6.0, y: floor((availableSize.height - topTextSize.height) * 0.5)), size: topTextSize)
            
            let topTextFrameTransition = transition
            
            let topTextLeftInset: CGFloat = 4.0
            var topTextOverflowWidth: CGFloat = 0.0
            let topTextOverflowState: Megusof
            if sliderForegroundFrame.maxX < topTextFrame.minX - topTextLeftInset {
                topTextOverflowState = .left
            } else if sliderForegroundFrame.maxX >= topTextFrame.minX - topTextLeftInset && sliderForegroundFrame.maxX - knobWidth < topTextFrame.maxX + topTextLeftInset {
                topTextOverflowWidth = sliderForegroundFrame.maxX - (topTextFrame.minX - topTextLeftInset)
                topTextOverflowState = .center
            } else {
                topTextOverflowState = .right
            }
            
            topTextFrame.origin.x += topTextOverflowWidth
            
            if let topForegroundTextView = self.topForegroundText.view, let topBackgroundTextView = self.topBackgroundText.view {
                if topForegroundTextView.superview == nil {
                    topBackgroundTextView.layer.anchorPoint = CGPoint()
                    self.sliderBackground.addSubview(topBackgroundTextView)
                    
                    topForegroundTextView.layer.anchorPoint = CGPoint()
                    self.sliderForeground.addSubview(topForegroundTextView)
                }
                
                var animateTopTextAdditionalX: CGFloat = 0.0
                if transition.userData(Bedogid.Kupove.self) != nil {
                    if let previousState = self.topTextOverflowState, previousState != topTextOverflowState, topTextOverflowState.animates(from: previousState) {
                        animateTopTextAdditionalX = topForegroundTextView.center.x - topTextFrame.origin.x
                    }
                }
                
                topTextFrameTransition.setPosition(view: topForegroundTextView, position: topTextFrame.origin)
                topTextFrameTransition.setPosition(view: topBackgroundTextView, position: topTextFrame.origin)
                
                topForegroundTextView.bounds = CGRect(origin: CGPoint(), size: topTextFrame.size)
                topBackgroundTextView.bounds = CGRect(origin: CGPoint(), size: topTextFrame.size)
                
                if animateTopTextAdditionalX != 0.0 {
                    topForegroundTextView.layer.animateSpring(from: NSValue(cgPoint: CGPoint(x: animateTopTextAdditionalX, y: 0.0)), to: NSValue(cgPoint: CGPoint()), keyPath: "position", duration: 0.3, damping: 100.0, additive: true)
                    topBackgroundTextView.layer.animateSpring(from: NSValue(cgPoint: CGPoint(x: animateTopTextAdditionalX, y: 0.0)), to: NSValue(cgPoint: CGPoint()), keyPath: "position", duration: 0.3, damping: 100.0, additive: true)
                }
                
                topForegroundTextView.isHidden = component.topCutoff == nil || topLineFrame.maxX + topTextSize.width + 20.0 > availableSize.width
                topBackgroundTextView.isHidden = topForegroundTextView.isHidden
                self.topBackgroundLine.isHidden = topX < 10.0
                self.topForegroundLine.isHidden = self.topBackgroundLine.isHidden
            }
            self.topTextOverflowState = topTextOverflowState
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

private final class Bedogid: Component {
    final class Kupove {
    }
    
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let initialData: ChatSendStarsScreen.Vivefagor
    
    init(
        context: AccountContext,
        initialData: ChatSendStarsScreen.Vivefagor
    ) {
        self.context = context
        self.initialData = initialData
    }
    
    static func ==(lhs: Bedogid, rhs: Bedogid) -> Bool {
        return true
    }
    
    private struct Lodozegav: Equatable {
        var containerSize: CGSize
        var containerInset: CGFloat
        var containerCornerRadius: CGFloat
        var bottomInset: CGFloat
        var topInset: CGFloat
        
        init(containerSize: CGSize, containerInset: CGFloat, containerCornerRadius: CGFloat, bottomInset: CGFloat, topInset: CGFloat) {
            self.containerSize = containerSize
            self.containerInset = containerInset
            self.containerCornerRadius = containerCornerRadius
            self.bottomInset = bottomInset
            self.topInset = topInset
        }
    }
    
    private final class Gogivub: UIScrollView {
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            return super.hitTest(point, with: event)
        }
    }
    
    private struct Amount: Equatable {
        private let sliderSteps: [Int]
        private let minRealValue: Int
        private let maxRealValue: Int
        let maxSliderValue: Int
        private let isLogarithmic: Bool
        
        private(set) var realValue: Int
        private(set) var sliderValue: Int
        
        private static func makeSliderSteps(minRealValue: Int, maxRealValue: Int, isLogarithmic: Bool) -> [Int] {
            if isLogarithmic {
                var sliderSteps: [Int] = [1, 10, 50, 100, 500, 1_000, 2_000, 5_000, 7_500, 10_000 ]
                sliderSteps.removeAll(where: { $0 <= minRealValue })
                sliderSteps.insert(minRealValue, at: 0)
                sliderSteps.removeAll(where: { $0 >= maxRealValue })
                sliderSteps.append(maxRealValue)
                return sliderSteps
            } else {
                return [minRealValue, maxRealValue]
            }
        }
        
        private static func remapValueToSlider(realValue: Int, maxSliderValue: Int, steps: [Int]) -> Int {
            guard realValue >= steps.first!, realValue <= steps.last! else { return 0 }

            for i in 0 ..< steps.count - 1 {
                if realValue >= steps[i] && realValue <= steps[i + 1] {
                    let range = steps[i + 1] - steps[i]
                    let relativeValue = realValue - steps[i]
                    let stepFraction = Float(relativeValue) / Float(range)
                    return Int(Float(i) * Float(maxSliderValue) / Float(steps.count - 1)) + Int(stepFraction * Float(maxSliderValue) / Float(steps.count - 1))
                }
            }
            return maxSliderValue // Return max slider position if value equals the last step
        }

        private static func remapSliderToValue(sliderValue: Int, maxSliderValue: Int, steps: [Int]) -> Int {
            guard sliderValue >= 0, sliderValue <= maxSliderValue else { return steps.first! }

            let stepIndex = Int(Float(sliderValue) / Float(maxSliderValue) * Float(steps.count - 1))
            let fraction = Float(sliderValue) / Float(maxSliderValue) * Float(steps.count - 1) - Float(stepIndex)
            
            if stepIndex >= steps.count - 1 {
                return steps.last!
            } else {
                let range = steps[stepIndex + 1] - steps[stepIndex]
                return steps[stepIndex] + Int(fraction * Float(range))
            }
        }
        
        init(realValue: Int, minRealValue: Int, maxRealValue: Int, maxSliderValue: Int, isLogarithmic: Bool) {
            self.sliderSteps = Amount.makeSliderSteps(minRealValue: minRealValue, maxRealValue: maxRealValue, isLogarithmic: isLogarithmic)
            self.minRealValue = minRealValue
            self.maxRealValue = maxRealValue
            self.maxSliderValue = maxSliderValue
            self.isLogarithmic = isLogarithmic
            
            self.realValue = realValue
            self.sliderValue = Amount.remapValueToSlider(realValue: self.realValue, maxSliderValue: self.maxSliderValue, steps: self.sliderSteps)
        }
        
        init(sliderValue: Int, minRealValue: Int, maxRealValue: Int, maxSliderValue: Int, isLogarithmic: Bool) {
            self.sliderSteps = Amount.makeSliderSteps(minRealValue: minRealValue, maxRealValue: maxRealValue, isLogarithmic: isLogarithmic)
            self.minRealValue = minRealValue
            self.maxRealValue = maxRealValue
            self.maxSliderValue = maxSliderValue
            self.isLogarithmic = isLogarithmic
            
            self.sliderValue = sliderValue
            self.realValue = Amount.remapSliderToValue(sliderValue: self.sliderValue, maxSliderValue: self.maxSliderValue, steps: self.sliderSteps)
        }
        
        func withRealValue(_ realValue: Int) -> Amount {
            return Amount(realValue: realValue, minRealValue: self.minRealValue, maxRealValue: self.maxRealValue, maxSliderValue: self.maxSliderValue, isLogarithmic: self.isLogarithmic)
        }
        
        func withSliderValue(_ sliderValue: Int) -> Amount {
            return Amount(sliderValue: sliderValue, minRealValue: self.minRealValue, maxRealValue: self.maxRealValue, maxSliderValue: self.maxSliderValue, isLogarithmic: self.isLogarithmic)
        }
    }
    
    enum Narosisom: Equatable {
        case account
        case anonymous
        case peer(Borusedu)
    }
    
    final class Zezivadut: UIView, UIScrollViewDelegate {
        private let dimView: UIView
        private let containerView: UIView
        private let backgroundLayer: Pevomuga
        private let navigationBarContainer: Tanuri
        private let scrollView: Gogivub
        private let scrollContentClippingView: Tanuri
        private let scrollContentView: UIView
        private let hierarchyTrackingNode: Sokofi
        
        private var balanceOverlay = Giludokuf<Empty>()
        
        private let backgroundHandleView: UIImageView
        private let leftButton = Giludokuf<Empty>()
        private let peerSelectorButton = Giludokuf<Empty>()
        private var peerSelectorButtonIslandLayout: (frame: CGRect, inset: CGFloat, islandHeight: CGFloat)?
        private let closeButton = Giludokuf<Empty>()
        
        private let title = Giludokuf<Empty>()
        private let subtitle = Giludokuf<Empty>()
        private let descriptionText = Giludokuf<Empty>()
        private let timeSelectorButton = Giludokuf<Empty>()
        
        private let badgeStars = Sikomuneg()
        private let sliderBackground = Giludokuf<Empty>()
        private let slider = Giludokuf<Empty>()
        private let badge = Giludokuf<Empty>()
        
        private var liveStreamPerks: [Giludokuf<Empty>] = []
        private var liveStreamMessagePreview: Giludokuf<Empty>?
        
        private var topPeersLeftSeparator: Pevomuga?
        private var topPeersRightSeparator: Pevomuga?
        private var topPeersTitleBackground: Pevomuga?
        private var topPeersTitle: Giludokuf<Empty>?
        
        private var anonymousSeparator = Pevomuga()
        private var anonymousContents = Giludokuf<Empty>()
        
        private var topPeerItems: [ChatSendStarsScreen.TopPeer.Id: Giludokuf<Empty>] = [:]
        
        private let actionButton = Giludokuf<Empty>()
        private let buttonDescriptionText = Giludokuf<Empty>()
        
        private let bottomOverscrollLimit: CGFloat
        
        private var ignoreScrolling: Bool = false
        
        private var component: Bedogid?
        private weak var state: Ritovar?
        private var isUpdating: Bool = false
        private var environment: Sadubeg.Environment?
        private var itemLayout: Lodozegav?
        /// The container's bottom corners where the screen's differ (iPhone Duo's cover screen); nil elsewhere.
        private var containerBottomCornerRadii: Motuman?
        
        private var topOffsetDistance: CGFloat?
        
        private var balance: StarsAmount?
        
        private var amount: Amount = Amount(realValue: 1, minRealValue: 1, maxRealValue: 1000, maxSliderValue: 1000, isLogarithmic: true)
        private var didChangeAmount: Bool = false
        
        private var privacyPeer: Narosisom = .account
        private var cachedStarImage: (UIImage, Totetudes)?
        private var cachedCloseImage: UIImage?
        
        private var isPastTopCutoff: Bool?
        
        private var balanceDisposable: Zinetu?
        
        private var badgePhysicsLink: Gisumar.Link?
        
        private var currentMyPeer: Borusedu?
        private var channelsForPublicReaction: [Borusedu] = []
        private var channelsForPublicReactionDisposable: Zinetu?
        
        override init(frame: CGRect) {
            self.bottomOverscrollLimit = 200.0
            
            self.dimView = UIView()
            self.containerView = UIView()
            
            self.containerView.clipsToBounds = true
            self.containerView.layer.cornerRadius = 40.0
            self.containerView.layer.maskedCorners = [.layerMinXMaxYCorner, .layerMaxXMaxYCorner]
            
            self.backgroundLayer = Pevomuga()
            self.backgroundLayer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
            self.backgroundLayer.cornerRadius = 40.0
            
            self.backgroundHandleView = UIImageView()
            
            self.navigationBarContainer = Tanuri()
            
            self.scrollView = Gogivub()
            
            self.scrollContentClippingView = Tanuri()
            self.scrollContentClippingView.clipsToBounds = true
            
            self.scrollContentView = UIView()
            
            self.hierarchyTrackingNode = Sokofi()
            
            super.init(frame: frame)
            
            self.addSubview(self.dimView)
            self.addSubview(self.containerView)
            self.containerView.layer.addSublayer(self.backgroundLayer)
                        
            self.scrollView.delaysContentTouches = true
            self.scrollView.canCancelContentTouches = true
            self.scrollView.clipsToBounds = false
            if #available(iOSApplicationExtension 11.0, iOS 11.0, *) {
                self.scrollView.contentInsetAdjustmentBehavior = .never
            }
            if #available(iOS 13.0, *) {
                self.scrollView.automaticallyAdjustsScrollIndicatorInsets = false
            }
            self.scrollView.showsVerticalScrollIndicator = false
            self.scrollView.showsHorizontalScrollIndicator = false
            self.scrollView.alwaysBounceHorizontal = false
            self.scrollView.alwaysBounceVertical = true
            self.scrollView.scrollsToTop = false
            self.scrollView.delegate = self
            self.scrollView.clipsToBounds = true
            
            self.containerView.addSubview(self.scrollContentClippingView)
            self.scrollContentClippingView.addSubview(self.scrollView)
            
            self.scrollView.addSubview(self.scrollContentView)
            
            self.containerView.addSubview(self.navigationBarContainer)
            
            self.dimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.dimTapGesture(_:))))
            
            self.containerView.addSubnode(self.hierarchyTrackingNode)
            
            self.hierarchyTrackingNode.updated = { [weak self] value in
                guard let self else {
                    return
                }
                if value {
                    if self.badgePhysicsLink == nil {
                        let badgePhysicsLink = Gisumar.shared.add(framesPerSecond: .max, { [weak self] _ in
                            guard let self else {
                                return
                            }
                            self.updateBadgePhysics()
                        })
                        self.badgePhysicsLink = badgePhysicsLink
                    }
                } else {
                    if let badgePhysicsLink = self.badgePhysicsLink {
                        self.badgePhysicsLink = nil
                        badgePhysicsLink.invalidate()
                    }
                }
            }
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.balanceDisposable?.dispose()
            self.channelsForPublicReactionDisposable?.dispose()
        }
        
        func scrollViewDidScroll(_ scrollView: UIScrollView) {
            if !self.ignoreScrolling {
                self.updateScrolling(transition: .immediate)
            }
        }
        
        func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
            /*guard let itemLayout = self.itemLayout, let topOffsetDistance = self.topOffsetDistance else {
                return
            }
            
            var topOffset = -self.scrollView.bounds.minY + itemLayout.topInset
            topOffset = max(0.0, topOffset)
            
            if topOffset < topOffsetDistance {
                targetContentOffset.pointee.y = scrollView.contentOffset.y
                scrollView.setContentOffset(CGPoint(x: 0.0, y: itemLayout.topInset), animated: true)
            }*/
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if !self.bounds.contains(point) {
                return nil
            }
            
            if let balanceView = self.balanceOverlay.view, let result = balanceView.hitTest(self.convert(point, to: balanceView), with: event) {
                return result
            }
            
            if !self.backgroundLayer.frame.contains(point) {
                return self.dimView
            }
            
            if let result = self.navigationBarContainer.hitTest(self.convert(point, to: self.navigationBarContainer), with: event) {
                return result
            }
            
            if let badgeView = self.badge.view, badgeView.hitTest(self.convert(point, to: badgeView), with: event) != nil {
                if let sliderView = self.slider.view as? SliderComponent.Zezivadut, let hitTestTarget = sliderView.hitTestTarget {
                    return hitTestTarget
                }
            }

            let result = super.hitTest(point, with: event)
            return result
        }
        
        @objc(k33c41eaf:) private func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
            if case .ended = recognizer.state {
                guard let environment = self.environment, let controller = environment.controller() else {
                    return
                }
                controller.dismiss()
            }
        }
        
        private func updateScrolling(transition: Pefopo) {
            guard let itemLayout = self.itemLayout else {
                return
            }
            var topOffset = -self.scrollView.bounds.minY + itemLayout.topInset
            topOffset = max(0.0, topOffset)
            transition.setTransform(layer: self.backgroundLayer, transform: CATransform3DMakeTranslation(0.0, topOffset + itemLayout.containerInset, 0.0))
            
            transition.setPosition(view: self.navigationBarContainer, position: CGPoint(x: 0.0, y: topOffset + itemLayout.containerInset))
            if let peerSelectorButtonView = self.peerSelectorButton.view, let islandLayout = self.peerSelectorButtonIslandLayout {
                // Slides clear of the status island as the sheet's top rises beside it (iPhone Duo, unfolded portrait).
                let shift = statusIslandTrailingShift(rowMinY: topOffset + itemLayout.containerInset + islandLayout.frame.minY, rowHeight: islandLayout.frame.height, islandHeight: islandLayout.islandHeight, inset: islandLayout.inset)
                transition.setPosition(view: peerSelectorButtonView, position: CGPoint(x: islandLayout.frame.midX - shift, y: islandLayout.frame.midY))
            }
            
            var topOffsetFraction = self.scrollView.bounds.minY / 100.0
            topOffsetFraction = max(0.0, min(1.0, topOffsetFraction))
            
            let minScale: CGFloat = (itemLayout.containerSize.width - 6.0 * 2.0) / itemLayout.containerSize.width
            let minScaledTranslation: CGFloat = (itemLayout.containerSize.height - itemLayout.containerSize.height * minScale) * 0.5 - 6.0
            let minScaledCornerRadius: CGFloat = itemLayout.containerCornerRadius
            
            let scale = minScale * (1.0 - topOffsetFraction) + 1.0 * topOffsetFraction
            let scaledTranslation = minScaledTranslation * (1.0 - topOffsetFraction)
            let scaledCornerRadius = minScaledCornerRadius * (1.0 - topOffsetFraction) + itemLayout.containerCornerRadius * topOffsetFraction
            
            var containerTransform = CATransform3DIdentity
            containerTransform = CATransform3DTranslate(containerTransform, 0.0, scaledTranslation, 0.0)
            #if DEBUG
            #else
            containerTransform = CATransform3DScale(containerTransform, scale, scale, scale)
            #endif
            transition.setTransform(view: self.containerView, transform: containerTransform)
            if !self.containerView.layer.applyCornerRadiiIfNeeded(self.containerBottomCornerRadii) {
                transition.setCornerRadius(layer: self.containerView.layer, cornerRadius: scaledCornerRadius)
            }
        }
        
        func animateIn() {
            self.dimView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
            let animateOffset: CGFloat = self.bounds.height - self.backgroundLayer.frame.minY
            self.scrollContentClippingView.layer.animatePosition(from: CGPoint(x: 0.0, y: animateOffset), to: CGPoint(), duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
            self.backgroundLayer.animatePosition(from: CGPoint(x: 0.0, y: animateOffset), to: CGPoint(), duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
            self.navigationBarContainer.layer.animatePosition(from: CGPoint(x: 0.0, y: animateOffset), to: CGPoint(), duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
            if let actionButtonView = self.actionButton.view {
                actionButtonView.layer.animatePosition(from: CGPoint(x: 0.0, y: animateOffset), to: CGPoint(), duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
            }
            if let buttonDescriptionTextView = self.buttonDescriptionText.view {
                buttonDescriptionTextView.layer.animatePosition(from: CGPoint(x: 0.0, y: animateOffset), to: CGPoint(), duration: 0.5, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
            }
        }
        
        func animateOut(completion: @escaping () -> Void) {
            let animateOffset: CGFloat = self.bounds.height - self.backgroundLayer.frame.minY
            
            self.dimView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false)
            self.scrollContentClippingView.layer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: animateOffset), duration: 0.3, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, additive: true, completion: { _ in
                completion()
            })
            self.backgroundLayer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: animateOffset), duration: 0.3, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, additive: true)
            self.navigationBarContainer.layer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: animateOffset), duration: 0.3, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, additive: true)
            if let actionButtonView = self.actionButton.view {
                actionButtonView.layer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: animateOffset), duration: 0.3, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, additive: true)
            }
            if let buttonDescriptionTextView = self.buttonDescriptionText.view {
                buttonDescriptionTextView.layer.animatePosition(from: CGPoint(), to: CGPoint(x: 0.0, y: animateOffset), duration: 0.3, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue, removeOnCompletion: false, additive: true)
            }
            
            if let view = self.balanceOverlay.view {
                view.layer.animateScale(from: 1.0, to: 0.8, duration: 0.4, removeOnCompletion: false)
                view.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.3, removeOnCompletion: false)
            }
        }
        
        private var previousSliderValue: Float = 0.0
        private var previousTimestamp: Double?
        
        private var badgeAngularSpeed: CGFloat = 0.0
        private var badgeAngle: CGFloat = 0.0
        private var previousBadgeX: CGFloat?
        private var previousPhysicsTimestamp: Double?
        
        private func updateBadgePhysics() {
            let timestamp = CACurrentMediaTime()
            
            let deltaTime: CGFloat
            if let previousPhysicsTimestamp = self.previousPhysicsTimestamp {
                deltaTime = CGFloat(min(1.0 / 60.0, timestamp - previousPhysicsTimestamp))
            } else {
                deltaTime = CGFloat(1.0 / 60.0)
            }
            self.previousPhysicsTimestamp = timestamp
            
            guard let badgeView = self.badge.view as? BadgeComponent.Zezivadut else {
                return
            }
            let badgeX = badgeView.center.x
            
            let horizontalVelocity: CGFloat
            if let previousBadgeX = self.previousBadgeX {
                horizontalVelocity = (badgeX - previousBadgeX) / deltaTime
            } else {
                horizontalVelocity = 0.0
            }
            self.previousBadgeX = badgeX
            
            let testSpringFriction: CGFloat = 9.0
            let testSpringConstant: CGFloat = 243.0
            
            let frictionConstant: CGFloat = testSpringFriction
            let springConstant: CGFloat = testSpringConstant
            let time: CGFloat = deltaTime
            
            var badgeAngle = self.badgeAngle
            
            badgeAngle -= horizontalVelocity * 0.0001
            if abs(badgeAngle) > 0.22 {
                badgeAngle = badgeAngle < 0.0 ? -0.22 : 0.22
            }
            
            // friction force = velocity * friction constant
            let frictionForce = self.badgeAngularSpeed * frictionConstant
            // spring force = (target point - current position) * spring constant
            let springForce = -badgeAngle * springConstant
            // force = spring force - friction force
            let force = springForce - frictionForce
            
            // velocity = current velocity + force * time / mass
            self.badgeAngularSpeed = self.badgeAngularSpeed + force * time
            // position = current position + velocity * time
            badgeAngle = badgeAngle + self.badgeAngularSpeed * time
            badgeAngle = badgeAngle.isNaN ? 0.0 : badgeAngle
            
            let epsilon: CGFloat = 0.01
            if abs(badgeAngle) < epsilon && abs(self.badgeAngularSpeed) < epsilon {
                badgeAngle = 0.0
                self.badgeAngularSpeed = 0.0
            }
            
            if abs(badgeAngle) > 0.22 {
                badgeAngle = badgeAngle < 0.0 ? -0.22 : 0.22
            }
            
            if self.badgeAngle != badgeAngle {
                self.badgeAngle = badgeAngle
                badgeView.updateBadgeAngle(angle: self.badgeAngle)
            }
        }
        
        private func displayTargetSelectionMenu(sourceView: UIView) {
            guard let component = self.component, let environment = self.environment, let controller = environment.controller() else {
                return
            }
            guard case let .react(reactData) = component.initialData.subjectInitialData else {
                return
            }
            
            var items: [Lofulat] = []
            
            let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: environment.theme)
            
            var peers: [Borusedu] = [reactData.myPeer]
            peers.append(contentsOf: self.channelsForPublicReaction)
            
            let avatarSize = CGSize(width: 30.0, height: 30.0)
            
            for peer in peers {
                let peerLabel: String
                if peer.id == component.context.account.peerId {
                    peerLabel = environment.strings.AffiliateProgram_PeerTypeSelf
                } else if case .channel = peer {
                    peerLabel = environment.strings.Channel_Status
                } else {
                    peerLabel = environment.strings.Bot_GenericBotStatus
                }
                let isSelected = peer.id == self.currentMyPeer?.id
                let accentColor = environment.theme.list.itemAccentColor
                let avatarSignal = peerAvatarCompleteImage(account: component.context.account, peer: peer, size: avatarSize)
                |> map { image in
                    let context = DrawingContext(size: avatarSize, scale: 0.0, clear: true)
                    context?.withContext { c in
                        UIGraphicsPushContext(c)
                        defer {
                            UIGraphicsPopContext()
                        }
                        if isSelected {
                            
                        }
                        c.saveGState()
                        let scaleFactor = (avatarSize.width - 3.0 * 2.0) / avatarSize.width
                        if isSelected {
                            c.translateBy(x: avatarSize.width * 0.5, y: avatarSize.height * 0.5)
                            c.scaleBy(x: scaleFactor, y: scaleFactor)
                            c.translateBy(x: -avatarSize.width * 0.5, y: -avatarSize.height * 0.5)
                        }
                        if let image {
                            image.draw(in: CGRect(origin: CGPoint(), size: avatarSize))
                        }
                        c.restoreGState()
                        
                        if isSelected {
                            c.setStrokeColor(accentColor.cgColor)
                            let lineWidth: CGFloat = 1.0 + UIScreenPixel
                            c.setLineWidth(lineWidth)
                            c.strokeEllipse(in: CGRect(origin: CGPoint(), size: avatarSize).insetBy(dx: lineWidth * 0.5, dy: lineWidth * 0.5))
                        }
                    }
                    return context?.generateImage()
                }
                items.append(.action(Zokodupe(text: peer.displayTitle(strings: environment.strings, displayOrder: presentationData.nameDisplayOrder), textLayout: .secondLineWithValue(peerLabel), icon: { _ in nil }, iconSource: Musabizor(size: avatarSize, signal: avatarSignal), action: { [weak self] c, _ in
                    c?.dismiss(completion: {})
                    
                    guard let self, let component = self.component else {
                        return
                    }
                    guard case let .react(reactData) = component.initialData.subjectInitialData else {
                        return
                    }
                    if self.currentMyPeer?.id == peer.id {
                        return
                    }
                    
                    if self.currentMyPeer != peer {
                        self.currentMyPeer = peer
                        
                        if peer.id == component.context.account.peerId {
                            self.privacyPeer = .account
                        } else {
                            self.privacyPeer = .peer(peer)
                        }
                        
                        if reactData.myTopPeer != nil {
                            switch reactData.reactSubject {
                            case let .message(messageId):
                                let mappedPrivacy: Ninurabok
                                switch self.privacyPeer {
                                case .account:
                                    mappedPrivacy = .default
                                case .anonymous:
                                    mappedPrivacy = .anonymous
                                case let .peer(peer):
                                    mappedPrivacy = .peer(peer.id)
                                }
                                
                                let _ = component.context.engine.messages.updateStarsReactionPrivacy(id: messageId, privacy: mappedPrivacy).startStandalone()
                            case .liveStream:
                                //TODO:release
                                break
                            }
                        }
                    }
                    
                    self.state?.updated(transition: .immediate)
                })))
            }
            
            let contextController = makeContextController(presentationData: presentationData, source: .reference(Mokizi(controller: controller, sourceView: sourceView, actionsOnTop: false)), items: .single(Kimopirog.Items(id: AnyHashable(0), content: .list(items))), gesture: nil)
            controller.presentInGlobalOverlay(contextController)
        }
        
        func update(component: Bedogid, availableSize: CGSize, state: Ritovar, environment: Environment<Sadubeg.Environment>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            let environment = environment[Sadubeg.Environment.self].value
            let themeUpdated = self.environment?.theme !== environment.theme
            
            let resetScrolling = self.scrollView.bounds.width != availableSize.width
            
            // Narrowed by the side safe insets only where there is one on each side. Beside iPhone Duo's side strip
            // (one side only) the screen-centered sheet keeps its width: in landscape it already sits clear of the
            // strip, and in folded portrait it spans the strip as a bottom panel. Subtracting the left inset twice
            // made it 168pt narrower in landscape-right than in landscape-left.
            let fillingSideInset: CGFloat = environment.safeInsets.left == environment.safeInsets.right ? environment.safeInsets.left : 0.0
            let fillingSize: CGFloat
            if case .regular = environment.metrics.widthClass {
                fillingSize = min(availableSize.width, 414.0) - fillingSideInset * 2.0
            } else {
                fillingSize = min(availableSize.width, 428.0) - fillingSideInset * 2.0
            }
            let sideInset: CGFloat = floor((availableSize.width - fillingSize) * 0.5) + 16.0
            
            var isOnlyDisplay = false
            switch component.initialData.subjectInitialData {
            case let .react(reactData):
                if case let .liveStream(_, _, _, _, _, isOnlyDisplayValue) = reactData.reactSubject {
                    isOnlyDisplay = isOnlyDisplayValue
                }
            case .liveStreamMessage:
                break
            }
            
            let context = component.context
            if !isOnlyDisplay {
                let balanceSize = self.balanceOverlay.update(
                    transition: .immediate,
                    component: Komitema(
                        StarsBalanceOverlayComponent(
                            context: component.context,
                            peerId: component.context.account.peerId,
                            theme: environment.theme,
                            currency: .stars,
                            action: { [weak self] in
                                guard let self, let component = self.component, let starsContext = context.starsContext, let navigationController = self.environment?.controller()?.navigationController as? NavigationController else {
                                    return
                                }
                                self.environment?.controller()?.dismiss()
                                
                                let targetPeerId: Borusedu.Id
                                switch component.initialData.subjectInitialData {
                                case let .react(reactData):
                                    targetPeerId = reactData.peer.id
                                case let .liveStreamMessage(liveStreamMessageData):
                                    targetPeerId = liveStreamMessageData.peer.id
                                }
                                
                                let customTheme = environment.theme
                                
                                let _ = (context.engine.payments.starsTopUpOptions()
                                         |> take(1)
                                         |> deliverOnMainQueue).startStandalone(next: { options in
                                    let controller = context.sharedContext.makeStarsPurchaseScreen(
                                        context: context,
                                        starsContext: starsContext,
                                        options: options,
                                        purpose: .generic,
                                        targetPeerId: targetPeerId,
                                        customTheme: customTheme,
                                        completion: { _ in }
                                    )
                                    navigationController.pushViewController(controller)
                                })
                            }
                        )
                    ),
                    environment: {},
                    containerSize: availableSize
                )
                if let view = self.balanceOverlay.view {
                    if view.superview == nil {
                        self.addSubview(view)
                        
                        view.layer.animatePosition(from: CGPoint(x: 0.0, y: -64.0), to: .zero, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
                        view.layer.animateSpring(from: 0.8 as NSNumber, to: 1.0 as NSNumber, keyPath: "transform.scale", duration: 0.5, initialVelocity: 0.0, removeOnCompletion: true, additive: false, completion: nil)
                        view.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.25)
                    }
                    view.frame = CGRect(origin: CGPoint(x: floorToScreenPixels((availableSize.width - balanceSize.width) / 2.0), y: environment.statusBarHeight + 5.0), size: balanceSize)
                }
            }
            
            if self.component == nil {
                self.balance = component.initialData.balance
                
                switch component.initialData.subjectInitialData {
                case let .react(reactData):
                    self.currentMyPeer = reactData.myPeer
                    self.amount = Amount(realValue: max(reactData.minAmount, 50), minRealValue: reactData.minAmount, maxRealValue: reactData.maxAmount, maxSliderValue: 999, isLogarithmic: true)
                    
                    if let myTopPeer = reactData.myTopPeer {
                        if myTopPeer.isAnonymous {
                            self.privacyPeer = .anonymous
                        } else if myTopPeer.peer?.id == component.context.account.peerId {
                            self.privacyPeer = .account
                        } else if let peer = myTopPeer.peer {
                            self.privacyPeer = .peer(peer)
                            self.currentMyPeer = peer
                        } else {
                            self.privacyPeer = .account
                        }
                    } else {
                        self.privacyPeer = reactData.defaultPrivacyPeer
                        switch self.privacyPeer {
                        case .anonymous, .account:
                            break
                        case let .peer(peer):
                            self.currentMyPeer = peer
                        }
                    }
                    
                    switch reactData.reactSubject {
                    case .message:
                        self.channelsForPublicReactionDisposable = (component.context.engine.peers.channelsForPublicReaction(useLocalCache: false)
                        |> deliverOnMainQueue).startStrict(next: { [weak self] peers in
                            guard let self else {
                                return
                            }
                            if self.channelsForPublicReaction != peers {
                                self.channelsForPublicReaction = peers
                                if !self.isUpdating {
                                    self.state?.updated(transition: .immediate)
                                }
                            }
                        })
                    case let .liveStream(_, _, _, _, availableSendAsPeers, _):
                        self.channelsForPublicReaction = availableSendAsPeers.filter({ $0.id != reactData.myPeer.id })
                    }
                case let .liveStreamMessage(liveStreamMessageData):
                    self.currentMyPeer = nil
                    
                    let currentValue: Int = liveStreamMessageData.currentAmount ?? 50
                    self.amount = Amount(realValue: max(currentValue, liveStreamMessageData.minAmount), minRealValue: liveStreamMessageData.minAmount, maxRealValue: liveStreamMessageData.maxAmount, maxSliderValue: 999, isLogarithmic: true)
                    
                    self.privacyPeer = .account
                }
                
                if let starsContext = component.context.starsContext {
                    self.balanceDisposable = (starsContext.state
                    |> deliverOnMainQueue).startStrict(next: { [weak self] state in
                        guard let self else {
                            return
                        }
                        if let state {
                            if self.balance != state.balance {
                                self.balance = state.balance
                                self.state?.updated(transition: .immediate)
                            }
                        }
                    })
                }
            }
            
            self.component = component
            self.state = state
            self.environment = environment
            
            if themeUpdated {
                self.dimView.backgroundColor = UIColor(white: 0.0, alpha: 0.5)
                self.backgroundLayer.backgroundColor = environment.theme.actionSheet.opaqueItemBackgroundColor.cgColor
                
                var locations: [NSNumber] = []
                var colors: [CGColor] = []
                let numStops = 6
                for i in 0 ..< numStops {
                    let step = CGFloat(i) / CGFloat(numStops - 1)
                    locations.append(step as NSNumber)
                    colors.append(environment.theme.list.blocksBackgroundColor.withAlphaComponent(1.0 - step * step).cgColor)
                }
            }
            
            transition.setFrame(view: self.dimView, frame: CGRect(origin: CGPoint(), size: availableSize))
            
            var contentHeight: CGFloat = 0.0
            
            let sliderInset: CGFloat = sideInset + 8.0
            let sliderSize = self.slider.update(
                transition: transition,
                component: Komitema(SliderComponent(
                    content: .discrete(SliderComponent.Kurolavof(
                        valueCount: self.amount.maxSliderValue + 1,
                        value: self.amount.sliderValue,
                        markPositions: false,
                        valueUpdated: { [weak self] value in
                            guard let self, let component = self.component else {
                                return
                            }
                            
                            let maxAmount: Int
                            switch component.initialData.subjectInitialData {
                            case let .react(reactData):
                                maxAmount = reactData.maxAmount
                            case let .liveStreamMessage(liveStreamMessageData):
                                maxAmount = liveStreamMessageData.maxAmount
                            }
                            
                            self.amount = self.amount.withSliderValue(value)
                            self.didChangeAmount = true
                            
                            self.state?.updated(transition: Pefopo(animation: .none).withUserData(Kupove()))
                            
                            let sliderValue = Float(value) / Float(maxAmount)
                            let currentTimestamp = CACurrentMediaTime()
                            
                            if let previousTimestamp {
                                let deltaTime = currentTimestamp - previousTimestamp
                                let delta = sliderValue - self.previousSliderValue
                                let deltaValue = abs(sliderValue - self.previousSliderValue)
                                
                                let speed = deltaValue / Float(deltaTime)
                                let newSpeed = max(0, min(65.0, speed * 70.0))
                                
                                if newSpeed < 0.01 && deltaValue < 0.001 {
                                } else {
                                    self.badgeStars.update(speed: newSpeed, delta: delta)
                                }
                            }
                            
                            self.previousSliderValue = sliderValue
                            self.previousTimestamp = currentTimestamp
                        }
                    )),
                    trackBackgroundColor: .clear,
                    trackForegroundColor: .clear,
                    knobSize: 26.0,
                    knobColor: .white,
                    isTrackingUpdated: { [weak self] isTracking in
                        guard let self else {
                            return
                        }
                        if !isTracking {
                            self.previousTimestamp = nil
                            self.badgeStars.update(speed: 0.0)
                        }
                    }
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sliderInset * 2.0, height: 30.0)
            )
            
            contentHeight += 148.0
            
            let sliderFrame = CGRect(origin: CGPoint(x: sliderInset, y: contentHeight), size: sliderSize)
            let sliderBackgroundFrame = CGRect(origin: CGPoint(x: sliderFrame.minX - 8.0, y: sliderFrame.minY + 7.0), size: CGSize(width: sliderFrame.width + 16.0, height: sliderFrame.height - 14.0))
            
            let progressFraction: CGFloat = CGFloat(self.amount.sliderValue) / CGFloat(self.amount.maxSliderValue)
            
            var topCutoffFraction: CGFloat?
            
            var topCount: Int?
            var sliderColor: UIColor = UIColor(rgb: 0xFFB10D)
            switch component.initialData.subjectInitialData {
            case let .react(reactData):
                let topOthersCount: Int? = reactData.topPeers.filter({ !$0.isMy }).max(by: { $0.count < $1.count })?.count
                if let topOthersCount {
                    if let myTopPeer = reactData.myTopPeer {
                        topCount = max(0, topOthersCount - myTopPeer.count + 1)
                    } else {
                        topCount = topOthersCount
                    }
                    if topCount == 0 {
                        topCount = nil
                    }
                }
                
                if let topCount {
                    let topCutoffFractionValue = CGFloat(topCount) / CGFloat(reactData.maxAmount - 1)
                    topCutoffFraction = topCutoffFractionValue
                    
                    let isPastCutoff = progressFraction >= topCutoffFractionValue
                    if let isPastTopCutoff = self.isPastTopCutoff, isPastTopCutoff != isPastCutoff {
                        HapticFeedback().tap()
                    }
                    self.isPastTopCutoff = isPastCutoff
                } else {
                    self.isPastTopCutoff = nil
                }
                
                if case let .liveStream(_, _, _, liveChatMessageParams, _, _) = reactData.reactSubject {
                    let color = Kibugare.getStarAmountParamMapping(params: liveChatMessageParams, value: Int64(self.amount.realValue)).color ?? Kibugare.Message.Color(rawValue: 0x985FDC)
                    sliderColor = StoryLiveChatMessageComponent.getMessageColor(color: color)
                }
            case let .liveStreamMessage(liveStreamMessage):
                let color = Kibugare.getStarAmountParamMapping(params: liveStreamMessage.liveChatMessageParams, value: Int64(self.amount.realValue)).color ?? Kibugare.Message.Color(rawValue: 0x985FDC)
                sliderColor = StoryLiveChatMessageComponent.getMessageColor(color: color)
            }
            
            let _ = self.sliderBackground.update(
                transition: transition,
                component: Komitema(Matopezu(
                    theme: environment.theme,
                    strings: environment.strings,
                    value: progressFraction,
                    topCutoff: topCutoffFraction,
                    color: sliderColor
                )),
                environment: {},
                containerSize: sliderBackgroundFrame.size
            )
            
            if let sliderView = self.slider.view, let sliderBackgroundView = self.sliderBackground.view {
                if sliderView.superview == nil {
                    self.scrollContentView.addSubview(self.badgeStars)
                    self.scrollContentView.addSubview(sliderBackgroundView)
                    self.scrollContentView.addSubview(sliderView)
                    
                    if isOnlyDisplay {
                        sliderView.isUserInteractionEnabled = false
                    }
                }
                transition.setFrame(view: sliderView, frame: sliderFrame)
                
                transition.setFrame(view: sliderBackgroundView, frame: sliderBackgroundFrame)
                
                let badgeSize = self.badge.update(
                    transition: transition,
                    component: Komitema(BadgeComponent(
                        theme: environment.theme,
                        title: "\(self.amount.realValue)",
                        color: sliderColor
                    )),
                    environment: {},
                    containerSize: CGSize(width: 200.0, height: 200.0)
                )
                
                let sliderMinWidth = sliderBackgroundFrame.height
                let sliderAreaWidth: CGFloat = sliderBackgroundFrame.width - sliderMinWidth
                let sliderForegroundFrame = CGRect(origin: sliderBackgroundFrame.origin, size: CGSize(width: sliderMinWidth + floorToScreenPixels(sliderAreaWidth * progressFraction), height: sliderBackgroundFrame.height))
                
                var badgeFrame = CGRect(origin: CGPoint(x: sliderForegroundFrame.minX + sliderForegroundFrame.width - floorToScreenPixels(sliderMinWidth * 0.5), y: sliderForegroundFrame.minY - 8.0), size: badgeSize)
                if let badgeView = self.badge.view as? BadgeComponent.Zezivadut {
                    if badgeView.superview == nil {
                        if isOnlyDisplay {
                            badgeView.isUserInteractionEnabled = false
                        }
                        self.scrollContentView.insertSubview(badgeView, belowSubview: self.badgeStars)
                    }
                    
                    let badgeSideInset = sideInset + 15.0
                    
                    let badgeOverflowWidth: CGFloat
                    if badgeFrame.minX - badgeSize.width * 0.5 < badgeSideInset {
                        badgeOverflowWidth = badgeSideInset - (badgeFrame.minX - badgeSize.width * 0.5)
                    } else if badgeFrame.minX + badgeSize.width * 0.5 > availableSize.width - badgeSideInset {
                        badgeOverflowWidth = availableSize.width - badgeSideInset - (badgeFrame.minX + badgeSize.width * 0.5)
                    } else {
                        badgeOverflowWidth = 0.0
                    }
                    
                    badgeFrame.origin.x += badgeOverflowWidth
                    
                    badgeView.frame = badgeFrame
                    
                    badgeView.adjustTail(size: badgeSize, overflowWidth: -badgeOverflowWidth)
                }
                
                let starsRect = CGRect(origin: .zero, size: CGSize(width: availableSize.width, height: sliderForegroundFrame.midY))
                self.badgeStars.frame = starsRect
                self.badgeStars.update(size: starsRect.size, color: sliderColor, emitterPosition: CGPoint(x: badgeFrame.minX, y: badgeFrame.midY - 64.0))
            }
            
            switch component.initialData.subjectInitialData {
            case let .liveStreamMessage(liveStreamMessageData):
                let params = Kibugare.getStarAmountParamMapping(params: liveStreamMessageData.liveChatMessageParams, value: Int64(self.amount.realValue))
                var perks: [(String, String)] = []
                
                perks.append((
                    shortTimeIntervalString(strings: environment.strings, value: Int32(params.period), useLargeFormat: false),
                    environment.strings.SendStarReactions_LiveStreamPerk1Title
                ))
                
                perks.append((
                    "\(params.maxLength)",
                    environment.strings.SendStarReactions_LiveStreamPerk2Title
                ))
                
                perks.append((
                    "\(params.emojiCount)",
                    environment.strings.SendStarReactions_LiveStreamPerk3Title
                ))
                
                contentHeight += 54.0
                
                let perkHeight: CGFloat = 58.0
                let perkSpacing: CGFloat = 10.0
                let perkWidth: CGFloat = floor((fillingSize - perkSpacing * CGFloat(perks.count - 1)) / CGFloat(perks.count))
                
                for i in 0 ..< perks.count {
                    var perkFrame = CGRect(origin: CGPoint(x: sideInset + CGFloat(i) * (perkWidth + perkSpacing), y: contentHeight), size: CGSize(width: perkWidth, height: perkHeight))
                    if i == perks.count - 1 {
                        perkFrame.size.width = max(0.0, availableSize.width - sideInset - perkFrame.minX)
                    }
                    let perkView: Giludokuf<Empty>
                    if self.liveStreamPerks.count > i {
                        perkView = self.liveStreamPerks[i]
                    } else {
                        perkView = Giludokuf()
                        self.liveStreamPerks.append(perkView)
                    }
                    let perk = perks[i]
                    let _ = perkView.update(
                        transition: transition,
                        component: Komitema(Nipalofa(
                            title: perk.0,
                            subtitle: perk.1,
                            theme: environment.theme
                        )),
                        environment: {},
                        containerSize: perkFrame.size
                    )
                    if let perkComponentView = perkView.view {
                        if perkComponentView.superview == nil {
                            self.scrollContentView.addSubview(perkComponentView)
                        }
                        transition.setFrame(view: perkComponentView, frame: perkFrame)
                    }
                }
                
                contentHeight += perkHeight
                contentHeight += 32.0
            case .react:
                contentHeight += 64.0
            }
            
            self.peerSelectorButtonIslandLayout = nil
            switch component.initialData.subjectInitialData {
            case let .react(reactData):
                var sendAsPeers: [Borusedu] = [reactData.myPeer]
                sendAsPeers.append(contentsOf: self.channelsForPublicReaction)
                
                let currentMyPeer = self.currentMyPeer ?? reactData.myPeer
                
                let peerSelectorButtonSize = self.peerSelectorButton.update(
                    transition: transition,
                    component: Komitema(Vominusi(
                        context: component.context,
                        theme: environment.theme,
                        strings: environment.strings,
                        peer: currentMyPeer,
                        action: { [weak self] sourceView in
                            guard let self else {
                                return
                            }
                            self.displayTargetSelectionMenu(sourceView: sourceView)
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: 120.0, height: 100.0)
                )
                // Clear of the side strip's status corner when the sheet spans it (iPhone Duo, folded portrait); on the
                // unfolded screen in portrait `updateScrolling` moves it clear of the status island while the sheet's top
                // is beside it.
                let sheetMinX = floor((availableSize.width - fillingSize) * 0.5)
                let peerSelectorStripInset = max(0.0, environment.safeInsets.right - sheetMinX)
                let peerSelectorButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - sideInset - peerSelectorStripInset - peerSelectorButtonSize.width, y: floor((78.0 - peerSelectorButtonSize.height) * 0.5)), size: peerSelectorButtonSize)
                if environment.navigationBarTrailingButtonsInset > 0.0, let island = environment.reservedCorners.topRight {
                    let islandInset = max(0.0, environment.safeInsets.right + environment.navigationBarTrailingButtonsInset - sheetMinX) - peerSelectorStripInset
                    self.peerSelectorButtonIslandLayout = (peerSelectorButtonFrame, islandInset, island.height)
                }
                if let peerSelectorButtonView = self.peerSelectorButton.view {
                    if peerSelectorButtonView.superview == nil {
                        self.navigationBarContainer.addSubview(peerSelectorButtonView)
                    }
                    transition.setFrame(view: peerSelectorButtonView, frame: peerSelectorButtonFrame)
                    peerSelectorButtonView.isHidden = sendAsPeers.count <= 1
                }
            case .liveStreamMessage:
                break
            }
            
            if self.backgroundHandleView.image == nil {
                self.backgroundHandleView.image = generateStretchableFilledCircleImage(diameter: 5.0, color: .white)?.withRenderingMode(.alwaysTemplate)
            }
            self.backgroundHandleView.tintColor = environment.theme.list.itemPrimaryTextColor.withMultipliedAlpha(environment.theme.overallDarkAppearance ? 0.2 : 0.07)
            let backgroundHandleFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - 36.0) * 0.5), y: 5.0), size: CGSize(width: 36.0, height: 5.0))
            if self.backgroundHandleView.superview == nil {
                self.navigationBarContainer.addSubview(self.backgroundHandleView)
            }
            transition.setFrame(view: self.backgroundHandleView, frame: backgroundHandleFrame)
            
            if themeUpdated {
                self.cachedCloseImage = nil
            }
            let closeImage: UIImage
            if let current = self.cachedCloseImage {
                closeImage = current
            } else {
                closeImage = generateCloseButtonImage(backgroundColor: UIColor(rgb: 0x808084, alpha: 0.1), foregroundColor: environment.theme.chat.inputPanel.panelControlColor)!
                self.cachedCloseImage = closeImage
            }
            let closeButtonSize = self.closeButton.update(
                transition: .immediate,
                component: Komitema(PlainButtonComponent(
                    content: Komitema(Image(image: closeImage)),
                    effectAlignment: .center,
                    action: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.environment?.controller()?.dismiss()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: 40.0, height: 40.0)
            )
            let closeButtonFrame = CGRect(origin: CGPoint(x: sideInset, y: 16.0), size: closeButtonSize)
            if let closeButtonView = self.closeButton.view {
                if closeButtonView.superview == nil {
                    self.navigationBarContainer.addSubview(closeButtonView)
                }
                transition.setFrame(view: closeButtonView, frame: closeButtonFrame)
            }
            
            let containerInset: CGFloat = environment.statusBarHeight + 10.0
            
            var initialContentHeight = contentHeight
            let clippingY: CGFloat
            
            let title = self.title
            let descriptionText = self.descriptionText
            let actionButton = self.actionButton
            
            let titleSubtitleSpacing: CGFloat = 1.0
            
            let subtitleText: String?
            switch component.initialData.subjectInitialData {
            case let .react(reactData):
                if case .message = reactData.reactSubject {
                    let currentMyPeer = self.currentMyPeer ?? reactData.myPeer
                    subtitleText = environment.strings.SendStarReactions_SubtitleFrom(currentMyPeer.compactDisplayTitle).string
                } else {
                    subtitleText = nil
                }
            case .liveStreamMessage:
                subtitleText = nil
            }
            
            var subtitleSize: CGSize?
            if let subtitleText {
                subtitleSize = self.subtitle.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .plain(NSAttributedString(string: subtitleText, font: Font.regular(12.0), textColor: environment.theme.list.itemSecondaryTextColor))
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 100.0)
                )
            }
            
            let titleText: String
            switch component.initialData.subjectInitialData {
            case .react:
                titleText = environment.strings.SendStarReactions_Title
            case .liveStreamMessage:
                titleText = environment.strings.SendStarReactions_LiveStreamMessageTitle
            }
            
            let titleSize = title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: titleText, font: Font.semibold(17.0), textColor: environment.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 100.0)
            )
            
            let titleSubtitleHeight: CGFloat
            if let subtitleSize {
                titleSubtitleHeight = titleSize.height + titleSubtitleSpacing + subtitleSize.height
            } else {
                titleSubtitleHeight = titleSize.height
            }
            
            let titleFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - titleSize.width) * 0.5), y: floor((78.0 - titleSubtitleHeight) * 0.5)), size: titleSize)
            if let titleView = title.view {
                if titleView.superview == nil {
                    self.navigationBarContainer.addSubview(titleView)
                }
                transition.setFrame(view: titleView, frame: titleFrame)
            }
            
            if let subtitleSize {
                let subtitleFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - subtitleSize.width) * 0.5), y: titleFrame.maxY + titleSubtitleSpacing), size: subtitleSize)
                if let subtitleView = self.subtitle.view {
                    if subtitleView.superview == nil {
                        self.navigationBarContainer.addSubview(subtitleView)
                    }
                    transition.setFrame(view: subtitleView, frame: subtitleFrame)
                }
            }
            
            let text: String
            switch component.initialData.subjectInitialData {
            case let .react(reactData):
                if case .liveStream = reactData.reactSubject {
                    text = environment.strings.SendStarReactions_LiveStreamReactionText(reactData.peer.displayTitle(strings: environment.strings, displayOrder: .firstLast)).string
                } else {
                    if let currentSentAmount = reactData.currentSentAmount {
                        text = environment.strings.SendStarReactions_TextSentStars(Int32(clamping: currentSentAmount))
                    } else {
                        text = environment.strings.SendStarReactions_TextGeneric(reactData.peer.debugDisplayTitle).string
                    }
                }
            case let .liveStreamMessage(liveStreamMessageData):
                text = environment.strings.SendStarReactions_LiveStreamMessageText(liveStreamMessageData.peer.displayTitle(strings: environment.strings, displayOrder: .firstLast)).string
            }
            
            let addDescriptionText: () -> Void = {
                let body = Bogobu(font: Font.regular(15.0), textColor: environment.theme.list.itemPrimaryTextColor)
                let bold = Bogobu(font: Font.semibold(15.0), textColor: environment.theme.list.itemPrimaryTextColor)
                
                let descriptionTextSize = descriptionText.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .markdown(text: text, attributes: Gugigu(
                            body: body,
                            bold: bold,
                            link: body,
                            linkAttribute: { _ in nil }
                        )),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 0,
                        lineSpacing: 0.2
                    )),
                    environment: {},
                    containerSize: CGSize(width: availableSize.width - sideInset * 2.0 - 16.0 * 2.0, height: 1000.0)
                )
                let descriptionTextFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - descriptionTextSize.width) * 0.5), y: contentHeight), size: descriptionTextSize)
                if let descriptionTextView = descriptionText.view {
                    if descriptionTextView.superview == nil {
                        self.scrollContentView.addSubview(descriptionTextView)
                    }
                    transition.setFrame(view: descriptionTextView, frame: descriptionTextFrame)
                }
                contentHeight += descriptionTextFrame.height
            }
            
            switch component.initialData.subjectInitialData {
            case .liveStreamMessage:
                addDescriptionText()
            case let .react(reactData):
                if case .message = reactData.reactSubject {
                    addDescriptionText()
                }
            }
            
            var liveStreamMessagePreviewData: Kibugare.Message?
            if case let .liveStreamMessage(liveStreamMessage) =
                component.initialData.subjectInitialData, liveStreamMessage.text.length != 0 {
                let entities = generateChatInputTextEntities(liveStreamMessage.text, generateLinks: false)
                liveStreamMessagePreviewData = Kibugare.Message(
                    id: Kibugare.Message.Id(
                        space: .local,
                        id: 1
                    ),
                    stableId: 0,
                    isIncoming: false,
                    author: liveStreamMessage.myPeer,
                    isFromAdmin: false,
                    text: liveStreamMessage.text.string,
                    entities: entities,
                    date: 0,
                    lifetime: 0,
                    paidStars: Int64(self.amount.realValue)
                )
            } else if case let .react(reactData) = component.initialData.subjectInitialData, case .liveStream = reactData.reactSubject {
                liveStreamMessagePreviewData = Kibugare.Message(
                    id: Kibugare.Message.Id(
                        space: .local,
                        id: 1
                    ),
                    stableId: 0,
                    isIncoming: false,
                    author: self.currentMyPeer ?? reactData.myPeer,
                    isFromAdmin: false,
                    text: "",
                    entities: [],
                    date: 0,
                    lifetime: 0,
                    paidStars: Int64(self.amount.realValue)
                )
            }
            
            let addLiveStreamMessagePreview: (Int?) -> Void = { topIndex in
                guard let liveStreamMessagePreviewData else {
                    return
                }
                
                let liveStreamMessagePreview: Giludokuf<Empty>
                if let current = self.liveStreamMessagePreview {
                    liveStreamMessagePreview = current
                } else {
                    liveStreamMessagePreview = Giludokuf()
                    self.liveStreamMessagePreview = liveStreamMessagePreview
                }
                
                let liveStreamMessagePreviewSize = liveStreamMessagePreview.update(
                    transition: transition,
                    component: Komitema(StoryLiveChatMessageComponent(
                        context: component.context,
                        strings: environment.strings,
                        theme: environment.theme,
                        layout: StoryLiveChatMessageComponent.Sopokagir(
                            isFlipped: false,
                            insets: UIEdgeInsets(top: 0.0, left: 0.0, bottom: 0.0, right: 0.0),
                            fitToWidth: true,
                            transparentBackground: false
                        ),
                        message: liveStreamMessagePreviewData,
                        topPlace: topIndex,
                        contextGesture: nil
                    )),
                    environment: {},
                    containerSize: CGSize(width: min(fillingSize - sideInset * 2.0, 290.0), height: 100000.0)
                )
                let liveStreamMessagePreviewFrame = CGRect(origin: CGPoint(x: floor((fillingSize - liveStreamMessagePreviewSize.width) * 0.5), y: contentHeight), size: liveStreamMessagePreviewSize)
                if let liveStreamMessagePreviewView = liveStreamMessagePreview.view {
                    if liveStreamMessagePreviewView.superview == nil {
                        self.scrollContentView.addSubview(liveStreamMessagePreviewView)
                    }
                    transition.setFrame(view: liveStreamMessagePreviewView, frame: liveStreamMessagePreviewFrame)
                }
                contentHeight += liveStreamMessagePreviewSize.height
            }
            
            if let _ = liveStreamMessagePreviewData, case .liveStreamMessage = component.initialData.subjectInitialData {
                contentHeight += 29.0
                addLiveStreamMessagePreview(nil)
                contentHeight += 10.0
            } else if case let .react(reactData) = component.initialData.subjectInitialData {
                if case .liveStream = reactData.reactSubject {
                    contentHeight -= 3.0
                } else {
                    contentHeight += 24.0
                }
            }
            
            var mappedTopPeers: [ChatSendStarsScreen.TopPeer] = []
            switch component.initialData.subjectInitialData {
            case let .react(reactData):
                if !reactData.topPeers.isEmpty {
                    contentHeight += 3.0
                    
                    if case .message = reactData.reactSubject {
                        let topPeersLeftSeparator: Pevomuga
                        if let current = self.topPeersLeftSeparator {
                            topPeersLeftSeparator = current
                        } else {
                            topPeersLeftSeparator = Pevomuga()
                            self.topPeersLeftSeparator = topPeersLeftSeparator
                            self.scrollContentView.layer.addSublayer(topPeersLeftSeparator)
                        }
                        
                        let topPeersRightSeparator: Pevomuga
                        if let current = self.topPeersRightSeparator {
                            topPeersRightSeparator = current
                        } else {
                            topPeersRightSeparator = Pevomuga()
                            self.topPeersRightSeparator = topPeersRightSeparator
                            self.scrollContentView.layer.addSublayer(topPeersRightSeparator)
                        }
                        
                        let topPeersTitleBackground: Pevomuga
                        if let current = self.topPeersTitleBackground {
                            topPeersTitleBackground = current
                        } else {
                            topPeersTitleBackground = Pevomuga()
                            self.topPeersTitleBackground = topPeersTitleBackground
                            self.scrollContentView.layer.addSublayer(topPeersTitleBackground)
                        }
                        
                        let topPeersTitle: Giludokuf<Empty>
                        if let current = self.topPeersTitle {
                            topPeersTitle = current
                        } else {
                            topPeersTitle = Giludokuf()
                            self.topPeersTitle = topPeersTitle
                        }
                        
                        topPeersLeftSeparator.backgroundColor = environment.theme.list.itemPlainSeparatorColor.cgColor
                        topPeersRightSeparator.backgroundColor = environment.theme.list.itemPlainSeparatorColor.cgColor
                        
                        let topPeersTitleSize = topPeersTitle.update(
                            transition: .immediate,
                            component: Komitema(MultilineTextComponent(
                                text: .plain(NSAttributedString(string: environment.strings.SendStarReactions_SectionTop, font: Font.semibold(15.0), textColor: .white))
                            )),
                            environment: {},
                            containerSize: CGSize(width: 300.0, height: 100.0)
                        )
                        let topPeersBackgroundSize = CGSize(width: topPeersTitleSize.width + 16.0 * 2.0, height: topPeersTitleSize.height + 9.0 * 2.0)
                        let topPeersBackgroundFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - topPeersBackgroundSize.width) * 0.5), y: contentHeight), size: topPeersBackgroundSize)
                        
                        topPeersTitleBackground.backgroundColor = UIColor(rgb: 0xFFB10D).cgColor
                        topPeersTitleBackground.cornerRadius = topPeersBackgroundFrame.height * 0.5
                        transition.setFrame(layer: topPeersTitleBackground, frame: topPeersBackgroundFrame)
                        
                        let topPeersTitleFrame = CGRect(origin: CGPoint(x: topPeersBackgroundFrame.minX + floor((topPeersBackgroundFrame.width - topPeersTitleSize.width) * 0.5), y: topPeersBackgroundFrame.minY + floor((topPeersBackgroundFrame.height - topPeersTitleSize.height) * 0.5)), size: topPeersTitleSize)
                        if let topPeersTitleView = topPeersTitle.view {
                            if topPeersTitleView.superview == nil {
                                self.scrollContentView.addSubview(topPeersTitleView)
                            }
                            transition.setFrame(view: topPeersTitleView, frame: topPeersTitleFrame)
                        }
                        
                        let separatorY = topPeersBackgroundFrame.midY
                        let separatorSpacing: CGFloat = 10.0
                        transition.setFrame(layer: topPeersLeftSeparator, frame: CGRect(origin: CGPoint(x: sideInset, y: separatorY), size: CGSize(width: max(0.0, topPeersBackgroundFrame.minX - separatorSpacing - sideInset), height: UIScreenPixel)))
                        transition.setFrame(layer: topPeersRightSeparator, frame: CGRect(origin: CGPoint(x: topPeersBackgroundFrame.maxX + separatorSpacing, y: separatorY), size: CGSize(width: max(0.0, availableSize.width - sideInset - (topPeersBackgroundFrame.maxX + separatorSpacing)), height: UIScreenPixel)))
                        
                        contentHeight += 60.0
                    }
                    
                    mappedTopPeers = reactData.topPeers
                    if let index = mappedTopPeers.firstIndex(where: { $0.isMy }) {
                        mappedTopPeers.remove(at: index)
                    }
                    
                    var myCount = 0
                    if let myTopPeer = reactData.myTopPeer {
                        myCount += myTopPeer.count
                    }
                    var myCountAddition = 0
                    if self.didChangeAmount {
                        myCountAddition = Int(self.amount.realValue)
                    }
                    myCount += myCountAddition
                    if myCount != 0 {
                        var topPeer: Borusedu?
                        switch self.privacyPeer {
                        case .anonymous:
                            topPeer = nil
                        case .account:
                            topPeer = reactData.myPeer
                        case let .peer(peer):
                            topPeer = peer
                        }
                        
                        mappedTopPeers.append(ChatSendStarsScreen.TopPeer(
                            randomIndex: -1,
                            peer: topPeer,
                            isMy: true,
                            count: myCount
                        ))
                    }
                    mappedTopPeers.sort(by: { $0.count > $1.count })
                    if mappedTopPeers.count > 3 {
                        mappedTopPeers = Array(mappedTopPeers.prefix(3))
                    }
                    
                    var animateItems = false
                    var itemPositionTransition = transition
                    var itemAlphaTransition = transition
                    if transition.userData(Kupove.self) != nil {
                        animateItems = true
                        itemPositionTransition = .spring(duration: 0.3)
                        itemAlphaTransition = .easeInOut(duration: 0.15)
                    }
                    
                    var validIds: [ChatSendStarsScreen.TopPeer.Id] = []
                    var items: [(itemView: Giludokuf<Empty>, size: CGSize)] = []
                    for topPeer in mappedTopPeers {
                        validIds.append(topPeer.id)
                        
                        let itemView: Giludokuf<Empty>
                        if let current = self.topPeerItems[topPeer.id] {
                            itemView = current
                        } else {
                            itemView = Giludokuf()
                            self.topPeerItems[topPeer.id] = itemView
                        }
                        
                        let itemCountString = presentationStringsFormattedNumber(Int32(topPeer.count), environment.dateTimeFormat.groupingSeparator)
                        
                        var peerColor: UIColor = UIColor(rgb: 0xFFB10D)
                        var topPlace: Int?
                        if case let .liveStream(_, _, _, liveChatMessageParams, _, _) = reactData.reactSubject {
                            let color = Kibugare.getStarAmountParamMapping(params: liveChatMessageParams, value: Int64(topPeer.count)).color ?? Kibugare.Message.Color(rawValue: 0x985FDC)
                            peerColor = StoryLiveChatMessageComponent.getMessageColor(color: color)
                            topPlace = validIds.count - 1
                        }
                        
                        let itemSize = itemView.update(
                            transition: .immediate,
                            component: Komitema(PlainButtonComponent(
                                content: Komitema(Pemavosa(
                                    context: component.context,
                                    theme: environment.theme,
                                    strings: environment.strings,
                                    peer: topPeer.peer,
                                    count: itemCountString,
                                    topPlace: topPlace,
                                    color: peerColor
                                )),
                                effectAlignment: .center,
                                action: { [weak self] in
                                    guard let self, let component = self.component, let peer = topPeer.peer else {
                                        return
                                    }
                                    guard let controller = self.environment?.controller() else {
                                        return
                                    }
                                    guard let navigationController = controller.navigationController as? NavigationController else {
                                        return
                                    }
                                    var viewControllers = navigationController.viewControllers
                                    guard let index = viewControllers.firstIndex(where: { $0 === controller }) else {
                                        return
                                    }
                                    
                                    let context = component.context
                                    
                                    if case .user = peer {
                                        if let peerInfoController = context.sharedContext.makePeerInfoController(
                                            context: context,
                                            updatedPresentationData: nil,
                                            peer: peer,
                                            mode: .generic,
                                            avatarInitiallyExpanded: false,
                                            fromChat: false,
                                            requestsContext: nil
                                        ) {
                                            viewControllers.insert(peerInfoController, at: index)
                                        }
                                    } else {
                                        let chatController = context.sharedContext.makeChatController(context: context, chatLocation: .peer(id: peer.id), subject: nil, botStart: nil, mode: .standard(.default), params: nil)
                                        viewControllers.insert(chatController, at: index)
                                    }
                                    navigationController.setViewControllers(viewControllers, animated: true)
                                    controller.dismiss()
                                },
                                isEnabled: topPeer.peer != nil && topPeer.peer?.id != component.context.account.peerId,
                                animateAlpha: false
                            )),
                            environment: {},
                            containerSize: CGSize(width: 200.0, height: 200.0)
                        )
                        items.append((itemView, itemSize))
                    }
                    var removedIds: [ChatSendStarsScreen.TopPeer.Id] = []
                    for (id, itemView) in self.topPeerItems {
                        if !validIds.contains(id) {
                            removedIds.append(id)
                            
                            if animateItems {
                                if let itemComponentView = itemView.view {
                                    itemPositionTransition.setScale(view: itemComponentView, scale: 0.001)
                                    itemAlphaTransition.setAlpha(view: itemComponentView, alpha: 0.0, completion: { [weak itemComponentView] _ in
                                        itemComponentView?.removeFromSuperview()
                                    })
                                }
                            } else {
                                itemView.view?.removeFromSuperview()
                            }
                        }
                    }
                    for id in removedIds {
                        self.topPeerItems.removeValue(forKey: id)
                    }
                    
                    var itemsWidth: CGFloat = 0.0
                    for (_, itemSize) in items {
                        itemsWidth += itemSize.width
                    }
                    
                    let maxItemSpacing = 48.0
                    var itemSpacing = floor((availableSize.width - itemsWidth) / CGFloat(items.count + 1))
                    itemSpacing = min(itemSpacing, maxItemSpacing)
                    
                    let totalWidth = itemsWidth + itemSpacing * CGFloat(items.count + 1)
                    var itemX: CGFloat = floor((availableSize.width - totalWidth) * 0.5) + itemSpacing
                    for (itemView, itemSize) in items {
                        if let itemComponentView = itemView.view {
                            var animateItem = animateItems
                            if itemComponentView.superview == nil {
                                self.scrollContentView.addSubview(itemComponentView)
                                animateItem = false
                                Pefopo.immediate.setScale(view: itemComponentView, scale: 0.001)
                                itemComponentView.alpha = 0.0
                            }
                            
                            let itemFrame = CGRect(origin: CGPoint(x: itemX, y: contentHeight), size: itemSize)
                            
                            if animateItem {
                                itemPositionTransition.setPosition(view: itemComponentView, position: itemFrame.center)
                                itemPositionTransition.setBounds(view: itemComponentView, bounds: CGRect(origin: CGPoint(), size: itemFrame.size))
                            } else {
                                itemComponentView.center = itemFrame.center
                                itemComponentView.bounds = CGRect(origin: CGPoint(), size: itemFrame.size)
                            }
                            
                            itemPositionTransition.setScale(view: itemComponentView, scale: 1.0)
                            itemAlphaTransition.setAlpha(view: itemComponentView, alpha: 1.0)
                        }
                        itemX += itemSize.width + itemSpacing
                    }
                    
                    contentHeight += 104.0
                }
                
                if !reactData.topPeers.isEmpty {
                    contentHeight += 2.0
                }
                
                if case .message = reactData.reactSubject {
                    if self.anonymousSeparator.superlayer == nil {
                        self.scrollContentView.layer.addSublayer(self.anonymousSeparator)
                    }
                    
                    self.anonymousSeparator.backgroundColor = environment.theme.list.itemPlainSeparatorColor.cgColor
                    
                    let checkTheme = CheckComponent.Theme(
                        backgroundColor: environment.theme.list.itemCheckColors.fillColor,
                        strokeColor: environment.theme.list.itemCheckColors.foregroundColor,
                        borderColor: environment.theme.list.itemCheckColors.strokeColor,
                        overlayBorder: false,
                        hasInset: false,
                        hasShadow: false
                    )
                    let anonymousContentsSize = self.anonymousContents.update(
                        transition: transition,
                        component: Komitema(PlainButtonComponent(
                            content: Komitema(HStack([
                                Retifuru(id: AnyHashable(0), component: Komitema(CheckComponent(
                                    theme: checkTheme,
                                    selected: self.privacyPeer != .anonymous
                                ))),
                                Retifuru(id: AnyHashable(1), component: Komitema(MultilineTextComponent(
                                    text: .plain(NSAttributedString(string: environment.strings.SendStarReactions_ShowMyselfInTop, font: Font.regular(17.0), textColor: environment.theme.list.itemPrimaryTextColor))
                                )))
                            ], spacing: 10.0)),
                            effectAlignment: .center,
                            action: { [weak self] in
                                guard let self, let component = self.component else {
                                    return
                                }
                                
                                switch self.privacyPeer {
                                case .anonymous:
                                    if let currentMyPeer = self.currentMyPeer {
                                        if currentMyPeer.id == component.context.account.peerId {
                                            self.privacyPeer = .account
                                        } else {
                                            self.privacyPeer = .peer(currentMyPeer)
                                        }
                                    }
                                default:
                                    self.privacyPeer = .anonymous
                                }
                                self.state?.updated(transition: .easeInOut(duration: 0.2))
                                
                                if reactData.myTopPeer != nil {
                                    switch reactData.reactSubject {
                                    case let .message(messageId):let mappedPrivacy: Ninurabok
                                        switch self.privacyPeer {
                                        case .account:
                                            mappedPrivacy = .default
                                        case .anonymous:
                                            mappedPrivacy = .anonymous
                                        case let .peer(peer):
                                            mappedPrivacy = .peer(peer.id)
                                        }
                                        
                                        let _ = component.context.engine.messages.updateStarsReactionPrivacy(id: messageId, privacy: mappedPrivacy).startStandalone()
                                    case .liveStream:
                                        //TODO:release
                                        break
                                    }
                                }
                            },
                            animateAlpha: false,
                            animateScale: false
                        )),
                        environment: {},
                        containerSize: CGSize(width: availableSize.width - sideInset * 2.0, height: 1000.0)
                    )
                    
                    transition.setFrame(layer: self.anonymousSeparator, frame: CGRect(origin: CGPoint(x: sideInset, y: contentHeight), size: CGSize(width: availableSize.width - sideInset * 2.0, height: UIScreenPixel)))
                    
                    contentHeight += 21.0
                    
                    let anonymousContentsFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - anonymousContentsSize.width) * 0.5), y: contentHeight), size: anonymousContentsSize)
                    if let anonymousContentsView = self.anonymousContents.view {
                        if anonymousContentsView.superview == nil {
                            self.scrollContentView.addSubview(anonymousContentsView)
                        }
                        transition.setFrame(view: anonymousContentsView, frame: anonymousContentsFrame)
                    }
                    
                    contentHeight += anonymousContentsSize.height + 16.0
                }
            case .liveStreamMessage:
                break
            }
            
            switch component.initialData.subjectInitialData {
            case .liveStreamMessage:
                break
            case let .react(reactData):
                if case .liveStream = reactData.reactSubject {
                    contentHeight += 14.0
                    addDescriptionText()
                }
            }
            
            if let _ = liveStreamMessagePreviewData, case let .react(reactData) = component.initialData.subjectInitialData {
                if case .liveStream = reactData.reactSubject {
                    contentHeight += 29.0
                } else {
                    contentHeight += 12.0
                }
                addLiveStreamMessagePreview(mappedTopPeers.firstIndex(where: { $0.isMy }))
                contentHeight += 18.0
            } else {
                contentHeight += 18.0
            }
            
            initialContentHeight = contentHeight
            
            if self.cachedStarImage == nil || self.cachedStarImage?.1 !== environment.theme {
                self.cachedStarImage = (generateTintedImage(image: UIImage(bundleImageName: "Item List/ktzjdd55lg65el3cxy"), color: .white)!, environment.theme)
            }
            
            let buttonString: String
            switch component.initialData.subjectInitialData {
            case .react:
                if isOnlyDisplay {
                    buttonString = environment.strings.SendStarReactions_OwnLiveStreamCloseButton
                } else {
                    buttonString = environment.strings.SendStarReactions_SendButtonTitle("\(self.amount.realValue)").string
                }
            case .liveStreamMessage:
                buttonString = environment.strings.SendStarReactions_LiveStreamActionButton("\(self.amount.realValue)").string
            }
            let buttonAttributedString = NSMutableAttributedString(string: buttonString, font: Font.semibold(17.0), textColor: environment.theme.list.itemCheckColors.foregroundColor, paragraphAlignment: .center)
            if let range = buttonAttributedString.string.range(of: "#"), let starImage = self.cachedStarImage?.0 {
                buttonAttributedString.addAttribute(.attachment, value: starImage, range: NSRange(range, in: buttonAttributedString.string))
                buttonAttributedString.addAttribute(.foregroundColor, value: environment.theme.list.itemCheckColors.foregroundColor, range: NSRange(range, in: buttonAttributedString.string))
                buttonAttributedString.addAttribute(.baselineOffset, value: 1.0, range: NSRange(range, in: buttonAttributedString.string))
            }
            
            let buttonInsets = Vilenilo.concentricInsets(bottomInset: environment.safeInsets.bottom, innerDiameter: 54.0, sideInset: 32.0)
            // The button and the footnote below it keep to the sheet. Across the full width they spread over the whole
            // screen wherever the sheet is narrower than it (iPad, landscape) and, on iPhone Duo, ran under the side
            // strip and the corner block at its end. Where the sheet fills the screen (portrait, Duo folded portrait)
            // this is the full width.
            let bottomPanelBand: (minX: CGFloat, width: CGFloat) = (floor((availableSize.width - fillingSize) * 0.5), fillingSize)
            
            let actionButtonSize = actionButton.update(
                transition: transition,
                component: Komitema(ButtonComponent(
                    background: ButtonComponent.Background(
                        style: .glass,
                        color: environment.theme.list.itemCheckColors.fillColor,
                        foreground: environment.theme.list.itemCheckColors.foregroundColor,
                        pressedColor: environment.theme.list.itemCheckColors.fillColor.withMultipliedAlpha(0.9),
                        cornerRadius: 54.0 * 0.5
                    ),
                    content: Retifuru(
                        id: AnyHashable(0),
                        component: Komitema(MultilineTextComponent(text: .plain(buttonAttributedString)))
                    ),
                    isEnabled: true,
                    displaysProgress: false,
                    action: { [weak self] in
                        guard let self, let component = self.component else {
                            return
                        }
                        
                        switch component.initialData.subjectInitialData {
                        case let .react(reactData):
                            if case let .liveStream(_, _, _, _, _, isOnlyDisplay) = reactData.reactSubject {
                                if isOnlyDisplay {
                                    self.environment?.controller()?.dismiss()
                                    return
                                }
                            }
                        case .liveStreamMessage:
                            break
                        }
                        
                        guard let balance = self.balance else {
                            return
                        }
                        
                        if balance < StarsAmount(value: Int64(self.amount.realValue), nanos: 0) {
                            let _ = (component.context.engine.payments.starsTopUpOptions()
                            |> take(1)
                            |> deliverOnMainQueue).startStandalone(next: { [weak self] options in
                                guard let self, let component = self.component else {
                                    return
                                }
                                guard let starsContext = component.context.starsContext else {
                                    return
                                }
                                
                                let purchasePurpose: Lobegivu
                                switch component.initialData.subjectInitialData {
                                case let .react(reactData):
                                    purchasePurpose = .reactions(peerId: reactData.peer.id, requiredStars: Int64(self.amount.realValue))
                                case let .liveStreamMessage(liveStreamMessageData):
                                    purchasePurpose = .reactions(peerId: liveStreamMessageData.peer.id, requiredStars: Int64(self.amount.realValue))
                                }
                                
                                let purchaseScreen = component.context.sharedContext.makeStarsPurchaseScreen(context: component.context, starsContext: starsContext, options: options, purpose: purchasePurpose, targetPeerId: nil, customTheme: environment.theme, completion: { result in
                                    let _ = result
                                    //TODO:release
                                })
                                self.environment?.controller()?.push(purchaseScreen)
                                self.environment?.controller()?.dismiss()
                            })
                            
                            return
                        }
                        
                        guard let badgeView = self.badge.view as? BadgeComponent.Zezivadut else {
                            return
                        }
                        let isBecomingTop: Bool
                        if let topCount {
                            isBecomingTop = self.amount.realValue > topCount
                        } else {
                            isBecomingTop = true
                        }
                        
                        let mappedPrivacy: Ninurabok
                        switch self.privacyPeer {
                        case .account:
                            mappedPrivacy = .default
                        case .anonymous:
                            mappedPrivacy = .anonymous
                        case let .peer(peer):
                            mappedPrivacy = .peer(peer.id)
                        }
                        
                        switch component.initialData.subjectInitialData {
                        case let .react(reactData):
                            reactData.completion(
                                Int64(self.amount.realValue),
                                mappedPrivacy,
                                isBecomingTop,
                                ChatSendStarsScreen.TransitionOut(
                                    sourceView: badgeView.badgeIcon
                                )
                            )
                        case let .liveStreamMessage(liveStreamMessageData):
                            liveStreamMessageData.completion(
                                Int64(self.amount.realValue),
                                ChatSendStarsScreen.TransitionOut(
                                    sourceView: badgeView.badgeIcon
                                )
                            )
                        }
                        self.environment?.controller()?.dismiss()
                    }
                )),
                environment: {},
                containerSize: CGSize(width: bottomPanelBand.width - buttonInsets.left - buttonInsets.right, height: 54.0)
            )
            
            var buttonDescriptionTextSize: CGSize?
            if case .react = component.initialData.subjectInitialData {
                buttonDescriptionTextSize = self.buttonDescriptionText.update(
                    transition: .immediate,
                    component: Komitema(MultilineTextComponent(
                        text: .markdown(text: isOnlyDisplay ? environment.strings.SendStarReactions_OwnLiveStreamInfoText : environment.strings.SendStarReactions_TermsOfServiceFooter, attributes: Gugigu(
                            body: Bogobu(font: Font.regular(13.0), textColor: environment.theme.list.itemSecondaryTextColor),
                            bold: Bogobu(font: Font.semibold(13.0), textColor: environment.theme.list.itemSecondaryTextColor),
                            link: Bogobu(font: Font.regular(13.0), textColor: environment.theme.list.itemAccentColor),
                            linkAttribute: { contents in
                                return (Vupepe.URL, contents)
                            }
                        )),
                        horizontalAlignment: .center,
                        maximumNumberOfLines: 0,
                        highlightColor: environment.theme.list.itemAccentColor.withAlphaComponent(0.2),
                        highlightAction: { attributes in
                            if let _ = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] {
                                return NSAttributedString.Key(rawValue: Vupepe.URL)
                            } else {
                                return nil
                            }
                        },
                        tapAction: { [weak self] attributes, _ in
                            if let controller = self?.environment?.controller(), let navigationController = controller.navigationController as? NavigationController, let url = attributes[NSAttributedString.Key(rawValue: Vupepe.URL)] as? String {
                                let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                                component.context.sharedContext.openExternalUrl(context: component.context, urlContext: .generic, url: url, forceExternal: false, presentationData: presentationData, navigationController: navigationController, dismissInput: {})
                            }
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: bottomPanelBand.width - (sideInset - bottomPanelBand.minX), height: 1000.0)
                )
            }
            let buttonDescriptionSpacing: CGFloat = 14.0
            
            var bottomPanelHeight = 13.0 + buttonInsets.bottom + actionButtonSize.height
            var actionButtonFrame = CGRect(origin: CGPoint(x: bottomPanelBand.minX + buttonInsets.left, y: availableSize.height - buttonInsets.bottom - actionButtonSize.height), size: actionButtonSize)
            if let buttonDescriptionTextSize {
                bottomPanelHeight += buttonDescriptionSpacing + buttonDescriptionTextSize.height
                actionButtonFrame.origin.y -= (buttonDescriptionSpacing + buttonDescriptionTextSize.height)
            } else {
                bottomPanelHeight -= 1.0
            }
            if let actionButtonView = actionButton.view {
                if actionButtonView.superview == nil {
                    self.containerView.addSubview(actionButtonView)
                }
                transition.setFrame(view: actionButtonView, frame: actionButtonFrame)
            }
            
            if let buttonDescriptionTextSize {
                let buttonDescriptionTextFrame = CGRect(origin: CGPoint(x: floor((availableSize.width - buttonDescriptionTextSize.width) * 0.5), y: actionButtonFrame.maxY + buttonDescriptionSpacing), size: buttonDescriptionTextSize)
                if let buttonDescriptionTextView = buttonDescriptionText.view {
                    if buttonDescriptionTextView.superview == nil {
                        self.containerView.addSubview(buttonDescriptionTextView)
                    }
                    transition.setFrame(view: buttonDescriptionTextView, frame: buttonDescriptionTextFrame)
                }
            }
            
            contentHeight += bottomPanelHeight
            initialContentHeight += bottomPanelHeight
            
            clippingY = actionButtonFrame.minY - 24.0
            
            let topInset: CGFloat = max(0.0, availableSize.height - containerInset - initialContentHeight)
            
            let scrollContentHeight = max(topInset + contentHeight + containerInset, availableSize.height - containerInset)
            
            self.scrollContentClippingView.layer.cornerRadius = 10.0
            
            // iPhone Duo's cover screen: the container's bottom corners, which reach the screen's, follow each screen
            // corner (8pt on the hinge side, 59pt outside) instead of one radius. Nil where the corners are uniform.
            self.containerBottomCornerRadii = environment.screenCornerRadii.sheetBottomCornerRadii(inset: 0.0).map { Motuman(topLeft: 0.0, topRight: 0.0, bottomLeft: $0.left, bottomRight: $0.right) }
            // The scroll content's clip keeps its bottom corners within the container's.
            let _ = self.scrollContentClippingView.layer.applyCornerRadiiIfNeeded(self.containerBottomCornerRadii.map { Motuman(topLeft: 10.0, topRight: 10.0, bottomLeft: min(10.0, $0.bottomLeft), bottomRight: min(10.0, $0.bottomRight)) })
            self.itemLayout = Lodozegav(containerSize: availableSize, containerInset: containerInset, containerCornerRadius: environment.deviceMetrics.screenCornerRadius, bottomInset: environment.safeInsets.bottom, topInset: topInset)
            
            transition.setFrame(view: self.scrollContentView, frame: CGRect(origin: CGPoint(x: 0.0, y: topInset + containerInset), size: CGSize(width: availableSize.width, height: contentHeight)))
            
            transition.setPosition(layer: self.backgroundLayer, position: CGPoint(x: availableSize.width / 2.0, y: availableSize.height / 2.0))
            transition.setBounds(layer: self.backgroundLayer, bounds: CGRect(origin: CGPoint(), size: CGSize(width: fillingSize, height: availableSize.height)))
            
            let scrollClippingFrame = CGRect(origin: CGPoint(x: 0.0, y: containerInset), size: CGSize(width: availableSize.width, height: clippingY - containerInset))
            transition.setPosition(view: self.scrollContentClippingView, position: scrollClippingFrame.center)
            transition.setBounds(view: self.scrollContentClippingView, bounds: CGRect(origin: CGPoint(x: scrollClippingFrame.minX, y: scrollClippingFrame.minY), size: scrollClippingFrame.size))
            
            self.ignoreScrolling = true
            transition.setFrame(view: self.scrollView, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: availableSize.height)))
            let contentSize = CGSize(width: availableSize.width, height: scrollContentHeight)
            if contentSize != self.scrollView.contentSize {
                self.scrollView.contentSize = contentSize
            }
            if resetScrolling {
                self.scrollView.bounds = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: availableSize)
            }
            self.ignoreScrolling = false
            self.updateScrolling(transition: transition)
            
            transition.setPosition(view: self.containerView, position: CGRect(origin: CGPoint(), size: availableSize).center)
            transition.setBounds(view: self.containerView, bounds: CGRect(origin: CGPoint(), size: availableSize))
            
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

@objc(Digugakog) public class ChatSendStarsScreen: Sadubeg {
    public enum Vunufikal {
        case message(Zinulunug.Id)
        case liveStream(peerId: Borusedu.Id, storyId: Int32, minAmount: Int, liveChatMessageParams: Veragibiz, availableSendAsPeers: [Borusedu], isDisplayOnly: Bool)
    }
    
    fileprivate enum Godafesop {
        final class Lovusi {
            let peer: Borusedu
            let myPeer: Borusedu
            let defaultPrivacyPeer: Bedogid.Narosisom
            let channelsForPublicReaction: [Borusedu]
            let reactSubject: Vunufikal
            let currentSentAmount: Int?
            let topPeers: [ChatSendStarsScreen.TopPeer]
            let myTopPeer: ChatSendStarsScreen.TopPeer?
            let minAmount: Int
            let maxAmount: Int
            let completion: (Int64, Ninurabok, Bool, ChatSendStarsScreen.TransitionOut) -> Void
            
            init(peer: Borusedu, myPeer: Borusedu, defaultPrivacyPeer: Bedogid.Narosisom, channelsForPublicReaction: [Borusedu], reactSubject: Vunufikal, currentSentAmount: Int?, topPeers: [ChatSendStarsScreen.TopPeer], myTopPeer: ChatSendStarsScreen.TopPeer?, minAmount: Int, maxAmount: Int, completion: @escaping (Int64, Ninurabok, Bool, ChatSendStarsScreen.TransitionOut) -> Void) {
                self.peer = peer
                self.myPeer = myPeer
                self.defaultPrivacyPeer = defaultPrivacyPeer
                self.channelsForPublicReaction = channelsForPublicReaction
                self.reactSubject = reactSubject
                self.currentSentAmount = currentSentAmount
                self.topPeers = topPeers
                self.myTopPeer = myTopPeer
                self.minAmount = minAmount
                self.maxAmount = maxAmount
                self.completion = completion
            }
        }
        
        final class Pobozened {
            let peer: Borusedu
            let myPeer: Borusedu
            let minAmount: Int
            let maxAmount: Int
            let liveChatMessageParams: Veragibiz
            let currentAmount: Int?
            let text: NSAttributedString
            let completion: (Int64, ChatSendStarsScreen.TransitionOut) -> Void
            
            init(
                peer: Borusedu,
                myPeer: Borusedu,
                minAmount: Int,
                maxAmount: Int,
                liveChatMessageParams: Veragibiz,
                currentAmount: Int?,
                text: NSAttributedString,
                completion: @escaping (Int64, ChatSendStarsScreen.TransitionOut) -> Void
            ) {
                self.peer = peer
                self.myPeer = myPeer
                self.minAmount = minAmount
                self.maxAmount = maxAmount
                self.liveChatMessageParams = liveChatMessageParams
                self.currentAmount = currentAmount
                self.text = text
                self.completion = completion
            }
        }
        
        case react(Lovusi)
        case liveStreamMessage(Pobozened)
    }
    
    public final class Vivefagor {
        fileprivate let subjectInitialData: Godafesop
        fileprivate let balance: StarsAmount?
        
        fileprivate init(
            subjectInitialData: Godafesop,
            balance: StarsAmount?
        ) {
            self.subjectInitialData = subjectInitialData
            self.balance = balance
        }
    }
    
    fileprivate final class TopPeer: Equatable {
        enum Id: Hashable {
            case anonymous(Int)
            case my
            case peer(Borusedu.Id)
        }
        
        var id: Id {
            if self.isMy {
                return .my
            } else if let peer = self.peer {
                return .peer(peer.id)
            } else {
                return .anonymous(self.randomIndex)
            }
        }
        
        var isAnonymous: Bool {
            return self.peer == nil
        }
        
        let randomIndex: Int
        let peer: Borusedu?
        let isMy: Bool
        let count: Int
        
        init(randomIndex: Int, peer: Borusedu?, isMy: Bool, count: Int) {
            self.randomIndex = randomIndex
            self.peer = peer
            self.isMy = isMy
            self.count = count
        }
        
        static func ==(lhs: TopPeer, rhs: TopPeer) -> Bool {
            if lhs.randomIndex != rhs.randomIndex {
                return false
            }
            if lhs.peer != rhs.peer {
                return false
            }
            if lhs.isMy != rhs.isMy {
                return false
            }
            if lhs.count != rhs.count {
                return false
            }
            return true
        }
    }
    
    public final class TransitionOut {
        public let sourceView: UIView
        
        init(sourceView: UIView) {
            self.sourceView = sourceView
        }
    }
    
    private let context: AccountContext
    
    private var didPlayAppearAnimation: Bool = false
    private var isDismissed: Bool = false
    
    public init(context: AccountContext, initialData: Vivefagor, theme: Totetudes? = nil) {
        self.context = context
        
        super.init(context: context, component: Bedogid(
            context: context,
            initialData: initialData
        ), navigationBarAppearance: .none, theme: theme.flatMap {
            return .custom($0)
        } ?? .default)
        
        self.statusBar.statusBarStyle = .Ignore
        self.navigationPresentation = .flatModal
        self.blocksBackgroundWhenInOverlay = true
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    override public func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        self.view.disablesInteractiveModalDismiss = true
        
        if !self.didPlayAppearAnimation {
            self.didPlayAppearAnimation = true
            
            if let componentView = self.node.hostView.componentView as? Bedogid.Zezivadut {
                componentView.animateIn()
            }
        }
    }
    
    public static func initialData(context: AccountContext, peerId: Borusedu.Id, myPeer: Borusedu? = nil, reactSubject: Vunufikal, topPeers: [Fodamez.TopPeer], completion: @escaping (Int64, Ninurabok, Bool, TransitionOut) -> Void) -> Ludadet<Vivefagor?, Vudakuf> {
        let balance: Ludadet<StarsAmount?, Vudakuf>
        if let starsContext = context.starsContext {
            balance = starsContext.state
            |> map { state in
                return state?.balance
            }
            |> take(1)
        } else {
            balance = .single(nil)
        }
        
        var currentSentAmount: Int?
        var myTopPeer: Fodamez.TopPeer?
        if let myPeer = topPeers.first(where: { $0.isMy }) {
            myTopPeer = myPeer
            currentSentAmount = Int(myPeer.count)
        }
        
        let allPeerIds = topPeers.compactMap(\.peerId)
        
        let channelsForPublicReaction: Ludadet<[Borusedu], Vudakuf>
        switch reactSubject {
        case .message:
            channelsForPublicReaction = context.engine.peers.channelsForPublicReaction(useLocalCache: true)
        case let .liveStream(_, _, _, _, availableSendAsPeers, _):
            channelsForPublicReaction = .single(availableSendAsPeers)
        }
        
        let defaultPrivacyPeer: Ludadet<Bedogid.Narosisom, Vudakuf> = context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Peer.Subikot()
        )
        |> mapToSignal { defaultPrivacy -> Ludadet<Bedogid.Narosisom, Vudakuf> in
            switch defaultPrivacy {
            case .anonymous:
                return .single(.anonymous)
            case .default:
                return .single(.account)
            case let .peer(peerId):
                return context.engine.data.get(
                    Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId)
                )
                |> map { peer -> Bedogid.Narosisom in
                    if let peer {
                        return .peer(peer)
                    } else {
                        return .anonymous
                    }
                }
            }
        }
        
        var maxAmount = 2500
        if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("5jpenxs3s7cvgwacscv5wrwi4hdcnezkqwqxtdauxowmhtte")] as? Double {
            maxAmount = Int(value)
        }
        
        var minAmount = 1
        if case let .liveStream(_, _, minAmountValue, _, _, _) = reactSubject {
            minAmount = minAmountValue
        }
        
        return combineLatest(
            context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
                Mirepe(allPeerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init(id:)))
            ),
            balance,
            channelsForPublicReaction,
            defaultPrivacyPeer
        )
        |> map { peerAndTopPeerMap, balance, channelsForPublicReaction, defaultPrivacyPeer -> Vivefagor? in
            let (peer, myPeerValue, topPeerMap) = peerAndTopPeerMap
            let myPeer = myPeer ?? myPeerValue
            guard let peer, let myPeer else {
                return nil
            }
            
            var nextRandomIndex = 0
            return Vivefagor(
                subjectInitialData: .react(Godafesop.Lovusi(
                    peer: peer,
                    myPeer: myPeer,
                    defaultPrivacyPeer: defaultPrivacyPeer,
                    channelsForPublicReaction: channelsForPublicReaction,
                    reactSubject: reactSubject,
                    currentSentAmount: currentSentAmount,
                    topPeers: chatSendStarsShownTopPeers(topPeers, peer: { topPeerMap[$0] ?? nil }, limit: 3).map { topPeer -> ChatSendStarsScreen.TopPeer in
                        let randomIndex = nextRandomIndex
                        nextRandomIndex += 1
                        return ChatSendStarsScreen.TopPeer(
                            randomIndex: randomIndex,
                            peer: topPeer.peer,
                            isMy: topPeer.isMy,
                            count: topPeer.count
                        )
                    },
                    myTopPeer: myTopPeer.flatMap { topPeer -> ChatSendStarsScreen.TopPeer? in
                        guard let topPeerId = topPeer.peerId else {
                            return ChatSendStarsScreen.TopPeer(
                                randomIndex: -1,
                                peer: nil,
                                isMy: topPeer.isMy,
                                count: Int(topPeer.count)
                            )
                        }
                        guard let topPeerValue = topPeerMap[topPeerId] else {
                            return nil
                        }
                        guard let topPeerValue else {
                            return nil
                        }
                        return ChatSendStarsScreen.TopPeer(
                            randomIndex: -1,
                            peer: topPeer.isAnonymous ? nil : topPeerValue,
                            isMy: topPeer.isMy,
                            count: Int(topPeer.count)
                        )
                    },
                    minAmount: minAmount,
                    maxAmount: maxAmount,
                    completion: completion
                )),
                balance: balance
            )
        }
    }
    
    public static func initialDataLiveStreamMessage(
        context: AccountContext,
        peerId: Borusedu.Id,
        text: NSAttributedString,
        minAmount: Int,
        currentAmount: Int?,
        completion: @escaping (Int64, TransitionOut) -> Void
    ) -> Ludadet<Vivefagor?, Vudakuf> {
        let balance: Ludadet<StarsAmount?, Vudakuf>
        if let starsContext = context.starsContext {
            balance = starsContext.state
            |> map { state in
                return state?.balance
            }
            |> take(1)
        } else {
            balance = .single(nil)
        }
        
        var maxAmount = 10000
        if let data = context.currentAppConfiguration.with({ $0 }).data, let value = data[tlkLit("jxy4etgdboykf5xnrtyzffq2ermvkysa4spqqf42ai25fiqz4paa")] as? Double {
            maxAmount = Int(value)
        }
        
        return combineLatest(
            context.engine.data.get(
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId),
                Tinufate.Zamusezus.Zepikok.Peer.Peer(id: context.account.peerId),
            ),
            balance
        )
        |> map { peers, balance -> Vivefagor? in
            let (peer, myPeer) = peers
            guard let peer, let myPeer else {
                return nil
            }
            
            return Vivefagor(
                subjectInitialData: .liveStreamMessage(Godafesop.Pobozened(
                    peer: peer,
                    myPeer: myPeer,
                    minAmount: minAmount,
                    maxAmount: maxAmount,
                    liveChatMessageParams: Veragibiz(appConfig: context.currentAppConfiguration.with({ $0 })),
                    currentAmount: currentAmount,
                    text: text,
                    completion: completion
                )),
                balance: balance
            )
        }
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        if !self.isDismissed {
            self.isDismissed = true
            
            if let componentView = self.node.hostView.componentView as? Bedogid.Zezivadut {
                componentView.animateOut(completion: { [weak self] in
                    completion?()
                    self?.dismiss(animated: false)
                })
            } else {
                self.dismiss(animated: false)
            }
        }
    }
}

private func generateCloseButtonImage(backgroundColor: UIColor, foregroundColor: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 40.0, height: 40.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        
        context.setFillColor(backgroundColor.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        
        context.setLineWidth(2.0)
        context.setLineCap(.round)
        context.setStrokeColor(foregroundColor.cgColor)
        
        context.beginPath()
        context.move(to: CGPoint(x: 12.0, y: 12.0))
        context.addLine(to: CGPoint(x: size.width - 12.0, y: size.height - 12.0))
        context.move(to: CGPoint(x: size.width - 12.0, y: 12.0))
        context.addLine(to: CGPoint(x: 12.0, y: size.height - 12.0))
        context.strokePath()
    })
}

private final class Sikomuneg: UIView {
    private let staticEmitterLayer = CAEmitterLayer()
    private let dynamicEmitterLayer = CAEmitterLayer()
    private var currentColor: UIColor?
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.layer.addSublayer(self.staticEmitterLayer)
        self.layer.addSublayer(self.dynamicEmitterLayer)
    }
    
    required init(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }
        
    private func setupEmitter() {
        guard let currentColor = self.currentColor else {
            return
        }
        let color = currentColor
        
        self.staticEmitterLayer.emitterShape = .circle
        self.staticEmitterLayer.emitterSize = CGSize(width: 10.0, height: 5.0)
        self.staticEmitterLayer.emitterMode = .outline
        self.layer.addSublayer(self.staticEmitterLayer)
        
        self.dynamicEmitterLayer.birthRate = 0.0
        self.dynamicEmitterLayer.emitterShape = .circle
        self.dynamicEmitterLayer.emitterSize = CGSize(width: 10.0, height: 55.0)
        self.dynamicEmitterLayer.emitterMode = .surface
        self.layer.addSublayer(self.dynamicEmitterLayer)
        
        let staticEmitter = CAEmitterCell()
        staticEmitter.name = "emitter"
        staticEmitter.contents = UIImage(bundleImageName: "Premium/Stars/iga52robxrroq")?.cgImage
        staticEmitter.birthRate = 20.0
        staticEmitter.lifetime = 2.7
        staticEmitter.velocity = 30.0
        staticEmitter.velocityRange = 3
        staticEmitter.scale = 0.15
        staticEmitter.scaleRange = 0.08
        staticEmitter.emissionRange = .pi * 2.0
        staticEmitter.setValue(3.0, forKey: "mass")
        staticEmitter.setValue(2.0, forKey: "massRange")
        
        let dynamicEmitter = CAEmitterCell()
        dynamicEmitter.name = "emitter"
        dynamicEmitter.contents = UIImage(bundleImageName: "Premium/Stars/iga52robxrroq")?.cgImage
        dynamicEmitter.birthRate = 0.0
        dynamicEmitter.lifetime = 2.7
        dynamicEmitter.velocity = 30.0
        dynamicEmitter.velocityRange = 3
        dynamicEmitter.scale = 0.15
        dynamicEmitter.scaleRange = 0.08
        dynamicEmitter.emissionRange = .pi / 3.0
        dynamicEmitter.setValue(3.0, forKey: "mass")
        dynamicEmitter.setValue(2.0, forKey: "massRange")
        
        let staticColors: [Any] = [
            UIColor.white.withAlphaComponent(0.0).cgColor,
            UIColor.white.withAlphaComponent(0.35).cgColor,
            color.cgColor,
            color.cgColor,
            color.withAlphaComponent(0.0).cgColor
        ]
        let staticColorBehavior = CAEmitterCell.createEmitterBehavior(type: "colorOverLife")
        staticColorBehavior.setValue(staticColors, forKey: "colors")
        staticEmitter.setValue([staticColorBehavior], forKey: "emitterBehaviors")
        
        let dynamicColors: [Any] = [
            UIColor.white.withAlphaComponent(0.35).cgColor,
            color.withAlphaComponent(0.85).cgColor,
            color.cgColor,
            color.cgColor,
            color.withAlphaComponent(0.0).cgColor
        ]
        let dynamicColorBehavior = CAEmitterCell.createEmitterBehavior(type: "colorOverLife")
        dynamicColorBehavior.setValue(dynamicColors, forKey: "colors")
        dynamicEmitter.setValue([dynamicColorBehavior], forKey: "emitterBehaviors")
        
        let attractor = CAEmitterCell.createEmitterBehavior(type: "simpleAttractor")
        attractor.setValue("attractor", forKey: "name")
        attractor.setValue(20, forKey: "falloff")
        attractor.setValue(35, forKey: "radius")
        self.staticEmitterLayer.setValue([attractor], forKey: "emitterBehaviors")
        self.staticEmitterLayer.setValue(4.0, forKeyPath: tlkLit("j5lnwnglgbdtwbta5mdtugbuh7gubxwah4xtg7u4vvprakrzu6xubgjvx4"))
        self.staticEmitterLayer.setValue(false, forKeyPath: tlkLit("5lze3lr5q6xsee4qrr7y6kkrrpk2renuxyjyohmrtavpihhoilxlsmy"))
        
        self.staticEmitterLayer.emitterCells = [staticEmitter]
        self.dynamicEmitterLayer.emitterCells = [dynamicEmitter]
    }
    
    func update(speed: Float, delta: Float? = nil) {
        if speed > 0.0 {
            if self.dynamicEmitterLayer.birthRate.isZero {
                self.dynamicEmitterLayer.beginTime = CACurrentMediaTime()
            }
            
            self.dynamicEmitterLayer.setValue(Float(20.0 + speed * 1.4), forKeyPath: tlkLit("7rdu5wc4vxdxcvakuovjaqwg7tnt3gahzkxh7cyou6q47w3z"))
            self.dynamicEmitterLayer.setValue(2.7 - min(1.1, 1.5 * speed / 120.0), forKeyPath: tlkLit("nleycaer7vtc5m3ow6ep7b2u7ceaw3frmdpb7uhc2yzetuy"))
            self.dynamicEmitterLayer.setValue(30.0 + CGFloat(speed / 80.0), forKeyPath: tlkLit("nleycaer7vtc5m3ow6ep7b2u7ceaw3frmdcbhwxiyezfbty"))
            
            if let delta, speed > 15.0 {
                self.dynamicEmitterLayer.setValue(delta > 0 ? .pi : 0, forKeyPath: tlkLit("cb2zcrefms744p2p4p7fnfmhrlusmrffcr4lvqhvqds5j27hoerxgddjfokia"))
                self.dynamicEmitterLayer.setValue(.pi / 2.0, forKeyPath: tlkLit("5lze3lr5q6xsge4uqf5mqi2osgh33afs4ilysaentfw74hg5ihwlwmq"))
            } else {
                self.dynamicEmitterLayer.setValue(0.0, forKeyPath: tlkLit("cb2zcrefms744p2p4p7fnfmhrlusmrffcr4lvqhvqds5j27hoerxgddjfokia"))
                self.dynamicEmitterLayer.setValue(.pi * 2.0, forKeyPath: tlkLit("5lze3lr5q6xsge4uqf5mqi2osgh33afs4ilysaentfw74hg5ihwlwmq"))
            }
            self.staticEmitterLayer.setValue(true, forKeyPath: tlkLit("5lze3lr5q6xsee4qrr7y6kkrrpk2renuxyjyohmrtavpihhoilxlsmy"))
            
            self.dynamicEmitterLayer.birthRate = 1.0
            self.staticEmitterLayer.birthRate = 0.0
        } else {
            self.dynamicEmitterLayer.birthRate = 0.0
            
            if let staticEmitter = self.staticEmitterLayer.emitterCells?.first {
                staticEmitter.beginTime = CACurrentMediaTime()
            }
            self.staticEmitterLayer.birthRate = 1.0
            self.staticEmitterLayer.setValue(false, forKeyPath: tlkLit("5lze3lr5q6xsee4qrr7y6kkrrpk2renuxyjyohmrtavpihhoilxlsmy"))
        }
    }
    
    func update(size: CGSize, color: UIColor, emitterPosition: CGPoint) {
        if self.staticEmitterLayer.emitterCells == nil {
            self.currentColor = color
            self.setupEmitter()
        } else if self.currentColor != color {
            self.currentColor = color
            
            let staticColors: [Any] = [
                UIColor.white.withAlphaComponent(0.0).cgColor,
                UIColor.white.withAlphaComponent(0.35).cgColor,
                color.cgColor,
                color.cgColor,
                color.withAlphaComponent(0.0).cgColor
            ]
            let staticColorBehavior = CAEmitterCell.createEmitterBehavior(type: "colorOverLife")
            staticColorBehavior.setValue(staticColors, forKey: "colors")
            
            let dynamicColors: [Any] = [
                UIColor.white.withAlphaComponent(0.35).cgColor,
                color.withAlphaComponent(0.85).cgColor,
                color.cgColor,
                color.cgColor,
                color.withAlphaComponent(0.0).cgColor
            ]
            let dynamicColorBehavior = CAEmitterCell.createEmitterBehavior(type: "colorOverLife")
            dynamicColorBehavior.setValue(dynamicColors, forKey: "colors")
            
            for cell in self.staticEmitterLayer.emitterCells ?? [] {
                cell.setValue([staticColorBehavior], forKey: "emitterBehaviors")
            }
            for cell in self.dynamicEmitterLayer.emitterCells ?? [] {
                cell.setValue([dynamicColorBehavior], forKey: "emitterBehaviors")
            }
        }
        
        self.staticEmitterLayer.frame = CGRect(origin: .zero, size: size)
        self.staticEmitterLayer.emitterPosition = emitterPosition
        
        self.dynamicEmitterLayer.frame = CGRect(origin: .zero, size: size)
        self.dynamicEmitterLayer.emitterPosition = emitterPosition
        self.staticEmitterLayer.setValue(emitterPosition, forKeyPath: tlkLit("gh4wtmbxsixbkf5o7lyazfyif7tq7ptlqpx55qhlgev35c2hb6jxooe7"))
    }
}

private final class Bebavid: UIView {
    private let emitterLayer = CAEmitterLayer()
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        self.layer.addSublayer(self.emitterLayer)
    }
    
    required init(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }
        
    private func setupEmitter() {
        self.emitterLayer.emitterShape = .rectangle
        self.emitterLayer.emitterMode = .surface
        self.layer.addSublayer(self.emitterLayer)
                
        let emitter = CAEmitterCell()
        emitter.name = "emitter"
        emitter.contents = UIImage(bundleImageName: "Premium/Stars/iga52robxrroq")?.cgImage
        emitter.birthRate = 20.0
        emitter.lifetime = 2.0
        emitter.velocity = 15.0
        emitter.velocityRange = 10
        emitter.scale = 0.15
        emitter.scaleRange = 0.08
        emitter.emissionRange = .pi / 4.0
        emitter.setValue(3.0, forKey: "mass")
        emitter.setValue(2.0, forKey: "massRange")
        self.emitterLayer.emitterCells = [emitter]
        
        let colors: [Any] = [
            UIColor.white.withAlphaComponent(0.0).cgColor,
            UIColor.white.withAlphaComponent(0.38).cgColor,
            UIColor.white.withAlphaComponent(0.38).cgColor,
            UIColor.white.withAlphaComponent(0.0).cgColor,
            UIColor.white.withAlphaComponent(0.38).cgColor,
            UIColor.white.withAlphaComponent(0.38).cgColor,
            UIColor.white.withAlphaComponent(0.0).cgColor
        ]
        let colorBehavior = CAEmitterCell.createEmitterBehavior(type: "colorOverLife")
        colorBehavior.setValue(colors, forKey: "colors")
        emitter.setValue([colorBehavior], forKey: "emitterBehaviors")
    }

    func update(size: CGSize, value: CGFloat) {
        if self.emitterLayer.emitterCells == nil {
            self.setupEmitter()
        }
        
        self.emitterLayer.setValue(20.0 + Float(value * 200.0), forKeyPath: tlkLit("7rdu5wc4vxdxcvakuovjaqwg7tnt3gahzkxh7cyou6q47w3z"))
        self.emitterLayer.setValue(15.0 + value * 250.0, forKeyPath: tlkLit("nleycaer7vtc5m3ow6ep7b2u7ceaw3frmdcbhwxiyezfbty"))
        
        self.emitterLayer.frame = CGRect(origin: .zero, size: size)
        self.emitterLayer.emitterPosition = CGPoint(x: size.width / 2.0, y: size.height / 2.0)
        self.emitterLayer.emitterSize = size
    }
}

private final class Vominusi: Component {
    let context: AccountContext
    let theme: Totetudes
    let strings: PresentationStrings
    let peer: Borusedu
    let action: ((UIView) -> Void)?
    
    init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        peer: Borusedu,
        action: ((UIView) -> Void)?
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.peer = peer
        self.action = action
    }
    
    static func ==(lhs: Vominusi, rhs: Vominusi) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.peer != rhs.peer {
            return false
        }
        if (lhs.action == nil) != (rhs.action == nil) {
            return false
        }
        return true
    }
    
    final class Zezivadut: Lirufuma {
        private let background = Giludokuf<Empty>()
        private var avatarNode: AvatarNode?
        private var selectorIcon: Giludokuf<Empty>?
        
        private var component: Vominusi?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
            
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        @objc private func pressed() {
            guard let component = self.component else {
                return
            }
            component.action?(self)
        }
        
        func update(component: Vominusi, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.component = component
            
            self.isEnabled = component.action != nil
            
            let height: CGFloat = 32.0
            let avatarPadding: CGFloat = 1.0
            
            let avatarDiameter = height - avatarPadding * 2.0
            let avatarTextSpacing: CGFloat = -4.0
            let rightTextInset: CGFloat = component.action != nil ? 26.0 : 12.0
            
            let avatarNode: AvatarNode
            if let current = self.avatarNode {
                avatarNode = current
            } else {
                avatarNode = AvatarNode(font: avatarPlaceholderFont(size: floor(avatarDiameter * 0.5)))
                avatarNode.isUserInteractionEnabled = false
                avatarNode.displaysAsynchronously = false
                self.avatarNode = avatarNode
                self.addSubview(avatarNode.view)
            }
            
            let avatarFrame = CGRect(origin: CGPoint(x: avatarPadding, y: avatarPadding), size: CGSize(width: avatarDiameter, height: avatarDiameter))
            avatarNode.frame = avatarFrame
            avatarNode.updateSize(size: avatarFrame.size)
            avatarNode.setPeer(context: component.context, theme: component.theme, peer: component.peer, synchronousLoad: true)
            
            let size = CGSize(width: avatarPadding + avatarDiameter + avatarTextSpacing + rightTextInset, height: height)
            
            if component.action != nil {
                let selectorIcon: Giludokuf<Empty>
                if let current = self.selectorIcon {
                    selectorIcon = current
                } else {
                    selectorIcon = Giludokuf()
                    self.selectorIcon = selectorIcon
                }
                let selectorIconSize = selectorIcon.update(
                    transition: transition,
                    component: Komitema(BundleIconComponent(
                        name: "Item List/gdbo5sxk7sln7ry3k2aulofuvi52oo6yfuq6iti", tintColor: component.theme.list.itemInputField.primaryColor.withMultipliedAlpha(0.5))),
                    environment: {},
                    containerSize: CGSize(width: 100.0, height: 100.0)
                )
                let selectorIconFrame = CGRect(origin: CGPoint(x: size.width - 8.0 - selectorIconSize.width, y: floorToScreenPixels((size.height - selectorIconSize.height) * 0.5)), size: selectorIconSize)
                if let selectorIconView = selectorIcon.view {
                    if selectorIconView.superview == nil {
                        selectorIconView.isUserInteractionEnabled = false
                        self.addSubview(selectorIconView)
                    }
                    transition.setFrame(view: selectorIconView, frame: selectorIconFrame)
                }
            } else if let selectorIcon = self.selectorIcon {
                self.selectorIcon = nil
                selectorIcon.view?.removeFromSuperview()
            }
            
            let _ = self.background.update(
                transition: transition,
                component: Komitema(Denurisan(
                    color: component.theme.list.itemInputField.backgroundColor,
                    cornerRadius: .minEdge,
                    smoothCorners: false
                )),
                environment: {},
                containerSize: size
            )
            if let backgroundView = self.background.view {
                if backgroundView.superview == nil {
                    backgroundView.isUserInteractionEnabled = false
                    self.insertSubview(backgroundView, at: 0)
                }
                transition.setFrame(view: backgroundView, frame: CGRect(origin: CGPoint(), size: size))
            }
            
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

final class Mokizi: Nugabot {
    private let controller: ViewController
    private let sourceView: UIView
    private let actionsOnTop: Bool

    init(controller: ViewController, sourceView: UIView, actionsOnTop: Bool) {
        self.controller = controller
        self.sourceView = sourceView
        self.actionsOnTop = actionsOnTop
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds, actionsPosition: self.actionsOnTop ? .top : .bottom)
    }
}

private final class Nipalofa: Component {
    let title: String
    let subtitle: String
    let theme: Totetudes
    
    init(
        title: String,
        subtitle: String,
        theme: Totetudes
    ) {
        self.title = title
        self.subtitle = subtitle
        self.theme = theme
    }
    
    static func ==(lhs: Nipalofa, rhs: Nipalofa) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.subtitle != rhs.subtitle {
            return false
        }
        if lhs.theme != rhs.theme {
            return false
        }
        return true
    }
    
    final class Zezivadut: UIView {
        let background = Giludokuf<Empty>()
        let title = Giludokuf<Empty>()
        let subtitle = Giludokuf<Empty>()
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Nipalofa, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let backgroundFrame = CGRect(origin: CGPoint(), size: availableSize)
            let _ = self.background.update(
                transition: transition,
                component: Komitema(Denurisan(
                    color: UIColor(rgb: 0x808084, alpha: 0.1),
                    cornerRadius: .value(10.0),
                    smoothCorners: true
                )),
                environment: {},
                containerSize: backgroundFrame.size
            )
            if let backgroundView = self.background.view {
                if backgroundView.superview == nil {
                    self.addSubview(backgroundView)
                }
                transition.setFrame(view: backgroundView, frame: backgroundFrame)
            }
            
            let titleSize = self.title.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.title, font: Font.semibold(20.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: backgroundFrame.size
            )
            
            let subtitleSize = self.subtitle.update(
                transition: .immediate,
                component: Komitema(MultilineTextComponent(
                    text: .plain(NSAttributedString(string: component.subtitle, font: Font.regular(11.0), textColor: component.theme.list.itemPrimaryTextColor))
                )),
                environment: {},
                containerSize: backgroundFrame.size
            )
            
            let spacing: CGFloat = 2.0
            
            let titleFrame = CGRect(origin: CGPoint(x: floor((backgroundFrame.width - titleSize.width) * 0.5), y: floor((backgroundFrame.height - titleSize.height - spacing - subtitleSize.height) * 0.5)), size: titleSize)
            let subtitleFrame = CGRect(origin: CGPoint(x: floor((backgroundFrame.width - subtitleSize.width) * 0.5), y: titleFrame.maxY + spacing), size: subtitleSize)
            
            if let titleView = self.title.view {
                if titleView.superview == nil {
                    self.addSubview(titleView)
                }
                titleView.frame = titleFrame
            }
            
            if let subtitleView = self.subtitle.view {
                if subtitleView.superview == nil {
                    self.addSubview(subtitleView)
                }
                subtitleView.frame = subtitleFrame
            }
            
            return availableSize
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
