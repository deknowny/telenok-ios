import Foundation
import CoreGraphics
import TLottieFFI

// A Lottie animation rendered by tlottie (Rust), called directly through its C API. Replaced by this Swift class,
// old: submodules/tlottie/TLottieAnimation.mm@42591cffda (the ObjC++ binding), same behaviour line for line.

public enum TLottieFitzModifier: Int32 {
    case none
    case type12
    case type3
    case type4
    case type5
    case type6
}

/// tlottie is single-threaded with no internal locks; an instance must be used from one queue at a time, as
/// Zinukevoz is used throughout the app.
///
/// No size, frame-rate or duration policy here: those limits are the app's and live in makeLottieInstance.
public final class TLottieAnimation {
    public let frameCount: Int32
    public let frameRate: Int32
    public let duration: Double
    public let dimensions: CGSize

    private let instance: OpaquePointer
    private var scratch: [UInt32] = []

    /// `colorReplacements` maps source colour to target colour, both 0xAARRGGBB (NSNumber or UInt32).
    public init?(data: Data, fitzModifier: TLottieFitzModifier, colorReplacements: [AnyHashable: Any]?) {
        let modifier: UInt32
        switch fitzModifier {
        case .none:
            modifier = UInt32(TLOTTIE_FITZ_NONE.rawValue)
        case .type12:
            modifier = UInt32(TLOTTIE_FITZ_TYPE_12.rawValue)
        case .type3:
            modifier = UInt32(TLOTTIE_FITZ_TYPE_3.rawValue)
        case .type4:
            modifier = UInt32(TLOTTIE_FITZ_TYPE_4.rawValue)
        case .type5:
            modifier = UInt32(TLOTTIE_FITZ_TYPE_5.rawValue)
        case .type6:
            modifier = UInt32(TLOTTIE_FITZ_TYPE_6.rawValue)
        }

        var replacements: [TLottieColorReplacement] = []
        if let colorReplacements {
            for (key, value) in colorReplacements {
                guard let source = TLottieAnimation.color(key.base), let target = TLottieAnimation.color(value) else {
                    continue
                }
                replacements.append(TLottieColorReplacement(source_color: source, target_color: target))
            }
        }

        // TLOTTIE_CHANNEL_BGRA gives 0xAARRGGBB words, which is what DrawingContext's premultiplied-first
        // little-endian bitmap info describes. The default, RGBA, would swap red and blue everywhere and fail
        // in no other way.
        let channelOrder = UInt32(TLOTTIE_CHANNEL_BGRA.rawValue)
        let created: OpaquePointer? = data.withUnsafeBytes { (bytes: UnsafeRawBufferPointer) -> OpaquePointer? in
            let json = bytes.bindMemory(to: UInt8.self).baseAddress
            return replacements.withUnsafeBufferPointer { items -> OpaquePointer? in
                return tlottie_new_with_options(
                    json,
                    bytes.count,
                    modifier,
                    nil,
                    0,
                    items.isEmpty ? nil : items.baseAddress,
                    items.count,
                    channelOrder
                )
            }
        }
        guard let created else {
            return nil
        }
        self.instance = created

        let frameCount = Int32(truncatingIfNeeded: tlottie_frame_count(created))
        self.frameCount = max(1, frameCount)

        let rawFrameRate = tlottie_frame_rate(created)
        self.frameRate = max(1, Int32(TLottieAnimation.clampedInt32(rawFrameRate)))

        self.duration = rawFrameRate > 0.0 ? Double(frameCount) / Double(rawFrameRate) : 0.0

        let width = Int32(truncatingIfNeeded: tlottie_width(created))
        let height = Int32(truncatingIfNeeded: tlottie_height(created))
        self.dimensions = CGSize(width: CGFloat(max(1, width)), height: CGFloat(max(1, height)))
    }

    deinit {
        tlottie_drop(self.instance)
    }

    /// The ObjC binding read `unsignedIntValue` of each NSNumber.
    private static func color(_ value: Any) -> UInt32? {
        if let value = value as? UInt32 {
            return value
        }
        if let value = value as? NSNumber {
            return value.uint32Value
        }
        return nil
    }

    /// C's `(int32_t)float` for the values tlottie reports (finite, in range); out-of-range values clamp
    /// instead of trapping.
    private static func clampedInt32(_ value: Float) -> Int32 {
        if !value.isFinite {
            return 0
        }
        if value >= Float(Int32.max) {
            return Int32.max
        }
        if value <= Float(Int32.min) {
            return Int32.min
        }
        return Int32(value)
    }

    /// Writes premultiplied 0xAARRGGBB words, i.e. B,G,R,A bytes on little-endian — the layout
    /// DrawingContext's transparentBitmapInfo describes.
    public func renderFrame(with index: Int32, into buffer: UnsafeMutablePointer<UInt8>, width: Int32, height: Int32, bytesPerRow: Int32) {
        if width <= 0 || height <= 0 {
            return
        }
        let pixelCount = Int(width) * Int(height)
        let packedBytesPerRow = Int(width) * 4

        if Int(bytesPerRow) == packedBytesPerRow {
            // The destination is tightly packed: tlottie writes straight into it.
            buffer.withMemoryRebound(to: UInt32.self, capacity: pixelCount) { pixels in
                _ = tlottie_render(self.instance, Float(index), UInt32(width), UInt32(height), pixels, pixelCount, 1)
            }
            return
        }

        // tlottie has no stride parameter, while every call site passes a 32- or 64-byte-aligned bytesPerRow
        // from DeviceGraphicsContextSettings. Render packed, then place the rows.
        if self.scratch.count < pixelCount {
            self.scratch = [UInt32](repeating: 0, count: pixelCount)
        }
        self.scratch.withUnsafeMutableBufferPointer { scratch in
            guard let base = scratch.baseAddress else {
                return
            }
            _ = tlottie_render(self.instance, Float(index), UInt32(width), UInt32(height), base, pixelCount, 1)
            let source = UnsafeRawPointer(base)
            for y in 0 ..< Int(height) {
                memcpy(buffer + y * Int(bytesPerRow), source + y * packedBytesPerRow, packedBytesPerRow)
            }
        }
    }
}
