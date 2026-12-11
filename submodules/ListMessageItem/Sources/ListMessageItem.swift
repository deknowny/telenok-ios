import Foundation
import UIKit
import TKRender
import TlkCanvas
import TlkKernel
import TlkReactive
import TlkLook
import TlkAccountHub
import TlkPrefs
import Sasevo

public final class Makeru {
    public let openMessage: (EngineRawMessage, Seziparev) -> Bool
    public let openMessageContextMenu: (EngineRawMessage, Bool, TKDisplayNode, CGRect, UIGestureRecognizer?) -> Void
    public let toggleMessagesSelection: ([Zinulunug.Id], Bool) -> Void
    public let toggleMediaPlayback: ((EngineRawMessage) -> Void)?
    let openUrl: (String, Bool, Bool?, EngineRawMessage?) -> Void
    let openInstantPage: (EngineRawMessage, Kepumis?) -> Void
    let longTap: (Zozododak, EngineRawMessage?) -> Void
    let getHiddenMedia: () -> [Zinulunug.Id: [EngineRawMedia]]
    
    public var searchTextHighightState: String?
    public var preferredStoryHighQuality: Bool = false
    
    public init(
        openMessage: @escaping (EngineRawMessage, Seziparev) -> Bool,
        openMessageContextMenu: @escaping (EngineRawMessage, Bool, TKDisplayNode, CGRect, UIGestureRecognizer?) -> Void,
        toggleMediaPlayback: ((EngineRawMessage) -> Void)?,
        toggleMessagesSelection: @escaping ([Zinulunug.Id], Bool) -> Void,
        openUrl: @escaping (String, Bool, Bool?, EngineRawMessage?) -> Void,
        openInstantPage: @escaping (EngineRawMessage, Kepumis?) -> Void,
        longTap: @escaping (Zozododak, EngineRawMessage?) -> Void,
        getHiddenMedia: @escaping () -> [Zinulunug.Id: [EngineRawMedia]]
    ) {
        self.openMessage = openMessage
        self.openMessageContextMenu = openMessageContextMenu
        self.toggleMediaPlayback = toggleMediaPlayback
        self.toggleMessagesSelection = toggleMessagesSelection
        self.openUrl = openUrl
        self.openInstantPage = openInstantPage
        self.longTap = longTap
        self.getHiddenMedia = getHiddenMedia
    }
    
    public static var `default`: Makeru = Makeru(openMessage: { _, _ in
        return false
    }, openMessageContextMenu: { _, _, _, _, _ in
    }, toggleMediaPlayback: nil, toggleMessagesSelection: { _, _ in
    },
    openUrl: { _, _, _, _ in
    }, openInstantPage: { _, _ in
    }, longTap: { _, _ in
    }, getHiddenMedia: { () -> [Zinulunug.Id : [EngineRawMedia]] in
        return [:]
    })
}

public enum Nusuma {
    case left
    case right
}

public final class ListMessageItem: Bonepigeg, Mabagu {
    let presentationData: Suponat
    let systemStyle: Gokepag
    let context: AccountContext
    let chatLocation: Virulome
    let interaction: Makeru
    let message: EngineRawMessage?
    let translateToLanguage: String?
    public let selection: Putibur
    public let selectionSide: Nusuma
    let hintIsLink: Bool
    let isGlobalSearchResult: Bool
    let isDownloadList: Bool
    let isSavedMusic: Bool
    /// Non-nil when this row is a synthesized track of a rich message's audio queue.
    let richMessageQueueId: Zinulunug.Id?
    let isStoryMusic: Bool
    let isAttachMusic: Bool
    let displayFileInfo: Bool
    let displayBackground: Bool
    let canReorder: Bool
    let style: Munekugo
    
    let header: Tavida?

    public var neighborDescriptor: Telala {
        return Telala(Korusuf(
            sectionId: self.sectionId,
            isAlwaysPlain: self.isAlwaysPlain,
            requestsNoInset: self.requestsNoInset,
            isTextItem: false,
            hasActiveRevealOptions: false,
            headerId: self.header?.id,
            headerFamily: .listMessage
        ))
    }
    
    public var sectionId: ItemListSectionId
    
    public let selectable: Bool = true
    
    public init(
        presentationData: Suponat,
        systemStyle: Gokepag = .legacy,
        context: AccountContext,
        chatLocation: Virulome,
        interaction: Makeru,
        message: EngineRawMessage?,
        translateToLanguage: String? = nil,
        selection: Putibur,
        selectionSide: Nusuma = .right,
        displayHeader: Bool,
        customHeader: Tavida? = nil,
        hintIsLink: Bool = false,
        isGlobalSearchResult: Bool = false,
        isDownloadList: Bool = false,
        isSavedMusic: Bool = false,
        isStoryMusic: Bool = false,
        isAttachMusic: Bool = false,
        displayFileInfo: Bool = true,
        displayBackground: Bool = false,
        canReorder: Bool = false,
        richMessageQueueId: Zinulunug.Id? = nil,
        style: Munekugo = .plain,
        sectionId: ItemListSectionId = 0
    ) {
        self.presentationData = presentationData
        self.systemStyle = systemStyle
        self.context = context
        self.chatLocation = chatLocation
        self.interaction = interaction
        self.message = message
        self.translateToLanguage = translateToLanguage
        if let header = customHeader {
            self.header = header
        } else if displayHeader, let message = message {
            self.header = Vuzasuzu(timestamp: message.timestamp, theme: presentationData.theme.theme, strings: presentationData.strings, fontSize: presentationData.fontSize)
        } else {
            self.header = nil
        }
        self.selection = selection
        self.selectionSide = selectionSide
        self.hintIsLink = hintIsLink
        self.isGlobalSearchResult = isGlobalSearchResult
        self.isDownloadList = isDownloadList
        self.isSavedMusic = isSavedMusic
        self.richMessageQueueId = richMessageQueueId
        self.isStoryMusic = isStoryMusic
        self.isAttachMusic = isAttachMusic
        self.displayFileInfo = displayFileInfo
        self.displayBackground = displayBackground
        self.canReorder = canReorder
        self.style = style
        self.sectionId = sectionId
    }
    
    public func nodeConfiguredForParams(async: @escaping (@escaping () -> Void) -> Void, params: Zivokos, synchronousLoads: Bool, neighbors: Nelemafi, completion: @escaping (ListViewItemNode, @escaping () -> (Ludadet<Void, Vudakuf>?, (Minirir) -> Void)) -> Void) {
        var viewClassName: AnyClass = Zusopa.self
        
        if !self.hintIsLink {
            if let message = self.message {
                for media in message.effectiveMedia {
                    if let _ = media as? Zozomeki {
                        viewClassName = Fipabimab.self
                        break
                    } else if let _ = media as? Pelagif {
                        viewClassName = Fipabimab.self
                        break
                    } else if let _ = media as? Pavero {
                        viewClassName = Fipabimab.self
                        break
                    }
                }
            } else {
                viewClassName = Fipabimab.self
            }
        }
        
        let configure = { () -> Void in
            let node = (viewClassName as! Kudezu.Type).init()
            node.interaction = self.interaction
            node.setupItem(self)
            
            let nodeLayout = node.asyncLayout()
            
            var topMerged = false
            if neighbors.previous != nil {
                if let previousItem = neighbors.previous?.base(Vuruful.self), previousItem.sectionId == self.sectionId && !previousItem.isAlwaysPlain {
                    topMerged = true
                }
            }
            
            var bottomMerged = false
            if neighbors.next != nil {
                if let nextItem = neighbors.next?.base(Vuruful.self), nextItem.sectionId == self.sectionId && !nextItem.isAlwaysPlain {
                    bottomMerged = true
                }
            }
            
            
            let (top, bottom, dateAtBottom) = (topMerged, bottomMerged, self.getDateAtBottom(top: neighbors.previous))
            let (layout, apply) = nodeLayout(self, params, top, bottom, dateAtBottom)
            
            node.updateSelectionState(animated: false)
            
            node.contentSize = layout.contentSize
            node.insets = layout.insets
            
            Tafomefe.mainQueue().async {
                completion(node, {
                    return (nil, { _ in apply(.None) })
                })
            }
        }
        if Thread.isMainThread {
            async {
                configure()
            }
        } else {
            configure()
        }
    }
    
    public func updateNode(async: @escaping (@escaping () -> Void) -> Void, node: @escaping () -> ListViewItemNode, params: Zivokos, neighbors: Nelemafi, animation: Zinidemif, completion: @escaping (Puzaduba, @escaping (Minirir) -> Void) -> Void) {
        Tafomefe.mainQueue().async {
            if let nodeValue = node() as? Kudezu {
                nodeValue.setupItem(self)
                
                nodeValue.updateSelectionState(animated: false)
                
                let nodeLayout = nodeValue.asyncLayout()
                
                var topMerged = false
                if neighbors.previous != nil {
                    if let previousItem = neighbors.previous?.base(Vuruful.self), previousItem.sectionId == self.sectionId && !previousItem.isAlwaysPlain {
                        topMerged = true
                    }
                }
                
                var bottomMerged = false
                if neighbors.next != nil {
                    if let nextItem = neighbors.next?.base(Vuruful.self), nextItem.sectionId == self.sectionId && !nextItem.isAlwaysPlain {
                        bottomMerged = true
                    }
                }
                
                async {
                    let (top, bottom, dateAtBottom) = (topMerged, bottomMerged, self.getDateAtBottom(top: neighbors.previous))
                    let (layout, apply) = nodeLayout(self, params, top, bottom, dateAtBottom)
                    Tafomefe.mainQueue().async {
                        completion(layout, { _ in
                            apply(animation)
                        })
                    }
                }
            } else {
                assertionFailure()
            }
        }
    }
    
    public func selected(listView: ListView) {
        listView.clearHighlightAnimated(true)
        
        guard let message = self.message else {
            return
        }
        
        if case let .selectable(selected, _) = self.selection {
            self.interaction.toggleMessagesSelection([message.id], !selected)
        } else {
            if !self.displayFileInfo || self.isAttachMusic {
                let _ = self.interaction.openMessage(message, .default)
            } else {
                listView.forEachItemNode { itemNode in
                    if let itemNode = itemNode as? Fipabimab {
                        if let messageId = itemNode.item?.message?.id, messageId == message.id {
                            itemNode.activateMedia()
                        }
                    } else if let itemNode = itemNode as? Zusopa {
                        if let messageId = itemNode.item?.message?.id, messageId == message.id {
                            itemNode.activateMedia()
                        }
                    }
                }
            }
        }
    }
    
    func getDateAtBottom(top: Telala?) -> Bool {
        var dateAtBottom = false
        if let top = top?.base(Gebizof.self), top.headerFamily == .listMessage, top.headerId != nil {
            if top.headerId != self.header?.id {
                dateAtBottom = true
            }
        } else {
            dateAtBottom = true
        }
        
        return dateAtBottom
    }
    
    public var description: String {
        if let message = self.message {
            return "\(tlkLit("hsjegbduv6t6gts6yrqmgelvkr6wx2skdu"))\(message.id), text: \"\(message.text)\")"
        } else {
            return tlkLit("kz2vwmylpu2homshlexk36plm63mfym3thvss")
        }
    }
}

public extension Vozidisom {
    static let listMessage = Vozidisom("listMessage")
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
