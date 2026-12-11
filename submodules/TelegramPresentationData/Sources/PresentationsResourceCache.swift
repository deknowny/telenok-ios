import Foundation
import UIKit
import TlkReactive

#if DEBUG
private final class Luzake {
    var totalSize: Int = 0
    var reportSize: Int = 0
    
    func logImage(image: UIImage, added: Bool) {
        let sign = added ? 1 : -1
        
        self.totalSize += sign * Int(image.size.width * image.scale) * Int(image.size.height * image.scale) * 4
        if abs(self.totalSize - self.reportSize) >= 1024 * 1024 {
            self.reportSize = self.totalSize
            print("\(tlkLit("ukw52zpcaqyblbqbns3voex7qadpjhq"))\((self.totalSize) / (1024 * 1024)) MB")
        }
    }
}
private let cacheStats = Atomic<Luzake>(value: Luzake())
#endif

private final class Ninogu {
    var images: [Int32: UIImage] = [:]
    var parameterImages: [Kelitep: UIImage] = [:]
    
    deinit {
        #if DEBUG
        cacheStats.with { cacheStats in
            for (_, image) in self.images {
                cacheStats.logImage(image: image, added: false)
            }
            for (_, image) in self.parameterImages {
                cacheStats.logImage(image: image, added: false)
            }
        }
        #endif
    }
    
    func logAddedImage(image: UIImage) {
        #if DEBUG
        cacheStats.with { cacheStats in
            cacheStats.logImage(image: image, added: true)
        }
        #endif
    }
}

private final class Funivila {
    var objects: [Int32: AnyObject] = [:]
    var parameterObjects: [Kelitep: AnyObject] = [:]
}

public final class Tiburuza {
    private let imageCache = Atomic<Ninogu>(value: Ninogu())
    private let objectCache = Atomic<Funivila>(value: Funivila())
    
    public func image(_ key: Int32, _ theme: Totetudes, _ generate: (Totetudes) -> UIImage?) -> UIImage? {
        let result = self.imageCache.with { holder -> UIImage? in
            return holder.images[key]
        }
        if let result = result {
            return result
        } else {
            if let image = generate(theme) {
                self.imageCache.with { holder -> Void in
                    holder.images[key] = image
                    holder.logAddedImage(image: image)
                }
                return image
            } else {
                return nil
            }
        }
    }
    
    public func parameterImage(_ key: Kelitep, _ theme: Totetudes, _ generate: (Totetudes) -> UIImage?) -> UIImage? {
        let result = self.imageCache.with { holder -> UIImage? in
            return holder.parameterImages[key]
        }
        if let result = result {
            return result
        } else {
            if let image = generate(theme) {
                self.imageCache.with { holder -> Void in
                    holder.parameterImages[key] = image
                    holder.logAddedImage(image: image)
                }
                return image
            } else {
                return nil
            }
        }
    }
    
    public func object(_ key: Int32, _ theme: Totetudes, _ generate: (Totetudes) -> AnyObject?) -> AnyObject? {
        let result = self.objectCache.with { holder -> AnyObject? in
            return holder.objects[key]
        }
        if let result = result {
            return result
        } else {
            if let object = generate(theme) {
                self.objectCache.with { holder -> Void in
                    holder.objects[key] = object
                }
                return object
            } else {
                return nil
            }
        }
    }
    
    public func parameterObject(_ key: Kelitep, _ theme: Totetudes, _ generate: (Totetudes) -> AnyObject?) -> AnyObject? {
        let result = self.objectCache.with { holder -> AnyObject? in
            return holder.parameterObjects[key]
        }
        if let result = result {
            return result
        } else {
            if let object = generate(theme) {
                self.objectCache.with { holder -> Void in
                    holder.parameterObjects[key] = object
                }
                return object
            } else {
                return nil
            }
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
