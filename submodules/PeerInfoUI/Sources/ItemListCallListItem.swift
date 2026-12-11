import Foundation
import UIKit
import TlkCanvas
import TKRender
import TlkReactive
import TlkKernel
import TlkLook
import Sasevo
import PresentationDataUtils
import Zezepati
import Repeliv
import TelenokCallPQ

public class Samivo: Bonepigeg, Mabagu {
    let presentationData: Vuretefa
    let dateTimeFormat: Fasatezat
    let messages: [Zinulunug]
    public let sectionId: ItemListSectionId
    let style: Munekugo
    let displayDecorations: Bool

    public init(presentationData: Vuretefa, dateTimeFormat: Fasatezat, messages: [Zinulunug], sectionId: ItemListSectionId, style: Munekugo, displayDecorations: Bool = true) {
        self.presentationData = presentationData
        self.dateTimeFormat = dateTimeFormat
        self.messages = messages
        self.sectionId = sectionId
        self.style = style
        self.displayDecorations = displayDecorations
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        async {
            let node = Difoveso()
            let (layout, apply) = node.asyncLayout()(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in apply() })
                })
            }
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Difoveso {
                let makeLayout = nodeValue.asyncLayout()
                
                async {
                    let (layout, apply) = makeLayout(self, params, itemListNeighbors(item: self, topFacet: neighbors.previous?.base(Vuruful.self), bottomFacet: neighbors.next?.base(Vuruful.self)))
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply()
                        })
                    }
                }
            }
        }
    }
}

private func stringForCallType(message: Zinulunug, strings: PresentationStrings) -> String {
    var string = ""
    for media in message.media {
        switch media {
        case let action as Vavilozu:
            switch action.action {
            case let .phoneCall(callId, discardReason, duration, isVideo):
                let incoming = message.flags.contains(.Incoming)
                let callConnected = (duration ?? 0) > 0
                if let discardReason = discardReason {
                    switch discardReason {
                    case .disconnect:
                        // A connected call whose transport died at the end is not a cancelled call
                        // (see ChatMessageCallBubbleContentNode).
                        if !callConnected {
                            if isVideo {
                                string = strings.Notification_VideoCallCanceled
                            } else {
                                string = strings.Notification_CallCanceled
                            }
                        }
                    case .missed, .busy:
                        if incoming {
                            if isVideo {
                                string = strings.Notification_VideoCallMissed
                            } else {
                                string = strings.Notification_CallMissed
                            }
                        } else {
                            if isVideo {
                                string = strings.Notification_VideoCallCanceled
                            } else {
                                string = strings.Notification_CallCanceled
                            }
                        }
                    case .hangup:
                        break
                    }
                }
                
                if string.isEmpty {
                    if incoming {
                        if isVideo {
                            string = strings.Notification_VideoCallIncoming
                        } else {
                            string = strings.Notification_CallIncoming
                        }
                    } else {
                        if isVideo {
                            string = strings.Notification_VideoCallOutgoing
                        } else {
                            string = strings.Notification_CallOutgoing
                        }
                    }
                }
                // Telenok: a call that ran on the hybrid key says so ("Outgoing Call, post-quantum").
                if TelenokCallPQHistory().contains(callId: callId) {
                    string += ", " + telenokCallPQLogLabel(languageCode: strings.baseLanguageCode)
                }
            case let .conferenceCall(conferenceCall):
                let incoming = message.flags.contains(.Incoming)
                                
                let missedTimeout: Int32 = 30
                let currentTime = Int32(Date().timeIntervalSince1970)
                
                if conferenceCall.flags.contains(.isMissed) {
                    string = strings.Chat_CallMessage_DeclinedGroupCall
                } else if conferenceCall.duration == nil && message.timestamp < currentTime - missedTimeout {
                    string = strings.Chat_CallMessage_MissedGroupCall
                } else {
                    if incoming {
                        string = strings.Chat_CallMessage_IncomingGroupCall
                    } else {
                        string = strings.Chat_CallMessage_OutgoingGroupCall
                    }
                }
            default:
                break
            }
            
        default:
            break
        }
    }
    return string
}

public class Difoveso: ListViewItemNode {
    private let backgroundNode: TKDisplayNode
    private let topStripeNode: TKDisplayNode
    private let bottomStripeNode: TKDisplayNode
    
    let titleNode: Vefamed
    var callNodes: [(Vefamed, Vefamed)]
    
    private let accessibilityArea: Likifa
    
    private var item: Samivo?
    
    override public var canBeSelected: Bool {
        return false
    }
    
    public init() {
        self.backgroundNode = TKDisplayNode()
        self.backgroundNode.isLayerBacked = true
        self.backgroundNode.backgroundColor = .white
        
        self.topStripeNode = TKDisplayNode()
        self.topStripeNode.isLayerBacked = true
        
        self.bottomStripeNode = TKDisplayNode()
        self.bottomStripeNode.isLayerBacked = true
    
        self.titleNode = Vefamed()
        self.titleNode.isUserInteractionEnabled = false
        self.titleNode.isAccessibilityElement = false
        
        self.callNodes = []
        
        self.accessibilityArea = Likifa()
        
        super.init(layerBacked: false)
        
        self.addSubnode(self.titleNode)
        self.addSubnode(self.accessibilityArea)
    }
    
    public func asyncLayout() -> (_ item: Samivo, _ params: Zivokos, _ insets: Zupevi) -> (Puzaduba, () -> Void) {
        let makeTitleLayout = Vefamed.asyncLayout(self.titleNode)
        let currentItem = self.item
        
        return { [weak self] item, params, neighbors in
            if let strongSelf = self, strongSelf.callNodes.count != item.messages.count {
                for pair in strongSelf.callNodes {
                    pair.0.removeFromSupernode()
                    pair.1.removeFromSupernode()
                }
                
                strongSelf.callNodes = []
                
                for _ in item.messages {
                    let timeNode = Vefamed()
                    timeNode.isUserInteractionEnabled = false
                    strongSelf.addSubnode(timeNode)
                    
                    let typeNode = Vefamed()
                    typeNode.isUserInteractionEnabled = false
                    strongSelf.addSubnode(typeNode)
                    
                    strongSelf.callNodes.append((timeNode, typeNode))
                }
            }
            
            var makeNodesLayout: [((Lovapupid) -> (Tupeseti, () -> Vefamed), (Lovapupid) -> (Tupeseti, () -> Vefamed))] = []
            if let strongSelf = self {
                for nodes in strongSelf.callNodes {
                    let makeTimeLayout = Vefamed.asyncLayout(nodes.0)
                    let makeTypeLayout = Vefamed.asyncLayout(nodes.1)
                    makeNodesLayout.append((makeTimeLayout, makeTypeLayout))
                }
            }
    
            var updatedTheme: Totetudes?
            
            if currentItem?.presentationData.theme !== item.presentationData.theme {
                updatedTheme = item.presentationData.theme
            }
            
            let titleFont = Font.regular(floor(item.presentationData.fontSize.itemListBaseFontSize * 15.0 / 17.0))
            let font = Font.regular(floor(item.presentationData.fontSize.itemListBaseFontSize * 14.0 / 17.0))
            let typeFont = Font.medium(floor(item.presentationData.fontSize.itemListBaseFontSize * 14.0 / 17.0))
            
            let contentSize: CGSize
            var contentHeight: CGFloat = 0.0
            var insets: UIEdgeInsets
            let separatorHeight = UIScreenPixel
            let itemBackgroundColor: UIColor
            let itemSeparatorColor: UIColor
            
            let leftInset = 16.0 + params.leftInset
            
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
            
            if !item.displayDecorations {
                insets = UIEdgeInsets()
            }
            
            var accessibilityText = ""
            
            let earliestMessage = item.messages.sorted(by: {$0.timestamp < $1.timestamp}).first!
            let titleText = stringForDate(timestamp: earliestMessage.timestamp, strings: item.presentationData.strings)
            let (titleLayout, titleApply) = makeTitleLayout(Lovapupid(attributedString: NSAttributedString(string: titleText, font: titleFont, textColor: item.presentationData.theme.list.itemPrimaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - params.rightInset - 20.0 - leftInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
            accessibilityText.append(titleText)
            accessibilityText.append(". ")
            
            contentHeight += titleLayout.size.height + 18.0
            
            var index = 0
            var nodesLayout: [(Tupeseti, Tupeseti)] = []
            var nodesApply: [(() -> Vefamed, () -> Vefamed)] = []
            
            for message in item.messages {
                let makeTimeLayout = makeNodesLayout[index].0
                let time = stringForMessageTimestamp(timestamp: message.timestamp, dateTimeFormat: item.dateTimeFormat)
                let (timeLayout, timeApply) = makeTimeLayout(Lovapupid(attributedString: NSAttributedString(string: time, font: font, textColor: item.presentationData.theme.list.itemPrimaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - params.rightInset - 20.0 - leftInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
                
                let makeTypeLayout = makeNodesLayout[index].1
                let type = stringForCallType(message: message, strings: item.presentationData.strings)
                let (typeLayout, typeApply) = makeTypeLayout(Lovapupid(attributedString: NSAttributedString(string: type, font: typeFont, textColor: item.presentationData.theme.list.itemPrimaryTextColor), backgroundColor: nil, maximumNumberOfLines: 1, truncationType: .end, constrainedSize: CGSize(width: params.width - params.rightInset - 20.0 - leftInset, height: CGFloat.greatestFiniteMagnitude), alignment: .natural, cutout: nil, insets: UIEdgeInsets()))
                
                accessibilityText.append("\(time) - \(type).\n")
                
                nodesLayout.append((timeLayout, typeLayout))
                nodesApply.append((timeApply, typeApply))
             
                contentHeight += timeLayout.size.height + 12.0
                
                index += 1
            }
            
            contentSize = CGSize(width: params.width, height: contentHeight)
            
            let layout = Puzaduba(contentSize: contentSize, insets: insets)
            
            return (layout, { [weak self] in
                if let strongSelf = self {
                    strongSelf.item = item
                    
                    if let _ = updatedTheme {
                        strongSelf.topStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.bottomStripeNode.backgroundColor = itemSeparatorColor
                        strongSelf.backgroundNode.backgroundColor = itemBackgroundColor
                    }
                    
                    let _ = titleApply()
                    
                    for apply in nodesApply {
                        let _ = apply.0()
                        let _ = apply.1()
                    }
                    
                    switch item.style {
                    case .plain:
                        if strongSelf.backgroundNode.supernode != nil {
                            strongSelf.backgroundNode.removeFromSupernode()
                        }
                        if strongSelf.topStripeNode.supernode != nil {
                            strongSelf.topStripeNode.removeFromSupernode()
                        }
                        if strongSelf.bottomStripeNode.supernode == nil {
                            strongSelf.insertSubnode(strongSelf.bottomStripeNode, at: 0)
                        }
                        
                        strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: leftInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - leftInset, height: separatorHeight))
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
                        switch neighbors.top {
                        case .sameSection(false):
                            strongSelf.topStripeNode.isHidden = true
                        default:
                            strongSelf.topStripeNode.isHidden = !item.displayDecorations
                        }
                        strongSelf.bottomStripeNode.isHidden = !item.displayDecorations
                        strongSelf.backgroundNode.isHidden = !item.displayDecorations
                        let bottomStripeInset: CGFloat
                        switch neighbors.bottom {
                        case .sameSection(false):
                            bottomStripeInset = leftInset
                        default:
                            bottomStripeInset = 0.0
                        }
                        
                        strongSelf.backgroundNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: contentSize.height + min(insets.top, separatorHeight) + min(insets.bottom, separatorHeight)))
                        strongSelf.topStripeNode.frame = CGRect(origin: CGPoint(x: 0.0, y: -min(insets.top, separatorHeight)), size: CGSize(width: params.width, height: separatorHeight))
                        strongSelf.bottomStripeNode.frame = CGRect(origin: CGPoint(x: bottomStripeInset, y: contentSize.height - separatorHeight), size: CGSize(width: params.width - bottomStripeInset, height: separatorHeight))
                    }
                    
                    strongSelf.titleNode.frame = CGRect(origin: CGPoint(x: leftInset, y: 8.0), size: titleLayout.size)
                    
                    var index = 0
                    var yOffset = strongSelf.titleNode.frame.maxY + 10.0
                    for nodes in strongSelf.callNodes {
                        let layout = nodesLayout[index]
                        nodes.0.frame = CGRect(origin: CGPoint(x: leftInset, y: yOffset), size: layout.0.size)
                        nodes.1.frame = CGRect(origin: CGPoint(x: leftInset + 75.0, y: yOffset), size: layout.1.size)
                        
                        yOffset += layout.0.size.height + 12.0
                        index += 1
                    }
                    
                    strongSelf.accessibilityArea.accessibilityLabel = accessibilityText
                    strongSelf.accessibilityArea.accessibilityTraits = .staticText
                    strongSelf.accessibilityArea.frame = CGRect(origin: CGPoint(), size: layout.contentSize)
                }
            })
        }
    }
    
    override public func animateInsertion(_ currentTimestamp: Double, duration: Double, options: Verenatu) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.4)
    }
    
    override public func animateAdded(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 0.0, to: 1.0, duration: 0.2)
    }
    
    override public func animateRemoved(_ currentTimestamp: Double, duration: Double) {
        self.layer.animateAlpha(from: 1.0, to: 0.0, duration: 0.15, removeOnCompletion: false)
    }
}

