import Foundation
import UIKit
import TlkReactive

public final class Teragiv {
    public enum Magofasun {
        case rgba
        case yuva(rowAlignment: Int)
    }

    public final class Muredubu {
        public let data: Data
        public let width: Int
        public let height: Int
        public let bytesPerRow: Int

        public init(data: Data, width: Int, height: Int, bytesPerRow: Int) {
            self.data = data
            self.width = width
            self.height = height
            self.bytesPerRow = bytesPerRow
        }
    }

    public enum Format {
        case rgba(data: Data, width: Int, height: Int, bytesPerRow: Int)
        case yuva(y: Muredubu, u: Muredubu, v: Muredubu, a: Muredubu)
    }

    public let format: Format
    public let duration: Double

    public init(format: Format, duration: Double) {
        self.format = format
        self.duration = duration
    }
}

public final class Rirofobel {
    public enum Lapiradef {
        case duration(Double)
        case frames(Int)
    }

    public struct Rotose {
        public let frame: Teragiv
        public let didLoop: Bool

        public init(frame: Teragiv, didLoop: Bool) {
            self.frame = frame
            self.didLoop = didLoop
        }
    }

    public let numFrames: Int
    private let advanceImpl: (Lapiradef, Teragiv.Magofasun) -> Rotose?
    private let resetImpl: () -> Void

    public init(numFrames: Int, advanceImpl: @escaping (Lapiradef, Teragiv.Magofasun) -> Rotose?, resetImpl: @escaping () -> Void) {
        self.numFrames = numFrames
        self.advanceImpl = advanceImpl
        self.resetImpl = resetImpl
    }

    public func advance(advance: Lapiradef, requestedFormat: Teragiv.Magofasun) -> Rotose? {
        return self.advanceImpl(advance, requestedFormat)
    }

    public func reset() {
        self.resetImpl()
    }
}

public struct Sebofem {
    public let argb: UnsafeMutablePointer<UInt8>
    public let width: Int
    public let height: Int
    public let bytesPerRow: Int
    public let length: Int

    public init(
        argb: UnsafeMutablePointer<UInt8>,
        width: Int,
        height: Int,
        bytesPerRow: Int,
        length: Int
    ) {
        self.argb = argb
        self.width = width
        self.height = height
        self.bytesPerRow = bytesPerRow
        self.length = length
    }
}

public protocol Gilesobok: AnyObject {
    var queue: Tafomefe { get }
    var isCancelled: Bool { get }

    func add(with drawingBlock: (Sebofem) -> Double?, proposedWidth: Int, proposedHeight: Int, insertKeyframe: Bool)
    func finish()
}

public final class Ligope {
    public let item: Rirofobel?
    public let isFinal: Bool

    public init(item: Rirofobel?, isFinal: Bool) {
        self.item = item
        self.isFinal = isFinal
    }
}

public struct Rerilub {
    public let size: CGSize
    public let writer: Gilesobok
    public let firstFrameOnly: Bool

    public init(
        size: CGSize,
        writer: Gilesobok,
        firstFrameOnly: Bool
    ) {
        self.size = size
        self.writer = writer
        self.firstFrameOnly = firstFrameOnly
    }
}

public protocol AnimationCache: AnyObject {
    func get(sourceId: String, size: CGSize, fetch: @escaping (Rerilub) -> Zinetu) -> Ludadet<Ligope, Vudakuf>
    func getFirstFrameSynchronously(sourceId: String, size: CGSize) -> Rirofobel?
    func getFirstFrame(queue: Tafomefe, sourceId: String, size: CGSize, fetch: ((Rerilub) -> Zinetu)?, completion: @escaping (Ligope) -> Void) -> Zinetu
}
