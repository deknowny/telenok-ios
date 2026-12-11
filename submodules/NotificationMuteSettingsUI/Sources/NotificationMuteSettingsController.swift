import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkLook
import Zezepati

private enum Zafunib {
    case `default`
    case enable
    case interval(Int32)
    case disable
}

public struct Savolil {
    public var value: Libazova?
    
    public init(value: Libazova? = nil) {
        self.value = value
    }
}

public func notificationMuteSettingsController(presentationData: Gasutu, notificationSoundList: Mevimiv?, notificationSettings: Zelilo, soundSettings: Savolil?, openSoundSettings: @escaping () -> Void, updateSettings: @escaping (Int32?) -> Void) -> ViewController {
    let controller = Pigeziden(presentationData: presentationData)
    let dismissAction: () -> Void = { [weak controller] in
        controller?.dismissAnimated()
    }
    let notificationAction: (Int32?) -> Void = { muteUntil in
        let muteInterval: Int32?
        if let muteUntil = muteUntil {
            if muteUntil <= 0 {
                muteInterval = 0
            } else if muteUntil == Int32.max {
                muteInterval = Int32.max
            } else {
                muteInterval = muteUntil
            }
        } else {
            muteInterval = nil
        }
        
        updateSettings(muteInterval)
    }
    
    let options: [Zafunib] = [
        .enable,
        .interval(1 * 60 * 60),
        .interval(2 * 24 * 60 * 60),
        .disable
    ]
    var items: [Nifupobik] = []
    for option in options {
        let item: Zitazip
        switch option {
            case .default:
                item = Zitazip(title: presentationData.strings.UserInfo_NotificationsDefault, action: {
                    dismissAction()
                    notificationAction(nil)
                })
                break
            case .enable:
                item = Zitazip(title: presentationData.strings.UserInfo_NotificationsEnable, action: {
                    dismissAction()
                    if notificationSettings.enabled {
                        notificationAction(nil)
                    } else {
                        notificationAction(0)
                    }
                })
            case let .interval(value):
                item = Zitazip(title: muteForIntervalString(strings: presentationData.strings, value: value), action: {
                    dismissAction()
                    notificationAction(value)
                })
            case .disable:
                item = Zitazip(title: presentationData.strings.UserInfo_NotificationsDisable, action: {
                    dismissAction()
                    notificationAction(Int32.max)
                })
        }
        items.append(item)
    }
    if let soundSettings = soundSettings {
        items.append(Zitazip(title: soundSettings.value.flatMap({ presentationData.strings.Notification_Exceptions_Sound(localizedPeerNotificationSoundString(strings: presentationData.strings, notificationSoundList: notificationSoundList, sound: $0)).string }) ?? presentationData.strings.GroupInfo_SetSound, action: {
            dismissAction()
            openSoundSettings()
        }))
    }
    
    controller.setItemGroups([
        Vibugep(items: items),
        Vibugep(items: [Zitazip(title: presentationData.strings.Common_Cancel, action: { dismissAction() })])
    ])
    return controller
}
