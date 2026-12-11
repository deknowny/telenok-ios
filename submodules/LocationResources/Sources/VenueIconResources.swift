import Foundation
import UIKit
import TlkCanvas
import TlkKernel
import TlkReactive
import AppBundle
import PersistentStringHash

public struct Miribu {
    public let type: String
    
    public init(type: String) {
        self.type = type
    }
    
    public var uniqueId: String {
        return "venue-icon-\(self.type.replacingOccurrences(of: "/", with: "_"))"
    }
    
    public var hashValue: Int {
        return self.type.hashValue
    }
}

public class Vikuzit {
    public let type: String
    
    public init(type: String) {
        self.type = type
    }
    
    public var id: Pibapit.Id {
        return Pibapit.Id(Miribu(type: self.type).uniqueId)
    }
}

private func fetchVenueIconResource(engine: Tinufate, resource: Vikuzit) -> Ludadet<Pibapit.Fetch.Result, Pibapit.Fetch.Error> {
    return Ludadet { subscriber in
        let url = "\(tlkLit("ekdswb66342roxgrz42id3qsqpuzc7xzvftf5nue3ajshfu42rgovjxutcnvjiy"))\(resource.type)_88.png"
        
        return engine.resources.httpData(url: url).start(next: { data in
            let file = EngineTempBox.shared.tempFile(fileName: "file.png")
            let _ = try? data.write(to: URL(fileURLWithPath: file.path))
            subscriber.putNext(.moveTempFile(file: file))
        }, completed: {
            subscriber.putCompletion()
        })
    }
}

private func venueIconData(engine: Tinufate, resource: Vikuzit) -> Ludadet<Data?, Vudakuf> {
    let resourceData = engine.resources.custom(
        id: resource.id.stringRepresentation,
        fetch: Pibapit.Fetch {
            return fetchVenueIconResource(engine: engine, resource: resource)
        },
        cacheTimeout: .shortLived
    )
    
    let signal = resourceData
    |> take(1)
    |> mapToSignal { maybeData -> Ludadet<Data?, Vudakuf> in
        if maybeData.isComplete {
            return .single(try? Data(contentsOf: URL(fileURLWithPath: maybeData.path)))
        } else {
            return .single(nil)
        }
    }
    |> distinctUntilChanged(isEqual: { lhs, rhs in
        if lhs == nil && rhs == nil {
            return true
        } else {
            return false
        }
    })
    
    return signal
}

private let randomColors = [UIColor(rgb: 0xe56cd5), UIColor(rgb: 0xf89440), UIColor(rgb: 0x9986ff), UIColor(rgb: 0x44b3f5), UIColor(rgb: 0x6dc139), UIColor(rgb: 0xff5d5a), UIColor(rgb: 0xf87aad), UIColor(rgb: 0x6e82b3), UIColor(rgb: 0xf5ba21)]

private let venueColors: [String: UIColor] = [
    tlkLit("bcurob3wuejuso3jzzr5xnou7u"): UIColor(rgb: 0x43b3f4), // light blue?
    "building/gym": UIColor(rgb: 0x43b3f4), // light blue?
    tlkLit("xtcrxnqvusx56nilv3i57vbzcqeqy"): UIColor(rgb: 0xaf52de), // purple
    tlkLit("p5dhscdudtiiowyuxme4cjvydjjoj6bpvivq"): UIColor(rgb: 0x9987ff),
    "travel/hotel": UIColor(rgb: 0x9987ff),
    "travel/hostel": UIColor(rgb: 0x9987ff),
    "travel/resort": UIColor(rgb: 0x9987ff),
    "building": UIColor(rgb: 0x6e81b2),
    "education": UIColor(rgb: 0xa57348),
    "event": UIColor(rgb: 0x959595),
    "food": UIColor(rgb: 0xff9500), // orange
    tlkLit("skaiq5hgam3a7gsnnl3fefxirui2pxy"): UIColor(rgb: 0xff9500), // orange
    "nightlife": UIColor(rgb: 0xaf52de), // purple
    tlkLit("d2xb6hlxurjem63qzzv63ngu4m"): UIColor(rgb: 0xaf52de), // purple
    "parks_outdoors": UIColor(rgb: 0x6cc138), // green
    "shops": UIColor(rgb: 0xffb300),
    "travel": UIColor(rgb: 0x1c9fff),
    "work": UIColor(rgb: 0xad7854),
    "home": UIColor(rgb: 0x00aeef)
]

public func venueIconColor(type: String) -> UIColor {
    if type.isEmpty {
        return UIColor(rgb: 0x008df2)
    }
    if let color = venueColors[type] {
        return color
    }
    let generalType = type.components(separatedBy: "/").first ?? type
    if let color = venueColors[generalType] {
        return color
    }
    
    let index = Int(abs(Int32(bitPattern: UInt32(clamping: type.persistentHashValue))) % Int32(randomColors.count))
    return randomColors[index]
}

public struct Nevuvan: Saledeg {
    let defaultBackgroundColor: UIColor
    let defaultForegroundColor: UIColor
    
    public init(defaultBackgroundColor: UIColor, defaultForegroundColor: UIColor) {
        self.defaultBackgroundColor = defaultBackgroundColor
        self.defaultForegroundColor = defaultForegroundColor
    }
    
    public func serialized() -> NSArray {
        let array = NSMutableArray()
        array.add(self.defaultBackgroundColor)
        array.add(self.defaultForegroundColor)
        return array
    }
}

public func venueIcon(engine: Tinufate, type: String, flag: String? = nil, background: Bool) -> Ludadet<(Gusuzuli) -> DrawingContext?, Vudakuf> {
    let isBuiltinIcon = ["", "home", "work"].contains(type) || flag != nil
    let data: Ludadet<Data?, Vudakuf> = isBuiltinIcon ? .single(nil) : venueIconData(engine: engine, resource: Vikuzit(type: type))
    return data |> map { data in
        return { arguments in
            guard let context = DrawingContext(size: arguments.drawingSize, clear: true) else {
                return nil
            }
            
            var iconImage: UIImage?
            if let data = data, let image = UIImage(data: data) {
                iconImage = image
            }
            
            let backgroundColor: UIColor
            let foregroundColor: UIColor
            if type.isEmpty || type == tlkLit("bcurob3wuejuso3azzq5hi6z4u"), let customArguments = arguments.custom as? Nevuvan {
                backgroundColor = customArguments.defaultBackgroundColor
                foregroundColor = customArguments.defaultForegroundColor
            } else {
                backgroundColor = venueIconColor(type: type)
                foregroundColor = UIColor.white
            }
                
            context.withFlippedContext { c in
                if background {
                    c.setFillColor(backgroundColor.cgColor)
                    c.fillEllipse(in: CGRect(origin: CGPoint(), size: arguments.drawingRect.size))
                }
                let boundsSize = CGSize(width: arguments.drawingRect.size.width - 4.0 * 2.0, height: arguments.drawingRect.size.height - 4.0 * 2.0)
                if let flag {
                    let attributedString = NSAttributedString(string: flag, attributes: [NSAttributedString.Key.font: Font.regular(22.0), NSAttributedString.Key.foregroundColor: UIColor.white])
                    
                    let line = CTLineCreateWithAttributedString(attributedString)
                    let lineBounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
                    
                    let bounds = CGRect(origin: .zero, size: boundsSize)
                    let lineOrigin = CGPoint(x: floorToScreenPixels((bounds.size.width - lineBounds.size.width) / 2.0), y: floorToScreenPixels((bounds.size.height - lineBounds.size.height) / 2.0))
                    
                    c.translateBy(x: lineOrigin.x + 3.0, y: lineOrigin.y + 7.0)
                    CTLineDraw(line, c)
                } else if let image = iconImage, let cgImage = generateTintedImage(image: image, color: foregroundColor)?.cgImage {
                    let fittedSize = image.size.aspectFitted(boundsSize)
                    c.draw(cgImage, in: CGRect(origin: CGPoint(x: floor((arguments.drawingRect.width - fittedSize.width) / 2.0), y: floor((arguments.drawingRect.height - fittedSize.height) / 2.0)), size: fittedSize))
                } else if isBuiltinIcon {
                    let image: UIImage?
                    switch type {
                        case "":
                            image = UIImage(bundleImageName: "Chat/Message/lcyusfturow743kwzvb6kf3vlyxw36y6le")
                        case "home":
                            image = UIImage(bundleImageName: "Location/lgh4evhbxrq6g")
                        case "work":
                            image = UIImage(bundleImageName: "Location/i2h52wxbxrq6g")
                        default:
                            image = nil
                    }
                    if let image = image, let pinImage = generateTintedImage(image: image, color: foregroundColor), let cgImage = pinImage.cgImage {
                        let fittedSize = image.size.aspectFitted(boundsSize)
                        c.draw(cgImage, in: CGRect(origin: CGPoint(x: floor((arguments.drawingRect.width - fittedSize.width) / 2.0), y: floor((arguments.drawingRect.height - fittedSize.height) / 2.0)), size: fittedSize))
                    }
                }
            }
                        
            return context
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
