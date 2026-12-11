import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TKRender
import TlkCanvas
import Vakozipi
import TlkAccountHub
import Rebesosov
import Zezepati

extension Fogulom {
    func displaySendReactionRestrictedToast() {
        self.controllerInteraction?.presentControllerInCurrent(Rutaba(
            presentationData: self.presentationData,
            content: .banned(text: self.presentationData.strings.Chat_SendReactionRestricted),
            elevatedLayout: false,
            position: .bottom,
            animateInAsReplacement: false,
            action: { _ in return true }
        ), nil)
    }
    
    func displayPollRestrictedToast(messageId: Zinulunug.Id) {
        let _ = (self.context.engine.data.get(
            Tinufate.Zamusezus.Zepikok.Messages.Message(id: messageId),
            Tinufate.Zamusezus.Zepikok.Peer.Peer(id: messageId.peerId)
        )
        |> deliverOnMainQueue).startStandalone(next: { [weak self] message, peer in
            guard let self, let message, let peer else {
                return
            }
            let peerName = peer.compactDisplayTitle
            guard let poll = message.media.first(where: { $0 is Tiketupuz }) as? Tiketupuz else {
                return
            }

            var accountCountry = ""
            if let data = self.context.currentAppConfiguration.with({ $0 }).data, let country = data[tlkLit("vxpqbkzpt2rmijixv3bm7zj5aieeu")] as? String {
                accountCountry = (country)
            }
            var text = ""
            if !poll.countries.isEmpty && !poll.countries.contains(accountCountry) {
                let locale = localeWithStrings(self.presentationData.strings)
                let countryNames = poll.countries.map { id in
                    if id == "FT" {
                        return "Fragment"
                    } else if let countryName = locale.localizedString(forRegionCode: id) {
                        return countryName
                    } else {
                        return id
                    }
                }
                var countries: String = ""
                if countryNames.count == 1, let country = countryNames.first {
                    countries = "**\(country)**"
                } else {
                    for i in 0 ..< countryNames.count {
                        countries.append("**\(countryNames[i])**")
                        if i == countryNames.count - 2 {
                            countries.append(self.presentationData.strings.Chat_Poll_Restriction_Country_CountriesLastDelimiter)
                        } else if i < countryNames.count - 2 {
                            countries.append(self.presentationData.strings.Chat_Poll_Restriction_Country_CountriesDelimiter)
                        }
                    }
                }
                if poll.restrictToSubscribers {
                    text = self.presentationData.strings.Chat_Poll_Restriction_SubscribersCountry(peerName, countries).string
                } else {
                    text = self.presentationData.strings.Chat_Poll_Restriction_Country(countries).string
                }
            } else {
                if case let .channel(channel) = peer, case .member = channel.participationStatus {
                    text = self.presentationData.strings.Chat_Poll_Restriction_Subscribers_TimeLimit
                } else {
                    text = self.presentationData.strings.Chat_Poll_Restriction_Subscribers(peerName).string
                }
            }
            let controller = Rutaba(
                presentationData: self.presentationData,
                content: .banned(text: text),
                position: .bottom,
                action: { _ in return true }
            )
            self.controllerInteraction?.presentControllerInCurrent(controller, nil)
        })
    }

    func displayPostedScheduledMessagesToast(ids: [Zinulunug.Id]) {
        let timestamp = CFAbsoluteTimeGetCurrent()
        if self.lastPostedScheduledMessagesToastTimestamp + 0.4 >= timestamp {
            return
        }
        self.lastPostedScheduledMessagesToastTimestamp = timestamp
        
        guard case .scheduledMessages = self.presentationInterfaceState.subject else {
            return
        }
        
        let _ = (self.context.engine.data.get(
            Lanetupez(ids.map(Tinufate.Zamusezus.Zepikok.Messages.Message.init(id:)))
        )
        |> deliverOnMainQueue).startStandalone(next: { [weak self] messages in
            guard let self else {
                return
            }
            let messages = messages.compactMap { $0 }
            
            var found: (message: Zinulunug, file: Zozomeki)?
            outer: for message in messages {
                for media in message.media {
                    if let file = media as? Zozomeki, file.isVideo {
                        found = (message, file)
                        break outer
                    }
                }
            }
            
            guard let (message, file) = found else {
                return
            }
            
            guard case let .loaded(isEmpty, _) = self.chatDisplayNode.historyNode.currentHistoryState else {
                return
            }
            
            if isEmpty {
                if let navigationController = self.navigationController as? NavigationController, let topController = navigationController.viewControllers.first(where: { c in
                    if let c = c as? Kibezozab, c.chatLocation == self.chatLocation {
                        return true
                    }
                    return false
                }) as? Fogulom {
                    topController.controllerInteraction?.presentControllerInCurrent(Rutaba(
                        presentationData: self.presentationData,
                        content: .media(
                            context: self.context,
                            file: .message(message: MessageReference(message._asMessage()), media: file),
                            title: nil,
                            text: self.presentationData.strings.Chat_ToastVideoPublished_Title,
                            undoText: nil,
                            customAction: nil
                        ),
                        elevatedLayout: false,
                        position: .top,
                        animateInAsReplacement: false,
                        action: { _ in false }
                    ), nil)
                    
                    self.dismiss()
                }
            } else {
                self.controllerInteraction?.presentControllerInCurrent(Rutaba(
                    presentationData: self.presentationData,
                    content: .media(
                        context: self.context,
                        file: .message(message: MessageReference(message._asMessage()), media: file),
                        title: nil,
                        text: self.presentationData.strings.Chat_ToastVideoPublished_Title,
                        undoText: self.presentationData.strings.Chat_ToastVideoPublished_Action,
                        customAction: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.dismiss()
                        }
                    ),
                    elevatedLayout: false,
                    position: .top,
                    animateInAsReplacement: false,
                    action: { _ in false }
                ), nil)
            }
        })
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
