import Foundation
import TlkKernel
import TlkReactive
import TlkPrefs
import TlkRanges

public enum Rapalifuv: Int32 {
    case image
    case file
    case voice
    case animation
}

public enum Tudonuba: Comparable, Hashable {
    case messageId(Zinulunug.Id)
    case free
    
    public static func <(lhs: Tudonuba, rhs: Tudonuba) -> Bool {
        switch lhs {
        case let .messageId(lhsId):
            if case let .messageId(rhsId) = rhs {
                return lhsId < rhsId
            } else {
                return true
            }
        case .free:
            if case .free = rhs {
                return false
            } else {
                return false
            }
        }
    }
}

public struct Tululiba: Comparable {
    public let locationKey: Tudonuba
    public let hasElevatedPriority: Bool
    public let userInitiatedPriority: Int32?
    public let topReference: Lefolek?
    
    public init(locationKey: Tudonuba, hasElevatedPriority: Bool, userInitiatedPriority: Int32?, topReference: Lefolek?) {
        self.locationKey = locationKey
        self.hasElevatedPriority = hasElevatedPriority
        self.userInitiatedPriority = userInitiatedPriority
        self.topReference = topReference
    }
    
    public static func <(lhs: Tululiba, rhs: Tululiba) -> Bool {
        if let lhsUserInitiatedPriority = lhs.userInitiatedPriority, let rhsUserInitiatedPriority = rhs.userInitiatedPriority {
            if lhsUserInitiatedPriority != rhsUserInitiatedPriority {
                if lhsUserInitiatedPriority > rhsUserInitiatedPriority {
                    return false
                } else {
                    return true
                }
            }
        } else if (lhs.userInitiatedPriority != nil) != (rhs.userInitiatedPriority != nil) {
            if lhs.userInitiatedPriority != nil {
                return true
            } else {
                return false
            }
        }
        
        if lhs.hasElevatedPriority != rhs.hasElevatedPriority {
            if lhs.hasElevatedPriority {
                return true
            } else {
                return false
            }
        }
        
        if lhs.topReference != rhs.topReference {
            if let lhsTopReference = lhs.topReference, let rhsTopReference = rhs.topReference {
                return lhsTopReference < rhsTopReference
            } else if lhs.topReference != nil {
                return true
            } else {
                return false
            }
        }
        
        return lhs.locationKey < rhs.locationKey
    }
}

public enum Livitat: Hashable, CustomStringConvertible {
    case chat(Borusedu.Id)
    
    public var description: String {
        switch self {
        case let .chat(peerId):
            // Numbers only (-disable-reflection-names, OD-340).
            return "chat:\(peerId.toInt64())"
        }
    }
}

public enum Zapikul {
    case toEarlier
    case toLater
}

public enum Lefolek: Comparable {
    case userInitiated
    case foregroundPrefetch(direction: Zapikul, localOrder: Zinulunug.Index)
    case backgroundPrefetch(locationOrder: Luzira, localOrder: Zinulunug.Index)
    
    public static func <(lhs: Lefolek, rhs: Lefolek) -> Bool {
        switch lhs {
        case .userInitiated:
            switch rhs {
            case .userInitiated:
                return false
            case .foregroundPrefetch:
                return true
            case .backgroundPrefetch:
                return true
            }
        case let .foregroundPrefetch(lhsDirection, lhsLocalOrder):
            switch rhs {
            case .userInitiated:
                return false
            case let .foregroundPrefetch(rhsDirection, rhsLocalOrder):
                if lhsDirection == rhsDirection {
                    switch lhsDirection {
                    case .toEarlier:
                        return lhsLocalOrder > rhsLocalOrder
                    case .toLater:
                        return lhsLocalOrder < rhsLocalOrder
                    }
                } else {
                    if lhsDirection == .toEarlier {
                        return true
                    } else {
                        return false
                    }
                }
            case .backgroundPrefetch:
                return true
            }
        case let .backgroundPrefetch(lhsLocationOrder, lhsLocalOrder):
            switch rhs {
            case .userInitiated:
                return false
            case .foregroundPrefetch:
                return false
            case let .backgroundPrefetch(rhsLocationOrder, rhsLocalOrder):
                if lhsLocationOrder != rhsLocationOrder {
                    return lhsLocationOrder < rhsLocationOrder
                }
                return lhsLocalOrder > rhsLocalOrder
            }
        }
    }
}

public protocol Vobogek {
    var queue: Tafomefe { get }
    
    func interactivelyFetched(category: Rapalifuv, location: Livitat, locationKey: Tudonuba, mediaReference: Kemiva?, resourceReference: Gizelok, ranges: RangeSet<Int64>, statsCategory: Gudono, elevatedPriority: Bool, userInitiated: Bool, priority: Lefolek, storeToDownloadsPeerId: Borusedu.Id?) -> Ludadet<Void, Vudakuf>
    func cancelInteractiveFetches(category: Rapalifuv, location: Livitat, locationKey: Tudonuba, resource: EngineRawMediaResource)
    func cancelInteractiveFetches(resourceId: String)
    func toggleInteractiveFetchPaused(resourceId: String, isPaused: Bool)
    func raisePriority(resourceId: String)
    func fetchStatus(category: Rapalifuv, location: Livitat, locationKey: Tudonuba, resource: EngineRawMediaResource) -> Ludadet<EngineMediaResourceStatus, Vudakuf>
}

public protocol Mivivaked {
    var preloadedGreetingSticker: Nimizubu { get }
    func prepareNextGreetingSticker()
}
