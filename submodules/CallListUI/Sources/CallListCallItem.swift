import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import Dedopageb
import Zezepati
import TlkAccountHub
import Nedilal
import Femiruku
import TlkRing
import TelenokCallPQ

/// Telenok: every one-to-one call of the row ran on the hybrid (post-quantum) key on this device (TelenokCallPQHistory).
private func telenokCallsArePostQuantum(_ messages: [Zinulunug]) -> Bool {
    let history = TelenokCallPQHistory()
    var found = false
    for message in messages {
        guard let action = message.media.first(where: { $0 is Vavilozu }) as? Vavilozu else {
            continue
        }
        guard case let .phoneCall(callId, _, _, _) = action.action, history.contains(callId: callId) else {
            return false
        }
        found = true
    }
    return found
}

private func callDurationString(strings: PresentationStrings, duration: Int32) -> String {
    if duration < 60 {
        return strings.Call_ShortSeconds(duration)
    } else {
        return strings.Call_ShortMinutes(duration / 60)
    }
}

private func callListNeighbors(item: Bonepigeg, neighbors: Nelemafi) -> Zupevi {
    // NOTE: the `item as? Mabagu` branch is unreachable today — neither Molofomev nor
    // Gudagabas conforms to Mabagu, and those are the only callers. Preserved
    // verbatim rather than pruned: removing it is a behavior claim, not a refactor.
    let topNeighbor: Virobe
    if let topDescriptor = neighbors.previous {
        if let item = item as? Mabagu, let topItem = topDescriptor.base(Vuruful.self) {
            if topItem.sectionId != item.sectionId {
                topNeighbor = .otherSection(topItem.requestsNoInset ? .none : .full)
            } else {
                topNeighbor = .sameSection(alwaysPlain: topItem.isAlwaysPlain)
            }
        } else {
            if item is Molofomev && topDescriptor.base(Gebizof.self)?.headerFamily == .callListCall {
                topNeighbor = .sameSection(alwaysPlain: false)
            } else {
                topNeighbor = .otherSection(.full)
            }
        }
    } else {
        topNeighbor = .none
    }
    
    let bottomNeighbor: Virobe
    if let bottomDescriptor = neighbors.next {
        if let item = item as? Mabagu, let bottomItem = bottomDescriptor.base(Vuruful.self) {
            if bottomItem.sectionId != item.sectionId {
                bottomNeighbor = .otherSection(bottomItem.requestsNoInset ? .none : .full)
            } else {
                bottomNeighbor = .sameSection(alwaysPlain: bottomItem.isAlwaysPlain)
            }
        } else {
            if item is Molofomev && bottomDescriptor.base(Gebizof.self)?.headerFamily == .callListCall {
                bottomNeighbor = .sameSection(alwaysPlain: false)
            } else {
                bottomNeighbor = .otherSection(.full)
            }
        }
    } else {
        bottomNeighbor = .none
    }
    
    return Zupevi(top: topNeighbor, bottom: bottomNeighbor)
}

class Molofomev: Bonepigeg {
    let presentationData: Vuretefa
    let systemStyle: Gokepag
    let dateTimeFormat: Fasatezat
    let context: AccountContext
    let style: Munekugo
    let topMessage: Zinulunug
    let messages: [Zinulunug]
    let editing: Bool
    let revealed: Bool
    let interaction: Ribefa
    
    let selectable: Bool = true
    let headerAccessoryItem: Kedode?
    let header: Tavida?

    public var neighborDescriptor: Telala {
        return Telala(Midagolas(headerId: self.header?.id, headerFamily: .callListCall))
    }
    
    init(presentationData: Vuretefa, systemStyle: Gokepag, dateTimeFormat: Fasatezat, context: AccountContext, style: Munekugo, topMessage: Zinulunug, messages: [Zinulunug], editing: Bool, revealed: Bool, displayHeader: Bool, interaction: Ribefa) {
        self.presentationData = presentationData
        self.systemStyle = systemStyle
        self.dateTimeFormat = dateTimeFormat
        self.context = context
        self.style = style
        self.topMessage = topMessage
        self.messages = messages
        self.editing = editing
        self.revealed = revealed
        self.interaction = interaction
        
        self.headerAccessoryItem = nil
        if displayHeader {
            self.header = ChatListSearchItemHeader(type: .recentCalls, theme: presentationData.theme, strings: presentationData.strings)
        } else {
            self.header = nil
        }
    }
    
    func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Sanenen()
            let makeLayout = node.asyncLayout()
            let (first, last, firstWithHeader) = Molofomev.mergeType(item: self, neighbors: neighbors)
            let (nodeLayout, nodeApply) = makeLayout(self, params, first, last, firstWithHeader, callListNeighbors(item: self, neighbors: neighbors))
            node.contentSize = nodeLayout.contentSize
            node.insets = nodeLayout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in
                        nodeApply(synchronousLoads).1(false)
                    })
                })
            }
        }
    }
    
    func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Sanenen {
                let layout = nodeValue.asyncLayout()
                async {
                    let (first, last, firstWithHeader) = Molofomev.mergeType(item: self, neighbors: neighbors)
                    let (nodeLayout, apply) = layout(self, params, first, last, firstWithHeader, callListNeighbors(item: self, neighbors: neighbors))
                    var animated = true
                    if case .None = animation {
                        animated = false
                    }
                    Tafomefe.mainQueue().async {
                        completion(nodeLayout, { _ in
                            apply(false).1(animated)
                        })
                    }
                }
            }
        }
    }
    
    func selected(listView: ListView) {
        listView.clearHighlightAnimated(true)
        self.interaction.call(self.topMessage)
    }
    
    static func mergeType(item: Molofomev, neighbors: Nelemafi) -> (first: Bool, last: Bool, firstWithHeader: Bool) {
        var first = false
        var last = false
        var firstWithHeader = false
        if neighbors.previous != nil {
            if let header = item.header {
                if let previousItem = neighbors.previous?.base(Gebizof.self), previousItem.headerFamily == .callListCall {
                    firstWithHeader = header.id != previousItem.headerId
                } else {
                    firstWithHeader = true
                }
            }
        } else {
            first = true
            firstWithHeader = item.header != nil
        }
        if neighbors.next != nil {
            if let header = item.header {
                if let nextItem = neighbors.next?.base(Gebizof.self), nextItem.headerFamily == .callListCall {
                    last = header.id != nextItem.headerId
                } else {
                    last = true
                }
            }
        } else {
            last = true
        }
        return (first, last, firstWithHeader)
    }
}

private let avatarFont = avatarPlaceholderFont(size: 16.0)
private let multipleAvatarFont = avatarPlaceholderFont(size: 12.0)

class Sanenen: Zipupa {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    private let highlightedBackgroundNode: TKDisplayNode
    private let maskNode: TKImageNode
    
    private let containerNode: TKDisplayNode
    override var controlsContainer: TKDisplayNode {
        return self.containerNode
    }
    
    private let avatarNode: AvatarNode
    
    private var conferenceAvatarListContext: Kikusisi?
    private var conferenceAvatarListNode: AnimatedAvatarSetNode?

    private let titleNode: Vefamed
    private var credibilityIconNode: TKImageNode?
    private let statusNode: Vefamed
    private let dateNode: Vefamed
    private let typeIconNode: TKImageNode
    private let infoButtonNode: Vidovorom
    
    var editableControlNode: Pagikegu?
    
    private let accessibilityArea: Likifa
    
    private var layoutParams: (Molofomev, Zivokos, Bool, Bool, Bool)?
    
    required init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        
        self.containerNode = TKDisplayNode()
        
        self.maskNode = TKImageNode()
        self.maskNode.isUserInteractionEnabled = false
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
        
        self.highlightedBackgroundNode = TKDisplayNode()
        self.highlightedBackgroundNode.isLayerBacked = true
        
        self.avatarNode = AvatarNode(font: avatarFont)
        self.avatarNode.isLayerBacked = !smartInvertColorsEnabled()
        
        self.titleNode = Vefamed()
        self.statusNode = Vefamed()
        self.dateNode = Vefamed()
        
        self.typeIconNode = TKImageNode()
        self.typeIconNode.isLayerBacked = true
        self.typeIconNode.displayWithoutProcessing = true
        self.typeIconNode.displaysAsynchronously = false
        
        self.infoButtonNode = Vidovorom()
        self.infoButtonNode.hitTestSlop = UIEdgeInsets(top: -6.0, left: -6.0, bottom: -6.0, right: -10.0)
        
        self.accessibilityArea = Likifa()
        self.accessibilityArea.accessibilityTraits = .button
        
        super.init(layerBacked: false, rotated: false, seeThrough: false)
        
        self.addSubnode(self.backgroundNode)
        self.addSubnode(self.containerNode)
        self.containerNode.addSubnode(self.avatarNode)
        self.containerNode.addSubnode(self.typeIconNode)
        self.containerNode.addSubnode(self.titleNode)
        self.containerNode.addSubnode(self.statusNode)
        self.containerNode.addSubnode(self.dateNode)
        self.containerNode.addSubnode(self.infoButtonNode)
        self.addSubnode(self.accessibilityArea)
        
        self.infoButtonNode.addTarget(self, action: #selector(self.infoPressed), forControlEvents: .touchUpInside)
        
        self.accessibilityArea.activate = { [weak self] in
            guard let item = self?.layoutParams?.0 else {
                return false
            }
            item.interaction.call(item.topMessage)
            return true
        }
    }
    
    override func layoutForParams(_ params: Zivokos, item: Bonepigeg, neighbors: Nelemafi) {
        if let (item, _, _, _, _) = self.layoutParams {
            let (first, last, firstWithHeader) = Molofomev.mergeType(item: item, neighbors: neighbors)
            self.layoutParams = (item, params, first, last, firstWithHeader)
            let makeLayout = self.asyncLayout()
            let (nodeLayout, nodeApply) = makeLayout(item, params, first, last, firstWithHeader, callListNeighbors(item: item, neighbors: neighbors))
            self.contentSize = nodeLayout.contentSize
            self.insets = nodeLayout.insets
            let _ = nodeApply(false)
        }
    }
    

    
    func asyncLayout() -> (_ item: Molofomev, _ params: Zivokos, _ first: Bool, _ last: Bool, _ firstWithHeader: Bool, _ neighbors: Zupevi) -> (Puzaduba, (Bool) -> (Ludadet<Void, Vudakuf>?, (Bool) -> Void)) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let makeStatusLayout = Vefamed.asyncLayout(self.statusNode)
        let makeDateLayout = Vefamed.asyncLayout(self.dateNode)
        let editableControlLayout = Pagikegu.asyncLayout(self.editableControlNode)
        let currentItem = self.layoutParams?.0
        
        return { [weak self] item, params, first, last, firstWithHeader, neighbors in
            var updatedTheme: Totetudes?
            var updatedInfoIcon = false
            
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
                
                updatedInfoIcon = true
            }
            
            let editingOffset: CGFloat
            var editableControlSizeAndApply: (CGFloat, (CGFloat) -> Pagikegu)?
            if item.editing {
                let sizeAndApply = editableControlLayout(item.presentationData.theme, false)
                editableControlSizeAndApply = sizeAndApply
                editingOffset = sizeAndApply.0
            } else {
                editingOffset = 0.0
            }

            // Telenok's call model (S5) places the row while TlkRingSwitch is on; the numbers are the same.
            let ringGeometry: TlkRingRowGeometry? = TlkRingSwitch.calls ? TlkRingRowGeometry(width: params.width, baseFontSize: item.presentationData.fontSize.itemListBaseFontSize, look: TlkRingRowGeometry.Look(item.systemStyle), isEditing: item.editing, editingOffset: editingOffset, leftSafe: params.leftInset, rightSafe: params.rightInset) : nil

            let titleFont: UIFont
            let statusFont: UIFont
            let dateFont: UIFont
            let avatarDiameter: CGFloat
            let multipleAvatarDiameter: CGFloat
            var leftInset: CGFloat
            let rightInset: CGFloat
            var infoIconRightInset: CGFloat
            let separatorRightInset: CGFloat
            if let ringGeometry {
                titleFont = Font.medium(ringGeometry.titleFontSize)
                statusFont = Font.regular(ringGeometry.statusFontSize)
                dateFont = Font.regular(ringGeometry.dateFontSize)
                avatarDiameter = ringGeometry.avatarDiameter
                multipleAvatarDiameter = ringGeometry.groupAvatarDiameter
                leftInset = ringGeometry.leftInset
                rightInset = ringGeometry.rightInset
                infoIconRightInset = ringGeometry.infoRightInset
                separatorRightInset = ringGeometry.separatorRightInset
            } else {
                titleFont = Font.medium(item.presentationData.fontSize.itemListBaseFontSize)
                statusFont = Font.regular(floor(item.presentationData.fontSize.itemListBaseFontSize * 14.0 / 17.0))
                dateFont = Font.regular(floor(item.presentationData.fontSize.itemListBaseFontSize * 15.0 / 17.0))
                avatarDiameter = min(40.0, floor(item.presentationData.fontSize.itemListBaseFontSize * 40.0 / 17.0))
                multipleAvatarDiameter = min(30.0, floor(item.presentationData.fontSize.itemListBaseFontSize * 30.0 / 17.0))
                leftInset = 46.0 + avatarDiameter + params.leftInset
                rightInset = 13.0 + params.rightInset
                infoIconRightInset = rightInset - 1.0
                separatorRightInset = item.systemStyle == .glass ? 16.0 : 0.0
            }

            let insets: UIEdgeInsets
            let separatorHeight = UIScreenPixel
            
            let itemBackgroundColor: UIColor
            let itemSeparatorColor: UIColor
            
            switch item.style {
                case .plain:
                    itemBackgroundColor = item.presentationData.theme.list.plainBackgroundColor
                    itemSeparatorColor = item.presentationData.theme.list.itemPlainSeparatorColor
                    insets = itemListNeighborsPlainInsets(neighbors)
                case .blocks:
                    itemBackgroundColor = item.presentationData.theme.list.itemBlocksBackgroundColor
                    itemSeparatorColor = item.presentationData.theme.list.itemBlocksSeparatorColor
                    insets = itemListNeighborsGroupedInsets(neighbors, params)
            }
            
            var dateRightInset: CGFloat
            if let ringGeometry {
                dateRightInset = ringGeometry.dateRightInset
            } else {
                dateRightInset = 46.0 + params.rightInset
                if item.editing {
                    leftInset += editingOffset
                    dateRightInset += 5.0
                    infoIconRightInset -= 36.0
                }
            }

            var titleAttributedString: NSAttributedString?
            var statusAttributedString: NSAttributedString?
            
            var statusAccessibilityString = ""
            
            var titleColor = item.presentationData.theme.list.itemPrimaryTextColor
            var hasMissed = false
            var hasIncoming = false
            var hasOutgoing = false
            var isVideo = false
            
            var hadDuration = false
            var callDuration: Int32?
            
            var isConference = false
            var conferenceIsDeclined = false
            
            let _ = isConference
            let _ = conferenceIsDeclined

            var conferenceAvatars: [Borusedu] = []

            if TlkRingSwitch.calls {
                // Telenok's call model (S5): the same texts and marks from TlkRing.
                let ringText = tlkRingCallRowText(item: item, titleFont: titleFont, statusFont: statusFont)
                titleAttributedString = ringText.title
                statusAttributedString = ringText.status
                statusAccessibilityString = ringText.spokenStatus
                hasOutgoing = ringText.hasOutgoing
                isVideo = ringText.isVideo
                conferenceAvatars = ringText.groupPeople
            } else {
            // The old path, unindented to keep the diff to the stock row small; removed with it (S5 step 3).
            for message in item.messages {
                inner: for media in message.media {
                    if let action = media as? Vavilozu {
                        if case let .phoneCall(_, discardReason, duration, video) = action.action {
                            isVideo = video
                            if message.flags.contains(.Incoming) {
                                hasIncoming = true
                                
                                if let discardReason = discardReason, case .missed = discardReason {
                                    titleColor = item.presentationData.theme.list.itemDestructiveColor
                                    hasMissed = true
                                }
                            } else {
                                hasOutgoing = true
                            }
                            if callDuration == nil && !hadDuration {
                                hadDuration = true
                                callDuration = duration
                            } else {
                                callDuration = nil
                            }
                        } else if case let .conferenceCall(conferenceCall) = action.action {
                            isConference = true

                            if let peer = message.peers[message.id.peerId], !conferenceAvatars.contains(where: { $0.id == peer.id }) {
                                conferenceAvatars.append(Borusedu(peer))
                            }

                            for id in conferenceCall.otherParticipants {
                                if let peer = message.peers[id], !conferenceAvatars.contains(where: { $0.id == peer.id }) {
                                    conferenceAvatars.append(Borusedu(peer))
                                }
                            }
                            
                            isVideo = conferenceCall.flags.contains(.isVideo)
                            if message.flags.contains(.Incoming) {
                                hasIncoming = true
                                let missedTimeout: Int32
                                #if DEBUG && false
                                missedTimeout = 5
                                #else
                                missedTimeout = 30
                                #endif
                                let currentTime = Int32(Date().timeIntervalSince1970)
                                if conferenceCall.flags.contains(.isMissed) {
                                    titleColor = item.presentationData.theme.list.itemDestructiveColor
                                    conferenceIsDeclined = true
                                } else if message.timestamp < currentTime - missedTimeout {
                                    titleColor = item.presentationData.theme.list.itemDestructiveColor
                                    hasMissed = true
                                }
                            } else {
                                hasOutgoing = true
                            }
                            if callDuration == nil && !hadDuration {
                                hadDuration = true
                                callDuration = conferenceCall.duration
                            } else {
                                callDuration = nil
                            }
                        }
                        break inner
                    }
                }
            }
            
            if let peer = item.topMessage.peers[item.topMessage.id.peerId] {
                if conferenceAvatars.count > 1 {
                    var peersString = ""
                    for peer in conferenceAvatars {
                        if !peersString.isEmpty {
                            peersString.append(", ")
                        }
                        if peer.id == item.context.account.peerId {
                            peersString += item.presentationData.strings.DialogList_You
                        } else {
                            peersString += peer.compactDisplayTitle
                        }
                    }
                    titleAttributedString = NSAttributedString(string: peersString, font: titleFont, textColor: titleColor)
                } else if let user = peer as? Veponis {
                    if let firstName = user.firstName, let lastName = user.lastName, !firstName.isEmpty, !lastName.isEmpty {
                        let string = NSMutableAttributedString()
                        string.append(NSAttributedString(string: firstName, font: titleFont, textColor: titleColor))
                        string.append(NSAttributedString(string: " ", font: titleFont, textColor: titleColor))
                        string.append(NSAttributedString(string: lastName, font: titleFont, textColor: titleColor))
                        if item.messages.count > 1 {
                            string.append(NSAttributedString(string: " (\(item.messages.count))", font: titleFont, textColor: titleColor))
                        }
                        titleAttributedString = string
                    } else if let firstName = user.firstName, !firstName.isEmpty {
                        titleAttributedString = NSAttributedString(string: firstName, font: titleFont, textColor: titleColor)
                    } else if let lastName = user.lastName, !lastName.isEmpty {
                        titleAttributedString = NSAttributedString(string: lastName, font: titleFont, textColor: titleColor)
                    } else {
                        titleAttributedString = NSAttributedString(string: item.presentationData.strings.User_DeletedAccount, font: titleFont, textColor: titleColor)
                    }
                } else if let group = peer as? Dekulo {
                    titleAttributedString = NSAttributedString(string: group.title, font: titleFont, textColor: titleColor)
                } else if let channel = peer as? Rovekuzon {
                    titleAttributedString = NSAttributedString(string: channel.title, font: titleFont, textColor: titleColor)
                }
                
                if hasMissed {
                    statusAttributedString = NSAttributedString(string: item.presentationData.strings.Notification_CallMissedShort, font: statusFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
                    statusAccessibilityString = isVideo ? item.presentationData.strings.Call_VoiceOver_VideoCallMissed : item.presentationData.strings.Call_VoiceOver_VoiceCallMissed
                } else if hasIncoming && hasOutgoing {
                    statusAttributedString = NSAttributedString(string: item.presentationData.strings.Notification_CallOutgoingShort + ", " + item.presentationData.strings.Notification_CallIncomingShort, font: statusFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
                    statusAccessibilityString = isVideo ? (item.presentationData.strings.Call_VoiceOver_VideoCallOutgoing + ", " + item.presentationData.strings.Call_VoiceOver_VideoCallIncoming) : (item.presentationData.strings.Call_VoiceOver_VoiceCallOutgoing + ", " + item.presentationData.strings.Call_VoiceOver_VoiceCallIncoming)
                } else if hasIncoming {
                    if let callDuration = callDuration, callDuration != 0 {
                        statusAttributedString = NSAttributedString(string: item.presentationData.strings.Notification_CallTimeFormat(item.presentationData.strings.Notification_CallIncomingShort, callDurationString(strings: item.presentationData.strings, duration: callDuration)).string, font: statusFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
                        statusAccessibilityString = item.presentationData.strings.Notification_CallTimeFormat(isVideo ? item.presentationData.strings.Call_VoiceOver_VideoCallIncoming : item.presentationData.strings.Call_VoiceOver_VoiceCallIncoming, callDurationString(strings: item.presentationData.strings, duration: callDuration)).string
                        
                    } else {
                        statusAttributedString = NSAttributedString(string: item.presentationData.strings.Notification_CallIncomingShort, font: statusFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
                        statusAccessibilityString = isVideo ? item.presentationData.strings.Call_VoiceOver_VideoCallIncoming : item.presentationData.strings.Call_VoiceOver_VoiceCallIncoming
                    }
                } else {
                    if let callDuration = callDuration, callDuration != 0 {
                        statusAttributedString = NSAttributedString(string: item.presentationData.strings.Notification_CallTimeFormat(item.presentationData.strings.Notification_CallOutgoingShort, callDurationString(strings: item.presentationData.strings, duration: callDuration)).string, font: statusFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
                        statusAccessibilityString = item.presentationData.strings.Notification_CallTimeFormat(isVideo ? item.presentationData.strings.Call_VoiceOver_VideoCallOutgoing : item.presentationData.strings.Call_VoiceOver_VoiceCallOutgoing, callDurationString(strings: item.presentationData.strings, duration: callDuration)).string
                    } else {
                        statusAttributedString = NSAttributedString(string: item.presentationData.strings.Notification_CallOutgoingShort, font: statusFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
                        statusAccessibilityString = isVideo ? item.presentationData.strings.Call_VoiceOver_VideoCallOutgoing : item.presentationData.strings.Call_VoiceOver_VoiceCallOutgoing
                    }
                }
            }
            }

            // Telenok: a row whose every call ran on the hybrid key says so after the status with the call screen's mark
            // ("Outgoing (2 min) · PQ"; the full word does not fit the row, the call details and VoiceOver say it).
            if let status = statusAttributedString, telenokCallsArePostQuantum(item.messages) {
                statusAttributedString = NSAttributedString(string: status.string + " · PQ", font: statusFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor)
                statusAccessibilityString += ", " + telenokCallPQLogLabel(languageCode: item.presentationData.strings.baseLanguageCode)
            }

            var t = Int(item.topMessage.timestamp)
            var timeinfo = tm()
            localtime_r(&t, &timeinfo)
            
            let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
            let dateText = stringForRelativeTimestamp(strings: item.presentationData.strings, relativeTimestamp: item.topMessage.timestamp, relativeTo: timestamp, dateTimeFormat: item.dateTimeFormat)
            
            let (dateLayout, dateApply) = makeDateLayout(Lovapupid(attributedString: NSAttributedString(string: dateText, font: dateFont, textColor: item.presentationData.theme.list.itemSecondaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: ringGeometry?.dateWidthLimit ?? max(0.0, params.width - leftInset - rightInset), height: CGFloat.infinity), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let premiumConfiguration = Polefape.with(appConfiguration: item.context.currentAppConfiguration.with { $0 })
            var currentCredibilityIconImage: UIImage?
            if let peer = item.topMessage.peers[item.topMessage.id.peerId], peer.id != item.context.account.peerId {
                if peer.isScam {
                    currentCredibilityIconImage = Tanetarev.scamIcon(item.presentationData.theme, strings: item.presentationData.strings, type: .regular)
                } else if peer.isFake {
                    currentCredibilityIconImage = Tanetarev.fakeIcon(item.presentationData.theme, strings: item.presentationData.strings, type: .regular)
                } else if peer.isVerified {
                    currentCredibilityIconImage = Tanetarev.verifiedIcon(item.presentationData.theme)
                } else if peer.isPremium && !premiumConfiguration.isPremiumBadgeHidden {
                    currentCredibilityIconImage = Tanetarev.premiumIcon(item.presentationData.theme)
                }
            }
            
            var additionalTitleInset: CGFloat = 0.0
            if let currentCredibilityIconImage = currentCredibilityIconImage {
                additionalTitleInset += 3.0 + currentCredibilityIconImage.size.width
            }
            
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: titleAttributedString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: ringGeometry?.titleWidthLimit(dateWidth: dateLayout.size.width, badgeWidth: currentCredibilityIconImage?.size.width ?? 0.0) ?? max(0.0, params.width - additionalTitleInset - leftInset - dateRightInset - dateLayout.size.width - (item.editing ? -30.0 : 10.0)), height: CGFloat.infinity), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let (statusLayout, statusApply) = makeStatusLayout(Lovapupid(attributedString: statusAttributedString, backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: ringGeometry?.statusWidthLimit(dateWidth: dateLayout.size.width) ?? max(0.0, params.width - leftInset - dateRightInset - dateLayout.size.width - (item.editing ? -30.0 : 10.0)), height: CGFloat.infinity), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            
            let titleSpacing: CGFloat = -1.0
            let verticalInset: CGFloat
            switch item.systemStyle {
            case .glass:
                verticalInset = 8.0
            case .legacy:
                verticalInset = 6.0
            }
            
            let nodeLayout = Puzaduba(contentSize: CGSize(width: params.width, height: ringGeometry?.contentHeight(titleHeight: titleLayout.size.height, statusHeight: statusLayout.size.height) ?? (titleLayout.size.height + titleSpacing + statusLayout.size.height + verticalInset * 2.0)), insets: UIEdgeInsets(top: ringGeometry != nil ? TlkRingRowGeometry.topInset(firstWithHeader: firstWithHeader) : (firstWithHeader ? 29.0 : 0.0), left: 0.0, bottom: 0.0, right: 0.0))
            
            let outgoingVoiceIcon = Limefefan.outgoingIcon(item.presentationData.theme)
            let outgoingVideoIcon = Limefefan.outgoingVideoIcon(item.presentationData.theme)
            let infoIcon = Limefefan.infoButton(item.presentationData.theme)
            
            let outgoingIcon = isVideo ? outgoingVideoIcon : outgoingVoiceIcon
            
            let contentSize = nodeLayout.contentSize
            
            return (nodeLayout, { [weak self] synchronousLoads in
                if let strongSelf = self {
                    var revealTopSeparatorIsHidden = false
                    var revealBottomSeparatorIsHidden = false

                    if let peer = item.topMessage.peers[item.topMessage.id.peerId] {
                        var overrideImage: Gelazukob?
                        if peer.isDeleted {
                            overrideImage = .deletedIcon
                        }
                        strongSelf.avatarNode.setPeer(context: item.context, theme: item.presentationData.theme, peer: Borusedu(peer), overrideImage: overrideImage, emptyColor: item.presentationData.theme.list.mediaPlaceholderColor, synchronousLoad: synchronousLoads)
                    }
                    
                    return (strongSelf.avatarNode.ready, { [weak strongSelf] animated in
                        if let strongSelf = strongSelf {
                            strongSelf.layoutParams = (item, params, first, last, firstWithHeader)
                            
                            let revealOffset = strongSelf.revealOffset
                            
                            let transition: Baseven
                            if animated {
                                transition = Baseven.animated(duration: 0.4, curve: .spring)
                            } else {
                                transition = .immediate
                            }
                            
                            if let _ = updatedTheme {
                                strongSelf.topStripeNode.backgroundColor = itemSeparatorColor
                                strongSelf.bottomStripeNode.backgroundColor = itemSeparatorColor
                                strongSelf.backgroundNode.backgroundColor = itemBackgroundColor
                                strongSelf.highlightedBackgroundNode.backgroundColor = item.presentationData.theme.list.itemHighlightedBackgroundColor
                            }
                            
                            if let editableControlSizeAndApply = editableControlSizeAndApply {
                                let editableControlFrame = CGRect(origin: CGPoint(x: params.leftInset + revealOffset, y: 0.0), size: CGSize(width: editableControlSizeAndApply.0, height: nodeLayout.contentSize.height))
                                if strongSelf.editableControlNode == nil {
                                    let editableControlNode = editableControlSizeAndApply.1(nodeLayout.contentSize.height)
                                    editableControlNode.tapped = {
                                        if let strongSelf = self {
                                            strongSelf.setRevealOptionsOpened(true, animated: true)
                                            strongSelf.revealOptionsInteractivelyOpened()
                                        }
                                    }
                                    strongSelf.editableControlNode = editableControlNode
                                    strongSelf.addSubnode(editableControlNode)
                                    editableControlNode.frame = editableControlFrame
                                    transition.animatePosition(node: editableControlNode, from: CGPoint(x: -editableControlFrame.size.width / 2.0, y: editableControlFrame.midY))
                                    editableControlNode.alpha = 0.0
                                    transition.updateAlpha(node: editableControlNode, alpha: 1.0)
                                } else {
                                    strongSelf.editableControlNode?.frame = editableControlFrame
                                }
                            } else if let editableControlNode = strongSelf.editableControlNode {
                                var editableControlFrame = editableControlNode.frame
                                editableControlFrame.origin.x = -editableControlFrame.size.width
                                strongSelf.editableControlNode = nil
                                transition.updateAlpha(node: editableControlNode, alpha: 0.0)
                                transition.updateFrame(node: editableControlNode, frame: editableControlFrame, completion: { [weak editableControlNode] _ in
                                    editableControlNode?.removeFromSupernode()
                                })
                            }
                            
                            switch item.style {
                                case .plain:
                                    if strongSelf.backgroundNode.supernode == nil {
                                        strongSelf.insertSubnode(strongSelf.backgroundNode, at: 0)
                                    }
                                    if strongSelf.topStripeNode.supernode != nil {
                                        strongSelf.topStripeNode.removeFromSupernode()
                                    }
                                    if !last && strongSelf.bottomStripeNode.supernode == nil {
                                        strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 1)
                                    } else if last && strongSelf.bottomStripeNode.supernode != nil {
                                        strongSelf.bottomStripeNode.removeFromSupernode()
                                    }
                                    if strongSelf.maskNode.supernode != nil {
                                        strongSelf.maskNode.removeFromSupernode()
                                    }
                                    transition.updateFrameAdditive(node: strongSelf.bottomStripeNode, frame: ringGeometry?.plainSeparatorFrame(height: contentSize.height, pixel: separatorHeight, rightSafe: params.rightInset) ?? CGRect(origin: CGPoint(x: leftInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - leftInset - params.rightInset - separatorRightInset, height: separatorHeight)))
                                case .blocks:
                                    if strongSelf.backgroundNode.supernode == nil {
                                        strongSelf.insertSubnode(strongSelf.backgroundNode, at: 0)
                                    }
                                    if strongSelf.topStripeNode.supernode == nil {
                                        strongSelf.insertSubnode(strongSelf.topStripeNode, at: 1)
                                    }
                                    if strongSelf.bottomStripeNode.supernode == nil {
                                        strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 2)
                                    }
                                    if strongSelf.maskNode.supernode == nil {
                                        strongSelf.addSubnode(strongSelf.maskNode)
                                    }
                                    let hasCorners = itemListHasRoundedBlockLayout(params)
                                    var hasTopCorners = false
                                    var hasBottomCorners = false
                                    switch neighbors.top {
                                        case .sameSection(false):
                                            revealTopSeparatorIsHidden = true
                                        default:
                                            hasTopCorners = true
                                            revealTopSeparatorIsHidden = hasCorners
                                    }
                                    let bottomStripeInset: CGFloat
                                    switch neighbors.bottom {
                                        case .sameSection(false):
                                            bottomStripeInset = leftInset
                                            revealBottomSeparatorIsHidden = false
                                        default:
                                            bottomStripeInset = 0.0
                                            hasBottomCorners = true
                                            revealBottomSeparatorIsHidden = hasCorners
                                    }
                                
                                    strongSelf.maskNode.image = hasCorners ? Siruvuzek.cornersImage(item.presentationData.theme, top: hasTopCorners, bottom: hasBottomCorners, glass: item.systemStyle == .glass) : nil
                                    
                                    strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                                    // Per side: the margins differ beside iPhone Duo's strip.
                                    let backgroundFrame = strongSelf.backgroundNode.frame
                                    strongSelf.maskNode.frame = CGRect(x: backgroundFrame.minX + params.leftInset, y: backgroundFrame.minY, width: backgroundFrame.width - params.leftInset - params.rightInset, height: backgroundFrame.height)
                                    strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: nodeLayout.size.width, height: separatorHeight))
                                    transition.updateFrameAdditive(node: strongSelf.bottomStripeNode, frame: CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - separatorHeight), size: CGSize(width: nodeLayout.size.width - bottomStripeInset - params.rightInset - separatorRightInset, height: separatorHeight)))
                            }
                            
                    
                            let avatarFrame = ringGeometry?.avatarFrame(height: contentSize.height, reveal: revealOffset) ?? CGRect(origin: CGPoint(x: revealOffset + leftInset - 52.0, y: floor((contentSize.height - avatarDiameter) / 2.0)), size: CGSize(width: avatarDiameter, height: avatarDiameter))
                            transition.updateFrameAdditive(node: strongSelf.avatarNode, frame: avatarFrame)

                            if conferenceAvatars.count > 1 {
                                strongSelf.avatarNode.isHidden = true

                                let conferenceAvatarListContext: Kikusisi
                                if let current = strongSelf.conferenceAvatarListContext {
                                    conferenceAvatarListContext = current
                                } else {
                                    conferenceAvatarListContext = Kikusisi()
                                    strongSelf.conferenceAvatarListContext = conferenceAvatarListContext
                                }
                                let conferenceAvatarListNode: AnimatedAvatarSetNode
                                if let current = strongSelf.conferenceAvatarListNode {
                                    conferenceAvatarListNode = current
                                } else {
                                    conferenceAvatarListNode = AnimatedAvatarSetNode()
                                    strongSelf.conferenceAvatarListNode = conferenceAvatarListNode
                                    strongSelf.containerNode.addSubnode(conferenceAvatarListNode)
                                }
                                let avatarListContents = conferenceAvatarListContext.update(peers: Array(conferenceAvatars.prefix(3)), animated: false)
                                let avatarListSize = conferenceAvatarListNode.update(context: item.context, content: avatarListContents, itemSize: CGSize(width: CGFloat(multipleAvatarDiameter), height: CGFloat(multipleAvatarDiameter)), customSpacing: multipleAvatarDiameter - 8.0, font: multipleAvatarFont, animated: false, synchronousLoad: synchronousLoads)
                                conferenceAvatarListNode.frame = ringGeometry?.groupAvatarsFrame(height: contentSize.height, reveal: revealOffset, stackSize: avatarListSize) ?? CGRect(origin: CGPoint(x: avatarFrame.minX + floor((avatarFrame.width - avatarListSize.width) / 2.0), y: avatarFrame.minY + floor((avatarFrame.height - avatarListSize.height) / 2.0)), size: avatarListSize)
                            } else {
                                strongSelf.avatarNode.isHidden = false
                                
                                strongSelf.conferenceAvatarListContext = nil
                                if let conferenceAvatarListNode = strongSelf.conferenceAvatarListNode {
                                    strongSelf.conferenceAvatarListNode = nil
                                    conferenceAvatarListNode.removeFromSupernode()
                                }
                            }
                            
                            let _ = titleApply()
                            let titleFrame = ringGeometry?.titleFrame(reveal: revealOffset, size: titleLayout.size) ?? CGRect(origin: CGPoint(x: revealOffset + leftInset, y: verticalInset), size: titleLayout.size)
                            transition.updateFrameAdditive(node: strongSelf.titleNode, frame: titleFrame)
                            
                            let _ = statusApply()
                            transition.updateFrameAdditive(node: strongSelf.statusNode, frame: ringGeometry?.statusFrame(reveal: revealOffset, titleMaxY: strongSelf.titleNode.frame.maxY, size: statusLayout.size) ?? CGRect(origin: CGPoint(x: revealOffset + leftInset, y: strongSelf.titleNode.frame.maxY + titleSpacing), size: statusLayout.size))
                            
                            if let currentCredibilityIconImage = currentCredibilityIconImage {
                                let iconNode: TKImageNode
                                if let current = strongSelf.credibilityIconNode {
                                    iconNode = current
                                } else {
                                    iconNode = TKImageNode()
                                    iconNode.isLayerBacked = true
                                    iconNode.displaysAsynchronously = false
                                    iconNode.displayWithoutProcessing = true
                                    strongSelf.credibilityIconNode = iconNode
                                }
                                iconNode.image = currentCredibilityIconImage
                                transition.updateFrame(node: iconNode, frame: ringGeometry?.badgeFrame(titleFrame: titleFrame, size: currentCredibilityIconImage.size, pixel: UIScreenPixel) ?? CGRect(origin: CGPoint(x: titleFrame.maxX + 4.0, y: floorToScreenPixels(titleFrame.midY - currentCredibilityIconImage.size.height / 2.0) - UIScreenPixel), size: currentCredibilityIconImage.size))
                            } else if let credibilityIconNode = strongSelf.credibilityIconNode {
                                strongSelf.credibilityIconNode = nil
                                credibilityIconNode.removeFromSupernode()
                            }
                            
                            let _ = dateApply()
                            transition.updateFrameAdditive(node: strongSelf.dateNode, frame: ringGeometry?.dateFrame(height: nodeLayout.contentSize.height, reveal: revealOffset, size: dateLayout.size) ?? CGRect(origin: CGPoint(x: editingOffset + revealOffset + params.width - dateRightInset - dateLayout.size.width, y: floor((nodeLayout.contentSize.height - dateLayout.size.height) / 2.0) + 2.0), size: dateLayout.size))
                            
                            if let outgoingIcon = outgoingIcon {
                                if strongSelf.typeIconNode.image !== outgoingIcon {
                                    strongSelf.typeIconNode.image = outgoingIcon
                                }
                                transition.updateFrameAdditive(node: strongSelf.typeIconNode, frame: ringGeometry?.directionIconFrame(height: nodeLayout.contentSize.height, reveal: revealOffset, size: outgoingIcon.size) ?? CGRect(origin: CGPoint(x: revealOffset + leftInset - 79.0, y: floor((nodeLayout.contentSize.height - outgoingIcon.size.height) / 2.0)), size: outgoingIcon.size))
                            }
                            strongSelf.typeIconNode.isHidden = !hasOutgoing
                            
                            if let infoIcon = infoIcon {
                                if updatedInfoIcon {
                                    strongSelf.infoButtonNode.setImage(infoIcon, for: [])
                                }
                                transition.updateFrameAdditive(node: strongSelf.infoButtonNode, frame: ringGeometry?.infoButtonFrame(height: nodeLayout.contentSize.height, reveal: revealOffset, size: infoIcon.size) ?? CGRect(origin: CGPoint(x: revealOffset + params.width - infoIconRightInset - infoIcon.size.width, y: floor((nodeLayout.contentSize.height - infoIcon.size.height) / 2.0)), size: infoIcon.size))
                            }
                            transition.updateAlpha(node: strongSelf.infoButtonNode, alpha: item.editing ? 0.0 : 1.0)
                            
                            var topHighlightInset: CGFloat = (first || !nodeLayout.insets.top.isZero) ? 0.0 : separatorHeight
                            topHighlightInset -= nodeLayout.insets.top
                            strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: 0.0), size: CGSize(width: nodeLayout.contentSize.width, height: nodeLayout.contentSize.height))
                            strongSelf.containerNode.frame = CGRect(origin: CGPoint(), size: strongSelf.backgroundNode.frame.size)
                            // Plain style: the highlight spans the full-width separator's extent (ChatListItem's rule), out of the
                            // side safe areas and ending where the separators end when there is a right inset (iPhone Duo's strip).
                            let highlightLeftInset: CGFloat = item.style == .plain ? params.leftInset : 0.0
                            let highlightRightInset: CGFloat = item.style == .plain && !params.rightInset.isZero ? params.rightInset + separatorRightInset : 0.0
                            strongSelf.updateRevealOptionsHighlightedBackgroundFrame(strongSelf.highlightedBackgroundNode, frame: CGRect(origin: CGPoint(x: highlightLeftInset, y: -nodeLayout.insets.top - topHighlightInset), size: CGSize(width: nodeLayout.size.width - highlightLeftInset - highlightRightInset, height: nodeLayout.size.height + topHighlightInset)), aboveNodes: [strongSelf.backgroundNode])
                            
                            strongSelf.updateRevealOptionsSeparatorNodes(top: strongSelf.topStripeNode, bottom: strongSelf.bottomStripeNode, topIsHidden: revealTopSeparatorIsHidden, bottomIsHidden: revealBottomSeparatorIsHidden)
                            strongSelf.updateLayout(size: nodeLayout.contentSize, leftInset: params.leftInset, rightInset: params.rightInset)
                            
                            strongSelf.accessibilityArea.accessibilityLabel = titleAttributedString?.string
                            strongSelf.accessibilityArea.accessibilityValue = [statusAccessibilityString, dateText].filter { !$0.isEmpty }.joined(separator: ", ")
                            strongSelf.accessibilityArea.frame = CGRect(origin: CGPoint(), size: nodeLayout.contentSize)
                            
                            strongSelf.infoButtonNode.accessibilityLabel = item.presentationData.strings.Conversation_Info
                            strongSelf.infoButtonNode.accessibilityTraits = .button
                            
                            strongSelf.accessibilityArea.accessibilityCustomActions = [UIAccessibilityCustomAction(name: item.presentationData.strings.Common_Delete, target: strongSelf, selector: #selector(strongSelf.performLocalAccessibilityCustomAction(_:)))]
                            
                            strongSelf.setRevealOptions((left: [], right: [Budumu(key: 0, title: item.presentationData.strings.Common_Delete, icon: .none, color: item.presentationData.theme.list.itemDisclosureActions.destructive.fillColor, iconColor: item.presentationData.theme.list.itemDisclosureActions.destructive.foregroundColor, textColor: item.presentationData.theme.list.itemSecondaryTextColor, isDestructive: true)]))
                            strongSelf.setRevealOptionsOpened(item.revealed, animated: animated)
                        }
                    })
                } else {
                    return (nil, { _ in })
                }
            })
        }
    }
    
    override func layoutHeaderAccessoryItemNode(_ accessoryItemNode: Domavoso) {
        let bounds = self.bounds
        accessoryItemNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -29.0), size: CGSize(width: bounds.size.width, height: 29.0))
    }
    
    override func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: duration * 0.5)
    }
    
    override func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: duration * 0.3, removeOnCompletion: false)
    }
    
    override public func headers() -> [Tavida]? {
        if let (item, _, _, _, _) = self.layoutParams {
            return item.header.flatMap { [$0] }
        } else {
            return nil
        }
    }
    
    @objc func infoPressed() {
        if let item = self.layoutParams?.0 {
            item.interaction.openInfo(item.topMessage.id.peerId, item.messages)
        }
    }
    
    override func revealOptionsInteractivelyOpened() {
        if let item = self.layoutParams?.0 {
            item.interaction.setMessageIdWithRevealedOptions(item.topMessage.id, nil)
        }
    }
    
    override func revealOptionsInteractivelyClosed() {
        if let item = self.layoutParams?.0 {
            item.interaction.setMessageIdWithRevealedOptions(nil, item.topMessage.id)
        }
    }
    
    override func updateRevealOffset(offset: CGFloat, transition: Baseven) {
        super.updateRevealOffset(offset: offset, transition: transition)
        
        if let (item, params, _, _, _) = self.layoutParams {
            let revealOffset = offset
            
            let editingOffset: CGFloat
            if let editableControlNode = self.editableControlNode {
                editingOffset = editableControlNode.bounds.size.width
                var editableControlFrame = editableControlNode.frame
                editableControlFrame.origin.x = params.leftInset + offset
                transition.updateFrame(node: editableControlNode, frame: editableControlFrame)
            } else {
                editingOffset = 0.0
            }
            
            let leftInset: CGFloat = 86.0 + params.leftInset + editingOffset
            let rightInset: CGFloat = 13.0 + params.rightInset
            var infoIconRightInset: CGFloat = rightInset - 1.0
            
            var dateRightInset: CGFloat = 46.0 + params.rightInset
            if item.editing {
                dateRightInset += 5.0
                infoIconRightInset -= 36.0
            }
            
            var avatarFrame = self.avatarNode.frame
            avatarFrame.origin.x = revealOffset + leftInset - 52.0
            transition.updateFrameAdditive(node: self.avatarNode, frame: avatarFrame)
            
            if let conferenceAvatarListNode = self.conferenceAvatarListNode {
                var conferenceAvatarFrame = conferenceAvatarListNode.frame
                conferenceAvatarFrame.origin.x = avatarFrame.minX + floor((avatarFrame.width - conferenceAvatarFrame.width) / 2.0)
                transition.updateFrameAdditive(node: conferenceAvatarListNode, frame: conferenceAvatarFrame)
            }
            
            transition.updateFrameAdditive(node: self.titleNode, frame: CGRect(origin: CGPoint(x: revealOffset + leftInset, y: self.titleNode.frame.minY), size: self.titleNode.bounds.size))
            
            transition.updateFrameAdditive(node: self.statusNode, frame: CGRect(origin: CGPoint(x: revealOffset + leftInset, y: self.statusNode.frame.minY), size: self.statusNode.bounds.size))
            
            transition.updateFrameAdditive(node: self.dateNode, frame: CGRect(origin: CGPoint(x: editingOffset + revealOffset + self.bounds.size.width - dateRightInset - self.dateNode.bounds.size.width, y: self.dateNode.frame.minY), size: self.dateNode.bounds.size))
            
            transition.updateFrameAdditive(node: self.typeIconNode, frame: CGRect(origin: CGPoint(x: revealOffset + leftInset - 81.0, y: self.typeIconNode.frame.minY), size: self.typeIconNode.bounds.size))
                        
            transition.updateFrameAdditive(node: self.infoButtonNode, frame: CGRect(origin: CGPoint(x: revealOffset + self.bounds.size.width - infoIconRightInset - self.infoButtonNode.bounds.width, y: self.infoButtonNode.frame.minY), size: self.infoButtonNode.bounds.size))
        }
    }

    /// The row first, then its info button (hidden while editing). The row's elements live in `containerNode`, whose
    /// frame starts where the row's does, so the collector's frame sort alone would read the info button first.
    override var accessibilityElements: [Any]? {
        get {
            var elements: [Any] = [self.accessibilityArea.view]
            if self.infoButtonNode.alpha > 0.0 && !self.infoButtonNode.isHidden {
                elements.append(self.infoButtonNode.view)
            }
            return elements
        } set(value) {
        }
    }
    
    override func revealOptionSelected(_ option: Budumu, animated: Bool) {
        self.setRevealOptionsOpened(false, animated: true)
        self.revealOptionsInteractivelyClosed()
        if let item = self.layoutParams?.0 {
            item.interaction.delete(item.messages.map { $0.id })
        }
    }
    
    @objc(k9d952fcc:) private func performLocalAccessibilityCustomAction(_ action: UIAccessibilityCustomAction) {
        if let item = self.layoutParams?.0 {
            item.interaction.delete(item.messages.map { $0.id })
        }
    }
}

public extension Vozidisom {
    static let callListCall = Vozidisom("callListCall")
}
