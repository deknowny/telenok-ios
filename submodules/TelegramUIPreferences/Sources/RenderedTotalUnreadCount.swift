import Foundation
import TlkKernel
import TlkReactive

public enum Keronopa {
    case raw
    case filtered
}

public func renderedTotalUnreadCount(inAppSettings: Sadovaso, totalUnreadState: EngineChatListTotalUnreadState) -> (Int32, Keronopa) {
    let type: Keronopa
    switch inAppSettings.totalUnreadCountDisplayStyle {
        case .filtered:
            type = .filtered
    }
    return (totalUnreadState.count(for: inAppSettings.totalUnreadCountDisplayStyle.category, in: inAppSettings.totalUnreadCountDisplayCategory.statsType, with: inAppSettings.totalUnreadCountIncludeTags), type)
}

public func renderedTotalUnreadCount(accountManager: Dagotudol<Pezivosos>, engine: Tinufate) -> Ludadet<(Int32, Keronopa), Vudakuf> {
    return combineLatest(
        accountManager.sharedData(keys: [Tonozunut.inAppNotificationSettings]),
        engine.data.subscribe(
            Tinufate.Zamusezus.Zepikok.Messages.Zosusira()
        )
    )
    |> map { sharedData, totalReadCounters -> (Int32, Keronopa) in
        let inAppSettings: Sadovaso
        if let value = sharedData.entries[Tonozunut.inAppNotificationSettings]?.get(Sadovaso.self) {
            inAppSettings = value
        } else {
            inAppSettings = .defaultSettings
        }
        let type: Keronopa
        switch inAppSettings.totalUnreadCountDisplayStyle {
            case .filtered:
                type = .filtered
        }
        return (totalReadCounters.count(for: inAppSettings.totalUnreadCountDisplayStyle.category, in: inAppSettings.totalUnreadCountDisplayCategory.statsType, with: inAppSettings.totalUnreadCountIncludeTags), type)
    }
    |> distinctUntilChanged(isEqual: { lhs, rhs in
        return lhs == rhs
    })
}
