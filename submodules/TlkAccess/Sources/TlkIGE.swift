import Foundation

/// AES-256 in IGE mode, as MTProto uses it: the 32-byte IV is the "previous ciphertext" block followed by the
/// "previous plaintext" block (OpenSSL's AES_ige_encrypt layout).
public enum TlkIGE {
    public static func encrypt(_ data: Data, key: Data, iv: Data) -> Data? {
        return self.run(data, key: key, iv: iv, encrypt: true)
    }

    public static func decrypt(_ data: Data, key: Data, iv: Data) -> Data? {
        return self.run(data, key: key, iv: iv, encrypt: false)
    }

    private static func run(_ data: Data, key: Data, iv: Data, encrypt: Bool) -> Data? {
        guard key.count == 32, iv.count == 32, data.count % 16 == 0 else {
            return nil
        }
        let input = [UInt8](data)
        let ivBytes = [UInt8](iv)
        // c[i] = E(p[i] ⊕ c[i-1]) ⊕ p[i-1];  p[i] = D(c[i] ⊕ p[i-1]) ⊕ c[i-1].
        var previousCipher = Array(ivBytes[0 ..< 16])
        var previousPlain = Array(ivBytes[16 ..< 32])
        var out = [UInt8]()
        out.reserveCapacity(input.count)
        var offset = 0
        while offset < input.count {
            let block = Array(input[offset ..< offset + 16])
            if encrypt {
                guard let middle = TlkPrimitives.aes256(key: key, block: TlkIGE.xor(block, previousCipher), encrypt: true) else {
                    return nil
                }
                let cipher = TlkIGE.xor(middle, previousPlain)
                out.append(contentsOf: cipher)
                previousCipher = cipher
                previousPlain = block
            } else {
                guard let middle = TlkPrimitives.aes256(key: key, block: TlkIGE.xor(block, previousPlain), encrypt: false) else {
                    return nil
                }
                let plain = TlkIGE.xor(middle, previousCipher)
                out.append(contentsOf: plain)
                previousCipher = block
                previousPlain = plain
            }
            offset += 16
        }
        return Data(out)
    }

    private static func xor(_ a: [UInt8], _ b: [UInt8]) -> [UInt8] {
        var out = a
        for index in 0 ..< out.count {
            out[index] ^= b[index]
        }
        return out
    }
}

/// Base64 with the URL alphabet and no padding (APNs `p`, `attachb64`, `updates`; the QR login link).
public enum TlkBase64URL {
    public static func decode(_ string: String) -> Data? {
        var text = string.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while text.count % 4 != 0 {
            text.append("=")
        }
        return Data(base64Encoded: text)
    }

    public static func encode(_ data: Data) -> String {
        return data.base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

/// Random bytes from the system generator (arc4random on Apple, getrandom elsewhere).
enum TlkRandom {
    static func bytes(_ count: Int) -> Data {
        var generator = SystemRandomNumberGenerator()
        var out = [UInt8](repeating: 0, count: count)
        for index in 0 ..< count {
            out[index] = UInt8.random(in: .min ... .max, using: &generator)
        }
        return Data(out)
    }
}
