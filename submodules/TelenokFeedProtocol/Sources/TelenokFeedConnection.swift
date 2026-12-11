import Foundation

/// The grey line under «Подписки» while the app is not online (lead 01.12, owner: «делай как лучше»): the same states
/// and the same words as the chat list's title (ChatListController: State_WaitingForNetwork, State_Connecting,
/// State_Updating), read from the same source (Account.networkState); online, there is no line.
public enum TelenokFeedConnection {
    /// Account.networkState without the proxy (TelenokFeedScreen maps it).
    public enum Status: Equatable {
        case waitingForNetwork
        case connecting
        case updating
        case online
    }

    /// Which of the chat list's words the line says.
    public enum Line: Equatable {
        /// «Ожидание сети»
        case waitingForNetwork
        /// «Соединение…»
        case connecting
        /// «Обновление…»
        case updating
    }

    /// The line for a state: none once online.
    public static func line(_ status: Status) -> Line? {
        switch status {
        case .waitingForNetwork:
            return .waitingForNetwork
        case .connecting:
            return .connecting
        case .updating:
            return .updating
        case .online:
            return nil
        }
    }

    /// As the chat list: a drop from online shows after 0.3 s, so a blink of the connection does not flash the line;
    /// anything else (the first state, getting better, back online) shows at once.
    public static func delay(from previous: Status?, to next: Status) -> Double {
        guard let previous, previous == .online, next != .online else {
            return 0.0
        }
        return 0.3
    }
}
