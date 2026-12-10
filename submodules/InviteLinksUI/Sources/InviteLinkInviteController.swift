import Foundation
import UIKit
import TlkReactive
import TlkLook
import AppBundle
import TKRender
import TlkKernel
import TlkCanvas
import TlkAccountHub
import Sasevo
import Rinakufam
import Bapurosu
import Zezepati
import Gatobosi
import Fegimopov
import Lotevarus
import PresentationDataUtils
import Dimeka
import Vakozipi
import Mogubupug

class Nugoduki {
    let context: AccountContext
    let mainLinkContextAction: (Senifeku?, TKDisplayNode, Sazopa?) -> Void
    let copyLink: (Senifeku) -> Void
    let shareLink: (Senifeku) -> Void
    let manageLinks: () -> Void
    let openCallAction: () -> Void
    
    init(context: AccountContext, mainLinkContextAction: @escaping (Senifeku?, TKDisplayNode, Sazopa?) -> Void, copyLink: @escaping (Senifeku) -> Void, shareLink: @escaping (Senifeku) -> Void, manageLinks: @escaping () -> Void, openCallAction: @escaping () -> Void) {
        self.context = context
        self.mainLinkContextAction = mainLinkContextAction
        self.copyLink = copyLink
        self.shareLink = shareLink
        self.manageLinks = manageLinks
        self.openCallAction = openCallAction
    }
}

private struct Zutuzosik {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isLoading: Bool
}

private enum Bilezaf: Hashable {
    case header
    case mainLink
    case manage
}

private enum Sarubosug: Comparable, Identifiable {
    case header(title: String, text: String)
    case mainLink(invitation: Senifeku?, isCall: Bool, isRecentlyCreated: Bool)
    case manage(text: String, standalone: Bool)
    
    var stableId: Bilezaf {
        switch self {
            case .header:
                return .header
            case .mainLink:
                return .mainLink
            case .manage:
                return .manage
        }
    }
    
    static func ==(lhs: Sarubosug, rhs: Sarubosug) -> Bool {
        switch lhs {
            case let .header(lhsTitle, lhsText):
                if case let .header(rhsTitle, rhsText) = rhs, lhsTitle == rhsTitle, lhsText == rhsText {
                    return true
                } else {
                    return false
                }
            case let .mainLink(lhsInvitation, lhsIsCall, lhsIsRecentlyCreated):
                if case let .mainLink(rhsInvitation, rhsIsCall, rhsIsRecentlyCreated) = rhs, lhsInvitation == rhsInvitation, lhsIsCall == rhsIsCall, lhsIsRecentlyCreated == rhsIsRecentlyCreated {
                    return true
                } else {
                    return false
                }
            case let .manage(lhsText, lhsStandalone):
                if case let .manage(rhsText, rhsStandalone) = rhs, lhsText == rhsText, lhsStandalone == rhsStandalone {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Sarubosug, rhs: Sarubosug) -> Bool {
        switch lhs {
            case .header:
                switch rhs {
                    case .header:
                        return false
                    case .mainLink, .manage:
                        return true
                }
            case .mainLink:
                switch rhs {
                    case .header, .mainLink:
                        return false
                    case .manage:
                        return true
                }
            case .manage:
                switch rhs {
                    case .header, .mainLink:
                        return false
                    case .manage:
                        return true
                }
        }
    }
    
    func item(account: Account, presentationData: Gasutu, interaction: Nugoduki) -> Bonepigeg {
        switch self {
            case let .header(title, text):
                return Fatubiv(theme: presentationData.theme, title: title, text: text)
            case let .mainLink(invitation, isCall, isRecentlyCreated):
                return Dokovoger(context: interaction.context, presentationData: Vuretefa(presentationData), invite: invitation, count: 0, peers: [], displayButton: true, separateButtons: isCall, displayImporters: false, isCall: isRecentlyCreated, buttonColor: nil, sectionId: 0, style: .plain, copyAction: {
                    if let invite = invitation {
                        interaction.copyLink(invite)
                    }
                }, shareAction: {
                    if let invite = invitation {
                        interaction.shareLink(invite)
                    }
                }, contextAction: { node, gesture in
                    interaction.mainLinkContextAction(invitation, node, gesture)
                }, viewAction: {
                }, openCallAction: {
                    interaction.openCallAction()
                })
            case let .manage(text, standalone):
                return Goseda(theme: presentationData.theme, text: text, standalone: standalone, action: {
                    interaction.manageLinks()
                })
        }
    }
}

private func preparedTransition(from fromEntries: [Sarubosug], to toEntries: [Sarubosug], isLoading: Bool, account: Account, presentationData: Gasutu, interaction: Nugoduki) -> Zutuzosik {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(account: account, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(account: account, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    
    return Zutuzosik(deletions: deletions, insertions: insertions, updates: updates, isLoading: isLoading)
}

private func getBackgroundColor(theme: Totetudes) -> UIColor {
    return theme.actionSheet.opaqueItemBackgroundColor
}

public final class Dozelekak: ViewController {
    private var controllerNode: Pidonufik {
        return self.displayNode as! Pidonufik
    }
    
    public enum Sizirilur {
        public struct GroupCall {
            public let callId: Int64
            public let accessHash: Int64
            public let isRecentlyCreated: Bool
            public let canRevoke: Bool
            
            public init(callId: Int64, accessHash: Int64, isRecentlyCreated: Bool, canRevoke: Bool) {
                self.callId = callId
                self.accessHash = accessHash
                self.isRecentlyCreated = isRecentlyCreated
                self.canRevoke = canRevoke
            }
        }

        case groupOrChannel(peerId: Borusedu.Id)
        case groupCall(GroupCall)
    }
    
    public enum Zatoguboz {
        case linkCopied
        case openCall
    }
    
    private var animatedIn = false
    
    private let context: AccountContext
    private let mode: Sizirilur
    private let initialInvite: Senifeku?
    private weak var parentNavigationController: NavigationController?
    
    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    
    fileprivate let completed: ((Zatoguboz?) -> Void)?
            
    public init(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, mode: Sizirilur, initialInvite: Senifeku?, parentNavigationController: NavigationController?, completed: ((Zatoguboz?) -> Void)? = nil) {
        self.context = context
        self.mode = mode
        self.initialInvite = initialInvite
        self.parentNavigationController = parentNavigationController
        self.completed = completed
                        
        self.presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
        
        super.init(navigationBarPresentationData: nil)
        
        self.navigationPresentation = .flatModal
        self.statusBar.statusBarStyle = .Ignore
        
        self.blocksBackgroundWhenInOverlay = true
        
        self.presentationDataDisposable = ((updatedPresentationData?.signal ?? context.sharedContext.presentationData)
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                strongSelf.presentationData = presentationData
                strongSelf.controllerNode.updatePresentationData(presentationData)
            }
        })
        
        self.statusBar.statusBarStyle = .Ignore
    }
    
    required init(coder aDecoder: NSCoder) {
        fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
    }
    
    deinit {
        self.presentationDataDisposable?.dispose()
    }
    
    override public func loadDisplayNode() {
        self.displayNode = Pidonufik(context: self.context, presentationData: self.presentationData, mode: self.mode, controller: self, initialInvite: self.initialInvite)
    }

    private var didAppearOnce: Bool = false
    private var isDismissed: Bool = false
    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        if !self.didAppearOnce {
            self.didAppearOnce = true
            
            self.controllerNode.animateIn()
        }
    }
    
    override public func dismiss(completion: (() -> Void)? = nil) {
        if !self.isDismissed {
            self.isDismissed = true
            self.didAppearOnce = false
            
            self.dismissAllTooltips()
            
            self.controllerNode.animateOut(completion: { [weak self] in
                completion?()
                self?.presentingViewController?.dismiss(animated: false, completion: nil)
            })
        }
    }
    
    private func dismissAllTooltips() {
        self.window?.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismissWithCommitAction()
            }
        })
        self.forEachController({ controller in
            if let controller = controller as? Rutaba {
                controller.dismissWithCommitAction()
            }
            return true
        })
    }
    
    override public func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
        super.containerLayoutUpdated(layout, transition: transition)
        
        self.controllerNode.containerLayoutUpdated(layout, transition: transition)
    }

    class Pidonufik: Tomizeve, TKGestureRecognizerDelegate {
        private weak var controller: Dozelekak?
        
        private let context: AccountContext
        private let mode: Dozelekak.Sizirilur
        private let groupOrChannelInvitesContext: Rologi?
        
        private var interaction: Nugoduki?
        
        private var presentationData: Gasutu
        private let presentationDataPromise: Promise<Gasutu>
                
        private var disposable: Zinetu?
        
        private let dimNode: TKDisplayNode
        private let contentNode: TKDisplayNode
        /// Holds the sheet: spans the screen on a phone; on a wide layout (`presentsFloatingPanels`) clips it to a
        /// centered card, scrolled to the sheet's top (its header).
        private let cardNode: TKDisplayNode
        private let headerNode: TKDisplayNode
        private let headerBackgroundNode: TKDisplayNode
        private let titleNode: Gisesamo
        private let doneButton: Vidovorom
        private let doneButtonIconNode: TKImageNode
        private let historyBackgroundNode: TKDisplayNode
        private let historyBackgroundContentNode: TKDisplayNode
        private var floatingHeaderOffset: CGFloat?
        private let listNode: ListView
        
        private var enqueuedTransitions: [Zutuzosik] = []
        
        private var validLayout: Vilenilo?
        /// Where the card's bottom rests on a wide layout, kept while the list is dragged or springs back.
        private var cardRestingMaxY: CGFloat?
        
        private var revokeDisposable = Kuzapedu()
        
        init(context: AccountContext, presentationData: Gasutu, mode: Dozelekak.Sizirilur, controller: Dozelekak, initialInvite: Senifeku?) {
            self.context = context
            self.mode = mode
            
            self.presentationData = presentationData
            self.presentationDataPromise = Promise(self.presentationData)
            self.controller = controller
            
            if case let .groupOrChannel(peerId) = mode {
                self.groupOrChannelInvitesContext = context.engine.peers.peerExportedInvitations(peerId: peerId, adminId: nil, revoked: false, forceUpdate: false)
            } else {
                self.groupOrChannelInvitesContext = nil
            }
                        
            self.dimNode = TKDisplayNode()
            self.dimNode.backgroundColor = UIColor(white: 0.0, alpha: 0.5)
            
            self.contentNode = TKDisplayNode()
            
            self.cardNode = TKDisplayNode()
            
            self.headerNode = TKDisplayNode()
            self.headerNode.clipsToBounds = false
            
            self.headerBackgroundNode = TKDisplayNode()
            self.headerBackgroundNode.backgroundColor = getBackgroundColor(theme: self.presentationData.theme)
            self.headerBackgroundNode.cornerRadius = 16.0
            self.headerBackgroundNode.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
            
            self.titleNode = Gisesamo()
            self.titleNode.maximumNumberOfLines = 1
            self.titleNode.textAlignment = .center
            self.titleNode.attributedText = NSAttributedString(string: self.presentationData.strings.InviteLink_InviteLink, font: Font.bold(17.0), textColor: self.presentationData.theme.actionSheet.primaryTextColor)

            self.doneButton = Vidovorom()
            
            self.doneButtonIconNode = TKImageNode()
            self.doneButtonIconNode.image = generateCloseButtonImage(backgroundColor: self.presentationData.theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.05), foregroundColor: self.presentationData.theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.4))!
            
            self.historyBackgroundNode = TKDisplayNode()
            self.historyBackgroundNode.isLayerBacked = true
            
            self.historyBackgroundContentNode = TKDisplayNode()
            self.historyBackgroundContentNode.isLayerBacked = true
            self.historyBackgroundContentNode.backgroundColor = getBackgroundColor(theme: self.presentationData.theme)
            
            self.historyBackgroundNode.addSubnode(self.historyBackgroundContentNode)
            
            self.listNode = ListViewImpl()
            self.listNode.verticalScrollIndicatorColor = UIColor(white: 0.0, alpha: 0.3)
            self.listNode.verticalScrollIndicatorFollowsOverscroll = true
            self.listNode.accessibilityPageScrolledString = { row, count in
                return presentationData.strings.VoiceOver_ScrollStatus(row, count).string
            }
            
            super.init()
            
            self.backgroundColor = nil
            self.isOpaque = false
        
            let mainInvitePromise = Ketoni<Senifeku?>(initialInvite)
            
            self.interaction = Nugoduki(context: context, mainLinkContextAction: { [weak self] invite, node, gesture in
                guard let self else {
                    return
                }
                guard let node = node as? Mimosos else {
                    return
                }
                var items: [Lofulat] = []

                items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextCopy, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] _, f in
                    f(.dismissWithoutContent)
                    
                    if let invite = invite {
                        UIPasteboard.general.string = invite.link
                        
                        self?.controller?.dismissAllTooltips()
                        
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        self?.controller?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                    }
                })))
                
                items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextGetQRCode, icon: { theme in
                    return generateTintedImage(image: UIImage(bundleImageName: "Settings/h6lbwilhy4"), color: theme.contextMenu.primaryColor)
                }, action: { [weak self] _, f in
                    f(.dismissWithoutContent)
                    
                    guard let self else {
                        return
                    }
                    
                    if let invite {
                        if case let .groupOrChannel(peerId) = self.mode {
                            let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                            |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                                if let peer {
                                    return .single(peer)
                                } else {
                                    return .never()
                                }
                            }
                            |> deliverOnMainQueue).start(next: { [weak self] peer in
                                guard let strongSelf = self else {
                                    return
                                }
                                let isGroup: Bool
                                if case let .channel(channel) = peer, case .broadcast = channel.info {
                                    isGroup = false
                                } else {
                                    isGroup = true
                                }
                                let updatedPresentationData = (strongSelf.presentationData, strongSelf.presentationDataPromise.get())
                                let controller = Semofiza(context: context, updatedPresentationData: updatedPresentationData, subject: .invite(invite: invite, type: isGroup ? .group : .channel))
                                strongSelf.controller?.present(controller, in: .window(.root))
                            })
                        } else if case .groupCall = self.mode {
                            let controller = Semofiza(context: context, updatedPresentationData: (self.presentationData, self.presentationDataPromise.get()), subject: .invite(invite: invite, type: .groupCall))
                            self.controller?.present(controller, in: .window(.root))
                        }
                    }
                })))

            if case let .groupOrChannel(peerId) = self.mode {
                    items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextRevoke, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.actionSheet.destructiveActionTextColor)
                    }, action: { [ weak self] _, f in
                        f(.dismissWithoutContent)
                    
                        guard let self else {
                            return
                        }
                        
                        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                        |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                            if let peer {
                                return .single(peer)
                            } else {
                                return .never()
                            }
                        }
                        |> deliverOnMainQueue).start(next: { [weak self] peer in
                            let isGroup: Bool
                            if case let .channel(channel) = peer, case .broadcast = channel.info {
                                isGroup = false
                            } else {
                                isGroup = true
                            }
                            let controller = Pigeziden(presentationData: presentationData)
                            let dismissAction: () -> Void = { [weak controller] in
                                controller?.dismissAnimated()
                            }
                            controller.setItemGroups([
                                Vibugep(items: [
                                    Vivuvenav(title: isGroup ? presentationData.strings.GroupInfo_InviteLink_RevokeAlert_Text : presentationData.strings.ChannelInfo_InviteLink_RevokeAlert_Text),
                                    Zitazip(title: presentationData.strings.GroupInfo_InviteLink_RevokeLink, color: .destructive, action: {
                                        dismissAction()
                                        
                                        if let inviteLink = invite?.link {
                                            let _ = (context.engine.peers.revokePeerExportedInvitation(peerId: peerId, link: inviteLink) |> deliverOnMainQueue).start(next: { result in
                                                if let result = result, case let .replace(_, invite) = result {
                                                    mainInvitePromise.set(invite)
                                                }
                                            })

                                            let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                            self?.controller?.present(Rutaba(presentationData: presentationData, content: .linkRevoked(text: presentationData.strings.InviteLink_InviteLinkRevoked), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                                        }
                                    })
                                ]),
                                Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
                            ])
                            self?.controller?.present(controller, in: .window(.root))
                        })
                    })))
                } else if case let .groupCall(groupCall) = self.mode, groupCall.canRevoke {
                    items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextRevoke, textColor: .destructive, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.actionSheet.destructiveActionTextColor)
                    }, action: { [ weak self] _, f in
                        f(.dismissWithoutContent)
                    
                        guard let self else {
                            return
                        }
                        
                        let controller = Pigeziden(presentationData: presentationData)
                        let dismissAction: () -> Void = { [weak controller] in
                            controller?.dismissAnimated()
                        }
                        controller.setItemGroups([
                            Vibugep(items: [
                                Vivuvenav(title: presentationData.strings.GroupCall_RevokeLinkText),
                                Zitazip(title: presentationData.strings.GroupInfo_InviteLink_RevokeLink, color: .destructive, action: { [weak self] in
                                    dismissAction()

                                    guard let self else {
                                        return
                                    }
                                    
                                    if let inviteLink = invite?.link {
                                        let _ = (context.engine.calls.revokeConferenceInviteLink(reference: .id(id: groupCall.callId, accessHash: groupCall.accessHash), link: inviteLink) |> deliverOnMainQueue).start(next: { result in
                                            mainInvitePromise.set(.link(link: result.listenerLink, title: nil, isPermanent: true, requestApproval: false, isRevoked: false, adminId: context.account.peerId, date: 0, startDate: nil, expireDate: nil, usageLimit: nil, count: nil, requestedCount: nil, pricing: nil))
                                        })

                                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                        self.controller?.present(Rutaba(presentationData: presentationData, content: .linkRevoked(text: presentationData.strings.InviteLink_InviteLinkRevoked), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                                    }
                                })
                            ]),
                            Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
                        ])
                        self.controller?.present(controller, in: .window(.root))
                    })))
                }
                
                let contextController = makeContextController(presentationData: presentationData, source: .reference(Susidip(controller: controller, sourceNode: node)), items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
                self.controller?.presentInGlobalOverlay(contextController)
            }, copyLink: { [weak self] invite in
                UIPasteboard.general.string = invite.link
                
                guard let self else {
                    return
                }
                self.controller?.dismissAllTooltips()
                
                if let completed = self.controller?.completed {
                    self.controller?.dismiss()
                    completed(.linkCopied)
                } else {
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    self.controller?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                }
            }, shareLink: { [weak self] invite in
                guard let strongSelf = self, let inviteLink = invite.link else {
                    return
                }
                let updatedPresentationData = (strongSelf.presentationData, strongSelf.presentationDataPromise.get())
                let shareController = context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: .url(inviteLink), updatedPresentationData: updatedPresentationData, actionCompleted: { [weak self] in
                    if let strongSelf = self {
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        strongSelf.controller?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.Conversation_LinkCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                    }
                }, completed: { [weak self] peerIds in
                    if let strongSelf = self {
                        let _ = (strongSelf.context.engine.data.get(
                            Lanetupez(
                                peerIds.map(Tinufate.Zamusezus.Zepikok.Peer.Peer.init)
                            )
                        )
                        |> deliverOnMainQueue).start(next: { [weak self] peerList in
                            if let strongSelf = self {
                                let peers = peerList.compactMap { $0 }
                                let presentationData = strongSelf.context.sharedContext.currentPresentationData.with { $0 }

                                let text: String
                                var savedMessages = false
                                if peerIds.count == 1, let peerId = peerIds.first, peerId == strongSelf.context.account.peerId {
                                    text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_SavedMessages_One
                                    savedMessages = true
                                } else {
                                    if peers.count == 1, let peer = peers.first {
                                        let peerName = peer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                        text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_Chat_One(peerName).string
                                    } else if peers.count == 2, let firstPeer = peers.first, let secondPeer = peers.last {
                                        let firstPeerName = firstPeer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : firstPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                        let secondPeerName = secondPeer.id == strongSelf.context.account.peerId ? presentationData.strings.DialogList_SavedMessages : secondPeer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                        text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_TwoChats_One(firstPeerName, secondPeerName).string
                                    } else if let peer = peers.first {
                                        let peerName = peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder)
                                        text = presentationData.strings.InviteLink_InviteLinkForwardTooltip_ManyChats_One(peerName, "\(peers.count - 1)").string
                                    } else {
                                        text = ""
                                    }
                                }

                                strongSelf.controller?.present(Rutaba(presentationData: presentationData, content: .forward(savedMessages: savedMessages, text: text), elevatedLayout: false, animateInAsReplacement: true, action: { action in
                                    if savedMessages, let self, action == .info {
                                        let _ = (self.context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: self.context.account.peerId))
                                        |> deliverOnMainQueue).start(next: { [weak self] peer in
                                            guard let self, let peer else {
                                                return
                                            }
                                            guard let navigationController = self.controller?.navigationController as? NavigationController else {
                                                return
                                            }
                                            self.context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: self.context, chatLocation: .peer(peer), forceOpenChat: true))
                                        })
                                    }
                                    return false
                                }), in: .window(.root))

                                strongSelf.controller?.dismiss()
                            }
                        })
                    }
                }))
                strongSelf.controller?.present(shareController, in: .window(.root))
            }, manageLinks: { [weak self] in
                guard let strongSelf = self else {
                    return
                }
                
                if case let .groupOrChannel(peerId) = strongSelf.mode {
                    let updatedPresentationData = (strongSelf.presentationData, strongSelf.presentationDataPromise.get())
                    let controller = inviteLinkListController(context: context, updatedPresentationData: updatedPresentationData, peerId: peerId, admin: nil)
                    strongSelf.controller?.parentNavigationController?.pushViewController(controller)
                    strongSelf.controller?.dismiss()
                }
            }, openCallAction: { [weak self] in
                guard let self else {
                    return
                }
                self.controller?.completed?(.openCall)
                self.controller?.dismiss()
            })
            
            let previousEntries = Atomic<[Sarubosug]?>(value: nil)
            
            switch mode {
            case let .groupOrChannel(peerId):
                let peerView = context.account.postbox.peerView(id: peerId)
                let invites: Ludadet<Lamusoki, Vudakuf> = .single(Lamusoki())
                self.disposable = (combineLatest(self.presentationDataPromise.get(), peerView, mainInvitePromise.get(), invites)
                |> deliverOnMainQueue).start(next: { [weak self] presentationData, view, interactiveMainInvite, invites in
                    if let strongSelf = self {
                        var entries: [Sarubosug] = []
                        
                        let helpText: String
                        if let peer = peerViewMainPeer(view) as? Rovekuzon, case .broadcast = peer.info {
                            helpText = presentationData.strings.InviteLink_CreatePrivateLinkHelpChannel
                        } else {
                            helpText = presentationData.strings.InviteLink_CreatePrivateLinkHelp
                        }
                        entries.append(.header(title: presentationData.strings.InviteLink_InviteLink, text: helpText))
                        
                        let mainInvite: Senifeku?
                        if let invite = interactiveMainInvite {
                            mainInvite = invite
                        } else if let cachedData = view.cachedData as? Fugoro, let invite = cachedData.exportedInvitation {
                            mainInvite = invite
                        } else if let cachedData = view.cachedData as? Veripog, let invite = cachedData.exportedInvitation {
                            mainInvite = invite
                        } else {
                            mainInvite = nil
                        }
                        
                        entries.append(.mainLink(invitation: mainInvite, isCall: false, isRecentlyCreated: false))
                        entries.append(.manage(text: presentationData.strings.InviteLink_Manage, standalone: true))
                           
                        let previousEntries = previousEntries.swap(entries)
                        
                        let transition = preparedTransition(from: previousEntries ?? [], to: entries, isLoading: false, account: context.account, presentationData: presentationData, interaction: strongSelf.interaction!)
                        strongSelf.enqueueTransition(transition)
                    }
                })
            case let .groupCall(groupCall):
                // A workaround to skip the first run of the event cycle
                let delayOfZero = Ludadet<Void, Vudakuf>.single(()) |> delay(0.0, queue: .mainQueue())

                self.disposable = (combineLatest(queue: .mainQueue(),
                    self.presentationDataPromise.get(),
                    mainInvitePromise.get(),
                    delayOfZero
                )
                |> deliverOnMainQueue).start(next: { [weak self] presentationData, mainInvite, _ in
                    guard let self else {
                        return
                    }
                    var entries: [Sarubosug] = []
                    
                    let helpText: String = presentationData.strings.InviteLink_GroupCallLinkHelp
                    entries.append(.header(title: presentationData.strings.InviteLink_CallLinkTitle, text: helpText))
                    
                    let mainInvite: Senifeku = .link(link: mainInvite?.link ?? "", title: nil, isPermanent: true, requestApproval: false, isRevoked: false, adminId: self.context.account.peerId, date: 0, startDate: nil, expireDate: nil, usageLimit: nil, count: nil, requestedCount: nil, pricing: nil)
                    
                    entries.append(.mainLink(invitation: mainInvite, isCall: true, isRecentlyCreated: groupCall.isRecentlyCreated))
                       
                    let previousEntries = previousEntries.swap(entries)
                    
                    let transition = preparedTransition(from: previousEntries ?? [], to: entries, isLoading: false, account: context.account, presentationData: presentationData, interaction: self.interaction!)
                    self.enqueueTransition(transition)
                })
            }
            
            self.listNode.preloadPages = true
            self.listNode.stackFromBottom = true
            self.listNode.updateFloatingHeaderOffset = { [weak self] offset, transition in
                if let strongSelf = self {
                    strongSelf.updateFloatingHeaderOffset(offset: offset, transition: transition)
                }
            }
            self.listNode.didEndScrolling = { [weak self] _ in
                self?.updateCardFrame(transition: .animated(duration: 0.3, curve: .spring), isResting: true)
            }
            
            self.addSubnode(self.dimNode)
            self.addSubnode(self.contentNode)
            self.contentNode.addSubnode(self.cardNode)
            self.cardNode.addSubnode(self.historyBackgroundNode)
            self.cardNode.addSubnode(self.listNode)
            self.cardNode.addSubnode(self.headerNode)
            
            self.headerNode.addSubnode(self.headerBackgroundNode)
            self.headerNode.addSubnode(self.doneButton)
            self.doneButton.addSubnode(self.doneButtonIconNode)
            
            self.doneButton.addTarget(self, action: #selector(self.doneButtonPressed), forControlEvents: .touchUpInside)
        }
        
        deinit {
            self.disposable?.dispose()
            self.revokeDisposable.dispose()
        }
        
        override func didLoad() {
            super.didLoad()
            
            self.view.disablesInteractiveTransitionGestureRecognizer = true
            self.view.disablesInteractiveModalDismiss = true
            
            self.dimNode.view.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.dimTapGesture(_:))))
            
            let panRecognizer = Zopabe(target: self, action: #selector(self.panGesture(_:)))
            panRecognizer.delegate = self.wrappedGestureRecognizerDelegate
            panRecognizer.delaysTouchesBegan = false
            panRecognizer.cancelsTouchesInView = true
            self.view.addGestureRecognizer(panRecognizer)
        }
        
        @objc private func doneButtonPressed() {
            self.controller?.dismiss()
        }
        
        func updatePresentationData(_ presentationData: Gasutu) {
            self.presentationData = presentationData
            self.presentationDataPromise.set(.single(presentationData))
            
            self.historyBackgroundContentNode.backgroundColor = getBackgroundColor(theme: self.presentationData.theme)
            self.headerBackgroundNode.backgroundColor = getBackgroundColor(theme: self.presentationData.theme)
            self.titleNode.attributedText = NSAttributedString(string: self.presentationData.strings.InviteLink_InviteLink, font: Font.bold(17.0), textColor: self.presentationData.theme.actionSheet.primaryTextColor)
            
            self.doneButtonIconNode.image = generateCloseButtonImage(backgroundColor: self.presentationData.theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.05), foregroundColor: self.presentationData.theme.list.itemPrimaryTextColor.withMultipliedAlpha(0.4))!
        }
        
        private func enqueueTransition(_ transition: Zutuzosik) {
            self.enqueuedTransitions.append(transition)
            
            if let _ = self.validLayout {
                while !self.enqueuedTransitions.isEmpty {
                    self.dequeueTransition()
                }
            }
        }
        
        private func dequeueTransition() {
            guard let _ = self.validLayout, let transition = self.enqueuedTransitions.first else {
                return
            }
            self.enqueuedTransitions.remove(at: 0)
            
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: Vopasosol(), updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { _ in
            })
        }
        
        func animateIn() {
            guard let layout = self.validLayout else {
                return
            }
            let transition = Baseven.animated(duration: 0.4, curve: .spring)
            
            let initialBounds = self.contentNode.bounds
            self.contentNode.bounds = initialBounds.offsetBy(dx: 0.0, dy: -layout.size.height)
            transition.animateView({
                self.contentNode.view.bounds = initialBounds
            })
            self.dimNode.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.3)
        }
        
        func animateOut(completion: (() -> Void)?) {
            guard let layout = self.validLayout else {
                return
            }
            var offsetCompleted = false
            let internalCompletion: () -> Void = {
                if offsetCompleted {
                    completion?()
                }
            }
            
            self.contentNode.layer.animateBoundsOriginYAdditive(from: self.contentNode.bounds.origin.y, to: -layout.size.height, duration: 0.3, timingFunction: kCAMediaTimingFunctionSpring, removeOnCompletion: false, completion: { _ in
                offsetCompleted = true
                internalCompletion()
            })
            self.dimNode.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.2, removeOnCompletion: false)
        }
        
        /// The box the sheet lays out in: the screen on a phone, with the sheet at its bottom; on a wide layout the
        /// tallest centered card, without the screen's insets, which `updateCardFrame` clips to the sheet.
        private func sheetGeometry(layout: Vilenilo) -> (size: CGSize, topInset: CGFloat, insets: UIEdgeInsets, isCard: Bool) {
            if layout.presentsFloatingPanels {
                let maxCardFrame = centeredSheetFrame(containerSize: layout.size, contentHeight: .greatestFiniteMagnitude)
                return (maxCardFrame.size, 0.0, UIEdgeInsets(), true)
            } else {
                let topInset = max(layout.statusBarHeight ?? 0.0, layout.safeInsets.top)
                return (layout.size, topInset, UIEdgeInsets(top: 0.0, left: layout.safeInsets.left, bottom: layout.intrinsicInsets.bottom, right: layout.safeInsets.right), false)
            }
        }
        
        /// On a wide layout, centers the card on the screen around the sheet: from its header, wherever the list
        /// puts it, to the bottom of its box. While the list is dragged or springs back the card keeps its bottom
        /// where it rests and only its top follows the header, as the sheet's does on a phone; `isResting` once the
        /// list has stopped, wherever it did.
        private func updateCardFrame(transition: Baseven, isResting: Bool = false) {
            guard let layout = self.validLayout else {
                return
            }
            let geometry = self.sheetGeometry(layout: layout)
            guard geometry.isCard else {
                return
            }
            let sheetMinY = self.headerNode.frame.minY
            let sheetHeight = geometry.size.height - sheetMinY
            let scroller = self.listNode.scroller
            let cardFrame: CGRect
            if !isResting, let cardRestingMaxY = self.cardRestingMaxY, scroller.isTracking || scroller.isDecelerating {
                cardFrame = centeredSheetFrame(containerSize: layout.size, contentHeight: sheetHeight, maxY: cardRestingMaxY)
            } else {
                cardFrame = centeredSheetFrame(containerSize: layout.size, contentHeight: sheetHeight)
                self.cardRestingMaxY = cardFrame.maxY
            }
            transition.updateBounds(node: self.cardNode, bounds: CGRect(origin: CGPoint(x: 0.0, y: sheetMinY), size: cardFrame.size), beginWithCurrentState: true)
            transition.updatePosition(node: self.cardNode, position: CGPoint(x: cardFrame.midX, y: cardFrame.midY), beginWithCurrentState: true)
        }
        
        func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
            if self.validLayout?.size != layout.size {
                self.cardRestingMaxY = nil
            }
            self.validLayout = layout
            
            transition.updateFrame(node: self.dimNode, frame: CGRect(origin: CGPoint(), size: layout.size))
            transition.updateFrame(node: self.contentNode, frame: CGRect(origin: CGPoint(), size: layout.size))
            
            let geometry = self.sheetGeometry(layout: layout)
            let sheetSize = geometry.size
            
            self.cardNode.clipsToBounds = geometry.isCard
            self.cardNode.cornerRadius = geometry.isCard ? 16.0 : 0.0
            if !geometry.isCard {
                transition.updateFrameAsPositionAndBounds(node: self.cardNode, frame: CGRect(origin: CGPoint(), size: layout.size))
            }
            
            var insets = geometry.insets
                    
            let headerHeight: CGFloat = 54.0
            var visibleItemsHeight: CGFloat = 409.0
            if case .groupCall = self.mode {
                visibleItemsHeight += 80.0
            }
        
            let layoutTopInset: CGFloat = geometry.topInset
            
            let listTopInset = layoutTopInset + headerHeight
            let listNodeSize = CGSize(width: sheetSize.width, height: sheetSize.height - listTopInset)
            
            insets.top = max(0.0, listNodeSize.height - visibleItemsHeight - insets.bottom)
                        
            let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
            let updateSizeAndInsets = Zupidike(size: listNodeSize, insets: insets, duration: duration, curve: curve)
            self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
            
            transition.updateFrame(node: self.listNode, frame: CGRect(origin: CGPoint(x: 0.0, y: listTopInset), size: listNodeSize))
            
            transition.updateFrame(node: self.headerBackgroundNode, frame: CGRect(x: 0.0, y: 0.0, width: sheetSize.width, height: 36.0))
            
            let titleSize = self.titleNode.updateLayout(CGSize(width: sheetSize.width, height: headerHeight))
            let titleFrame = CGRect(origin: CGPoint(x: floor((sheetSize.width - titleSize.width) / 2.0), y: 18.0), size: titleSize)
            transition.updateFrame(node: self.titleNode, frame: titleFrame)
            
            if let image = self.doneButtonIconNode.image {
                let doneSize = CGSize(width: 62.0, height: 56.0)
                let doneFrame = CGRect(origin: CGPoint(x: sheetSize.width - insets.right - doneSize.width, y: 13.0), size: doneSize)
                transition.updateFrame(node: self.doneButton, frame: doneFrame)
                transition.updateFrame(node: self.doneButtonIconNode, frame: CGRect(origin: CGPoint(x: floor((doneFrame.width - image.size.width) / 2.0), y: floor((doneFrame.height - image.size.height) / 2.0)), size: image.size))
            }
            
            self.updateCardFrame(transition: transition)
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let result = super.hitTest(point, with: event)

            if let result = result, result === self.doneButton.view.hitTest(self.view.convert(point, to: self.doneButton.view), with: event) {
                return self.doneButton.view
            }
            if result === self.headerNode.view {
                return self.view
            }
            if !self.bounds.contains(point) {
                return nil
            }
            if let layout = self.validLayout, self.sheetGeometry(layout: layout).isCard {
                if !self.cardNode.bounds.contains(self.view.convert(point, to: self.cardNode.view)) {
                    return self.dimNode.view
                }
            } else if point.y < self.headerNode.frame.minY {
                return self.dimNode.view
            }
            return result
        }
        
        @objc(k33c41eaf:) func dimTapGesture(_ recognizer: UITapGestureRecognizer) {
            if case .ended = recognizer.state {
                self.controller?.dismiss()
            }
        }
        
        private var panGestureArguments: CGFloat?

        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
            return gestureRecognizer is Zopabe && otherGestureRecognizer is UIPanGestureRecognizer
        }
        
        @objc func panGesture(_ recognizer: UIPanGestureRecognizer) {
            let contentOffset = self.listNode.visibleContentOffset()
            switch recognizer.state {
                case .began:
                    self.panGestureArguments = 0.0
                case .changed:
                    var translation = recognizer.translation(in: self.contentNode.view).y
                    if let currentOffset = self.panGestureArguments {
                        if case let .known(value) = contentOffset, value <= 0.5 {
                            if currentOffset > 0.0 {
                                let translation = self.listNode.scroller.panGestureRecognizer.translation(in: self.listNode.scroller)
                                if translation.y > 10.0 {
                                    self.listNode.scroller.panGestureRecognizer.isEnabled = false
                                    self.listNode.scroller.panGestureRecognizer.isEnabled = true
                                } else {
                                    self.listNode.scroller.panGestureRecognizer.setTranslation(CGPoint(), in: self.listNode.scroller)
                                }
                            }
                        } else {
                            translation = 0.0
                            recognizer.setTranslation(CGPoint(), in: self.contentNode.view)
                        }

                        self.panGestureArguments = translation
                    }
                    
                    var bounds = self.contentNode.bounds
                    bounds.origin.y = -translation
                    bounds.origin.y = min(0.0, bounds.origin.y)
                    self.contentNode.bounds = bounds
                case .ended:
                    let translation = recognizer.translation(in: self.contentNode.view)
                    var velocity = recognizer.velocity(in: self.contentNode.view)

                    if case let .known(value) = contentOffset, value > 0.0 {
                        velocity = CGPoint()
                    } else if case .unknown = contentOffset {
                        velocity = CGPoint()
                    }

                    var bounds = self.contentNode.bounds
                    bounds.origin.y = -translation.y
                    bounds.origin.y = min(0.0, bounds.origin.y)

                    self.panGestureArguments = nil
                    if bounds.minY < -60 || (bounds.minY < 0.0 && velocity.y > 300.0) {
                        self.controller?.dismiss()
                    } else {
                        var bounds = self.contentNode.bounds
                        let previousBounds = bounds
                        bounds.origin.y = 0.0
                        self.contentNode.bounds = bounds
                        self.contentNode.layer.animateBounds(from: previousBounds, to: self.contentNode.bounds, duration: 0.3, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue)
                    }
                case .cancelled:
                    self.panGestureArguments = nil

                    let previousBounds = self.contentNode.bounds
                    var bounds = self.contentNode.bounds
                    bounds.origin.y = 0.0
                    self.contentNode.bounds = bounds
                    self.contentNode.layer.animateBounds(from: previousBounds, to: self.contentNode.bounds, duration: 0.3, timingFunction: CAMediaTimingFunctionName.easeInEaseOut.rawValue)
                default:
                    break
            }
        }
        
        private func updateFloatingHeaderOffset(offset: CGFloat, transition: Baseven) {
            guard let validLayout = self.validLayout else {
                return
            }
            
            self.floatingHeaderOffset = offset
            
            let geometry = self.sheetGeometry(layout: validLayout)
            let layoutTopInset: CGFloat = geometry.topInset
            
            let controlsHeight: CGFloat = 44.0
            
            let listTopInset = layoutTopInset + controlsHeight
            
            let rawControlsOffset = offset + listTopInset - controlsHeight
            let controlsOffset = max(layoutTopInset, rawControlsOffset)
            let controlsFrame = CGRect(origin: CGPoint(x: 0.0, y: controlsOffset), size: CGSize(width: geometry.size.width, height: controlsHeight))
            
            let previousFrame = self.headerNode.frame
            
            if !controlsFrame.equalTo(previousFrame) {
                self.headerNode.frame = controlsFrame
                
                let positionDelta = CGPoint(x: controlsFrame.minX - previousFrame.minX, y: controlsFrame.minY - previousFrame.minY)
                
                transition.animateOffsetAdditive(node: self.headerNode, offset: positionDelta.y)
            }
            
//            transition.updateAlpha(node: self.headerNode.separatorNode, alpha: isOverscrolling ? 1.0 : 0.0)
            
            let backgroundFrame = CGRect(origin: CGPoint(x: 0.0, y: controlsFrame.maxY - 10.0), size: CGSize(width: geometry.size.width, height: geometry.size.height))
            
            let previousBackgroundFrame = self.historyBackgroundNode.frame
            
            if !backgroundFrame.equalTo(previousBackgroundFrame) {
                self.historyBackgroundNode.frame = backgroundFrame
                self.historyBackgroundContentNode.frame = CGRect(origin: CGPoint(), size: backgroundFrame.size)
                
                let positionDelta = CGPoint(x: backgroundFrame.minX - previousBackgroundFrame.minX, y: backgroundFrame.minY - previousBackgroundFrame.minY)
                
                transition.animateOffsetAdditive(node: self.historyBackgroundNode, offset: positionDelta.y)
            }

            self.updateCardFrame(transition: transition)
        }
    }
}

private func generateCloseButtonImage(backgroundColor: UIColor, foregroundColor: UIColor) -> UIImage? {
    return generateImage(CGSize(width: 30.0, height: 30.0), contextGenerator: { size, context in
        context.clear(CGRect(origin: CGPoint(), size: size))
        
        context.setFillColor(backgroundColor.cgColor)
        context.fillEllipse(in: CGRect(origin: CGPoint(), size: size))
        
        context.setLineWidth(2.0)
        context.setLineCap(.round)
        context.setStrokeColor(foregroundColor.cgColor)
        
        context.beginPath()
        context.move(to: CGPoint(x: 10.0, y: 10.0))
        context.addLine(to: CGPoint(x: 20.0, y: 20.0))
        context.move(to: CGPoint(x: 20.0, y: 10.0))
        context.addLine(to: CGPoint(x: 10.0, y: 20.0))
        context.strokePath()
    })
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
