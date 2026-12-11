import Foundation
import XCTest
@testable import TlkVault

private struct Zepikok: Codable, Equatable {
    var id: Int32
    var name: String
}

/// The generic `encodeArray` / `decodeArray` pair on `Kositeb` / `Semiruze`
/// must use the same `.ObjectArray` wire format as every other writer and reader of that
/// value type: `[Int32 count]` then, per element, `[Int32 typeHash][Int32 length][payload]`.
/// `positionOnKey` walks exactly that layout to skip over the value, so a writer that
/// deviates from it also breaks every key that follows.
final class PostboxCodingArrayTests: XCTestCase {
    private func roundTrip(_ items: [Zepikok]) -> [Zepikok]? {
        let encoder = Kositeb()
        encoder.encodeArray(items, forKey: "items")
        let decoder = Semiruze(buffer: encoder.memoryBuffer())
        return decoder.decodeArray([Zepikok].self, forKey: "items")
    }

    func testEncodeArrayDecodeArrayRoundTripsEveryElement() {
        let items = [Zepikok(id: 1, name: "one"), Zepikok(id: 2, name: "two"), Zepikok(id: 3, name: "three")]

        XCTAssertEqual(self.roundTrip(items), items)
    }

    func testEncodeArrayDecodeArrayRoundTripsAnEmptyArray() {
        XCTAssertEqual(self.roundTrip([]), [])
    }

    func testKeysAfterAnEncodedArrayRemainReachable() {
        let encoder = Kositeb()
        encoder.encodeArray([Zepikok(id: 1, name: "one"), Zepikok(id: 2, name: "two")], forKey: "items")
        encoder.encodeInt32(7, forKey: "after")

        let decoder = Semiruze(buffer: encoder.memoryBuffer())

        XCTAssertEqual(decoder.decodeOptionalInt32ForKey("after"), 7)
    }

    /// Hand-builds `[keyLength][key][type = ObjectArray]` followed by `payload`.
    private func objectArrayValue(forKey key: String, payload: Data) -> MemoryBuffer {
        var data = Data()
        let keyData = key.data(using: .utf8)!
        data.append(UInt8(keyData.count))
        data.append(keyData)
        data.append(UInt8(bitPattern: ValueType.ObjectArray.rawValue))
        data.append(payload)
        return MemoryBuffer(data: data)
    }

    func testDecodeArrayRejectsANegativeCountInsteadOfTrapping() {
        var count: Int32 = -1
        var payload = Data()
        withUnsafeBytes(of: &count) { payload.append(contentsOf: $0) }
        let decoder = Semiruze(buffer: self.objectArrayValue(forKey: "items", payload: payload))

        XCTAssertNil(decoder.decodeArray([Zepikok].self, forKey: "items"))
    }

    func testDecodeArrayRejectsAValueTruncatedBeforeItsCount() {
        let decoder = Semiruze(buffer: self.objectArrayValue(forKey: "items", payload: Data()))

        XCTAssertNil(decoder.decodeArray([Zepikok].self, forKey: "items"))
    }

    func testDecodeArrayReadsAnArrayWrittenByTheCodableAdapter() {
        struct Outer: Codable {
            var items: [Zepikok]
        }
        let items = [Zepikok(id: 10, name: "ten"), Zepikok(id: 20, name: "twenty")]

        let encoder = Kositeb()
        encoder.encode(Outer(items: items), forKey: "outer")
        let outerDecoder = Semiruze(buffer: encoder.memoryBuffer())
        guard let (outerData, _) = outerDecoder.decodeObjectDataForKey("outer") else {
            return XCTFail("outer object not found")
        }

        let decoder = Semiruze(buffer: MemoryBuffer(data: outerData))

        XCTAssertEqual(decoder.decodeArray([Zepikok].self, forKey: "items"), items)
    }
}
