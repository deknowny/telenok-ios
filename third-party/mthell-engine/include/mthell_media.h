/*
 * mthell_media.h: Telenok's media in Rust (crates/telegram/mthell-media, src/ffi.rs), linked into
 * mthell's engine library with its `media` feature (OD-350: Swift, Apple's frameworks and Rust).
 *
 * - Ogg Opus (voice messages): read a file into packets, write packets the system encoder
 *   (AudioToolbox kAudioFormatOpus) produced, trim. The Opus codec is AudioToolbox's.
 * - Ogg Vorbis: decode a whole file to PCM (lewton's packet decoder on our Ogg reader).
 * - MPEG-TS: an MP4 part as an HLS segment of a live stream.
 * - WebM: demux a file (video stickers: VP9 with the alpha stream in BlockAdditional).
 * - Video: VP9 (bit-exact with libvpx on its 290 conformance vectors) and AV1 (rav1d, with the
 *   `media-av1` feature) to planar YUV.
 *
 * Handles are owned by Rust and released with their _free call; byte buffers returned as
 * MthellMediaBytes with mthell_media_bytes_free. Pointers into a handle stay valid until it is
 * freed (pictures: until the next decode call on the decoder). No call keeps a pointer it was
 * given. Every call is safe from any thread, one thread per handle at a time.
 */
#ifndef MTHELL_MEDIA_H
#define MTHELL_MEDIA_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define MTHELL_MEDIA_OK 0
/* The decoder took the data but has no picture to show (a hidden frame). */
#define MTHELL_MEDIA_NO_PICTURE 1
#define MTHELL_MEDIA_INVALID_ARGUMENT (-1)
#define MTHELL_MEDIA_MALFORMED (-2)
#define MTHELL_MEDIA_UNSUPPORTED (-3)
#define MTHELL_MEDIA_INTERNAL (-4)

#define MTHELL_MEDIA_CODEC_UNKNOWN 0
#define MTHELL_MEDIA_CODEC_VP9 1
#define MTHELL_MEDIA_CODEC_VP8 2
#define MTHELL_MEDIA_CODEC_AV1 3
#define MTHELL_MEDIA_CODEC_OPUS 4

typedef struct MthellMediaBytes {
    uint8_t *data;
    size_t len;
} MthellMediaBytes;

/* 1 for this header. */
uint32_t mthell_media_abi_version(void);
void mthell_media_bytes_free(MthellMediaBytes *bytes);

/* ---- Ogg Opus ------------------------------------------------------------------------- */

typedef struct MthellMediaOpusFile MthellMediaOpusFile;

typedef struct MthellMediaOpusInfo {
    uint32_t channels;
    uint32_t pre_skip;
    uint32_t input_sample_rate;
    int32_t output_gain;
    size_t packet_count;
    /* Playable samples at 48 kHz (pre-skip and end trimming applied). */
    uint64_t duration_samples;
    /* Packets skipped as invalid. */
    size_t invalid_packets;
} MthellMediaOpusInfo;

/* The first Opus stream of an Ogg file (OggOpusReader.extractFrames); NULL if there is none. */
MthellMediaOpusFile *mthell_media_opus_file_open(const uint8_t *data, size_t len);
int32_t mthell_media_opus_file_info(const MthellMediaOpusFile *file, MthellMediaOpusInfo *info);
/* Packet index: bytes valid while the file is open, and its 48 kHz sample count. */
int32_t mthell_media_opus_file_packet(const MthellMediaOpusFile *file, size_t index,
                                      const uint8_t **data, size_t *len, uint32_t *samples);
void mthell_media_opus_file_free(MthellMediaOpusFile *file);
/* opus_packet_get_nb_samples at 48 kHz; 0 for an invalid packet. */
uint32_t mthell_media_opus_packet_samples(const uint8_t *data, size_t len);

typedef struct MthellMediaOpusMuxer MthellMediaOpusMuxer;

typedef struct MthellMediaOpusMuxerState {
    uint32_t serial;
    uint32_t page_sequence;
    int64_t granule;
    uint64_t bytes_written;
} MthellMediaOpusMuxerState;

/* A mono voice file: OpusHead (pre_skip, 48 kHz) and OpusTags (vendor, UTF-8, may be NULL) go
 * out as the first two pages. Pages are flushed once a second of audio is pending. */
MthellMediaOpusMuxer *mthell_media_opus_muxer_new(uint32_t serial, uint16_t pre_skip,
                                                  const uint8_t *vendor, size_t vendor_len);
/* Continues a file paused with mthell_media_opus_muxer_pause. */
MthellMediaOpusMuxer *mthell_media_opus_muxer_resume(MthellMediaOpusMuxerState state);
int32_t mthell_media_opus_muxer_push(MthellMediaOpusMuxer *muxer, const uint8_t *data, size_t len,
                                     uint32_t samples);
/* Ends the stream; last may be NULL. final_granule >= 0 (pre-skip included) trims the padding of
 * the last packet; < 0 keeps it whole. */
int32_t mthell_media_opus_muxer_finish(MthellMediaOpusMuxer *muxer, const uint8_t *last,
                                       size_t last_len, uint32_t last_samples,
                                       int64_t final_granule);
/* Pages to append to the file since the last call. */
int32_t mthell_media_opus_muxer_take(MthellMediaOpusMuxer *muxer, MthellMediaBytes *out);
/* Flushes pending packets (take them next) and returns the state to resume from. */
int32_t mthell_media_opus_muxer_pause(MthellMediaOpusMuxer *muxer, MthellMediaOpusMuxerState *state);
/* Bytes taken so far and the encoded length in 48 kHz samples (pre-skip in); either may be NULL. */
int32_t mthell_media_opus_muxer_progress(const MthellMediaOpusMuxer *muxer, uint64_t *bytes_written,
                                         int64_t *granule);
void mthell_media_opus_muxer_free(MthellMediaOpusMuxer *muxer);

/* FFMpegOpusTrimmer.trim: the packets starting within [start, end] seconds, as a new file. */
int32_t mthell_media_opus_trim(const uint8_t *data, size_t len, double start, double end,
                               uint32_t serial, MthellMediaBytes *out);

/* ---- Ogg Vorbis ------------------------------------------------------------------------ */

/* Decodes the first Vorbis stream of an Ogg file (music sent as .ogg) to interleaved signed
 * 16-bit native-endian PCM at the stream's rate, trimmed to the last page's granule position;
 * one or two channels (more are downmixed to stereo with swresample's default matrix).
 * MTHELL_MEDIA_UNSUPPORTED if the file has no Vorbis stream (an Opus file, say). */
int32_t mthell_media_vorbis_decode(const uint8_t *data, size_t len, uint32_t *sample_rate,
                                   uint32_t *channels, MthellMediaBytes *pcm);

/* ---- Streamed Ogg audio --------------------------------------------------------------- */

/* A streamed Ogg Opus/Vorbis file (music as a document) read in pieces while it downloads: push
 * the bytes from the read position on; the first Opus or Vorbis stream is played. Opus packets
 * come as they are (the codec is AudioToolbox's), Vorbis ones decoded to s16. After a seek:
 * reset, then push from a page boundary (mthell_media_ogg_find_page). */
#define MTHELL_MEDIA_NEED_MORE 2
#define MTHELL_MEDIA_CODEC_VORBIS 5

typedef struct MthellMediaOggAudio MthellMediaOggAudio;

typedef struct MthellMediaOggAudioInfo {
    int32_t codec;        /* MTHELL_MEDIA_CODEC_OPUS or MTHELL_MEDIA_CODEC_VORBIS */
    uint32_t serial;
    uint32_t sample_rate; /* 48000 for Opus, the stream's for Vorbis */
    uint32_t channels;    /* 1 or 2: what the packets give */
    uint32_t pre_skip;    /* Opus, 48 kHz samples */
} MthellMediaOggAudioInfo;

typedef struct MthellMediaOggAudioPacket {
    const uint8_t *data;  /* Opus: the packet; Vorbis: interleaved native-endian s16 (may be empty) */
    size_t len;
    uint32_t frames;      /* Opus: 48 kHz samples; Vorbis: frames in data */
    int64_t granule;      /* the page's when the packet is the last ending on it, else -1 */
    uint8_t eos;
} MthellMediaOggAudioPacket;

typedef struct MthellMediaOggPage {
    size_t offset;
    size_t len;
    int64_t granule;
    uint8_t eos;
} MthellMediaOggPage;

MthellMediaOggAudio *mthell_media_ogg_audio_new(void);
/* MTHELL_MEDIA_UNSUPPORTED once the file is known not to be Ogg Opus/Vorbis. */
int32_t mthell_media_ogg_audio_push(MthellMediaOggAudio *audio, const uint8_t *data, size_t len);
/* MTHELL_MEDIA_OK, MTHELL_MEDIA_NEED_MORE or MTHELL_MEDIA_UNSUPPORTED. */
int32_t mthell_media_ogg_audio_info(MthellMediaOggAudio *audio, MthellMediaOggAudioInfo *info);
/* The next audio packet (its bytes valid until the next call on audio); MTHELL_MEDIA_OK,
 * MTHELL_MEDIA_NEED_MORE or MTHELL_MEDIA_UNSUPPORTED. */
int32_t mthell_media_ogg_audio_next(MthellMediaOggAudio *audio, MthellMediaOggAudioPacket *packet);
/* Forgets the bytes, the packet in progress and Vorbis' overlap window; the headers stay. */
int32_t mthell_media_ogg_audio_reset(MthellMediaOggAudio *audio);
void mthell_media_ogg_audio_free(MthellMediaOggAudio *audio);
/* The first whole page of stream serial at or after from in a piece of the file with a granule
 * position (seeking); MTHELL_MEDIA_NEED_MORE if the piece has none. */
int32_t mthell_media_ogg_find_page(const uint8_t *data, size_t len, size_t from, uint32_t serial,
                                   MthellMediaOggPage *page);
/* The last such page in a piece (the file's tail: its length). */
int32_t mthell_media_ogg_last_page(const uint8_t *data, size_t len, uint32_t serial,
                                   MthellMediaOggPage *page);

/* ---- MPEG-TS -------------------------------------------------------------------------- */

/* FFMpegLiveMuxer.remux: a whole MP4 file (a live stream's part) as MPEG-TS for HLS — H.264 /
 * HEVC and AAC kept (other audio dropped), every time moved by offset_seconds; ffmpeg's mpegts
 * muxer byte for byte but the SDT's names. MTHELL_MEDIA_UNSUPPORTED for AAC that ADTS cannot
 * carry. */
int32_t mthell_media_ts_remux_mp4(const uint8_t *data, size_t len, double offset_seconds,
                                  MthellMediaBytes *out);

/* ---- WebM ----------------------------------------------------------------------------- */

typedef struct MthellMediaWebm MthellMediaWebm;

typedef struct MthellMediaWebmInfo {
    /* MTHELL_MEDIA_CODEC_* of the first video track (UNKNOWN if none). */
    int32_t codec;
    uint32_t width;
    uint32_t height;
    /* 1 if frames may carry an alpha stream. */
    uint32_t alpha_mode;
    size_t frame_count;
    /* Seconds: the segment duration, or the last frame's time; 0 if unknown. */
    double duration;
    /* From DefaultDuration or the frame times; 0 if unknown. */
    double frame_rate;
    /* 0 when the file ended inside an element (a partial download). */
    uint32_t complete;
} MthellMediaWebmInfo;

typedef struct MthellMediaWebmFrame {
    int64_t pts_ns;
    uint32_t keyframe;
    const uint8_t *data;
    size_t len;
    /* NULL when the frame has no alpha stream. */
    const uint8_t *alpha;
    size_t alpha_len;
} MthellMediaWebmFrame;

/* Demuxes a WebM file (the bytes are copied); NULL if it is not WebM. */
MthellMediaWebm *mthell_media_webm_open(const uint8_t *data, size_t len);
int32_t mthell_media_webm_info(const MthellMediaWebm *webm, MthellMediaWebmInfo *info);
/* Video frame index (file order) of the first video track. */
int32_t mthell_media_webm_frame(const MthellMediaWebm *webm, size_t index, MthellMediaWebmFrame *frame);
void mthell_media_webm_free(MthellMediaWebm *webm);

/* ---- Sticker writer ------------------------------------------------------------------- */

/* Video stickers and emoji from the story editor (MediaEditorVideoFFMpegWriter): YUVA 4:2:0
 * frames encoded by mthell-vp9 (the picture and the alpha as two VP9 streams) into WebM with
 * the alpha in BlockAdditional. */
typedef struct MthellMediaStickerWriter MthellMediaStickerWriter;

/* frame_rate 0 / bitrate 0: the stock 30 fps / 240 kbit/s (per stream: picture and alpha);
 * key_interval 0: a key frame at the start only. NULL on a bad size. */
MthellMediaStickerWriter *mthell_media_sticker_writer_new(uint32_t width, uint32_t height,
                                                          uint32_t frame_rate, uint32_t bitrate,
                                                          uint32_t key_interval);
/* Y and A are width x height, U and V (width+1)/2 x (height+1)/2, BT.709 studio range. */
int32_t mthell_media_sticker_writer_push(MthellMediaStickerWriter *writer,
                                         const uint8_t *y, size_t y_stride,
                                         const uint8_t *u, size_t u_stride,
                                         const uint8_t *v, size_t v_stride,
                                         const uint8_t *a, size_t a_stride);
/* The WebM file of the frames so far; release `out` with mthell_media_bytes_free. */
int32_t mthell_media_sticker_writer_finish(const MthellMediaStickerWriter *writer,
                                           MthellMediaBytes *out);
void mthell_media_sticker_writer_free(MthellMediaStickerWriter *writer);

/* ---- MP4 ------------------------------------------------------------------------------ */

/* MP4/MOV/M4A demuxing without I/O: find the top-level boxes with mthell_media_mp4_box_header,
 * open the whole `moov` box, add every `moof` box of a fragmented file. Samples are byte ranges
 * of the file, per track in decode order, times in the track timescale (the table ffmpeg's mov
 * demuxer builds with -ignore_editlist 1). Codecs are VideoToolbox's and AudioToolbox's. */

typedef struct MthellMediaMp4 MthellMediaMp4;

typedef struct MthellMediaMp4BoxHeader {
    /* Big-endian four-character code: 'moov' = 0x6D6F6F76. */
    uint32_t kind;
    uint32_t header_len;
    /* Total size including the header; meaningless when size_known is 0 (to the end of file). */
    uint64_t size;
    uint32_t size_known;
} MthellMediaMp4BoxHeader;

typedef struct MthellMediaMp4Info {
    uint32_t timescale;
    uint64_t duration;
    size_t track_count;
    /* 1 when samples come in moof fragments. */
    uint32_t fragmented;
} MthellMediaMp4Info;

#define MTHELL_MEDIA_MP4_TRACK_OTHER 0
#define MTHELL_MEDIA_MP4_TRACK_VIDEO 1
#define MTHELL_MEDIA_MP4_TRACK_AUDIO 2

typedef struct MthellMediaMp4Track {
    uint32_t id;
    /* MTHELL_MEDIA_MP4_TRACK_* */
    uint32_t kind;
    uint32_t timescale;
    uint64_t duration;
    /* Sample entry type, big-endian four-character code ('avc1', 'hvc1', 'mp4a', ...). */
    uint32_t codec;
    /* 'avcC', 'hvcC', 'av1C', 'vpcC', 'dOps' or 'esds' (0: none) and that box's payload. */
    uint32_t config_kind;
    const uint8_t *config;
    size_t config_len;
    /* esds: the MPEG-4 object type and the AudioSpecificConfig. */
    uint32_t object_type;
    const uint8_t *decoder_specific_info;
    size_t decoder_specific_info_len;
    uint32_t width;
    uint32_t height;
    uint32_t channels;
    uint32_t sample_rate;
    /* tkhd matrix: a, b, u, c, d, v, x, y, w. */
    int32_t matrix[9];
    /* Edit list entries (0: none); the empty edits before the first media edit (movie
     * timescale); the first media edit's start (track timescale, -1 if none) and length
     * (movie timescale). */
    uint32_t edit_count;
    uint64_t edit_delay;
    int64_t edit_media_time;
    uint64_t edit_duration;
    size_t sample_count;
} MthellMediaMp4Track;

typedef struct MthellMediaMp4Sample {
    uint64_t offset;
    uint32_t size;
    uint32_t duration;
    int64_t dts;
    int64_t pts;
    uint32_t sync;
} MthellMediaMp4Sample;

/* MTHELL_MEDIA_MALFORMED: too short to tell (16 bytes are enough, 32 for 'uuid'). */
int32_t mthell_media_mp4_box_header(const uint8_t *data, size_t len, MthellMediaMp4BoxHeader *header);
/* The whole moov box, header included (not kept); NULL if it is not one or is malformed. */
MthellMediaMp4 *mthell_media_mp4_open(const uint8_t *moov, size_t len);
/* A whole moof box that starts at byte moof_offset of the file; added may be NULL. */
int32_t mthell_media_mp4_append_fragment(MthellMediaMp4 *mp4, const uint8_t *moof, size_t len,
                                         uint64_t moof_offset, size_t *added);
int32_t mthell_media_mp4_info(const MthellMediaMp4 *mp4, MthellMediaMp4Info *info);
/* Pointers stay valid until the handle is freed. */
int32_t mthell_media_mp4_track(const MthellMediaMp4 *mp4, size_t index, MthellMediaMp4Track *track);
int32_t mthell_media_mp4_sample(const MthellMediaMp4 *mp4, size_t track, size_t index,
                                MthellMediaMp4Sample *sample);
/* The last sync sample presented at or before pts (track timescale), else the first sync sample;
 * MTHELL_MEDIA_NO_PICTURE when the track has no samples. */
int32_t mthell_media_mp4_sync_sample_before(const MthellMediaMp4 *mp4, size_t track, int64_t pts,
                                            size_t *index);
void mthell_media_mp4_free(MthellMediaMp4 *mp4);

/* ---- Video ---------------------------------------------------------------------------- */

typedef struct MthellMediaVideoDecoder MthellMediaVideoDecoder;

typedef struct MthellMediaPicture {
    uint32_t width;
    uint32_t height;
    /* 8, 10 or 12; samples above 8 bits are little-endian uint16. */
    uint32_t bit_depth;
    /* 1,1 = 4:2:0; 1,0 = 4:2:2; 0,0 = 4:4:4. */
    uint32_t subsampling_x;
    uint32_t subsampling_y;
    /* ISO/IEC 23091-4 matrix coefficients: 1 BT.709, 6 BT.601, 9 BT.2020, 2 unspecified. */
    uint32_t matrix;
    /* 1 = full range, 0 = limited (16-235). */
    uint32_t full_range;
    const uint8_t *planes[3];
    size_t strides[3];
} MthellMediaPicture;

/* A single-threaded decoder for MTHELL_MEDIA_CODEC_VP9 or _AV1; NULL if not built in. */
MthellMediaVideoDecoder *mthell_media_video_decoder_new(int32_t codec);
/* One container frame (a VP9 superframe, an AV1 temporal unit). MTHELL_MEDIA_OK: *picture is the
 * frame to show; MTHELL_MEDIA_NO_PICTURE: none for this input. */
int32_t mthell_media_video_decode(MthellMediaVideoDecoder *decoder, const uint8_t *data, size_t len,
                                  MthellMediaPicture *picture);
/* Forgets the references (decode from a keyframe next, e.g. when a sticker loops). */
int32_t mthell_media_video_decoder_reset(MthellMediaVideoDecoder *decoder);
void mthell_media_video_decoder_free(MthellMediaVideoDecoder *decoder);

#ifdef __cplusplus
}
#endif

#endif /* MTHELL_MEDIA_H */
