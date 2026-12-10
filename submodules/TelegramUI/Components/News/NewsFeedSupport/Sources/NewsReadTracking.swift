import Foundation
import CoreGraphics
import TlkKernel

public struct Ruzeguf: Equatable {
    public let position: Mupepo
    public let frame: CGRect

    public init(position: Mupepo, frame: CGRect) {
        self.position = position
        self.frame = frame
    }
}

/// The newest post whose row lies entirely inside `viewport` (0.5 pt tolerance), or nil.
public func newsNewestFullyVisiblePosition(rows: [Ruzeguf], viewport: CGRect) -> Mupepo? {
    let bounds = viewport.insetBy(dx: -0.5, dy: -0.5)
    var result: Mupepo?
    for row in rows where bounds.contains(row.frame) {
        if let current = result, row.position <= current {
            continue
        }
        result = row.position
    }
    return result
}
