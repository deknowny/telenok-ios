import Foundation
#if canImport(CommonCrypto)
import CommonCrypto
#endif

/// The two primitives a CDN download needs. The app uses `TlkSystemFileCrypto`; tests of the transfer logic may pass
/// their own.
public protocol TlkFileCrypto: Sendable {
    /// AES-256-CTR with a 16-byte initial counter block (encrypting and decrypting are the same).
    func aesCtr(key: Data, iv: Data, data: Data) -> Data
    func sha256(_ data: Data) -> Data
}

public enum TlkCdnCipher {
    /// The counter block of the part at `offset`: the redirect's IV with its last four bytes replaced by
    /// `offset / 16`, big-endian.
    public static func iv(base: Data, offset: Int64) -> Data {
        var iv = [UInt8](base)
        if iv.count < 16 {
            iv.append(contentsOf: [UInt8](repeating: 0, count: 16 - iv.count))
        }
        let block = UInt32(truncatingIfNeeded: offset / 16)
        iv[12] = UInt8(truncatingIfNeeded: block >> 24)
        iv[13] = UInt8(truncatingIfNeeded: block >> 16)
        iv[14] = UInt8(truncatingIfNeeded: block >> 8)
        iv[15] = UInt8(truncatingIfNeeded: block)
        return Data(iv.prefix(16))
    }

    /// The plain bytes of a CDN part at `offset`.
    public static func decrypt(_ data: Data, offset: Int64, redirect: TlkCdnRedirect, crypto: any TlkFileCrypto) -> Data {
        return crypto.aesCtr(key: redirect.key, iv: iv(base: redirect.iv, offset: offset), data: data)
    }

    /// The 128 KB stretches (as the server hashes them) that `count` bytes at `offset` cover.
    public static func stretches(offset: Int64, count: Int) -> [Range<Int64>] {
        var result: [Range<Int64>] = []
        var cursor = offset
        let end = offset + Int64(count)
        while cursor < end {
            let stretchEnd = min(end, cursor - cursor % TlkDownloadParts.cdnHashStretch + TlkDownloadParts.cdnHashStretch)
            result.append(cursor ..< stretchEnd)
            cursor = stretchEnd
        }
        return result
    }

    /// Whether `bytes` at `offset` match `hashes`. A stretch with no known hash is reported in `unknown`.
    public static func verify(
        _ bytes: Data,
        offset: Int64,
        hashes: [Int64: TlkCdnHash],
        crypto: any TlkFileCrypto
    ) -> (ok: Bool, unknown: [Int64]) {
        var unknown: [Int64] = []
        var ok = true
        let base = bytes.startIndex
        for stretch in stretches(offset: offset, count: bytes.count) {
            guard let hash = hashes[stretch.lowerBound] else {
                unknown.append(stretch.lowerBound)
                continue
            }
            let length = stretch.upperBound - stretch.lowerBound
            if Int64(hash.limit) != length {
                ok = false
                continue
            }
            let start = base + Int(stretch.lowerBound - offset)
            let slice = bytes.subdata(in: start ..< start + Int(length))
            if crypto.sha256(slice) != hash.sha256 {
                ok = false
            }
        }
        return (ok, unknown)
    }
}

#if canImport(CommonCrypto)
/// AES-CTR and SHA-256 from the system (CommonCrypto).
public struct TlkSystemFileCrypto: TlkFileCrypto {
    public init() {}

    public func aesCtr(key: Data, iv: Data, data: Data) -> Data {
        if data.isEmpty {
            return Data()
        }
        var cryptor: CCCryptorRef?
        let created = key.withUnsafeBytes { keyBytes in
            iv.withUnsafeBytes { ivBytes in
                CCCryptorCreateWithMode(
                    CCOperation(kCCEncrypt),
                    CCMode(kCCModeCTR),
                    CCAlgorithm(kCCAlgorithmAES),
                    CCPadding(ccNoPadding),
                    ivBytes.baseAddress,
                    keyBytes.baseAddress,
                    key.count,
                    nil,
                    0,
                    0,
                    CCModeOptions(kCCModeOptionCTR_BE),
                    &cryptor
                )
            }
        }
        guard created == CCCryptorStatus(kCCSuccess), let cryptor else {
            return Data()
        }
        defer {
            CCCryptorRelease(cryptor)
        }
        var output = Data(count: data.count)
        var moved = 0
        let status = output.withUnsafeMutableBytes { outBytes in
            data.withUnsafeBytes { inBytes in
                CCCryptorUpdate(cryptor, inBytes.baseAddress, data.count, outBytes.baseAddress, data.count, &moved)
            }
        }
        if status != CCCryptorStatus(kCCSuccess) || moved != data.count {
            return Data()
        }
        return output
    }

    public func sha256(_ data: Data) -> Data {
        var digest = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        data.withUnsafeBytes { bytes in
            _ = CC_SHA256(bytes.baseAddress, CC_LONG(data.count), &digest)
        }
        return Data(digest)
    }
}
#endif
