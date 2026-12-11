import XCTest
import Foundation
import TlkLiveUpload

final class TlkLiveUploadTests: XCTestCase {
    func testProgressReportsOnlyAfterMoreThanAStep() {
        var progress = TlkLiveUploadProgress()
        XCTAssertFalse(progress.shouldReport(size: 0))
        XCTAssertFalse(progress.shouldReport(size: 32 * 1024))
        XCTAssertTrue(progress.shouldReport(size: 32 * 1024 + 1))
        XCTAssertEqual(progress.lastReportedSize, 32 * 1024 + 1)
        XCTAssertFalse(progress.shouldReport(size: 64 * 1024))
        XCTAssertTrue(progress.shouldReport(size: 64 * 1024 + 2))
    }

    func testProgressNeverReportsAShrink() {
        var progress = TlkLiveUploadProgress(step: 10)
        XCTAssertTrue(progress.shouldReport(size: 100))
        XCTAssertFalse(progress.shouldReport(size: 50))
        XCTAssertEqual(progress.lastReportedSize, 100)
    }

    func testFirstGrowthStartsTheUpload() {
        var state = TlkLiveUploadState()
        XCTAssertTrue(state.isAwaitingFirstData)
        let snapshot = state.grew(path: "/tmp/a.mp4", size: 40_000)
        XCTAssertFalse(state.isAwaitingFirstData)
        XCTAssertEqual(snapshot, TlkLiveUploadSnapshot(path: "/tmp/a.mp4", availableSize: 40_000, isComplete: false))
    }

    func testCompleteKeepsTheLastSizeAndPath() {
        var state = TlkLiveUploadState()
        state.grew(path: "/tmp/a.mp4", size: 40_000)
        state.grew(path: "/tmp/a.mp4", size: 90_000)
        XCTAssertEqual(state.complete(), TlkLiveUploadSnapshot(path: "/tmp/a.mp4", availableSize: 90_000, isComplete: true))
    }

    func testCompleteWithoutDataGivesNothing() {
        var state = TlkLiveUploadState()
        XCTAssertNil(state.complete())
        XCTAssertTrue(state.isAwaitingFirstData)
    }

    func testGrowthAfterCompleteStaysComplete() {
        var state = TlkLiveUploadState()
        state.grew(path: "/tmp/a.mp4", size: 10)
        _ = state.complete()
        XCTAssertEqual(state.grew(path: "/tmp/a.mp4", size: 20).isComplete, true)
    }

    func testFileSizeOfMissingFileIsNil() {
        XCTAssertNil(TlkFileGrowthWatcher.fileSize(path: "/nonexistent/tlk-live-upload"))
    }

    func testWatcherReportsAGrowingFile() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-live-upload-\(UUID().uuidString).bin")
        try Data(count: 1000).write(to: url)
        defer {
            try? FileManager.default.removeItem(at: url)
        }

        let reported = expectation(description: "growth reported")
        let watcher = TlkFileGrowthWatcher(path: url.path, interval: .milliseconds(20), step: 500, onGrowth: { path, size in
            if path == url.path && size == 1000 {
                reported.fulfill()
            }
        })
        wait(for: [reported], timeout: 2.0)
        watcher.stop()
    }

    func testWatcherIsQuietWhileTheFileDoesNotGrowEnough() throws {
        let url = FileManager.default.temporaryDirectory.appendingPathComponent("tlk-live-upload-\(UUID().uuidString).bin")
        try Data(count: 100).write(to: url)
        defer {
            try? FileManager.default.removeItem(at: url)
        }

        let reported = expectation(description: "no growth reported")
        reported.isInverted = true
        let watcher = TlkFileGrowthWatcher(path: url.path, interval: .milliseconds(20), step: 500, onGrowth: { _, _ in
            reported.fulfill()
        })
        wait(for: [reported], timeout: 0.2)
        watcher.stop()
    }
}
