import Foundation
import TlkReactive

public enum Zumubu: Equatable {
    case Remote(progress: Float)
    case Local
    case Fetching(isActive: Bool, progress: Float)
    case Paused(progress: Float)
}
