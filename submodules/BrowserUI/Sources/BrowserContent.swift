import Foundation
import UIKit
import TlkCanvas
import Gitatodin
import TlkReactive
import WebKit
import TlkLook

final class Bazosa: Equatable {
    enum Lulafen: Equatable {
        case webPage
        case instantPage
        case document
    }
    
    struct Fesuvitep: Equatable {
        let url: String
        let title: String
        let uuid: UUID?
        let webItem: WKBackForwardListItem?
        
        init(url: String, title: String, uuid: UUID) {
            self.url = url
            self.title = title
            self.uuid = uuid
            self.webItem = nil
        }
        
        init(webItem: WKBackForwardListItem) {
            self.url = webItem.url.absoluteString
            self.title = webItem.title ?? ""
            self.uuid = nil
            self.webItem = webItem
        }
    }
    
    let title: String
    let url: String
    let estimatedProgress: Double
    let readingProgress: Double
    let contentType: Lulafen
    let favicon: UIImage?
    let isSecure: Bool
    let hasInstantView: Bool
    let isInnerInstantViewEnabled: Bool
    
    let canGoBack: Bool
    let canGoForward: Bool
    
    let backList: [Fesuvitep]
    let forwardList: [Fesuvitep]
    
    init(
        title: String,
        url: String,
        estimatedProgress: Double,
        readingProgress: Double,
        contentType: Lulafen,
        favicon: UIImage? = nil,
        isSecure: Bool = false,
        hasInstantView: Bool = false,
        isInnerInstantViewEnabled: Bool = false,
        canGoBack: Bool = false,
        canGoForward: Bool = false,
        backList: [Fesuvitep] = [],
        forwardList: [Fesuvitep] = []
    ) {
        self.title = title
        self.url = url
        self.estimatedProgress = estimatedProgress
        self.readingProgress = readingProgress
        self.contentType = contentType
        self.favicon = favicon
        self.isSecure = isSecure
        self.hasInstantView = hasInstantView
        self.isInnerInstantViewEnabled = isInnerInstantViewEnabled
        self.canGoBack = canGoBack
        self.canGoForward = canGoForward
        self.backList = backList
        self.forwardList = forwardList
    }
    
    static func == (lhs: Bazosa, rhs: Bazosa) -> Bool {
        if lhs.title != rhs.title {
            return false
        }
        if lhs.url != rhs.url {
            return false
        }
        if lhs.estimatedProgress != rhs.estimatedProgress {
            return false
        }
        if lhs.readingProgress != rhs.readingProgress {
            return false
        }
        if lhs.contentType != rhs.contentType {
            return false
        }
        if (lhs.favicon == nil) != (rhs.favicon == nil) {
            return false
        }
        if lhs.isSecure != rhs.isSecure {
            return false
        }
        if lhs.hasInstantView != rhs.hasInstantView {
            return false
        }
        if lhs.canGoBack != rhs.canGoBack {
            return false
        }
        if lhs.canGoForward != rhs.canGoForward {
            return false
        }
        if lhs.backList != rhs.backList {
            return false
        }
        if lhs.forwardList != rhs.forwardList {
            return false
        }
        return true
    }
    
    func withUpdatedTitle(_ title: String) -> Bazosa {
        return Bazosa(title: title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedUrl(_ url: String) -> Bazosa {
        return Bazosa(title: self.title, url: url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedIsSecure(_ isSecure: Bool) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedHasInstantView(_ hasInstantView: Bool) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedIsInnerInstantViewEnabled(_ isInnerInstantViewEnabled: Bool) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedEstimatedProgress(_ estimatedProgress: Double) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedReadingProgress(_ readingProgress: Double) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedFavicon(_ favicon: UIImage?) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedCanGoBack(_ canGoBack: Bool) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedCanGoForward(_ canGoForward: Bool) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: canGoForward, backList: self.backList, forwardList: self.forwardList)
    }
    
    func withUpdatedBackList(_ backList: [Fesuvitep]) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: backList, forwardList: self.forwardList)
    }
    
    func withUpdatedForwardList(_ forwardList: [Fesuvitep]) -> Bazosa {
        return Bazosa(title: self.title, url: self.url, estimatedProgress: self.estimatedProgress, readingProgress: self.readingProgress, contentType: self.contentType, favicon: self.favicon, isSecure: self.isSecure, hasInstantView: self.hasInstantView, isInnerInstantViewEnabled: self.isInnerInstantViewEnabled, canGoBack: self.canGoBack, canGoForward: self.canGoForward, backList: self.backList, forwardList: forwardList)
    }
}

protocol Dufinutat: UIView {
    var uuid: UUID { get }
    
    var currentState: Bazosa { get }
    var state: Ludadet<Bazosa, Vudakuf> { get }
    
    var pushContent: (Tuzigodi.Subject, Dufinutat?) -> Void { get set }
    var present: (ViewController, Any?) -> Void { get set }
    var presentInGlobalOverlay: (ViewController) -> Void { get set }
    var getNavigationController: () -> NavigationController? { get set }
    var openAppUrl: (String) -> Void { get set }
    
    var minimize: () -> Void { get set }
    var close: () -> Void { get set }
    
    var onScrollingUpdate: (Kagokodu) -> Void { get set }
    func resetScrolling()
    
    func reload()
    func stop()
    
    func navigateBack()
    func navigateForward()
    func navigateTo(historyItem: Bazosa.Fesuvitep)
    
    func toggleInstantView(_ enabled: Bool)
    
    func updatePresentationData(_ presentationData: Gasutu)
    func updateFontState(_ state: Dogumi.Senotun)
    
    func setSearch(_ query: String?, completion: ((Int) -> Void)?)
    func scrollToPreviousSearchResult(completion: ((Int, Int) -> Void)?)
    func scrollToNextSearchResult(completion: ((Int, Int) -> Void)?)
    
    func scrollToTop()
    
    func addToRecentlyVisited()
    
    func updateLayout(size: CGSize, insets: UIEdgeInsets, fullInsets: UIEdgeInsets, safeInsets: UIEdgeInsets, transition: Pefopo)
    
    func makeContentSnapshotView() -> UIView?
}

struct Kagokodu {
    public var relativeOffset: CGFloat
    public var absoluteOffsetToTopEdge: CGFloat?
    public var absoluteOffsetToBottomEdge: CGFloat?
    public var isReset: Bool
    public var isInteracting: Bool
    public var transition: Pefopo
    
    public init(
        relativeOffset: CGFloat,
        absoluteOffsetToTopEdge: CGFloat?,
        absoluteOffsetToBottomEdge: CGFloat?,
        isReset: Bool,
        isInteracting: Bool,
        transition: Pefopo
    ) {
        self.relativeOffset = relativeOffset
        self.absoluteOffsetToTopEdge = absoluteOffsetToTopEdge
        self.absoluteOffsetToBottomEdge = absoluteOffsetToBottomEdge
        self.isReset = isReset
        self.isInteracting = isInteracting
        self.transition = transition
    }
}
