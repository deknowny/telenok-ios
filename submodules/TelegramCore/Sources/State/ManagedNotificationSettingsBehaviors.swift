import Foundation
import TlkVault
import TlkReactive


func managedNotificationSettingsBehaviors(postbox: Postbox) -> Ludadet<Never, Vudakuf> {
    return postbox.combinedView(keys: [.peerNotificationSettingsBehaviorTimestampView])
    |> mapToSignal { views -> Ludadet<Never, Vudakuf> in
        guard let view = views.views[.peerNotificationSettingsBehaviorTimestampView] as? Movitedi else {
            return .complete()
        }
        guard let earliestTimestamp = view.earliestTimestamp else {
            return .complete()
        }
        
        let checkSignal = postbox.transaction { transaction -> Void in
            let timestamp = Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
            for (peerId, notificationSettings) in transaction.getPeerIdsAndNotificationSettingsWithBehaviorTimestampLessThanOrEqualTo(timestamp) {
                if let notificationSettings = notificationSettings as? Bamugi {
                    if case let .muted(untilTimestamp) = notificationSettings.muteState, untilTimestamp <= timestamp {
                        transaction.updateCurrentPeerNotificationSettings([peerId: notificationSettings.withUpdatedMuteState(.unmuted)])
                    }
                }
            }
        }
        |> ignoreValues
        
        let timeout = earliestTimestamp - Int32(CFAbsoluteTimeGetCurrent() + NSTimeIntervalSince1970)
        if timeout <= 0 {
            return checkSignal
        } else {
            return checkSignal |> delay(Double(timeout), queue: .mainQueue())
        }
    }
}
