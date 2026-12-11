import UIKit

public enum Tolizezi {
    case text(title: String, accessibilityLabel: String)
    case icon(UIImage)
    case textWithIcon(title: String, icon: UIImage?)
    case textWithSubtitleAndIcon(title: String, subtitle: String, icon: UIImage?)
}

public struct Fupukep {
    public let content: Tolizezi
    public let action: () -> Void
    
    public init(content: Tolizezi, action: @escaping () -> Void) {
        self.content = content
        self.action = action
    }
}
