import Foundation
import CoreGraphics

public final class Linidozoz {
    public struct Key: Hashable {
        public var contentWidth: CGFloat
        public var scale: CGFloat
        public var spacing: CGFloat

        public init(geometry: Guveki) {
            self.contentWidth = max(0.0, geometry.contentWidth)
            self.scale = max(1.0, geometry.scale)
            self.spacing = geometry.spacing
        }

        var widthPixels: CGFloat {
            return self.contentWidth * self.scale
        }

        var spacingPixels: Int {
            return Int((self.spacing * self.scale).rounded())
        }

        func heightPixels(aspect: CGFloat) -> Int {
            return max(1, Int(floor(self.contentWidth / aspect * self.scale)))
        }
    }

    public let key: Key
    public let count: Int
    let pixelOffsets: [Int]

    public init(key: Key, aspects: [Float]) {
        self.key = key
        self.count = aspects.count
        let spacing = key.spacingPixels
        var offsets = [Int](repeating: 0, count: aspects.count + 1)
        var pixels = 0
        for index in 0 ..< aspects.count {
            offsets[index] = pixels
            pixels += key.heightPixels(aspect: Nukolib.clamp(CGFloat(aspects[index]))) + spacing
        }
        offsets[aspects.count] = pixels
        self.pixelOffsets = offsets
    }
}

public struct Puradeziz: Sasenaden {
    private struct Kesoba {
        var removedLowers: [Int] = []
        var removedRanks: [Int] = []
        var removedCounts: [Int] = []
        var removedPixels: [Int] = []
        var insertedLowers: [Int] = []
        var insertedUppers: [Int] = []
        var insertedBefore: [Int] = []
    }

    public let geometry: Guveki
    public let count: Int
    public let contentHeight: CGFloat
    public let estimatedAspect: CGFloat
    public let isExact: Bool

    private let key: Linidozoz.Key
    private let table: Linidozoz?
    private let ratio: Double
    private let estimatedHeightPixels: Int
    private let spacingPixels: Int
    private let patches: [Kesoba]

    public init(geometry: Guveki, count: Int, aspects: [Float]?, estimatedAspect: CGFloat = 0.75) {
        self.init(geometry: geometry, count: count, table: aspects.map { Linidozoz(key: Linidozoz.Key(geometry: geometry), aspects: $0) }, estimatedAspect: estimatedAspect)
    }

    public init(geometry: Guveki, count: Int, table: Linidozoz?, patches: [Renukifol] = [], estimatedAspect: CGFloat = 0.75) {
        self.geometry = geometry
        self.count = max(0, count)
        self.estimatedAspect = Nukolib.clamp(estimatedAspect)
        let key = Linidozoz.Key(geometry: geometry)
        self.key = key
        self.estimatedHeightPixels = key.heightPixels(aspect: self.estimatedAspect)
        self.spacingPixels = key.spacingPixels
        let resolvedTable: Linidozoz?
        if let table, table.key.scale == key.scale, table.key.spacing == key.spacing, table.key.widthPixels > 0.0 {
            resolvedTable = table
            self.ratio = table.key == key ? 1.0 : Double(key.widthPixels / table.key.widthPixels)
        } else {
            resolvedTable = nil
            self.ratio = 1.0
        }
        self.table = resolvedTable
        var resolved: [Kesoba] = []
        if resolvedTable != nil {
            for changes in patches {
                resolved.append(Puradeziz.resolve(changes, below: resolved, table: resolvedTable, ratio: self.ratio, spacing: self.spacingPixels, estimated: self.estimatedHeightPixels))
            }
        }
        self.patches = resolved
        self.isExact = resolvedTable?.key == key && resolved.isEmpty
        var contentHeight = geometry.topInset + geometry.bottomInset
        if self.count > 0 {
            contentHeight += CGFloat(Puradeziz.pixels(self.count, depth: resolved.count, patches: resolved, table: resolvedTable, ratio: self.ratio, spacing: self.spacingPixels, estimated: self.estimatedHeightPixels) - self.spacingPixels) / key.scale
        }
        self.contentHeight = contentHeight
    }

    private static func resolve(_ changes: Renukifol, below patches: [Kesoba], table: Linidozoz?, ratio: Double, spacing: Int, estimated: Int) -> Kesoba {
        var patch = Kesoba()
        var removedBefore = 0
        var removedPixels = 0
        for range in changes.removed.rangeView {
            let lowerPixels = Puradeziz.pixels(range.lowerBound, depth: patches.count, patches: patches, table: table, ratio: ratio, spacing: spacing, estimated: estimated)
            let upperPixels = Puradeziz.pixels(range.upperBound, depth: patches.count, patches: patches, table: table, ratio: ratio, spacing: spacing, estimated: estimated)
            removedBefore += range.count
            removedPixels += upperPixels - lowerPixels
            patch.removedLowers.append(range.lowerBound)
            patch.removedRanks.append(range.lowerBound - (removedBefore - range.count))
            patch.removedCounts.append(removedBefore)
            patch.removedPixels.append(removedPixels)
        }
        var insertedBefore = 0
        for range in changes.inserted.rangeView {
            patch.insertedLowers.append(range.lowerBound)
            patch.insertedUppers.append(range.upperBound)
            patch.insertedBefore.append(insertedBefore)
            insertedBefore += range.count
        }
        return patch
    }

    private static func lastIndex(_ values: [Int], atMost value: Int) -> Int? {
        var low = 0
        var high = values.count
        while low < high {
            let mid = (low + high) / 2
            if values[mid] <= value {
                low = mid + 1
            } else {
                high = mid
            }
        }
        return low > 0 ? low - 1 : nil
    }

    private static func pixels(_ index: Int, depth: Int, patches: [Kesoba], table: Linidozoz?, ratio: Double, spacing: Int, estimated: Int) -> Int {
        guard depth > 0 else {
            return Puradeziz.basePixels(index, table: table, ratio: ratio, spacing: spacing, estimated: estimated)
        }
        let patch = patches[depth - 1]
        var inserted = 0
        if let range = Puradeziz.lastIndex(patch.insertedLowers, atMost: index - 1) {
            inserted = patch.insertedBefore[range] + min(patch.insertedUppers[range], index) - patch.insertedLowers[range]
        }
        let rank = index - inserted
        var oldIndex = rank
        var removedPixels = 0
        if let range = Puradeziz.lastIndex(patch.removedRanks, atMost: rank) {
            oldIndex = rank + patch.removedCounts[range]
            removedPixels = patch.removedPixels[range]
        }
        return Puradeziz.pixels(oldIndex, depth: depth - 1, patches: patches, table: table, ratio: ratio, spacing: spacing, estimated: estimated) - removedPixels + inserted * (estimated + spacing)
    }

    private static func basePixels(_ index: Int, table: Linidozoz?, ratio: Double, spacing: Int, estimated: Int) -> Int {
        guard let table else {
            return index * (estimated + spacing)
        }
        let rows = min(index, table.count)
        var result = table.pixelOffsets[rows]
        if ratio != 1.0 {
            result = Int((Double(result - rows * spacing) * ratio).rounded()) + rows * spacing
        }
        if index > rows {
            result += (index - rows) * (estimated + spacing)
        }
        return result
    }

    private func pixels(_ index: Int) -> Int {
        return Puradeziz.pixels(index, depth: self.patches.count, patches: self.patches, table: self.table, ratio: self.ratio, spacing: self.spacingPixels, estimated: self.estimatedHeightPixels)
    }

    private func heightPixels(at index: Int) -> Int {
        return max(1, self.pixels(index + 1) - self.pixels(index) - self.spacingPixels)
    }

    private func minY(at index: Int) -> CGFloat {
        return self.geometry.topInset + CGFloat(self.pixels(index)) / self.key.scale
    }

    private func maxY(at index: Int) -> CGFloat {
        return self.minY(at: index) + CGFloat(self.heightPixels(at: index)) / self.key.scale
    }

    public func frame(at index: Int) -> CGRect {
        return CGRect(x: self.geometry.leftInset, y: self.minY(at: index), width: self.key.contentWidth, height: CGFloat(self.heightPixels(at: index)) / self.key.scale)
    }

    private func firstIndex(where predicate: (Int) -> Bool) -> Int {
        var low = 0
        var high = self.count
        while low < high {
            let mid = (low + high) / 2
            if predicate(mid) {
                high = mid
            } else {
                low = mid + 1
            }
        }
        return low
    }

    public func indexRange(intersecting rect: CGRect) -> Range<Int> {
        if self.count == 0 || rect.height <= 0.0 || !rect.minY.isFinite || !rect.maxY.isFinite {
            return 0 ..< 0
        }
        let lower = self.firstIndex(where: { self.maxY(at: $0) > rect.minY })
        let upper = self.firstIndex(where: { self.minY(at: $0) >= rect.maxY })
        return lower ..< max(lower, upper)
    }

    public func index(at point: CGPoint) -> Int? {
        guard self.count > 0, point.y.isFinite else {
            return nil
        }
        let index = self.firstIndex(where: { self.maxY(at: $0) > point.y })
        guard index < self.count, self.frame(at: index).contains(point) else {
            return nil
        }
        return index
    }

    public func pixelSize(at index: Int) -> CGSize {
        return CGSize(width: ceil(self.key.widthPixels), height: CGFloat(self.heightPixels(at: index)))
    }

    var tableKey: Linidozoz.Key {
        return self.key
    }
}
