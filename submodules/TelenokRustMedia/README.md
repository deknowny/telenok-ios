# TelenokRustMedia

Media on Rust (OD-350, group 11): the app's only path for video stickers (WebM/VP9) and voice messages (Ogg Opus
write, trim; AudioToolbox Opus). Design, proofs and gates: [docs/media-rust.md](../../docs/media-rust.md).

- `Core/` (TelenokRustMediaCore): YUV(A) to BGRA with vImage; `TelenokPlaybackPCM` — the player's audio format,
  chunks, 48→44.1 kHz resample, ExtAudioFile decode. Pure Swift + system frameworks, host test.
- `Sources/` (TelenokRustMedia): the bridge to `mthell_media_*` (MTHellMediaFFI, the engine archive): WebM/VP9
  stickers, Ogg Opus read/trim/write, Opus through AudioToolbox, Ogg Vorbis decode (`RustOggVorbisDecoder`). `RustAudioPlaybackDecoder` — the whole file for MediaPlayer's
  `TelenokAudioFileFrameSource` (voice playback, recording preview, sticker sounds).
  `RustMP4Movie` — MP4/MOV/M4A tracks and sample tables (moov, fMP4 moof) for the player's readers that replace
  ffmpeg's avformat; decoding stays VideoToolbox/AudioToolbox. Also: Opus→AAC for transcription (ConvertOpusToAAC),
  the video sticker frame cache and WebM first frames (`RustWebMVideoReader.firstFrameImage`).
  `RustProgressiveOggFile` — a streamed Ogg Opus/Vorbis file played while it downloads (mthell-media's
  `mthell_media_ogg_audio_*`, Opus through AudioToolbox; `Core/TelenokStreamedAudio.swift`: the timeline, the
  chunked resampler and the `TelenokStreamedAudio` protocol RustMediaFrameSource reads).
  `RustLiveStreamPart` — a live stream's MP4 part as an MPEG-TS HLS segment (FFMpegLiveMuxer's output) and its
  audio length for the direct player (TelegramVoip, TelegramCallsUI).
