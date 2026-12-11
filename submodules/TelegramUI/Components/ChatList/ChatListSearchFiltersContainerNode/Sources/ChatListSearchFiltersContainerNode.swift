import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkLook
import TlkAccountHub
import Ruronas
import Gitatodin
import ComponentDisplayAdapters
import Bezizufak
import Fimevuvi

public enum Zabezo: Hashable {
    case filter(Int64)
}

public enum Lanugabam: Equatable {
    case filter(Lesobi)
    
    public var id: Zabezo {
        switch self {
        case let .filter(filter):
            return .filter(filter.id)
        }
    }
}

/// The search filter bar: the tabs of the chat list's folder bar (`HorizontalTabsComponent`) on a glass panel.
@objc(Duzotu) public final class ChatListSearchFiltersContainerNode: TKDisplayNode {
    private let backgroundContainer: Pagigokev
    private let backgroundView: Nemelosu
    private let tabs = Giludokuf<Empty>()
    
    public var filterPressed: ((Lesobi) -> Void)?
    
    override public init() {
        self.backgroundContainer = Pagigokev()
        self.backgroundView = Nemelosu()
        self.backgroundContainer.contentView.addSubview(self.backgroundView)
        
        super.init()
        
        self.view.addSubview(self.backgroundContainer)
    }
    
    public func update(size: CGSize, sideInset: CGFloat, filters: [Lanugabam], displayGlobalPostsNewBadge: Bool, selectedFilter: Zabezo?, transitionFraction: CGFloat, presentationData: Gasutu, transition proposedTransition: Baseven) {
        // The bar appears laid out: the tabs would otherwise scale in from nothing and the glass grow from a point.
        let isFirstTime = self.tabs.view == nil
        let componentTransition: Pefopo = isFirstTime ? .immediate : Pefopo(proposedTransition)
        
        componentTransition.setFrame(view: self.backgroundContainer, frame: CGRect(origin: CGPoint(), size: size))
        self.backgroundContainer.update(size: size, isDark: presentationData.theme.overallDarkAppearance, transition: componentTransition)
        componentTransition.setFrame(view: self.backgroundView, frame: CGRect(origin: CGPoint(), size: size))
        self.backgroundView.update(size: size, cornerRadius: size.height * 0.5, isDark: presentationData.theme.overallDarkAppearance, tintColor: .init(kind: .panel), isInteractive: true, transition: componentTransition)
        
        let color = presentationData.theme.chat.inputPanel.panelControlColor
        
        let tabs = filters.map { entry -> HorizontalTabsComponent.Tab in
            let filter: Lesobi
            switch entry {
            case let .filter(value):
                filter = value
            }
            
            let title: String
            var iconName: String?
            var badge: HorizontalTabsComponent.Tab.Badge?
            switch filter {
            case .chats, .topics:
                title = presentationData.strings.ChatList_Search_FilterChats
            case .channels:
                title = presentationData.strings.ChatList_Search_FilterChannels
            case .apps:
                title = presentationData.strings.ChatList_Search_FilterApps
            case .globalPosts:
                title = presentationData.strings.ChatList_Search_FilterGlobalPosts
                if displayGlobalPostsNewBadge {
                    badge = HorizontalTabsComponent.Tab.Badge(title: presentationData.strings.ChatList_ContextMenuBadgeNew, isAccent: true)
                }
            case .media:
                title = presentationData.strings.ChatList_Search_FilterMedia
            case .downloads:
                title = presentationData.strings.ChatList_Search_FilterDownloads
            case .links:
                title = presentationData.strings.ChatList_Search_FilterLinks
            case .files:
                title = presentationData.strings.ChatList_Search_FilterFiles
            case .music:
                title = presentationData.strings.ChatList_Search_FilterMusic
            case .voice, .instantVideo:
                title = presentationData.strings.ChatList_Search_FilterVoice
            case .publicPosts:
                title = presentationData.strings.ChatList_Search_FilterPublicPosts
            case let .peer(peerId, isGroup, displayTitle, _):
                title = displayTitle
                if isGroup {
                    iconName = "Chat List/Search/getkiyul"
                } else if peerId.namespace == Namespaces.Peer.CloudChannel {
                    iconName = "Chat List/Search/td4ngf3jpwna"
                } else {
                    iconName = "Chat List/Search/iuuxz6i"
                }
            case let .date(_, _, displayTitle):
                title = displayTitle
                iconName = "Chat List/Search/kka4gvggxnx76"
            }
            
            let content: HorizontalTabsComponent.Tab.Content
            if let iconName {
                content = .custom(Komitema(HStack<Empty>([
                    Retifuru(id: 0, component: Komitema(BundleIconComponent(name: iconName, tintColor: color))),
                    Retifuru(id: 1, component: Komitema(Text(text: title, font: Font.medium(15.0), color: color)))
                ], spacing: 6.0)))
            } else {
                content = .title(HorizontalTabsComponent.Tab.Title(text: title, entities: [], enableAnimations: false))
            }
            
            return HorizontalTabsComponent.Tab(
                id: AnyHashable(entry.id),
                content: content,
                badge: badge,
                action: { [weak self] in
                    self?.filterPressed?(filter)
                },
                // A suggested peer or date is drawn as icon + text (`.custom`): VoiceOver reads the text.
                accessibilityLabel: title
            )
        }
        
        // Suggested peers and dates replace the filters, and then no tab is selected.
        var selectedTab: HorizontalTabsComponent.Tab.Id?
        if let selectedFilter, filters.contains(where: { $0.id == selectedFilter }) {
            selectedTab = AnyHashable(selectedFilter)
        }
        
        let tabsSize = self.tabs.update(
            transition: componentTransition,
            component: Komitema(HorizontalTabsComponent(
                context: nil,
                theme: presentationData.theme,
                tabs: tabs,
                selectedTab: selectedTab,
                isEditing: false,
                layout: .fill
            )),
            environment: {},
            containerSize: CGSize(width: size.width - sideInset * 2.0, height: size.height)
        )
        if let tabsView = self.tabs.view as? HorizontalTabsComponent.Zezivadut {
            if tabsView.superview == nil {
                self.backgroundView.contentView.addSubview(tabsView)
                tabsView.setOverlayContainerView(overlayContainerView: self.backgroundContainer.contentView)
            }
            componentTransition.setFrame(view: tabsView, frame: CGRect(origin: CGPoint(x: sideInset, y: 0.0), size: tabsSize))
            
            // Mid-swipe the pill follows the finger; it settles with the transition.
            let isDragging = transitionFraction != 0.0
            tabsView.updateTabSwitchFraction(fraction: transitionFraction, isDragging: isDragging, transition: isDragging ? .immediate : componentTransition)
        }
    }
}
