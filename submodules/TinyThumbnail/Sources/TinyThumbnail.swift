import Foundation

private let tinyThumbnailHeaderPattern = Data(base64Encoded: tlkLit("kbgaa2qiru6k2fo5i6pyirwf67xbv5hd2f2gxe42naf36qd65cx4zqgh2en4fl4x4l5ucovb6yge5pfwuvbalkixnd2x3qizeo5feywzr6iwbzob4m3pgbaanrnwctrpuyougvgyrhlz7fvhwzcfpwu5smfvucrb3eovoe6w4sukqcjp2ouzad6y43lhhqjyf4q46fyzwj6zrxoesotvrcezqcw3npi2jdk2k4jvea426np5hlqixdm6vqz5gtmvoaeqzkuu2cts7avi7ayzqrtbieih3ce76qd5um5zyqbhhycsseydmljpremw6ha6q22a5yi6vme2a2gpi3xcpldksie37raap3ymrjrxzvmufsd3q7jgjabgs2qsl6bktm4ebfsq4yp2fmrfeimapzgxvn6asz5f7fqoxvygxfdvljizohtdcfnretlutte6vsxnmjkzkpq54j74cs3fwqn5t7c6axr4kxgyigjiwwvs5c3hj4kazgyugvlbhnxjf3yhkvu3zlg62zg4yfgxwd2rwhlhbmldbwzyyybdpjm4wykstezawqs3qln5nqasnd6pqaaa7svngw2rdkrbnu6aizw4igxfx32agthovbco4cro2oadk7auyltccdfem4xu6jujerv7b6ml2ndm4gj3tgm5phxqyxt5qfjnjjhstnud3d6jou36jg64mcyo57eimwawsm74hkg4opp7genqhjibf45jznqaalmupfhrbarhmtbcbfpnhptv6aqm5tiwzkgb5nopkpsdrdgmyccfiowtz3smlsf63j5lucflxsoxbjjsmtulvmuyfedq74na6f42ira5feypilqwnqmjac2kcfptifhrvxgufidu7n4fnrzxkmiimnzjedyocsr6rjh446vf5duya5wa6addgy5ljxeelhrhxbgyhqgb5h3y2bew2vzwntrchj46dhbibhjzv7gjjy22sc6fg43rbio2dswmgjqnx22vulio6kig2dtgfgojn3nc2q2qxsuflaizof6n2qljueghhme4jubwchnfnaufmiln4h6dstdnfls5scddrg66r26sprwy42kbqzk6qyekttjij4bwuzkqymbxbbwibvves35asolks5oaaxghjwkszhsb25daczn5mnu6uppp674dy37eex6lgeuod53lwbo6nyjn622kms4olb2udyufijfe4yymvvme44qbkgvrxy6ozwkhn4beg5csusosf3ahfijenwhs2ptke6irhsw4wnhltjrrkgirxyoz6gapd243beqgyxypir5clm5ytjzwmb6erry2i72q"))
private let tinyThumbnailFooterPattern = Data(base64Encoded: "/9k=")

public func decodeTinyThumbnail(data: Data) -> Data? {
    if data.count < 3 {
        return nil
    }
    guard let tinyThumbnailHeaderPattern = tinyThumbnailHeaderPattern, let tinyThumbnailFooterPattern = tinyThumbnailFooterPattern else {
        return nil
    }
    var version: UInt8 = 0
    data.copyBytes(to: &version, count: 1)
    if version != 1 {
        return nil
    }
    var width: UInt8 = 0
    var height: UInt8 = 0
    data.copyBytes(to: &width, from: 1 ..< 2)
    data.copyBytes(to: &height, from: 2 ..< 3)
    
    var resultData = Data()
    resultData.append(tinyThumbnailHeaderPattern)
    resultData.append(data.subdata(in: 3 ..< data.count))
    resultData.append(tinyThumbnailFooterPattern)
    resultData.withUnsafeMutableBytes { buffer -> Void in
        guard let resultBytes = buffer.baseAddress?.assumingMemoryBound(to: UInt8.self) else {
            return
        }
        resultBytes[164] = width
        resultBytes[166] = height
    }
    return resultData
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
