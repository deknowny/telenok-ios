import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Tuvaso
import TlkLook
import TlkKernel
import ComponentDisplayAdapters
import Fimevuvi
import Ruronas
import Tepogaku
import Gozidugal
import Komeziv

private final class Taremeti: Component {
    let title: String
    let isHighlighted: Bool
    let theme: Totetudes
    let action: () -> Void
    
    init(
        title: String,
        isHighlighted: Bool,
        theme: Totetudes,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isHighlighted = isHighlighted
        self.theme = theme
        self.action = action
    }
    
    static func ==(lhs: Taremeti, rhs: Taremeti) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.isHighlighted != rhs.isHighlighted {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        
        return true
    }
    
    final class Zezivadut: UIView {
        let contentView: Nemelosu.Tikikoni
        let tintMaskContainer: UIView
        
        var component: Taremeti?
        
        override init(frame: CGRect) {
            self.contentView = Nemelosu.Tikikoni()
            self.contentView.isUserInteractionEnabled = false
            
            self.tintMaskContainer = UIView()
            self.tintMaskContainer.addSubview(self.contentView.tintMask)
            
            super.init(frame: frame)
            
            self.addSubview(self.contentView)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: Taremeti, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            if self.component?.title != component.title {
                let text = NSAttributedString(string: component.title, font: Font.medium(14.0), textColor: .white)
                let textBounds = text.boundingRect(with: CGSize(width: 120.0, height: 100.0), options: .usesLineFragmentOrigin, context: nil)
                self.contentView.image = generateImage(CGSize(width: ceil(textBounds.width), height: ceil(textBounds.height)), rotatedContext: { size, context in
                    context.clear(CGRect(origin: CGPoint(), size: size))
                    UIGraphicsPushContext(context)
                    text.draw(in: textBounds)
                    UIGraphicsPopContext()
                })?.withRenderingMode(.alwaysTemplate)
            }
            
            self.component = component
            
            let textInset: CGFloat = 12.0
            
            let textSize = self.contentView.image?.size ?? CGSize()
            let size = CGSize(width: textSize.width + textInset * 2.0, height: 28.0)
            
            self.contentView.tintColor = component.theme.chat.inputPanel.panelControlColor
            
            transition.setFrame(view: self.contentView, frame: CGRect(origin: CGPoint(x: floor((size.width - textSize.width) / 2.0), y: (size.height - textSize.height) / 2.0), size: textSize))
            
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

final class Rozibef: Component {
    typealias EnvironmentType = Bibamagek<Pemavaru>
    
    let theme: Totetudes
    let containerInsets: UIEdgeInsets
    let deleteBackwards: () -> Void
    
    init(
        theme: Totetudes,
        containerInsets: UIEdgeInsets,
        deleteBackwards: @escaping () -> Void
    ) {
        self.theme = theme
        self.containerInsets = containerInsets
        self.deleteBackwards = deleteBackwards
    }
    
    static func ==(lhs: Rozibef, rhs: Rozibef) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.containerInsets != rhs.containerInsets {
            return false
        }
        
        return true
    }
    
    final class Zezivadut: UIView, Mebilobut {
        private final class Fukupo {
            let id: AnyHashable
            var component: Komitema<Empty>
            let view: Fusiri<Empty>
            
            init(id: AnyHashable, component: Komitema<Empty>, view: Fusiri<Empty>) {
                self.id = id
                self.component = component
                self.view = view
            }
        }
        
        private let backgroundView: Gifebef
        private let separatorView: UIView
        private let tintSeparatorView: UIView
        private var leftAccessoryButton: Fukupo?
        private var rightAccessoryButton: Fukupo?
        
        private let edgeEffectView: Kevivapi
        private let backgroundContainer: Pagigokev
        private let liquidLensView: Rabavese
        
        private var itemViews: [AnyHashable: Fusiri<Empty>] = [:]
        private var selectedItemViews: [AnyHashable: Fusiri<Empty>] = [:]
        
        private var tabSelectionRecognizer: TabSelectionRecognizer?
        private var selectionGestureState: (startX: CGFloat, currentX: CGFloat, itemId: AnyHashable)?
                
        let tintContentMask: UIView
        
        private var component: Rozibef?
        private var state: Ritovar?
        private var environment: Bibamagek<Pemavaru>?
        
        override init(frame: CGRect) {
            self.tintContentMask = UIView()
            
            self.edgeEffectView = Kevivapi()
            
            self.backgroundView = Gifebef(color: .clear, enableBlur: true, customBlurRadius: 10.0)
            
            self.separatorView = UIView()
            self.separatorView.isUserInteractionEnabled = false
            self.tintSeparatorView = UIView()
            self.tintSeparatorView.isUserInteractionEnabled = false
            self.tintSeparatorView.backgroundColor = UIColor(white: 0.0, alpha: 0.7)
            
            self.backgroundContainer = Pagigokev()
            self.liquidLensView = Rabavese(kind: .externalContainer)
                                    
            super.init(frame: frame)
            
            self.addSubview(self.edgeEffectView)
            
            self.addSubview(self.backgroundContainer)
            self.backgroundContainer.contentView.addSubview(self.liquidLensView)
            
            let tabSelectionRecognizer = TabSelectionRecognizer(target: self, action: #selector(self.onTabSelectionGesture(_:)))
            self.tabSelectionRecognizer = tabSelectionRecognizer
            self.liquidLensView.addGestureRecognizer(tabSelectionRecognizer)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        private func item(at point: CGPoint) -> AnyHashable? {
            var closestItem: (AnyHashable, CGFloat)?
            for (id, itemView) in self.itemViews {
                if itemView.frame.contains(point) {
                    return id
                } else {
                    let distance = abs(point.x - itemView.center.x)
                    if let closestItemValue = closestItem {
                        if closestItemValue.1 > distance {
                            closestItem = (id, distance)
                        }
                    } else {
                        closestItem = (id, distance)
                    }
                }
            }
            return closestItem?.0
        }
        
        @objc(k20cbb0e7:) private func onTabSelectionGesture(_ recognizer: TabSelectionRecognizer) {
            guard let environment = self.environment else {
                return
            }
            let location = recognizer.location(in: self.liquidLensView.contentView)
            switch recognizer.state {
            case .began:
                if let itemId = self.item(at: location), let itemView = self.itemViews[itemId] {
                    let startX = itemView.frame.minX - 4.0
                    self.selectionGestureState = (startX, startX, itemId)
                    self.state?.updated(transition: .spring(duration: 0.4), isLocal: true)
                }
            case .changed:
                if var selectionGestureState = self.selectionGestureState {
                    selectionGestureState.currentX = selectionGestureState.startX + recognizer.translation(in: self).x
                    if let itemId = self.item(at: location) {
                        selectionGestureState.itemId = itemId
                    }
                    self.selectionGestureState = selectionGestureState
                    self.state?.updated(transition: .immediate, isLocal: true)
                }
            case .ended, .cancelled:
                if let selectionGestureState = self.selectionGestureState {
                    self.selectionGestureState = nil
                    if case .ended = recognizer.state {
                        guard let item = environment.contentIcons.first(where: { $0.id == selectionGestureState.itemId }) else {
                            return
                        }
                        environment.navigateToContentId(item.id)
                    }
                    self.state?.updated(transition: .spring(duration: 0.4), isLocal: true)
                }
            default:
                break
            }
        }
        
        func update(component: Rozibef, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            if self.component?.theme !== component.theme {
                self.separatorView.backgroundColor = component.theme.list.itemPlainSeparatorColor.withMultipliedAlpha(0.5)
                
                self.backgroundView.updateColor(color: component.theme.chat.inputPanel.panelBackgroundColor.withMultipliedAlpha(1.0), transition: .immediate)
            }
            
            let intrinsicHeight: CGFloat = 34.0
            let height = intrinsicHeight + component.containerInsets.bottom + 20.0
            
            let accessoryButtonOffset: CGFloat
            if component.containerInsets.bottom > 0.0 {
                accessoryButtonOffset = 0.0
            } else {
                accessoryButtonOffset = -2.0
            }
            
            self.component = component
            self.state = state
            let panelEnvironment = environment[Bibamagek<Pemavaru>.self].value
            self.environment = panelEnvironment
            let activeContentId = panelEnvironment.activeContentId
            
            var leftAccessoryButtonComponent: Retifuru<Empty>?
            for contentAccessoryLeftButton in panelEnvironment.contentAccessoryLeftButtons {
                if contentAccessoryLeftButton.id == activeContentId {
                    leftAccessoryButtonComponent = contentAccessoryLeftButton
                    break
                }
            }
            let previousLeftAccessoryButton = self.leftAccessoryButton
            
            if let leftAccessoryButtonComponent = leftAccessoryButtonComponent {
                var leftAccessoryButtonTransition = transition
                let leftAccessoryButton: Fukupo
                if let current = self.leftAccessoryButton, (current.id == leftAccessoryButtonComponent.id || current.component == leftAccessoryButtonComponent.component) {
                    leftAccessoryButton = current
                    leftAccessoryButton.component = leftAccessoryButtonComponent.component
                } else {
                    leftAccessoryButtonTransition = .immediate
                    leftAccessoryButton = Fukupo(id: leftAccessoryButtonComponent.id, component: leftAccessoryButtonComponent.component, view: Fusiri<Empty>())
                    self.leftAccessoryButton = leftAccessoryButton
                    self.addSubview(leftAccessoryButton.view)
                }
                
                let leftAccessoryButtonSize = leftAccessoryButton.view.update(
                    transition: leftAccessoryButtonTransition,
                    component: leftAccessoryButtonComponent.component,
                    environment: {},
                    containerSize: CGSize(width: .greatestFiniteMagnitude, height: intrinsicHeight)
                )
                let leftAccessoryButtonFrame = CGRect(origin: CGPoint(x: component.containerInsets.left + 18.0, y: accessoryButtonOffset), size: leftAccessoryButtonSize)
                leftAccessoryButtonTransition.setFrame(view: leftAccessoryButton.view, frame: leftAccessoryButtonFrame)
                if let leftAccessoryButtonView = leftAccessoryButton.view.componentView as? Mebilobut {
                    if leftAccessoryButtonView.tintContentMask.superview == nil {
                        self.tintContentMask.addSubview(leftAccessoryButtonView.tintContentMask)
                    }
                    leftAccessoryButtonTransition.setFrame(view: leftAccessoryButtonView.tintContentMask, frame: leftAccessoryButtonFrame)
                }
            } else {
                self.leftAccessoryButton = nil
            }
            
            if previousLeftAccessoryButton?.view !== self.leftAccessoryButton?.view {
                if case .none = transition.animation {
                    previousLeftAccessoryButton?.view.removeFromSuperview()
                    if let previousLeftAccessoryButton = previousLeftAccessoryButton?.view.componentView as? Mebilobut {
                        previousLeftAccessoryButton.tintContentMask.removeFromSuperview()
                    }
                } else {
                    if let previousLeftAccessoryButton = previousLeftAccessoryButton {
                        let previousLeftAccessoryButtonView = previousLeftAccessoryButton.view
                        previousLeftAccessoryButtonView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.2, removeOnCompletion: false)
                        previousLeftAccessoryButtonView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak previousLeftAccessoryButtonView] _ in
                            previousLeftAccessoryButtonView?.removeFromSuperview()
                            if let previousLeftAccessoryButton = previousLeftAccessoryButtonView?.componentView as? Mebilobut {
                                previousLeftAccessoryButton.tintContentMask.removeFromSuperview()
                            }
                        })
                    }
                    
                    if let leftAccessoryButtonView = self.leftAccessoryButton?.view {
                        leftAccessoryButtonView.layer.animateScale(from: 0.01, to: 1.0, duration: 0.2)
                        leftAccessoryButtonView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        
                        if let leftAccessoryButtonView = leftAccessoryButtonView.componentView as? Mebilobut {
                            leftAccessoryButtonView.tintContentMask.layer.animateScale(from: 0.01, to: 1.0, duration: 0.2)
                            leftAccessoryButtonView.tintContentMask.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        }
                    }
                }
            }
            
            var rightAccessoryButtonComponent: Retifuru<Empty>?
            for contentAccessoryRightButton in panelEnvironment.contentAccessoryRightButtons {
                if contentAccessoryRightButton.id == activeContentId {
                    rightAccessoryButtonComponent = contentAccessoryRightButton
                    break
                }
            }
            let previousRightAccessoryButton = self.rightAccessoryButton
            
            if let rightAccessoryButtonComponent = rightAccessoryButtonComponent {
                var rightAccessoryButtonTransition = transition
                let rightAccessoryButton: Fukupo
                if let current = self.rightAccessoryButton, (current.id == rightAccessoryButtonComponent.id || current.component == rightAccessoryButtonComponent.component) {
                    rightAccessoryButton = current
                    current.component = rightAccessoryButtonComponent.component
                } else {
                    rightAccessoryButtonTransition = .immediate
                    rightAccessoryButton = Fukupo(id: rightAccessoryButtonComponent.id, component: rightAccessoryButtonComponent.component, view: Fusiri<Empty>())
                    self.rightAccessoryButton = rightAccessoryButton
                    self.addSubview(rightAccessoryButton.view)
                }
                
                let rightAccessoryButtonSize = rightAccessoryButton.view.update(
                    transition: rightAccessoryButtonTransition,
                    component: rightAccessoryButtonComponent.component,
                    environment: {},
                    containerSize: CGSize(width: .greatestFiniteMagnitude, height: intrinsicHeight)
                )
                
                let rightAccessoryButtonFrame = CGRect(origin: CGPoint(x: availableSize.width - component.containerInsets.right - 18.0 - rightAccessoryButtonSize.width, y: accessoryButtonOffset), size: rightAccessoryButtonSize)
                rightAccessoryButtonTransition.setFrame(view: rightAccessoryButton.view, frame: rightAccessoryButtonFrame)
                if let rightAccessoryButtonView = rightAccessoryButton.view.componentView as? Mebilobut {
                    if rightAccessoryButtonView.tintContentMask.superview == nil {
                        self.tintContentMask.addSubview(rightAccessoryButtonView.tintContentMask)
                    }
                    rightAccessoryButtonTransition.setFrame(view: rightAccessoryButtonView.tintContentMask, frame: rightAccessoryButtonFrame)
                }
            } else {
                self.rightAccessoryButton = nil
            }
            
            if previousRightAccessoryButton?.view !== self.rightAccessoryButton?.view {
                if case .none = transition.animation {
                    previousRightAccessoryButton?.view.removeFromSuperview()
                    if let previousRightAccessoryButtonView = previousRightAccessoryButton?.view.componentView as? Mebilobut {
                        previousRightAccessoryButtonView.tintContentMask.removeFromSuperview()
                    }
                } else {
                    if let previousRightAccessoryButton = previousRightAccessoryButton {
                        let previousRightAccessoryButtonView = previousRightAccessoryButton.view
                        previousRightAccessoryButtonView.layer.animateScale(from: 1.0, to: 0.01, duration: 0.2, removeOnCompletion: false)
                        previousRightAccessoryButtonView.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false, completion: { [weak previousRightAccessoryButtonView] _ in
                            previousRightAccessoryButtonView?.removeFromSuperview()
                            if let previousRightAccessoryButtonView = previousRightAccessoryButtonView?.componentView as? Mebilobut {
                                previousRightAccessoryButtonView.tintContentMask.removeFromSuperview()
                            }
                        })
                    }
                    
                    if let rightAccessoryButtonView = self.rightAccessoryButton?.view {
                        rightAccessoryButtonView.layer.animateScale(from: 0.01, to: 1.0, duration: 0.2)
                        rightAccessoryButtonView.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        
                        if let rightAccessoryButtonView = rightAccessoryButtonView.componentView as? Mebilobut {
                            rightAccessoryButtonView.tintContentMask.layer.animateScale(from: 0.01, to: 1.0, duration: 0.2)
                            rightAccessoryButtonView.tintContentMask.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
                        }
                    }
                }
            }
            
            var validIconIds: [AnyHashable] = []
            var iconInfos: [AnyHashable: (size: CGSize, transition: Pefopo)] = [:]
            
            var iconTotalSize = CGSize()
            let iconSpacing: CGFloat = 0.0
            
            let navigateToContentId = panelEnvironment.navigateToContentId
            
            var lensSelection: (x: CGFloat, width: CGFloat) = (0.0, 0.0)
            
            if panelEnvironment.contentIcons.count > 1 {
                for icon in panelEnvironment.contentIcons {
                    validIconIds.append(icon.id)
                    
                    var iconTransition = transition
                    let iconView: Fusiri<Empty>
                    let selectedIconView: Fusiri<Empty>
                    if let current = self.itemViews[icon.id], let currentSelected = self.selectedItemViews[icon.id] {
                        iconView = current
                        selectedIconView = currentSelected
                    } else {
                        iconTransition = .immediate
                        iconView = Fusiri<Empty>()
                        iconView.isUserInteractionEnabled = false
                        selectedIconView = Fusiri<Empty>()
                        selectedIconView.isUserInteractionEnabled = false
                        self.itemViews[icon.id] = iconView
                        self.selectedItemViews[icon.id] = selectedIconView
                        self.liquidLensView.contentView.addSubview(iconView)
                        self.liquidLensView.selectedContentView.addSubview(selectedIconView)
                    }
                    
                    let iconSize = iconView.update(
                        transition: iconTransition,
                        component: Komitema(Taremeti(
                            title: icon.title,
                            isHighlighted: icon.id == activeContentId,
                            theme: component.theme,
                            action: {
                                navigateToContentId(icon.id)
                            }
                        )),
                        environment: {},
                        containerSize: CGSize(width: 28.0, height: 28.0)
                    )
                    
                    let _ = selectedIconView.update(
                        transition: iconTransition,
                        component: Komitema(Taremeti(
                            title: icon.title,
                            isHighlighted: icon.id == activeContentId,
                            theme: component.theme,
                            action: {
                                navigateToContentId(icon.id)
                            }
                        )),
                        environment: {},
                        containerSize: CGSize(width: 28.0, height: 28.0)
                    )
                    
                    iconInfos[icon.id] = (size: iconSize, transition: iconTransition)
                    
                    if !iconTotalSize.width.isZero {
                        iconTotalSize.width += iconSpacing - 8.0
                    }
                    iconTotalSize.width += iconSize.width
                    iconTotalSize.height = max(iconTotalSize.height, iconSize.height)
                }
            }
             
            let tabsSize = CGSize(width: iconTotalSize.width, height: 40.0)
            var nextIconOrigin = CGPoint(x: floor((tabsSize.width - iconTotalSize.width) / 2.0), y: floor((tabsSize.height - iconTotalSize.height) / 2.0))
        
            transition.setFrame(view: self.backgroundContainer, frame: CGRect(origin: .zero, size: availableSize))
            self.backgroundContainer.update(size: availableSize, isDark: component.theme.overallDarkAppearance, transition: transition)
            
            if panelEnvironment.contentIcons.count > 1 {
                for icon in panelEnvironment.contentIcons {
                    guard let iconInfo = iconInfos[icon.id], let iconView = self.itemViews[icon.id], let selectedIconView = self.selectedItemViews[icon.id] else {
                        continue
                    }
                    
                    let iconFrame = CGRect(origin: nextIconOrigin, size: iconInfo.size)
                    iconInfo.transition.setFrame(view: iconView, frame: iconFrame, completion: nil)
                    iconInfo.transition.setFrame(view: selectedIconView, frame: iconFrame, completion: nil)
                    
                    if let activeContentId = activeContentId, activeContentId == icon.id {
                        lensSelection = (iconFrame.origin.x, iconFrame.width)
                    }
                    nextIconOrigin.x += iconInfo.size.width + iconSpacing - 8.0
                }
            }
            
            if let selectionGestureState = self.selectionGestureState {
                lensSelection = (selectionGestureState.currentX, lensSelection.width)
            }
            
            // Centred on the band, on the grid's axis, between the accessory buttons (iPhone Duo's side strip makes the
            // side insets differ).
            transition.setFrame(view: self.liquidLensView, frame: CGRect(origin: CGPoint(x: floor(entityKeyboardBandCenteredX(width: tabsSize.width, containerWidth: availableSize.width, leftInset: component.containerInsets.left, rightInset: component.containerInsets.right)), y: 0.0), size: tabsSize))
            self.liquidLensView.update(size: CGSize(width: tabsSize.width, height: tabsSize.height), selectionOrigin: CGPoint(x: max(0.0, min(tabsSize.width - lensSelection.width, lensSelection.x)), y: 0.0), selectionSize: CGSize(width: lensSelection.width, height: tabsSize.height), inset: 3.0, isDark: component.theme.overallDarkAppearance, isLifted: self.selectionGestureState != nil, isCollapsed: activeContentId == nil, transition: transition)
            
            var removedIconViewIds: [AnyHashable] = []
            for (id, iconView) in self.itemViews {
                if !validIconIds.contains(id) {
                    removedIconViewIds.append(id)
                    iconView.removeFromSuperview()
                }
            }
           
            for id in removedIconViewIds {
                self.itemViews.removeValue(forKey: id)
            }
            
            transition.setFrame(view: self.separatorView, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: UIScreenPixel)))
            transition.setFrame(view: self.tintSeparatorView, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: UIScreenPixel)))
            
            transition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: availableSize.width, height: height)))
            //self.backgroundView.update(size: CGSize(width: availableSize.width, height: height), transition: transition.containedViewLayoutTransition)
                        
            let edgeEffectHeight: CGFloat = 80.0
            let edgeEffectFrame = CGRect(origin: CGPoint(x: 0.0, y: height - edgeEffectHeight), size: CGSize(width: availableSize.width, height: edgeEffectHeight))
            transition.setFrame(view: self.edgeEffectView, frame: edgeEffectFrame)
            self.edgeEffectView.update(content: component.theme.chat.inputMediaPanel.backgroundColor.withMultipliedAlpha(0.8), rect: edgeEffectFrame, edge: .bottom, edgeSize: min(edgeEffectHeight, 50.0), transition: transition)
            
            return CGSize(width: availableSize.width, height: height)
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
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
