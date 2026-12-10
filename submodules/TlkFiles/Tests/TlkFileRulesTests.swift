import XCTest
import TlkFiles

/// The pure rules: ranges, part plans, upload plans, error meanings, back-off, CDN counters and hashes.
final class TlkFileRulesTests: XCTestCase {
    func testRangesMergeAndFindGaps() {
        var ranges = TlkByteRanges()
        ranges.insert(10 ..< 20)
        ranges.insert(30 ..< 40)
        ranges.insert(20 ..< 25)
        ranges.insert(0 ..< 0)
        XCTAssertEqual(ranges.ranges, [10 ..< 25, 30 ..< 40])
        XCTAssertEqual(ranges.count, 25)
        XCTAssertTrue(ranges.contains(12 ..< 25))
        XCTAssertFalse(ranges.contains(12 ..< 26))
        XCTAssertTrue(ranges.contains(5 ..< 5))
        XCTAssertEqual(ranges.missing(in: 0 ..< 50), [0 ..< 10, 25 ..< 30, 40 ..< 50])
        XCTAssertEqual(ranges.missing(in: 12 ..< 22), [])
        XCTAssertEqual(ranges.missing(in: 22 ..< 35), [25 ..< 30])
        ranges.insert(5 ..< 45)
        XCTAssertEqual(ranges.ranges, [5 ..< 45])
        XCTAssertEqual(TlkByteRanges([30 ..< 40, 0 ..< 10, 10 ..< 12]).ranges, [0 ..< 12, 30 ..< 40])
    }

    func testRangesSurviveJSON() throws {
        let ranges = TlkByteRanges([0 ..< 100, 4096 ..< 8192])
        let back = try JSONDecoder().decode(TlkByteRanges.self, from: JSONEncoder().encode(ranges))
        XCTAssertEqual(back, ranges)
    }

    func testPartValidity() {
        XCTAssertTrue(TlkDownloadParts.isValid(TlkFilePart(offset: 0, limit: 1024 * 1024)))
        XCTAssertTrue(TlkDownloadParts.isValid(TlkFilePart(offset: 512 * 1024, limit: 512 * 1024)))
        XCTAssertTrue(TlkDownloadParts.isValid(TlkFilePart(offset: 4096, limit: 4096)))
        // Crosses a megabyte boundary.
        XCTAssertFalse(TlkDownloadParts.isValid(TlkFilePart(offset: 768 * 1024, limit: 512 * 1024)))
        // Not in 4 KB steps.
        XCTAssertFalse(TlkDownloadParts.isValid(TlkFilePart(offset: 1000, limit: 4096)))
        // Does not divide a megabyte.
        XCTAssertFalse(TlkDownloadParts.isValid(TlkFilePart(offset: 0, limit: 12 * 1024)))
        XCTAssertFalse(TlkDownloadParts.isValid(TlkFilePart(offset: 0, limit: 2 * 1024 * 1024)))
        XCTAssertFalse(TlkDownloadParts.isValid(TlkFilePart(offset: 0, limit: 0)))
    }

    func testPartSizeGrowsWithTheFile() {
        XCTAssertEqual(TlkDownloadParts.partSize(fileSize: nil), 128 * 1024)
        XCTAssertEqual(TlkDownloadParts.partSize(fileSize: 300_000), 128 * 1024)
        XCTAssertEqual(TlkDownloadParts.partSize(fileSize: 20 * 1024 * 1024), 512 * 1024)
        XCTAssertEqual(TlkDownloadParts.partSize(fileSize: 2_000_000_000), 1024 * 1024)
    }

    func testPlanCoversTheMissingBytesWithValidParts() {
        let sizes: [Int64] = [1, 4095, 4096, 131_072, 131_073, 1_048_576, 3_000_001, 40_000_000]
        for size in sizes {
            let partSize = TlkDownloadParts.partSize(fileSize: size)
            let parts = TlkDownloadParts.plan(size: size, have: TlkByteRanges(), partSize: partSize)
            var covered = TlkByteRanges()
            for part in parts {
                XCTAssertTrue(TlkDownloadParts.isValid(part), "size \(size) part \(part)")
                covered.insert(part.range)
            }
            XCTAssertTrue(covered.contains(0 ..< size), "size \(size)")
            XCTAssertEqual(parts.count, Int((size + Int64(partSize) - 1) / Int64(partSize)))
            XCTAssertEqual(parts.map { $0.offset }, parts.map { $0.offset }.sorted())
        }
    }

    func testPlanSkipsWhatIsOnDiskAndRefetchesHalfParts() {
        let size: Int64 = 1_000_000
        let step: Int32 = 128 * 1024
        // Parts 0 and 1 whole on disk, part 3 half.
        let have = TlkByteRanges([0 ..< 262_144, 393_216 ..< 450_000])
        let parts = TlkDownloadParts.plan(size: size, have: have, partSize: step)
        XCTAssertEqual(parts.map { $0.offset }, [262_144, 393_216, 524_288, 655_360, 786_432, 917_504])
        let window = TlkDownloadParts.plan(size: size, have: have, partSize: step, window: 500_000 ..< 600_000)
        XCTAssertEqual(window.map { $0.offset }, [393_216, 524_288])
        XCTAssertEqual(TlkDownloadParts.plan(size: size, have: TlkByteRanges([0 ..< size]), partSize: step), [])
    }

    func testUploadPlan() throws {
        let tiny = try TlkUploadPlan.make(fileSize: 0)
        XCTAssertEqual(tiny.totalParts, 1)
        XCTAssertFalse(tiny.isBig)
        let small = try TlkUploadPlan.make(fileSize: 100_000)
        XCTAssertEqual(small.partSize, 32 * 1024)
        XCTAssertEqual(small.totalParts, 4)
        XCTAssertEqual(small.range(ofPart: 3), 98_304 ..< 100_000)
        let medium = try TlkUploadPlan.make(fileSize: 10 * 1024 * 1024)
        XCTAssertFalse(medium.isBig)
        XCTAssertEqual(medium.partSize, 128 * 1024)
        XCTAssertEqual(medium.totalParts, 80)
        let big = try TlkUploadPlan.make(fileSize: 10 * 1024 * 1024 + 1)
        XCTAssertTrue(big.isBig)
        XCTAssertEqual(big.partSize, 512 * 1024)
        XCTAssertEqual(big.totalParts, 21)
        XCTAssertEqual(big.range(ofPart: 20), 10_485_760 ..< 10_485_761)
        for plan in [tiny, small, medium, big] {
            XCTAssertTrue(TlkUploadPlan.isValidPartSize(plan.partSize))
            var covered = TlkByteRanges()
            for index in 0 ..< plan.totalParts {
                covered.insert(plan.range(ofPart: index))
            }
            XCTAssertTrue(covered.contains(0 ..< plan.fileSize))
            XCTAssertEqual(covered.count, plan.fileSize)
        }
        XCTAssertThrowsError(try TlkUploadPlan.make(fileSize: Int64(4000) * 512 * 1024 + 1)) { error in
            XCTAssertEqual(error as? TlkFileError, .tooLarge)
        }
        XCTAssertNoThrow(try TlkUploadPlan.make(fileSize: Int64(4000) * 512 * 1024 + 1, maxParts: 8000))
        XCTAssertFalse(TlkUploadPlan.isValidPartSize(1000))
        XCTAssertFalse(TlkUploadPlan.isValidPartSize(1024 * 1024))
    }

    func testFailureMeanings() {
        func server(_ text: String, _ code: Int32 = 400) -> TlkFileFailure {
            return TlkFileFailure.classify(TlkFileServerError(code: code, text: text))
        }
        XCTAssertEqual(server("FILE_REFERENCE_EXPIRED"), .referenceExpired)
        XCTAssertEqual(server("FILE_REFERENCE_INVALID"), .referenceExpired)
        XCTAssertEqual(server("FILEREF_INVALID"), .referenceExpired)
        XCTAssertEqual(server("FILE_MIGRATE_4", 303), .migrate(dc: 4))
        XCTAssertEqual(server("FLOOD_WAIT_17", 420), .floodWait(seconds: 17))
        XCTAssertEqual(server("FLOOD_PREMIUM_WAIT_3", 420), .floodWait(seconds: 3))
        XCTAssertEqual(server("FILE_PART_7_MISSING"), .partMissing(7))
        XCTAssertEqual(server("FILE_PARTS_INVALID"), .fatal("FILE_PARTS_INVALID"))
        XCTAssertEqual(server("FILE_PART_INVALID"), .fatal("FILE_PART_INVALID"))
        XCTAssertEqual(server("FILE_TOKEN_INVALID"), .cdnRestart)
        XCTAssertEqual(server("INTERNAL", 500), .transient)
        XCTAssertEqual(server("TIMEOUT", 400), .transient)
        XCTAssertEqual(server("LIMIT_INVALID"), .fatal("LIMIT_INVALID"))
        XCTAssertEqual(TlkFileFailure.classify(CancellationError()), .cancelled)
        XCTAssertEqual(TlkFileFailure.classify(Offline()), .transient)
    }

    func testBackoffDoublesUpToTheCap() {
        let policy = TlkFileRetryPolicy(firstBackoff: 0.5, maxBackoff: 3.0)
        XCTAssertEqual((0 ..< 6).map { policy.backoff(attempt: $0) }, [0.5, 1.0, 2.0, 3.0, 3.0, 3.0])
    }

    func testCdnCounterBlock() {
        let base = Data((0 ..< 16).map { UInt8($0) })
        XCTAssertEqual(TlkCdnCipher.iv(base: base, offset: 0), Data([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 0, 0, 0, 0]))
        // 1 MB / 16 = 65536 = 0x00010000.
        XCTAssertEqual(TlkCdnCipher.iv(base: base, offset: 1_048_576), Data([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 0, 1, 0, 0]))
        XCTAssertEqual(TlkCdnCipher.iv(base: base, offset: 16 * 0x0102_0304), Data([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 1, 2, 3, 4]))
    }

    func testCdnStretchesFollow128KB() {
        let stretch = TlkDownloadParts.cdnHashStretch
        XCTAssertEqual(TlkCdnCipher.stretches(offset: 0, count: Int(stretch) * 2), [0 ..< stretch, stretch ..< stretch * 2])
        XCTAssertEqual(TlkCdnCipher.stretches(offset: stretch, count: 1000), [stretch ..< stretch + 1000])
        XCTAssertEqual(TlkCdnCipher.stretches(offset: 0, count: 0), [])
    }

    func testCdnHashCheck() {
        let crypto = TestCrypto()
        let bytes = Data((0 ..< 300_000).map { UInt8(truncatingIfNeeded: $0 &* 31) })
        let stretch = Int(TlkDownloadParts.cdnHashStretch)
        var hashes: [Int64: TlkCdnHash] = [:]
        for start in stride(from: 0, to: bytes.count, by: stretch) {
            let end = min(bytes.count, start + stretch)
            hashes[Int64(start)] = TlkCdnHash(offset: Int64(start), limit: Int32(end - start), sha256: crypto.sha256(bytes.subdata(in: start ..< end)))
        }
        let good = TlkCdnCipher.verify(bytes, offset: 0, hashes: hashes, crypto: crypto)
        XCTAssertTrue(good.ok)
        XCTAssertEqual(good.unknown, [])
        var broken = bytes
        broken[140_000] ^= 0xff
        XCTAssertFalse(TlkCdnCipher.verify(broken, offset: 0, hashes: hashes, crypto: crypto).ok)
        var partial = hashes
        partial.removeValue(forKey: Int64(stretch))
        XCTAssertEqual(TlkCdnCipher.verify(bytes, offset: 0, hashes: partial, crypto: crypto).unknown, [Int64(stretch)])
        // A part in the middle of the file is checked against the stretches at its own offsets.
        let middle = bytes.subdata(in: stretch ..< stretch * 2)
        XCTAssertTrue(TlkCdnCipher.verify(middle, offset: Int64(stretch), hashes: hashes, crypto: crypto).ok)
    }

    func testCacheFileNamesAreSafeAndDistinct() {
        let first = TlkFileCache.fileName(for: "d123")
        let second = TlkFileCache.fileName(for: "d124")
        XCTAssertNotEqual(first, second)
        XCTAssertTrue(first.hasPrefix("d123."))
        let odd = TlkFileCache.fileName(for: "../a/b c")
        XCTAssertFalse(odd.contains("/"))
        XCTAssertFalse(odd.contains(" "))
        XCTAssertEqual(TlkFileCache.fileName(for: "d123"), first)
    }

    func testCacheKeysIgnoreReferenceAndDataCenter() {
        let a = TlkFileLocation(kind: .document(id: 5, accessHash: 1, thumbSize: ""), dc: 2, reference: Data([1]))
        let b = TlkFileLocation(kind: .document(id: 5, accessHash: 1, thumbSize: ""), dc: 4, reference: Data([2]))
        XCTAssertEqual(a.cacheKey, b.cacheKey)
        let thumb = TlkFileLocation(kind: .document(id: 5, accessHash: 1, thumbSize: "m"), dc: 2)
        XCTAssertNotEqual(a.cacheKey, thumb.cacheKey)
        let photo = TlkFileLocation(kind: .photo(id: 5, accessHash: 1, thumbSize: "m"), dc: 2)
        XCTAssertNotEqual(photo.cacheKey, thumb.cacheKey)
        XCTAssertTrue(a.hasReference)
        XCTAssertFalse(TlkFileLocation(kind: .stickerSetThumb(setID: 1, setAccessHash: 2, version: 3), dc: 1).hasReference)
    }

    #if canImport(CommonCrypto)
    func testSystemCryptoKnownAnswers() {
        let crypto = TlkSystemFileCrypto()
        // NIST SP 800-38A, F.5.5 CTR-AES256.Encrypt, blocks 1 and 2.
        let key = hex("603deb1015ca71be2b73aef0857d77811f352c073b6108d72d9810a30914dff4")
        let counter = hex("f0f1f2f3f4f5f6f7f8f9fafbfcfdfeff")
        let plain = hex("6bc1bee22e409f96e93d7e117393172aae2d8a571e03ac9c9eb76fac45af8e51")
        let cipher = crypto.aesCtr(key: key, iv: counter, data: plain)
        XCTAssertEqual(cipher, hex("601ec313775789a5b7a7f504bbf3d228f443e3ca4d62b59aca84e990cacaf5c5"))
        XCTAssertEqual(crypto.aesCtr(key: key, iv: counter, data: cipher), plain)
        XCTAssertEqual(crypto.sha256(Data("abc".utf8)), hex("ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"))
    }

    func testSystemCryptoDecryptsAPartAtItsOffset() {
        let crypto = TlkSystemFileCrypto()
        let key = Data((0 ..< 32).map { UInt8($0 &* 7) })
        let iv = Data((0 ..< 16).map { UInt8(200 &- $0) })
        let file = Data((0 ..< 4096).map { UInt8(truncatingIfNeeded: $0 &* 13) })
        let encrypted = crypto.aesCtr(key: key, iv: TlkCdnCipher.iv(base: iv, offset: 0), data: file)
        let redirect = TlkCdnRedirect(dc: 201, token: Data([1]), key: key, iv: iv, hashes: [])
        let part = TlkCdnCipher.decrypt(encrypted.subdata(in: 1024 ..< 2048), offset: 1024, redirect: redirect, crypto: crypto)
        XCTAssertEqual(part, file.subdata(in: 1024 ..< 2048))
    }
    #endif
}

/// A network failure (not a server answer).
struct Offline: Error {}

func hex(_ string: String) -> Data {
    var bytes: [UInt8] = []
    var index = string.startIndex
    while index < string.endIndex {
        let next = string.index(index, offsetBy: 2)
        bytes.append(UInt8(string[index ..< next], radix: 16) ?? 0)
        index = next
    }
    return Data(bytes)
}

/// A stand-in for AES-CTR and SHA-256 with the same shape: a keystream that depends on the key and the absolute byte
/// position (read from the counter block, as CTR does), and a 32-byte digest. Enough to test the transfer logic.
struct TestCrypto: TlkFileCrypto {
    func aesCtr(key: Data, iv: Data, data: Data) -> Data {
        let ivBytes = [UInt8](iv)
        let block = (UInt64(ivBytes[12]) << 24) | (UInt64(ivBytes[13]) << 16) | (UInt64(ivBytes[14]) << 8) | UInt64(ivBytes[15])
        let keyBytes = [UInt8](key)
        let start = block * 16
        var output = [UInt8](data)
        for index in output.indices {
            let position = start + UInt64(index)
            output[index] ^= keyBytes[Int(position % UInt64(keyBytes.count))] ^ UInt8(truncatingIfNeeded: position &* 131)
        }
        return Data(output)
    }

    func sha256(_ data: Data) -> Data {
        var lanes = [UInt64](repeating: 0xcbf2_9ce4_8422_2325, count: 4)
        for (index, byte) in data.enumerated() {
            let lane = index % 4
            lanes[lane] = (lanes[lane] ^ UInt64(byte)) &* 0x0000_0100_0000_01b3
        }
        var result = Data()
        for lane in lanes {
            for shift in stride(from: 56, through: 0, by: -8) {
                result.append(UInt8(truncatingIfNeeded: (lane &+ UInt64(data.count)) >> UInt64(shift)))
            }
        }
        return result
    }
}
