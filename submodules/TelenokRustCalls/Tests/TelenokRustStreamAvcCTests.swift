import XCTest
@testable import TelenokRustCallsCore

/// A stream part's `avcC` → the parameter sets for VideoToolbox (docs/calls-rust.md, group calls
/// step 5).
final class TelenokRustStreamAvcCTests: XCTestCase {
    func testParameterSetsAndLengthSize() {
        let payload = Data([1, 0x42, 0xc0, 0x1f, 0xff, 0xe1, 0, 3, 0x67, 0x42, 0xc0, 1, 0, 2, 0x68, 0xce])
        let avcC = TelenokRustStreamAvcC.parse(payload)
        XCTAssertEqual(avcC, TelenokRustStreamAvcC(sps: [Data([0x67, 0x42, 0xc0])], pps: [Data([0x68, 0xce])], nalUnitHeaderLength: 4))
    }

    func testRejectsBrokenPayloads() {
        // Version 0.
        XCTAssertNil(TelenokRustStreamAvcC.parse(Data([0, 0x42, 0xc0, 0x1f, 0xff, 0xe1, 0, 1, 0x67, 1, 0, 1, 0x68])))
        // A 3-byte length size.
        XCTAssertNil(TelenokRustStreamAvcC.parse(Data([1, 0x42, 0xc0, 0x1f, 0xfe, 0xe1, 0, 1, 0x67, 1, 0, 1, 0x68])))
        // The PPS runs past the end.
        XCTAssertNil(TelenokRustStreamAvcC.parse(Data([1, 0x42, 0xc0, 0x1f, 0xff, 0xe1, 0, 1, 0x67, 1, 0, 5, 0x68])))
        // No PPS.
        XCTAssertNil(TelenokRustStreamAvcC.parse(Data([1, 0x42, 0xc0, 0x1f, 0xff, 0xe1, 0, 1, 0x67, 0])))
        XCTAssertNil(TelenokRustStreamAvcC.parse(Data([1, 2, 3])))
    }
}
