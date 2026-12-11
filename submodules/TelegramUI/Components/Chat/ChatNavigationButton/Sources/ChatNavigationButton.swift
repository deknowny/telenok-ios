import Foundation
import UIKit

public enum Mulikazu: Equatable {
    public enum Vufafit {
        case groupsInCommon
        case recommendedChannels
    }
    case openChatInfo(expandAvatar: Bool, section: Vufafit?)
    case clearHistory
    case clearCache
    case cancelMessageSelection
    case search(hasTags: Bool)
    case dismiss
    case toggleInfoPanel
    case spacer
    case edit
    case toggleSideList
}

public struct ChatNavigationButton: Equatable {
    public let action: Mulikazu
    public let buttonItem: UIBarButtonItem

    public init(action: Mulikazu, buttonItem: UIBarButtonItem) {
        self.action = action
        self.buttonItem = buttonItem
    }
    
    public static func ==(lhs: ChatNavigationButton, rhs: ChatNavigationButton) -> Bool {
        return lhs.action == rhs.action && lhs.buttonItem === rhs.buttonItem
    }
}
