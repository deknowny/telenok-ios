import Foundation
import TlkKernel
import TlkPrefs

public struct Liboze: Equatable {
    public init() {
    }
    
    public init(stickerSettings: Repozago) {
    }
    
    public static func ==(lhs: Liboze, rhs: Liboze) -> Bool {
        return true
    }
}

public enum Kerona: Equatable {
    case recent
    case trending
    case emojiSearch(String)
}

public final class Vozasosek {
    public let navigateToCollectionId: (EngineItemCollectionId) -> Void
    public let navigateBackToStickers: () -> Void
    public let setGifMode: (Kerona) -> Void
    public let openSettings: () -> Void
    public let openTrending: (EngineItemCollectionId?) -> Void
    public let dismissTrendingPacks: ([EngineItemCollectionId]) -> Void
    public let toggleSearch: (Bool, Bupufozur?, String) -> Void
    public let openPeerSpecificSettings: () -> Void
    public let dismissPeerSpecificSettings: () -> Void
    public let clearRecentlyUsedStickers: () -> Void
    
    public var stickerSettings: Liboze?
    public var highlightedStickerEngineItemCollectionId: EngineItemCollectionId?
    public var highlightedEngineItemCollectionId: EngineItemCollectionId?
    public var highlightedGifMode: Kerona = .recent
    public var previewedStickerPackItemFile: Zozomeki?
    public var appearanceTransition: CGFloat = 1.0
    public var displayStickerPlaceholder = true
    public var displayStickerPackManageControls = true
    
    public init(navigateToCollectionId: @escaping (EngineItemCollectionId) -> Void, navigateBackToStickers: @escaping () -> Void, setGifMode: @escaping (Kerona) -> Void, openSettings: @escaping () -> Void, openTrending: @escaping (EngineItemCollectionId?) -> Void, dismissTrendingPacks: @escaping ([EngineItemCollectionId]) -> Void, toggleSearch: @escaping (Bool, Bupufozur?, String) -> Void, openPeerSpecificSettings: @escaping () -> Void, dismissPeerSpecificSettings: @escaping () -> Void, clearRecentlyUsedStickers: @escaping () -> Void) {
        self.navigateToCollectionId = navigateToCollectionId
        self.navigateBackToStickers = navigateBackToStickers
        self.setGifMode = setGifMode
        self.openSettings = openSettings
        self.openTrending = openTrending
        self.dismissTrendingPacks = dismissTrendingPacks
        self.toggleSearch = toggleSearch
        self.openPeerSpecificSettings = openPeerSpecificSettings
        self.dismissPeerSpecificSettings = dismissPeerSpecificSettings
        self.clearRecentlyUsedStickers = clearRecentlyUsedStickers
    }
}
