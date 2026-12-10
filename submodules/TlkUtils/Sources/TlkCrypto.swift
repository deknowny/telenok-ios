import Foundation
import CryptoKit
import CommonCrypto

// Digests and the AES-256-CBC of Postbox/TelegramCore and the animation caches on CryptoKit (CommonCrypto only for
// CBC, which CryptoKit does not have). Was the CryptoUtils ObjC module (CryptoMD5/SHA1/SHA256/SHA512, IncrementalMD5,
// CryptoAES); t-telenok-ios-objc-swift-2.

public func tlkMD5(_ bytes: UnsafeRawBufferPointer) -> Data {
    return Data(Insecure.MD5.hash(data: bytes))
}

public func tlkMD5(_ bytes: UnsafeRawPointer, count: Int) -> Data {
    return tlkMD5(UnsafeRawBufferPointer(start: bytes, count: count))
}

public func tlkSHA1(_ bytes: UnsafeRawPointer, count: Int) -> Data {
    return Data(Insecure.SHA1.hash(data: UnsafeRawBufferPointer(start: bytes, count: count)))
}

public func tlkSHA256(_ bytes: UnsafeRawPointer, count: Int) -> Data {
    return Data(SHA256.hash(data: UnsafeRawBufferPointer(start: bytes, count: count)))
}

public func tlkSHA512(_ bytes: UnsafeRawPointer, count: Int) -> Data {
    return Data(SHA512.hash(data: UnsafeRawBufferPointer(start: bytes, count: count)))
}

/// MD5 fed in parts (the sent-media cache key of a file read in 32 KB pieces).
public final class TlkIncrementalMD5 {
    private var hasher = Insecure.MD5()

    public init() {
    }

    public func update(_ data: Data) {
        self.hasher.update(data: data)
    }

    public func update(_ bytes: UnsafeRawPointer, count: Int) {
        self.hasher.update(bufferPointer: UnsafeRawBufferPointer(start: bytes, count: count))
    }

    public func complete() -> Data {
        return Data(self.hasher.finalize())
    }
}

/// AES-256-CBC without padding (Telegram Passport secrets). nil when the key is not 32 bytes, the IV not 16, the
/// data not whole blocks or CommonCrypto fails — as CryptoAES.
public func tlkAES256CBC(encrypt: Bool, key: Data, iv: Data, data: Data) -> Data? {
    if key.count != 32 || iv.count != 16 {
        return nil
    }
    var output = Data(count: data.count)
    var processedCount = 0
    let outputCount = output.count
    let status = output.withUnsafeMutableBytes { outputBytes -> CCCryptorStatus in
        return key.withUnsafeBytes { keyBytes -> CCCryptorStatus in
            return iv.withUnsafeBytes { ivBytes -> CCCryptorStatus in
                return data.withUnsafeBytes { dataBytes -> CCCryptorStatus in
                    return CCCrypt(
                        CCOperation(encrypt ? kCCEncrypt : kCCDecrypt),
                        CCAlgorithm(kCCAlgorithmAES128),
                        CCOptions(0),
                        keyBytes.baseAddress,
                        keyBytes.count,
                        ivBytes.baseAddress,
                        dataBytes.baseAddress,
                        dataBytes.count,
                        outputBytes.baseAddress,
                        outputCount,
                        &processedCount
                    )
                }
            }
        }
    }
    if status != CCCryptorStatus(kCCSuccess) || processedCount != data.count {
        return nil
    }
    return output
}
