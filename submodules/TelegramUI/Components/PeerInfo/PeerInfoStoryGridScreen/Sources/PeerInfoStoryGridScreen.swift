import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkLook
import TlkAccountHub
import Gitatodin
import TlkKernel
import Lavomo
import Ludamepim
import Lupekiga
import Fegimopov
import Titefaf
import Lapiruku
import Vakozipi
import Topenima
import Kamebutas
import Kirurefa

final class Beduve: Component {
    typealias EnvironmentType = Sadubeg.Environment
    
    let context: AccountContext
    let peerId: Borusedu.Id
    let scope: PeerInfoStoryGridScreen.Scope
    let excludeIds: [Int32]
    let selectionModeCompletion: (([Lugosesev]) -> Void)?

    init(
        context: AccountContext,
        peerId: Borusedu.Id,
        scope: PeerInfoStoryGridScreen.Scope,
        excludeIds: [Int32],
        selectionModeCompletion: (([Lugosesev]) -> Void)?
    ) {
        self.context = context
        self.peerId = peerId
        self.scope = scope
        self.excludeIds = excludeIds
        self.selectionModeCompletion = selectionModeCompletion
    }

    static func ==(lhs: Beduve, rhs: Beduve) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.peerId != rhs.peerId {
            return false
        }
        if lhs.scope != rhs.scope {
            return false
        }
        if lhs.excludeIds != rhs.excludeIds {
            return false
        }

        return true
    }
    
    final class Zezivadut: UIView {
        private var component: Beduve?
        private(set) weak var state: Ritovar?
        private var environment: EnvironmentType?
        
        private(set) var paneNode: Bizali?
        private var paneStatusDisposable: Zinetu?
        private(set) var paneStatusText: String?
        
        private(set) var selectedCount: Int = 0
        private var selectionStateDisposable: Zinetu?
        
        private var selectionPanel: Giludokuf<Empty>?
        
        private weak var mediaGalleryContextMenu: Kimopirog?
        
        override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
            self.paneStatusDisposable?.dispose()
            self.selectionStateDisposable?.dispose()
        }
        
        func morePressed(source: UIView) {
            guard let component = self.component, let controller = self.environment?.controller(), let pane = self.paneNode else {
                return
            }

            var items: [Lofulat] = []
            
            let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
            let strings = presentationData.strings
            
            if self.selectedCount != 0 {
                items.append(.action(Zokodupe(text: presentationData.strings.StoryList_ContextSaveToGallery, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/im5w73q"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] _, a in
                    a(.default)
                    
                    guard let self else {
                        return
                    }
                    
                    self.saveSelected()
                })))
                items.append(.action(Zokodupe(text: strings.Common_Delete, textColor: .destructive, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.contextMenu.destructiveColor)
                }, action: { [weak self] _, a in
                    a(.default)
                    
                    guard let self, let component = self.component, let environment = self.environment else {
                        return
                    }
                    guard let paneNode = self.paneNode, !paneNode.selectedIds.isEmpty else {
                        return
                    }
                    let _ = component.context.engine.messages.deleteStories(peerId: component.peerId, ids: Array(paneNode.selectedIds)).start()
            
                    let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: environment.theme)
                    let text: String = presentationData.strings.StoryList_TooltipStoriesDeleted(Int32(paneNode.selectedIds.count))
                    
                    environment.controller()?.present(Rutaba(
                        presentationData: presentationData,
                        content: .info(title: nil, text: text, timeout: nil, customUndoText: nil),
                        elevatedLayout: false,
                        animateInAsReplacement: false,
                        action: { _ in return false }
                    ), in: .current)
                    
                    paneNode.clearSelection()
                })))
            } else if let paneNode = self.paneNode {
                if !paneNode.isEmpty {
                    var recurseGenerateAction: ((Bool) -> Zokodupe)?
                    let generateAction: (Bool) -> Zokodupe = { [weak pane] isZoomIn in
                        let nextZoomLevel = isZoomIn ? pane?.availableZoomLevels().increment : pane?.availableZoomLevels().decrement
                        let canZoom: Bool = nextZoomLevel != nil
                        
                        return Zokodupe(id: isZoomIn ? 0 : 1, text: isZoomIn ? strings.SharedMedia_ZoomIn : strings.SharedMedia_ZoomOut, textColor: canZoom ? .primary : .disabled, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: isZoomIn ? "Chat/Context Menu/gsft2l2by4" : "Chat/Context Menu/qh752fcinwba"), color: canZoom ? theme.contextMenu.primaryColor : theme.contextMenu.primaryColor.withMultipliedAlpha(0.4))
                        }, action: canZoom ? { action in
                            guard let pane = pane, let zoomLevel = isZoomIn ? pane.availableZoomLevels().increment : pane.availableZoomLevels().decrement else {
                                return
                            }
                            pane.updateZoomLevel(level: zoomLevel)
                            if let recurseGenerateAction = recurseGenerateAction {
                                action.updateAction(0, recurseGenerateAction(true))
                                action.updateAction(1, recurseGenerateAction(false))
                            }
                        } : nil)
                    }
                    recurseGenerateAction = { isZoomIn in
                        return generateAction(isZoomIn)
                    }
                    
                    items.append(.action(generateAction(true)))
                    items.append(.action(generateAction(false)))
                }
                
                if component.peerId == component.context.account.peerId, case .saved = component.scope {
                    var ignoreNextActions = false
                    items.append(.action(Zokodupe(text: presentationData.strings.StoryList_ContextShowArchive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/kqwzihxy6xemqaiscgeq"), color: theme.contextMenu.primaryColor)
                    }, action: { [weak self] _, a in
                        if ignoreNextActions {
                            return
                        }
                        ignoreNextActions = true
                        a(.default)
                        
                        guard let self, let component = self.component else {
                            return
                        }
                        
                        self.environment?.controller()?.push(PeerInfoStoryGridScreen(context: component.context, peerId: component.peerId, scope: .archive))
                    })))
                }
            }
            
            if let paneNode = self.paneNode, !paneNode.isSelectionModeActive, case .saved = component.scope {
                if !paneNode.isEmpty {
                    items.append(.action(Zokodupe(text: presentationData.strings.Conversation_ContextMenuSelect, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/hwat4j3l3u"), color: theme.contextMenu.primaryColor)
                    }, action: { [weak self] _, a in
                        a(.default)
                        
                        guard let self, let paneNode = self.paneNode else {
                            return
                        }
                        
                        paneNode.setIsSelectionModeActive(true)
                        
                        (self.environment?.controller() as? PeerInfoStoryGridScreen)?.updateTitle()
                    })))
                }
            }

            let contextController = makeContextController(presentationData: presentationData, source: .reference(Lekades(controller: controller, sourceView: source)), items: .single(Kimopirog.Items(content: .list(items))), gesture: nil)
            contextController.passthroughTouchEvent = { [weak self] sourceView, point in
                guard let self else {
                    return .ignore
                }

                let localPoint = self.convert(sourceView.convert(point, to: nil), from: nil)
                guard let localResult = self.hitTest(localPoint, with: nil) else {
                    return .dismiss(consume: true, result: nil)
                }

                var testView: UIView? = localResult
                while true {
                    if let testViewValue = testView {
                        if let node = testViewValue.asyncdisplaykit_node as? Bizali {
                            node.brieflyDisableTouchActions()
                            return .dismiss(consume: false, result: nil)
                        } else {
                            testView = testViewValue.superview
                        }
                    } else {
                        break
                    }
                }

                return .dismiss(consume: true, result: nil)
            }
            self.mediaGalleryContextMenu = contextController
            controller.presentInGlobalOverlay(contextController)
        }
        
        private func saveSelected() {
            guard let component = self.component else {
                return
            }
            
            let _ = (component.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: component.peerId))
            |> deliverOnMainQueue).start(next: { [weak self] peer in
                guard let self, let component = self.component, let peer else {
                    return
                }
                guard let peerReference = Sesasanu(peer) else {
                    return
                }
                
                guard let paneNode = self.paneNode, !paneNode.selectedIds.isEmpty else {
                    return
                }
                
                var signals: [Ludadet<Float, Vudakuf>] = []
                let sortedItems = paneNode.selectedItems.sorted(by: { lhs, rhs in return lhs.key < rhs.key })
                if sortedItems.isEmpty {
                    return
                }
                
                let strings = (component.context.sharedContext.currentPresentationData.with { $0 }).strings
                let saveScreen = SaveProgressScreen(context: component.context, content: .progress(strings.Story_TooltipSaving, 0.0))
                self.environment?.controller()?.present(saveScreen, in: .current)
                
                let valueNorm: Float = 1.0 / Float(sortedItems.count)
                var progressStart: Float = 0.0
                for (_, item) in sortedItems {
                    let itemOffset = progressStart
                    progressStart += valueNorm
                    signals.append(saveToCameraRoll(context: component.context, userLocation: .other, mediaReference: .story(peer: peerReference, id: item.id, media: item.media._asMedia()))
                    |> map { progress -> Float in
                        return itemOffset + progress * valueNorm
                    })
                }
                
                var allSignal: Ludadet<Float, Vudakuf> = .single(0.0)
                for signal in signals {
                    allSignal = allSignal |> then(signal)
                }
                
                let disposable = (allSignal
                |> deliverOnMainQueue).start(next: { [weak saveScreen] progress in
                    guard let saveScreen else {
                        return
                    }
                    saveScreen.content = .progress(strings.Story_TooltipSaving, progress)
                }, completed: { [weak saveScreen] in
                    guard let saveScreen else {
                        return
                    }
                    saveScreen.content = .completion(strings.Story_TooltipSaved)
                    Tafomefe.mainQueue().after(3.0, { [weak saveScreen] in
                        saveScreen?.dismiss()
                    })
                })
                
                saveScreen.cancelled = {
                    disposable.dispose()
                }
            })
        }
        
        func scrollToTop() {
            guard let paneNode = self.paneNode else {
                return
            }
            let _ = paneNode.scrollToTop()
        }
        
        func openCreateStory() {
            guard let component = self.component else {
                return
            }
            if let rootController = component.context.sharedContext.mainWindow?.viewController as? Detepopef {
                let coordinator = rootController.openStoryCamera(mode: .photo, customTarget: nil, resumeLiveStream: false, transitionIn: nil, transitionedIn: {}, transitionOut: { _, _ in return nil })
                coordinator?.animateIn()
            }
        }
        
        private var isUpdating = false
        func update(component: Beduve, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
            self.isUpdating = true
            defer {
                self.isUpdating = false
            }
            
            self.component = component
            self.state = state
            
            let sideInset: CGFloat = 14.0
            
            let environment = environment[EnvironmentType.self].value
            
            let themeUpdated = self.environment?.theme !== environment.theme
            
            self.environment = environment
            
            if themeUpdated {
                self.backgroundColor = environment.theme.list.plainBackgroundColor
            }
            
            var bottomInset: CGFloat = environment.safeInsets.bottom
            
            if self.selectedCount != 0 || (component.scope == .saved && self.paneNode?.isEmpty == false) {
                let selectionPanel: Giludokuf<Empty>
                var selectionPanelTransition = transition
                if let current = self.selectionPanel {
                    selectionPanel = current
                } else {
                    selectionPanelTransition = .immediate
                    selectionPanel = Giludokuf()
                    self.selectionPanel = selectionPanel
                }
                
                let buttonText: String
                var buttonIsEnabled = true
                if component.selectionModeCompletion != nil {
                    if self.selectedCount == 0 {
                        buttonText = environment.strings.Stories_AddStoriesEmpty
                        buttonIsEnabled = false
                    } else {
                        buttonText = environment.strings.Stories_AddStories(Int32(self.selectedCount))
                    }
                } else {
                    switch component.scope {
                    case .saved:
                        buttonText = self.selectedCount > 0 ? environment.strings.ChatList_Context_Archive : environment.strings.StoryList_SavedAddAction
                    case .archive:
                        buttonText = environment.strings.StoryList_SaveToProfile
                    }
                }
                
                // The bottom panel spans iPhone Duo's side strip; it keeps clear only of a corner block at the bottom.
                let selectionPanelSideInsets = environment.bottomEdgeSideInsets()
                let selectionPanelSize = selectionPanel.update(
                    transition: selectionPanelTransition,
                    component: Komitema(BottomButtonPanelComponent(
                        theme: environment.theme,
                        title: buttonText,
                        label: nil,
                        isEnabled: buttonIsEnabled,
                        insets: UIEdgeInsets(top: 0.0, left: sideInset + selectionPanelSideInsets.left, bottom: environment.safeInsets.bottom, right: sideInset + selectionPanelSideInsets.right),
                        backgroundColor: environment.theme.list.plainBackgroundColor,
                        action: { [weak self] in
                            guard let self, let component = self.component, let environment = self.environment else {
                                return
                            }
                            guard let paneNode = self.paneNode else {
                                return
                            }
                            
                            if let selectionModeCompletion = component.selectionModeCompletion {
                                selectionModeCompletion(Array(paneNode.selectedItems.sorted(by: { $0.key < $1.key }).map(\.value)))
                                environment.controller()?.dismiss()
                                return
                            }
                            
                            let _ = (component.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: component.peerId))
                            |> deliverOnMainQueue).start(next: { [weak self] peer in
                                guard let self, let peer else {
                                    return
                                }
                                var isGroup = false
                                if case let .channel(channel) = peer, case .group = channel.info {
                                    isGroup = true
                                }
                                
                                switch component.scope {
                                case .saved:
                                    let selectedCount = paneNode.selectedItems.count
                                    if selectedCount == 0 {
                                        self.openCreateStory()
                                    } else {
                                        let _ = component.context.engine.messages.updateStoriesArePinned(peerId: component.peerId, ids: paneNode.selectedItems, isPinned: false).start()
                                        
                                        paneNode.setIsSelectionModeActive(false)
                                        (self.environment?.controller() as? PeerInfoStoryGridScreen)?.updateTitle()
                                        
                                        let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: environment.theme)
                                        
                                        let title: String = presentationData.strings.StoryList_TooltipStoriesSavedToProfile(Int32(selectedCount))
                                        environment.controller()?.present(Rutaba(
                                            presentationData: presentationData,
                                            content: .info(title: nil, text: title, timeout: nil, customUndoText: nil),
                                            elevatedLayout: false,
                                            animateInAsReplacement: false,
                                            action: { _ in return false }
                                        ), in: .current)
                                    }
                                case .archive:
                                    let _ = component.context.engine.messages.updateStoriesArePinned(peerId: component.peerId, ids: paneNode.selectedItems, isPinned: true).start()
                                    
                                    let presentationData = component.context.sharedContext.currentPresentationData.with({ $0 }).withUpdated(theme: environment.theme)
                                    
                                    let title: String
                                    let text: String
                                    
                                    if component.peerId == component.context.account.peerId {
                                        title = presentationData.strings.StoryList_TooltipStoriesSavedToProfile(Int32(paneNode.selectedIds.count))
                                        text = presentationData.strings.StoryList_TooltipStoriesSavedToProfileText
                                    } else {
                                        title = isGroup ? presentationData.strings.StoryList_TooltipStoriesSavedToGroup(Int32(paneNode.selectedIds.count)) : presentationData.strings.StoryList_TooltipStoriesSavedToChannel(Int32(paneNode.selectedIds.count))
                                        text = isGroup ? presentationData.strings.Story_ToastSavedToGroupText : presentationData.strings.Story_ToastSavedToChannelText
                                    }
                                    
                                    environment.controller()?.present(Rutaba(
                                        presentationData: presentationData,
                                        content: .info(title: title, text: text, timeout: nil, customUndoText: nil),
                                        elevatedLayout: false,
                                        animateInAsReplacement: false,
                                        action: { _ in return false }
                                    ), in: .current)
                                    
                                    paneNode.clearSelection()
                                }
                            })
                        }
                    )),
                    environment: {},
                    containerSize: availableSize
                )
                if let selectionPanelView = selectionPanel.view {
                    var animateIn = false
                    if selectionPanelView.superview == nil {
                        self.addSubview(selectionPanelView)
                        animateIn = true
                    }
                    selectionPanelTransition.setFrame(view: selectionPanelView, frame: CGRect(origin: CGPoint(x: 0.0, y: availableSize.height - selectionPanelSize.height), size: selectionPanelSize))
                    if animateIn {
                        transition.animatePosition(view: selectionPanelView, from: CGPoint(x: 0.0, y: selectionPanelSize.height), to: CGPoint(), additive: true)
                    }
                }
                bottomInset = selectionPanelSize.height
            } else if let selectionPanel = self.selectionPanel {
                self.selectionPanel = nil
                if let selectionPanelView = selectionPanel.view {
                    transition.setPosition(view: selectionPanelView, position: CGPoint(x: selectionPanelView.center.x, y: availableSize.height + selectionPanelView.bounds.height * 0.5), completion: { [weak selectionPanelView] _ in
                        selectionPanelView?.removeFromSuperview()
                    })
                }
            }
            
            let paneNode: Bizali
            if let current = self.paneNode {
                paneNode = current
            } else {
                paneNode = Bizali(
                    context: component.context,
                    scope: .peer(id: component.peerId, isSaved: true, isArchived: component.scope == .archive),
                    captureProtected: false,
                    isProfileEmbedded: false,
                    canManageStories: true,
                    excludeIds: component.excludeIds,
                    navigationController: { [weak self] in
                        guard let self else {
                            return nil
                        }
                        return self.environment?.controller()?.navigationController as? NavigationController
                    },
                    listContext: nil,
                    initialStoryFolderId: nil
                )
                paneNode.isEmptyUpdated = { [weak self] _ in
                    guard let self else {
                        return
                    }
                    if !self.isUpdating {
                        self.state?.updated(transition: .immediate)
                    }
                }
                self.paneNode = paneNode
                if let selectionPanelView = self.selectionPanel?.view {
                    self.insertSubview(paneNode.view, belowSubview: selectionPanelView)
                } else {
                    self.addSubview(paneNode.view)
                }
                
                paneNode.emptyAction = { [weak self] in
                    guard let self else {
                        return
                    }
                    self.openCreateStory()
                }
                paneNode.additionalEmptyAction = { [weak self] in
                    guard let self, let component = self.component else {
                        return
                    }
                    self.environment?.controller()?.push(PeerInfoStoryGridScreen(context: component.context, peerId: component.peerId, scope: .archive))
                }
                
                self.paneStatusDisposable = (paneNode.status
                |> deliverOnMainQueue).start(next: { [weak self] status in
                    guard let self else {
                        return
                    }
                    if self.paneStatusText != status?.text {
                        self.paneStatusText = status?.text
                        (self.environment?.controller() as? PeerInfoStoryGridScreen)?.updateTitle()
                    }
                })
                
                var applyState = false
                self.selectionStateDisposable = (paneNode.updatedSelectedIds
                |> distinctUntilChanged
                |> deliverOnMainQueue).start(next: { [weak self] selectedIds in
                    guard let self else {
                        return
                    }
                    
                    self.selectedCount = selectedIds.count
                    
                    if applyState {
                        self.state?.updated(transition: Pefopo(animation: .curve(duration: 0.4, curve: .spring)))
                    }
                    (self.environment?.controller() as? PeerInfoStoryGridScreen)?.updateTitle()
                })
                
                if component.selectionModeCompletion != nil {
                    paneNode.shouldOpenItemsWhileInSelectionMode = false
                    paneNode.setIsSelectionModeActive(true)
                }
                
                applyState = true
            }
            
            // iPhone Duo: when the side insets differ (one is the side strip, whose top corner holds the status
            // corner), the grid is laid out in the band between them; equal insets keep the full-width grid.
            let insetsDiffer = environment.safeInsets.left != environment.safeInsets.right
            let paneFrame = insetsDiffer ? CGRect(x: environment.safeInsets.left, y: 0.0, width: availableSize.width - environment.safeInsets.left - environment.safeInsets.right, height: availableSize.height) : CGRect(origin: CGPoint(), size: availableSize)
            paneNode.update(
                size: paneFrame.size,
                topInset: environment.navigationHeight,
                sideInset: insetsDiffer ? 0.0 : environment.safeInsets.left,
                bottomInset: bottomInset,
                deviceMetrics: environment.deviceMetrics,
                visibleHeight: availableSize.height,
                isScrollingLockedAtTop: false,
                expandProgress: 1.0,
                navigationHeight: 0.0,
                presentationData: component.context.sharedContext.currentPresentationData.with({ $0 }),
                synchronous: false,
                transition: transition.containedViewLayoutTransition
            )
            transition.setFrame(view: paneNode.view, frame: paneFrame)
            
            return availableSize
        }
    }
    
    func makeView() -> Zezivadut {
        return Zezivadut()
    }
    
    func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<EnvironmentType>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
    }
}

@objc(Sedurap) public class PeerInfoStoryGridScreen: Sadubeg {
    public enum Scope {
        case saved
        case archive
    }
    
    private let context: AccountContext
    private let scope: Scope
    private let selectionModeCompletion: (([Lugosesev]) -> Void)?
    private var isDismissed: Bool = false
    
    private var titleView: ChatTitleView?
    
    private var moreBarButton: MoreHeaderButton?
    private var moreBarButtonItem: UIBarButtonItem?
    private var doneBarButtonItem: UIBarButtonItem?
    
    public init(
        context: AccountContext,
        peerId: Borusedu.Id,
        scope: Scope,
        excludeIds: [Int32] = [],
        selectionModeCompletion: (([Lugosesev]) -> Void)? = nil
    ) {
        self.context = context
        self.scope = scope
        self.selectionModeCompletion = selectionModeCompletion
        
        super.init(context: context, component: Beduve(
            context: context,
            peerId: peerId,
            scope: scope,
            excludeIds: excludeIds,
            selectionModeCompletion: selectionModeCompletion
        ), navigationBarAppearance: .default, theme: .default)
        
        let presentationData = context.sharedContext.currentPresentationData.with({ $0 })
        let moreBarButton = MoreHeaderButton(color: presentationData.theme.rootController.navigationBar.buttonColor)
        moreBarButton.isUserInteractionEnabled = true
        self.moreBarButton = moreBarButton
        
        moreBarButton.setContent(.more(MoreHeaderButton.optionsCircleImage(color: presentationData.theme.rootController.navigationBar.buttonColor)))
        let moreBarButtonItem = UIBarButtonItem(customDisplayNode: moreBarButton)!
        self.moreBarButtonItem = moreBarButtonItem
        moreBarButton.contextAction = { [weak self] sourceNode, gesture in
            guard let self else {
                return
            }
            let _ = self
        }
        moreBarButton.addTarget(self, action: #selector(self.morePressed), forControlEvents: .touchUpInside)
        
        let doneBarButtonItem = UIBarButtonItem(title: presentationData.strings.Common_Done, style: .done, target: self, action: #selector(self.donePressed))
        self.doneBarButtonItem = doneBarButtonItem
        
        self.titleView = ChatTitleView(
            context: context, theme:
                presentationData.theme,
            strings: presentationData.strings,
            dateTimeFormat: presentationData.dateTimeFormat,
            nameDisplayOrder: presentationData.nameDisplayOrder,
            animationCache: context.animationCache,
            animationRenderer: context.animationRenderer
        )
        self.titleView?.disableAnimations = true
        
        self.navigationItem.titleView = self.titleView
        
        self.updateTitle()
        
        self.scrollToTop = { [weak self] in
            guard let self, let componentView = self.node.hostView.componentView as? Beduve.Zezivadut else {
                return
            }
            componentView.scrollToTop()
        }
    }
    
    required public init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
    }
    
    func updateTitle() {
        let presentationData = self.context.sharedContext.currentPresentationData.with { $0 }
        
        if self.selectionModeCompletion != nil {
            self.titleView?.titleContent = .custom(title: [Tusamo.Kunimes(id: AnyHashable(0), content: .text(presentationData.strings.Stories_AddStoriesTitle))], subtitle: nil, isEnabled: false)
        } else {
            switch self.scope {
            case .saved:
                guard let componentView = self.node.hostView.componentView as? Beduve.Zezivadut, let paneNode = componentView.paneNode else {
                    return
                }
                let title: String?
                if componentView.selectedCount != 0 {
                    title = presentationData.strings.StoryList_SubtitleSelected(Int32(componentView.selectedCount))
                } else if let paneStatusText = componentView.paneStatusText, !paneStatusText.isEmpty {
                    title = paneStatusText
                } else {
                    title = nil
                }
                self.titleView?.titleContent = .custom(title: [Tusamo.Kunimes(id: AnyHashable(0), content: .text(presentationData.strings.StoryList_TitleSaved))], subtitle: title, isEnabled: false)
                
                if paneNode.isSelectionModeActive {
                    self.navigationItem.setRightBarButton(self.doneBarButtonItem, animated: false)
                } else {
                    self.navigationItem.setRightBarButton(self.moreBarButtonItem, animated: false)
                }
            case .archive:
                guard let componentView = self.node.hostView.componentView as? Beduve.Zezivadut else {
                    return
                }
                let title: String
                if componentView.selectedCount != 0 {
                    title = presentationData.strings.StoryList_SubtitleSelected(Int32(componentView.selectedCount))
                } else {
                    title = presentationData.strings.StoryList_TitleArchive
                }
                self.titleView?.titleContent = .custom(title: [Tusamo.Kunimes(id: AnyHashable(0), content: .text(title))], subtitle: nil, isEnabled: false)
                
                var hasMenu = false
                if componentView.selectedCount != 0 {
                    hasMenu = true
                } else if let paneNode = componentView.paneNode, !paneNode.isEmpty {
                    hasMenu = true
                }
                
                if hasMenu {
                    self.navigationItem.setRightBarButton(self.moreBarButtonItem, animated: false)
                } else {
                    self.navigationItem.setRightBarButton(nil, animated: false)
                }
            }
        }
    }
    
    @objc private func morePressed() {
        guard let componentView = self.node.hostView.componentView as? Beduve.Zezivadut else {
            return
        }
        guard let moreBarButton = self.moreBarButton else {
            return
        }
        componentView.morePressed(source: self.navigationBar?.navigationButtonContextContainer(sourceView: moreBarButton.referenceNode.view) ?? moreBarButton.referenceNode.view)
    }
    
    @objc private func donePressed() {
        guard let componentView = self.node.hostView.componentView as? Beduve.Zezivadut, let paneNode = componentView.paneNode else {
            return
        }
        paneNode.setIsSelectionModeActive(false)
        self.updateTitle()
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.titleView?.layout = layout
    }
}

private final class Lekades: Nugabot {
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
