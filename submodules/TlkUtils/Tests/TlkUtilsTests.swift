import Foundation
import XCTest

import TlkUtils

// Expected values come from the removed Objective-C/C++ code's arithmetic (a float32-exact emulation of LokiRng.mm,
// CallsEmoji.m and SecretChatKeyVisualization.m, and the shelf-pack 2.1.1 rules worked by hand), not from TlkUtils.
final class TlkUtilsTests: XCTestCase {
    private func bits(_ values: [Float]) -> [UInt32] {
        return values.map { $0.bitPattern }
    }

    func testSeededRandomSequenceIsTheLokiRngOne() {
        let random = TlkSeededRandom(seed0: 123, seed1: 0, seed2: 0)
        XCTAssertEqual(self.bits((0 ..< 5).map { _ in random.next() }), [0x3f5d562f, 0x3d87f852, 0x3f5891fb, 0x3e2c0bcd, 0x3f657493])

        let second = TlkSeededRandom(seed0: 7, seed1: 1, seed2: 0)
        XCTAssertEqual(self.bits((0 ..< 5).map { _ in second.next() }), [0x3f7d8073, 0x3e50d609, 0x3f2588b2, 0x3e82aa61, 0x3ed334c4])
    }

    func testSeededRandomValueIsTheFirstOfTheSequence() {
        XCTAssertEqual(TlkSeededRandom.value(seed0: 7, seed1: 0, seed2: 0).bitPattern, 0x3f548503)
        XCTAssertEqual(TlkSeededRandom.value(seed0: 7, seed1: 0, seed2: 0), TlkSeededRandom(seed0: 7, seed1: 0, seed2: 0).next())
    }

    func testSeededRandomSeedsAreTruncatedTo32Bits() {
        let wide: UInt = (1 << 32) + 5
        XCTAssertEqual(TlkSeededRandom.value(seed0: wide, seed1: 0, seed2: 0).bitPattern, 0x3e8cf96e)
        XCTAssertEqual(TlkSeededRandom.value(seed0: 5, seed1: 0, seed2: 0).bitPattern, 0x3e8cf96e)
    }

    func testCallKeyEmojiAlphabet() {
        XCTAssertEqual(tlkCallKeyEmojiAlphabet.count, 333)
        XCTAssertEqual(tlkCallKeyEmojiAlphabet.first, "\u{1F609}")
        XCTAssertEqual(tlkCallKeyEmojiAlphabet.last, "\u{1F537}")
        XCTAssertTrue(tlkCallKeyEmojiAlphabet.contains(tlkRandomCallKeyEmoji()))
    }

    func testCallKeyEmojiFromHash() {
        let ascending = Data((0 ..< 32).map { UInt8($0) })
        XCTAssertEqual(tlkCallKeyEmoji(hash: ascending, count: 4), ["\u{1F48D}", "\u{2614}\u{FE0F}", "\u{1F4C5}", "\u{1F35E}"])

        // SHA-256 of "telenok".
        let hash = Data([
            0xe5, 0x08, 0xc2, 0xce, 0x45, 0x44, 0x55, 0xe9, 0x9b, 0x8e, 0xa0, 0x43, 0xcf, 0x88, 0xa8, 0xbe,
            0xa0, 0xd0, 0xe7, 0xdf, 0x15, 0xfd, 0x63, 0x81, 0xff, 0xa1, 0x6d, 0xf9, 0xdb, 0xb1, 0x0f, 0x0d,
        ])
        XCTAssertEqual(tlkCallKeyEmoji(hash: hash, count: 4), ["\u{1F3ED}", "\u{231A}\u{FE0F}", "\u{1F370}", "\u{1F3E5}"])
        XCTAssertEqual(tlkCallKeyEmoji(hash: hash, count: 2), ["\u{1F3ED}", "\u{231A}\u{FE0F}"])

        // The top bit of each 8-byte group is cleared.
        XCTAssertEqual(tlkCallKeyEmoji(hash: Data(repeating: 0xff, count: 32), count: 4), Array(repeating: "\u{1F48D}", count: 4))
    }

    func testCallKeyEmojiNeedsExactly32Bytes() {
        XCTAssertEqual(tlkCallKeyEmoji(hash: Data(repeating: 1, count: 31), count: 4), [])
        XCTAssertEqual(tlkCallKeyEmoji(hash: Data(repeating: 1, count: 33), count: 4), [])
        // A slice that does not start at index 0 (VideoChatScreen passes `prefix(32)` of a longer hash).
        let longer = Data((0 ..< 40).map { UInt8($0) })
        XCTAssertEqual(tlkCallKeyEmoji(hash: longer.dropFirst(0).prefix(32), count: 4), tlkCallKeyEmoji(hash: Data((0 ..< 32).map { UInt8($0) }), count: 4))
        let shifted = Data((0 ..< 40).map { UInt8($0) }).dropFirst(8)
        XCTAssertEqual(tlkCallKeyEmoji(hash: shifted, count: 4), tlkCallKeyEmoji(hash: Data((8 ..< 40).map { UInt8($0) }), count: 4))
    }

    func testShelfPackerPlacesLikeShelfPack() {
        let packer = TlkShelfPacker(width: 100, height: 100)
        XCTAssertTrue(packer.isEmpty)

        let a = packer.addItem(width: 30, height: 20)
        XCTAssertEqual(a, TlkShelfPackItem(itemId: 0, x: 0, y: 0, width: 30, height: 20))
        let b = packer.addItem(width: 30, height: 20)
        XCTAssertEqual(b, TlkShelfPackItem(itemId: 1, x: 30, y: 0, width: 30, height: 20))
        // Does not fit the first shelf's remaining 40: a new shelf below it.
        let c = packer.addItem(width: 50, height: 10)
        XCTAssertEqual(c, TlkShelfPackItem(itemId: 2, x: 0, y: 20, width: 50, height: 10))
        // Lower than the first shelf: goes there (waste 5 x 20).
        let d = packer.addItem(width: 20, height: 15)
        XCTAssertEqual(d, TlkShelfPackItem(itemId: 3, x: 60, y: 0, width: 20, height: 15))
        XCTAssertFalse(packer.isEmpty)

        // A freed bin of exactly the size is reused.
        packer.removeItem(b.itemId)
        let e = packer.addItem(width: 30, height: 20)
        XCTAssertEqual(e, TlkShelfPackItem(itemId: 4, x: 30, y: 0, width: 30, height: 20))

        // A freed bin that is larger is reused too.
        packer.removeItem(e.itemId)
        let f = packer.addItem(width: 25, height: 18)
        XCTAssertEqual(f, TlkShelfPackItem(itemId: 5, x: 30, y: 0, width: 25, height: 18))

        // No room: -1, and the id is spent.
        let g = packer.addItem(width: 100, height: 80)
        XCTAssertEqual(g, TlkShelfPackItem(itemId: -1, x: 0, y: 0, width: 0, height: 0))
        let h = packer.addItem(width: 100, height: 70)
        XCTAssertEqual(h, TlkShelfPackItem(itemId: 7, x: 0, y: 30, width: 100, height: 70))

        // Removing an unknown or already removed id changes nothing.
        packer.removeItem(b.itemId)
        packer.removeItem(6)
        packer.removeItem(1000)
        for item in [a, c, d, f] {
            packer.removeItem(item.itemId)
            XCTAssertFalse(packer.isEmpty)
        }
        packer.removeItem(h.itemId)
        XCTAssertTrue(packer.isEmpty)
    }

    func testShelfPackerPrefersAFreedBinOverALessWastefulShelf() {
        let packer = TlkShelfPacker(width: 100, height: 100)
        _ = packer.addItem(width: 10, height: 10)
        let tall = packer.addItem(width: 40, height: 30)
        XCTAssertEqual(tall, TlkShelfPackItem(itemId: 1, x: 0, y: 10, width: 40, height: 30))
        _ = packer.addItem(width: 40, height: 30)
        packer.removeItem(tall.itemId)
        // The first shelf would waste 1 x 20, the freed bin 40 x 30 - 20 x 9; shelf-pack still takes the bin.
        XCTAssertEqual(packer.addItem(width: 20, height: 9), TlkShelfPackItem(itemId: 3, x: 0, y: 10, width: 20, height: 9))
    }

    func testShelfPackerDefaultSize() {
        let packer = TlkShelfPacker(width: 0, height: -1)
        XCTAssertEqual(packer.addItem(width: 64, height: 64), TlkShelfPackItem(itemId: 0, x: 0, y: 0, width: 64, height: 64))
        XCTAssertEqual(packer.addItem(width: 1, height: 1).itemId, -1)
    }

    func testKeyVisualizationGrid() {
        // SHA-1 and SHA-256 of "key".
        let key = Data([
            0xa6, 0x2f, 0x22, 0x25, 0xbf, 0x70, 0xbf, 0xac, 0xcb, 0xc7, 0xf1, 0xef, 0x2a, 0x39, 0x78, 0x36, 0x71, 0x73,
            0x77, 0xde,
        ])
        let additional = Data([
            0x2c, 0x70, 0xe1, 0x2b, 0x7a, 0x06, 0x46, 0xf9, 0x22, 0x79, 0xf4, 0x27, 0xc7, 0xb3, 0x8e, 0x73,
            0x34, 0xd8, 0xe5, 0x38, 0x9c, 0xff, 0x16, 0x7a, 0x1d, 0xc3, 0x0e, 0x73, 0xf8, 0x26, 0xb6, 0x83,
        ])
        let withAdditional = TlkKeyVisualizationGrid(key: key, additionalKey: additional)
        XCTAssertEqual(withAdditional.side, 12)
        XCTAssertEqual(
            withAdditional.colorIndices.map(String.init).joined(),
            "212233202020112033320031333203223203310310333323222012300231213003200031102332202231210021011233202012310133312031033032230230310130021311230230"
        )
        let alone = TlkKeyVisualizationGrid(key: key, additionalKey: nil)
        XCTAssertEqual(alone.side, 8)
        XCTAssertEqual(alone.colorIndices.map(String.init).joined(), "2122332020201120333200313332032232033103103333232220123002312130")
    }

    func testDeviceUptime() {
        var bootTime: Int32 = 0
        let uptime = tlkDeviceUptimeSeconds(bootTime: &bootTime)
        XCTAssertGreaterThan(uptime, 0)
        XCTAssertGreaterThan(bootTime, 0)
        let now = Int32(truncatingIfNeeded: Int(Date().timeIntervalSince1970))
        XCTAssertLessThanOrEqual(abs(now - bootTime - uptime), 2)
    }
}
