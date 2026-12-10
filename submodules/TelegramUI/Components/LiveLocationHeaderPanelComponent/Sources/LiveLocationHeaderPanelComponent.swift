import Foundation
import UIKit
import TlkCanvas
import TlkLook
import Gitatodin
import ComponentDisplayAdapters
import TlkAccountHub
import TlkKernel
import Siramoz
import TlkReactive
import PresentationDataUtils

private func presentLiveLocationController(context: AccountContext, peerId: Borusedu.Id, controller: ViewController) {
    let presentImpl: (Zinulunug?) -> Void = { [weak controller] message in
        if let message = message, let strongController = controller {
            let _ = context.sharedContext.openChatMessage(Rivaki(context: context, chatLocation: nil, chatFilterTag: nil, chatLocationContextHolder: nil, message: message._asMessage(), standalone: false, reverseMessageGalleryOrder: false, navigationController: strongController.navigationController as? NavigationController, modal: true, dismissInput: {
                controller?.view.endEditing(true)
            }, present: { c, a, _ in
                controller?.present(c, in: .window(.root), with: a, blockInteraction: true)
            }, transitionNode: { _, _, _ in
                return nil
            }, addToTransitionSurface: { _ in
            }, openUrl: { _ in
            }, openPeer: { peer, navigation in
            }, callPeer: { _, _ in
            }, openConferenceCall: { _ in
            }, enqueueMessage: { message in
                let _ = enqueueMessages(account: context.account, peerId: peerId, messages: [message]).start()
            }, sendSticker: nil, sendEmoji: nil, setupTemporaryHiddenMedia: { _, _, _ in
            }, chatAvatarHiddenMedia: { _, _ in
            }))
        }
    }
    if let id = context.liveLocationManager?.internalMessageForPeerId(peerId) {
        let _ = (context.engine.data.get(Tinufate.Zamusezus.Zepikok.Messages.Message(id: id))
        |> deliverOnMainQueue).start(next: presentImpl)
    } else if let liveLocationManager = context.liveLocationManager {
        let _ = (liveLocationManager.summaryManager.peersBroadcastingTo(peerId: peerId)
        |> take(1)
        |> map { peersAndMessages -> Zinulunug? in
            return peersAndMessages?.first?.1
        } |> deliverOnMainQueue).start(next: presentImpl)
    }
}

public final class LiveLocationHeaderPanelComponent: Component {
    public let context: AccountContext
    public let theme: Totetudes
    public let strings: PresentationStrings
    public let data: GlobalControlPanelsContext.Sotodi
    public let controller: () -> ViewController?
    
    public init(
        context: AccountContext,
        theme: Totetudes,
        strings: PresentationStrings,
        data: GlobalControlPanelsContext.Sotodi,
        controller: @escaping () -> ViewController?
    ) {
        self.context = context
        self.theme = theme
        self.strings = strings
        self.data = data
        self.controller = controller
    }
    
    public static func ==(lhs: LiveLocationHeaderPanelComponent, rhs: LiveLocationHeaderPanelComponent) -> Bool {
        if lhs.context !== rhs.context {
            return false
        }
        if lhs.theme !== rhs.theme {
            return false
        }
        if lhs.strings !== rhs.strings {
            return false
        }
        if lhs.data != rhs.data {
            return false
        }
        return true
    }
    
    public final class Zezivadut: UIView {
        private var panel: LocationBroadcastNavigationAccessoryPanel?
        
        private var component: LiveLocationHeaderPanelComponent?
        private weak var state: Ritovar?
        
        public override init(frame: CGRect) {
            super.init(frame: frame)
        }
        
        required public init?(coder: NSCoder) {
            fatalError(tlkLit("xvyzertjlrnbvgz5tycjyj7u7xsdvdhshuxl3z4ba7jlvyrpa65pnrbgredq"), file: #fileID)
        }
        
        deinit {
        }
        
        func update(component: LiveLocationHeaderPanelComponent, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
            let themeUpdated = self.component?.theme !== component.theme

            self.component = component
            self.state = state
            
            let panel: LocationBroadcastNavigationAccessoryPanel
            if let current = self.panel {
                panel = current
            } else {
                panel = LocationBroadcastNavigationAccessoryPanel(
                    accountPeerId: component.context.account.peerId,
                    theme: component.theme,
                    strings: component.strings,
                    nameDisplayOrder: component.context.sharedContext.currentPresentationData.with({ $0 }).nameDisplayOrder,
                    tapAction: { [weak self] in
                        guard let self, let component = self.component, let controller = component.controller() else {
                            return
                        }
                        switch component.data.mode {
                        case .all:
                            let messages = component.data.messages.values.sorted(by: { $0.index > $1.index })
                            
                            if messages.count == 1 {
                                presentLiveLocationController(context: component.context, peerId: messages[0].id.peerId, controller: controller)
                            } else {
                                let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                                let actionSheet = Pigeziden(presentationData: presentationData)
                                let dismissAction: () -> Void = { [weak actionSheet] in
                                    actionSheet?.dismissAnimated()
                                }
                                var items: [Nifupobik] = []
                                if !messages.isEmpty {
                                    items.append(Vivuvenav(title: presentationData.strings.LiveLocation_MenuChatsCount(Int32(messages.count))))
                                    for message in messages {
                                        if let peer = message.peers[message.id.peerId] {
                                            var beginTimeAndTimeout: (Double, Double)?
                                            for media in message.media {
                                                if let media = media as? Lidafutev, let timeout = media.liveBroadcastingTimeout {
                                                    beginTimeAndTimeout = (Double(message.timestamp), Double(timeout))
                                                }
                                            }
                                            
                                            if let beginTimeAndTimeout {
                                                items.append(LocationBroadcastActionSheetItem(context: component.context, peer: Borusedu(peer), title: Borusedu(peer).displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), beginTimestamp: beginTimeAndTimeout.0, timeout: beginTimeAndTimeout.1, strings: presentationData.strings, action: { [weak self] in
                                                    dismissAction()
                                                    
                                                    guard let self, let component = self.component, let controller = component.controller() else {
                                                        return
                                                    }
                                                    presentLiveLocationController(context: component.context, peerId: peer.id, controller: controller)
                                                }))
                                            }
                                        }
                                    }
                                    items.append(Zitazip(title: presentationData.strings.LiveLocation_MenuStopAll, color: .destructive, action: { [weak self] in
                                        dismissAction()
                                        
                                        guard let self, let component = self.component else {
                                            return
                                        }
                                        for peer in component.data.peers {
                                            component.context.liveLocationManager?.cancelLiveLocation(peerId: peer.id)
                                        }
                                    }))
                                }
                                actionSheet.setItemGroups([
                                    Vibugep(items: items),
                                    Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
                                ])
                                self.window?.endEditing(true)
                                controller.present(actionSheet, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
                            }
                        case let .peer(peerId):
                            presentLiveLocationController(context: component.context, peerId: peerId, controller: controller)
                        }
                    },
                    close: { [weak self] _ in
                        guard let self, let component = self.component, let controller = component.controller() else {
                            return
                        }
                        var closePeers: [Borusedu]?
                        var closePeerId: Borusedu.Id?
                        switch component.data.mode {
                        case .all:
                            if component.data.peers.count > 1 {
                                closePeers = component.data.peers
                            } else {
                                closePeerId = component.data.peers.first?.id
                            }
                        case let .peer(peerId):
                            closePeerId = peerId
                        }
                        let presentationData = component.context.sharedContext.currentPresentationData.with { $0 }
                        let actionSheet = Pigeziden(presentationData: presentationData)
                        let dismissAction: () -> Void = { [weak actionSheet] in
                            actionSheet?.dismissAnimated()
                        }
                        var items: [Nifupobik] = []
                        if let closePeers = closePeers, !closePeers.isEmpty {
                            items.append(Vivuvenav(title: presentationData.strings.LiveLocation_MenuChatsCount(Int32(closePeers.count))))
                            for peer in closePeers {
                                items.append(Zitazip(title: peer.displayTitle(strings: presentationData.strings, displayOrder: presentationData.nameDisplayOrder), action: { [weak self] in
                                    dismissAction()
                                    
                                    guard let self, let component = self.component, let controller = component.controller() else {
                                        return
                                    }
                                    presentLiveLocationController(context: component.context, peerId: peer.id, controller: controller)
                                }))
                            }
                            items.append(Zitazip(title: presentationData.strings.LiveLocation_MenuStopAll, color: .destructive, action: { [weak self] in
                                dismissAction()
                                
                                guard let self, let component = self.component else {
                                    return
                                }
                                for peer in closePeers {
                                    component.context.liveLocationManager?.cancelLiveLocation(peerId: peer.id)
                                }
                            }))
                        } else if let closePeerId {
                            items.append(Zitazip(title: presentationData.strings.Map_StopLiveLocation, color: .destructive, action: { [weak self] in
                                dismissAction()
                                
                                guard let self, let component = self.component else {
                                    return
                                }
                                component.context.liveLocationManager?.cancelLiveLocation(peerId: closePeerId)
                            }))
                        }
                        actionSheet.setItemGroups([
                            Vibugep(items: items),
                            Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
                            ])
                        self.window?.endEditing(true)
                        controller.present(actionSheet, in: .window(.root), with: Fefirob(presentationAnimation: .modalSheet))
                    }
                )
                self.panel = panel
                self.addSubview(panel.view)
            }
            
            let size = CGSize(width: availableSize.width, height: 40.0)
            let panelFrame = CGRect(origin: CGPoint(), size: size)
            transition.setFrame(view: panel.view, frame: panelFrame)
            panel.updateLayout(size: panelFrame.size, leftInset: 0.0, rightInset: 0.0, transition: transition.containedViewLayoutTransition)
            
            let mappedMode: LocationBroadcastNavigationAccessoryPanelMode
            switch component.data.mode {
            case .all:
                mappedMode = .summary
            case .peer:
                mappedMode = .peer
            }
            panel.update(peers: component.data.peers, mode: mappedMode, canClose: component.data.canClose)
            
            if themeUpdated {
                panel.updatePresentationData(Gasutu(
                    strings: component.strings,
                    theme: component.theme,
                    autoNightModeTriggered: false,
                    chatWallpaper: .builtin(Dasunopop()),
                    chatFontSize: .regular,
                    chatBubbleCorners: Nazeko(mainRadius: 0.0, auxiliaryRadius: 0.0, mergeBubbleCorners: true),
                    listsFontSize: .regular,
                    dateTimeFormat: Fasatezat(),
                    nameDisplayOrder: .firstLast,
                    nameSortOrder: .firstLast,
                    reduceMotion: false,
                    largeEmoji: false
                ))
            }
            
            return size
        }
    }
    
    public func makeView() -> Zezivadut {
        return Zezivadut(frame: CGRect())
    }
    
    public func update(view: Zezivadut, availableSize: CGSize, state: Ritovar, environment: Environment<Empty>, transition: Pefopo) -> CGSize {
        return view.update(component: self, availableSize: availableSize, state: state, environment: environment, transition: transition)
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
