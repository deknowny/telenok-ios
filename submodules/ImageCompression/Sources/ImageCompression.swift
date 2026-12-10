import Foundation
import AVFoundation
import UIKit
import TlkJpeg

public func scaleImageToPixelSize(image: UIImage, size: CGSize) -> UIImage? {
    UIGraphicsBeginImageContextWithOptions(size, true, 1.0)
    image.draw(in: CGRect(origin: CGPoint(), size: size), blendMode: .copy, alpha: 1.0)
    let result = UIGraphicsGetImageFromCurrentImageContext()
    UIGraphicsEndImageContext()
    
    return result
}

/// Offsets of the scans after the first one in a progressive JPEG (each at an SOS marker, FF DA), as the stock
/// extractJPEGDataScans (MozjpegBinding.mm@telenok-main): the search starts 2 bytes after the previous marker.
public func extractImageExtraScans(_ data: Data) -> [Int] {
    var result: [Int] = []
    let bytes = [UInt8](data)
    var offset = 0
    while offset < bytes.count {
        var found = false
        var i = offset + 2
        while i < bytes.count - 1 {
            if bytes[i] == 0xff && bytes[i + 1] == 0xda {
                if offset != 0 {
                    result.append(i)
                }
                offset = i
                found = true
            }
            i += 1
        }
        if !found {
            break
        }
    }
    return result
}

/// The image drawn at `width` x `height` and packed as 3 bytes per pixel, rows padded to 32 bytes.
private func packedRGB(_ image: UIImage, width: Int, height: Int) -> (bytes: [UInt8], bytesPerRow: Int)? {
    guard width > 0, height > 0, let cgImage = image.cgImage else {
        return nil
    }
    let sourceBytesPerRow = ((4 * width) + 31) & (~31)
    var source = [UInt8](repeating: 0, count: sourceBytesPerRow * height)
    let drawn = source.withUnsafeMutableBytes { memory -> Bool in
        let bitmapInfo = CGImageAlphaInfo.noneSkipFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        guard let context = CGContext(data: memory.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: sourceBytesPerRow, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: bitmapInfo) else {
            return false
        }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        return true
    }
    if !drawn {
        return nil
    }
    let bytesPerRow = ((3 * width) + 31) & (~31)
    var result = [UInt8](repeating: 0, count: bytesPerRow * height)
    for y in 0 ..< height {
        for x in 0 ..< width {
            // Memory order of the little-endian skip-first 32-bit pixel: B, G, R, skipped.
            let from = y * sourceBytesPerRow + x * 4
            let to = y * bytesPerRow + x * 3
            result[to] = source[from + 2]
            result[to + 1] = source[from + 1]
            result[to + 2] = source[from]
        }
    }
    return (result, bytesPerRow)
}

public func compressImageToJPEG(_ image: UIImage, quality: Float, tempFilePath: String) -> Data? {
    let width = Int(image.size.width * image.scale)
    let height = Int(image.size.height * image.scale)
    if let packed = packedRGB(image, width: width, height: height) {
        let encoded = packed.bytes.withUnsafeBytes { rgb in
            TlkJpeg.encodePhoto(rgb: rgb, width: width, height: height, bytesPerRow: packed.bytesPerRow)
        }
        if let result = encoded {
            return result
        }
    }
    
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, "public.jpeg" as CFString, 1, nil) else {
        return nil
    }
    
    let options = NSMutableDictionary()
    options.setObject(quality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
    
    guard let cgImage = image.cgImage else {
        return nil
    }
    CGImageDestinationAddImage(destination, cgImage, options as CFDictionary)
    CGImageDestinationFinalize(destination)
    
    if data.length == 0 {
        return nil
    }
    
    return data as Data
}

@available(iOSApplicationExtension 11.0, iOS 11.0, *)
public func compressImage(_ image: UIImage, quality: Float) -> Data? {
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data as CFMutableData, AVFileType.heic as CFString, 1, nil) else {
        return nil
    }
    
    let options = NSMutableDictionary()
    options.setObject(quality as NSNumber, forKey: kCGImageDestinationLossyCompressionQuality as NSString)
    
    guard let cgImage = image.cgImage else {
        return nil
    }
    CGImageDestinationAddImage(destination, cgImage, options as CFDictionary)
    CGImageDestinationFinalize(destination)
    
    if data.length == 0 {
        return nil
    }
    
    return data as Data
}

public enum Lidogusu {
    case image
    case avatar
}

public func compressImageMiniThumbnail(_ image: UIImage, type: Lidogusu = .image) -> Data? {
    switch type {
    case .image:
        return compressMiniThumbnail(image, size: CGSize(width: 40.0, height: 40.0))
    case .avatar:
        var size: CGFloat = 8.0
        var data = compressMiniThumbnail(image, size: CGSize(width: size, height: size))
        while true {
            size += 1.0
            if let candidateData = compressMiniThumbnail(image, size: CGSize(width: size, height: size)) {
                if candidateData.count >= 32 {
                    break
                } else {
                    data = candidateData
                }
            } else {
                break
            }
        }

        return data
    }
}

// The baseline JPEG's fixed prefix (both tables, SOF with zero size, Huffman tables, SOS) and the EOI footer: the
// thumbnail is stored without them (MozjpegBinding.mm@telenok-main, getHeaderPattern/getFooterPattern).
private let miniHeaderPattern = Data(base64Encoded: tlkLit("kbgaa2qiru6k2fo5i6pyirwf67xbv5hd2f2gxe42naf36qd65cx4zqgh2en4fl4x4l5ucovb6yge5pfwuvbalkixnd2x3qizeo5feywzr6iwbzob4m3pgbaanrnwctrpuyougvgyrhlz7fvhwzcfpwu5smfvucrb3eovoe6w4sukqcjp2ouzad6y43lhhqjyf4q46fyzwj6zrxoesotvrcezqcw3npi2jdk2k4jvea426np5hlqixdm6vqz5gtmvoaeqzkuu2cts7avi7ayzqrtbieih3ce76qd5um5zyqbhhycsseydmljpremw6ha6q22a5yi6vme2a2gpi3xcpldksie37raap3ymrjrxzvmufsd3q7jgjabgs2qsl6bktm4ebfsq4yp2fmrfeimapzgxvn6asz5f7fqoxvygxfdvljizohtdcfnretlutte6vsxnmjkzkpq54j74cs3fwqn5t7c6axr4kxgyigjiwwvs5c3hj4kazgyugvlbhnxjf3yhkvu3zlg62zg4yfgxwd2rwhlhbmldbwzyyybdpjm4wykstezawqs3qln5nqasnd6pqaaa7svngw2rdkrbnu6aizw4igxfx32agthovbco4cro2oadk7auyltccdfem4xu6jujerv7b6ml2ndm4gj3tgm5phxqyxt5qfjnjjhstnud3d6jou36jg64mcyo57eimwawsm74hkg4opp7genqhjibf45jznqaalmupfhrbarhmtbcbfpnhptv6aqm5tiwzkgb5nopkpsdrdgmyccfiowtz3smlsf63j5lucflxsoxbjjsmtulvmuyfedq74na6f42ira5feypilqwnqmjac2kcfptifhrvxgufidu7n4fnrzxkmiimnzjedyocsr6rjh446vf5duya5wa6addgy5ljxeelhrhxbgyhqgb5h3y2bew2vzwntrchj46dhbibhjzv7gjjy22sc6fg43rbio2dswmgjqnx22vulio6kig2dtgfgojn3nc2q2qxsuflaizof6n2qljueghhme4jubwchnfnaufmiln4h6dstdnfls5scddrg66r26sprwy42kbqzk6qyekttjij4bwuzkqymbxbbwibvves35asolks5oaaxghjwkszhsb25daczn5mnu6uppp674dy37eex6lgeuod53lwbo6nyjn622kms4olb2udyufijfe4yymvvme44qbkgvrxy6ozwkhn4beg5csusosf3ahfijenwhs2ptke6irhsw4wnhltjrrkgirxyoz6gapd243beqgyxypir5clm5ytjzwmb6erry2i72q"))!
private let miniFooterPattern = Data(base64Encoded: "/9k=")!

private func compressMiniThumbnail(_ image: UIImage, size: CGSize) -> Data? {
    var fittedSize = image.size
    if fittedSize.width > size.width {
        fittedSize = CGSize(width: size.width, height: CGFloat(Int(fittedSize.height * size.width / max(fittedSize.width, 1.0))))
    }
    if fittedSize.height > size.height {
        fittedSize = CGSize(width: CGFloat(Int(fittedSize.width * size.height / max(fittedSize.height, 1.0))), height: size.height)
    }
    let width = Int(fittedSize.width)
    let height = Int(fittedSize.height)
    guard let packed = packedRGB(image, width: width, height: height) else {
        return nil
    }
    let mini = packed.bytes.withUnsafeBytes { rgb in
        TlkJpeg.encodeMini(rgb: rgb, width: width, height: height, bytesPerRow: packed.bytesPerRow)
    }
    guard var encoded = mini else {
        return nil
    }
    // The size sits at fixed offsets 164 (height) and 166 (width) of the header; the stock compares them as bytes.
    guard encoded.count > 166, Int(encoded[164]) == height, Int(encoded[166]) == width else {
        return nil
    }
    encoded[164] = 0
    encoded[166] = 0
    guard encoded.starts(with: miniHeaderPattern), encoded.suffix(miniFooterPattern.count) == miniFooterPattern else {
        return nil
    }
    var result = Data()
    result.append(1)
    result.append(UInt8(truncatingIfNeeded: height))
    result.append(UInt8(truncatingIfNeeded: width))
    result.append(encoded[encoded.startIndex + miniHeaderPattern.count ..< encoded.endIndex - miniFooterPattern.count])
    return result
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
