import XCTest
@testable import TelenokRustCallsCore

/// Group-call video's pure half: the requests' JSON as garvis mthell-calls'
/// `parse_video_requests` reads it, our layers' count (tgcalls `generateSsrcs`) and each layer's
/// encoder from `adjustVideoSendParams`' numbers (tgcalls `group/` @ c1de088).
final class TelenokRustGroupVideoTests: XCTestCase {
    func testRequestsAreTheEnginesJSON() throws {
        let requests = [
            TelenokRustGroupVideo.Request(
                audioSsrc: 3_000_000_000,
                userId: -5,
                endpointId: "ep-b",
                ssrcGroups: [
                    TelenokRustGroupVideo.SsrcGroup(semantics: "SIM", ssrcs: [10, 12, 14]),
                    TelenokRustGroupVideo.SsrcGroup(semantics: "FID", ssrcs: [10, 11])
                ],
                minQuality: .thumbnail,
                maxQuality: .full
            )
        ]
        let json = TelenokRustGroupVideo.requestsJSON(requests)
        XCTAssertEqual(json, #"[{"audio_ssrc":3000000000,"endpoint_id":"ep-b","max_quality":2,"min_quality":0,"ssrc_groups":[{"semantics":"SIM","ssrcs":[10,12,14]},{"semantics":"FID","ssrcs":[10,11]}],"user_id":-5}]"#)
        XCTAssertEqual(TelenokRustGroupVideo.requestsJSON([]), "[]")
    }

    func testQualitiesAreTgcallsOrder() {
        XCTAssertEqual(TelenokRustGroupVideo.Quality.thumbnail.rawValue, 0)
        XCTAssertEqual(TelenokRustGroupVideo.Quality.medium.rawValue, 1)
        XCTAssertEqual(TelenokRustGroupVideo.Quality.full.rawValue, 2)
    }

    func testLayerCounts() {
        XCTAssertEqual(TelenokRustGroupVideo.layerCount(isConference: false, isScreencast: false), 3)
        XCTAssertEqual(TelenokRustGroupVideo.layerCount(isConference: false, isScreencast: true), 2)
        XCTAssertEqual(TelenokRustGroupVideo.layerCount(isConference: true, isScreencast: false), 1)
        XCTAssertEqual(TelenokRustGroupVideo.layerCount(isConference: true, isScreencast: true), 1)
    }

    func testEachLayersEncoder() {
        // The camera's lowest layer: scale 4, 60 kbit/s top.
        let low = TelenokRustGroupVideo.profile(for: TelenokRustGroupVideo.LayerParams(minBitrate: 50_000, maxBitrate: 60_000, scaleDownBy: 4, isActive: true))
        XCTAssertEqual(low, TelenokRustCallVideoProfile(maxLongSide: 320, framesPerSecond: 30, bitrate: 60_000, keyframeIntervalSeconds: 4.0))
        let middle = TelenokRustGroupVideo.profile(for: TelenokRustGroupVideo.LayerParams(minBitrate: 100_000, maxBitrate: 110_000, scaleDownBy: 2, isActive: true))
        XCTAssertEqual(middle?.maxLongSide, 640)
        XCTAssertEqual(middle?.bitrate, 110_000)
        // The full layer: no scale, 900 kbit/s.
        let full = TelenokRustGroupVideo.profile(for: TelenokRustGroupVideo.LayerParams(minBitrate: 300_000, maxBitrate: 900_000, scaleDownBy: 1, isActive: true))
        XCTAssertEqual(full?.maxLongSide, 1280)
        XCTAssertEqual(full?.bitrate, 900_000)
        // Off under the SFU's height: nothing is encoded.
        XCTAssertNil(TelenokRustGroupVideo.profile(for: TelenokRustGroupVideo.LayerParams(minBitrate: 300_000, maxBitrate: 900_000, scaleDownBy: 1, isActive: false)))
        // A scale below 1 never scales up.
        XCTAssertEqual(TelenokRustGroupVideo.profile(for: TelenokRustGroupVideo.LayerParams(minBitrate: 0, maxBitrate: 1_800_000, scaleDownBy: 0.5, isActive: true))?.maxLongSide, 1280)
    }
}
