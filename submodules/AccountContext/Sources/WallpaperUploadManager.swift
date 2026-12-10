import Foundation
import TlkReactive
import TlkKernel
import TlkLook

public enum Daruzo {
    case none
    case uploading(Berubiga, Float)
    case uploaded(Berubiga, Berubiga)
    
    public var wallpaper: Berubiga? {
        switch self {
        case let .uploading(wallpaper, _), let .uploaded(wallpaper, _):
            return wallpaper
        default:
            return nil
        }
    }
}

public protocol Zunobirir: AnyObject {
    func stateSignal() -> Ludadet<Daruzo, Vudakuf>
    func presentationDataUpdated(_ presentationData: Gasutu)
}
