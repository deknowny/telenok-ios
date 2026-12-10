import Foundation
import CoreGraphics

/// A gap above or below an element of the column: it grows with the free height in proportion to `share`, up to
/// `cap`. A zero `cap` means no gap.
public struct TlkEntryGap: Equatable, Sendable {
    public var share: CGFloat
    public var cap: CGFloat

    public init(share: CGFloat, cap: CGFloat) {
        self.share = share
        self.cap = cap
    }

    public static let none = TlkEntryGap(share: 0.0, cap: 0.0)

    /// A gap of exactly `value` points when there is room for it.
    public static func fixed(_ value: CGFloat) -> TlkEntryGap {
        return TlkEntryGap(share: value, cap: value)
    }
}

/// One element of the sign-in column: its size and the gaps around it.
public struct TlkEntryPiece<Key: Hashable & Sendable>: Sendable {
    public var key: Key
    public var size: CGSize
    public var above: TlkEntryGap
    public var below: TlkEntryGap

    public init(key: Key, size: CGSize, above: TlkEntryGap, below: TlkEntryGap = .none) {
        self.key = key
        self.size = size
        self.above = above
        self.below = below
    }
}

/// The sign-in screens' column: elements stacked top to bottom, each centred across the band, the gaps shared out
/// of the free height (each up to its cap) and the whole stack centred in the area. The same arithmetic the screens
/// have always used, so the new screens put every element on the same point.
public enum TlkEntryColumn {
    /// Whether the elements fit `height` with every gap at half its share (or cap, if smaller).
    public static func fits<Key>(height: CGFloat, pieces: [TlkEntryPiece<Key>]) -> Bool {
        var minimumHeight: CGFloat = 0.0
        for piece in pieces {
            minimumHeight += piece.size.height
            minimumHeight += min(piece.above.share, piece.above.cap) * 0.5
            minimumHeight += min(piece.below.share, piece.below.cap) * 0.5
        }
        return minimumHeight <= height
    }

    /// The frame of every element in `area`.
    public static func place<Key>(area: CGRect, pieces: [TlkEntryPiece<Key>]) -> [Key: CGRect] {
        var fixedHeight: CGFloat = 0.0
        var totalShare: CGFloat = 0.0
        for piece in pieces {
            fixedHeight += piece.size.height
            totalShare += piece.above.share
            totalShare += piece.below.share
        }

        var above: [CGFloat?] = Array(repeating: nil, count: pieces.count)
        var below: [CGFloat?] = Array(repeating: nil, count: pieces.count)

        var remaining = max(0.0, area.size.height - fixedHeight)

        for pass in 0 ..< 3 {
            if pass == 0 || pass == 2 {
                for index in 0 ..< pieces.count {
                    let piece = pieces[index]
                    if above[index] == nil {
                        above[index] = piece.above.cap.isZero ? 0.0 : floor(piece.above.share * remaining / totalShare)
                    }
                    if below[index] == nil {
                        below[index] = piece.below.cap.isZero ? 0.0 : floor(piece.below.share * remaining / totalShare)
                    }
                }
            } else {
                var overflows = false
                for index in 0 ..< pieces.count {
                    let piece = pieces[index]
                    if !piece.above.cap.isZero, let value = above[index], value > piece.above.cap {
                        overflows = true
                    }
                    if !piece.below.cap.isZero, let value = below[index], value > piece.below.cap {
                        overflows = true
                    }
                }
                if overflows {
                    // Gaps past their cap are pinned to it; the others are shared out again from what is left.
                    for index in 0 ..< pieces.count {
                        let piece = pieces[index]
                        if !piece.above.cap.isZero {
                            if let value = above[index], value > piece.above.cap {
                                above[index] = piece.above.cap
                            } else {
                                above[index] = nil
                            }
                        }
                        if !piece.below.cap.isZero {
                            if let value = below[index], value > piece.below.cap {
                                below[index] = piece.below.cap
                            } else {
                                below[index] = nil
                            }
                        }
                    }

                    fixedHeight = 0.0
                    totalShare = 0.0
                    for index in 0 ..< pieces.count {
                        let piece = pieces[index]
                        fixedHeight += piece.size.height
                        if let value = above[index] {
                            fixedHeight += value
                        } else if !piece.above.cap.isZero {
                            totalShare += piece.above.share
                        }
                        if let value = below[index] {
                            fixedHeight += value
                        } else if !piece.below.cap.isZero {
                            totalShare += piece.below.share
                        }
                    }
                    remaining = max(0.0, area.size.height - fixedHeight)
                }
            }
        }

        var totalHeight: CGFloat = 0.0
        for index in 0 ..< pieces.count {
            totalHeight += (above[index] ?? 0.0) + (below[index] ?? 0.0) + pieces[index].size.height
        }

        var frames: [Key: CGRect] = [:]
        var y = area.minY + floor((area.size.height - totalHeight) / 2.0)
        for index in 0 ..< pieces.count {
            let piece = pieces[index]
            y += above[index] ?? 0.0
            frames[piece.key] = CGRect(origin: CGPoint(x: area.minX + floor((area.size.width - piece.size.width) / 2.0), y: y), size: piece.size)
            y += piece.size.height
            y += below[index] ?? 0.0
        }
        return frames
    }
}
