import Foundation
import XCTest
@testable import SwiftTL

private func runTool(_ arguments: [String]) throws -> (Int32, String) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/bin/xcrun")
    process.arguments = arguments
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = pipe
    try process.run()
    let output = String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8) ?? ""
    process.waitUntilExit()
    return (process.terminationStatus, output)
}

/// The base64 lines of the generated literal, joined.
func schemaDataBase64(_ source: String) -> String {
    let start = source.range(of: "SchemaCompressedBase64 = \"\"\"\n")!.upperBound
    let end = source.range(of: "\"\"\"", range: start ..< source.endIndex)!.lowerBound
    return source[start ..< end].replacingOccurrences(of: "\n", with: "")
}

final class SchemaDataGenerationTests: XCTestCase {
    // Only the table and its constants are generated; the runtime is TelegramApi's own Swift.
    func testEmitsOnlyTheSchemaData() throws {
        let files = try SchemaDataGenerator.generate(layout: try layoutForTestSchema(), schemaHash: 0x1234)
        XCTAssertEqual(Array(files.keys), ["TLApiSchemaData.swift"])
    }

    func testCountsAndHash() throws {
        let files = try SchemaDataGenerator.generate(layout: try layoutForTestSchema(), schemaHash: 0x1234)
        let source = files["TLApiSchemaData.swift"]!
        XCTAssertTrue(source.contains("let TLApiTypeCount: UInt32 = 7\n"))
        XCTAssertTrue(source.contains("let TLApiConstructorCount: UInt32 = 9\n"))
        XCTAssertTrue(source.contains("let TLApiFunctionCount: UInt32 = 2\n"))
        XCTAssertTrue(source.contains("let TLApiSchemaHash: UInt64 = 0x1234\n"))
        XCTAssertFalse(source.contains("#import"))
    }

    func testGeneratedSwiftTypechecks() throws {
        let files = try SchemaDataGenerator.generate(layout: try layoutForTestSchema(), schemaHash: 0x1234)
        let root = FileManager.default.temporaryDirectory.appendingPathComponent("swifttl-data-\(UUID().uuidString)")
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        let source = root.appendingPathComponent("TLApiSchemaData.swift")
        try files["TLApiSchemaData.swift"]!.write(to: source, atomically: true, encoding: .utf8)
        let probe = root.appendingPathComponent("probe.swift")
        try """
        import Foundation
        func probe() -> (Int, UInt32, UInt32, UInt32, UInt64) {
            let bytes = Data(base64Encoded: TLApiSchemaCompressedBase64, options: .ignoreUnknownCharacters)!
            return (bytes.count - TLApiSchemaCompressedLength, TLApiTypeCount, TLApiConstructorCount, TLApiFunctionCount, TLApiSchemaHash)
        }
        """.write(to: probe, atomically: true, encoding: .utf8)
        let (status, output) = try runTool(["swiftc", "-typecheck", "-warnings-as-errors", source.path, probe.path])
        XCTAssertEqual(status, 0, output)
    }
}
