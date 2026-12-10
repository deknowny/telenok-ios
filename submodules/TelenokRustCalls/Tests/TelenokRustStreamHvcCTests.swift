import XCTest
@testable import TelenokRustCallsCore

/// An RTMP stream part's `hvcC` → the parameter sets for VideoToolbox, its `esds` → the AAC
/// cookie (docs/calls-rust.md, group calls step 5).
final class TelenokRustStreamHvcCTests: XCTestCase {
    /// 22 header bytes (version 1, lengthSizeMinusOne in byte 21), then the arrays.
    private func hvcC(lengthSizeMinusOne: UInt8, arrays: [(UInt8, [[UInt8]])]) -> Data {
        var bytes: [UInt8] = [1] + [UInt8](repeating: 0, count: 20) + [0xfc | lengthSizeMinusOne, UInt8(arrays.count)]
        for (type, units) in arrays {
            bytes += [0x80 | type, 0, UInt8(units.count)]
            for unit in units {
                bytes += [0, UInt8(unit.count)] + unit
            }
        }
        return Data(bytes)
    }

    func testParameterSetsInOrderAndLengthSize() {
        let payload = hvcC(lengthSizeMinusOne: 3, arrays: [
            (32, [[0x40, 0x01]]),
            (33, [[0x42, 0x01, 0x01]]),
            (34, [[0x44, 0x01]]),
            // A prefix SEI array is skipped.
            (39, [[0x4e, 0x01, 0x05]]),
        ])
        XCTAssertEqual(TelenokRustStreamHvcC.parse(payload), TelenokRustStreamHvcC(parameterSets: [Data([0x40, 0x01]), Data([0x42, 0x01, 0x01]), Data([0x44, 0x01])], nalUnitHeaderLength: 4))
    }

    func testRejectsBrokenPayloads() {
        // No PPS.
        XCTAssertNil(TelenokRustStreamHvcC.parse(hvcC(lengthSizeMinusOne: 3, arrays: [(32, [[0x40]]), (33, [[0x42]])])))
        // A 3-byte length size.
        XCTAssertNil(TelenokRustStreamHvcC.parse(hvcC(lengthSizeMinusOne: 2, arrays: [(32, [[0x40]]), (33, [[0x42]]), (34, [[0x44]])])))
        // Runs past the end.
        var cut = [UInt8](hvcC(lengthSizeMinusOne: 3, arrays: [(32, [[0x40]]), (33, [[0x42]]), (34, [[0x44, 0x01]])]))
        cut.removeLast()
        XCTAssertNil(TelenokRustStreamHvcC.parse(Data(cut)))
        // Version 0, short.
        var version0 = [UInt8](hvcC(lengthSizeMinusOne: 3, arrays: [(32, [[0x40]]), (33, [[0x42]]), (34, [[0x44]])]))
        version0[0] = 0
        XCTAssertNil(TelenokRustStreamHvcC.parse(Data(version0)))
        XCTAssertNil(TelenokRustStreamHvcC.parse(Data([1, 2, 3])))
    }

    /// version/flags + ES_Descriptor { ES_ID, flags, DecoderConfigDescriptor { 0x40 …, DSI } , SL }.
    private func esds(dsi: [UInt8], esFlags: UInt8 = 0, extra: [UInt8] = []) -> Data {
        var dcd: [UInt8] = [0x40, 0x15] + [UInt8](repeating: 0, count: 11)
        dcd += [0x05, UInt8(dsi.count)] + dsi
        var es: [UInt8] = [0, 1, esFlags] + extra + [0x04, UInt8(dcd.count)] + dcd
        es += [0x06, 0x01, 0x02]
        return Data([0, 0, 0, 0, 0x03, UInt8(es.count)] + es)
    }

    func testEsdsCookieAndObjectType() {
        let lc = esds(dsi: [0x11, 0x90])
        let parsed = TelenokRustStreamEsds.parse(lc)
        XCTAssertEqual(parsed?.cookie, lc.subdata(in: 4 ..< lc.count))
        XCTAssertEqual(parsed?.objectType, 2)
        // HE-AAC (SBR, explicit) and an ES descriptor with a dependsOn id and a URL.
        XCTAssertEqual(TelenokRustStreamEsds.parse(esds(dsi: [0x2b, 0x11, 0x88, 0x00]))?.objectType, 5)
        XCTAssertEqual(TelenokRustStreamEsds.parse(esds(dsi: [0x11, 0x90], esFlags: 0xc0, extra: [0, 7, 2, 0x61, 0x62]))?.objectType, 2)
        // The escape: 31 then 6 bits (32 + 10 = 42, USAC).
        XCTAssertEqual(TelenokRustStreamEsds.parse(esds(dsi: [0xf9, 0x40, 0x00]))?.objectType, 42)
        XCTAssertNil(TelenokRustStreamEsds.parse(Data([0, 0, 0, 0, 0x04])))
    }
}
