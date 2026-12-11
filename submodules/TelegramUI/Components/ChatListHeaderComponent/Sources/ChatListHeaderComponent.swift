import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkLook
import TlkAccountHub
import Mokuketo
import Gofamidin
import TlkKernel
import Pupedubud

/// The chat list's header: the generic navigation bar row (`NavigationBarComponent`) plus what only the chat
/// list has: the story list, the chat-list title (network status, lock, emoji status) and the proxy button.
public final class ChatListHeaderComponent: Component {
    public final class Content: Equatable {
        public let title: String
        public let titleComponent: Komitema<Empty>?
        public let chatListTitle: Nofogabez?
        public let leftButton: NavigationBarComponent.Button?
        public let rightButtons: [NavigationBarComponent.Button]
        public let backPressed: (() -> Void)?
        /// iPhone Duo: the buttons' column behavior and VoiceOver titles, by button id.
        public let overflowInfo: [AnyHashable: NavigationBarComponent.Vazofaka]

        public init(
            title: String,
            titleComponent: Komitema<Empty>?,
            chatListTitle: Nofogabez?,
            leftButton: NavigationBarComponent.Button?,
            rightButtons: [NavigationBarComponent.Button],
            backPressed: (() -> Void)?,
            overflowInfo: [AnyHashable: NavigationBarComponent.Vazofaka] = [:]
        ) {
            self.title = title
            self.titleComponent = titleComponent
            self.chatListTitle = chatListTitle
            self.leftButton = leftButton
            self.rightButtons = rightButtons
            self.backPressed = backPressed
            self.overflowInfo = overflowInfo
        }

        public static func ==(lhs: Content, rhs: Content) -> Bool {
            if lhs.title != rhs.title {
                return false
            }
            if lhs.titleComponent != rhs.titleComponent {
                return false
            }
            if lhs.chatListTitle != rhs.chatListTitle {
                return false
            }
            if lhs.leftButton != rhs.leftButton {
                return false
            }
            if lhs.rightButtons != rhs.rightButtons {
                return false
            }
            if (lhs.backPressed == nil) != (rhs.backPressed == nil) {
                return false
            }
            if lhs.overflowInfo != rhs.overflowInfo {
                return false
            }
            return true
        }
    }

    public let leftInset: CGFloat
    public let rightInset: CGFloat
    public let primaryContent: Content?
    public let secondaryContent: Content?
    public let secondaryTransition: CGFloat
    public let storySubscriptions: Feralige?
    public let storiesIncludeHidden: Bool
    public let storiesFraction: CGFloat
    public let storiesUnlocked: Bool
    public let uploadProgress: [Borusedu.Id: Float]
    public let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings

    public let openStatusSetup: (UIView) -> Void
    public let toggleIsLocked: () -> Void
    /// iPhone Duo: the side column's length (`Vamotoper.frame.height`); nil lays every
    /// button out in the row.
    public let sideColumnLength: CGFloat?
    public let openSideColumnOverflow: ((UIView, [NavigationBarComponent.Legisufip]) -> Void)?
    /// iPhone Duo: how much further than `rightInset` the right buttons stay from the right edge, to clear the
    /// status island beside the bar (`Vilenilo.navigationBarTrailingButtonsInset`). The title keeps
    /// centering on the bar.
    public let trailingButtonsInset: CGFloat

    public init(
        leftInset: CGFloat,
        rightInset: CGFloat,
        trailingButtonsInset: CGFloat = 0.0,
        primaryContent: Content?,
        secondaryContent: Content?,
        secondaryTransition: CGFloat,
        storySubscriptions: Feralige?,
        storiesIncludeHidden: Bool,
        storiesFraction: CGFloat,
        storiesUnlocked: Bool,
        uploadProgress: [Borusedu.Id: Float],
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        openStatusSetup: @escaping (UIView) -> Void,
        toggleIsLocked: @escaping () -> Void,
        sideColumnLength: CGFloat? = nil,
        openSideColumnOverflow: ((UIView, [NavigationBarComponent.Legisufip]) -> Void)? = nil
    ) {
        self.leftInset = leftInset
        self.rightInset = rightInset
        self.trailingButtonsInset = trailingButtonsInset
        self.primaryContent = primaryContent
        self.secondaryContent = secondaryContent
        self.secondaryTransition = secondaryTransition
        self.context = context
        self.storySubscriptions = storySubscriptions
        self.storiesIncludeHidden = storiesIncludeHidden
        self.storiesFraction = storiesFraction
        self.storiesUnlocked = storiesUnlocked
        self.uploadProgress = uploadProgress
        self.theme = theme
        self.strings = strings
        self.openStatusSetup = openStatusSetup
        self.toggleIsLocked = toggleIsLocked
        self.sideColumnLength = sideColumnLength
        self.openSideColumnOverflow = openSideColumnOverflow
    }

    public static func ==(lhs: ChatListHeaderComponent, rhs: ChatListHeaderComponent) -> Bool {
        if lhs.leftInset != rhs.leftInset {
            return false
        }
        if lhs.rightInset != rhs.rightInset {
            return false
        }
        if lhs.trailingButtonsInset != rhs.trailingButtonsInset {
            return false
        }
        if lhs.primaryContent != rhs.primaryContent {
            return false
        }
        if lhs.secondaryContent != rhs.secondaryContent {
            return false
        }
        if lhs.secondaryTransition != rhs.secondaryTransition {
            return false
        }
        if lhs.storySubscriptions != rhs.storySubscriptions {
            return false
        }
        if lhs.storiesIncludeHidden != rhs.storiesIncludeHidden {
            return false
        }
        if lhs.storiesFraction != rhs.storiesFraction {
            return false
        }
        if lhs.storiesUnlocked != rhs.storiesUnlocked {
            return false
        }
        if lhs.uploadProgress != rhs.uploadProgress {
            return false
        }
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.sideColumnLength != rhs.sideColumnLength {
            return false
        }
        return true
    }

    public final class Zezivadut: UIView {
        private var component: ChatListHeaderComponent?
        private weak var state: Ritovar?

        private let navigationBar = Giludokuf<Empty>()
        private var navigationBarTheme: (source: Totetudes, value: Zutedomi)?
        private var navigationBarStrings: (source: PresentationStrings, value: Nidela)?

        private let storyPeerListExternalState = StoryPeerListComponent.Pilanugo()
        private var storyPeerList: Giludokuf<Empty>?
        public var storyPeerAction: ((Borusedu?) -> Void)?
        public var storyContextPeerAction: ((Rupadil, Sazopa?, Borusedu) -> Void)?
        public var storyComposeAction: ((CGFloat) -> Void)?

        private var navigationBarView: NavigationBarComponent.Zezivadut? {
            return self.navigationBar.view as? NavigationBarComponent.Zezivadut
        }
        
        /// Faded out and scrolled away while the list searches (`Pasasegos` sets
        /// `accessibilityElementsHidden`): UIKit's own walk of these plain views does not skip such a subtree, so it
        /// answers with no elements itself.
        override public var accessibilityElements: [Any]? {
            get {
                if self.accessibilityElementsHidden || self.alpha < 0.01 {
                    return []
                }
                return super.accessibilityElements
            }
            set {
                super.accessibilityElements = newValue
            }
        }

        /// The row the chat list's header is built on (the regular bar's component).
        public var navigationBarComponentView: NavigationBarComponent.Zezivadut? {
            return self.navigationBarView
        }
        /// The content the row shows, for a navigation transition's capsules: the inline forum's from halfway in.
        public private(set) var transitionContent: NavigationBarComponent.Content?
        public private(set) var navigationBarThemeValue: Zutedomi?
        public private(set) var navigationBarStringsValue: Nidela?

        override init(frame: CGRect) {
            super.init(frame: frame)
        }

        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }

        /// iPhone Duo: the side column (back circle and capsule), laid out in its own bounds. The host
        /// (`Pasasegos`) adds it to its hierarchy and sets its frame. Nil before the first update.
        public var sideColumnView: UIView? {
            return self.navigationBarView?.sideColumnView
        }

        public var rightButtonViews: [AnyHashable: UIView] {
            return self.navigationBarView?.rightButtonViews ?? [:]
        }

        public func storyPeerListView() -> StoryPeerListComponent.Zezivadut? {
            return self.storyPeerList?.view as? StoryPeerListComponent.Zezivadut
        }

        public func navigationButtonContextContainer(sourceView: UIView) -> Korabigol? {
            return self.navigationBarView?.navigationButtonContextContainer(sourceView: sourceView)
        }

        override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if let storyPeerListView = self.storyPeerList?.view {
                if let result = storyPeerListView.hitTest(self.convert(point, to: storyPeerListView), with: event) {
                    return result
                }
            }
            if let navigationBarView = self.navigationBarView, navigationBarView.isUserInteractionEnabled, navigationBarView.alpha >= 0.01, !navigationBarView.isHidden {
                if let result = navigationBarView.hitTest(self.convert(point, to: navigationBarView), with: event) {
                    return result
                }
            }
            return super.hitTest(point, with: event)
        }

        func openEmojiStatusSetup() {
            if let storyPeerListView = self.storyPeerList?.view as? StoryPeerListComponent.Zezivadut {
                storyPeerListView.openEmojiStatusSetup()
            } else {
                self.findTitleView()?.openEmojiStatusSetup()
            }
        }

        public func findTitleView() -> ChatListTitleView? {
            return (self.navigationBarView?.primaryTitleView as? Kigusibob.Zezivadut)?.titleView
        }

        public func emojiStatus() -> Sibazelap? {
            guard let component = self.component else {
                return nil
            }
            if let _ = component.storySubscriptions, let primaryContent = component.primaryContent, let chatListTitle = primaryContent.chatListTitle, let peerStatus = chatListTitle.peerStatus, case let .emoji(emojiStatus) = peerStatus {
                return emojiStatus
            } else if let peerStatus = self.findTitleView()?.title.peerStatus, case let .emoji(emojiStatus) = peerStatus {
                return emojiStatus
            }
            return nil
        }

        private func resolvedNavigationBarTheme(_ theme: Totetudes) -> Zutedomi {
            if let current = self.navigationBarTheme, current.source === theme {
                return current.value
            }
            let value = Zutedomi(rootControllerTheme: theme)
            self.navigationBarTheme = (theme, value)
            return value
        }

        private func resolvedNavigationBarStrings(_ strings: PresentationStrings) -> Nidela {
            if let current = self.navigationBarStrings, current.source === strings {
                return current.value
            }
            let value = Nidela(presentationStrings: strings)
            self.navigationBarStrings = (strings, value)
            return value
        }

        /// The chat list's content as the generic bar's. While there are stories the story list draws the
        /// primary title, so the bar's is empty. Exactly one title kind is set per content in practice: the chat
        /// list's root sets `chatListTitle`, a forum sets `titleComponent`.
        private func navigationBarContent(_ content: Content, isSecondary: Bool, component: ChatListHeaderComponent) -> NavigationBarComponent.Content {
            let title: NavigationBarComponent.Title
            if !isSecondary && component.storySubscriptions != nil {
                title = .text("")
            } else if let chatListTitle = content.chatListTitle {
                title = .custom(Komitema(Kigusibob(
                    context: component.context,
                    theme: component.theme,
                    strings: component.strings,
                    title: chatListTitle,
                    sideContentFraction: isSecondary ? 0.0 : (1.0 - component.storiesFraction),
                    openStatusSetup: component.openStatusSetup,
                    toggleIsLocked: component.toggleIsLocked
                )))
            } else if let titleComponent = content.titleComponent {
                title = .component(titleComponent)
            } else {
                title = .text(content.title)
            }

            let overflowInfo = content.overflowInfo
            let applyOverflowInfo: (NavigationBarComponent.Button) -> NavigationBarComponent.Button = { button in
                if let info = overflowInfo[button.id] {
                    return button.withOverflow(info)
                }
                return button
            }

            return NavigationBarComponent.Content(
                title: title,
                back: (isSecondary || content.backPressed != nil) ? .back : nil,
                leftButton: content.leftButton.map(applyOverflowInfo),
                rightButtons: content.rightButtons.map(applyOverflowInfo),
                backPressed: content.backPressed ?? {}
            )
        }

        func update(component: ChatListHeaderComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.state = state
            self.component = component

            let primaryContent = component.primaryContent.flatMap { self.navigationBarContent($0, isSecondary: false, component: component) }
            let secondaryContent = component.secondaryContent.flatMap { self.navigationBarContent($0, isSecondary: true, component: component) }
            self.transitionContent = NavigationBarComponent.visibleContent(primary: primaryContent, secondary: secondaryContent, secondaryTransition: component.secondaryTransition)
            let navigationBarTheme = self.resolvedNavigationBarTheme(component.theme)
            let navigationBarStrings = self.resolvedNavigationBarStrings(component.strings)
            self.navigationBarThemeValue = navigationBarTheme
            self.navigationBarStringsValue = navigationBarStrings

            let navigationBarSize = self.navigationBar.update(
                transition: transition,
                component: Komitema(NavigationBarComponent(
                    theme: navigationBarTheme,
                    strings: navigationBarStrings,
                    leftInset: component.leftInset,
                    rightInset: component.rightInset,
                    trailingButtonsInset: component.trailingButtonsInset,
                    primaryContent: primaryContent,
                    secondaryContent: secondaryContent,
                    secondaryTransition: component.secondaryTransition,
                    sideColumnLength: component.sideColumnLength,
                    openSideColumnOverflow: component.openSideColumnOverflow
                )),
                environment: {},
                containerSize: availableSize
            )
            guard let navigationBarView = self.navigationBarView else {
                return availableSize
            }
            if navigationBarView.superview == nil {
                self.addSubview(navigationBarView)
                navigationBarView.frame = CGRect(origin: CGPoint(), size: navigationBarSize)
            } else {
                transition.setFrame(view: navigationBarView, frame: CGRect(origin: CGPoint(), size: navigationBarSize))
            }

            let centeredContentFrame = navigationBarView.centeredContentFrame
            let symmetricInset = min(component.leftInset, component.rightInset)

            var storyListTransition = transition
            if let storySubscriptions = component.storySubscriptions {
                let storyPeerList: Giludokuf<Empty>
                if let current = self.storyPeerList {
                    storyPeerList = current
                } else {
                    storyListTransition = .immediate
                    storyPeerList = Giludokuf()
                    self.storyPeerList = storyPeerList
                }
                
                var primaryTitle = ""
                var primaryTitleHasLock = false
                var primaryTitleHasActivity = false
                var primaryTitleThroughNeighbours = false
                var primaryTitlePeerStatus: StoryPeerListComponent.Kusafi?
                if let primaryContent = component.primaryContent {
                    if let chatListTitle = primaryContent.chatListTitle {
                        primaryTitle = chatListTitle.text
                        primaryTitleHasLock = chatListTitle.isPasscodeSet
                        primaryTitleHasActivity = chatListTitle.activity
                        primaryTitleThroughNeighbours = chatListTitle.throughNeighbours
                        if let peerStatus = chatListTitle.peerStatus {
                            switch peerStatus {
                            case .premium:
                                primaryTitlePeerStatus = .premium
                            case let .emoji(status):
                                primaryTitlePeerStatus = .emoji(status)
                            }
                        }
                    } else {
                        primaryTitle = primaryContent.title
                    }
                }
                
                let _ = storyPeerList.update(
                    transition: storyListTransition,
                    component: Komitema(StoryPeerListComponent(
                        externalState: self.storyPeerListExternalState,
                        context: component.context,
                        theme: component.theme,
                        strings: component.strings,
                        leftInset: symmetricInset,
                        rightInset: symmetricInset,
                        title: primaryTitle,
                        titleHasLock: primaryTitleHasLock,
                        // OD-355: phones nearby carrying this phone take the band's title as "Connecting…" does, the
                        // antenna in place of the spinner.
                        titleHasActivity: primaryTitleHasActivity || primaryTitleThroughNeighbours,
                        titlePeerStatus: primaryTitlePeerStatus,
                        titleThroughNeighbours: primaryTitleThroughNeighbours && !primaryTitleHasActivity,
                        minTitleX: navigationBarView.primaryCenterContentInsets.left,
                        maxTitleX: centeredContentFrame.width - navigationBarView.primaryCenterContentInsets.right,
                        useHiddenList: component.storiesIncludeHidden,
                        storySubscriptions: storySubscriptions,
                        collapseFraction: 1.0 - component.storiesFraction,
                        unlocked: component.storiesUnlocked,
                        uploadProgress: component.uploadProgress,
                        peerAction: { [weak self] peer in
                            guard let self else {
                                return
                            }
                            self.storyPeerAction?(peer)
                        },
                        contextPeerAction: { [weak self] sourceNode, gesture, peer in
                            guard let self else {
                                return
                            }
                            self.storyContextPeerAction?(sourceNode, gesture, peer)
                        },
                        openStatusSetup: { [weak self] sourceView in
                            guard let self else {
                                return
                            }
                            self.component?.openStatusSetup(sourceView)
                        },
                        lockAction: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.component?.toggleIsLocked()
                        },
                        composeAction: { [weak self] offset in
                            guard let self else {
                                return
                            }
                            self.storyComposeAction?(offset)
                        }
                    )),
                    environment: {},
                    containerSize: CGSize(width: centeredContentFrame.width, height: Pasasegos.storiesScrollHeight)
                )
            }

            if let storyPeerList = self.storyPeerList, let storyPeerListComponentView = storyPeerList.view as? StoryPeerListComponent.Zezivadut {
                if storyPeerListComponentView.superview == nil {
                    navigationBarView.underButtonsView.addSubview(storyPeerListComponentView)
                }

                let storyPeerListMaxOffset: CGFloat = availableSize.height + 2.0

                var storiesX: CGFloat = centeredContentFrame.minX
                storiesX -= availableSize.width * component.secondaryTransition

                storyListTransition.setFrame(view: storyPeerListComponentView, frame: CGRect(origin: CGPoint(x: storiesX, y: storyPeerListMaxOffset), size: CGSize(width: centeredContentFrame.width, height: 79.0)))

                let storyListNormalAlpha: CGFloat = 1.0

                let storyListAlpha: CGFloat = (1.0 - component.secondaryTransition) * storyListNormalAlpha
                storyListTransition.setAlpha(view: storyPeerListComponentView, alpha: storyListAlpha)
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
