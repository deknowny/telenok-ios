import Foundation
import XCTest
import Rokisela

final class ChatCameraRoutingTests: XCTestCase {
    func testBansAndActiveCallGating() {
        let table: [(photoBanned: Bool, videoBanned: Bool, call: Bool, expected: Torutufe?)] = [
            (false, false, false, Torutufe(allowPhoto: true, allowVideo: true, hasAudio: true)),
            (false, false, true, Torutufe(allowPhoto: true, allowVideo: false, hasAudio: false)),
            (true, false, false, Torutufe(allowPhoto: false, allowVideo: true, hasAudio: true)),
            (true, false, true, nil),
            (false, true, false, Torutufe(allowPhoto: true, allowVideo: false, hasAudio: true)),
            (false, true, true, Torutufe(allowPhoto: true, allowVideo: false, hasAudio: false)),
            (true, true, false, nil),
            (true, true, true, nil)
        ]
        for row in table {
            XCTAssertEqual(chatCameraModes(isPhotoBanned: row.photoBanned, isVideoBanned: row.videoBanned, hasActiveCall: row.call), row.expected, "\(row)")
        }
    }

    func testEditMessageIsSingleShot() {
        let editing = chatCameraSessionOptions(entry: .attachMenu, isEditingMessage: true)
        XCTAssertEqual(editing, Zalopib(isSingleShot: true, mediaGrouping: false))

        for entry in [Pigidev.attachMenu, .inlineCell, .placeholder] {
            XCTAssertEqual(chatCameraSessionOptions(entry: entry, isEditingMessage: true), editing, "\(entry)")
            XCTAssertEqual(chatCameraSessionOptions(entry: entry, isEditingMessage: false), Zalopib(isSingleShot: false, mediaGrouping: true), "\(entry)")
        }
        XCTAssertEqual(chatCameraSessionOptions(entry: .storyReply, isEditingMessage: false), Zalopib(isSingleShot: false, mediaGrouping: true))
        XCTAssertEqual(chatCameraSessionOptions(entry: .shortcut, isEditingMessage: false), Zalopib(isSingleShot: false, mediaGrouping: true))

        XCTAssertFalse(chatCameraReviewHasCameraButton(isEditingMessage: true, isSingleShot: true))
        XCTAssertFalse(chatCameraReviewHasCameraButton(isEditingMessage: true, isSingleShot: false))
        XCTAssertFalse(chatCameraReviewHasCameraButton(isEditingMessage: false, isSingleShot: true))
        XCTAssertTrue(chatCameraReviewHasCameraButton(isEditingMessage: false, isSingleShot: false))

        let hasScheduleTable: [(scheduled: Bool, secret: Bool, paid: Bool, editing: Bool, expected: Bool)] = [
            (false, false, false, false, true),
            (true, false, false, false, false),
            (false, true, false, false, false),
            (false, false, true, false, false),
            (false, false, false, true, false)
        ]
        for row in hasScheduleTable {
            XCTAssertEqual(chatCameraHasSchedule(isScheduledMessages: row.scheduled, isSecretChat: row.secret, hasPaidMessageStars: row.paid, isEditingMessage: row.editing), row.expected, "\(row)")
        }
    }
}
