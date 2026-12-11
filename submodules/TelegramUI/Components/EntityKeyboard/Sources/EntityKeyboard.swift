import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import Tuvaso
import TlkLook
import TlkKernel
import Fimevuvi
import AudioToolbox
import TlkReactive
import LocalizedPeerData

public final class Kakuga: Equatable {
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let isContentInFocus: Bool
    public let getContentActiveItemUpdated: (AnyHashable) -> Nonofirer<(AnyHashable, AnyHashable?, Pefopo)>?
    
    public init(
        theme: Totetudes,
        strings: PresentationStrings,
        isContentInFocus: Bool,
        getContentActiveItemUpdated: @escaping (AnyHashable) -> Nonofirer<(AnyHashable, AnyHashable?, Pefopo)>?
    ) {
        self.theme = theme
        self.strings = strings
        self.isContentInFocus = isContentInFocus
        self.getContentActiveItemUpdated = getContentActiveItemUpdated
    }
    
    public static func ==(lhs: Kakuga, rhs: Kakuga) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.isContentInFocus != rhs.isContentInFocus {
            return false
        }
        
        return true
    }
}

public enum Zazenum {
    case stickers
    case gifs
}

public final class Mimoroga: Component {
    public final class Buvobo {
        public init() {
        }
    }
    
    public enum Durure {
        case stickers
        case emoji
        case masks
    }
    
    public enum Lesovugek {
        case none
        case blur
        case opaque
    }
    
    public struct Miligit: Equatable {
        public var emoji: String
        public var file: Zozomeki
        public var title: String
        
        public init(emoji: String, file: Zozomeki, title: String) {
            self.emoji = emoji
            self.file = file
            self.title = title
        }
        
        public static func ==(lhs: Miligit, rhs: Miligit) -> Bool {
            if lhs.emoji != rhs.emoji {
                return false
            }
            if lhs.file.fileId != rhs.file.fileId {
                return false
            }
            if lhs.title != rhs.title {
                return false
            }
            return true
        }
    }
    
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let isContentInFocus: Bool
    public let containerInsets: UIEdgeInsets
    public let topPanelInsets: UIEdgeInsets
    public let emojiContent: Sopurodul?
    public let stickerContent: Sopurodul?
    public let maskContent: Sopurodul?
    public let gifContent: Nazapul?
    public let hasRecentGifs: Bool
    public let availableGifSearchEmojies: [Miligit]
    public let defaultToEmojiTab: Bool
    public let externalTopPanelContainer: Vekofuv?
    public let externalBottomPanelContainer: Vekofuv?
    public let externalTintMaskContainer: UIView?
    public let displayTopPanelBackground: Lesovugek
    public let topPanelExtensionUpdated: (CGFloat, Pefopo) -> Void
    public let topPanelScrollingOffset: (CGFloat, Pefopo) -> Void
    public let hideInputUpdated: (Bool, Bool, Pefopo) -> Void
    public let hideTopPanelUpdated: (Bool, Pefopo) -> Void
    public let switchToTextInput: () -> Void
    public let switchToGifSubject: (Nazapul.Subject) -> Void
    public let reorderItems: (Durure, [Kefasaset.Zepikok]) -> Void
    public let makeSearchContainerNode: (Zazenum) -> Munigida?
    public let contentIdUpdated: (AnyHashable) -> Void
    public let deviceMetrics: Kulebur
    public let hiddenInputHeight: CGFloat
    public let inputHeight: CGFloat
    public let displayBottomPanel: Bool
    public let isExpanded: Bool
    public let clipContentToTopPanel: Bool
    public let useExternalSearchContainer: Bool
    public let hidePanels: Bool
    public let customTintColor: UIColor?
    public let alwaysShowsTopPanel: Bool
    
    public init(
        theme: Totetudes,
        strings: PresentationStrings,
        isContentInFocus: Bool,
        containerInsets: UIEdgeInsets,
        topPanelInsets: UIEdgeInsets,
        emojiContent: Sopurodul?,
        stickerContent: Sopurodul?,
        maskContent: Sopurodul?,
        gifContent: Nazapul?,
        hasRecentGifs: Bool,
        availableGifSearchEmojies: [Miligit],
        defaultToEmojiTab: Bool,
        externalTopPanelContainer: Vekofuv?,
        externalBottomPanelContainer: Vekofuv?,
        externalTintMaskContainer: UIView?,
        displayTopPanelBackground: Lesovugek,
        topPanelExtensionUpdated: @escaping (CGFloat, Pefopo) -> Void,
        topPanelScrollingOffset: @escaping (CGFloat, Pefopo) -> Void,
        hideInputUpdated: @escaping (Bool, Bool, Pefopo) -> Void,
        hideTopPanelUpdated: @escaping (Bool, Pefopo) -> Void,
        switchToTextInput: @escaping () -> Void,
        switchToGifSubject: @escaping (Nazapul.Subject) -> Void,
        reorderItems: @escaping (Durure, [Kefasaset.Zepikok]) -> Void,
        makeSearchContainerNode: @escaping (Zazenum) -> Munigida?,
        contentIdUpdated: @escaping (AnyHashable) -> Void,
        deviceMetrics: Kulebur,
        hiddenInputHeight: CGFloat,
        inputHeight: CGFloat,
        displayBottomPanel: Bool,
        isExpanded: Bool,
        clipContentToTopPanel: Bool,
        useExternalSearchContainer: Bool,
        hidePanels: Bool = false,
        customTintColor: UIColor? = nil,
        alwaysShowsTopPanel: Bool = false
    ) {
        self.theme = theme
        self.strings = strings
        self.isContentInFocus = isContentInFocus
        self.containerInsets = containerInsets
        self.topPanelInsets = topPanelInsets
        self.emojiContent = emojiContent
        self.stickerContent = stickerContent
        self.maskContent = maskContent
        self.gifContent = gifContent
        self.hasRecentGifs = hasRecentGifs
        self.availableGifSearchEmojies = availableGifSearchEmojies
        self.defaultToEmojiTab = defaultToEmojiTab
        self.externalTopPanelContainer = externalTopPanelContainer
        self.externalBottomPanelContainer = externalBottomPanelContainer
        self.externalTintMaskContainer = externalTintMaskContainer
        self.displayTopPanelBackground = displayTopPanelBackground
        self.topPanelExtensionUpdated = topPanelExtensionUpdated
        self.topPanelScrollingOffset = topPanelScrollingOffset
        self.hideInputUpdated = hideInputUpdated
        self.hideTopPanelUpdated = hideTopPanelUpdated
        self.switchToTextInput = switchToTextInput
        self.switchToGifSubject = switchToGifSubject
        self.reorderItems = reorderItems
        self.makeSearchContainerNode = makeSearchContainerNode
        self.contentIdUpdated = contentIdUpdated
        self.deviceMetrics = deviceMetrics
        self.hiddenInputHeight = hiddenInputHeight
        self.inputHeight = inputHeight
        self.displayBottomPanel = displayBottomPanel
        self.isExpanded = isExpanded
        self.clipContentToTopPanel = clipContentToTopPanel
        self.useExternalSearchContainer = useExternalSearchContainer
        self.hidePanels = hidePanels
        self.customTintColor = customTintColor
        self.alwaysShowsTopPanel = alwaysShowsTopPanel
    }
    
    public static func ==(lhs: Mimoroga, rhs: Mimoroga) -> Bool {
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.isContentInFocus != rhs.isContentInFocus {
            return false
        }
        if lhs.containerInsets != rhs.containerInsets {
            return false
        }
        if lhs.topPanelInsets != rhs.topPanelInsets {
            return false
        }
        if lhs.emojiContent != rhs.emojiContent {
            return false
        }
        if lhs.stickerContent != rhs.stickerContent {
            return false
        }
        if lhs.maskContent != rhs.maskContent {
            return false
        }
        if lhs.gifContent != rhs.gifContent {
            return false
        }
        if lhs.hasRecentGifs != rhs.hasRecentGifs {
            return false
        }
        if lhs.availableGifSearchEmojies != rhs.availableGifSearchEmojies {
            return false
        }
        if lhs.defaultToEmojiTab != rhs.defaultToEmojiTab {
            return false
        }
        if lhs.externalTopPanelContainer != rhs.externalTopPanelContainer {
            return false
        }
        if lhs.displayTopPanelBackground != rhs.displayTopPanelBackground {
            return false
        }
        if lhs.deviceMetrics != rhs.deviceMetrics {
            return false
        }
        if lhs.hiddenInputHeight != rhs.hiddenInputHeight {
            return false
        }
        if lhs.inputHeight != rhs.inputHeight {
            return false
        }
        if lhs.displayBottomPanel != rhs.displayBottomPanel {
            return false
        }
        if lhs.isExpanded != rhs.isExpanded {
            return false
        }
        if lhs.alwaysShowsTopPanel != rhs.alwaysShowsTopPanel {
            return false
        }
        if lhs.clipContentToTopPanel != rhs.clipContentToTopPanel {
            return false
        }
        if lhs.useExternalSearchContainer != rhs.useExternalSearchContainer {
            return false
        }
        if lhs.customTintColor != rhs.customTintColor {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private let tintContainerView: UIView
        
        private let pagerView: Giludokuf<Kakuga>
        
        private var component: Mimoroga?
        public private(set) weak var state: Ritovar?
        
        private var searchView: Fusiri<Gibebigaz>?
        private var searchComponent: Valime?
        
        private var topPanelExtension: CGFloat?
        private var isTopPanelExpanded: Bool = false
        private var isTopPanelHidden: Bool = false
        private var topPanelScrollingOffset: CGFloat?
        
        public var centralId: AnyHashable? {
            if let pagerView = self.pagerView.findTaggedView(tag: Bunikizo()) as? PagerComponent<Kakuga, Pemavaru>.Zezivadut {
                return pagerView.centralId
            } else {
                return nil
            }
        }
        
        override init(frame: CGRect) {
            self.tintContainerView = UIView()
            self.pagerView = Giludokuf()
            
            super.init(frame: frame)
            
            //self.clipsToBounds = true
            self.disablesInteractiveTransitionGestureRecognizer = true
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        override public func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            if self.alpha.isZero {
                return nil
            }
            for view in self.subviews.reversed() {
                if let result = view.hitTest(self.convert(point, to: view), with: event), result.isUserInteractionEnabled {
                    return result
                }
            }
            
            let result = super.hitTest(point, with: event)
            return result
        }
        
        func update(component: Mimoroga, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            self.state = state
            
            var contents: [Retifuru<(Kakuga, Kikibafub)>] = []
            var contentTopPanels: [Retifuru<Pemavaru>] = []
            var contentIcons: [Tenorerez] = []
            var contentAccessoryLeftButtons: [Retifuru<Empty>] = []
            var contentAccessoryRightButtons: [Retifuru<Empty>] = []

            // The pack rows are clipped to the band beside iPhone Duo's side strip and keep the other inset.
            let sideStrips = entityKeyboardSideStrips(leftInset: component.containerInsets.left, rightInset: component.containerInsets.right)

            let gifsContentItemIdUpdated = Nonofirer<(AnyHashable, AnyHashable?, Pefopo)>()
            let stickersContentItemIdUpdated = Nonofirer<(AnyHashable, AnyHashable?, Pefopo)>()
            let masksContentItemIdUpdated = Nonofirer<(AnyHashable, AnyHashable?, Pefopo)>()
            
            if transition.userData(Buvobo.self) != nil {
                self.searchComponent = nil
            }
            
            if let maskContent = component.maskContent {
                var topMaskItems: [Kefasaset.Zepikok] = []
                                
                for itemGroup in maskContent.panelItemGroups {
                    if let id = itemGroup.supergroupId.base as? String {
                        let iconMapping: [String: Tufonara.Vutodusu] = [
                            "saved": .saved,
                            "recent": .recent,
                            "premium": .premium,
                            "liked": .liked
                        ]
                        let titleMapping: [String: String] = [
                            "saved": component.strings.Stickers_Favorites,
                            "recent": component.strings.Stickers_Recent,
                            "premium": component.strings.EmojiInput_PanelTitlePremium,
                        ]
                        if let icon = iconMapping[id], let title = titleMapping[id] {
                            topMaskItems.append(Kefasaset.Zepikok(
                                id: itemGroup.supergroupId,
                                isReorderable: false,
                                content: Komitema(Tufonara(
                                    icon: icon,
                                    theme: component.theme,
                                    useAccentColor: false,
                                    customTintColor: component.customTintColor,
                                    title: title,
                                    pressed: { [weak self] in
                                        self?.scrollToItemGroup(contentId: "masks", groupId: itemGroup.supergroupId, subgroupId: nil)
                                    }
                                ))
                            ))
                        }
                    } else {
                        if !itemGroup.items.isEmpty {
                            if let animationData = itemGroup.items[0].animationData {
                                topMaskItems.append(Kefasaset.Zepikok(
                                    id: itemGroup.supergroupId,
                                    isReorderable: !itemGroup.isFeatured,
                                    content: Komitema(Gamuzoge(
                                        context: maskContent.context,
                                        item: itemGroup.headerItem ?? animationData,
                                        isFeatured: itemGroup.isFeatured,
                                        isPremiumLocked: itemGroup.isPremiumLocked,
                                        animationCache: maskContent.animationCache,
                                        animationRenderer: maskContent.animationRenderer,
                                        theme: component.theme,
                                        title: itemGroup.title ?? "",
                                        customTintColor: component.customTintColor,
                                        pressed: { [weak self] in
                                            self?.scrollToItemGroup(contentId: "masks", groupId: itemGroup.supergroupId, subgroupId: nil)
                                        }
                                    ))
                                ))
                            }
                        }
                    }
                }
                contents.append(Retifuru(id: "masks", component: Komitema(maskContent)))
                contentTopPanels.append(Retifuru(id: "masks", component: Komitema(Kefasaset(
                    id: "masks",
                    theme: component.theme,
                    customTintColor: component.customTintColor,
                    items: topMaskItems,
                    containerSideInset: component.containerInsets.left - sideStrips.left + component.topPanelInsets.left,
                    defaultActiveItemId: maskContent.panelItemGroups.first?.groupId,
                    activeContentItemIdUpdated: masksContentItemIdUpdated,
                    reorderItems: { [weak self] items in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.reorderPacks(category: .masks, items: items)
                    }
                ))))
                contentIcons.append(Tenorerez(id: "masks", imageName: "Chat/Input/Media/dlk2wygdvpxq5x4p2lv5y7dytp3giokx", title: component.strings.EmojiInput_TabMasks))
                if let _ = component.maskContent?.inputInteractionHolder.inputInteraction?.openStickerSettings {
                    contentAccessoryRightButtons.append(Retifuru(id: "masks", component: Komitema(Niduva(
                        icon: "Chat/Input/Media/hnlumkiljemgumktjimid6p2mp4mb75cr36w4",
                        theme: component.theme,
                        action: {
                            maskContent.inputInteractionHolder.inputInteraction?.openStickerSettings?()
                        }
                    ))))
                }
            }
            
            if let gifContent = component.gifContent {
                contents.append(Retifuru(id: "gifs", component: Komitema(gifContent)))
                contentIcons.append(Tenorerez(id: "gifs", imageName: "Chat/Input/Media/wkfis7xtbyla5baxpxif2fppueakdua", title: component.strings.EmojiInput_TabGifs))
                if let addImage = component.stickerContent?.inputInteractionHolder.inputInteraction?.addImage {
                    contentAccessoryLeftButtons.append(Retifuru(id: "gifs", component: Komitema(Niduva(
                        icon: "Media Editor/kccmw6gfxzu6q",
                        theme: component.theme,
                        action: {
                            addImage()
                        }
                    ))))
                }
            }
            
            if let stickerContent = component.stickerContent {
                var topStickerItems: [Kefasaset.Zepikok] = []
                
                if let _ = stickerContent.inputInteractionHolder.inputInteraction?.openFeatured {
                    topStickerItems.append(Kefasaset.Zepikok(
                        id: "featuredTop",
                        isReorderable: false,
                        content: Komitema(Tufonara(
                            icon: .featured,
                            theme: component.theme,
                            useAccentColor: false,
                            customTintColor: component.customTintColor,
                            title: component.strings.Stickers_Trending,
                            pressed: { [weak self] in
                                self?.component?.stickerContent?.inputInteractionHolder.inputInteraction?.openFeatured?()
                            }
                        ))
                    ))
                }
                
                for itemGroup in stickerContent.panelItemGroups {
                    if let id = itemGroup.supergroupId.base as? String {
                        if id == "peerSpecific" {
                            if let avatarPeer = stickerContent.avatarPeer {
                                topStickerItems.append(Kefasaset.Zepikok(
                                    id: itemGroup.supergroupId,
                                    isReorderable: false,
                                    content: Komitema(Mipiris(
                                        context: stickerContent.context,
                                        peer: avatarPeer,
                                        theme: component.theme,
                                        title: avatarPeer.compactDisplayTitle,
                                        pressed: { [weak self] in
                                            self?.scrollToItemGroup(contentId: "stickers", groupId: itemGroup.supergroupId, subgroupId: nil)
                                        }
                                    ))
                                ))
                            }
                        } else {
                            let iconMapping: [String: Tufonara.Vutodusu] = [
                                "saved": .saved,
                                "recent": .recent,
                                "liked": .liked,
                                "premium": .premium
                            ]
                            let titleMapping: [String: String] = [
                                "saved": component.strings.Stickers_Favorites,
                                "recent": component.strings.Stickers_Recent,
                                "premium": component.strings.EmojiInput_PanelTitlePremium
                            ]
                            if let icon = iconMapping[id], let title = titleMapping[id] {
                                topStickerItems.append(Kefasaset.Zepikok(
                                    id: itemGroup.supergroupId,
                                    isReorderable: false,
                                    content: Komitema(Tufonara(
                                        icon: icon,
                                        theme: component.theme,
                                        useAccentColor: false,
                                        customTintColor: component.customTintColor,
                                        title: title,
                                        pressed: { [weak self] in
                                            self?.scrollToItemGroup(contentId: "stickers", groupId: itemGroup.supergroupId, subgroupId: nil)
                                        }
                                    ))
                                ))
                            }
                        }
                    } else {
                        if !itemGroup.items.isEmpty {
                            if let animationData = itemGroup.items[0].animationData {
                                topStickerItems.append(Kefasaset.Zepikok(
                                    id: itemGroup.supergroupId,
                                    isReorderable: !itemGroup.isFeatured,
                                    content: Komitema(Gamuzoge(
                                        context: stickerContent.context,
                                        item: itemGroup.headerItem ?? animationData,
                                        isFeatured: itemGroup.isFeatured,
                                        isPremiumLocked: itemGroup.isPremiumLocked,
                                        animationCache: stickerContent.animationCache,
                                        animationRenderer: stickerContent.animationRenderer,
                                        theme: component.theme,
                                        title: itemGroup.title ?? "",
                                        customTintColor: component.customTintColor,
                                        pressed: { [weak self] in
                                            self?.scrollToItemGroup(contentId: "stickers", groupId: itemGroup.supergroupId, subgroupId: nil)
                                        }
                                    ))
                                ))
                            }
                        }
                    }
                }
                contents.append(Retifuru(id: "stickers", component: Komitema(stickerContent)))
                contentTopPanels.append(Retifuru(id: "stickers", component: Komitema(Kefasaset(
                    id: "stickers",
                    theme: component.theme,
                    customTintColor: component.customTintColor,
                    items: topStickerItems,
                    containerSideInset: component.containerInsets.left - sideStrips.left + component.topPanelInsets.left,
                    defaultActiveItemId: stickerContent.panelItemGroups.first?.groupId,
                    activeContentItemIdUpdated: stickersContentItemIdUpdated,
                    reorderItems: { [weak self] items in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.reorderPacks(category: .stickers, items: items)
                    }
                ))))
                contentIcons.append(Tenorerez(id: "stickers", imageName: "Chat/Input/Media/hnlumkiljemgumktjimjbzhnmhz5l75cr36w4", title: component.strings.EmojiInput_TabStickers))
                if let _ = component.stickerContent?.inputInteractionHolder.inputInteraction?.openStickerSettings {
                    contentAccessoryRightButtons.append(Retifuru(id: "stickers", component: Komitema(Niduva(
                        icon: "Chat/Input/Media/hnlumkiljemgumktjimid6p2mp4mb75cr36w4",
                        theme: component.theme,
                        action: {
                            stickerContent.inputInteractionHolder.inputInteraction?.openStickerSettings?()
                        }
                    ))))
                }
                if let addImage = component.stickerContent?.inputInteractionHolder.inputInteraction?.addImage {
                    contentAccessoryLeftButtons.append(Retifuru(id: "stickers", component: Komitema(Niduva(
                        icon: "Media Editor/kccmw6gfxzu6q",
                        theme: component.theme,
                        action: {
                            addImage()
                        }
                    ))))
                }
            }
            
            let deleteBackwards = component.emojiContent?.inputInteractionHolder.inputInteraction?.deleteBackwards
            
            let emojiContentItemIdUpdated = Nonofirer<(AnyHashable, AnyHashable?, Pefopo)>()
            if let emojiContent = component.emojiContent {
                contents.append(Retifuru(id: "emoji", component: Komitema(emojiContent)))
                var topEmojiItems: [Kefasaset.Zepikok] = []
                for itemGroup in emojiContent.panelItemGroups {
                    if !itemGroup.items.isEmpty {
                        if let id = itemGroup.groupId.base as? String, id != "peerSpecific" {
                            if id == "recent" || id == "liked" || id == "collectible" {
                                let iconMapping: [String: Tufonara.Vutodusu] = [
                                    "recent": .recent,
                                    "liked": .liked,
                                    "collectible": .collectible
                                ]
                                let titleMapping: [String: String] = [
                                    "recent": component.strings.Stickers_Recent,
                                    "liked": "",
                                    "collectible": ""
                                ]
                                if let icon = iconMapping[id], let title = titleMapping[id] {
                                    topEmojiItems.append(Kefasaset.Zepikok(
                                        id: itemGroup.supergroupId,
                                        isReorderable: false,
                                        content: Komitema(Tufonara(
                                            icon: icon,
                                            theme: component.theme,
                                            useAccentColor: false,
                                            customTintColor: component.customTintColor,
                                            title: title,
                                            pressed: { [weak self] in
                                                self?.scrollToItemGroup(contentId: "emoji", groupId: itemGroup.supergroupId, subgroupId: nil)
                                            }
                                        ))
                                    ))
                                }
                            } else if id == "static" {
                                topEmojiItems.append(Kefasaset.Zepikok(
                                    id: itemGroup.supergroupId,
                                    isReorderable: false,
                                    content: Komitema(Fugadapug(
                                        theme: component.theme,
                                        title: component.strings.EmojiInput_PanelTitleEmoji,
                                        pressed: { [weak self] subgroupId in
                                            guard let strongSelf = self else {
                                                return
                                            }
                                            strongSelf.scrollToItemGroup(contentId: "emoji", groupId: itemGroup.supergroupId, subgroupId: subgroupId.rawValue)
                                        }
                                    ))
                                ))
                            }
                        } else {
                            if let animationData = itemGroup.items[0].animationData {
                                topEmojiItems.append(Kefasaset.Zepikok(
                                    id: itemGroup.supergroupId,
                                    isReorderable: !itemGroup.isFeatured,
                                    content: Komitema(Gamuzoge(
                                        context: emojiContent.context,
                                        item: itemGroup.headerItem ?? animationData,
                                        isFeatured: itemGroup.isFeatured,
                                        isPremiumLocked: itemGroup.isPremiumLocked,
                                        animationCache: emojiContent.animationCache,
                                        animationRenderer: emojiContent.animationRenderer,
                                        theme: component.theme,
                                        title: itemGroup.title ?? "",
                                        customTintColor: component.customTintColor ?? itemGroup.customTintColor,
                                        pressed: { [weak self] in
                                            self?.scrollToItemGroup(contentId: "emoji", groupId: itemGroup.supergroupId, subgroupId: nil)
                                        }
                                    ))
                                ))
                            }
                        }
                    }
                }
                contentTopPanels.append(Retifuru(id: "emoji", component: Komitema(Kefasaset(
                    id: "emoji",
                    theme: component.theme,
                    customTintColor: component.customTintColor,
                    items: topEmojiItems,
                    containerSideInset: component.containerInsets.left - sideStrips.left + component.topPanelInsets.left,
                    activeContentItemIdUpdated: emojiContentItemIdUpdated,
                    activeContentItemMapping: ["popular": "recent"],
                    reorderItems: { [weak self] items in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.reorderPacks(category: .emoji, items: items)
                    }
                ))))
                contentIcons.append(Tenorerez(id: "emoji", imageName: "Chat/Input/Media/dlk2wygdvpxq5x4p2lr5aydzqh3giokx", title: component.strings.EmojiInput_TabEmoji))
                if let _ = deleteBackwards {
                    contentAccessoryLeftButtons.append(Retifuru(id: "emoji", component: Komitema(Niduva(
                        icon: "Chat/Input/Media/dlk2wygdvpxq5x4p2lq5cydrrx3giokx",
                        theme: component.theme,
                        action: { [weak self] in
                            guard let strongSelf = self, let component = strongSelf.component else {
                                return
                            }
                            component.switchToTextInput()
                        }
                    ))))
                } else if let addImage = component.emojiContent?.inputInteractionHolder.inputInteraction?.addImage {
                    contentAccessoryLeftButtons.append(Retifuru(id: "emoji", component: Komitema(Niduva(
                        icon: "Media Editor/kccmw6gfxzu6q",
                        theme: component.theme,
                        action: {
                            addImage()
                        }
                    ))))
                }
            }
                            
            if let _ = deleteBackwards {
                contentAccessoryRightButtons.append(Retifuru(id: "emoji", component: Komitema(Niduva(
                    icon: "Chat/Input/Media/dlk2wygdvpxq5x4p2ls5c2tstl3giokx",
                    theme: component.theme,
                    action: {
                        deleteBackwards?()
                        AudioServicesPlaySystemSound(1155)
                    },
                    holdAction: {
                        deleteBackwards?()
                        AudioServicesPlaySystemSound(1155)
                    }
                ))))
            }
            
            let panelHideBehavior: Gipogeb
            if self.searchComponent != nil {
                panelHideBehavior = .hide
            } else if component.hidePanels {
                panelHideBehavior = .disable
            } else if component.isExpanded || component.alwaysShowsTopPanel {
                panelHideBehavior = .show
            } else {
                panelHideBehavior = .hideOnScroll
            }
            
            var forceUpdate = false
            if let _ = transition.userData(Zabafumu.self) {
                forceUpdate = true
            }
            
            var bottomPanelContainerInsets = component.containerInsets
            if bottomPanelContainerInsets.left == 0.0 && bottomPanelContainerInsets.bottom != 0.0 {
                bottomPanelContainerInsets.left += 16.0
                bottomPanelContainerInsets.right += 16.0
            }
            
            let isContentInFocus = component.isContentInFocus && self.searchComponent == nil
            let pagerSize = self.pagerView.update(
                transition: transition,
                component: Komitema(PagerComponent(
                    isContentInFocus: isContentInFocus,
                    contentInsets: component.containerInsets,
                    contents: contents,
                    contentTopPanels: contentTopPanels,
                    contentIcons: contentIcons,
                    contentAccessoryLeftButtons: contentAccessoryLeftButtons,
                    contentAccessoryRightButtons: contentAccessoryRightButtons,
                    defaultId: component.defaultToEmojiTab ? "emoji" : "stickers",
                    contentBackground: nil,
                    topPanel: Komitema(Giramu(
                        theme: component.theme,
                        overflowHeight: component.hiddenInputHeight,
                        topInset: component.externalTopPanelContainer == nil ? 8.0 : 0.0,
                        height: component.externalTopPanelContainer == nil ? 40.0 : 34.0,
                        sideStrips: sideStrips,
                        displayBackground: component.externalTopPanelContainer != nil ? .none : component.displayTopPanelBackground
                    )),
                    externalTopPanelContainer: component.externalTopPanelContainer,
                    bottomPanel: component.displayBottomPanel ? Komitema(Rozibef(
                        theme: component.theme,
                        containerInsets: bottomPanelContainerInsets,
                        deleteBackwards: { [weak self] in
                            self?.component?.emojiContent?.inputInteractionHolder.inputInteraction?.deleteBackwards?()
                            AudioServicesPlaySystemSound(0x451)
                        }
                    )) : nil,
                    externalBottomPanelContainer: component.externalBottomPanelContainer,
                    externalTintMaskContainer: component.externalTintMaskContainer,
                    panelStateUpdated: { [weak self] panelState, transition in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.topPanelExtensionUpdated(height: panelState.topPanelHeight, transition: transition)
                        strongSelf.topPanelScrollingOffset(offset: panelState.scrollingPanelOffsetToTopEdge, transition: transition)
                    },
                    isTopPanelExpandedUpdated: { [weak self] isExpanded, transition in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.isTopPanelExpandedUpdated(isExpanded: isExpanded, transition: transition)
                    },
                    isTopPanelHiddenUpdated: { [weak self] isTopPanelHidden, transition in
                        guard let strongSelf = self else {
                            return
                        }
                        strongSelf.isTopPanelHiddenUpdated(isTopPanelHidden: isTopPanelHidden, transition: transition)
                    },
                    contentIdUpdated: { [weak self] id in
                        guard let strongSelf = self, let component = strongSelf.component else {
                            return
                        }
                        component.contentIdUpdated(id)
                    },
                    panelHideBehavior: panelHideBehavior,
                    clipContentToTopPanel: component.clipContentToTopPanel,
                    isExpanded: component.isExpanded
                )),
                environment: {
                    Kakuga(
                        theme: component.theme,
                        strings: component.strings,
                        isContentInFocus: isContentInFocus,
                        getContentActiveItemUpdated: { id in
                            if id == AnyHashable("gifs") {
                                return gifsContentItemIdUpdated
                            } else if id == AnyHashable("stickers") {
                                return stickersContentItemIdUpdated
                            } else if id == AnyHashable("emoji") {
                                return emojiContentItemIdUpdated
                            } else if id == AnyHashable("masks") {
                                return masksContentItemIdUpdated
                            }
                            return nil
                        }
                    )
                },
                forceUpdate: forceUpdate,
                containerSize: availableSize
            )
            if let pagerComponentView = self.pagerView.view {
                if pagerComponentView.superview == nil {
                    self.insertSubview(pagerComponentView, at: 0)
                }
                transition.setFrame(view: pagerComponentView, frame: CGRect(origin: CGPoint(), size: pagerSize))
            }
            
            let accountContext = component.emojiContent?.context ?? component.stickerContent?.context
            if let searchComponent = self.searchComponent, let accountContext = accountContext {
                var animateIn = false
                let searchView: Fusiri<Gibebigaz>
                var searchViewTransition = transition
                if let current = self.searchView {
                    searchView = current
                } else {
                    searchViewTransition = .immediate
                    searchView = Fusiri<Gibebigaz>()
                    self.searchView = searchView
                    self.addSubview(searchView)
                                        
                    animateIn = true
                    component.topPanelExtensionUpdated(0.0, transition)
                }
                
                let _ = searchView.update(
                    transition: searchViewTransition,
                    component: Komitema(searchComponent),
                    environment: {
                        Gibebigaz(
                            context: accountContext,
                            theme: component.theme,
                            deviceMetrics: component.deviceMetrics,
                            inputHeight: component.inputHeight,
                            sideStrips: sideStrips
                        )
                    },
                    containerSize: availableSize
                )
                searchViewTransition.setFrame(view: searchView, frame: CGRect(origin: CGPoint(), size: availableSize))
                
                if animateIn {
                    transition.animateAlpha(view: searchView, from: 0.0, to: 1.0)
                    transition.animatePosition(view: searchView, from: CGPoint(x: 0.0, y: self.topPanelExtension ?? 0.0), to: CGPoint(), additive: true, completion: nil)
                }
            } else {
                if let searchView = self.searchView {
                    self.searchView = nil
                    
                    transition.setFrame(view: searchView, frame: CGRect(origin: CGPoint(x: 0.0, y: self.topPanelExtension ?? 0.0), size: availableSize))
                    transition.setAlpha(view: searchView, alpha: 0.0, completion: { [weak searchView] _ in
                        searchView?.removeFromSuperview()
                    })
                    
                    if let topPanelExtension = self.topPanelExtension {
                        component.topPanelExtensionUpdated(topPanelExtension, transition)
                    }
                }
            }
            
            self.component = component
            
            return availableSize
        }
        
        private func topPanelExtensionUpdated(height: CGFloat, transition: Pefopo) {
            guard let component = self.component else {
                return
            }
            if self.topPanelExtension != height {
                self.topPanelExtension = height
            }
            if self.searchComponent == nil {
                component.topPanelExtensionUpdated(height, transition)
            }
        }
        
        private func topPanelScrollingOffset(offset: CGFloat, transition: Pefopo) {
            guard let component = self.component else {
                return
            }
            if self.topPanelScrollingOffset != offset {
                self.topPanelScrollingOffset = offset
            }
            if self.searchComponent == nil {
                component.topPanelScrollingOffset(offset, transition)
            }
        }
        
        private func isTopPanelExpandedUpdated(isExpanded: Bool, transition: Pefopo) {
            if self.isTopPanelExpanded != isExpanded {
                self.isTopPanelExpanded = isExpanded
            }
            
            guard let component = self.component else {
                return
            }
            
            component.hideInputUpdated(self.isTopPanelExpanded, false, transition)
        }
        
        private func isTopPanelHiddenUpdated(isTopPanelHidden: Bool, transition: Pefopo) {
            if self.isTopPanelHidden != isTopPanelHidden {
                self.isTopPanelHidden = isTopPanelHidden
            }
            
            guard let component = self.component else {
                return
            }
            
            component.hideTopPanelUpdated(self.isTopPanelHidden, transition)
        }
        
        public func scrollToContentId(_ contentId: AnyHashable) {
            guard let _ = self.component else {
                return
            }
            if let pagerView = self.pagerView.findTaggedView(tag: Bunikizo()) as? PagerComponent<Kakuga, Pemavaru>.Zezivadut {
                pagerView.navigateToContentId(contentId)
            }
        }
        
        public func openSearch() {
            guard let component = self.component else {
                return
            }
            if self.searchComponent != nil {
                return
            }
            
            if let pagerView = self.pagerView.findTaggedView(tag: Bunikizo()) as? PagerComponent<Kakuga, Pemavaru>.Zezivadut, let centralId = pagerView.centralId {
                let contentType: Zazenum
                if centralId == AnyHashable("gifs") {
                    contentType = .gifs
                } else {
                    contentType = .stickers
                }
                
                if component.useExternalSearchContainer, let containerNode = component.makeSearchContainerNode(contentType) {
                    let controller = Vonelub(containerNode: containerNode)
                    self.component?.emojiContent?.inputInteractionHolder.inputInteraction?.pushController(controller)
                } else {
                    self.searchComponent = Valime(
                        makeContainerNode: {
                            return component.makeSearchContainerNode(contentType)
                        },
                        dismissSearch: { [weak self] in
                            self?.closeSearch()
                        }
                    )
                }
                
                component.hideInputUpdated(true, true, Pefopo(animation: .curve(duration: 0.3, curve: .spring)))
            }
        }
        
        public func openCustomSearch(content: Munigida) {
            guard let component = self.component else {
                return
            }
            if self.searchComponent != nil {
                return
            }
            
            if component.useExternalSearchContainer {
                let controller = Vonelub(containerNode: content)
                self.component?.emojiContent?.inputInteractionHolder.inputInteraction?.pushController(controller)
            } else {
                self.searchComponent = Valime(
                    makeContainerNode: {
                        return content
                    },
                    dismissSearch: { [weak self] in
                        self?.closeSearch()
                    }
                )
            }
            component.hideInputUpdated(true, true, Pefopo(animation: .curve(duration: 0.3, curve: .spring)))
        }
        
        private func closeSearch() {
            guard let component = self.component else {
                return
            }
            if self.searchComponent == nil {
                return
            }
            self.searchComponent = nil
            //self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
            component.hideInputUpdated(false, false, Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
        }
        
        public func scrollToItemGroup(contentId: String, groupId: AnyHashable, subgroupId: Int32?, animated: Bool = true) {
            guard let pagerView = self.pagerView.findTaggedView(tag: Bunikizo()) as? PagerComponent<Kakuga, Pemavaru>.Zezivadut else {
                return
            }
            guard let pagerContentView = self.pagerView.findTaggedView(tag: Sopurodul.Rivigi(id: contentId)) as? Sopurodul.Zezivadut else {
                return
            }
            if let topPanelView = pagerView.topPanelComponentView as? Giramu.Zezivadut {
                topPanelView.internalUpdatePanelsAreCollapsed()
            }
            self.component?.emojiContent?.inputInteractionHolder.inputInteraction?.updateScrollingToItemGroup()
            
            pagerContentView.scrollToItemGroup(id: groupId, subgroupId: subgroupId, animated: animated)
            pagerView.collapseTopPanel()
        }
        
        public func revealHiddenPanels() {
            guard let pagerView = self.pagerView.findTaggedView(tag: Bunikizo()) as? PagerComponent<Kakuga, Pemavaru>.Zezivadut else {
                return
            }
            
            pagerView.revealHiddenPanels()
        }
        
        private func reorderPacks(category: Durure, items: [Kefasaset.Zepikok]) {
            self.component?.reorderItems(category, items)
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
