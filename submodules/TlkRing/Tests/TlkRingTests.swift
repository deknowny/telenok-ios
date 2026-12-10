import XCTest
import CoreGraphics
import TlkRing

private struct Words: TlkRingWording {
    var missedShort: String { "Missed" }
    var outgoingShort: String { "Outgoing" }
    var incomingShort: String { "Incoming" }
    func spokenMissed(video: Bool) -> String { video ? "Missed video call" : "Missed voice call" }
    func spokenOutgoing(video: Bool) -> String { video ? "Outgoing video call" : "Outgoing voice call" }
    func spokenIncoming(video: Bool) -> String { video ? "Incoming video call" : "Incoming voice call" }
    func seconds(_ value: Int32) -> String { "\(value) sec" }
    func minutes(_ value: Int32) -> String { "\(value) min" }
    func withDuration(_ direction: String, _ duration: String) -> String { "\(direction) (\(duration))" }
}

private func direct(incoming: Bool, missed: Bool = false, duration: Int32? = nil, video: Bool = false, at timestamp: Int32 = 1_000) -> TlkRingLogRecord {
    return TlkRingLogRecord(isIncoming: incoming, isVideo: video, timestamp: timestamp, kind: .direct(missed: missed, duration: duration))
}

private func group(incoming: Bool, declined: Bool = false, duration: Int32? = nil, people: [Int64], at timestamp: Int32 = 1_000) -> TlkRingLogRecord {
    return TlkRingLogRecord(isIncoming: incoming, isVideo: false, timestamp: timestamp, kind: .group(declined: declined, duration: duration, people: people))
}

final class TlkRingLogTests: XCTestCase {
    func testOneOutgoingCallShowsItsDuration() {
        let facts = TlkRingRowFacts.collect([direct(incoming: false, duration: 75)], now: 2_000)
        XCTAssertTrue(facts.hasOutgoing)
        XCTAssertFalse(facts.hasIncoming)
        XCTAssertEqual(facts.duration, 75)
        XCTAssertFalse(facts.titleIsAlert)
        XCTAssertEqual(TlkRingStatusLine.of(facts), .outgoing(seconds: 75))
        let text = TlkRingStatusLine.of(facts).text(wording: Words(), video: false)
        XCTAssertEqual(text.shown, "Outgoing (1 min)")
        XCTAssertEqual(text.spoken, "Outgoing voice call (1 min)")
    }

    func testShortCallInSeconds() {
        let facts = TlkRingRowFacts.collect([direct(incoming: true, duration: 59, video: true)], now: 2_000)
        let text = TlkRingStatusLine.of(facts).text(wording: Words(), video: facts.isVideo)
        XCTAssertEqual(text.shown, "Incoming (59 sec)")
        XCTAssertEqual(text.spoken, "Incoming video call (59 sec)")
    }

    func testZeroOrNoDurationShowsDirectionOnly() {
        XCTAssertEqual(TlkRingStatusLine.of(TlkRingRowFacts.collect([direct(incoming: false, duration: 0)], now: 0)), .outgoing(seconds: nil))
        XCTAssertEqual(TlkRingStatusLine.of(TlkRingRowFacts.collect([direct(incoming: true)], now: 0)), .incoming(seconds: nil))
        XCTAssertEqual(TlkRingStatusLine.incoming(seconds: nil).text(wording: Words(), video: false).shown, "Incoming")
    }

    func testSeveralCallsHideTheDuration() {
        let facts = TlkRingRowFacts.collect([direct(incoming: false, duration: 30), direct(incoming: false, duration: 40)], now: 0)
        XCTAssertNil(facts.duration)
        // The old row's quirk, kept: a first call without a duration also hides a single later one's.
        let quirk = TlkRingRowFacts.collect([direct(incoming: false, duration: nil), direct(incoming: false, duration: 40)], now: 0)
        XCTAssertNil(quirk.duration)
        // Three calls: the second clears it, the third does not bring it back.
        let three = TlkRingRowFacts.collect([direct(incoming: false, duration: 1), direct(incoming: false, duration: 2), direct(incoming: false, duration: 3)], now: 0)
        XCTAssertNil(three.duration)
    }

    func testMissedWinsAndPaintsTheTitle() {
        let facts = TlkRingRowFacts.collect([direct(incoming: false, duration: 10), direct(incoming: true, missed: true)], now: 0)
        XCTAssertTrue(facts.hasMissed)
        XCTAssertTrue(facts.titleIsAlert)
        XCTAssertEqual(TlkRingStatusLine.of(facts), .missed)
        XCTAssertEqual(TlkRingStatusLine.missed.text(wording: Words(), video: true).spoken, "Missed video call")
    }

    func testOutgoingMissedIsNotMissed() {
        let facts = TlkRingRowFacts.collect([direct(incoming: false, missed: true)], now: 0)
        XCTAssertFalse(facts.hasMissed)
        XCTAssertFalse(facts.titleIsAlert)
    }

    func testBothDirections() {
        let facts = TlkRingRowFacts.collect([direct(incoming: true, duration: 5), direct(incoming: false, duration: 6)], now: 0)
        XCTAssertEqual(TlkRingStatusLine.of(facts), .outgoingAndIncoming)
        let text = TlkRingStatusLine.outgoingAndIncoming.text(wording: Words(), video: false)
        XCTAssertEqual(text.shown, "Outgoing, Incoming")
        XCTAssertEqual(text.spoken, "Outgoing voice call, Incoming voice call")
    }

    func testLastCallDecidesVideo() {
        XCTAssertFalse(TlkRingRowFacts.collect([direct(incoming: false, video: true), direct(incoming: false, video: false)], now: 0).isVideo)
        XCTAssertTrue(TlkRingRowFacts.collect([direct(incoming: false), direct(incoming: false, video: true)], now: 0).isVideo)
    }

    func testIncomingGroupCallMissedAfterTimeout() {
        let fresh = TlkRingRowFacts.collect([group(incoming: true, people: [1, 2], at: 1_000)], now: 1_030)
        XCTAssertFalse(fresh.hasMissed)
        XCTAssertFalse(fresh.titleIsAlert)
        let old = TlkRingRowFacts.collect([group(incoming: true, people: [1, 2], at: 1_000)], now: 1_031)
        XCTAssertTrue(old.hasMissed)
        XCTAssertTrue(old.titleIsAlert)
    }

    func testDeclinedGroupCallIsAlertButNotMissed() {
        let facts = TlkRingRowFacts.collect([group(incoming: true, declined: true, people: [1], at: 0)], now: 10_000)
        XCTAssertTrue(facts.isDeclined)
        XCTAssertTrue(facts.titleIsAlert)
        XCTAssertFalse(facts.hasMissed)
        XCTAssertEqual(TlkRingStatusLine.of(facts), .incoming(seconds: nil))
    }

    func testGroupPeopleOnceInOrder() {
        let facts = TlkRingRowFacts.collect([group(incoming: false, people: [5, 7, 9]), group(incoming: false, people: [5, 3, 7])], now: 0)
        XCTAssertEqual(facts.groupPeople, [5, 7, 9, 3])
        XCTAssertTrue(facts.isGroup)
    }

    func testPersonTitle() {
        XCTAssertEqual(TlkRingTitle.person(firstName: "Anna", lastName: "Petrova", deletedName: "Deleted", count: 1), "Anna Petrova")
        XCTAssertEqual(TlkRingTitle.person(firstName: "Anna", lastName: "Petrova", deletedName: "Deleted", count: 3), "Anna Petrova (3)")
        // One name alone carries no count (the old row's rule).
        XCTAssertEqual(TlkRingTitle.person(firstName: "Anna", lastName: nil, deletedName: "Deleted", count: 3), "Anna")
        XCTAssertEqual(TlkRingTitle.person(firstName: "", lastName: "Petrova", deletedName: "Deleted", count: 2), "Petrova")
        XCTAssertEqual(TlkRingTitle.person(firstName: nil, lastName: "", deletedName: "Deleted", count: 2), "Deleted")
        XCTAssertEqual(TlkRingTitle.group(names: ["You", "Anna", "Boris"]), "You, Anna, Boris")
    }

    func testSpokenValue() {
        XCTAssertEqual(TlkRingTitle.spokenValue(status: "Outgoing voice call", date: "12:30"), "Outgoing voice call, 12:30")
        XCTAssertEqual(TlkRingTitle.spokenValue(status: "", date: "12:30"), "12:30")
    }
}

final class TlkRingGeometryTests: XCTestCase {
    func testDefaultTextSize() {
        let geometry = TlkRingRowGeometry(width: 390.0, baseFontSize: 17.0, look: .glass, isEditing: false, editingOffset: 0.0, leftSafe: 0.0, rightSafe: 0.0)
        XCTAssertEqual(geometry.statusFontSize, 14.0)
        XCTAssertEqual(geometry.dateFontSize, 15.0)
        XCTAssertEqual(geometry.avatarDiameter, 40.0)
        XCTAssertEqual(geometry.groupAvatarDiameter, 30.0)
        XCTAssertEqual(geometry.leftInset, 86.0)
        XCTAssertEqual(geometry.rightInset, 13.0)
        XCTAssertEqual(geometry.infoRightInset, 12.0)
        XCTAssertEqual(geometry.dateRightInset, 46.0)
        XCTAssertEqual(geometry.separatorRightInset, 16.0)
        XCTAssertEqual(geometry.verticalInset, 8.0)
        XCTAssertEqual(geometry.contentHeight(titleHeight: 20.0, statusHeight: 16.0), 51.0)
        XCTAssertEqual(geometry.dateWidthLimit, 291.0)
        XCTAssertEqual(geometry.titleWidthLimit(dateWidth: 40.0, badgeWidth: 0.0), 208.0)
        XCTAssertEqual(geometry.titleWidthLimit(dateWidth: 40.0, badgeWidth: 16.0), 189.0)
        XCTAssertEqual(geometry.statusWidthLimit(dateWidth: 40.0), 208.0)
    }

    func testLargeTextCapsAvatars() {
        let geometry = TlkRingRowGeometry(width: 390.0, baseFontSize: 23.0, look: .legacy, isEditing: false, editingOffset: 0.0, leftSafe: 0.0, rightSafe: 0.0)
        XCTAssertEqual(geometry.avatarDiameter, 40.0)
        XCTAssertEqual(geometry.groupAvatarDiameter, 30.0)
        XCTAssertEqual(geometry.statusFontSize, 18.0)
        XCTAssertEqual(geometry.dateFontSize, 20.0)
        XCTAssertEqual(geometry.verticalInset, 6.0)
        XCTAssertEqual(geometry.separatorRightInset, 0.0)
        let small = TlkRingRowGeometry(width: 390.0, baseFontSize: 14.0, look: .legacy, isEditing: false, editingOffset: 0.0, leftSafe: 0.0, rightSafe: 0.0)
        XCTAssertEqual(small.avatarDiameter, 32.0)
        XCTAssertEqual(small.groupAvatarDiameter, 24.0)
        XCTAssertEqual(small.leftInset, 78.0)
    }

    func testEditingShiftsAndNarrows() {
        let geometry = TlkRingRowGeometry(width: 390.0, baseFontSize: 17.0, look: .glass, isEditing: true, editingOffset: 38.0, leftSafe: 0.0, rightSafe: 0.0)
        XCTAssertEqual(geometry.leftInset, 124.0)
        XCTAssertEqual(geometry.dateRightInset, 51.0)
        XCTAssertEqual(geometry.infoRightInset, -24.0)
        XCTAssertEqual(geometry.titleWidthLimit(dateWidth: 40.0, badgeWidth: 0.0), 205.0)
        XCTAssertEqual(geometry.dateFrame(height: 52.0, reveal: 0.0, size: CGSize(width: 40.0, height: 18.0)).minX, 337.0)
        // Not editing: the offset is ignored.
        let still = TlkRingRowGeometry(width: 390.0, baseFontSize: 17.0, look: .glass, isEditing: false, editingOffset: 38.0, leftSafe: 0.0, rightSafe: 0.0)
        XCTAssertEqual(still.editingOffset, 0.0)
        XCTAssertEqual(still.leftInset, 86.0)
    }

    func testFrames() {
        let geometry = TlkRingRowGeometry(width: 390.0, baseFontSize: 17.0, look: .glass, isEditing: false, editingOffset: 0.0, leftSafe: 0.0, rightSafe: 0.0)
        let height: CGFloat = 52.0
        XCTAssertEqual(geometry.avatarFrame(height: height, reveal: 0.0), CGRect(x: 34.0, y: 6.0, width: 40.0, height: 40.0))
        XCTAssertEqual(geometry.avatarFrame(height: height, reveal: -74.0).minX, -40.0)
        XCTAssertEqual(geometry.groupAvatarsFrame(height: height, reveal: 0.0, stackSize: CGSize(width: 74.0, height: 30.0)), CGRect(x: 17.0, y: 11.0, width: 74.0, height: 30.0))
        let title = geometry.titleFrame(reveal: 0.0, size: CGSize(width: 120.0, height: 21.0))
        XCTAssertEqual(title, CGRect(x: 86.0, y: 8.0, width: 120.0, height: 21.0))
        XCTAssertEqual(geometry.statusFrame(reveal: 0.0, titleMaxY: title.maxY, size: CGSize(width: 80.0, height: 17.0)), CGRect(x: 86.0, y: 28.0, width: 80.0, height: 17.0))
        XCTAssertEqual(geometry.badgeFrame(titleFrame: title, size: CGSize(width: 16.0, height: 16.0), pixel: 1.0 / 3.0).origin.x, 210.0)
        XCTAssertEqual(geometry.badgeFrame(titleFrame: title, size: CGSize(width: 16.0, height: 16.0), pixel: 1.0 / 3.0).origin.y, 10.0, accuracy: 0.0001)
        XCTAssertEqual(geometry.dateFrame(height: height, reveal: 0.0, size: CGSize(width: 40.0, height: 18.0)), CGRect(x: 304.0, y: 19.0, width: 40.0, height: 18.0))
        XCTAssertEqual(geometry.directionIconFrame(height: height, reveal: 0.0, size: CGSize(width: 13.0, height: 13.0)), CGRect(x: 7.0, y: 19.0, width: 13.0, height: 13.0))
        XCTAssertEqual(geometry.infoButtonFrame(height: height, reveal: 0.0, size: CGSize(width: 22.0, height: 22.0)), CGRect(x: 356.0, y: 15.0, width: 22.0, height: 22.0))
        XCTAssertEqual(geometry.plainSeparatorFrame(height: height, pixel: 0.5, rightSafe: 0.0), CGRect(x: 86.0, y: 51.5, width: 288.0, height: 0.5))
        XCTAssertEqual(TlkRingRowGeometry.topInset(firstWithHeader: true), 29.0)
        XCTAssertEqual(TlkRingRowGeometry.topInset(firstWithHeader: false), 0.0)
    }
}

final class TlkRingStageTests: XCTestCase {
    func testEndReasons() {
        XCTAssertEqual(TlkRingStage.endReason(nil, isOutgoing: true, hasStarted: true), .hangUp)
        XCTAssertEqual(TlkRingStage.endReason(.missed, isOutgoing: true, hasStarted: false), .hangUp)
        XCTAssertEqual(TlkRingStage.endReason(.missed, isOutgoing: false, hasStarted: false), .missed)
        XCTAssertEqual(TlkRingStage.endReason(.busy, isOutgoing: true, hasStarted: false), .busy)
        XCTAssertEqual(TlkRingStage.endReason(.hungUp, isOutgoing: true, hasStarted: true), .hangUp)
        XCTAssertEqual(TlkRingStage.endReason(.hungUp, isOutgoing: true, hasStarted: false), .declined)
        XCTAssertEqual(TlkRingStage.endReason(.switchedToConference, isOutgoing: false, hasStarted: false), .declined)
        XCTAssertEqual(TlkRingStage.endReason(.error, isOutgoing: false, hasStarted: true), .failed)
    }

    func testReconnecting() {
        XCTAssertEqual(TlkRingStage.afterLostConnection(startTime: 100.0, hasStarted: true), .active(startTime: 100.0, quality: 0.0))
        XCTAssertEqual(TlkRingStage.afterLostConnection(startTime: 100.0, hasStarted: false), .connecting)
    }

    func testBackgroundAndVideo() {
        XCTAssertEqual(TlkRingStage.ringing.backgroundIndex, 0)
        XCTAssertEqual(TlkRingStage.active(startTime: 0.0, quality: 1.0).backgroundIndex, 1)
        XCTAssertEqual(TlkRingStage.active(startTime: 0.0, quality: 0.2).backgroundIndex, 2)
        XCTAssertEqual(TlkRingStage.ended(reason: .hangUp, duration: 3.0).backgroundIndex, 0)
        XCTAssertTrue(TlkRingStage.active(startTime: 0.0, quality: 1.0).allowsVideo)
        XCTAssertTrue(TlkRingStage.reconnecting.allowsVideo)
        XCTAssertFalse(TlkRingStage.connecting.allowsVideo)
    }

    func testStatusText() {
        XCTAssertEqual(TlkRingStatus(.ringing), .waiting(.ringing))
        XCTAssertNil(TlkRingStatus(.requesting).clockText(now: 0.0))
        XCTAssertEqual(TlkRingStatus(.active(startTime: 1_000.0, quality: 1.0)).clockText(now: 1_065.9), "1:05")
        XCTAssertEqual(TlkRingStatus(.ended(reason: .hangUp, duration: 0.7)).clockText(now: 0.0), " ")
        XCTAssertEqual(TlkRingStatus(.ended(reason: .hangUp, duration: 3_725.0)).clockText(now: 0.0), "1:02:05")
        XCTAssertEqual(TlkRingStatus.clock(0), "0:00")
        XCTAssertEqual(TlkRingStatus.clock(600), "10:00")
    }

    func testPanelWhileRinging() {
        let plan = TlkRingPanelPlan(stage: .ringing, hasOwnVideo: false, canSwitchAudioOutput: true, isSelfMuted: false, isPeerMuted: false, showsCameraOffNotice: false, isPeerBatteryLow: false)
        XCTAssertEqual(plan.slots.map(\.button), [.speaker, .video, .microphone, .end])
        XCTAssertEqual(plan.slots.map(\.isEnabled), [true, false, true, true])
        XCTAssertEqual(plan.notices, [])
    }

    func testPanelWithOwnVideo() {
        let plan = TlkRingPanelPlan(stage: .active(startTime: 0.0, quality: 1.0), hasOwnVideo: true, canSwitchAudioOutput: false, isSelfMuted: true, isPeerMuted: true, showsCameraOffNotice: true, isPeerBatteryLow: true)
        XCTAssertEqual(plan.slots.map(\.button), [.flipCamera, .video, .microphone, .end])
        XCTAssertTrue(plan.isEnabled(.video))
        XCTAssertFalse(plan.isEnabled(.speaker))
        XCTAssertEqual(plan.notices, [.selfMuted, .peerMuted, .cameraOff, .peerBatteryLow])
    }

    func testPanelWhenEnded() {
        let plan = TlkRingPanelPlan(stage: .ended(reason: .busy, duration: 0.0), hasOwnVideo: false, canSwitchAudioOutput: true, isSelfMuted: true, isPeerMuted: false, showsCameraOffNotice: false, isPeerBatteryLow: true)
        XCTAssertEqual(plan.slots.map(\.isEnabled), [false, false, false, false])
        XCTAssertEqual(plan.notices, [])
    }

    func testSwitchIsOffByDefault() {
        XCTAssertFalse(TlkRingSwitch.isOn(environment: [:], storedValue: nil))
        XCTAssertTrue(TlkRingSwitch.isOn(environment: ["TLK_RING": "1"], storedValue: nil))
        XCTAssertFalse(TlkRingSwitch.isOn(environment: ["TLK_RING": "0"], storedValue: true))
        XCTAssertTrue(TlkRingSwitch.isOn(environment: [:], storedValue: true))
    }
}
