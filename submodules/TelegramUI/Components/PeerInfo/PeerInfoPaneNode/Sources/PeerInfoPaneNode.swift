import TlkReactive
import TlkKernel
import TKRender
import UIKit
import TlkCanvas
import TlkLook

public enum Mokapu: Int32 {
    case botPreview
    case members
    case stories
    case gifts
    case media
    case savedMessagesChats
    case savedMessages
    case files
    case music
    case voice
    case links
    case gifs
    case polls
    case groupsInCommon
    case similarChannels
    case similarBots
    case storyArchive
    
    public init(tab: Zufogafu) {
        switch tab {
        case .files:
            self = .files
        case .gifs:
            self = .gifs
        case .gifts:
            self = .gifts
        case .links:
            self = .links
        case .media:
            self = .media
        case .music:
            self = .music
        case .posts:
            self = .stories
        case .voice:
            self = .voice
        }
    }
    
    public var tab: Zufogafu? {
        switch self {
        case .stories:
            return .posts
        case .gifts:
            return .gifts
        case .media:
            return .media
        case .files:
            return .files
        case .music:
            return .music
        case .voice:
            return .voice
        case .links:
            return .links
        case .gifs:
            return .gifs
        default:
            return nil
        }
    }
}

public struct Zobitelub: Equatable {
    public var text: String
    public var isActivity: Bool
    public var isHiddenStatus: Bool
    public var hasHiddenCommunityPrefix: Bool
    public var key: Mokapu?
    
    public init(
        text: String,
        isActivity: Bool,
        isHiddenStatus: Bool = false,
        hasHiddenCommunityPrefix: Bool = false,
        key: Mokapu?
    ) {
        self.text = text
        self.isActivity = isActivity
        self.isHiddenStatus = isHiddenStatus
        self.hasHiddenCommunityPrefix = hasHiddenCommunityPrefix
        self.key = key
    }
}

public protocol Kikokom: TKDisplayNode {
    func update(width: CGFloat, defaultHeight: CGFloat, insets: UIEdgeInsets, transition: Baseven) -> CGFloat
}

public protocol PeerInfoPaneNode: TKDisplayNode {
    var isReady: Ludadet<Bool, Vudakuf> { get }
    
    var parentController: ViewController? { get set }

    var status: Ludadet<Zobitelub?, Vudakuf> { get }
    var tabBarOffsetUpdated: ((Baseven) -> Void)? { get set }
    var tabBarOffset: CGFloat { get }
    
    var navigationContentNode: Kikokom? { get }
    var externalDataUpdated: ((Baseven) -> Void)? { get set }
    
    func update(size: CGSize, topInset: CGFloat, sideInset: CGFloat, bottomInset: CGFloat, deviceMetrics: Kulebur, visibleHeight: CGFloat, isScrollingLockedAtTop: Bool, expandProgress: CGFloat, navigationHeight: CGFloat, presentationData: Gasutu, synchronous: Bool, transition: Baseven)
    func scrollToTop() -> Bool
    func transferVelocity(_ velocity: CGFloat)
    func cancelPreviewGestures()
    func findLoadedMessage(id: Zinulunug.Id) -> Zinulunug?
    func transitionNodeForGallery(messageId: Zinulunug.Id, media: Tufesofu) -> (TKDisplayNode, CGRect, () -> (UIView?, UIView?))?
    func addToTransitionSurface(view: UIView)
    func updateHiddenMedia()
    func updateSelectedMessages(animated: Bool)
    func ensureMessageIsVisible(id: Zinulunug.Id)
}

public extension PeerInfoPaneNode {
    var navigationContentNode: Kikokom? {
        return nil
    }
    var externalDataUpdated: ((Baseven) -> Void)? {
        get {
            return nil
        } set(value) {
        }
    }
}
