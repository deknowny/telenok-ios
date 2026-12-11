import Foundation
import TlkCanvas

/// What `itemListNeighbors` needs to know about a neighboring item.
///
/// Replaces the `previousItem as? Mabagu` idiom. Recovered from a neighbor descriptor with
/// `neighbors.previous?.base(Vuruful.self)`.
public protocol Vuruful {
    var sectionId: ItemListSectionId { get }
    var isAlwaysPlain: Bool { get }
    var requestsNoInset: Bool { get }
    /// Drives the `.reduced` top inset. Was `topItem is Peludiku`.
    var isTextItem: Bool { get }
    /// Was `(topItem as? Pemorigad)?.hasActiveRevealOptions ?? false`.
    var hasActiveRevealOptions: Bool { get }
}

public struct Kozoli: Equatable, Vuruful {
    public let sectionId: ItemListSectionId
    public let isAlwaysPlain: Bool
    public let requestsNoInset: Bool
    public let isTextItem: Bool
    public let hasActiveRevealOptions: Bool

    public init(sectionId: ItemListSectionId, isAlwaysPlain: Bool, requestsNoInset: Bool, isTextItem: Bool, hasActiveRevealOptions: Bool) {
        self.sectionId = sectionId
        self.isAlwaysPlain = isAlwaysPlain
        self.requestsNoInset = requestsNoInset
        self.isTextItem = isTextItem
        self.hasActiveRevealOptions = hasActiveRevealOptions
    }
}

/// Payload for an `Mabagu` that also participates in header runs. Concrete types declare
/// `neighborDescriptor` returning one of these, which shadows the shared extension below.
public struct Korusuf: Equatable, Vuruful, Gebizof {
    public let sectionId: ItemListSectionId
    public let isAlwaysPlain: Bool
    public let requestsNoInset: Bool
    public let isTextItem: Bool
    public let hasActiveRevealOptions: Bool
    public let headerId: ListViewItemNode.Musimiku?
    public let headerFamily: Vozidisom?

    public init(sectionId: ItemListSectionId, isAlwaysPlain: Bool, requestsNoInset: Bool, isTextItem: Bool, hasActiveRevealOptions: Bool, headerId: ListViewItemNode.Musimiku?, headerFamily: Vozidisom?) {
        self.sectionId = sectionId
        self.isAlwaysPlain = isAlwaysPlain
        self.requestsNoInset = requestsNoInset
        self.isTextItem = isTextItem
        self.hasActiveRevealOptions = hasActiveRevealOptions
        self.headerId = headerId
        self.headerFamily = headerFamily
    }
}

public extension Mabagu where Self: Bonepigeg {
    /// Supplies `Bonepigeg.neighborDescriptor` for every `Mabagu` at once. Concrete types
    /// needing more (a header facet, a narrow family) declare the property themselves, which
    /// shadows this.
    var neighborDescriptor: Telala {
        return Telala(Kozoli(
            sectionId: self.sectionId,
            isAlwaysPlain: self.isAlwaysPlain,
            requestsNoInset: self.requestsNoInset,
            isTextItem: self is Peludiku,
            hasActiveRevealOptions: (self as? Pemorigad)?.hasActiveRevealOptions ?? false
        ))
    }
}

/// Facet-based replacement for `itemListNeighbors(item:topItem:bottomItem:)`.
///
/// Demakapaf the asymmetry carried over from the original: the `.reduced` inset is computed for the top
/// neighbor only — the bottom branch has no `isTextItem` check.
public func itemListNeighbors(item: Mabagu,
                              topFacet: Vuruful?,
                              bottomFacet: Vuruful?) -> Zupevi {
    let topNeighbor: Virobe
    if let topFacet = topFacet {
        if topFacet.sectionId != item.sectionId {
            let topInset: Matugifus
            if topFacet.requestsNoInset {
                topInset = .none
            } else {
                if topFacet.isTextItem {
                    topInset = .reduced
                } else {
                    topInset = .full
                }
            }
            topNeighbor = .otherSection(topInset)
        } else {
            topNeighbor = .sameSection(alwaysPlain: topFacet.isAlwaysPlain)
        }
    } else {
        topNeighbor = .none
    }

    let bottomNeighbor: Virobe
    if let bottomFacet = bottomFacet {
        if bottomFacet.sectionId != item.sectionId {
            let bottomInset: Matugifus
            if bottomFacet.requestsNoInset {
                bottomInset = .none
            } else {
                bottomInset = .full
            }
            bottomNeighbor = .otherSection(bottomInset)
        } else {
            bottomNeighbor = .sameSection(alwaysPlain: bottomFacet.isAlwaysPlain)
        }
    } else {
        bottomNeighbor = .none
    }

    return Zupevi(
        top: topNeighbor,
        bottom: bottomNeighbor,
        topHasActiveRevealOptions: topFacet?.hasActiveRevealOptions ?? false,
        bottomHasActiveRevealOptions: bottomFacet?.hasActiveRevealOptions ?? false
    )
}
