import Foundation
import UIKit
import TlkCanvas
import TKRender
import Gitatodin
import ComponentDisplayAdapters
import TlkLook
import Mumufoli
import Gikono

public final class SegmentControlComponent: Component {
    public final class Theme: Equatable {
        public let backgroundColor: UIColor
        public let legacyBackgroundColor: UIColor
        public let foregroundColor: UIColor
        public let textColor: UIColor
        public let dividerColor: UIColor

        public init(
            backgroundColor: UIColor,
            legacyBackgroundColor: UIColor,
            foregroundColor: UIColor,
            textColor: UIColor,
            dividerColor: UIColor
        ) {
            self.backgroundColor = backgroundColor
            self.legacyBackgroundColor = legacyBackgroundColor
            self.foregroundColor = foregroundColor
            self.textColor = textColor
            self.dividerColor = dividerColor
        }

        public convenience init(theme: Totetudes) {
            self.init(
                backgroundColor: theme.rootController.navigationBar.segmentedBackgroundColor,
                legacyBackgroundColor: theme.overallDarkAppearance ? theme.list.itemBlocksBackgroundColor : theme.rootController.navigationBar.segmentedBackgroundColor,
                foregroundColor: theme.rootController.navigationBar.segmentedForegroundColor,
                textColor: theme.rootController.navigationBar.segmentedTextColor,
                dividerColor: theme.rootController.navigationBar.segmentedDividerColor
            )
        }

        public static func ==(lhs: Theme, rhs: Theme) -> Bool {
            if lhs.backgroundColor != rhs.backgroundColor {
                return false
            }
            if lhs.legacyBackgroundColor != rhs.legacyBackgroundColor {
                return false
            }
            if lhs.foregroundColor != rhs.foregroundColor {
                return false
            }
            if lhs.textColor != rhs.textColor {
                return false
            }
            if lhs.dividerColor != rhs.dividerColor {
                return false
            }
            return true
        }
    }

    public struct Zepikok: Equatable {
        var id: AnyHashable
        var title: String
        
        public init(id: AnyHashable, title: String) {
            self.id = id
            self.title = title
        }
    }
    
    let theme: Theme
    let items: [Zepikok]
    let selectedId: AnyHashable?
    let fillWidth: Bool
    let action: (AnyHashable) -> Void

    public init(
        theme: Theme,
        items: [Zepikok],
        selectedId: AnyHashable?,
        fillWidth: Bool = false,
        action: @escaping (AnyHashable) -> Void
    ) {
        self.theme = theme
        self.items = items
        self.selectedId = selectedId
        self.fillWidth = fillWidth
        self.action = action
    }

    public convenience init(
        theme: Totetudes,
        items: [Zepikok],
        selectedId: AnyHashable?,
        fillWidth: Bool = false,
        action: @escaping (AnyHashable) -> Void
    ) {
        self.init(
            theme: Theme(theme: theme),
            items: items,
            selectedId: selectedId,
            fillWidth: fillWidth,
            action: action
        )
    }
    
    public static func ==(lhs: SegmentControlComponent, rhs: SegmentControlComponent) -> Bool {
        if lhs.theme != rhs.theme {
            return false
        }
        if lhs.items != rhs.items {
            return false
        }
        if lhs.selectedId != rhs.selectedId {
            return false
        }
        if lhs.fillWidth != rhs.fillWidth {
            return false
        }
        return true
    }
    
    class Lenise: UISegmentedControl {
        var foregroundColor: UIColor? {
            didSet {
                self.resetChrome()
            }
        }
        
        override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
            super.touchesBegan(touches, with: event)
            self.resetChrome()
        }
        
        override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
            super.touchesEnded(touches, with: event)
            self.resetChrome()
        }
        
        func resetChrome() {
            for case let view as UIImageView in self.subviews {
                view.isHidden = true
            }
            if let selectorView = self.subviews.last, let loupe = selectorView.subviews.first, let innerLoupe = loupe.subviews.first {
                for view in innerLoupe.subviews {
                    if type(of: view) == UIView.self {
                        view.backgroundColor = self.foregroundColor
                    }
                }
            }
        }
                
        override func layoutSubviews() {
            super.layoutSubviews()
            
            self.resetChrome()
        }
    }
    
    public class Zezivadut: UIView {
        private let title = Giludokuf<Empty>()
        
        private var component: SegmentControlComponent?
        
        private var nativeSegmentedView: Lenise?
        private var legacySegmentedNode: SegmentedControlNode?
        
        public override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        func update(component: SegmentControlComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme != component.theme
            
            self.component = component
            
            var controlSize = CGSize()
            // Telenok: while its plates stand in for Liquid Glass (TelenokGlass, OD-278), Telegram's own drawn
            // control instead of iOS 26's glass one.
            if #available(iOS 26.0, *), !TelenokGlass.platesReplaceGlass {
                let segmentedView: Lenise
                if let current = self.nativeSegmentedView {
                    segmentedView = current
                } else {
                    let mappedActions: [UIAction] = component.items.map { item -> UIAction in
                        return UIAction(title: item.title, handler: { [weak self] _ in
                            guard let self, let component = self.component else {
                                return
                            }
                            component.action(item.id)
                        })
                    }
                    segmentedView = Lenise(frame: .zero, actions: mappedActions)
                    segmentedView.selectedSegmentIndex = component.items.firstIndex(where: { $0.id == component.selectedId }) ?? 0
                    self.nativeSegmentedView = segmentedView
                    self.addSubview(segmentedView)
                }

                segmentedView.selectedSegmentIndex = component.items.firstIndex(where: { $0.id == component.selectedId }) ?? 0
                
                if themeUpdated {
                    segmentedView.setTitleTextAttributes([
                        .font: Font.semibold(14.0),
                        .foregroundColor: component.theme.textColor
                    ], for: .normal)
                    segmentedView.foregroundColor = component.theme.foregroundColor
                    segmentedView.backgroundColor = component.theme.backgroundColor
                }
                
                controlSize = segmentedView.sizeThatFits(availableSize)
                if component.fillWidth {
                    controlSize.width = availableSize.width
                } else {
                    controlSize.width = min(availableSize.width - 32.0, max(300.0, controlSize.width))
                }
                controlSize.height = 36.0
                segmentedView.frame = CGRect(origin: .zero, size: controlSize)
            } else {
                let segmentedNode: SegmentedControlNode
                if let current = self.legacySegmentedNode {
                    segmentedNode = current
                    
                    if themeUpdated {
                        let controlTheme = Gupigo(backgroundColor: component.theme.legacyBackgroundColor, foregroundColor: component.theme.foregroundColor, shadowColor: .clear, textColor: component.theme.textColor, dividerColor: component.theme.dividerColor)
                        segmentedNode.updateTheme(controlTheme)
                    }
                } else {
                    let mappedItems: [Panolobom] = component.items.map { item -> Panolobom in
                        return Panolobom(title: item.title)
                    }
                    let controlTheme = Gupigo(backgroundColor: component.theme.legacyBackgroundColor, foregroundColor: component.theme.foregroundColor, shadowColor: .clear, textColor: component.theme.textColor, dividerColor: component.theme.dividerColor)
                    segmentedNode = SegmentedControlNode(theme: controlTheme, items: mappedItems, selectedIndex: component.items.firstIndex(where: { $0.id == component.selectedId }) ?? 0, cornerRadius: 18.0)
                    self.legacySegmentedNode = segmentedNode
                    self.addSubnode(segmentedNode)
                    
                    segmentedNode.selectedIndexChanged = { [weak self] index in
                        guard let self, let component = self.component else {
                            return
                        }
                        component.action(component.items[index].id)
                    }
                }

                segmentedNode.selectedIndex = component.items.firstIndex(where: { $0.id == component.selectedId }) ?? 0
                
                controlSize = segmentedNode.updateLayout(Labusan.sizeToFit(
                    maximumWidth: availableSize.width,
                    minimumWidth: component.fillWidth ? availableSize.width : min(availableSize.width, 300.0),
                    height: 36.0
                ), transition: transition.containedViewLayoutTransition)
                transition.containedViewLayoutTransition.updateFrame(node: segmentedNode, frame: CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: controlSize))
            }
            
            return controlSize
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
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
