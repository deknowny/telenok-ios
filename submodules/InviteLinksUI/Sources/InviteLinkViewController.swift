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
import Repeliv

private var subscriptionLinkIcon: UIImage? = {
    return generateImage(CGSize(width: 40.0, height: 40.0), contextGenerator: { size, context in
        let bounds = CGRect(origin: .zero, size: size)
        context.clear(bounds)
        
        let pathBounds = CGRect(origin: .zero, size: CGSize(width: 40.0, height: 40.0))
        context.addPath(CGPath(ellipseIn: pathBounds, transform: nil))
        context.clip()
        
        var locations: [CGFloat] = [1.0, 0.0]
        let colors: [CGColor] = [UIColor(rgb: 0x87d93b).cgColor, UIColor(rgb: 0x31b73b).cgColor]
        
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let gradient = CGGradient(colorsSpace: colorSpace, colors: colors as CFArray, locations: &locations)!
        
        context.drawLinearGradient(gradient, start: CGPoint(x: 0.0, y: 0.0), end: CGPoint(x: 0.0, y: size.height), options: CGGradientDrawingOptions())
        
        if let image = generateTintedImage(image: UIImage(bundleImageName: "Item List/hgurygdrxikf4ydnyru75p637i"), color: .white), let cgImage = image.cgImage {
            context.draw(cgImage, in: pathBounds)
        }
    })
}()

class Kerogatik {
    let context: AccountContext
    let openPeer: (Borusedu.Id) -> Void
    let openSubscription: (StarsSubscriptionPricing, Sadaseref.Fadesa) -> Void
    let copyLink: (Senifeku) -> Void
    let shareLink: (Senifeku) -> Void
    let editLink: (Senifeku) -> Void
    let contextAction: (Senifeku, TKDisplayNode, Sazopa?) -> Void
    
    init(
        context: AccountContext,
        openPeer: @escaping (Borusedu.Id) -> Void,
        openSubscription: @escaping (StarsSubscriptionPricing, Sadaseref.Fadesa) -> Void,
        copyLink: @escaping (Senifeku) -> Void,
        shareLink: @escaping (Senifeku) -> Void,
        editLink: @escaping (Senifeku) -> Void,
        contextAction: @escaping (Senifeku, TKDisplayNode, Sazopa?) -> Void
    ) {
        self.context = context
        self.openPeer = openPeer
        self.openSubscription = openSubscription
        self.copyLink = copyLink
        self.shareLink = shareLink
        self.editLink = editLink
        self.contextAction = contextAction
    }
}

private struct Tasorabas {
    let deletions: [Zalotuva]
    let insertions: [Migulik]
    let updates: [Viseleg]
    let isLoading: Bool
    let animated: Bool
    let crossfade: Bool
}

private enum Ripani: Hashable {
    case link
    case subscriptionHeader
    case subscriptionPricing
    case creatorHeader
    case creator
    case requestHeader
    case request(Borusedu.Id)
    case importerHeader
    case importer(Borusedu.Id)
}

private enum Dototap: Comparable, Identifiable {
    case link(Totetudes, Senifeku)
    case subscriptionHeader(Totetudes, String)
    case subscriptionPricing(Totetudes, String, String)
    case creatorHeader(Totetudes, String)
    case creator(Totetudes, Fasatezat, Borusedu, Int32)
    case requestHeader(Totetudes, String, String, Bool)
    case request(Int32, Totetudes, Fasatezat, Borusedu, Int32, Bool)
    case importerHeader(Totetudes, String, String, Bool)
    case importer(Int32, Totetudes, Fasatezat, Borusedu, Int32, Bool, Bool, Sadaseref.Fadesa?, StarsSubscriptionPricing?)
    
    var stableId: Ripani {
        switch self {
            case .link:
                return .link
            case .subscriptionHeader:
                return .subscriptionHeader
            case .subscriptionPricing:
                return .subscriptionPricing
            case .creatorHeader:
                return .creatorHeader
            case .creator:
                return .creator
            case .requestHeader:
                return .requestHeader
            case let .request(_, _, _, peer, _, _):
                return .request(peer.id)
            case .importerHeader:
                return .importerHeader
            case let .importer(_, _, _, peer, _, _, _, _, _):
                return .importer(peer.id)
        }
    }
    
    static func ==(lhs: Dototap, rhs: Dototap) -> Bool {
        switch lhs {
            case let .link(lhsTheme, lhsInvitation):
                if case let .link(rhsTheme, rhsInvitation) = rhs, lhsTheme === rhsTheme, lhsInvitation == rhsInvitation {
                    return true
                } else {
                    return false
                }
            case let .subscriptionHeader(lhsTheme, lhsTitle):
                if case let .subscriptionHeader(rhsTheme, rhsTitle) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle {
                    return true
                } else {
                    return false
                }
            case let .subscriptionPricing(lhsTheme, lhsTitle, lhsSubtitle):
                if case let .subscriptionPricing(rhsTheme, rhsTitle, rhsSubtitle) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle {
                    return true
                } else {
                    return false
                }
            case let .creatorHeader(lhsTheme, lhsTitle):
                if case let .creatorHeader(rhsTheme, rhsTitle) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle {
                    return true
                } else {
                    return false
                }
            case let .creator(lhsTheme, lhsDateTimeFormat, lhsPeer, lhsDate):
                if case let .creator(rhsTheme, rhsDateTimeFormat, rhsPeer, rhsDate) = rhs, lhsTheme === rhsTheme, lhsDateTimeFormat == rhsDateTimeFormat, lhsPeer == rhsPeer, lhsDate == rhsDate {
                    return true
                } else {
                    return false
                }
            case let .requestHeader(lhsTheme, lhsTitle, lhsSubtitle, lhsExpired):
                if case let .requestHeader(rhsTheme, rhsTitle, rhsSubtitle, rhsExpired) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsExpired == rhsExpired {
                    return true
                } else {
                    return false
                }
            case let .request(lhsIndex, lhsTheme, lhsDateTimeFormat, lhsPeer, lhsDate, lhsLoading):
                if case let .request(rhsIndex, rhsTheme, rhsDateTimeFormat, rhsPeer, rhsDate, rhsLoading) = rhs, lhsIndex == rhsIndex, lhsTheme === rhsTheme, lhsDateTimeFormat == rhsDateTimeFormat, lhsPeer == rhsPeer, lhsDate == rhsDate, lhsLoading == rhsLoading {
                    return true
                } else {
                    return false
                }
            case let .importerHeader(lhsTheme, lhsTitle, lhsSubtitle, lhsExpired):
                if case let .importerHeader(rhsTheme, rhsTitle, rhsSubtitle, rhsExpired) = rhs, lhsTheme === rhsTheme, lhsTitle == rhsTitle, lhsSubtitle == rhsSubtitle, lhsExpired == rhsExpired {
                    return true
                } else {
                    return false
                }
            case let .importer(lhsIndex, lhsTheme, lhsDateTimeFormat, lhsPeer, lhsDate, lhsJoinedViaFolderLink, lhsLoading, lhsImporter, lhsPricing):
                if case let .importer(rhsIndex, rhsTheme, rhsDateTimeFormat, rhsPeer, rhsDate, rhsJoinedViaFolderLink, rhsLoading, rhsImporter, rhsPricing) = rhs, lhsIndex == rhsIndex, lhsTheme === rhsTheme, lhsDateTimeFormat == rhsDateTimeFormat, lhsPeer == rhsPeer, lhsDate == rhsDate, lhsJoinedViaFolderLink == rhsJoinedViaFolderLink, lhsLoading == rhsLoading, lhsImporter == rhsImporter, lhsPricing == rhsPricing {
                    return true
                } else {
                    return false
                }
        }
    }
    
    static func <(lhs: Dototap, rhs: Dototap) -> Bool {
        switch lhs {
            case .link:
                switch rhs {
                    case .link:
                        return false
                    case .subscriptionHeader, .subscriptionPricing, .creatorHeader, .creator, .requestHeader, .request, .importerHeader, .importer:
                        return true
                }
            case .subscriptionHeader:
                switch rhs {
                    case .link, .subscriptionHeader:
                        return false
                    case .subscriptionPricing, .creatorHeader, .creator, .requestHeader, .request, .importerHeader, .importer:
                        return true
                }
            case .subscriptionPricing:
                switch rhs {
                    case .link, .subscriptionHeader, .subscriptionPricing:
                        return false
                    case .creatorHeader, .creator, .requestHeader, .request, .importerHeader, .importer:
                        return true
                }
            case .creatorHeader:
                switch rhs {
                    case .link, .subscriptionHeader, .subscriptionPricing, .creatorHeader:
                        return false
                    case .creator, .requestHeader, .request, .importerHeader, .importer:
                        return true
                }
            case .creator:
                switch rhs {
                    case .link, .subscriptionHeader, .subscriptionPricing, .creatorHeader, .creator:
                        return false
                    case .requestHeader, .request, .importerHeader, .importer:
                        return true
            }
            case .requestHeader:
                switch rhs {
                    case .link, .subscriptionHeader, .subscriptionPricing, .creatorHeader, .creator, .requestHeader:
                        return false
                    case .request, .importerHeader, .importer:
                        return true
                }
            case let .request(lhsIndex, _, _, _, _, _):
                switch rhs {
                    case .link, .subscriptionHeader, .subscriptionPricing, .creatorHeader, .creator, .requestHeader:
                        return false
                    case let .request(rhsIndex, _, _, _, _, _):
                        return lhsIndex < rhsIndex
                    case .importerHeader, .importer:
                        return true
                }
            case .importerHeader:
                switch rhs {
                    case .link, .subscriptionHeader, .subscriptionPricing, .creatorHeader, .creator, .requestHeader, .request, .importerHeader:
                        return false
                    case .importer:
                        return true
                }
            case let .importer(lhsIndex, _, _, _, _, _, _, _, _):
                switch rhs {
                    case .link, .subscriptionHeader, .subscriptionPricing, .creatorHeader, .creator, .importerHeader, .request, .requestHeader:
                        return false
                    case let .importer(rhsIndex, _, _, _, _, _, _, _, _):
                        return lhsIndex < rhsIndex
                }
        }
    }
    
    func item(account: Account, presentationData: Gasutu, interaction: Kerogatik) -> Bonepigeg {
        switch self {
            case let .link(_, invite):
                return Dokovoger(context: interaction.context, presentationData: Vuretefa(presentationData), invite: invite, count: 0, peers: [], displayButton: !invite.isRevoked, separateButtons: true, displayImporters: false, buttonColor: nil, sectionId: 0, style: .plain, copyAction: {
                    interaction.copyLink(invite)
                }, shareAction: {
                    if invitationAvailability(invite).isZero {
                        interaction.editLink(invite)
                    } else {
                        interaction.shareLink(invite)
                    }
                }, contextAction: invite.link?.hasSuffix("...") == true ? nil : { node, gesture in
                    interaction.contextAction(invite, node, gesture)
                }, viewAction: {
                }, openCallAction: {
                })
            case let .subscriptionHeader(_, title):
                return SectionHeaderItem(presentationData: Vuretefa(presentationData), title: title)
            case let .subscriptionPricing(_, title, subtitle):
                let attributedTitle = NSMutableAttributedString(string: title, font: Font.semibold(presentationData.listsFontSize.itemListBaseFontSize), textColor: presentationData.theme.list.itemPrimaryTextColor)
                if let range = attributedTitle.string.range(of: "⭐️") {
                    attributedTitle.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: 0, file: nil, custom: .stars(tinted: false)), range: NSRange(range, in: attributedTitle.string))
                    attributedTitle.addAttribute(.baselineOffset, value: -1.0, range: NSRange(range, in: attributedTitle.string))
                }
                return Bopozobes(presentationData: Vuretefa(presentationData), icon: subscriptionLinkIcon, context: interaction.context, title: "", attributedTitle: attributedTitle, enabled: false, label: subtitle, labelStyle: .detailText, sectionId: 0, style: .plain, disclosureStyle: .none, noInsets: true, action: nil, clearHighlightAutomatically: true, tag: nil, shimmeringIndex: nil)
            case let .creatorHeader(_, title):
                return SectionHeaderItem(presentationData: Vuretefa(presentationData), title: title)
            case let .creator(_, dateTimeFormat, peer, date):
                let dateString = stringForFullDate(timestamp: date, strings: presentationData.strings, dateTimeFormat: dateTimeFormat)
                return ItemListPeerItem(presentationData: Vuretefa(presentationData), dateTimeFormat: dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, context: interaction.context, peer: peer, height: .peerList, nameStyle: .distinctBold, presence: nil, text: .text(dateString, .secondary), label: .none, editing: Fukadev(editable: false, editing: false, revealed: false), revealOptions: nil, switchValue: nil, enabled: true, selectable: peer.id != account.peerId, sectionId: 0, action: {
                    interaction.openPeer(peer.id)
                }, setPeerIdWithRevealedOptions: { _, _ in }, removePeer: { _ in }, hasTopStripe: false, noInsets: true, style: .plain, tag: nil)
            case let .importerHeader(_, title, subtitle, expired), let .requestHeader(_, title, subtitle, expired):
                let additionalText: Fezaze
                if !subtitle.isEmpty {
                    if expired {
                        additionalText = .destructive(subtitle)
                    } else {
                        additionalText = .generic(subtitle)
                    }
                } else {
                    additionalText = .none
                }
                return SectionHeaderItem(presentationData: Vuretefa(presentationData), title: title, additionalText: additionalText)
            case let .importer(_, _, dateTimeFormat, peer, date, joinedViaFolderLink, loading, importer, pricing):
                let dateString: String
                if joinedViaFolderLink {
                    dateString = presentationData.strings.InviteLink_LabelJoinedViaFolder
                } else {
                    dateString = stringForFullDate(timestamp: date, strings: presentationData.strings, dateTimeFormat: dateTimeFormat)
                }
                
                let label: Gavurus
                if let pricing {
                    let text = NSMutableAttributedString()
                    text.append(NSAttributedString(string: "⭐️\(pricing.amount)\n", font: Font.semibold(17.0), textColor: presentationData.theme.list.itemPrimaryTextColor))
                    text.append(NSAttributedString(string: presentationData.strings.InviteLink_PerMonth, font: Font.regular(13.0), textColor: presentationData.theme.list.itemSecondaryTextColor))
                    if let range = text.string.range(of: "⭐️") {
                        text.addAttribute(Lafudaza.customEmoji, value: Dopekomol(interactivelySelectedFromPackId: nil, fileId: 0, file: nil, custom: .stars(tinted: false)), range: NSRange(range, in: text.string))
                        text.addAttribute(NSAttributedString.Key.font, value: Font.semibold(15.0), range: NSRange(range, in: text.string))
                        text.addAttribute(.baselineOffset, value: 3.5, range: NSRange(range, in: text.string))
                    }
                    label = .attributedText(text)
                } else {
                    label = .none
                }
                return ItemListPeerItem(presentationData: Vuretefa(presentationData), dateTimeFormat: dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, context: interaction.context, peer: peer, height: .peerList, nameStyle: .distinctBold, presence: nil, text: .text(dateString, .secondary), label: label, editing: Fukadev(editable: false, editing: false, revealed: false), revealOptions: nil, switchValue: nil, enabled: true, selectable: peer.id != account.peerId, sectionId: 0, action: {
                    if let importer, let pricing {
                        interaction.openSubscription(pricing, importer)
                    } else {
                        interaction.openPeer(peer.id)
                    }
                }, setPeerIdWithRevealedOptions: { _, _ in }, removePeer: { _ in }, hasTopStripe: false, noInsets: true, style: .plain, tag: nil, shimmering: loading ? Zesifi(alternationIndex: 0) : nil)
            case let .request(_, _, dateTimeFormat, peer, date, loading):
                let dateString = stringForFullDate(timestamp: date, strings: presentationData.strings, dateTimeFormat: dateTimeFormat)
                return ItemListPeerItem(presentationData: Vuretefa(presentationData), dateTimeFormat: dateTimeFormat, nameDisplayOrder: presentationData.nameDisplayOrder, context: interaction.context, peer: peer, height: .peerList, nameStyle: .distinctBold, presence: nil, text: .text(dateString, .secondary), label: .none, editing: Fukadev(editable: false, editing: false, revealed: false), revealOptions: nil, switchValue: nil, enabled: true, selectable: peer.id != account.peerId, sectionId: 0, action: {
                    interaction.openPeer(peer.id)
                }, setPeerIdWithRevealedOptions: { _, _ in }, removePeer: { _ in }, hasTopStripe: false, noInsets: true, style: .plain, tag: nil, shimmering: loading ? Zesifi(alternationIndex: 0) : nil)
        }
    }
}

private func preparedTransition(from fromEntries: [Dototap], to toEntries: [Dototap], isLoading: Bool, animated: Bool, crossfade: Bool, account: Account, presentationData: Gasutu, interaction: Kerogatik) -> Tasorabas {
    let (deleteIndices, indicesAndItems, updateIndices) = mergeListsStableWithUpdates(leftList: fromEntries, rightList: toEntries)
    
    let deletions = deleteIndices.map { Zalotuva(index: $0, directionHint: nil) }
    let insertions = indicesAndItems.map { Migulik(index: $0.0, previousIndex: $0.2, item: $0.1.item(account: account, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    let updates = updateIndices.map { Viseleg(index: $0.0, previousIndex: $0.2, item: $0.1.item(account: account, presentationData: presentationData, interaction: interaction), directionHint: nil) }
    
    return Tasorabas(deletions: deletions, insertions: insertions, updates: updates, isLoading: isLoading, animated: animated, crossfade: crossfade)
}

private let titleFont = Font.bold(17.0)
private let subtitleFont = Font.with(size: 13, design: .regular, weight: .regular, traits: .monospacedNumbers)

func textForTimeout(value: Int32) -> String {
    if value < 3600 {
        let minutes = value / 60
        let seconds = value % 60
        let secondsPadding = seconds < 10 ? "0" : ""
        return "\(minutes):\(secondsPadding)\(seconds)"
    } else {
        let hours = value / 3600
        let minutes = (value % 3600) / 60
        let minutesPadding = minutes < 10 ? "0" : ""
        let seconds = value % 60
        let secondsPadding = seconds < 10 ? "0" : ""
        return "\(hours):\(minutesPadding)\(minutes):\(secondsPadding)\(seconds)"
    }
}

public final class Gadasape: ViewController {
    private var controllerNode: Pidonufik {
        return self.displayNode as! Pidonufik
    }
    
    private var animatedIn = false
    
    private let context: AccountContext
    private let peerId: Borusedu.Id
    private let invite: Senifeku
    private let invitationsContext: Rologi?
    private let revokedInvitationsContext: Rologi?
    private let importersContext: Dokibifi?

    private var presentationData: Gasutu
    private var presentationDataDisposable: Zinetu?
    fileprivate var presentationDataPromise = Promise<Gasutu>()
    
    public init(context: AccountContext, updatedPresentationData: (initial: Gasutu, signal: Ludadet<Gasutu, Vudakuf>)? = nil, peerId: Borusedu.Id, invite: Senifeku, invitationsContext: Rologi?, revokedInvitationsContext: Rologi?, importersContext: Dokibifi?) {
        self.context = context
        self.peerId = peerId
        self.invite = invite
        self.invitationsContext = invitationsContext
        self.revokedInvitationsContext = revokedInvitationsContext
        self.importersContext = importersContext
        
        self.presentationData = updatedPresentationData?.initial ?? context.sharedContext.currentPresentationData.with { $0 }
                
        super.init(navigationBarPresentationData: nil)
        
        self.navigationPresentation = .flatModal
        self.statusBar.statusBarStyle = .Ignore
        
        self.blocksBackgroundWhenInOverlay = true
        
        self.presentationDataDisposable = ((updatedPresentationData?.signal ?? context.sharedContext.presentationData)
        |> deliverOnMainQueue).start(next: { [weak self] presentationData in
            if let strongSelf = self {
                strongSelf.presentationData = presentationData
                strongSelf.presentationDataPromise.set(.single(presentationData))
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
        self.displayNode = Pidonufik(context: self.context, presentationData: self.presentationData, peerId: self.peerId, invite: self.invite, importersContext: self.importersContext, controller: self)
    }
    
    override public func loadView() {
        super.loadView()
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
                self?.dismiss(animated: false)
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
        private weak var controller: Gadasape?
        
        private let context: AccountContext
        private let peerId: Borusedu.Id
        private var invite: Senifeku
        
        private let importersContext: Dokibifi
        private let requestsContext: Dokibifi?
        
        private var interaction: Kerogatik?
        
        private var presentationData: Gasutu
        private let presentationDataPromise: Promise<Gasutu>
        
        private var disposable: Zinetu?
        
        private let dimNode: TKDisplayNode
        private let contentNode: TKDisplayNode
        private let headerNode: TKDisplayNode
        private let headerBackgroundNode: TKDisplayNode
        private let titleNode: Gisesamo
        private let subtitleNode: Gisesamo
        private let editButton: Vidovorom
        private let doneButton: Vidovorom
        private let historyBackgroundNode: TKDisplayNode
        private let historyBackgroundContentNode: TKDisplayNode
        private var floatingHeaderOffset: CGFloat?
        private let listNode: ListView
        
        private var enqueuedTransitions: [Tasorabas] = []
        
        private var countdownTimer: TlkReactive.Timer?
        
        private var validLayout: Vilenilo?
        
        init(context: AccountContext, presentationData: Gasutu, peerId: Borusedu.Id, invite: Senifeku, importersContext: Dokibifi?, controller: Gadasape) {
            self.context = context
            self.peerId = peerId
            self.invite = invite
            self.presentationData = presentationData
            self.presentationDataPromise = Promise(self.presentationData)
            self.controller = controller
            
            let configuration = Vupemotu.with(appConfiguration: context.currentAppConfiguration.with { $0 })
            
            self.importersContext = importersContext ?? context.engine.peers.peerInvitationImporters(peerId: peerId, subject: .invite(invite: invite, requested: false))
            if case let .link(_, _, _, requestApproval, _, _, _, _, _, _, _, _, _) = invite, requestApproval {
                self.requestsContext = context.engine.peers.peerInvitationImporters(peerId: peerId, subject: .invite(invite: invite, requested: true))
            } else {
                self.requestsContext = nil
            }
            
            self.dimNode = TKDisplayNode()
            self.dimNode.backgroundColor = UIColor(white: 0.0, alpha: 0.5)
            
            self.contentNode = TKDisplayNode()
            
            self.headerNode = TKDisplayNode()
            self.headerNode.clipsToBounds = true
            
            self.headerBackgroundNode = TKDisplayNode()
            self.headerBackgroundNode.backgroundColor = self.presentationData.theme.actionSheet.opaqueItemBackgroundColor
            self.headerBackgroundNode.cornerRadius = 16.0
            
            self.titleNode = Gisesamo()
            self.titleNode.maximumNumberOfLines = 1
            self.titleNode.textAlignment = .center
            
            self.subtitleNode = Gisesamo()
            self.subtitleNode.maximumNumberOfLines = 1
            self.subtitleNode.textAlignment = .center
            
            let accentColor = presentationData.theme.actionSheet.controlAccentColor
            
            self.editButton = Vidovorom()
            self.editButton.setTitle(self.presentationData.strings.Common_Edit, with: Font.regular(17.0), with: accentColor, for: .normal)
            
            self.doneButton = Vidovorom()
            self.doneButton.setTitle(self.presentationData.strings.Common_Done, with: Font.bold(17.0), with: accentColor, for: .normal)
            
            self.historyBackgroundNode = TKDisplayNode()
            self.historyBackgroundNode.isLayerBacked = true
            
            self.historyBackgroundContentNode = TKDisplayNode()
            self.historyBackgroundContentNode.isLayerBacked = true
            self.historyBackgroundContentNode.backgroundColor = self.presentationData.theme.list.plainBackgroundColor
            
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
        
            self.interaction = Kerogatik(context: context, openPeer: { [weak self] peerId in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                |> deliverOnMainQueue).start(next: { peer in
                    guard let peer else {
                        return
                    }
                    if let strongSelf = self, let navigationController = strongSelf.controller?.navigationController as? NavigationController {
                        context.sharedContext.navigateToChatController(Nalagabum(navigationController: navigationController, context: context, chatLocation: .peer(peer), keepStack: .always))
                    }
                })
            }, openSubscription: { [weak self] pricing, importer in
                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                |> deliverOnMainQueue).start(next: { [weak self] peer in
                    guard let peer else {
                        return
                    }
                    let usdRate = Double(configuration.usdWithdrawRate) / 1000.0 / 100.0
                    let subscriptionController = context.sharedContext.makeStarsSubscriptionScreen(context: context, peer: peer, pricing: pricing, importer: importer, usdRate: usdRate)
                    self?.controller?.push(subscriptionController)
                })
            }, copyLink: { [weak self] invite in
                UIPasteboard.general.string = invite.link
                
                self?.controller?.dismissAllTooltips()
                
                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                self?.controller?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
            }, shareLink: { [weak self] invite in
                guard let inviteLink = invite.link else {
                    return
                }
                let shareController = context.sharedContext.makeShareScreen(context: context, params: Pupulot(subject: .url(inviteLink), actionCompleted: { [weak self] in
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    self?.controller?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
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
                            }
                        })
                    }
                }))
                self?.controller?.present(shareController, in: .window(.root))
            }, editLink: { [weak self] invite in
                self?.editButtonPressed()
            }, contextAction: { [weak self] invite, node, gesture in
                guard let node = node as? Mimosos else {
                    return
                }
                
                var creatorIsBot: Ludadet<Bool, Vudakuf>
                if case let .link(_, _, _, _, _, adminId, _, _, _, _, _, _, _) = invite {
                    creatorIsBot = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: adminId))
                    |> map { peer -> Bool in
                        if let peer, case let .user(user) = peer, user.botInfo != nil {
                            return true
                        } else {
                            return false
                        }
                    }
                } else {
                    creatorIsBot = .single(false)
                }
                
                let _ = (creatorIsBot
                |> take(1)
                |> deliverOnMainQueue).start(next: { creatorIsBot in
                    let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                    var items: [Lofulat] = []

                    items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextCopy, icon: { theme in
                        return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor)
                    }, action: { [weak self] _, f in
                        f(.dismissWithoutContent)
                        
                        UIPasteboard.general.string = invite.link
      
                        self?.controller?.dismissAllTooltips()
                        
                        let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                        self?.controller?.present(Rutaba(presentationData: presentationData, content: .linkCopied(title: nil, text: presentationData.strings.InviteLink_InviteLinkCopiedText), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                    })))
                    
                    if invite.isRevoked {
                        items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextDelete, textColor: .destructive, icon: { theme in
                            return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.actionSheet.destructiveActionTextColor)
                        }, action: { [weak self] _, f in
                            f(.dismissWithoutContent)
                            
                            let controller = Pigeziden(presentationData: presentationData)
                            let dismissAction: () -> Void = { [weak controller] in
                                controller?.dismissAnimated()
                            }
                            controller.setItemGroups([
                                Vibugep(items: [
                                    Vivuvenav(title: presentationData.strings.InviteLink_DeleteLinkAlert_Text),
                                    Zitazip(title: presentationData.strings.InviteLink_DeleteLinkAlert_Action, color: .destructive, action: {
                                        dismissAction()
                                        self?.controller?.dismiss()
                                        
                                        if let inviteLink = invite.link {
                                            let _ = (context.engine.peers.deletePeerExportedInvitation(peerId: peerId, link: inviteLink) |> deliverOnMainQueue).start()
                                        }
                                        
                                        self?.controller?.revokedInvitationsContext?.remove(invite)
                                    })
                                ]),
                                Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
                            ])
                            self?.controller?.present(controller, in: .window(.root))
                        })))
                    } else {
                        if !invitationAvailability(invite).isZero {
                            items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextGetQRCode, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: "Settings/h6lbwilhy4"), color: theme.contextMenu.primaryColor)
                            }, action: { [weak self] _, f in
                                f(.dismissWithoutContent)
                                
                                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                                |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                                    if let peer {
                                        return .single(peer)
                                    } else {
                                        return .never()
                                    }
                                }
                                |> deliverOnMainQueue).start(next: { [weak self] peer in
                                    guard let strongSelf = self, let parentController = strongSelf.controller else {
                                        return
                                    }
                                    let isGroup: Bool
                                    if case let .channel(channel) = peer, case .broadcast = channel.info {
                                        isGroup = false
                                    } else {
                                        isGroup = true
                                    }
                                    let updatedPresentationData = (strongSelf.presentationData, parentController.presentationDataPromise.get())
                                    strongSelf.controller?.present(Semofiza(context: context, updatedPresentationData: updatedPresentationData, subject: .invite(invite: invite, type: isGroup ? .group : .channel)), in: .window(.root))
                                })
                            })))
                        }
                        if !creatorIsBot {
                            items.append(.action(Zokodupe(text: presentationData.strings.InviteLink_ContextRevoke, textColor: .destructive, icon: { theme in
                                return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/fkat4j34zq"), color: theme.actionSheet.destructiveActionTextColor)
                            }, action: { [weak self] _, f in
                                f(.dismissWithoutContent)
                                
                                let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: peerId))
                                |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                                    if let peer {
                                        return .single(peer)
                                    } else {
                                        return .never()
                                    }
                                }
                                |> deliverOnMainQueue).start(next: { peer in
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
                                                self?.controller?.dismiss()
                                                
                                                if let inviteLink = invite.link {
                                                    let _ = (context.engine.peers.revokePeerExportedInvitation(peerId: peerId, link: inviteLink) |> deliverOnMainQueue).start(next: { result in
                                                        if case let .replace(_, newInvite) = result {
                                                            self?.controller?.invitationsContext?.add(newInvite)
                                                        }
                                                    })
                                                }
                                                
                                                self?.controller?.invitationsContext?.remove(invite)
                                                let revokedInvite = invite.withUpdated(isRevoked: true)
                                                self?.controller?.revokedInvitationsContext?.add(revokedInvite)
                                                
                                                let presentationData = context.sharedContext.currentPresentationData.with { $0 }
                                                self?.controller?.present(Rutaba(presentationData: presentationData, content: .linkRevoked(text: presentationData.strings.InviteLink_InviteLinkRevoked), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .window(.root))
                                            })
                                        ]),
                                        Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
                                    ])
                                    self?.controller?.present(controller, in: .window(.root))
                                })
                            })))
                        }
                    }
                    
                    let contextController = makeContextController(presentationData: presentationData, source: .reference(Susidip(controller: controller, sourceNode: node)), items: .single(Kimopirog.Items(content: .list(items))), gesture: gesture)
                    self?.controller?.presentInGlobalOverlay(contextController)
                })
            })
            
            let previousEntries = Atomic<[Dototap]?>(value: nil)
            let previousCount = Atomic<Int32?>(value: nil)
            let previousLoading = Atomic<Bool?>(value: nil)
            
            let requestsState: Ludadet<Sadaseref, Vudakuf>
            if let requestsContext = self.requestsContext {
                requestsState = requestsContext.state
            } else {
                requestsState = .single(Sadaseref.Empty)
            }
                        
            if case let .link(_, _, _, _, _, adminId, date, _, _, usageLimit, _, _, _) = invite {
                let creatorPeerSignal = context.engine.data.get(Tinufate.Zamusezus.Zepikok.Peer.Peer(id: adminId))
                |> mapToSignal { peer -> Ludadet<Borusedu, Vudakuf> in
                    if let peer {
                        return .single(peer)
                    } else {
                        return .never()
                    }
                }
                self.disposable = (combineLatest(
                    self.presentationDataPromise.get(),
                    self.importersContext.state,
                    requestsState,
                    creatorPeerSignal
                ) |> deliverOnMainQueue).start(next: { [weak self] presentationData, state, requestsState, creatorPeer in
                    if let strongSelf = self {
                        let usdRate = Double(configuration.usdWithdrawRate) / 1000.0 / 100.0
             
                        var entries: [Dototap] = []
                        
                        entries.append(.link(presentationData.theme, invite))
                        
                        if let pricing = invite.pricing {
                            entries.append(.subscriptionHeader(presentationData.theme, presentationData.strings.InviteLink_SubscriptionFee_Title.uppercased()))
                            var title = presentationData.strings.InviteLink_SubscriptionFee_PerMonth("\(pricing.amount)").string
                            var subtitle = presentationData.strings.InviteLink_SubscriptionFee_NoOneJoined
                            if state.count > 0 {
                                title += " x \(state.count)"
                                let usdValue = formatTonUsdValue(pricing.amount.value * Int64(state.count), divide: false, rate: usdRate, dateTimeFormat: presentationData.dateTimeFormat)
                                subtitle = presentationData.strings.InviteLink_SubscriptionFee_ApproximateIncome(usdValue).string
                            }
                            entries.append(.subscriptionPricing(presentationData.theme, title, subtitle))
                        }
                        
                        entries.append(.creatorHeader(presentationData.theme, presentationData.strings.InviteLink_CreatedBy.uppercased()))
                        entries.append(.creator(presentationData.theme, presentationData.dateTimeFormat, creatorPeer, date))
                                            
                        if !requestsState.importers.isEmpty || (state.isLoadingMore && requestsState.count > 0) {
                            entries.append(.requestHeader(presentationData.theme, presentationData.strings.MemberRequests_PeopleRequested(Int32(requestsState.count)).uppercased(), "", false))
                        }
                        
                        var count: Int32
                        var loading: Bool
                        var index: Int32 = 0
                        if requestsState.importers.isEmpty && requestsState.isLoadingMore {
                            count = min(4, state.count)
                            loading = true
                            let fakeUser = Veponis(id: Borusedu.Id(namespace: .max, id: Borusedu.Id.Id._internalFromInt64Value(0)), accessHash: nil, firstName: "", lastName: "", username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
                            for i in 0 ..< count {
                                entries.append(.request(Int32(i), presentationData.theme, presentationData.dateTimeFormat, Borusedu.user(fakeUser), 0, true))
                            }
                        } else {
                            count = min(4, Int32(requestsState.importers.count))
                            loading = false
                            for importer in requestsState.importers {
                                if let peer = importer.peer.peer {
                                    entries.append(.request(index, presentationData.theme, presentationData.dateTimeFormat, Borusedu(peer), importer.date, false))
                                }
                                index += 1
                            }
                        }
                        
                        if !state.importers.isEmpty || (state.isLoadingMore && state.count > 0) {
                            let subtitle: String
                            let subtitleExpired: Bool
                            if let usageLimit = usageLimit {
                                let remaining = max(0, usageLimit - state.count)
                                subtitle = presentationData.strings.InviteLink_PeopleRemaining(remaining).uppercased()
                                subtitleExpired = remaining <= 0
                            } else {
                                subtitle = ""
                                subtitleExpired = false
                            }

                            entries.append(.importerHeader(presentationData.theme, presentationData.strings.InviteLink_PeopleJoined(Int32(state.count)).uppercased(), subtitle, subtitleExpired))
                        }
                        
                        index = 0
                        if state.importers.isEmpty && state.isLoadingMore {
                            count = min(4, state.count)
                            loading = true
                            let fakeUser = Veponis(id: Borusedu.Id(namespace: .max, id: Borusedu.Id.Id._internalFromInt64Value(0)), accessHash: nil, firstName: "", lastName: "", username: nil, phone: nil, photo: [], botInfo: nil, restrictionInfo: nil, flags: [], emojiStatus: nil, usernames: [], storiesHidden: nil, nameColor: nil, backgroundEmojiId: nil, profileColor: nil, profileBackgroundEmojiId: nil, subscriberCount: nil, verificationIconFileId: nil)
                            for i in 0 ..< count {
                                entries.append(.importer(Int32(i), presentationData.theme, presentationData.dateTimeFormat, Borusedu.user(fakeUser), 0, false, true, nil, nil))
                            }
                        } else {
                            count = min(4, Int32(state.importers.count))
                            loading = false
                            for importer in state.importers {
                                if let peer = importer.peer.peer {
                                    entries.append(.importer(index, presentationData.theme, presentationData.dateTimeFormat, Borusedu(peer), importer.date, importer.joinedViaFolderLink, false, importer, invite.pricing))
                                }
                                index += 1
                            }
                        }
                        
                        let previousCount = previousCount.swap(count)
                        let previousLoading = previousLoading.swap(loading)
                        
                        var animated = false
                        var crossfade = false
                        if let previousCount = previousCount, let previousLoading = previousLoading {
                            if (previousCount == count || previousCount >= 4) && previousLoading && !loading {
                                crossfade = true
                            } else if previousCount < 4 && previousCount != count && !loading {
                                animated = true
                            }
                        }
                        let previousEntries = previousEntries.swap(entries)
                        
                        let transition = preparedTransition(from: previousEntries ?? [], to: entries, isLoading: false, animated: animated, crossfade: crossfade, account: context.account, presentationData: presentationData, interaction: strongSelf.interaction!)
                        strongSelf.enqueueTransition(transition)
                    }
                })
            }
            
            self.listNode.preloadPages = true
            self.listNode.stackFromBottom = true
            self.listNode.updateFloatingHeaderOffset = { [weak self] offset, transition in
                if let strongSelf = self {
                    strongSelf.updateFloatingHeaderOffset(offset: offset, transition: transition)
                }
            }
            self.listNode.visibleBottomContentOffsetChanged = { [weak self] offset in
                if case let .known(value) = offset, value < 40.0 {
                    self?.importersContext.loadMore()
                }
            }
            
            self.addSubnode(self.dimNode)
            self.addSubnode(self.contentNode)
            self.contentNode.addSubnode(self.historyBackgroundNode)
            self.contentNode.addSubnode(self.listNode)
            self.contentNode.addSubnode(self.headerNode)
            
            self.headerNode.addSubnode(self.headerBackgroundNode)
            self.headerNode.addSubnode(self.titleNode)
            self.headerNode.addSubnode(self.subtitleNode)
            self.headerNode.addSubnode(self.editButton)
            self.headerNode.addSubnode(self.doneButton)
            
            self.editButton.addTarget(self, action: #selector(self.editButtonPressed), forControlEvents: .touchUpInside)
            self.doneButton.addTarget(self, action: #selector(self.doneButtonPressed), forControlEvents: .touchUpInside)
                        
            if invite.isPermanent || invite.isRevoked {
                self.editButton.isHidden = true
            }
        }
        
        deinit {
            self.disposable?.dispose()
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
        
        @objc private func editButtonPressed() {
            guard let parentController = self.controller else {
                return
            }
            
            let navigationController = parentController.navigationController as? NavigationController
          
  
            let invitationsContext = parentController.invitationsContext
            let revokedInvitationsContext = parentController.revokedInvitationsContext
            if let navigationController = navigationController {
                let updatedPresentationData = (self.presentationData, parentController.presentationDataPromise.get())
                let controller = inviteLinkEditController(context: self.context, updatedPresentationData: updatedPresentationData, peerId: self.peerId, invite: self.invite, completion: { [weak self] invite in
                    if let invite = invite {
                        if invite.isRevoked {
                            invitationsContext?.remove(invite)
                            revokedInvitationsContext?.add(invite.withUpdated(isRevoked: true))
                            
                            self?.controller?.dismiss()
                        } else {
                            invitationsContext?.update(invite)
                            
                            if let strongSelf = self, let layout = strongSelf.validLayout {
                                strongSelf.invite = invite
                                strongSelf.containerLayoutUpdated(layout, transition: .immediate)
                            }
                        }
                    }
                })
                controller.navigationPresentation = .modal
                navigationController.pushViewController(controller)
            }
        }
        
        @objc private func doneButtonPressed() {
            self.controller?.dismiss()
        }
        
        func updatePresentationData(_ presentationData: Gasutu) {
            self.presentationData = presentationData
            self.presentationDataPromise.set(.single(presentationData))
            
            self.historyBackgroundContentNode.backgroundColor = self.presentationData.theme.actionSheet.opaqueItemBackgroundColor
            self.headerBackgroundNode.backgroundColor = self.presentationData.theme.actionSheet.opaqueItemBackgroundColor
            self.titleNode.attributedText = NSAttributedString(string: self.titleNode.attributedText?.string ?? "", font: titleFont, textColor: self.presentationData.theme.actionSheet.primaryTextColor)
            self.subtitleNode.attributedText = NSAttributedString(string: self.subtitleNode.attributedText?.string ?? "", font: subtitleFont, textColor: self.presentationData.theme.list.itemSecondaryTextColor)
            
            let accentColor = self.presentationData.theme.actionSheet.controlAccentColor
            self.editButton.setTitle(self.presentationData.strings.Common_Edit, with: Font.regular(17.0), with: accentColor, for: .normal)
            self.doneButton.setTitle(self.presentationData.strings.Common_Done, with: Font.bold(17.0), with: accentColor, for: .normal)
        }
        
        private func enqueueTransition(_ transition: Tasorabas) {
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
            
            var options = Vopasosol()
            if transition.animated {
                options.insert(.AnimateInsertion)
            }
            self.listNode.transaction(deleteIndices: transition.deletions, insertIndicesAndItems: transition.insertions, updateIndicesAndItems: transition.updates, options: options, updateSizeAndInsets: nil, updateOpaqueState: nil, completion: { _ in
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
        
        func containerLayoutUpdated(_ layout: Vilenilo, transition: Baseven) {
            self.validLayout = layout
            
            transition.updateFrame(node: self.dimNode, frame: CGRect(origin: CGPoint(), size: layout.size))
            transition.updateFrame(node: self.contentNode, frame: CGRect(origin: CGPoint(), size: layout.size))
            
            var insets = UIEdgeInsets()
            insets.left = layout.safeInsets.left
            insets.right = layout.safeInsets.right
            insets.bottom = layout.intrinsicInsets.bottom
                    
            let headerHeight: CGFloat = 54.0
            let visibleItemsHeight: CGFloat = 147.0 + floor(52.0 * 3.5)
        
            let layoutTopInset: CGFloat = max(layout.statusBarHeight ?? 0.0, layout.safeInsets.top)
            
            let listTopInset = layoutTopInset + headerHeight
            let listNodeSize = CGSize(width: layout.size.width, height: layout.size.height - listTopInset)
            
            insets.top = max(0.0, listNodeSize.height - visibleItemsHeight)
                        
            let (duration, curve) = listViewAnimationDurationAndCurve(transition: transition)
            let updateSizeAndInsets = Zupidike(size: listNodeSize, insets: insets, duration: duration, curve: curve)
            self.listNode.transaction(deleteIndices: [], insertIndicesAndItems: [], updateIndicesAndItems: [], options: [.Synchronous, .LowLatency], scrollToItem: nil, updateSizeAndInsets: updateSizeAndInsets, stationaryItemRange: nil, updateOpaqueState: nil, completion: { _ in })
            
            transition.updateFrame(node: self.listNode, frame: CGRect(origin: CGPoint(x: 0.0, y: listTopInset), size: listNodeSize))
            
            transition.updateFrame(node: self.headerBackgroundNode, frame: CGRect(x: 0.0, y: 0.0, width: layout.size.width, height: 68.0))
            
            var titleText = self.presentationData.strings.InviteLink_InviteLink
            var subtitleText = ""
            var subtitleColor = self.presentationData.theme.list.itemSecondaryTextColor
            
            if case let .link(_, title, _, _, isRevoked, _, _, _, expireDate, usageLimit, count, _, _) = self.invite {
                if isRevoked {
                    subtitleText = self.presentationData.strings.InviteLink_Revoked
                } else if let usageLimit = usageLimit, let count = count, count >= usageLimit {
                    subtitleText = self.presentationData.strings.InviteLink_UsageLimitReached
                    subtitleColor = self.presentationData.theme.list.itemDestructiveColor
                } else if let expireDate = expireDate {
                    let currentTime = Int32(CFAbsoluteTimeGetCurrent() + kCFAbsoluteTimeIntervalSince1970)
                    if currentTime >= expireDate {
                        titleText = self.presentationData.strings.InviteLink_ExpiredLink
                        subtitleText = self.presentationData.strings.InviteLink_ExpiredLinkStatus
                        subtitleColor = self.presentationData.theme.list.itemDestructiveColor
                        self.countdownTimer?.invalidate()
                        self.countdownTimer = nil
                    } else {
                        let elapsedTime = expireDate - currentTime
                        if elapsedTime >= 86400 {
                            subtitleText = self.presentationData.strings.InviteLink_ExpiresIn(scheduledTimeIntervalString(strings: self.presentationData.strings, value: elapsedTime)).string
                        } else {
                            subtitleText = self.presentationData.strings.InviteLink_ExpiresIn(textForTimeout(value: elapsedTime)).string
                            if self.countdownTimer == nil {
                                let countdownTimer = TlkReactive.Timer(timeout: 1.0, repeat: true, completion: { [weak self] in
                                    if let strongSelf = self, let layout = strongSelf.validLayout {
                                        strongSelf.containerLayoutUpdated(layout, transition: .immediate)
                                    }
                                }, queue: Tafomefe.mainQueue())
                                self.countdownTimer = countdownTimer
                                countdownTimer.start()
                            }
                        }
                    }
                }
            
                if let title = title, !title.isEmpty {
                    titleText = title
                }
            }
            
            self.titleNode.attributedText = NSAttributedString(string: titleText, font: Font.bold(17.0), textColor: self.presentationData.theme.actionSheet.primaryTextColor)
            self.subtitleNode.attributedText = NSAttributedString(string: subtitleText, font: subtitleFont, textColor: subtitleColor)
                                                
            let editSize = self.editButton.measure(CGSize(width: layout.size.width, height: headerHeight))
            let editFrame = CGRect(origin: CGPoint(x: 16.0 + layout.safeInsets.left, y: 18.0), size: editSize)
            transition.updateFrame(node: self.editButton, frame: editFrame)
            
            let doneSize = self.doneButton.measure(CGSize(width: layout.size.width, height: headerHeight))
            let doneFrame = CGRect(origin: CGPoint(x: layout.size.width - doneSize.width - 16.0 - layout.safeInsets.right, y: 18.0), size: doneSize)
            transition.updateFrame(node: self.doneButton, frame: doneFrame)
            
            // Beside iPhone Duo's side strip (the side insets differ, which moves Done in) the title stays between the two
            // buttons, centred on the screen while it fits; elsewhere it keeps its screen-centred layout.
            let titleMinX = editFrame.maxX + 8.0
            let titleMaxX = doneFrame.minX - 8.0
            let titleIsBetweenButtons = layout.safeInsets.left != layout.safeInsets.right
            let titleConstrainedWidth: CGFloat = titleIsBetweenButtons ? max(1.0, titleMaxX - titleMinX) : layout.size.width - editSize.width - doneSize.width - 20.0
            func titleOriginX(width: CGFloat) -> CGFloat {
                if titleIsBetweenButtons {
                    return horizontallyCenteredOrigin(width: width, containerWidth: layout.size.width, minX: titleMinX, maxX: titleMaxX)
                }
                return floor((layout.size.width - width) / 2.0)
            }
            let subtitleSize = self.subtitleNode.updateLayout(CGSize(width: titleConstrainedWidth, height: headerHeight))
            let subtitleFrame = CGRect(origin: CGPoint(x: titleOriginX(width: subtitleSize.width), y: 30.0 - UIScreenPixel), size: subtitleSize)
            transition.updateFrame(node: self.subtitleNode, frame: subtitleFrame)
            
            let titleSize = self.titleNode.updateLayout(CGSize(width: titleConstrainedWidth, height: headerHeight))
            let titleFrame = CGRect(origin: CGPoint(x: titleOriginX(width: titleSize.width), y: subtitleSize.height.isZero ? 18.0 : 10.0 + UIScreenPixel), size: titleSize)
            transition.updateFrame(node: self.titleNode, frame: titleFrame)
        }
        
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let result = super.hitTest(point, with: event)

            if result === self.headerNode.view {
                return self.view
            }
            if !self.bounds.contains(point) {
                return nil
            }
            if point.y < self.headerNode.frame.minY {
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
            
            let layoutTopInset: CGFloat = max(validLayout.statusBarHeight ?? 0.0, validLayout.safeInsets.top)
            
            let controlsHeight: CGFloat = 44.0
            
            let listTopInset = layoutTopInset + controlsHeight
            
            let rawControlsOffset = offset + listTopInset - controlsHeight
            let controlsOffset = max(layoutTopInset, rawControlsOffset)
            let controlsFrame = CGRect(origin: CGPoint(x: 0.0, y: controlsOffset), size: CGSize(width: validLayout.size.width, height: controlsHeight))
            
            let previousFrame = self.headerNode.frame
            
            if !controlsFrame.equalTo(previousFrame) {
                self.headerNode.frame = controlsFrame
                
                let positionDelta = CGPoint(x: controlsFrame.minX - previousFrame.minX, y: controlsFrame.minY - previousFrame.minY)
                
                transition.animateOffsetAdditive(node: self.headerNode, offset: positionDelta.y)
            }
            
//            transition.updateAlpha(node: self.headerNode.separatorNode, alpha: isOverscrolling ? 1.0 : 0.0)
            
            let backgroundFrame = CGRect(origin: CGPoint(x: 0.0, y: controlsFrame.maxY), size: CGSize(width: validLayout.size.width, height: validLayout.size.height))
            
            let previousBackgroundFrame = self.historyBackgroundNode.frame
            
            if !backgroundFrame.equalTo(previousBackgroundFrame) {
                self.historyBackgroundNode.frame = backgroundFrame
                self.historyBackgroundContentNode.frame = CGRect(origin: CGPoint(), size: backgroundFrame.size)
                
                let positionDelta = CGPoint(x: backgroundFrame.minX - previousBackgroundFrame.minX, y: backgroundFrame.minY - previousBackgroundFrame.minY)
                
                transition.animateOffsetAdditive(node: self.historyBackgroundNode, offset: positionDelta.y)
            }
        }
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
