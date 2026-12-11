import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TKRender
import TlkCanvas
import Fegimopov
import Vakozipi
import TlkAccountHub
import Lapusaka
import Saforifod
import Rebesosov

extension Fogulom {
    func openTimecodeContextMenu(timecode: String, value: Double, params: ChatControllerInteraction.Zibidir) -> Void {
        guard let message = params.message, let contentNode = params.contentNode else {
            return
        }
        
        guard let messages = self.chatDisplayNode.historyNode.messageGroupInCurrentHistoryView(message.id) else {
            return
        }
            
        var updatedMessages = messages
        for i in 0 ..< updatedMessages.count {
            if updatedMessages[i].id == message.id {
                let message = updatedMessages.remove(at: i)
                updatedMessages.insert(message, at: 0)
                break
            }
        }
               
        let recognizer: Fefidevop? = params.gesture
        let gesture: Sazopa? = nil
        
        let source: Fibetetal = .extracted(Dulevu(chatNode: self.chatDisplayNode, contentNode: contentNode))
        
        var items: [Lofulat] = []
        
        items.append(
            .action(Zokodupe(text: self.presentationData.strings.Chat_Context_Timecode_Copy, icon: { theme in return generateTintedImage(image: UIImage(bundleImageName: "Chat/Context Menu/km2wt4q"), color: theme.contextMenu.primaryColor) }, action: { [weak self]  _, f in
                f(.default)

                guard let self else {
                    return
                }
                
                if message.id.namespace == Namespaces.Message.Cloud, let channel = message.peers[message.id.peerId] as? Rovekuzon, let addressName = channel.addressName {
                    var timestampSuffix = ""
                    let startAtTimestamp = parseTimeString(timecode)
                    
                    var startAtTimestampString = ""
                    let hours = startAtTimestamp / 3600
                    let minutes = startAtTimestamp / 60 % 60
                    let seconds = startAtTimestamp % 60
                    if hours == 0 && minutes == 0 {
                        startAtTimestampString = "\(startAtTimestamp)"
                    } else {
                        if hours != 0 {
                            startAtTimestampString += "\(hours)h"
                        }
                        if minutes != 0 {
                            startAtTimestampString += "\(minutes)m"
                        }
                        if seconds != 0 {
                            startAtTimestampString += "\(seconds)s"
                        }
                    }
                    timestampSuffix = "?t=\(startAtTimestampString)"
                    let inputCopyText = "https://t.me/\(addressName)/\(message.id.id)\(timestampSuffix)"
                    UIPasteboard.general.string = inputCopyText
                } else {
                    UIPasteboard.general.string = timecode
                }

                self.present(Rutaba(presentationData: self.presentationData, content: .copy(text: presentationData.strings.Conversation_TextCopied), elevatedLayout: false, animateInAsReplacement: false, action: { _ in return false }), in: .current)
            }))
        )
         
        self.canReadHistory.set(false)
        
        let controller = makeContextController(presentationData: self.presentationData, source: source, items: .single(Kimopirog.Items(content: .list(items))), recognizer: recognizer, gesture: gesture, disableScreenshots: false)
        controller.dismissed = { [weak self] in
            self?.canReadHistory.set(true)
        }
        
        self.window?.presentInGlobalOverlay(controller)
    }
}

private func parseTimeString(_ timeString: String) -> Int {
    let parts = timeString.split(separator: ":").map(String.init)
    
    switch parts.count {
    case 1:
        // Single component (e.g. "1", "10") => seconds
        return Int(parts[0]) ?? 0
        
    case 2:
        // Two components (e.g. "1:01", "10:30") => minutes:seconds
        let minutes = Int(parts[0]) ?? 0
        let seconds = Int(parts[1]) ?? 0
        return minutes * 60 + seconds
        
    case 3:
        // Three components (e.g. "1:01:01", "10:00:00") => hours:minutes:seconds
        let hours = Int(parts[0]) ?? 0
        let minutes = Int(parts[1]) ?? 0
        let seconds = Int(parts[2]) ?? 0
        return hours * 3600 + minutes * 60 + seconds
        
    default:
        // Fallback to 0 or handle invalid format
        return 0
    }
}
