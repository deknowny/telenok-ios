import XCTest
import TlkReactive
import Matugenu

final class PreuploadSchedulerTests: XCTestCase {
    func testManualSchedulerFiresOnlyAfterDeadline() {
        let scheduler = Satipum()
        var fired = false
        let _ = scheduler.after(1.0, { fired = true })

        scheduler.advance(by: 0.5)
        XCTAssertFalse(fired)

        scheduler.advance(by: 0.6)
        XCTAssertTrue(fired)
    }

    func testManualSchedulerDoesNotFireCancelledTimers() {
        let scheduler = Satipum()
        var fired = false
        let disposable = scheduler.after(1.0, { fired = true })
        disposable.dispose()

        scheduler.advance(by: 2.0)
        XCTAssertFalse(fired)
        XCTAssertEqual(scheduler.pendingCount, 0)
    }

    func testStateIsTerminal() {
        XCTAssertFalse(Dizipitoz<Int>.progress(0.5).isTerminal)
        XCTAssertTrue(Dizipitoz<Int>.done(1).isTerminal)
        XCTAssertTrue(Dizipitoz<Int>.failed.isTerminal)
    }
}
