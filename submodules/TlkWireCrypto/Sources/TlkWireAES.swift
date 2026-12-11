import Foundation
import CommonCrypto

/// AES as MTProto and its files use it (MTAes.m, MTEncryption.m).
///
/// IGE: the 32-byte IV is the "previous ciphertext" block followed by the "previous plaintext" block (OpenSSL's
/// AES_ige_encrypt layout); c[i] = E(p[i] ⊕ c[i-1]) ⊕ p[i-1], p[i] = D(c[i] ⊕ p[i-1]) ⊕ c[i-1]. After a run the IV is
/// (last ciphertext, last plaintext), so the next part continues the stream (file parts, uploads). The helpers fail
/// closed like MtProtoKit's: on any error the output is zeroed (or nil) and the IV is left as it was.
///
/// CTR: a big-endian 128-bit counter over the whole IV block (OpenSSL's CRYPTO_ctr128_encrypt), as MTAesCtr from a
/// fresh state: the CDN file parts.
public enum TlkWireAES {
    public static let blockSize = 16

    // MARK: IGE

    /// MTAesEncrypt: nil if the key is not an AES key, the IV is shorter than 32 bytes, the length is not a multiple
    /// of 16, or CommonCrypto fails.
    public static func igeEncrypt(_ data: Data, key: Data, iv: Data) -> Data? {
        return self.ige(data, key: key, iv: iv, encrypt: true)
    }

    /// MTAesDecrypt.
    public static func igeDecrypt(_ data: Data, key: Data, iv: Data) -> Data? {
        return self.ige(data, key: key, iv: iv, encrypt: false)
    }

    /// MTAes{En,De}cryptBytesInplaceAndModifyIv: `length` bytes at `bytes` in place; on success the 32 bytes at `iv`
    /// become the IV for the next part. On failure the bytes are zeroed, the IV is untouched, and false is returned.
    @discardableResult
    public static func igeInPlace(_ bytes: UnsafeMutableRawPointer, length: Int, key: Data, iv: UnsafeMutableRawPointer, encrypt: Bool) -> Bool {
        var ivBytes = [UInt8](repeating: 0, count: 32)
        ivBytes.withUnsafeMutableBytes { buffer in
            buffer.baseAddress!.copyMemory(from: UnsafeRawPointer(iv), byteCount: 32)
        }
        let ok = key.withUnsafeBytes { keyBytes in
            self.igeRaw(input: UnsafeRawPointer(bytes), output: bytes, length: length, key: keyBytes, iv: &ivBytes, encrypt: encrypt)
        }
        if ok {
            ivBytes.withUnsafeBytes { buffer in
                iv.copyMemory(from: buffer.baseAddress!, byteCount: 32)
            }
        }
        return ok
    }

    private static func ige(_ data: Data, key: Data, iv: Data, encrypt: Bool) -> Data? {
        guard iv.count >= 32 else {
            return nil
        }
        var ivBytes = [UInt8](iv.prefix(32))
        var out = Data(count: data.count)
        let length = data.count
        let ok = data.withUnsafeBytes { input -> Bool in
            out.withUnsafeMutableBytes { output -> Bool in
                key.withUnsafeBytes { keyBytes -> Bool in
                    if length == 0 {
                        return true
                    }
                    return self.igeRaw(input: input.baseAddress!, output: output.baseAddress!, length: length, key: keyBytes, iv: &ivBytes, encrypt: encrypt)
                }
            }
        }
        return ok ? out : nil
    }

    /// The IGE loop. `input` and `output` may be the same buffer (each block is read before its output is written),
    /// and either may be unaligned. Blocks go one at a time through one ECB cryptor: IGE chains both ways.
    static func igeRaw(input: UnsafeRawPointer, output: UnsafeMutableRawPointer, length: Int, key: UnsafeRawBufferPointer, iv: inout [UInt8], encrypt: Bool) -> Bool {
        if length < 0 || length % 16 != 0 {
            if length > 0 {
                output.initializeMemory(as: UInt8.self, repeating: 0, count: length)
            }
            return false
        }
        if length == 0 {
            return true
        }
        guard let cryptor = self.makeECB(key: key, encrypt: encrypt) else {
            output.initializeMemory(as: UInt8.self, repeating: 0, count: length)
            return false
        }
        defer {
            CCCryptorRelease(cryptor)
        }

        // previous ciphertext ‖ previous plaintext ‖ the block read ‖ the cipher's input ‖ the cipher's output
        let scratch = UnsafeMutableRawPointer.allocate(byteCount: 80, alignment: 16)
        defer {
            scratch.initializeMemory(as: UInt8.self, repeating: 0, count: 80)
            scratch.deallocate()
        }
        let previousCipher = scratch
        let previousPlain = scratch + 16
        let block = scratch + 32
        let middleIn = scratch + 48
        let middleOut = scratch + 64
        iv.withUnsafeBytes { buffer in
            scratch.copyMemory(from: buffer.baseAddress!, byteCount: 32)
        }

        var offset = 0
        while offset < length {
            block.copyMemory(from: input + offset, byteCount: 16)
            self.xor16(middleIn, block, encrypt ? previousCipher : previousPlain)
            var moved = 0
            let status = CCCryptorUpdate(cryptor, middleIn, 16, middleOut, 16, &moved)
            if status != CCCryptorStatus(kCCSuccess) || moved != 16 {
                output.initializeMemory(as: UInt8.self, repeating: 0, count: length)
                return false
            }
            if encrypt {
                // cipher = E(...) ⊕ previous plaintext
                self.xor16(output + offset, middleOut, previousPlain)
                previousCipher.copyMemory(from: output + offset, byteCount: 16)
                previousPlain.copyMemory(from: block, byteCount: 16)
            } else {
                // plain = D(...) ⊕ previous ciphertext
                self.xor16(output + offset, middleOut, previousCipher)
                previousCipher.copyMemory(from: block, byteCount: 16)
                previousPlain.copyMemory(from: output + offset, byteCount: 16)
            }
            offset += 16
        }
        iv.withUnsafeMutableBytes { buffer in
            buffer.baseAddress!.copyMemory(from: scratch, byteCount: 32)
        }
        return true
    }

    // MARK: CTR

    /// MTAesCtrDecrypt (encryption is the same operation): a 32-byte key and the first 16 bytes of `iv` as the
    /// initial counter. nil on a bad key or IV, or a CommonCrypto error.
    public static func ctr(_ data: Data, key: Data, iv: Data) -> Data? {
        guard key.count == 32, iv.count >= 16 else {
            return nil
        }
        let length = data.count
        if length == 0 {
            return Data()
        }
        let blocks = (length + 15) / 16
        // The counter blocks, then one ECB pass over all of them: the keystream.
        var counter = [UInt8](iv.prefix(16))
        var counters = [UInt8](repeating: 0, count: blocks * 16)
        for index in 0 ..< blocks {
            for byte in 0 ..< 16 {
                counters[index * 16 + byte] = counter[byte]
            }
            self.increment128(&counter)
        }
        var keystream = [UInt8](repeating: 0, count: blocks * 16)
        let ok = key.withUnsafeBytes { keyBytes -> Bool in
            guard let cryptor = self.makeECB(key: keyBytes, encrypt: true) else {
                return false
            }
            defer {
                CCCryptorRelease(cryptor)
            }
            var moved = 0
            let status = counters.withUnsafeBytes { source in
                keystream.withUnsafeMutableBytes { destination in
                    CCCryptorUpdate(cryptor, source.baseAddress!, blocks * 16, destination.baseAddress!, blocks * 16, &moved)
                }
            }
            return status == CCCryptorStatus(kCCSuccess) && moved == blocks * 16
        }
        if !ok {
            return nil
        }
        var out = Data(count: length)
        data.withUnsafeBytes { input in
            out.withUnsafeMutableBytes { output in
                let source = input.bindMemory(to: UInt8.self)
                let destination = output.bindMemory(to: UInt8.self)
                for index in 0 ..< length {
                    destination[index] = source[index] ^ keystream[index]
                }
            }
        }
        return out
    }

    /// The 16 bytes as one big-endian 128-bit number, plus one (wrapping), as OpenSSL's ctr128_inc.
    static func increment128(_ counter: inout [UInt8]) {
        var index = 15
        while index >= 0 {
            counter[index] &+= 1
            if counter[index] != 0 {
                return
            }
            index -= 1
        }
    }

    // MARK: Parts

    private static func makeECB(key: UnsafeRawBufferPointer, encrypt: Bool) -> CCCryptorRef? {
        guard key.count == kCCKeySizeAES128 || key.count == kCCKeySizeAES192 || key.count == kCCKeySizeAES256 else {
            return nil
        }
        var cryptor: CCCryptorRef?
        let status = CCCryptorCreate(
            CCOperation(encrypt ? kCCEncrypt : kCCDecrypt),
            CCAlgorithm(kCCAlgorithmAES),
            CCOptions(kCCOptionECBMode),
            key.baseAddress,
            key.count,
            nil,
            &cryptor
        )
        if status != CCCryptorStatus(kCCSuccess) {
            return nil
        }
        return cryptor
    }

    private static func xor16(_ out: UnsafeMutableRawPointer, _ a: UnsafeRawPointer, _ b: UnsafeRawPointer) {
        let low = a.loadUnaligned(as: UInt64.self) ^ b.loadUnaligned(as: UInt64.self)
        let high = a.loadUnaligned(fromByteOffset: 8, as: UInt64.self) ^ b.loadUnaligned(fromByteOffset: 8, as: UInt64.self)
        out.storeBytes(of: low, as: UInt64.self)
        out.storeBytes(of: high, toByteOffset: 8, as: UInt64.self)
    }
}
