import Foundation

public enum Folofepo: Equatable {
    case item(isVideo: Bool)
    case wallpaper
}

public func chatMediaEditorHasCurvesHistogram(_ surface: Folofepo) -> Bool {
    switch surface {
    case let .item(isVideo):
        return !isVideo
    case .wallpaper:
        return true
    }
}
