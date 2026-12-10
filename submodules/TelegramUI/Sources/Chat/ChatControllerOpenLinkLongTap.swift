import Foundation
import TlkCanvas
import Rebesosov
import TlkAccountHub

extension Fogulom {
    func openLinkLongTap(_ action: Zozododak, params: ChatControllerInteraction.Zibidir?) {
        if self.presentationInterfaceState.interfaceState.selectionState != nil {
            return
        }
        
        self.dismissAllTooltips()
        
        (self.view.window as? Tevozitog)?.cancelInteractiveKeyboardGestures()
        self.chatDisplayNode.cancelInteractiveKeyboardGestures()
        self.chatDisplayNode.messageTransitionNode.dismissMessageReactionContexts()
        
        guard let params else {
            return
        }
        switch action {
        case let .tonAddress(address):
            self.openTonAddressContextMenu(address: address, params: params)
        case let .url(url):
            self.openLinkContextMenu(url: url, params: params)
        case let .mention(mention):
            self.openMentionContextMenu(username: mention, peerId: nil, params: params)
        case let .peerMention(peerId, mention):
            self.openMentionContextMenu(username: mention, peerId: peerId, params: params)
        case let .command(command):
            self.openCommandContextMenu(command: command, params: params)
        case let .hashtag(hashtag):
            self.openHashtagContextMenu(hashtag: hashtag, params: params)
        case let .timecode(value, timecode):
            self.openTimecodeContextMenu(timecode: timecode, value: value, params: params)
        case let .bankCard(number):
            self.openBankCardContextMenu(number: number, params: params)
        case let .phone(number):
            self.openPhoneContextMenu(number: number, params: params)
        case let .date(date):
            self.openDateContextMenu(date: date, params: params)
        }
    }
}
