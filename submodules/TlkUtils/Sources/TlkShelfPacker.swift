import Foundation

// Packs rectangles into a fixed sprite by shelves (Shelf Best Height Fit, mapbox shelf-pack 2.1.1); replaces the
// ShelfPack ObjC/C++ module (stage 1 of t-telenok-ios-objc-swift-1). MetalEngine allocates layer surfaces with it.
// Only what MetalEngine uses is here: add one item, remove it, is it empty. The choices are the C++ ones, in the
// same order, so the same requests land on the same rectangles: a freed bin of exactly the size, else the freed bin
// or shelf wasting least area (a freed bin wins whenever there is one that fits), else a new shelf below the others.
// The sprite never grows (the C++ autoResize was off).

public struct TlkShelfPackItem: Equatable {
    /// -1 when the item did not fit.
    public var itemId: Int32
    public var x: Int32
    public var y: Int32
    public var width: Int32
    public var height: Int32

    public init(itemId: Int32, x: Int32, y: Int32, width: Int32, height: Int32) {
        self.itemId = itemId
        self.x = x
        self.y = y
        self.width = width
        self.height = height
    }
}

private final class Bin {
    var id: Int32
    var w: Int32
    var h: Int32
    let maxw: Int32
    let maxh: Int32
    let x: Int32
    let y: Int32
    var refcount: Int32 = 0

    init(id: Int32, w: Int32, h: Int32, maxw: Int32, maxh: Int32, x: Int32, y: Int32) {
        self.id = id
        self.w = w
        self.h = h
        self.maxw = maxw
        self.maxh = maxh
        self.x = x
        self.y = y
    }
}

private final class Shelf {
    let y: Int32
    let h: Int32
    private var x: Int32 = 0
    private(set) var wfree: Int32

    init(y: Int32, w: Int32, h: Int32) {
        self.y = y
        self.h = h
        self.wfree = w
    }

    /// A bin as wide as asked and as tall as the shelf (its `h` is what was asked), or nil if it does not fit.
    func alloc(id: Int32, w: Int32, h: Int32) -> Bin? {
        if w > self.wfree || h > self.h {
            return nil
        }
        let x = self.x
        self.x &+= w
        self.wfree &-= w
        return Bin(id: id, w: w, h: h, maxw: w, maxh: self.h, x: x, y: self.y)
    }
}

public final class TlkShelfPacker {
    private let width: Int32
    private let height: Int32
    private var shelves: [Shelf] = []
    private var usedBins: [Int32: Bin] = [:]
    private var freeBins: [Bin] = []
    private var nextItemId: Int32 = 0
    private var count: Int = 0

    /// A non-positive size means 64, as in the C++.
    public init(width: Int32, height: Int32) {
        self.width = width > 0 ? width : 64
        self.height = height > 0 ? height : 64
    }

    public var isEmpty: Bool {
        return self.count == 0
    }

    public func addItem(width: Int32, height: Int32) -> TlkShelfPackItem {
        let itemId = self.nextItemId
        self.nextItemId &+= 1
        guard let bin = self.packOne(id: itemId, w: width, h: height) else {
            return TlkShelfPackItem(itemId: -1, x: 0, y: 0, width: 0, height: 0)
        }
        self.count += 1
        return TlkShelfPackItem(itemId: bin.id, x: bin.x, y: bin.y, width: bin.w, height: bin.h)
    }

    public func removeItem(_ itemId: Int32) {
        guard let bin = self.usedBins[itemId] else {
            return
        }
        self.unref(bin)
        self.count -= 1
    }

    private func packOne(id: Int32, w: Int32, h: Int32) -> Bin? {
        if let bin = self.usedBins[id] {
            self.ref(bin)
            return bin
        }

        var bestWaste = Int32.max
        var bestFreeBin: Bin?
        var bestShelf: Shelf?

        for freeBin in self.freeBins {
            if h == freeBin.maxh && w == freeBin.maxw {
                return self.allocFreeBin(freeBin, id: id, w: w, h: h)
            }
            if h > freeBin.maxh || w > freeBin.maxw {
                continue
            }
            let waste = (freeBin.maxw &* freeBin.maxh) &- (w &* h)
            if waste < bestWaste {
                bestWaste = waste
                bestFreeBin = freeBin
            }
        }

        var y: Int32 = 0
        for shelf in self.shelves {
            y &+= shelf.h
            if w > shelf.wfree {
                continue
            }
            if h == shelf.h {
                return self.allocShelf(shelf, id: id, w: w, h: h)
            }
            if h > shelf.h {
                continue
            }
            let waste = (shelf.h &- h) &* w
            if waste < bestWaste {
                bestWaste = waste
                bestShelf = shelf
            }
        }

        if let bestFreeBin {
            return self.allocFreeBin(bestFreeBin, id: id, w: w, h: h)
        }
        if let bestShelf {
            return self.allocShelf(bestShelf, id: id, w: w, h: h)
        }
        if h <= self.height &- y && w <= self.width {
            let shelf = Shelf(y: y, w: self.width, h: h)
            self.shelves.append(shelf)
            return self.allocShelf(shelf, id: id, w: w, h: h)
        }
        return nil
    }

    private func allocFreeBin(_ bin: Bin, id: Int32, w: Int32, h: Int32) -> Bin {
        self.freeBins.removeAll(where: { $0 === bin })
        bin.id = id
        bin.w = w
        bin.h = h
        bin.refcount = 0
        self.usedBins[id] = bin
        self.ref(bin)
        return bin
    }

    private func allocShelf(_ shelf: Shelf, id: Int32, w: Int32, h: Int32) -> Bin? {
        guard let bin = shelf.alloc(id: id, w: w, h: h) else {
            return nil
        }
        self.usedBins[id] = bin
        self.ref(bin)
        return bin
    }

    private func ref(_ bin: Bin) {
        bin.refcount += 1
    }

    private func unref(_ bin: Bin) {
        if bin.refcount == 0 {
            return
        }
        bin.refcount -= 1
        if bin.refcount == 0 {
            self.usedBins[bin.id] = nil
            self.freeBins.append(bin)
        }
    }
}
