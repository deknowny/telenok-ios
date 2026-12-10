import Foundation

/// Group-call video on Telenok's own engine (docs/calls-rust.md «Group calls», step 3): what the
/// app asks the engine to receive (tgcalls' `VideoChannelDescription`, as the JSON of garvis
/// mthell-calls' `mthell_group_call_set_requested_video`) and the encoder of each of our simulcast
/// layers under the SFU's height (tgcalls' `adjustVideoSendParams`, from the engine).
public enum TelenokRustGroupVideo {
    /// `VideoChannelDescription::Quality`; the raw value goes to the engine.
    public enum Quality: Int, Equatable {
        case thumbnail = 0
        case medium = 1
        case full = 2
    }

    /// A group of a participant's video SSRCs (`SIM`: the simulcast layers; `FID`: a layer and its
    /// RTX), as the participant's `groupCallParticipantVideo` source groups carry it.
    public struct SsrcGroup: Equatable {
        public let semantics: String
        public let ssrcs: [UInt32]

        public init(semantics: String, ssrcs: [UInt32]) {
            self.semantics = semantics
            self.ssrcs = ssrcs
        }
    }

    /// One participant's video the app shows and in what quality.
    public struct Request: Equatable {
        public let audioSsrc: UInt32
        public let userId: Int64
        public let endpointId: String
        public let ssrcGroups: [SsrcGroup]
        public let minQuality: Quality
        public let maxQuality: Quality

        public init(audioSsrc: UInt32, userId: Int64, endpointId: String, ssrcGroups: [SsrcGroup], minQuality: Quality, maxQuality: Quality) {
            self.audioSsrc = audioSsrc
            self.userId = userId
            self.endpointId = endpointId
            self.ssrcGroups = ssrcGroups
            self.minQuality = minQuality
            self.maxQuality = maxQuality
        }
    }

    /// The engine's JSON for `requests`: `[{"audio_ssrc", "user_id", "endpoint_id",
    /// "ssrc_groups": [{"semantics", "ssrcs"}], "min_quality", "max_quality"}]`.
    public static func requestsJSON(_ requests: [Request]) -> String {
        let items: [[String: Any]] = requests.map { request in
            return [
                "audio_ssrc": NSNumber(value: request.audioSsrc),
                "user_id": NSNumber(value: request.userId),
                "endpoint_id": request.endpointId,
                "ssrc_groups": request.ssrcGroups.map { group -> [String: Any] in
                    return [
                        "semantics": group.semantics,
                        "ssrcs": group.ssrcs.map { NSNumber(value: $0) }
                    ]
                },
                "min_quality": request.minQuality.rawValue,
                "max_quality": request.maxQuality.rawValue
            ]
        }
        guard let data = try? JSONSerialization.data(withJSONObject: items, options: [.sortedKeys]) else {
            return "[]"
        }
        return String(decoding: data, as: UTF8.self)
    }

    /// One simulcast layer's send parameters as the engine gives them
    /// (`mthell_group_call_layer_params`): `minBitrate` 0 when unset, `scaleDownBy` 1 for full size.
    public struct LayerParams: Equatable {
        public let minBitrate: Int
        public let maxBitrate: Int
        public let scaleDownBy: Double
        public let isActive: Bool

        public init(minBitrate: Int, maxBitrate: Int, scaleDownBy: Double, isActive: Bool) {
            self.minBitrate = minBitrate
            self.maxBitrate = maxBitrate
            self.scaleDownBy = scaleDownBy
            self.isActive = isActive
        }
    }

    /// Our simulcast layers by what we send (tgcalls `generateSsrcs`): a conference one, a
    /// screencast two, a camera three.
    public static func layerCount(isConference: Bool, isScreencast: Bool) -> Int {
        if isConference {
            return 1
        }
        return isScreencast ? 2 : 3
    }

    /// The encoder of one layer: the base profile's long side divided by the layer's scale (WebRTC's
    /// `scale_resolution_down_by`), the layer's top bitrate, the base frame rate and keyframe
    /// interval. `nil` for an inactive layer (nothing is encoded for it).
    public static func profile(for layer: LayerParams, base: TelenokRustCallVideoProfile = .standard) -> TelenokRustCallVideoProfile? {
        guard layer.isActive else {
            return nil
        }
        let scale = layer.scaleDownBy >= 1.0 ? layer.scaleDownBy : 1.0
        let longSide = max(2, Int((Double(base.maxLongSide) / scale).rounded(.down)) & ~1)
        return TelenokRustCallVideoProfile(maxLongSide: longSide, framesPerSecond: base.framesPerSecond, bitrate: layer.maxBitrate, keyframeIntervalSeconds: base.keyframeIntervalSeconds)
    }
}
