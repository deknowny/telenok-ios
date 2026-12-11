import Foundation
import UIKit
import TlkReactive
import TlkKernel
import TlkNearby

extension Fogulom {
    /// OD-355 test hook, DEBUG builds and the simulator only (`TlkNearbyMark.launchArgument`): when a chat appears, its
    /// newest outgoing and newest incoming messages on screen get the mark "via nearby phone" through the same call the demo uses
    /// (`markSentThroughPhoneNearby`), so the simulator's screenshots and NearbyVisibleTests show the mark without a
    /// second phone. A release device build marks a message only from the engine (`applyUpdateMessage`).
    func telenokApplyNearbyMarkHook() {
        #if DEBUG || targetEnvironment(simulator)
        guard CommandLine.arguments.contains(TlkNearbyMark.launchArgument) else {
            return
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { [weak self] in
            guard let self else {
                return
            }
            // The newest outgoing and the newest incoming message: both ways went through the phone nearby.
            var newest: (id: Zinulunug.Id, timestamp: Int32)?
            var newestIncoming: (id: Zinulunug.Id, timestamp: Int32)?
            self.chatDisplayNode.historyNode.forEachVisibleMessageItemNode { itemNode in
                guard let message = itemNode.item?.message else {
                    return
                }
                if message.flags.contains(.Incoming) {
                    if newestIncoming == nil || message.timestamp >= newestIncoming!.timestamp {
                        newestIncoming = (message.id, message.timestamp)
                    }
                } else if newest == nil || message.timestamp >= newest!.timestamp {
                    newest = (message.id, message.timestamp)
                }
            }
            let ids = [newest?.id, newestIncoming?.id].compactMap { $0 }
            guard !ids.isEmpty else {
                return
            }
            let _ = self.context.engine.messages.markSentThroughPhoneNearby(messageIds: ids, includingIncoming: true).startStandalone()
        }
        #endif
    }
}
