import UIKit
import TlkCanvas
import Gitatodin
import TlkKernel
import TlkAccountHub
import TlkLook
import Ludamepim
import Vulusefe
import Madule
import Derukup

// The topic picker stays inside the share sheet, like ShareController's topics grid.
final class Tonuti: Component {
    typealias EnvironmentType = Sadubeg.Environment
    let model: Nosumin
    let revision: Int
    let bottomInset: CGFloat

    init(model: Nosumin, bottomInset: CGFloat) {
        self.model = model
        self.revision = model.revision
        self.bottomInset = bottomInset
    }

    static func ==(lhs: Tonuti, rhs: Tonuti) -> Bool {
        return lhs.model === rhs.model && lhs.revision == rhs.revision && lhs.bottomInset == rhs.bottomInset
    }

    final class Filigevi: UIControl {
        let icon = Giludokuf<Empty>()
        let title = Giludokuf<Empty>()
        var action: (() -> Void)?
        override init(frame: CGRect) {
            super.init(frame: frame)
            self.addTarget(self, action: #selector(self.pressed), for: .touchUpInside)
            self.isAccessibilityElement = true
            self.accessibilityTraits = .button
        }
        required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }
        @objc private func pressed() { self.action?() }
    }

    final class Zezivadut: UIView {
        private var visibleBounds: CGRect = .zero
        private var component: Tonuti?
        private var availableSize: CGSize = .zero
        private var environment: Environment<EnvironmentType>?

        func updateVisibleBounds(_ bounds: CGRect) {
            guard self.visibleBounds != bounds else { return }
            self.visibleBounds = bounds
            guard let component = self.component, let environment = self.environment else { return }
            let _ = self.update(component: component, availableSize: self.availableSize, environment: environment, synchronousLoad: false)
        }

        var transitionViews: [UIView] {
            return Array(self.visibleItems.values)
        }

        private let activity = UIActivityIndicatorView(style: .medium)
        private let emptyLabel = Giludokuf<Empty>()
        private var visibleItems: [Int64: Filigevi] = [:]

        override init(frame: CGRect) {
            super.init(frame: frame)
            self.addSubview(self.activity)
        }
        required init?(coder: NSCoder) { fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID) }

        func update(component: Tonuti, availableSize: CGSize, environment: Environment<EnvironmentType>, synchronousLoad: Bool) -> CGSize {
            self.component = component
            self.availableSize = availableSize
            self.environment = environment
            if self.visibleBounds.isEmpty { self.visibleBounds = CGRect(origin: .zero, size: availableSize) }
            let environment = environment[EnvironmentType.self].value
            let model = component.model
            let columns = max(3, Int(floor(availableSize.width / 72.0)))
            let width = (availableSize.width - 20.0) / CGFloat(columns)
            var validIds = Set<Int64>()
            let visibleBounds = self.visibleBounds.insetBy(dx: 0.0, dy: -120.0)
            let visibleRange = shareScreenVisibleItems(min: visibleBounds.minY, max: visibleBounds.maxY, origin: 84.0, stride: 100.0, count: model.forumTopics.count, columns: columns)
            for index in visibleRange {
                let topic = model.forumTopics[index]
                validIds.insert(topic.id)
                let button: Filigevi
                var isNew = false
                if let current = self.visibleItems[topic.id] { button = current }
                else {
                    isNew = true
                    button = Filigevi(frame: .zero)
                    self.visibleItems[topic.id] = button
                    self.addSubview(button)
                }
                button.frame = CGRect(x: 10.0 + CGFloat(index % columns) * width, y: 84.0 + CGFloat(index / columns) * 100.0, width: width, height: 100.0)
                button.action = { [weak model] in model?.selectTopic(topic) }
                button.accessibilityLabel = topic.title
                if let data = topic.data {
                    let content: EmojiStatusComponent.Content
                    if let fileId = data.info.icon {
                        content = .animation(content: .customEmoji(fileId: fileId), size: CGSize(width: 96.0, height: 96.0), placeholderColor: environment.theme.actionSheet.disabledActionTextColor, themeColor: environment.theme.actionSheet.primaryTextColor, loopMode: .count(0))
                    } else {
                        content = .topic(title: String(data.info.title.prefix(1)), color: data.info.iconColor, size: CGSize(width: 64.0, height: 64.0))
                    }
                    let size = button.icon.update(transition: .immediate, component: Komitema(EmojiStatusComponent(context: model.context, animationCache: model.context.animationCache, animationRenderer: model.context.animationRenderer, content: content, isVisibleForAnimations: environment.isVisible, action: nil)), environment: {}, containerSize: CGSize(width: 54.0, height: 54.0))
                    if let view = button.icon.view {
                        if view.superview == nil { button.addSubview(view) }
                        view.isUserInteractionEnabled = false
                        view.frame = CGRect(x: floorToScreenPixels((width - size.width) / 2.0), y: 7.0, width: size.width, height: size.height)
                    }
                    let titleSize = button.title.update(
                        transition: .immediate,
                        component: Komitema(MultilineTextComponent(
                            text: .plain(NSAttributedString(string: topic.title, font: Font.regular(11.0), textColor: environment.theme.list.itemPrimaryTextColor)),
                            horizontalAlignment: .center,
                            truncationType: .end,
                            maximumNumberOfLines: 2
                        )),
                        environment: {},
                        containerSize: CGSize(width: width - 4.0, height: 28.0)
                    )
                    if let titleView = button.title.view {
                        if titleView.superview == nil {
                            titleView.isUserInteractionEnabled = false
                            button.addSubview(titleView)
                        }
                        titleView.isHidden = false
                        titleView.frame = CGRect(x: floorToScreenPixels((width - titleSize.width) * 0.5), y: 68.0, width: titleSize.width, height: titleSize.height)
                    }
                } else {
                    button.title.view?.isHidden = true
                    let _ = button.icon.update(transition: Pefopo.immediate.withUserData(PeerListItemComponent.Vagirobe(synchronousLoad: synchronousLoad && isNew)), component: Komitema(Nosoniz(context: model.context, theme: environment.theme, peer: topic.peer, title: topic.title, isStory: false, selected: false, online: false, action: {})), environment: {}, containerSize: button.bounds.size)
                    if let view = button.icon.view {
                        if view.superview == nil { button.addSubview(view) }
                        view.frame = button.bounds
                        view.isUserInteractionEnabled = false
                    }
                }
            }
            for id in Array(self.visibleItems.keys) where !validIds.contains(id) {
                self.visibleItems.removeValue(forKey: id)?.removeFromSuperview()
            }
            let height = 84.0 + CGFloat((model.forumTopics.count + columns - 1) / columns) * 100.0
            self.activity.center = CGPoint(x: availableSize.width / 2.0, y: shareScreenActivityCenterY(contentBottom: height, visibleBounds: self.visibleBounds, bottomInset: component.bottomInset))
            if model.topicsLoading { self.activity.startAnimating() } else { self.activity.stopAnimating() }
            shareScreenUpdateText(self.emptyLabel, parent: self, string: environment.strings.ChatList_Search_NoResults, font: Font.regular(17.0), color: environment.theme.list.itemSecondaryTextColor, alignment: .center, frame: CGRect(x: 16.0, y: 114.0, width: availableSize.width - 32.0, height: 44.0), isHidden: model.topicsLoading || !model.forumTopics.isEmpty)
            return CGSize(width: availableSize.width, height: max(540.0, height + (model.forumTopics.isEmpty ? 100.0 : 0.0) + component.bottomInset))
        }
    }
    func makeView() -> Zezivadut { return Zezivadut(frame: .zero) }
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, environment: environment, synchronousLoad: transition.userData(PeerListItemComponent.Vagirobe.self)?.synchronousLoad ?? false)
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
