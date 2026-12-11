/*
 * mthell_calls.h — Telenok's one-to-one call engine (garvis crates/telegram/mthell-calls, src/ffi.rs).
 *
 * tgcalls-compatible (versions from mthell_call_versions), sans-IO: the host owns the UDP sockets,
 * the timer, the microphone/speaker (Opus via AudioToolbox) and the camera/screen (H.264 via
 * VideoToolbox). It feeds input with its monotonic time in milliseconds, then drains outputs with
 * mthell_call_poll_output until MTHELL_CALL_OUTPUT_NONE, then waits until mthell_call_poll_timeout.
 *
 * Linked into mthell's engine archive (mthell-engine-ffi, feature `calls`). One handle is used from
 * one thread at a time. Output data stays valid until the next poll or free.
 */
#ifndef MTHELL_CALLS_H
#define MTHELL_CALLS_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define MTHELL_CALL_OUTPUT_NONE 0
#define MTHELL_CALL_OUTPUT_SIGNALING 1          /* data: send with phone.sendSignalingData */
#define MTHELL_CALL_OUTPUT_TRANSMIT 2           /* data: UDP from source_ip:source_port to destination */
#define MTHELL_CALL_OUTPUT_STATE 3              /* state */
#define MTHELL_CALL_OUTPUT_REMOTE_MEDIA_STATE 4 /* remote_* */
#define MTHELL_CALL_OUTPUT_AUDIO 5              /* data: an Opus packet, rtp_time at 48 kHz */
#define MTHELL_CALL_OUTPUT_VIDEO 6              /* data: an H.264 access unit (Annex B), rtp_time at 90 kHz,
                                                   remote_video_rotation the frame's own, video_keyframe */
#define MTHELL_CALL_OUTPUT_KEYFRAME_REQUEST 7  /* the peer asked for a keyframe: make the next frame an IDR */

#define MTHELL_CALL_STATE_INITIALIZING 0
#define MTHELL_CALL_STATE_CONNECTED 1
#define MTHELL_CALL_STATE_RECONNECTING 2
#define MTHELL_CALL_STATE_FAILED 3

#define MTHELL_CALL_CANDIDATE_HOST 0
#define MTHELL_CALL_CANDIDATE_SRFLX 1
#define MTHELL_CALL_CANDIDATE_RELAY 2

#define MTHELL_CALL_IP_LEN 46

typedef struct MthellCall MthellCall;

typedef struct MthellCallOutput {
    int32_t kind;
    const uint8_t *data;
    size_t len;
    char source_ip[MTHELL_CALL_IP_LEN];
    uint16_t source_port;
    char destination_ip[MTHELL_CALL_IP_LEN];
    uint16_t destination_port;
    int32_t state;
    bool remote_muted;
    int32_t remote_video_state;      /* 0 inactive, 1 suspended, 2 active */
    int32_t remote_video_rotation;   /* 0, 90, 180, 270 */
    int32_t remote_screencast_state; /* as remote_video_state */
    bool remote_battery_low;
    uint64_t rtp_time;
    bool video_keyframe;             /* VIDEO: the frame starts a GOP (IDR) */
} MthellCallOutput;

/* "7.0.0,8.0.0,9.0.0,12.0.0,13.0.0" (tgcalls InstanceV2Impl's versions): what the app advertises. Static. */
const char *mthell_call_versions(void);

/* NULL when key_len != 256 or version is not supported. The caller's first signaling is ready at once.
   Same as mthell_call_new_with_parameters with no custom parameters. */
MthellCall *mthell_call_new(const uint8_t *key, size_t key_len, bool is_outgoing, const char *version, int64_t now_ms);
/* custom_parameters: the call's custom_parameters JSON from the server (NULL or "": none). Read as tgcalls
   does: network_kcp_experiment (V3 signaling for any version), network_signaling_nosctp (V3 without SCTP),
   network_sctp_t1_init_ms / network_sctp_t1_cookie_ms / network_sctp_max_backoff_ms (V3's SCTP timers).
   On 12.0.0/13.0.0 the caller's first signaling is an SCTP INIT; its messages follow once the association is up. */
MthellCall *mthell_call_new_with_parameters(const uint8_t *key, size_t key_len, bool is_outgoing,
                                            const char *version, const char *custom_parameters, int64_t now_ms);
void mthell_call_free(MthellCall *call);

void mthell_call_add_local_candidate(MthellCall *call, const char *ip, uint16_t port, int32_t kind,
                                     const char *base_ip, uint16_t base_port, int64_t now_ms);
/* A STUN server of the call (phoneConnectionWebrtc with stun): server-reflexive candidates. */
void mthell_call_add_stun_server(MthellCall *call, const char *ip, uint16_t port, int64_t now_ms);
/* Relay only (allowP2P false): host sockets carry the relays, only relayed candidates. Before the
   first candidate. */
void mthell_call_set_relay_only(MthellCall *call, bool relay_only);
/* A TURN server (phoneConnectionWebrtc with turn, or Telenok's UDP TURN): a relayed candidate. */
void mthell_call_add_turn_server(MthellCall *call, const char *ip, uint16_t port, const char *username,
                                 const char *password, int64_t now_ms);
/* A Telegram UDP reflector (phoneConnection with peer_tag): server_id is its 1-based index among the
   call's reflectors sorted by id; peer_tag its 16 bytes; public_port the reflector's own port when
   ip:port is a local stand-in for it (relay plan stage B), else 0. A relayed candidate (tgcalls
   ReflectorPort). */
void mthell_call_add_reflector(MthellCall *call, uint8_t server_id, const char *ip, uint16_t port,
                               uint16_t public_port, const uint8_t *peer_tag, size_t peer_tag_len,
                               int64_t now_ms);
void mthell_call_receive_signaling(MthellCall *call, const uint8_t *data, size_t len, int64_t now_ms);
void mthell_call_receive_datagram(MthellCall *call, const char *source_ip, uint16_t source_port,
                                  const char *destination_ip, uint16_t destination_port,
                                  const uint8_t *data, size_t len, int64_t now_ms);
void mthell_call_handle_timeout(MthellCall *call, int64_t now_ms);
int64_t mthell_call_poll_timeout(MthellCall *call);
int32_t mthell_call_poll_output(MthellCall *call, MthellCallOutput *out);

void mthell_call_send_audio(MthellCall *call, const uint8_t *data, size_t len, uint32_t samples, int64_t now_ms);
void mthell_call_set_video_enabled(MthellCall *call, bool enabled, int64_t now_ms);
/* rotation: degrees clockwise (0, 90, 180, 270), sent in the RTP video-orientation extension. */
void mthell_call_send_video(MthellCall *call, const uint8_t *data, size_t len, uint64_t rtp_time, uint16_t rotation,
                            int64_t now_ms);
/* The decoder lost its reference: ask the peer for a keyframe (PLI), at most every 500 ms. */
void mthell_call_request_keyframe(MthellCall *call, int64_t now_ms);
void mthell_call_set_muted(MthellCall *call, bool muted, int64_t now_ms);
void mthell_call_set_battery_low(MthellCall *call, bool low, int64_t now_ms);
void mthell_call_stop(MthellCall *call, int64_t now_ms);
/* tgcalls' stats log (what stop writes to statsLogPath, sent with saveCallDebugLog): JSON, valid
 * until the next call or free; call it after mthell_call_stop. */
const char *mthell_call_stats_log(MthellCall *call);

/*
 * A call with a browser (src/browser.rs, src/ffi_browser.rs): Telenok's call invite, the other side in
 * a Mini App (docs/telenok/call-invite.md in garvis). Standard JSEP instead of tgcalls' signaling: an SDP
 * offer/answer and trickled ICE candidates that travel through the call room; the transport as above
 * (ICE, DTLS-SRTP, STUN, TURN), Opus from and to the host. Outputs use MthellCallOutput: TRANSMIT,
 * STATE, AUDIO as above, and the two below, whose data is JSON the browser takes as is.
 */
#define MTHELL_CALL_OUTPUT_LOCAL_DESCRIPTION 8 /* data: {"type":"offer"|"answer","sdp":...} */
#define MTHELL_CALL_OUTPUT_LOCAL_CANDIDATE 9   /* data: {"candidate":...,"sdpMid":...,"sdpMLineIndex":0} */

typedef struct MthellBrowserCall MthellBrowserCall;

MthellBrowserCall *mthell_browser_call_new(int64_t now_ms);
void mthell_browser_call_free(MthellBrowserCall *call);
void mthell_browser_call_add_local_candidate(MthellBrowserCall *call, const char *ip, uint16_t port, int32_t kind,
                                             const char *base_ip, uint16_t base_port, int64_t now_ms);
void mthell_browser_call_add_stun_server(MthellBrowserCall *call, const char *ip, uint16_t port, int64_t now_ms);
void mthell_browser_call_add_turn_server(MthellBrowserCall *call, const char *ip, uint16_t port, const char *username,
                                         const char *password, int64_t now_ms);
/* 0, or -1 out of order / an SDP that does not parse or fit. */
int32_t mthell_browser_call_create_offer(MthellBrowserCall *call, int64_t now_ms);
int32_t mthell_browser_call_accept_answer(MthellBrowserCall *call, const char *sdp, int64_t now_ms);
int32_t mthell_browser_call_accept_offer(MthellBrowserCall *call, const char *sdp, int64_t now_ms);
/* RTCIceCandidate.candidate ("candidate:..."); empty or junk is ignored. */
void mthell_browser_call_add_remote_candidate(MthellBrowserCall *call, const char *candidate, int64_t now_ms);
void mthell_browser_call_receive_datagram(MthellBrowserCall *call, const char *source_ip, uint16_t source_port,
                                          const char *destination_ip, uint16_t destination_port,
                                          const uint8_t *data, size_t len, int64_t now_ms);
void mthell_browser_call_handle_timeout(MthellBrowserCall *call, int64_t now_ms);
int64_t mthell_browser_call_poll_timeout(MthellBrowserCall *call);
int32_t mthell_browser_call_poll_output(MthellBrowserCall *call, MthellCallOutput *out);
void mthell_browser_call_send_audio(MthellBrowserCall *call, const uint8_t *data, size_t len, uint32_t samples,
                                    int64_t now_ms);
void mthell_browser_call_set_muted(MthellBrowserCall *call, bool muted);
void mthell_browser_call_stop(MthellBrowserCall *call, int64_t now_ms);
/* The call's 4 emoji ("a b c d") from the offer's and the answer's SDP; "" without fingerprints. Valid until
   the next call on the handle. */
const char *mthell_browser_call_sas(MthellBrowserCall *call, const char *offer_sdp, const char *answer_sdp);

/*
 * Group and conference calls against Telegram's SFU (src/group_engine.rs, src/ffi_group.rs): tgcalls'
 * GroupInstanceCustomImpl transport and audio. The JSON from mthell_group_call_join_payload goes to
 * phone.joinGroupCall's params; updateGroupCallConnection's params go to
 * mthell_group_call_set_join_response. UDP host candidates only. Opus from a participant the engine
 * does not know yet comes as MTHELL_GROUP_OUTPUT_UNKNOWN_SSRC: the host finds the participant by the
 * SSRC and answers with mthell_group_call_add_incoming_audio (or mthell_group_call_ssrc_unknown).
 * Video (src/colibri.rs): the participants' videos to receive go to mthell_group_call_set_requested_video
 * (the engine sends colibri's ReceiverVideoConstraints itself, on the channel's opening and every 5 s);
 * H.264 on the stock group table's id 104 (RTX 105), our simulcast layers through
 * mthell_group_call_send_video under the SFU's height (MTHELL_GROUP_OUTPUT_OUTGOING_VIDEO_CONSTRAINT,
 * mthell_group_call_layer_params). States are MTHELL_CALL_STATE_*. Same threading and lifetime rules
 * as above.
 */
#define MTHELL_GROUP_OUTPUT_NONE 0
#define MTHELL_GROUP_OUTPUT_TRANSMIT 1             /* data: UDP from source_ip:source_port to destination */
#define MTHELL_GROUP_OUTPUT_STATE 2                /* state */
#define MTHELL_GROUP_OUTPUT_DATA_CHANNEL_STATE 3   /* data_channel_open */
#define MTHELL_GROUP_OUTPUT_DATA_CHANNEL_MESSAGE 4 /* data: UTF-8 text (colibri JSON), not NUL-terminated */
#define MTHELL_GROUP_OUTPUT_UNKNOWN_SSRC 5         /* ssrc: Opus from an unknown participant */
#define MTHELL_GROUP_OUTPUT_AUDIO 6                /* data: an Opus packet of ssrc, rtp_time at 48 kHz,
                                                      audio_level (-1: none), voice */
#define MTHELL_GROUP_OUTPUT_AUDIO_REMOVED 7        /* ssrc: no longer received (silent 1 s or no room) */
#define MTHELL_GROUP_OUTPUT_VIDEO 8                /* data: a frame of endpoint's simulcast layer as codec
                                                      says (an H.264 access unit, Annex B, or a raw VP8
                                                      frame), rtp_time at 90 kHz, rotation, keyframe */
#define MTHELL_GROUP_OUTPUT_VIDEO_REMOVED 9        /* endpoint: its video is no longer received */
#define MTHELL_GROUP_OUTPUT_OUTGOING_VIDEO_CONSTRAINT 10 /* constraint: the height the SFU lets us send */
#define MTHELL_GROUP_OUTPUT_VIDEO_STATS 11         /* data: JSON [{"endpoint", "receiving", "available"}] */

/* MthellGroupCallOutput.codec of a VIDEO output. */
#define MTHELL_VIDEO_CODEC_H264 0                  /* for VideoToolbox */
#define MTHELL_VIDEO_CODEC_VP8 1                   /* for mthell_vp8_decode */

#define MTHELL_GROUP_VIDEO_NONE 0
#define MTHELL_GROUP_VIDEO_CAMERA 1
#define MTHELL_GROUP_VIDEO_SCREENCAST 2

typedef struct MthellGroupCall MthellGroupCall;

typedef struct MthellGroupCallOutput {
    int32_t kind;
    const uint8_t *data;
    size_t len;
    char source_ip[MTHELL_CALL_IP_LEN];
    uint16_t source_port;
    char destination_ip[MTHELL_CALL_IP_LEN];
    uint16_t destination_port;
    int32_t state;
    bool data_channel_open;
    uint32_t ssrc;
    uint64_t rtp_time;
    int32_t audio_level; /* dBov below full scale, 0..127; -1 when the packet had none */
    bool voice;
    const char *endpoint; /* VIDEO, VIDEO_REMOVED: NUL-terminated, valid as data */
    uint8_t layer;        /* VIDEO: simulcast layer, 0 the lowest */
    uint16_t rotation;    /* VIDEO: degrees clockwise */
    bool keyframe;
    int32_t constraint;   /* OUTGOING_VIDEO_CONSTRAINT */
    int32_t codec;        /* VIDEO: MTHELL_VIDEO_CODEC_* */
} MthellGroupCallOutput;

/* tgcalls' adjustVideoSendParams for one simulcast layer: min_bitrate_bps 0 when unset,
   scale_down_by 1 for full size. */
typedef struct MthellGroupLayerParams {
    uint32_t min_bitrate_bps;
    uint32_t max_bitrate_bps;
    double scale_down_by;
    bool active;
} MthellGroupLayerParams;

/* video: MTHELL_GROUP_VIDEO_*; a conference joins with one video layer, a camera with three,
   a screencast with two. */
MthellGroupCall *mthell_group_call_new(bool is_conference, int32_t video, int64_t now_ms);
void mthell_group_call_free(MthellGroupCall *call);
/* NUL-terminated JSON, valid until the next call of this function or free; audio_ssrc may be NULL. */
const char *mthell_group_call_join_payload(MthellGroupCall *call, uint32_t *audio_ssrc);
bool mthell_group_call_set_join_response(MthellGroupCall *call, const char *json, int64_t now_ms);
void mthell_group_call_add_local_candidate(MthellGroupCall *call, const char *ip, uint16_t port, int64_t now_ms);
void mthell_group_call_receive_datagram(MthellGroupCall *call, const char *source_ip, uint16_t source_port,
                                        const char *destination_ip, uint16_t destination_port,
                                        const uint8_t *data, size_t len, int64_t now_ms);
void mthell_group_call_handle_timeout(MthellGroupCall *call, int64_t now_ms);
int64_t mthell_group_call_poll_timeout(MthellGroupCall *call);
int32_t mthell_group_call_poll_output(MthellGroupCall *call, MthellGroupCallOutput *out);
bool mthell_group_call_add_incoming_audio(MthellGroupCall *call, uint32_t ssrc, int64_t now_ms);
/* As mthell_group_call_add_incoming_audio with the participant's user id (E2E decrypts under it). */
bool mthell_group_call_add_incoming_audio_user(MthellGroupCall *call, uint32_t ssrc, int64_t user_id,
                                               int64_t now_ms);
void mthell_group_call_ssrc_unknown(MthellGroupCall *call, uint32_t ssrc);
/* E2E (src/group_frame.rs, tgcalls' GroupFrameTransformer): the host's tde2e encrypt/decrypt of one
   frame for user_id (0: ours), prefix leading bytes left in the clear when encrypting, into out
   (capacity bytes). Returns the length, 0 on failure; a length above capacity asks again with that
   much room. Called on the call's thread; ctx stays valid until free. */
typedef size_t (*MthellGroupE2eFn)(void *ctx, const uint8_t *data, size_t len, int64_t user_id, bool is_encrypt,
                                   int32_t prefix, uint8_t *out, size_t capacity);
void mthell_group_call_set_e2e(MthellGroupCall *call, MthellGroupE2eFn function, void *ctx);
/* level: dBov below full scale (0..127), voice: speech, for the RTP audio-level extension. */
void mthell_group_call_send_audio(MthellGroupCall *call, const uint8_t *data, size_t len, uint32_t samples,
                                  uint8_t level, bool voice, int64_t now_ms);
void mthell_group_call_set_muted(MthellGroupCall *call, bool muted);
bool mthell_group_call_send_data_channel_message(MthellGroupCall *call, const char *text, int64_t now_ms);
/* json: [{"audio_ssrc", "user_id", "endpoint_id", "ssrc_groups": [{"semantics", "ssrcs": []}],
   "min_quality", "max_quality"}], qualities 0 thumbnail, 1 medium, 2 full. False when not an array. */
bool mthell_group_call_set_requested_video(MthellGroupCall *call, const char *json, int64_t now_ms);
void mthell_group_call_send_video(MthellGroupCall *call, uint32_t layer, const uint8_t *data, size_t len,
                                  uint64_t rtp_time, uint16_t rotation, int64_t now_ms);
void mthell_group_call_request_video_keyframe(MthellGroupCall *call, const char *endpoint, int64_t now_ms);
/* Writes up to capacity layers (lowest first) for layers encodings (3 camera, 2 screencast, 1
   conference) under the SFU's height constraint; returns how many. */
size_t mthell_group_call_layer_params(bool screencast, uint32_t layers, int32_t constraint,
                                      MthellGroupLayerParams *out, size_t capacity);
void mthell_group_call_stop(MthellGroupCall *call, int64_t now_ms);

/* A voice chat heard as a stream, or an RTMP broadcast (src/group_stream_context.rs, tgcalls'
   StreamingMediaContext): 1 s segments, 2 s buffered ahead. The host answers REQUEST_TIME with
   phone.getGroupCallStreamChannels and REQUEST_AUDIO/VIDEO with upload.getFile
   (inputGroupCallStream), calls render every 8 ms and get_audio from its output; render and
   get_audio are serialized by the host. */
typedef struct MthellGroupStream MthellGroupStream;

#define MTHELL_STREAM_OUTPUT_NONE 0
#define MTHELL_STREAM_OUTPUT_REQUEST_TIME 1
#define MTHELL_STREAM_OUTPUT_REQUEST_AUDIO 2
#define MTHELL_STREAM_OUTPUT_REQUEST_VIDEO 3
#define MTHELL_STREAM_OUTPUT_CANCEL 4
#define MTHELL_STREAM_OUTPUT_AUDIO_LEVEL 5
#define MTHELL_STREAM_OUTPUT_SHOW_FRAME 6
#define MTHELL_STREAM_OUTPUT_RELEASE_FRAME 7

#define MTHELL_STREAM_PART_SUCCESS 0
#define MTHELL_STREAM_PART_NOT_READY 1
#define MTHELL_STREAM_PART_RESYNC_NEEDED 2

typedef struct {
    int32_t kind;
    uint64_t task;           /* REQUEST_*, CANCEL */
    int64_t timestamp_ms;    /* REQUEST_AUDIO, REQUEST_VIDEO */
    int64_t duration_ms;
    int32_t channel_id;      /* REQUEST_VIDEO: video_channel */
    int32_t quality;         /* REQUEST_VIDEO: 0 thumbnail, 1 medium, 2 full */
    uint32_t ssrc;           /* AUDIO_LEVEL */
    float level;
    bool voice;
    const char *endpoint;    /* SHOW_FRAME, valid until the next poll or free ("unified": broadcast) */
    uint64_t frame;          /* SHOW_FRAME, RELEASE_FRAME: the host's frame handle */
    int32_t rotation;        /* SHOW_FRAME */
} MthellGroupStreamOutput;

typedef struct {
    uint64_t handle;
    int64_t pts;             /* the track's timescale */
} MthellStreamFrame;

/* Opus stream number `stream` (channels 1 or 2, one decoder per index kept across parts) into out
   (capacity interleaved samples, 48 kHz); returns samples written (all channels), -1 on error. */
typedef intptr_t (*MthellStreamOpusFn)(void *ctx, size_t stream, size_t channels, const uint8_t *data,
                                       size_t len, int16_t *out, size_t capacity);
/* One video sample (decode order) of endpoint's track: codec is the 4-byte sample entry, config its
   configuration box (avcC, ...; a change restarts the decoder). Frames out (presentation order)
   into out; returns how many, -1 on error. A frame stays the host's until RELEASE_FRAME. */
typedef intptr_t (*MthellStreamVideoFn)(void *ctx, const char *endpoint, const uint8_t *codec,
                                        const uint8_t *config, size_t config_len, const uint8_t *data,
                                        size_t len, int64_t pts, uint32_t timescale,
                                        MthellStreamFrame *out, size_t capacity);
/* The end of a part: the frames endpoint's decoder still holds, then a reset; returns how many. */
typedef size_t (*MthellStreamDrainFn)(void *ctx, const char *endpoint, MthellStreamFrame *out,
                                      size_t capacity);
/* Speech probability (0..1) of 10 ms of ssrc. */
typedef float (*MthellStreamSpeechFn)(void *ctx, uint32_t ssrc, const int16_t *samples, size_t count);

MthellGroupStream *mthell_group_stream_new(bool unified);
void mthell_group_stream_free(MthellGroupStream *stream);
/* speech may be NULL (RNNoise's VAD on Rust). ctx stays valid until free. */
void mthell_group_stream_set_decoders(MthellGroupStream *stream, MthellStreamOpusFn opus,
                                      MthellStreamVideoFn video, MthellStreamDrainFn drain,
                                      MthellStreamSpeechFn speech, void *ctx);

/* The host's decoder of an RTMP stream's MP4 audio (AAC through AudioToolbox, one decoder kept
 * across parts, remade when codec/config change): codec 4 bytes ("mp4a"), config the esds
 * payload (version/flags, then the ES descriptor), channels/sample_rate the track's. Decodes one
 * sample into out (room for capacity interleaved 16-bit samples). Returns the samples written
 * (all channels; 0 while the decoder primes), or -1 on error. */
typedef intptr_t (*MthellStreamAudioFn)(void *ctx, const uint8_t *codec, const uint8_t *config,
                                        size_t config_len, size_t channels, uint32_t sample_rate,
                                        const uint8_t *data, size_t len, int16_t *out,
                                        size_t capacity);
/* Null leaves those parts silent; uses the ctx of mthell_group_stream_set_decoders (call that first). */
void mthell_group_stream_set_audio_decoder(MthellGroupStream *stream, MthellStreamAudioFn audio);
/* now_ms: monotonic, never 0. */
void mthell_group_stream_render(MthellGroupStream *stream, int64_t now_ms);
void mthell_group_stream_on_current_time(MthellGroupStream *stream, uint64_t task, int64_t timestamp_ms,
                                         int64_t now_ms);
/* status MTHELL_STREAM_PART_*; response_timestamp in seconds; data only on success. */
void mthell_group_stream_on_part(MthellGroupStream *stream, uint64_t task, int32_t status,
                                 int64_t timestamp_ms, double response_timestamp, const uint8_t *data,
                                 size_t len, int64_t now_ms);
void mthell_group_stream_set_volume(MthellGroupStream *stream, uint32_t ssrc, double volume);
void mthell_group_stream_set_active_video(MthellGroupStream *stream, const char *const *endpoints,
                                          const int32_t *qualities, size_t count);
void mthell_group_stream_get_audio(MthellGroupStream *stream, int16_t *out, size_t frames, size_t channels);
bool mthell_group_stream_poll_output(MthellGroupStream *stream, MthellGroupStreamOutput *out);

/* Our microphone's RNNoise in a group call (tgcalls AudioCapturePostProcessor): noise suppression
 * behind the call's switch, the level and speech flag. One thread at a time per handle. */
typedef struct MthellCapture MthellCapture;

MthellCapture *mthell_capture_new(bool noise_suppression);
void mthell_capture_free(MthellCapture *capture);
void mthell_capture_set_noise_suppression(MthellCapture *capture, bool enabled);
/* One 10 ms frame at 48 kHz: 480 floats on the S16 scale, denoised in place while suppression is
 * on. Returns 1 and writes level (peak / 4000 over 4400 samples) and voice when a level is due. */
int32_t mthell_capture_process(MthellCapture *capture, float *frame, size_t count, float *level,
                               bool *voice);

/* A group participant's video sent as VP8 (VideoToolbox has none): our decoder, bit-exact on
 * libvpx's VP8 vectors. One thread at a time per handle. */
typedef struct MthellVp8Decoder MthellVp8Decoder;

/* I420 at the display size, chroma (width + 1) / 2 x (height + 1) / 2; row r of a plane at
 * r * stride. The planes are the decoder's until the next decode or free. */
typedef struct MthellVp8Picture {
    uint32_t width;
    uint32_t height;
    const uint8_t *y;
    const uint8_t *u;
    const uint8_t *v;
    size_t y_stride;
    size_t uv_stride;
} MthellVp8Picture;

#define MTHELL_VP8_PICTURE 1                       /* picture filled: show it */
#define MTHELL_VP8_HIDDEN 0                        /* references updated, nothing to show */
#define MTHELL_VP8_NEED_KEYFRAME (-1)              /* ask the sender for a keyframe (PLI) */
#define MTHELL_VP8_CORRUPT (-2)                    /* damaged: ask the sender for a keyframe (PLI) */

MthellVp8Decoder *mthell_vp8_decoder_new(void);
void mthell_vp8_decoder_free(MthellVp8Decoder *decoder);
/* One raw VP8 frame (RFC 7741 depacketized, from the frame tag). Returns MTHELL_VP8_*. */
int32_t mthell_vp8_decode(MthellVp8Decoder *decoder, const uint8_t *data, size_t len,
                          MthellVp8Picture *picture);

#ifdef __cplusplus
}
#endif

#endif /* MTHELL_CALLS_H */
