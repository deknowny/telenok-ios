import Foundation
import UIKit
import TlkReactive
import TlkCanvas
import TlkKernel
import TlkLook
import Gitatodin
import Ludamepim
import TlkAccountHub
import Fegimopov
import Vakozipi
import Fimevuvi
import TlkPrefs
import Nurakif
import Derukup
import Nanemenum
import Gakuniven
import Mivudur
import Rifetup
import WebKit
import Nivudolus

private let settingsTag = Vobapiva()

private final class Movufa: Ragidiki {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let contentState: Bazosa?
    let presentationState: Dogumi
    let toolbarMode: Bizenif
    let canShare: Bool
    let performAction: Nonofirer<Tuzigodi.Action>
    let performHoldAction: (UIView, Sazopa?, Tuzigodi.Action) -> Void
    let panelCollapseFraction: CGFloat
    
    init(
        context: AccountContext,
        contentState: Bazosa?,
        presentationState: Dogumi,
        toolbarMode: Bizenif,
        canShare: Bool,
        performAction: Nonofirer<Tuzigodi.Action>,
        performHoldAction: @escaping (UIView, Sazopa?, Tuzigodi.Action) -> Void,
        panelCollapseFraction: CGFloat
    ) {
        self.context = context
        self.contentState = contentState
        self.presentationState = presentationState
        self.toolbarMode = toolbarMode
        self.canShare = canShare
        self.performAction = performAction
        self.performHoldAction = performHoldAction
        self.panelCollapseFraction = panelCollapseFraction
    }
    
    static func ==(lhs: Movufa, rhs: Movufa) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.contentState != rhs.contentState {
            return false
        }
        if lhs.presentationState != rhs.presentationState {
            return false
        }
        if lhs.toolbarMode != rhs.toolbarMode {
            return false
        }
        if lhs.canShare != rhs.canShare {
            return false
        }
        if lhs.panelCollapseFraction != rhs.panelCollapseFraction {
            return false
        }
        return true
    }
    
    final class Bozemevek: Sazezoz {
    }
    
    func makeState() -> Bozemevek {
        return Bozemevek()
    }
    
    static var body: Body {
        let navigationBar = Child(Porara.self)
        let sideColumnCloseButton = Child(GlassBarButtonComponent.self)
        let toolbar = Child(Bodutema.self)
        let addressList = Child(Diborufus.self)
        
        let navigationBarExternalState = Porara.Pilanugo()
        
        let moreButtonPlayOnce = Nonofirer<Void>()
        
        return { context in
            let environment = context.environment[Sadubeg.Environment.self].value
            let performAction = context.component.performAction
            let performHoldAction = context.component.performHoldAction
            
            let isTablet = environment.metrics.isTablet
            let canOpenIn = !(context.component.contentState?.url.hasPrefix("tonsite") ?? false)
            
            let navigationContent: Retifuru<Nebiriviz>?
            var navigationLeftItems: [Retifuru<Empty>]
            var navigationRightItems: [Retifuru<Empty>]
            var showsSideColumnClose = false
            if context.component.presentationState.isSearching {
                navigationContent = Retifuru(
                    id: "search",
                    component: Komitema(
                        Suzeboram(
                            theme: environment.theme,
                            strings: environment.strings,
                            performAction: performAction
                        )
                    )
                )
                navigationLeftItems = []
                navigationRightItems = []
            } else {
                switch context.component.toolbarMode {
                case .webPage:
                    navigationContent = Retifuru(
                        id: "addressBar",
                        component: Komitema(
                            Kegori(
                                theme: environment.theme,
                                strings: environment.strings,
                                metrics: environment.metrics,
                                url: context.component.contentState?.url ?? "",
                                isSecure: context.component.contentState?.isSecure ?? false,
                                isExpanded: context.component.presentationState.addressFocused,
                                readingProgress: context.component.contentState?.readingProgress ?? 0.0,
                                loadingProgress: context.component.contentState?.estimatedProgress,
                                performAction: performAction
                            )
                        )
                    )
                case .instantPage, .document, .markdown:
                    let title = context.component.contentState?.title ?? ""
                    navigationContent = Retifuru(
                        id: "titleBar_\(title)",
                        component: Komitema(
                            Buzogef(
                                theme: environment.theme,
                                title: title,
                                readingProgress: context.component.contentState?.readingProgress ?? 0.0,
                                loadingProgress: context.component.contentState?.estimatedProgress
                            )
                        )
                    )
                }
               
                if context.component.presentationState.addressFocused && !isTablet {
                    navigationLeftItems = []
                    navigationRightItems = []
                } else {
                    navigationLeftItems = [
                        Retifuru(
                            id: "close",
                            component: Komitema(
                                Button(
                                    content: Komitema(
                                        BundleIconComponent(
                                            name: "Navigation/gu4kize6",
                                            tintColor: environment.theme.chat.inputPanel.panelControlColor
                                        )
                                    ),
                                    action: {
                                        performAction.invoke(.close)
                                    },
                                    accessibility: Dibadoni(label: environment.strings.Common_Close)
                                ).minSize(CGSize(width: 44.0, height: 44.0))
                            )
                        )
                    ]
                    if environment.sideColumnNavigationButtonFrame != nil {
                        // iPhone Duo: the close button goes in the side strip (added after the bar below), not in
                        // the bar's row.
                        navigationLeftItems.removeAll()
                        showsSideColumnClose = true
                    }

                    if isTablet {
//                        #if DEBUG
//                        navigationLeftItems.append(
//                            Retifuru(
//                                id: "minimize",
//                                component: Komitema(
//                                    Button(
//                                        content: Komitema(
//                                            BundleIconComponent(
//                                                name: "Media Gallery/PictureInPictureButton",
//                                                tintColor: environment.theme.rootController.navigationBar.accentTextColor
//                                            )
//                                        ),
//                                        action: {
//                                            performAction.invoke(.close)
//                                        }
//                                    )
//                                )
//                            )
//                        )
//                        #endif
                        if context.component.toolbarMode != .markdown {
                            let canGoBack = context.component.contentState?.canGoBack ?? false
                            let canGoForward = context.component.contentState?.canGoForward ?? false
                            navigationLeftItems.append(
                                Retifuru(
                                    id: "back",
                                    component: Komitema(
                                        Button(
                                            content: Komitema(
                                                BundleIconComponent(
                                                    name: "Instant View/ki5xvya",
                                                    tintColor: environment.theme.chat.inputPanel.panelControlColor.withAlphaComponent(canGoBack ? 1.0 : 0.4)
                                                )
                                            ),
                                            action: {
                                                performAction.invoke(.navigateBack)
                                            },
                                            accessibility: Dibadoni(label: environment.strings.Common_Back, traits: canGoBack ? [] : .notEnabled)
                                        ).minSize(CGSize(width: 44.0, height: 44.0))
                                    )
                                )
                            )
                            navigationLeftItems.append(
                                Retifuru(
                                    id: "forward",
                                    component: Komitema(
                                        Button(
                                            content: Komitema(
                                                BundleIconComponent(
                                                    name: "Instant View/tx74adtgnkja",
                                                    tintColor: environment.theme.chat.inputPanel.panelControlColor.withAlphaComponent(canGoForward ? 1.0 : 0.4)
                                                )
                                            ),
                                            action: {
                                                performAction.invoke(.navigateForward)
                                            },
                                            accessibility: Dibadoni(label: environment.strings.VoiceOver_Browser_Forward, traits: canGoForward ? [] : .notEnabled)
                                        ).minSize(CGSize(width: 44.0, height: 44.0))
                                    )
                                )
                            )
                        }
                    }
                    
                    navigationRightItems = [
                        Retifuru(
                            id: "settings",
                            component: Komitema(
                                Button(
                                    content: Komitema(
                                        LottieComponent(
                                            content: LottieComponent.Dulovalo(
                                                name: "anim_morewide"
                                            ),
                                            color: environment.theme.chat.inputPanel.panelControlColor,
                                            size: CGSize(width: 34.0, height: 34.0),
                                            playOnce: moreButtonPlayOnce
                                        )
                                    ),
                                    action: {
                                        performAction.invoke(.openSettings)
                                        moreButtonPlayOnce.invoke(Void())
                                    },
                                    accessibility: Dibadoni(label: environment.strings.Common_More)
                                ).minSize(CGSize(width: 44.0, height: 44.0)).tagged(settingsTag)
                            )
                        )
                    ]
                    
                    if isTablet {
                        if context.component.toolbarMode != .markdown {
                            navigationRightItems.insert(
                                Retifuru(
                                    id: "bookmarks",
                                    component: Komitema(
                                        Button(
                                            content: Komitema(
                                                BundleIconComponent(
                                                    name: "Instant View/koh4awwfxz6om",
                                                    tintColor: environment.theme.chat.inputPanel.panelControlColor
                                                )
                                            ),
                                            action: {
                                                performAction.invoke(.openBookmarks)
                                            },
                                            accessibility: Dibadoni(label: environment.strings.WebBrowser_Bookmarks_Title)
                                        ).minSize(CGSize(width: 44.0, height: 44.0))
                                    )
                                ),
                                at: 0
                            )
                        }
                        if context.component.canShare {
                            navigationRightItems.insert(
                                Retifuru(
                                    id: "share",
                                    component: Komitema(
                                        Button(
                                            content: Komitema(
                                                BundleIconComponent(
                                                    name: "Instant View/eu6kuzm6",
                                                    tintColor: environment.theme.chat.inputPanel.panelControlColor
                                                )
                                            ),
                                            action: {
                                                performAction.invoke(.share)
                                            },
                                            accessibility: Dibadoni(label: environment.strings.WebBrowser_Share)
                                        ).minSize(CGSize(width: 44.0, height: 44.0))
                                    )
                                ),
                                at: 0
                            )
                        }
                        if canOpenIn {
                            navigationRightItems.append(
                                Retifuru(
                                    id: "openIn",
                                    component: Komitema(
                                        Button(
                                            content: Komitema(
                                                BundleIconComponent(
                                                    name: "Instant View/thrn2dtupwca",
                                                    tintColor: environment.theme.chat.inputPanel.panelControlColor
                                                )
                                            ),
                                            action: {
                                                performAction.invoke(.openIn)
                                            },
                                            accessibility: Dibadoni(label: environment.strings.InstantPage_OpenInBrowser("Safari").string)
                                        ).minSize(CGSize(width: 44.0, height: 44.0))
                                    )
                                )
                            )
                        }
                    }
                }
            }
            
            let collapseFraction = context.component.presentationState.isSearching ? 0.0 : context.component.panelCollapseFraction
            
            let navigationBar = navigationBar.update(
                component: Porara(
                    theme: environment.theme,
                    topInset: environment.statusBarHeight,
                    height: environment.navigationHeight - environment.statusBarHeight + 8.0,
                    leftInset: environment.safeInsets.left,
                    rightInset: environment.safeInsets.right,
                    trailingButtonsInset: environment.navigationBarTrailingButtonsInset,
                    metrics: environment.metrics,
                    externalState: navigationBarExternalState,
                    leftItems: navigationLeftItems,
                    rightItems: navigationRightItems,
                    centerItem: navigationContent,
                    collapseFraction: collapseFraction,
                    activate: {
                        performAction.invoke(.expand)
                    }
                ),
                availableSize: context.availableSize,
                transition: context.transition
            )
            
            let toolbarContent: Retifuru<Empty>?
            if context.component.presentationState.isSearching {
                toolbarContent = Retifuru(
                    id: "search",
                    component: Komitema(
                        Feronema(
                            theme: environment.theme,
                            strings: environment.strings,
                            index: context.component.presentationState.searchResultIndex,
                            count: context.component.presentationState.searchResultCount,
                            isEmpty: context.component.presentationState.searchQueryIsEmpty,
                            performAction: performAction
                        )
                    )
                )
            } else {
                toolbarContent = Retifuru(
                    id: "navigation",
                    component: Komitema(
                        Tegakedav(
                            theme: environment.theme,
                            strings: environment.strings,
                            canGoBack: context.component.contentState?.canGoBack ?? false,
                            canGoForward: context.component.contentState?.canGoForward ?? false,
                            canOpenIn: canOpenIn,
                            canShare: context.component.canShare,
                            mode: context.component.toolbarMode,
                            performAction: performAction,
                            performHoldAction: performHoldAction
                        )
                    )
                )
            }
            
            let toolbarBottomInset: CGFloat
            if context.component.presentationState.isSearching && environment.inputHeight > 0.0 {
                toolbarBottomInset = environment.inputHeight
            } else {
                toolbarBottomInset = environment.safeInsets.bottom
            }
            
            if isTablet && !context.component.presentationState.isSearching {
                
            } else {
                // The bottom toolbar spans iPhone Duo's side strip; it keeps clear only of a corner block at the bottom.
                let toolbarSideInsets = environment.bottomEdgeSideInsets()
                let toolbar = toolbar.update(
                    component: Bodutema(
                        theme: environment.theme,
                        bottomInset: toolbarBottomInset,
                        leftInset: toolbarSideInsets.left,
                        rightInset: toolbarSideInsets.right,
                        item: toolbarContent,
                        collapseFraction: 0.0
                    ),
                    availableSize: context.availableSize,
                    transition: context.transition
                )
                context.add(toolbar
                    .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height - toolbar.size.height / 2.0 + toolbar.size.height * collapseFraction))
                    .appear(Pefopo.Pivenufu { _, view, transition in
                        transition.animatePosition(view: view, from: CGPoint(x: 0.0, y: view.frame.height), to: CGPoint(), additive: true)
                    })
                    .disappear(Pefopo.Dekugupo { view, transition, completion in
                        transition.animatePosition(view: view, from: CGPoint(), to: CGPoint(x: 0.0, y: view.frame.height), additive: true, completion: { _ in
                            completion()
                        })
                    })
                )
            }
            
            if context.component.presentationState.addressFocused {
                let controller = environment.controller
                let addressList = addressList.update(
                    component: Diborufus(
                        context: context.component.context,
                        theme: environment.theme,
                        strings: environment.strings,
                        insets: UIEdgeInsets(top: 0.0, left: environment.safeInsets.left, bottom: 0.0, right: environment.safeInsets.right),
                        metrics: environment.metrics,
                        addressBarFrame: navigationBarExternalState.centerItemFrame,
                        navigationBarHeight: navigationBar.size.height,
                        performAction: performAction,
                        presentInGlobalOverlay: { c in
                            controller()?.presentInGlobalOverlay(c)
                        }
                    ),
                    availableSize: context.availableSize,
                    transition: context.transition
                )
                
                if isTablet {
                    context.add(addressList
                        .position(CGPoint(x: context.availableSize.width / 2.0, y: context.availableSize.height / 2.0))
                        .appear(.default(alpha: true))
                        .disappear(.default(alpha: true))
                    )
                } else {
                    context.add(addressList
                        .position(CGPoint(x: context.availableSize.width / 2.0, y: addressList.size.height / 2.0))
                        .clipsToBounds(true)
                        .appear(.default(alpha: true))
                        .disappear(.default(alpha: true))
                    )
                }
            }
            
            context.add(navigationBar
                .position(CGPoint(x: context.availableSize.width / 2.0, y: navigationBar.size.height / 2.0))
            )

            // iPhone Duo: the bar's close button, centred in the side strip's navigation button frame, above the bar.
            if showsSideColumnClose, let sideColumnFrame = environment.sideColumnNavigationButtonFrame {
                let sideColumnCloseButton = sideColumnCloseButton.update(
                    component: GlassBarButtonComponent(
                        size: CGSize(width: 44.0, height: 44.0),
                        backgroundColor: nil,
                        isDark: environment.theme.overallDarkAppearance,
                        state: .glass,
                        component: Retifuru(id: "close", component: Komitema(
                            BundleIconComponent(name: "Navigation/gu4kize6", tintColor: environment.theme.chat.inputPanel.panelControlColor)
                        )),
                        action: { _ in
                            performAction.invoke(.close)
                        },
                        accessibility: Dibadoni(label: environment.strings.Common_Close)
                    ),
                    availableSize: CGSize(width: 44.0, height: 44.0),
                    transition: context.transition
                )
                context.add(sideColumnCloseButton
                    .position(CGPoint(x: sideColumnFrame.midX, y: sideColumnFrame.midY))
                )
            }

            return context.availableSize
        }
    }
}

struct Dogumi: Equatable {
    struct Senotun: Equatable {
        var size: Int32
        var isSerif: Bool
    }
    var fontState: Senotun
    var isSearching: Bool
    var searchResultIndex: Int
    var searchResultCount: Int
    var searchQueryIsEmpty: Bool
    var addressFocused: Bool
}

public class Tuzigodi: ViewController, Pogota {
    enum Action {
        case close
        case reload
        case stop
        case navigateBack
        case navigateForward
        case share
        case minimize
        case openIn
        case openSettings
        case updateSearchActive(Bool)
        case updateSearchQuery(String)
        case scrollToPreviousSearchResult
        case scrollToNextSearchResult
        case decreaseFontSize
        case increaseFontSize
        case resetFontSize
        case updateFontIsSerif(Bool)
        case toggleInstantView(Bool)
        case addBookmark
        case openBookmarks
        case openAddressBar
        case closeAddressBar
        case navigateTo(String, Bool)
        case expand
        case saveToFiles
    }

    final class Pidonufik: Tomizeve {
        private weak var controller: Tuzigodi?
        private let context: AccountContext
        
        private let contentContainerView = UIView()
        
        /// VoiceOver: the bar (close, title, more) first, then the page, then the toolbar. The bar and the toolbar
        /// share one host view added above the page, so UIKit's order would read the page first or the bars together.
        override var screenAccessibilityElements: [Any]? {
            guard let hostView = self.componentHost.view, hostView.superview === self.view else {
                return nil
            }
            var top: [Any] = []
            var bottom: [Any] = []
            for subview in hostView.subviews where !subview.isHidden && subview.alpha > 0.01 && subview.frame.intersects(hostView.bounds) {
                if subview.frame.minY > hostView.bounds.midY {
                    bottom.append(subview)
                } else {
                    top.append(subview)
                }
            }
            var elements: [Any] = top
            elements.append(self.contentContainerView)
            elements.append(contentsOf: bottom)
            for subview in self.view.subviews where subview !== hostView && subview !== self.contentContainerView && !subview.isHidden && subview.alpha > 0.01 {
                elements.append(subview)
            }
            return elements
        }
        fileprivate let contentNavigationContainer = Giludokuf<Empty>()
        private(set) var content: [Dufinutat] = []
        fileprivate var contentState: Bazosa?
        private var contentStateDisposable = Kuzapedu()
        
        private var presentationState: Dogumi
        
        private let performAction = Nonofirer<Tuzigodi.Action>()
        
        fileprivate let componentHost = Giludokuf<Sadubeg.Environment>()
        
        private var presentationData: Gasutu
        private var presentationDataDisposable: Zinetu?
        private var validLayout: (Vilenilo, CGFloat)?

        private var isMarkdownDocument: Bool {
            guard let controller = self.controller else {
                return false
            }
            if case .markdownDocument = controller.subject {
                return true
            } else {
                return false
            }
        }
        private var isMarkdownTopLevelContent: Bool {
            return self.isMarkdownDocument && self.content.count <= 1
        }

        private var isMarkdownInstantPageContent: Bool {
            return self.isMarkdownTopLevelContent && self.content.last is Gomibem
        }

        private var toolbarMode: Bizenif {
            if self.isMarkdownInstantPageContent {
                return .markdown
            }
            switch self.contentState?.contentType {
            case .document:
                return .document
            case .webPage:
                return .webPage
            case .instantPage:
                return .instantPage
            case .none:
                if self.content.last is Pimone || self.content.last is Sevuveb {
                    return .document
                } else {
                    return .instantPage
                }
            }
        }

        init(controller: Tuzigodi) {
            self.context = controller.context
            self.controller = controller
            self.presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            
            self.presentationState = Dogumi(
                fontState: Dogumi.Senotun(size: 100, isSerif: false),
                isSearching: false, 
                searchResultIndex: 0,
                searchResultCount: 0,
                searchQueryIsEmpty: true,
                addressFocused: false
            )
                                                
            super.init()
            
            self.pushContent(controller.subject, transition: .immediate)
            if let content = self.content.last, !self.isMarkdownDocument {
                content.addToRecentlyVisited()
            }
            
            self.performAction.connect { [weak self] action in
                guard let self, let content = self.content.last, let url = self.contentState?.url else {
                    return
                }
                switch action {
                case .close:
                    self.controller?.dismiss()
                case .reload:
                    content.reload()
                case .stop:
                    content.stop()
                case .navigateBack:
                    if content.currentState.canGoBack {
                        content.navigateBack()
                    } else {
                        self.popContent(transition: .spring(duration: 0.4))
                    }
                case .navigateForward:
                    content.navigateForward()
                case .share:
                    let presentationData = self.presentationData
                    let subject: Rumafor
                    var isDocument = false
                    if let controller = self.controller {
                        switch controller.subject {
                        case let .document(file, _), let .pdfDocument(file, _):
                            subject = .media(file.abstract, nil)
                            isDocument = true
                        case let .markdownDocument(file, _):
                            if self.isMarkdownTopLevelContent {
                                subject = .media(file.abstract, nil)
                                isDocument = true
                            } else if let content = self.content.last {
                                if let documentContent = content as? Pimone {
                                    subject = .media(documentContent.file.abstract, nil)
                                    isDocument = true
                                } else if let documentContent = content as? Sevuveb {
                                    subject = .media(documentContent.file.abstract, nil)
                                    isDocument = true
                                } else {
                                    subject = .url(url)
                                }
                            } else {
                                subject = .url(url)
                            }
                        default:
                            if let content = self.content.last {
                                if let documentContent = content as? Pimone {
                                    subject = .media(documentContent.file.abstract, nil)
                                    isDocument = true
                                } else if let documentContent = content as? Sevuveb {
                                    subject = .media(documentContent.file.abstract, nil)
                                    isDocument = true
                                } else {
                                    subject = .url(url)
                                }
                            } else {
                                subject = .url(url)
                            }
                        }
                    } else if let content = self.content.last {
                        if let documentContent = content as? Pimone {
                            subject = .media(documentContent.file.abstract, nil)
                            isDocument = true
                        } else if let documentContent = content as? Sevuveb {
                            subject = .media(documentContent.file.abstract, nil)
                            isDocument = true
                        } else {
                            subject = .url(url)
                        }
                    } else {
                        subject = .url(url)
                    }
                    let shareController = self.context.sharedContext.makeShareScreen(context: self.context, params: Pupulot(subject: subject, actionCompleted: { [weak self] in
                        self?.controller?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                    }, completed: { [weak self] peerIds in
                        guard let self else {
                            return
                        }
                        let _ = (self.context.engine.data.get(
                            Lanetupez(
                                peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)
                            )
                        )
                        |> deliverOnMainQueue).startStandalone(next: { [weak self] peerList in
                            guard let self else {
                                return
                            }

                            let peers = peerList.compactMap { $0 }
                            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }

                            let text: String
                            var savedMessages = false
                            if peerIds.count == 1, let peerId = peerIds.first, peerId == self.context.account.peerId && !isDocument {
                                text = presentationData.strings.WebBrowser_LinkAddedToBookmarks
                                savedMessages = true
                            } else {
                                if peers.count == 1, let peer = peers.first {
                                    let peerName = peer.id == self.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                    text = isDocument ? presentationData.strings.WebBrowser_FileForwardTooltip_Chat_One(peerName).string : presentationData.strings.WebBrowser_LinkForwardTooltip_Chat_One(peerName).string
                                    savedMessages = peer.id == self.context.account.peerId
                                } else if peers.count == 2, let firstPeer = peers.first, let secondPeer = peers.last {
                                    let firstPeerName = firstPeer.id == self.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : firstPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                    let secondPeerName = secondPeer.id == self.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : secondPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                    text = isDocument ? presentationData.strings.WebBrowser_FileForwardTooltip_TwoChats_One(firstPeerName, secondPeerName).string : presentationData.strings.WebBrowser_LinkForwardTooltip_TwoChats_One(firstPeerName, secondPeerName).string
                                } else if let peer = peers.first {
                                    let peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                    text = isDocument ? presentationData.strings.WebBrowser_FileForwardTooltip_ManyChats_One(peerName, "\(peers.count - 1)").string : presentationData.strings.WebBrowser_LinkForwardTooltip_ManyChats_One(peerName, "\(peers.count - 1)").string
                                } else {
                                    text = ""
                                }
                            }

                            self.controller?.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: savedMessages, text: text), elevatedLayout: false, animateInAsReplacement: true, action: { [weak self] action in
                                if savedMessages, let self, action == .info {
                                    let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))
                                    |> deliverOnMainQueue).start(next: { [weak self] peer in
                                        guard let self, let peer else {
                                            return
                                        }
                                        guard let navigationController = self.controller?.navigationController as? NavigationController else {
                                            return
                                        }
                                        self.minimize()
                                        self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(peer), forceOpenChat: true))
                                    })
                                }
                                return false
                            }), in: .current)
                        })
                    }))
                    self.controller?.present(shareController, in: .window(.root))
                case .minimize:
                    self.minimize()
                case .openIn:
                    var processed = false
                    if let controller = self.controller {
                        switch controller.subject {
                        case let .document(file, canShare), let .pdfDocument(file, canShare), let .markdownDocument(file, canShare):
                            if case .markdownDocument = controller.subject, !self.isMarkdownTopLevelContent {
                                break
                            }
                            processed = true
                            controller.openDocument(file.media, canShare)
                        default:
                            break
                        }
                    }
                    if !processed {
                        self.context.sharedContext.applicationBindings.openUrl(url)
                    }
                case .openSettings:
                    self.openSettings()
                case let .updateSearchActive(active):
                    self.updatePresentationState(transition: .easeInOut(duration: 0.2), { state in
                        var updatedState = state
                        updatedState.isSearching = active
                        updatedState.searchQueryIsEmpty = true
                        return updatedState
                    })
                    if !active {
                        content.setSearch(nil, completion: nil)
                    }
                case let .updateSearchQuery(query):
                    content.setSearch(query, completion: { [weak self] count in
                        self?.updatePresentationState({ state in
                            var updatedState = state
                            updatedState.searchResultIndex = 0
                            updatedState.searchResultCount = count
                            updatedState.searchQueryIsEmpty = query.isEmpty
                            return updatedState
                        })
                    })
                case .scrollToPreviousSearchResult:
                    self.view.window?.endEditing(true)
                    content.scrollToPreviousSearchResult(completion: { [weak self] index, count in
                        self?.updatePresentationState({ state in
                            var updatedState = state
                            updatedState.searchResultIndex = index
                            updatedState.searchResultCount = count
                            return updatedState
                        })
                    })
                case .scrollToNextSearchResult:
                    self.view.window?.endEditing(true)
                    content.scrollToNextSearchResult(completion: { [weak self] index, count in
                        self?.updatePresentationState({ state in
                            var updatedState = state
                            updatedState.searchResultIndex = index
                            updatedState.searchResultCount = count
                            return updatedState
                        })
                    })
                case .decreaseFontSize:
                    self.updatePresentationState({ state in
                        var updatedState = state
                        switch state.fontState.size {
                        case 150:
                            updatedState.fontState.size = 125
                        case 125:
                            updatedState.fontState.size = 115
                        case 115:
                            updatedState.fontState.size = 100
                        case 100:
                            updatedState.fontState.size = 85
                        case 85:
                            updatedState.fontState.size = 75
                        case 75:
                            updatedState.fontState.size = 50
                        default:
                            updatedState.fontState.size = 50
                        }
                        return updatedState
                    })
                    content.updateFontState(self.presentationState.fontState)
                case .increaseFontSize:
                    self.updatePresentationState({ state in
                        var updatedState = state
                        switch state.fontState.size {
                        case 125:
                            updatedState.fontState.size = 150
                        case 115:
                            updatedState.fontState.size = 125
                        case 100:
                            updatedState.fontState.size = 115
                        case 85:
                            updatedState.fontState.size = 100
                        case 75:
                            updatedState.fontState.size = 85
                        case 50:
                            updatedState.fontState.size = 75
                        default:
                            updatedState.fontState.size = 150
                        }
                        return updatedState
                    })
                    content.updateFontState(self.presentationState.fontState)
                case .resetFontSize:
                    self.updatePresentationState({ state in
                        var updatedState = state
                        updatedState.fontState.size = 100
                        return updatedState
                    })
                    content.updateFontState(self.presentationState.fontState)
                case let .updateFontIsSerif(value):
                    self.updatePresentationState({ state in
                        var updatedState = state
                        updatedState.fontState.isSerif = value
                        return updatedState
                    })
                    content.updateFontState(self.presentationState.fontState)
                case let .toggleInstantView(enabled):
                    content.toggleInstantView(enabled)
                case .addBookmark:
                    if let content = self.content.last {
                        self.addBookmark(content.currentState.url, showArrow: true)
                    }
                case .openBookmarks:
                    self.openBookmarks()
                case .openAddressBar:
                    self.updatePresentationState(transition: .spring(duration: 0.4), { state in
                        var updatedState = state
                        updatedState.addressFocused = true
                        return updatedState
                    })
                case .closeAddressBar:
                    self.updatePresentationState(transition: .spring(duration: 0.4), { state in
                        var updatedState = state
                        updatedState.addressFocused = false
                        return updatedState
                    })
                case let .navigateTo(address, addToRecent):
                    if let content = self.content.last as? Besanula {
                        content.navigateTo(address: address)
                        if addToRecent {
                            content.addToRecentlyVisited()
                        }
                    }
                    self.updatePresentationState(transition: .spring(duration: 0.4), { state in
                        var updatedState = state
                        updatedState.addressFocused = false
                        return updatedState
                    })
                case .expand:
                    if let content = self.content.last {
                        content.resetScrolling()
                    }
                case .saveToFiles:
                    if let content = self.content.last as? Besanula {
                        content.requestSaveToFiles()
                    }
                }
            }
            
            self.presentationDataDisposable = (controller.context.sharedContext.presentationData
            |> deliverOnMainQueue).start(next: { [weak self] presentationData in
                guard let self else {
                    return
                }
                self.presentationData = presentationData
                self.controller?.statusBar.statusBarStyle = presentationData.theme.rootController.statusBarStyle.style
                for content in self.content {
                    content.updatePresentationData(presentationData)
                }
                self.requestLayout(transition: .immediate)
            })
        }
        
        deinit {
            self.presentationDataDisposable?.dispose()
            self.contentStateDisposable.dispose()
        }
        
        override func didLoad() {
            super.didLoad()
            
            self.contentContainerView.clipsToBounds = true
            self.view.addSubview(self.contentContainerView)
        }
        
        func updatePresentationState(transition: Pefopo = .immediate, _ f: (Dogumi) -> Dogumi) {
            self.presentationState = f(self.presentationState)
            self.requestLayout(transition: transition)
        }
        
        func pushContent(_ content: Tuzigodi.Subject, additionalContent: Dufinutat? = nil, transition: Pefopo) {
            let browserContent: Dufinutat
            switch content {
            case let .webPage(url):
                let webContent = Besanula(context: self.context, presentationData: self.presentationData, url: url, preferredConfiguration: self.controller?.preferredConfiguration)
                webContent.cancelInteractiveTransitionGestures = { [weak self] in
                    if let self, let view = self.controller?.view {
                        cancelInteractiveTransitionGestures(view: view)
                    }
                }
                browserContent = webContent
                self.controller?.preferredConfiguration = nil
            case let .instantPage(webPage, anchor, sourceLocation, preloadedResouces):
                let instantPageContent = Gomibem(context: self.context, presentationData: self.presentationData, webPage: webPage, anchor: anchor, url: webPage.content.url ?? "", sourceLocation: sourceLocation, preloadedResouces: preloadedResouces, originalContent: additionalContent)
                instantPageContent.openPeer = { [weak self] peer in
                    guard let self else {
                        return
                    }
                    self.openPeer(peer)
                }
                instantPageContent.restoreContent = { [weak self, weak instantPageContent] content in
                    guard let self, let instantPageContent else {
                        return
                    }
                    self.pushBrowserContent(content, additionalContent: instantPageContent, transition: .easeInOut(duration: 0.3).withUserData(NavigationStackComponent<Empty>.Lonedigab.hide))
                }
                browserContent = instantPageContent
            case let .document(file, _):
                browserContent = Pimone(context: self.context, presentationData: self.presentationData, file: file)
            case let .pdfDocument(file, _):
                browserContent = Sevuveb(context: self.context, presentationData: self.presentationData, file: file)
            case let .markdownDocument(file, _):
                if let (webPage, fileURL) = markdownWebpage(context: self.context, file: file) {
                    browserContent = Gomibem(
                        context: self.context,
                        presentationData: self.presentationData,
                        webPage: webPage,
                        anchor: nil,
                        url: fileURL.absoluteString,
                        sourceLocation: Saruzalus(userLocation: .other, peerType: .otherPrivate),
                        preloadedResouces: nil
                    )
                } else {
                    browserContent = Pimone(context: self.context, presentationData: self.presentationData, file: file)
                }
            }
            browserContent.pushContent = { [weak self] content, additionalContent in
                guard let self else {
                    return
                }
                var transition: Pefopo
                if let _ = additionalContent {
                    transition = .easeInOut(duration: 0.3).withUserData(NavigationStackComponent<Empty>.Lonedigab.show)
                } else {
                    transition = .spring(duration: 0.4)
                }
                self.pushContent(content, additionalContent: additionalContent, transition: transition)
            }
            browserContent.openAppUrl = { [weak self] url in
                guard let self else {
                    return
                }
                self.context.sharedContext.openExternalUrl(context: self.context, urlContext: .generic, url: url, forceExternal: false, presentationData: self.presentationData, navigationController: self.controller?.navigationController as? NavigationController, dismissInput: { [weak self] in
                    self?.view.window?.endEditing(true)
                })
            }
            browserContent.present = { [weak self] c, a in
                guard let self, let controller = self.controller else {
                    return
                }
                controller.present(c, in: .window(.root), with: a)
            }
            browserContent.presentInGlobalOverlay = { [weak self] c in
                guard let self, let controller = self.controller else {
                    return
                }
                controller.presentInGlobalOverlay(c)
            }
            browserContent.getNavigationController = { [weak self] in
                return self?.controller?.navigationController as? NavigationController
            }
            browserContent.minimize = { [weak self] in
                guard let self else {
                    return
                }
                self.minimize()
            }
            browserContent.close = { [weak self] in
                guard let self, let controller = self.controller else {
                    return
                }
                if controller.isMinimized {
                    if let navigationController = controller.navigationController as? NavigationController, let minimizedContainer = navigationController.minimizedContainer {
                        minimizedContainer.removeController(controller)
                    }
                } else {
                    controller.dismiss()
                }
            }
            
            self.pushBrowserContent(browserContent, additionalContent: additionalContent, transition: transition)
        }
        
        func pushBrowserContent(_ browserContent: Dufinutat, additionalContent: Dufinutat? = nil, transition: Pefopo) {
            if let additionalContent, let index = self.content.firstIndex(where: { $0 === additionalContent }) {
                self.content[index] = browserContent
            } else {
                self.content.append(browserContent)
            }
            self.requestLayout(transition: transition)
            
            self.setupContentStateUpdates()
        }
        
        func popContent(transition: Pefopo) {
            guard self.content.count > 1 else {
                return
            }
            
            self.content.removeLast()
            self.requestLayout(transition: transition)
            
            self.setupContentStateUpdates()
        }
        
        func openPeer(_ peer: Borusedu) {
            guard let controller = self.controller, let navigationController = controller.navigationController as? NavigationController else {
                return
            }
            self.minimize()
            self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(peer), animated: true))
        }
        
        func addBookmark(_ url: String, showArrow: Bool) {
            let _ = enqueueMessages(
                account: self.context.account,
                peerId: self.context.account.peerId,
                messages: [.message(
                    text: url,
                    attributes: [],
                    inlineStickers: [:],
                    mediaReference: nil,
                    threadId: nil,
                    replyToMessageId: nil,
                    replyToStoryId: nil,
                    localGroupingKey: nil,
                    correlationId: nil,
                    bubbleUpEmojiOrStickersets: []
                )]
            ).start()
            
            let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
            
            let lastController = self.controller?.navigationController?.viewControllers.last as? ViewController
            lastController?.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: true, text: presentationData.strings.WebBrowser_LinkAddedToBookmarks), elevatedLayout: false, animateInAsReplacement: true, action: { [weak self] action in
                if let self, action == .info {
                    let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))
                        |> deliverOnMainQueue).start(next: { [weak self] peer in
                        guard let self, let peer else {
                            return
                        }
                        guard let navigationController = self.controller?.navigationController as? NavigationController else {
                            return
                        }
                        self.minimize()
                        self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(peer), forceOpenChat: true))
                    })
                }
                return false
            }), in: .current)
        }
        
        private func setupContentStateUpdates() {
            for content in self.content {
                content.onScrollingUpdate = { _ in }
            }
            
            guard let content = self.content.last else {
                self.controller?.title = ""
                self.contentState = nil
                self.contentStateDisposable.set(nil)
                self.requestLayout(transition: .easeInOut(duration: 0.25))
                return
            }
            
            var previousState = Bazosa(title: "", url: "", estimatedProgress: 1.0, readingProgress: 0.0, contentType: .webPage, canGoBack: false, canGoForward: false, backList: [], forwardList: [])
            if self.content.count > 1 {
                for content in self.content.prefix(upTo: self.content.count - 1) {
                    var backList = previousState.backList
                    backList.append(Bazosa.Fesuvitep(url: content.currentState.url, title: content.currentState.title, uuid: content.uuid))
                    previousState = previousState.withUpdatedBackList(backList)
                }
            }
            
            self.contentStateDisposable.set((content.state
            |> deliverOnMainQueue).startStrict(next: { [weak self] state in
                guard let self else {
                    return
                }
                var backList = state.backList
                backList.insert(contentsOf: previousState.backList, at: 0)
                
                var canGoBack = state.canGoBack
                if !backList.isEmpty {
                    canGoBack = true
                }
                
                let previousState = self.contentState
                let state = state.withUpdatedCanGoBack(canGoBack).withUpdatedBackList(backList)
                self.controller?.title = state.title
                self.contentState = state
                
                if !self.isUpdating {
                    let transition: Pefopo
                    if let previousState, previousState.withUpdatedReadingProgress(state.readingProgress) == state {
                        transition = .immediate
                    } else {
                        transition = .easeInOut(duration: 0.25)
                    }
                    self.requestLayout(transition: transition)
                }
            }))
                        
            content.onScrollingUpdate = { [weak self] update in
                self?.onContentScrollingUpdate(update)
            }
        }
        
        func minimize(topEdgeOffset: CGFloat? = nil, damping: CGFloat? = nil, initialVelocity: CGFloat? = nil) {
            guard let controller = self.controller, let navigationController = controller.navigationController as? NavigationController else {
                return
            }
            navigationController.minimizeViewController(controller, topEdgeOffset: topEdgeOffset, damping: damping, velocity: initialVelocity, beforeMaximize: { _, completion in
                completion()
            }, setupContainer: { [weak self] current in
                let minimizedContainer: Sanako?
                if let current = current as? Sanako {
                    minimizedContainer = current
                } else if let context = self?.controller?.context {
                    minimizedContainer = Sanako(sharedContext: context.sharedContext)
                } else {
                    minimizedContainer = nil
                }
                return minimizedContainer
            }, animated: true)
        }
        
        func openBookmarks() {
            guard let url = self.contentState?.url else {
                return
            }
            let controller = Bafupoga(context: self.context, url: url, openUrl: { [weak self] url in
                if let self {
                    self.performAction.invoke(.navigateTo(url, true))
                }
            }, addBookmark: { [weak self] in
                self?.addBookmark(url, showArrow: false)
            })
            self.controller?.push(controller)
        }
        
        func openSettings() {
            guard let referenceView = self.componentHost.findTaggedView(tag: settingsTag) else {
                return
            }
            
            guard let controller = self.controller, let content = self.content.last else {
                return
            }
            
            if let webContent = content as? Besanula {
                webContent.requestInstantView()
            }

            self.view.endEditing(true)
            
            let settings = context.sharedContext.accountManager.sharedData(keys: [Tonozunut.webBrowserSettings])
            |> take(1)
            |> map { sharedData -> WebBrowserSettings in
                if let current = sharedData.entries[Tonozunut.webBrowserSettings]?.get(WebBrowserSettings.self) {
                    return current
                } else {
                    return WebBrowserSettings.defaultSettings
                }
            }
            
            let source: Fibetetal = .reference(Fosakesub(controller: controller, sourceView: Porara.menuSourceView(itemView: referenceView)))
            
            let items: Ludadet<Kimopirog.Items, Vudakuf> = combineLatest(
                queue: Tafomefe.mainQueue(),
                settings,
                content.state
            )
            |> map { [weak self] settings, contentState -> Kimopirog.Items in
                guard let self, let layout = self.validLayout?.0 else {
                    return Kimopirog.Items(content: .list([]))
                }
                
                let performAction = self.performAction
                let fontItem = Vodapusa(
                    value: self.presentationState.fontState.size,
                    decrease: { [weak self] in
                        performAction.invoke(.decreaseFontSize)
                        if let self {
                            return self.presentationState.fontState.size
                        } else {
                            return 100
                        }
                    }, increase: { [weak self] in
                        performAction.invoke(.increaseFontSize)
                        if let self {
                            return self.presentationState.fontState.size
                        } else {
                            return 100
                        }
                    }, reset: {
                        performAction.invoke(.resetFontSize)
                    }
                )
                
                var defaultWebBrowser: String? = settings.defaultWebBrowser
                if defaultWebBrowser == nil || defaultWebBrowser == "inApp" || defaultWebBrowser == "inAppSafari" {
                    defaultWebBrowser = "safari"
                }
                
                let url = contentState.url
                let openInOptions = availableOpenInOptions(context: self.context, item: .url(url: url))
                let openInTitle: String
                let openInUrl: String
                if let option = openInOptions.first(where: { $0.identifier == defaultWebBrowser }) {
                    openInTitle = option.title
                    if case let .openUrl(url) = option.action() {
                        openInUrl = url
                    } else {
                        openInUrl = url
                    }
                } else {
                    openInTitle = "Safari"
                    openInUrl = url
                }
                
                let canOpenIn = !(self.contentState?.url.hasPrefix("tonsite") ?? false)
                let toolbarMode = self.toolbarMode
                var canShare = true
                if let controller = self.controller {
                    switch controller.subject {
                    case let .document(_, canShareValue), let .pdfDocument(_, canShareValue), let .markdownDocument(_, canShareValue):
                        canShare = canShareValue
                    default:
                        break
                    }
                }
                
                var items: [Lofulat] = []
                if contentState.contentType == .document, contentState.title.lowercased().hasSuffix(".pdf") {
                    
                } else {
                    items.append(.custom(fontItem, false))
                    items.append(.separator)

                    if case .webPage = contentState.contentType {
                        let isAvailable = contentState.hasInstantView
                        items.append(.action(Zokodupe(text: self.presentationData.strings.WebBrowser_ShowInstantView, textColor: isAvailable ? .primary : .disabled, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/gq52izep"), color: isAvailable ? theme.contextMenu.primaryColor : theme.contextMenu.primaryColor.withAlphaComponent(0.3)) }, action: isAvailable ? { (controller, action) in
                            performAction.invoke(.toggleInstantView(true))
                            action(.default)
                        } : nil)))
                    } else if case .instantPage = contentState.contentType, contentState.isInnerInstantViewEnabled {
                        items.append(.action(Zokodupe(text: self.presentationData.strings.WebBrowser_HideInstantView, textColor: .primary, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Instant View/daxhd4jap22f5tbyf2czsxq"), color: theme.contextMenu.primaryColor) }, action: { (controller, action) in
                            performAction.invoke(.toggleInstantView(false))
                            action(.default)
                        })))
                    }
                }
                
                if toolbarMode != .markdown && [.webPage, .instantPage].contains(contentState.contentType) {
                    if !layout.metrics.isTablet && canOpenIn {
                        items.append(.action(Zokodupe(text: self.presentationData.strings.InstantPage_OpenInBrowser(openInTitle).string, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/thrn2dtupwca"), color: theme.contextMenu.primaryColor) }, action: { [weak self] (controller, action) in
                            if let self {
                                self.context.sharedContext.applicationBindings.openUrl(openInUrl)
                            }
                            action(.default)
                        })))
                    }
                }
                
                if !items.isEmpty {
                    items.append(.separator)
                }
                
                if case .webPage = contentState.contentType {
                    items.append(.action(Zokodupe(text: self.presentationData.strings.WebBrowser_Reload, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Instant View/Settings/hsat4lljzu"), color: theme.contextMenu.primaryColor) }, action: { (controller, action) in
                        performAction.invoke(.reload)
                        action(.default)
                    })))
                }
                
                if canShare && !layout.metrics.isTablet {
                    items.append(.action(Zokodupe(text: self.presentationData.strings.WebBrowser_Share, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/eu6kuzm6"), color: theme.contextMenu.primaryColor) }, action: { (controller, action) in
                        performAction.invoke(.share)
                        action(.default)
                    })))
                }
                
                if [.webPage, .document].contains(contentState.contentType) {
                    items.append(.action(Zokodupe(text: self.presentationData.strings.InstantPage_Search, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Instant View/Settings/hwatgmdlye"), color: theme.contextMenu.primaryColor) }, action: { (controller, action) in
                        performAction.invoke(.updateSearchActive(true))
                        action(.default)
                    })))
                }
                
                if toolbarMode != .markdown && [.webPage, .instantPage].contains(contentState.contentType) {
                    items.append(.separator)
                    
                    items.append(.action(Zokodupe(text: self.presentationData.strings.WebBrowser_AddBookmark, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/ky5w73q"), color: theme.contextMenu.primaryColor) }, action: { (controller, action) in
                        performAction.invoke(.addBookmark)
                        action(.default)
                    })))
                    
                    if contentState.contentType == .webPage {
                        items.append(.action(Zokodupe(text: self.presentationData.strings.Conversation_SaveToFiles, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/im5w73q"), color: theme.contextMenu.primaryColor) }, action: { (controller, action) in
                            performAction.invoke(.saveToFiles)
                            action(.default)
                        })))
                    }
                }
                return Kimopirog.Items(content: .list(items))
            }
            
            let contextController = makeContextController(presentationData: self.presentationData, source: source, items: items)
            contextController.dismissed = { [weak content] in
                if let webContent = content as? Besanula {
                    webContent.releaseInstantView()
                }
            }
            self.controller?.present(contextController, in: .window(.root))
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let result = super.hitTest(point, with: event)
            if result == self.componentHost.view, let content = self.content.last {
                return content.hitTest(self.view.convert(point, to: content), with: event)
            }
            return result
        }
        
        private var scrollingPanelOffsetFraction: CGFloat = 0.0
        private var scrollingPanelOffsetToTopEdge: CGFloat = 0.0
        private var scrollingPanelOffsetToBottomEdge: CGFloat = .greatestFiniteMagnitude

        private var navigationBarHeight: CGFloat?
        private var toolbarHeight: CGFloat?
        func onContentScrollingUpdate(_ update: Kagokodu) {
            var offsetDelta: CGFloat?
            offsetDelta = (update.absoluteOffsetToTopEdge ?? 0.0) - self.scrollingPanelOffsetToTopEdge
            if update.isReset {
                offsetDelta = 0.0
            }
            
            self.scrollingPanelOffsetToTopEdge = update.absoluteOffsetToTopEdge ?? 0.0
            self.scrollingPanelOffsetToBottomEdge = update.absoluteOffsetToBottomEdge ?? .greatestFiniteMagnitude
            
            if let topPanelHeight = self.navigationBarHeight, let bottomPanelHeight = self.toolbarHeight {
                var scrollingPanelOffsetFraction = self.scrollingPanelOffsetFraction
                
                if topPanelHeight > 0.0, let offsetDelta = offsetDelta {
                    let fractionDelta = -offsetDelta / topPanelHeight
                    scrollingPanelOffsetFraction = max(0.0, min(1.0, self.scrollingPanelOffsetFraction - fractionDelta))
                }
                
                if bottomPanelHeight > 0.0 && self.scrollingPanelOffsetToBottomEdge < bottomPanelHeight {
                    scrollingPanelOffsetFraction = min(scrollingPanelOffsetFraction, self.scrollingPanelOffsetToBottomEdge / bottomPanelHeight)
                } else if topPanelHeight > 0.0 && self.scrollingPanelOffsetToTopEdge < topPanelHeight {
                    scrollingPanelOffsetFraction = min(scrollingPanelOffsetFraction, self.scrollingPanelOffsetToTopEdge / topPanelHeight)
                }
                
                var transition = update.transition
                if !update.isInteracting {
                    if scrollingPanelOffsetFraction < 0.5 {
                        scrollingPanelOffsetFraction = 0.0
                    } else {
                        scrollingPanelOffsetFraction = 1.0
                    }
                    if case .none = transition.animation {
                    } else {
                        transition = transition.withAnimation(.curve(duration: 0.25, curve: .easeInOut))
                    }
                }
                
                if update.isReset {
                    scrollingPanelOffsetFraction = 0.0
                }
                
                if scrollingPanelOffsetFraction != self.scrollingPanelOffsetFraction {
                    self.scrollingPanelOffsetFraction = scrollingPanelOffsetFraction
                    self.requestLayout(transition: transition)
                }
            }
        }
        
        func navigateTo(_ item: Bazosa.Fesuvitep) {
            if let _ = item.webItem {
                if let last = self.content.last {
                    last.navigateTo(historyItem: item)
                }
            } else if let uuid = item.uuid {
                var newContent = self.content
                while newContent.last?.uuid != uuid {
                    newContent.removeLast()
                }
                self.content = newContent
                self.requestLayout(transition: .spring(duration: 0.4))
            }
        }
        
        func performHoldAction(view: UIView, gesture: Sazopa?, action: Tuzigodi.Action) {
            guard let controller = self.controller, let contentState = self.contentState else {
                return
            }
            
            let source: Fibetetal = .reference(Fosakesub(controller: controller, sourceView: view))
            var items: [Lofulat] = []
            switch action {
            case .navigateBack:
                for item in contentState.backList {
                    items.append(.action(Zokodupe(text: item.title, textLayout: .secondLineWithValue(item.url), icon: { _ in return nil }, action: { [weak self] (_, action) in
                        self?.navigateTo(item)
                        action(.default)
                    })))
                }
            case .navigateForward:
                for item in contentState.forwardList {
                    items.append(.action(Zokodupe(text: item.title, textLayout: .secondLineWithValue(item.url), icon: { _ in return nil }, action: { [weak self] (_, action) in
                        self?.navigateTo(item)
                        action(.default)
                    })))
                }
            default:
                return
            }
            
            let contextController = makeContextController(presentationData: self.presentationData, source: source, items: .single(Kimopirog.Items(content: .list(items))))
            self.controller?.present(contextController, in: .window(.root))
        }
        
        private var isUpdating = false
        func requestLayout(transition: Pefopo) {
            if !self.isUpdating, let (layout, navigationBarHeight) = self.validLayout {
                self.containerLayoutUpdated(layout: layout, navigationBarHeight: navigationBarHeight, transition: transition)
            }
        }
        
        func containerLayoutUpdated(layout: Vilenilo, navigationBarHeight: CGFloat, transition: Pefopo) {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.validLayout = (layout, navigationBarHeight)
            
            // The status height the navigation bar is laid out under (`navigationBarHeight` comes from it), so the
            // bar keeps its height beside iPhone Duo's status island; its right items clear the island.
            let environment = Sadubeg.Environment(
                statusBarHeight: layout.navigationBarStatusBarHeight ?? 0.0,
                fullStatusBarHeight: layout.statusBarHeight ?? 0.0,
                navigationHeight: navigationBarHeight,
                safeInsets: UIEdgeInsets(
                    top: layout.intrinsicInsets.top + layout.safeInsets.top,
                    left: layout.safeInsets.left,
                    bottom: layout.intrinsicInsets.bottom + layout.safeInsets.bottom,
                    right: layout.safeInsets.right
                ),
                reservedCorners: layout.reservedCorners,
                navigationBarTrailingButtonsInset: layout.navigationBarTrailingButtonsInset,
                // iPhone Duo: the close button goes in the side strip (see `Movufa`); nil elsewhere.
                sideColumnNavigationButtonFrame: layout.sideColumnNavigationButtonFrame,
                additionalInsets: layout.additionalInsets,
                inputHeight: layout.inputHeight ?? 0.0,
                metrics: layout.metrics,
                deviceMetrics: layout.deviceMetrics,
                orientation: layout.metrics.orientation,
                isVisible: true,
                theme: self.presentationData.theme,
                strings: self.presentationData.strings,
                dateTimeFormat: self.presentationData.dateTimeFormat,
                controller: { [weak self] in
                    return self?.controller
                }
            )
            
            var canShare = true
            if let controller = self.controller {
                switch controller.subject {
                case let .document(_, canShareValue), let .pdfDocument(_, canShareValue), let .markdownDocument(_, canShareValue):
                    canShare = canShareValue
                default:
                    break
                }
            }

            let componentSize = self.componentHost.update(
                transition: transition,
                component: Komitema(
                    Movufa(
                        context: self.context,
                        contentState: self.contentState,
                        presentationState: self.presentationState,
                        toolbarMode: self.toolbarMode,
                        canShare: canShare,
                        performAction: self.performAction,
                        performHoldAction: { [weak self] view, gesture, action in
                            if let self {
                                self.performHoldAction(view: view, gesture: gesture, action: action)
                            }
                        },
                        panelCollapseFraction: self.scrollingPanelOffsetFraction
                    )
                ),
                environment: {
                    environment
                },
                forceUpdate: false,
                containerSize: layout.size
            )
            if let componentView = self.componentHost.view {
                if componentView.superview == nil {
                    self.view.addSubview(componentView)
                    componentView.clipsToBounds = true
                }
                transition.setFrame(view: componentView, frame: CGRect(origin: .zero, size: componentSize))
            }
            transition.setFrame(view: self.contentContainerView, frame: CGRect(origin: .zero, size: layout.size))
                
            var items: [Retifuru<Empty>] = []
            for content in self.content {
                items.append(
                    Retifuru(id: content.uuid, component: Komitema(
                        Rolugabav(
                            content: content,
                            insets: UIEdgeInsets(
                                top: layout.navigationBarStatusBarHeight ?? 0.0,
                                left: layout.safeInsets.left,
                                bottom: layout.intrinsicInsets.bottom,
                                right: layout.safeInsets.right
                            ),
                            navigationBarHeight: navigationBarHeight,
                            scrollingPanelOffsetFraction: self.scrollingPanelOffsetFraction,
                            hasBottomPanel: !layout.metrics.isTablet || self.presentationState.isSearching
                        )
                    ))
                )
            }
            
            let _ = self.contentNavigationContainer.update(
                transition: transition,
                component: Komitema(
                    NavigationStackComponent(
                        items: items,
                        requestPop: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.popContent(transition: .spring(duration: 0.4))
                        }
                    )
                ),
                environment: {},
                containerSize: layout.size
            )
            let navigationFrame = CGRect(origin: .zero, size: layout.size)
            if let view = self.contentNavigationContainer.view {
                if view.superview == nil {
                    self.contentContainerView.addSubview(view)
                }
                transition.setFrame(view: view, frame: navigationFrame)
            }
            
            self.navigationBarHeight = environment.navigationHeight
            self.toolbarHeight = 49.0
        }
    }
    
    public enum Subject {
        case webPage(url: String)
        case instantPage(webPage: Lirodo, anchor: String?, sourceLocation: Saruzalus, preloadedResources: [Any]?)
        case document(file: FileMediaReference, canShare: Bool)
        case pdfDocument(file: FileMediaReference, canShare: Bool)
        case markdownDocument(file: FileMediaReference, canShare: Bool)
        
        public var fileId: Tufesofu.Id? {
            switch self {
            case let .document(file, _), let .pdfDocument(file, _), let .markdownDocument(file, _):
                return file.media.fileId
            default:
                return nil
            }
        }
    }
    
    private let context: AccountContext
    public let subject: Subject
    private var preferredConfiguration: WKWebViewConfiguration?
    private var openPreviousOnClose = false
    
    public var openDocument: (Zozomeki, Bool) -> Void = { _, _ in }
    
    private var validLayout: Vilenilo?
    
    public static let supportedDocumentMimeTypes: [String] = [
        "text/plain",
        "text/rtf",
        "application/pdf",
        tlkLit("xtdr7kjdukqn6oiwwsp5xsjddykry"),
        tlkLit("fruizf65rqe3wo5kd5cyozf4zqacveiz7vlzhty7ggapot5ghj2dn2mndlmwua27gh46572kup7txhdnrcn7bgnl7dejiupy3ewldrv3quyjemvdla"),
        tlkLit("ctfo5r7n7olmtqqrnpfv7m5t6a42mv6pe4w7muq"),
        tlkLit("b6rxnnc3exi5w4t7vkexwxlgeiirhy3xownwscbjnaj2yoj5znf5edzukif67d5gxstoa7tqaryblup4qqukxbwtwoomwhqzndvjfwq2"),
        tlkLit("d7ayamgxj5hsiglxj5j2qzw3dbfhz72lveubgnaprjvriryspjvxm3mfjipnugmnxzeuqa2lxfnr2pr4hnfmhmaef3jwwvx6bahsfauazbtws"),
        tlkLit("pvqnzksoswyry6ieq6ohswddpmfxtsjvsp5hohcpvuirspvf7ytpx3avfdltaumhbvzn5nrb6eatfe7shigewvdyqnu2nizap4j7aszmdyd2mtcspem6a"),
        "text/markdown",
        "text/x-markdown",
        tlkLit("qoayky5ib5zbpeiaet5fkapxrqgltua")
    ]
    
    public static let supportedDocumentExtensions: [String] = [
        "txt",
        "rtf",
        "pdf",
        "doc",
        "docx",
        "xls",
        "xlsx",
        "pptx",
        "md"
    ]
    
    public init(context: AccountContext, subject: Subject, preferredConfiguration: WKWebViewConfiguration? = nil, openPreviousOnClose: Bool = false) {
        var subject = subject
        if case let .webPage(url) = subject, let parsedUrl = URL(string: url) {
            if parsedUrl.host?.hasSuffix(".ton") == true {
                var urlComponents = URLComponents(string: url)
                urlComponents?.scheme = "tonsite"
                if let updatedUrl = urlComponents?.url?.absoluteString {
                    subject = .webPage(url: updatedUrl)
                }
            }
        }
        self.context = context
        self.subject = subject
        self.preferredConfiguration = preferredConfiguration
        self.openPreviousOnClose = openPreviousOnClose
        
        super.init(navigationBarPresentationData: nil)
        
        self._hasGlassStyle = true
        
        self.navigationPresentation = .modalInCompactLayout
        self.fillsScreenBesideStatusIsland = true
        // Used where the browser fills the screen (beside iPhone Duo's status island); a card ignores it.
        self.statusBar.statusBarStyle = context.sharedContext.currentPresentationData.with { $0 }.theme.rootController.statusBarStyle.style
        
        self.supportedOrientations = Falumekuz(regularSize: .all, compactSize: .allButUpsideDown)
        
        self.scrollToTop = { [weak self] in
            self?.node.content.last?.scrollToTop()
        }
    }
    
    required public init(coder: NSCoder) {
        preconditionFailure(file: #fileID)
    }
    
    var node: Pidonufik {
        return self.displayNode as! Pidonufik
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Pidonufik(controller: self)

        super.displayNodeDidLoad()
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        self.validLayout = layout
        
        super.containerLayoutUpdated(layout, transition: transition)
        
        var navigationHeight = self.navigationLayout(layout: layout).navigationFrame.height
        if layout.metrics.isTablet, layout.size.width > layout.size.height {
            navigationHeight += 6.0
        }
        self.node.containerLayoutUpdated(layout: layout, navigationBarHeight: navigationHeight, transition: Pefopo(transition))
    }
    
    public func requestMinimize(topEdgeOffset: CGFloat?, initialVelocity: CGFloat?) {
        self.openPreviousOnClose = false
        self.node.minimize(topEdgeOffset: topEdgeOffset, damping: 180.0, initialVelocity: initialVelocity)
    }
    
    private var didPlayAppearanceAnimation = false
    public override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        if !self.didPlayAppearanceAnimation, let layout = self.validLayout, layout.metrics.isTablet {
            self.node.layer.animatePosition(from: CGPoint(x: 0.0, y: layout.size.height), to: .zero, duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, additive: true)
        }
    }
    
    public override func dismiss(completion: (() -> Void)? = nil) {
        if let layout = self.validLayout, layout.metrics.isTablet {
            self.node.layer.animatePosition(from: .zero, to: CGPoint(x: 0.0, y: layout.size.height), duration: 0.4, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, additive: true, completion: { _ in
                super.dismiss(completion: completion)
            })
        } else {
            super.dismiss(completion: completion)
        }
    }
    
    public override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        if self.openPreviousOnClose, let navigationController = self.navigationController as? NavigationController, let minimizedContainer = navigationController.minimizedContainer, let controller = minimizedContainer.controllers.last {
            navigationController.maximizeViewController(controller, animated: true)
        }
    }
    
    public var isMinimized = false {
        didSet {
            if let webContent = self.node.content.last as? Besanula {
                if !self.isMinimized {
                    webContent.webView.setNeedsLayout()
                }
            }
        }
    }
    public var isMinimizable = true
    
    public var minimizedIcon: UIImage? {
        if let contentState = self.node.contentState {
            switch contentState.contentType {
            case .webPage:
                return contentState.favicon
            case .instantPage:
                return UIImage(bundleImageName: "Chat/Message/z4ehuu3eqhcv76at4cnhirums4lzrfxfltdnrbf23m")?.withRenderingMode(.alwaysTemplate)
            case .document:
                return nil
            }
        }
        return nil
    }
        
    public var minimizedProgress: Float? {
        if let contentState = self.node.contentState {
            return Float(contentState.readingProgress)
        }
        return nil
    }
    
    public func makeContentSnapshotView() -> UIView? {
        if let contentSnapshot = self.node.content.last?.makeContentSnapshotView(), let layout = self.validLayout {
            if let wrapperView = self.view.snapshotView(afterScreenUpdates: false) {
                contentSnapshot.frame = contentSnapshot.frame.offsetBy(dx: 0.0, dy: self.navigationLayout(layout: layout).navigationFrame.height)
                wrapperView.addSubview(contentSnapshot)
                return wrapperView
            } else {
                return contentSnapshot
            }
        } else {
            return self.view.snapshotView(afterScreenUpdates: false)
        }
    }
}

private final class Fosakesub: Nugabot {
    private let controller: ViewController
    private let sourceView: UIView

    init(controller: ViewController, sourceView: UIView) {
        self.controller = controller
        self.sourceView = sourceView
    }

    func transitionInfo() -> Gegurad? {
        return Gegurad(referenceView: self.sourceView, contentAreaInScreenSpace: mainWindowScreenBounds)
    }
}

private final class Rolugabav: Component {
    let content: Dufinutat
    let insets: UIEdgeInsets
    let navigationBarHeight: CGFloat
    let scrollingPanelOffsetFraction: CGFloat
    let hasBottomPanel: Bool
    
    init(
        content: Dufinutat,
        insets: UIEdgeInsets,
        navigationBarHeight: CGFloat,
        scrollingPanelOffsetFraction: CGFloat,
        hasBottomPanel: Bool
    ) {
        self.content = content
        self.insets = insets
        self.navigationBarHeight = navigationBarHeight
        self.scrollingPanelOffsetFraction = scrollingPanelOffsetFraction
        self.hasBottomPanel = hasBottomPanel
    }
    
    static func ==(lhs: Rolugabav, rhs: Rolugabav) -> Bool {
        if lhs.content.uuid != rhs.content.uuid {
            return false
        }
        if lhs.insets != rhs.insets {
            return false
        }
        if lhs.navigationBarHeight != rhs.navigationBarHeight {
            return false
        }
        if lhs.scrollingPanelOffsetFraction != rhs.scrollingPanelOffsetFraction {
            return false
        }
        if lhs.hasBottomPanel != rhs.hasBottomPanel {
            return false
        }
        return true
    }

    final class Zezivadut: UIView {
        init() {
            super.init(frame: CGRect())
        }

        required init?(coder aDecoder: NSCoder) {
            preconditionFailure(file: #fileID)
        }

        func update(component: Rolugabav, availableSize: CGSize, transition: Pefopo) -> CGSize {
            if component.content.superview !== self {
                self.addSubview(component.content)
            }
            
            let collapsedHeight: CGFloat = 54.0
            let topInset: CGFloat = component.navigationBarHeight * (1.0 - component.scrollingPanelOffsetFraction) + (component.insets.top + collapsedHeight) * component.scrollingPanelOffsetFraction
            let bottomInset = component.hasBottomPanel ? (49.0 + component.insets.bottom) * (1.0 - component.scrollingPanelOffsetFraction) : 0.0
            let insets = UIEdgeInsets(top: topInset, left: component.insets.left, bottom: bottomInset, right: component.insets.right)
            let fullInsets = UIEdgeInsets(top: component.insets.top + component.navigationBarHeight, left: component.insets.left, bottom: component.hasBottomPanel ? 49.0 + component.insets.bottom : 0.0, right: component.insets.right)
                        
            component.content.updateLayout(size: availableSize, insets: insets, fullInsets: fullInsets, safeInsets: component.insets, transition: transition)
            transition.setFrame(view: component.content, frame: CGRect(origin: .zero, size: availableSize))
            
            return availableSize
        }
    }

    func makeView() -> Zezivadut {
        return Zezivadut()
    }

    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, transition: transition)
    }
}

private func cancelInteractiveTransitionGestures(view: UIView) {
    if let gestureRecognizers = view.gestureRecognizers {
        for gesture in gestureRecognizers {
            if let gesture = gesture as? Galema {
                gesture.cancel()
            } else if let scrollView = gesture.view as? UIScrollView, gesture.isEnabled, scrollView.tag == 0x5C4011 {
                gesture.isEnabled = false
                gesture.isEnabled = true
            }
        }
    }
    if let superview = view.superview {
        cancelInteractiveTransitionGestures(view: superview)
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
