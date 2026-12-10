import Foundation
import XCTest
@testable import TlkNetworkUsage

final class TlkNetworkUsageTests: XCTestCase {
    private func temporaryPath() -> String {
        let directory = NSTemporaryDirectory() + "TlkNetworkUsageTests-" + UUID().uuidString
        try! FileManager.default.createDirectory(atPath: directory, withIntermediateDirectories: true)
        return directory + "/network-stats"
    }

    private func info(path: String) -> TlkNetworkUsageInfo {
        return TlkNetworkUsageInfo(filePath: path, incomingCellularKey: 4, outgoingCellularKey: 5, incomingOtherKey: 6, outgoingOtherKey: 7)
    }

    private func stats(_ manager: TlkNetworkUsageManager, keys: [Int32]) -> [Int32: Int64] {
        let done = expectation(description: "stats")
        let box = ResultBox()
        manager.currentStats(keys: keys, completion: { value in
            box.set(value)
            done.fulfill()
        })
        wait(for: [done], timeout: 5.0)
        return box.get()
    }

    func testMissingFileReadsZero() {
        let path = temporaryPath()
        XCTAssertEqual(TlkNetworkUsageFile.read(path: path, keys: [0, 3, 81]), [0: 0, 3: 0, 81: 0])
    }

    func testBytesGoToTheCategorySlots() {
        let path = temporaryPath()
        let manager = TlkNetworkUsageManager(info: info(path: path))
        manager.addIncomingBytes(100, interface: .cellular)
        manager.addOutgoingBytes(20, interface: .cellular)
        manager.addIncomingBytes(7, interface: .other)
        manager.addOutgoingBytes(3, interface: .other)
        manager.addIncomingBytes(1, interface: .cellular)
        manager.addIncomingBytes(0, interface: .cellular)
        manager.addIncomingBytes(-5, interface: .cellular)
        XCTAssertEqual(stats(manager, keys: [4, 5, 6, 7, 0]), [4: 101, 5: 20, 6: 7, 7: 3, 0: 0])
    }

    func testTwoManagersOnOneFileAddUp() {
        let path = temporaryPath()
        let first = TlkNetworkUsageManager(info: info(path: path))
        let second = TlkNetworkUsageManager(info: TlkNetworkUsageInfo(filePath: path, incomingCellularKey: 8, outgoingCellularKey: 9, incomingOtherKey: 10, outgoingOtherKey: 11))
        first.addIncomingBytes(10, interface: .other)
        first.flush()
        second.addIncomingBytes(5, interface: .other)
        second.flush()
        first.addIncomingBytes(10, interface: .other)
        first.flush()
        XCTAssertEqual(TlkNetworkUsageFile.read(path: path, keys: [6, 10]), [6: 20, 10: 5])
    }

    func testPendingBytesAreWrittenWhenTheManagerGoes() {
        let path = temporaryPath()
        do {
            let manager = TlkNetworkUsageManager(info: info(path: path))
            manager.addOutgoingBytes(42, interface: .other)
            // Let the queued add run, but not the delayed write.
            manager.reset(keys: [], setKeys: [:])
        }
        // `reset` wrote the pending bytes before it ran; nothing may be lost or doubled on deinit.
        let deadline = Date().addingTimeInterval(2.0)
        while Date() < deadline && TlkNetworkUsageFile.read(path: path, keys: [7])[7] != 42 {
            Thread.sleep(forTimeInterval: 0.01)
        }
        XCTAssertEqual(TlkNetworkUsageFile.read(path: path, keys: [7]), [7: 42])
    }

    func testDelayedWriteHappensWithinTheSyncDelay() {
        let path = temporaryPath()
        let manager = TlkNetworkUsageManager(info: info(path: path))
        manager.addIncomingBytes(9, interface: .cellular)
        let deadline = Date().addingTimeInterval(TlkNetworkUsageManager.syncDelay + 2.0)
        while Date() < deadline && TlkNetworkUsageFile.read(path: path, keys: [4])[4] != 9 {
            Thread.sleep(forTimeInterval: 0.05)
        }
        XCTAssertEqual(TlkNetworkUsageFile.read(path: path, keys: [4]), [4: 9])
        withExtendedLifetime(manager) {}
    }

    func testResetZeroesAndStoresTimestamps() {
        let path = temporaryPath()
        let manager = TlkNetworkUsageManager(info: info(path: path))
        manager.addIncomingBytes(100, interface: .cellular)
        manager.addIncomingBytes(50, interface: .other)
        let done = expectation(description: "reset")
        manager.reset(keys: [4], setKeys: [81: 1_700_000_000], completion: {
            done.fulfill()
        })
        wait(for: [done], timeout: 5.0)
        XCTAssertEqual(stats(manager, keys: [4, 6, 81]), [4: 0, 6: 50, 81: 1_700_000_000])
    }

    /// The layout MtProtoKit's manager wrote: slot `key` is a native Int64 at `key * 8`.
    func testFileLayoutIsEightBytesPerSlot() throws {
        let path = temporaryPath()
        TlkNetworkUsageFile.reset(path: path, reset: [], set: [2: 0x0102030405060708, 0: -1])
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        XCTAssertEqual(data.count, 24)
        var expected = Data()
        var minusOne: Int64 = -1
        var zero: Int64 = 0
        var value: Int64 = 0x0102030405060708
        expected.append(Data(bytes: &minusOne, count: 8))
        expected.append(Data(bytes: &zero, count: 8))
        expected.append(Data(bytes: &value, count: 8))
        XCTAssertEqual(data, expected)
        XCTAssertEqual(TlkNetworkUsageFile.read(path: path, keys: [0, 1, 2, 3]), [0: -1, 1: 0, 2: 0x0102030405060708, 3: 0])
    }
}

private final class ResultBox: @unchecked Sendable {
    private let lock = NSLock()
    private var value: [Int32: Int64] = [:]

    func set(_ value: [Int32: Int64]) {
        self.lock.lock()
        self.value = value
        self.lock.unlock()
    }

    func get() -> [Int32: Int64] {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        return self.value
    }
}
