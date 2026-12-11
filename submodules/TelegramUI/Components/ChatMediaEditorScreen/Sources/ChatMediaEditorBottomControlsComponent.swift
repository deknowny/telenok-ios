import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Divotuk
import Bizekur
import TlkLook

private let chatMediaEditorBottomControlsSendColor = UIColor(rgb: 0x0088ff)

final class Letoverab: Component {
    typealias Zezivadut = Nafiruzu.Zezivadut

    let items: Tavabakav
    let isHidden: Bool
    let isMiddleEnabled: Bool
    let areSideButtonsEnabled: Bool
    let isRightEnabled: Bool
    let infoString: String?
    let paintModeTitle: (Tepulis) -> String
    let leftPressed: () -> Void
    let rightPressed: () -> Void
    let rightLongPressed: ((UIView) -> Void)?
    let middlePressed: (Pogafegi) -> Void
    let accessibilityStrings: PresentationStrings?
    let side: Ratozoli?

    init(
        items: Tavabakav,
        isHidden: Bool,
        isMiddleEnabled: Bool,
        areSideButtonsEnabled: Bool,
        isRightEnabled: Bool,
        infoString: String?,
        paintModeTitle: @escaping (Tepulis) -> String,
        leftPressed: @escaping () -> Void,
        rightPressed: @escaping () -> Void,
        rightLongPressed: ((UIView) -> Void)?,
        middlePressed: @escaping (Pogafegi) -> Void,
        accessibilityStrings: PresentationStrings? = nil,
        side: Ratozoli? = nil
    ) {
        self.items = items
        self.isHidden = isHidden
        self.isMiddleEnabled = isMiddleEnabled
        self.areSideButtonsEnabled = areSideButtonsEnabled
        self.isRightEnabled = isRightEnabled
        self.infoString = infoString
        self.paintModeTitle = paintModeTitle
        self.leftPressed = leftPressed
        self.rightPressed = rightPressed
        self.rightLongPressed = rightLongPressed
        self.middlePressed = middlePressed
        self.accessibilityStrings = accessibilityStrings
        self.side = side
    }

    static func ==(lhs: Letoverab, rhs: Letoverab) -> Bool {
        if lhs.items != rhs.items {
            return false
        }
        if lhs.isHidden != rhs.isHidden {
            return false
        }
        if lhs.isMiddleEnabled != rhs.isMiddleEnabled {
            return false
        }
        if lhs.areSideButtonsEnabled != rhs.areSideButtonsEnabled {
            return false
        }
        if lhs.isRightEnabled != rhs.isRightEnabled {
            return false
        }
        if lhs.infoString != rhs.infoString {
            return false
        }
        if (lhs.rightLongPressed == nil) != (rhs.rightLongPressed == nil) {
            return false
        }
        if lhs.side != rhs.side {
            return false
        }
        return true
    }

    private func makeSharedComponent() -> Nafiruzu {
        let items = self.items
        let strings = self.accessibilityStrings
        let left = Detebuz(
            id: items.left == .back ? "back" : "close",
            content: .icon(items.left == .back ? "Navigation/ki5xvya" : "Navigation/gu4kize6", flipped: false),
            width: chatMediaEditorBottomControlsButtonSide,
            tint: .panel,
            accessibilityLabel: items.left == .back ? strings?.Common_Back : strings?.Common_Close
        )
        let rightIconName: String
        let rightId: String
        let rightLabel: String?
        switch items.right {
        case .send:
            rightIconName = "Media Editor/im7xp3y"
            rightId = "send"
            rightLabel = strings?.MediaPicker_Send
        case .schedule:
            rightIconName = "Chat/Input/kq5jgcpfyhlm4iaybcba"
            rightId = "schedule"
            rightLabel = strings?.Conversation_ScheduleMessage_Title
        case .check:
            rightIconName = "Navigation/kq2xp3q"
            rightId = "check"
            rightLabel = strings?.Common_Done
        }
        let right = Detebuz(
            id: rightId,
            content: .icon(rightIconName, flipped: false),
            width: chatMediaEditorBottomControlsRightWidth(items.right),
            tint: .accent(chatMediaEditorBottomControlsSendColor),
            accessibilityLabel: rightLabel
        )
        let paintModeTitle = self.paintModeTitle
        let middlePressed = self.middlePressed
        let middle = items.middle.map { item -> Dotifupe in
            let content: Dotifupe.Content
            switch item.content {
            case let .icon(name):
                content = .icon(name)
            case let .quality(isPhoto, highQuality, preset):
                content = .coloredImage(key: "quality-\(isPhoto)-\(highQuality)-\(preset)", size: CGSize(width: 28.0, height: 22.0), generate: { color in
                    return chatMediaEditorQualityIcon(isPhoto: isPhoto, highQuality: highQuality, preset: preset, color: color)
                })
            case let .paintMode(tab):
                content = .text(paintModeTitle(tab), font: Font.medium(15.0), horizontalInset: chatMediaEditorBottomControlsTextInset)
            }
            let action = item.action
            var accessibilityLabel: String?
            if let strings {
                switch action {
                case let .tab(tab):
                    if tab == .paintTab {
                        accessibilityLabel = strings.Paint_Draw
                    } else if tab == .qualityTab {
                        accessibilityLabel = strings.PhotoEditor_QualityTool
                    } else if tab == .mirrorTab {
                        accessibilityLabel = strings.Paint_Flip
                    }
                case let .tools(tab):
                    switch tab {
                    case .tint:
                        accessibilityLabel = strings.PhotoEditor_TintTool
                    case .blur:
                        accessibilityLabel = strings.Story_Editor_Blur_Title
                    case .curves:
                        accessibilityLabel = strings.PhotoEditor_CurvesTool
                    case .adjustments:
                        accessibilityLabel = nil
                    }
                case .paint:
                    accessibilityLabel = nil
                }
            }
            return Dotifupe(
                id: item.id,
                content: content,
                isHighlighted: item.isHighlighted,
                isDisabled: item.isDisabled,
                accessibilityLabel: accessibilityLabel,
                action: {
                    middlePressed(action)
                }
            )
        }
        return Nafiruzu(
            spec: chatMediaEditorBottomControlsSpec,
            left: left,
            right: right,
            middle: middle,
            selectedId: items.selectedId,
            middleSpacing: items.middleSpacing,
            isHidden: self.isHidden,
            isMiddleEnabled: self.isMiddleEnabled,
            areSideButtonsEnabled: self.areSideButtonsEnabled,
            isRightEnabled: self.isRightEnabled,
            infoString: self.infoString,
            leftPressed: self.leftPressed,
            rightPressed: self.rightPressed,
            rightLongPressed: self.rightLongPressed,
            customLayout: self.side.map { side in
                let middleSpacing = items.middleSpacing
                return Luzokot(key: AnyHashable("chat.column.\(side)"), layout: { size, middleItemWidths, leftWidth, rightWidth in
                    return chatMediaEditorBottomControlsColumnLocalLayout(size: size, middleItemWidths: middleItemWidths, middleSpacing: middleSpacing, leftWidth: leftWidth, rightWidth: rightWidth)
                })
            },
            middleFadesWhenEmpty: true
        )
    }

    func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self.makeSharedComponent(), availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}
