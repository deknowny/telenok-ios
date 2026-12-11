import Foundation
import TlkReactive
import CoreMedia
import AVFoundation
import TlkKernel
import Zasusemo
import Danavuru
import TlkAccountHub
import Nemobig
import Fugatuz
import TelenokRustMedia

private let kOutputBus: UInt32 = 0
private let kInputBus: UInt32 = 1

private func audioRecorderNativeStreamDescription(sampleRate: Float64) -> AudioStreamBasicDescription {
    var canonicalBasicStreamDescription = AudioStreamBasicDescription()
    canonicalBasicStreamDescription.mSampleRate = sampleRate
    canonicalBasicStreamDescription.mFormatID = kAudioFormatLinearPCM
    canonicalBasicStreamDescription.mFormatFlags = kAudioFormatFlagIsSignedInteger | kAudioFormatFlagIsPacked
    canonicalBasicStreamDescription.mFramesPerPacket = 1
    canonicalBasicStreamDescription.mChannelsPerFrame = 1
    canonicalBasicStreamDescription.mBitsPerChannel = 16
    canonicalBasicStreamDescription.mBytesPerPacket = 2
    canonicalBasicStreamDescription.mBytesPerFrame = 2
    return canonicalBasicStreamDescription
}

private var nextRecorderContextId: Int32 = 0
private func getNextRecorderContextId() -> Int32 {
    return OSAtomicIncrement32(&nextRecorderContextId)
}

private final class Nabose {
    weak var context: Tubekasup?
    
    init(context: Tubekasup?) {
        self.context = context
    }
}

private final class Tevugemub {
    let queue: Tafomefe
    let audioUnit: Atomic<AudioUnit?>
    
    init(queue: Tafomefe, audioUnit: Atomic<AudioUnit?>) {
        self.queue = queue
        self.audioUnit = audioUnit
    }
}

private var audioRecorderContexts: [Int32: Nabose] = [:]
private var audioUnitHolders = Atomic<[Int32: Tevugemub]>(value: [:])

private func addAudioRecorderContext(_ id: Int32, _ context: Tubekasup) {
    audioRecorderContexts[id] = Nabose(context: context)
}

private func removeAudioRecorderContext(_ id: Int32) {
    audioRecorderContexts.removeValue(forKey: id)
}

private func addAudioUnitHolder(_ id: Int32, _ queue: Tafomefe, _ audioUnit: Atomic<AudioUnit?>) {
    let _ = audioUnitHolders.modify { dict in
        var dict = dict
        dict[id] = Tevugemub(queue: queue, audioUnit: audioUnit)
        return dict
    }
}

private func removeAudioUnitHolder(_ id: Int32) {
    let _ = audioUnitHolders.modify { dict in
        var dict = dict
        dict.removeValue(forKey: id)
        return dict
    }
}

private func withAudioRecorderContext(_ id: Int32, _ f: (Tubekasup?) -> Void) {
    if let holder = audioRecorderContexts[id], let context = holder.context {
        f(context)
    } else {
        f(nil)
    }
}

private func withAudioUnitHolder(_ id: Int32, _ f: (Atomic<AudioUnit?>, Tafomefe) -> Void) {
    let audioUnitAndQueue = audioUnitHolders.with { dict -> (Atomic<AudioUnit?>, Tafomefe)? in
        if let record = dict[id] {
            return (record.audioUnit, record.queue)
        } else {
            return nil
        }
    }
    if let (audioUnit, queue) = audioUnitAndQueue {
        f(audioUnit, queue)
    }
}

private func rendererInputProc(refCon: UnsafeMutableRawPointer, ioActionFlags: UnsafeMutablePointer<AudioUnitRenderActionFlags>, inTimeStamp: UnsafePointer<AudioTimeStamp>, inBusNumber: UInt32, inNumberFrames: UInt32, ioData: UnsafeMutablePointer<AudioBufferList>?) -> OSStatus {
    let id = Int32(intptr_t(bitPattern: refCon))
    
    withAudioUnitHolder(id, { (holder, queue) in
        var buffer = AudioBuffer()
        buffer.mNumberChannels = 1;
        buffer.mDataByteSize = inNumberFrames * 2;
        buffer.mData = malloc(Int(inNumberFrames) * 2)
        
        var bufferList = AudioBufferList(mNumberBuffers: 1, mBuffers: buffer)
        
        var status = noErr
        holder.with { audioUnit in
            if let audioUnit = audioUnit {
                status = AudioUnitRender(audioUnit, ioActionFlags, inTimeStamp, inBusNumber, inNumberFrames, &bufferList)
            } else {
                status = kAudioUnitErr_FailedInitialization
            }
        }
        
        if status == noErr {
            queue.async {
                withAudioRecorderContext(id, { context in
                    if let context = context {
                        context.processAndDisposeAudioBuffer(buffer)
                    } else {
                        free(buffer.mData)
                    }
                })
            }
        } else {
            free(buffer.mData)
            Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), "\(tlkLit("eyw5bwsywleu4apobc4sozlstk56qjkp2h3pjqke"))\(status)")
        }
    })
    
    return noErr
}

private let beginToneData: Dekituso? = {
    guard let url = Bundle.main.url(forResource: "begin_record", withExtension: "mp3") else {
        return nil
    }
    return loadTonePlayerData(path: url.path)
}()

final class Tubekasup {
    private let id: Int32
    private let micLevel: Ketoni<Float>
    private let recordingState: Ketoni<Kibagumil>
    private let previewState: Ketoni<Besimal>

    private let beginWithTone: Bool
    private let pauseMusicOnRecording: Bool
    private let beganWithTone: (Bool) -> Void
    
    private var trimRange: Range<Double>?
    
    private var paused = true
    
    private let queue: Tafomefe
    private let mediaManager: Tafozi
    private var oggWriter: RustOggOpusWriter
    private var oggData: VoiceOggBuffer
    private var audioBuffer = Data()
    
    private let audioUnit = Atomic<AudioUnit?>(value: nil)
    
    private var compressedWaveformSamples = Data()
    private var currentPeak: Int64 = 0
    private var currentPeakCount: Int = 0
    private var peakCompressionFactor: Int = 1
    
    private var micLevelPeak: Int16 = 0
    private var micLevelPeakCount: Int = 0
    private var audioLevelPeakUpdate: Double = 0.0
    
    private var recordingStateUpdateTimestamp: Double?
    
    private var hasAudioSession = false
    private var audioSessionDisposable: Zinetu?
    
    //private var tonePlayer: Lezemifin?
    private var toneRenderer: Gizovako?
    private var toneRendererAudioSession: Kodake?
    private var toneRendererAudioSessionActivated = false
    
    private var processSamples = false
    
    private var toneTimer: TlkReactive.Timer?
    private var idleTimerExtensionDisposable: Zinetu?
    
    init(
        queue: Tafomefe,
        mediaManager: Tafozi,
        resumeData: Fidigabu?,
        pushIdleTimerExtension: @escaping () -> Zinetu,
        micLevel: Ketoni<Float>,
        recordingState: Ketoni<Kibagumil>,
        previewState: Ketoni<Besimal>,
        beginWithTone: Bool,
        pauseMusicOnRecording: Bool,
        beganWithTone: @escaping (Bool) -> Void
    ) {
        assert(queue.isCurrent())
        
        self.id = getNextRecorderContextId()
        self.micLevel = micLevel
        self.beginWithTone = beginWithTone
        self.pauseMusicOnRecording = pauseMusicOnRecording
        self.beganWithTone = beganWithTone
        
        self.recordingState = recordingState
        self.previewState = previewState
        
        self.queue = queue
        self.mediaManager = mediaManager
        let oggData = VoiceOggBuffer(data: resumeData?.compressedData ?? Data())
        self.oggData = oggData
        self.oggWriter = makeVoiceOggWriter(oggData)
        
        if beginWithTone, let toneData = audioRecordingToneData {
            self.processSamples = false
            let toneRenderer = Gizovako(audioSession: .custom({ [weak self] control in
                queue.async {
                    if let strongSelf = self {
                        strongSelf.toneRendererAudioSession = control
                        if !strongSelf.paused && strongSelf.hasAudioSession {
                            strongSelf.toneRendererAudioSessionActivated = true
                            control.activate()
                        }
                    }
                }
                return Zelemefa {
                }
            }), playAndRecord: true, soundMuted: false, ambient: false, mixWithOthers: false, forceAudioToSpeaker: false, baseRate: 1.0, audioLevelPipe: Kuzola<Float>(), updatedRate: {
            }, audioPaused: {})
            self.toneRenderer = toneRenderer
            
            let toneDataOffset = Atomic<Int>(value: 0)
            toneRenderer.beginRequestingFrames(queue: DispatchQueue.global(), takeFrame: {
                let frameSize = 44100
                
                var takeRange: Range<Int>?
                let _ = toneDataOffset.modify { current in
                    let count = min(toneData.count - current, frameSize)
                    if count > 0 {
                        takeRange = current ..< (current + count)
                    }
                    return current + count
                }
                
                if let takeRange = takeRange {
                    var blockBuffer: CMBlockBuffer?
                    
                    let bytes = malloc(takeRange.count)!
                    toneData.withUnsafeBytes { rawDataBytes -> Void in
                        let dataBytes = rawDataBytes.baseAddress!.assumingMemoryBound(to: UInt8.self)

                        memcpy(bytes, dataBytes.advanced(by: takeRange.lowerBound), takeRange.count)
                    }
                    let status = CMBlockBufferCreateWithMemoryBlock(allocator: nil, memoryBlock: bytes, blockLength: takeRange.count, blockAllocator: nil, customBlockSource: nil, offsetToData: 0, dataLength: takeRange.count, flags: 0, blockBufferOut: &blockBuffer)
                    if status != noErr {
                        return .finished
                    }
                    
                    let sampleCount = takeRange.count / 2
                    
                    let pts = CMTime(value: Int64(takeRange.lowerBound / 2), timescale: 44100)
                    var timingInfo = CMSampleTimingInfo(duration: CMTime(value: Int64(sampleCount), timescale: 44100), presentationTimeStamp: pts, decodeTimeStamp: pts)
                    var sampleBuffer: CMSampleBuffer?
                    var sampleSize = takeRange.count
                    guard CMSampleBufferCreate(allocator: nil, dataBuffer: blockBuffer, dataReady: true, makeDataReadyCallback: nil, refcon: nil, formatDescription: nil, sampleCount: 1, sampleTimingEntryCount: 1, sampleTimingArray: &timingInfo, sampleSizeEntryCount: 1, sampleSizeArray: &sampleSize, sampleBufferOut: &sampleBuffer) == noErr else {
                        return .finished
                    }
                    
                    if let sampleBuffer = sampleBuffer {
                        return .frame(Kazipezul(type: .audio, sampleBuffer: sampleBuffer, resetDecoder: false, decoded: true))
                    } else {
                        return .finished
                    }
                } else {
                    return .finished
                }
            })
            toneRenderer.start()
            let toneTimer = TlkReactive.Timer(timeout: 0.05, repeat: true, completion: { [weak self] in
                if let strongSelf = self {
                    var wait = false
                    
                    if let toneRenderer = strongSelf.toneRenderer {
                        let toneTime = CMTimebaseGetTime(toneRenderer.audioTimebase)
                        let endTime = CMTime(value: Int64(toneData.count / 2), timescale: 44100)
                        if CMTimeCompare(toneTime, endTime) >= 0 {
                            strongSelf.processSamples = true
                        } else {
                            wait = true
                        }
                    }
                    
                    if !wait {
                        strongSelf.toneTimer?.invalidate()
                    }
                }
                }, queue: queue)
            self.toneTimer = toneTimer
            toneTimer.start()
        } else {
            self.processSamples = true
        }
        
        /*if beginWithTone, let beginToneData = beginToneData {
         self.tonePlayer = Lezemifin()
         self.tonePlayer?.play(data: beginToneData, completed: { [weak self] in
         queue.async {
         guard let strongSelf = self else {
         return
         }
         let toneTimer = SwiftSignalKit.Timer(timeout: 0.3, repeat: false, completion: { [weak self] in
         guard let strongSelf = self else {
         return
         }
         strongSelf.processSamples = true
         }, queue: queue)
         strongSelf.toneTimer = toneTimer
         toneTimer.start()
         }
         })
         } else {
         self.processSamples = true
         }*/
        
        addAudioRecorderContext(self.id, self)
        addAudioUnitHolder(self.id, queue, self.audioUnit)
        
        if let resumeData {
            guard let stateDict = try? JSONSerialization.jsonObject(with: resumeData.resumeData, options: []) as? [String: Any] else {
                Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), tlkLit("zaowoxtcrwae7vc45kfwetmkw4mipc76k6jnxne27m"))
                return
            }
            // A draft's compressed data is the finished stream, which the paused encoder state does not match;
            // appending re-encodes it into a fresh writer instead.
            if !self.oggWriter.resume(state: stateDict, fileByteCount: self.oggData.data.count) {
                let existing = self.oggData.data
                self.oggData = VoiceOggBuffer(data: Data())
                self.oggWriter = makeVoiceOggWriter(self.oggData)
                if !self.oggWriter.beginAppend(existing: existing) {
                    Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), tlkLit("zaowoxtcrwae7vc47sfwexmvxnm2jbpdmxapre5qy4"))
                    return
                }
            }
        } else {
            if !self.oggWriter.begin() {
                Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), "Failed to begin OggWriter")
            }
        }
        
        self.idleTimerExtensionDisposable = (Ludadet<Void, Vudakuf> { subscriber in
            return pushIdleTimerExtension()
        } |> delay(5.0, queue: queue)).start()
    }
    
    deinit {
        assert(self.queue.isCurrent())
        
        self.idleTimerExtensionDisposable?.dispose()
        
        removeAudioRecorderContext(self.id)
        removeAudioUnitHolder(self.id)
        
        self.stop()
        
        self.audioSessionDisposable?.dispose()
        
        self.toneRenderer?.stop()
        self.toneTimer?.invalidate()
    }
    
    private func setupAudioUnit() {
        guard self.audioUnit.with({ $0 }) == nil else {
            return
        }
        var desc = AudioComponentDescription()
        desc.componentType = kAudioUnitType_Output
        desc.componentSubType = kAudioUnitSubType_RemoteIO
        desc.componentFlags = 0
        desc.componentFlagsMask = 0
        desc.componentManufacturer = kAudioUnitManufacturer_Apple
        guard let inputComponent = AudioComponentFindNext(nil, &desc) else {
            return
        }
        var maybeAudioUnit: AudioUnit? = nil
        AudioComponentInstanceNew(inputComponent, &maybeAudioUnit)
        
        guard let audioUnit = maybeAudioUnit else {
            return
        }
        
        var one: UInt32 = 1
        guard AudioUnitSetProperty(audioUnit, kAudioOutputUnitProperty_EnableIO, kAudioUnitScope_Input, 1, &one, 4) == noErr else {
            AudioComponentInstanceDispose(audioUnit)
            return
        }
        
        var audioStreamDescription = audioRecorderNativeStreamDescription(sampleRate: 48000)
        guard AudioUnitSetProperty(audioUnit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Output, 1, &audioStreamDescription, UInt32(MemoryLayout<AudioStreamBasicDescription>.size)) == noErr else {
            AudioComponentInstanceDispose(audioUnit)
            return
        }
        
        guard AudioUnitSetProperty(audioUnit, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &audioStreamDescription, UInt32(MemoryLayout<AudioStreamBasicDescription>.size)) == noErr else {
            AudioComponentInstanceDispose(audioUnit)
            return
        }
        
        var callbackStruct = AURenderCallbackStruct()
        callbackStruct.inputProc = rendererInputProc
        callbackStruct.inputProcRefCon = UnsafeMutableRawPointer(bitPattern: intptr_t(self.id))
        guard AudioUnitSetProperty(audioUnit, kAudioOutputUnitProperty_SetInputCallback, kAudioUnitScope_Global, 0, &callbackStruct, UInt32(MemoryLayout<AURenderCallbackStruct>.size)) == noErr else {
            AudioComponentInstanceDispose(audioUnit)
            return
        }
        
        var zero: UInt32 = 1
        guard AudioUnitSetProperty(audioUnit, kAudioUnitProperty_ShouldAllocateBuffer, kAudioUnitScope_Output, 0, &zero, 4) == noErr else {
            AudioComponentInstanceDispose(audioUnit)
            return
        }
        
        let _ = AudioUnitSetProperty(audioUnit, kAUVoiceIOProperty_MuteOutput, kAudioUnitScope_Global, 0, &zero, 4)
        
        guard AudioUnitInitialize(audioUnit) == noErr else {
            AudioComponentInstanceDispose(audioUnit)
            return
        }
        
        let _ = self.audioUnit.swap(audioUnit)
    }
    
    func start() {
        assert(self.queue.isCurrent())
        
        self.paused = false
    
        if self.audioSessionDisposable == nil {
            let queue = self.queue
            self.audioSessionDisposable = self.mediaManager.audioSession.push(audioSessionType: .voiceMessageRecording(beginWithTone: self.beginWithTone, pauseMusicOnRecording: self.pauseMusicOnRecording), activate: { [weak self] state in
                queue.async {
                    if let strongSelf = self, !strongSelf.paused {
                        strongSelf.hasAudioSession = true
                        strongSelf.setupAudioUnit()
                        strongSelf.audioSessionAcquired(headset: state.isHeadsetConnected)
                    }
                }
            }, deactivate: { [weak self] _ in
                return Ludadet { subscriber in
                    queue.async {
                        if let strongSelf = self {
                            strongSelf.hasAudioSession = false
                            strongSelf.stop()
                            strongSelf.recordingState.set(.stopped)
                            subscriber.putCompletion()
                        }
                    }
                    
                    return EmptyDisposable
                }
            })
        }
    }
    
    func audioSessionAcquired(headset: Bool) {
        if let toneRenderer = self.toneRenderer, headset || self.beginWithTone {
            self.beganWithTone(true)
            if !self.toneRendererAudioSessionActivated {
                self.toneRendererAudioSessionActivated = true
                self.toneRendererAudioSession?.activate()
            }
            toneRenderer.setRate(1.0)
        } else {
            self.processSamples = true
            self.beganWithTone(false)
        }
        
        if let audioUnit = self.audioUnit.with({ $0 }) {
            guard AudioOutputUnitStart(audioUnit) == noErr else {
                self.stop()
                return
            }
        }
    }
    
    func pause() {
        assert(self.queue.isCurrent())
        
        return self.stop()
    }
    
    func resume() {
        assert(self.queue.isCurrent())
        
        if let trimRange = self.trimRange, trimRange.upperBound < self.oggWriter.encodedDuration {
            if self.oggWriter.writeFrame(nil, byteCount: 0) {
                let data = self.oggData.data
                let tempSourceFile = EngineTempBox.shared.tempFile(fileName: "audio.ogg")
                let tempDestinationFile = EngineTempBox.shared.tempFile(fileName: "audio.ogg")
                
                try? data.write(to: URL(fileURLWithPath: tempSourceFile.path))
                
                // The trim is mthell-media's (OD-350 group 11); replaced FFMpegOpusTrimmer, old: submodules/FFMpegBinding/Sources/FFMpegOpusTrimmer.m@591d0d8f40 (telenok-main).
                // The finished writer takes no more frames: continue the trimmed file, or the whole one if the trim refused it.
                var continued = data
                if RustOggOpusTrimmer.trim(tempSourceFile.path, to: tempDestinationFile.path, start: trimRange.lowerBound, end: trimRange.upperBound), let trimmedData = try? Data(contentsOf: URL(fileURLWithPath: tempDestinationFile.path), options: []) {
                    continued = trimmedData
                }
                self.oggData = VoiceOggBuffer(data: Data())
                self.oggWriter = makeVoiceOggWriter(self.oggData)
                if !self.oggWriter.beginAppend(existing: continued) {
                    Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), "Failed to continue the trimmed recording")
                }
                                          
                EngineTempBox.shared.dispose(tempSourceFile)
                EngineTempBox.shared.dispose(tempDestinationFile)
                
                self.trimRange = nil
                self.previewState.set(Besimal(trimRange: self.trimRange))
            }
        }
        
        self.start()
    }
    
    private var resumeData: Data?
    func stop() {
        assert(self.queue.isCurrent())
        
        let state = self.oggWriter.pause()
        
        self.paused = true
        
        if let audioUnit = self.audioUnit.swap(nil) {
            var status = noErr
            
            status = AudioOutputUnitStop(audioUnit)
            if status != noErr {
                Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), "\(tlkLit("j3iyyhmk25qrtjtxv6xl7c2nykeba6pdhtlqfq7vzq7ebfq"))\(status)")
            }
            
            status = AudioUnitUninitialize(audioUnit)
            if status != noErr {
                Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), "\(tlkLit("tvcec3dgq3ne5fjddrukzvbhwhk2ipegmtmwufy2hl3jurdcgy"))\(status)")
            }
            
            status = AudioComponentInstanceDispose(audioUnit)
            if status != noErr {
                Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), "\(tlkLit("boddwhwcuz2vkx6nsj75x2jkqs2iw6xd4vvhpogyzmosjfw3zfn7pnxvvgeafla"))\(status)")
            }
        }
        
        if let toneRenderer = self.toneRenderer, self.toneRendererAudioSessionActivated {
            self.toneRendererAudioSessionActivated = false
            toneRenderer.stop()
        }
        
        let audioSessionDisposable = self.audioSessionDisposable
        self.audioSessionDisposable = nil
        audioSessionDisposable?.dispose()
        
        if !state.isEmpty {
            do {
                let jsonData = try JSONSerialization.data(withJSONObject: state, options: [])
                self.resumeData = jsonData
            } catch {
                Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), "\(tlkLit("fs6rob3xvrovu6ze4fkp3gepwe"))\(error)")
            }
        }
    }
    
    func updateTrimRange(start: Double, end: Double, updatedEnd: Bool, apply: Bool) {
        self.trimRange = start..<end
    }
    
    func processAndDisposeAudioBuffer(_ buffer: AudioBuffer) {
        assert(self.queue.isCurrent())
        
        defer {
            free(buffer.mData)
        }
        
        if !self.processSamples {
            return
        }
        
        let millisecondsPerPacket = 60
        let encoderPacketSizeInBytes = 16000 / 1000 * millisecondsPerPacket * 2
        
        let currentEncoderPacket = malloc(encoderPacketSizeInBytes)!
        defer {
            free(currentEncoderPacket)
        }
        
        var bufferOffset = 0
        
        while true {
            var currentEncoderPacketSize = 0
            
            while currentEncoderPacketSize < encoderPacketSizeInBytes {
                if self.audioBuffer.count != 0 {
                    let takenBytes = min(self.audioBuffer.count, encoderPacketSizeInBytes - currentEncoderPacketSize)
                    if takenBytes != 0 {
                        self.audioBuffer.withUnsafeBytes { rawBytes -> Void in
                            let bytes = rawBytes.baseAddress!.assumingMemoryBound(to: Int8.self)

                            memcpy(currentEncoderPacket.advanced(by: currentEncoderPacketSize), bytes, takenBytes)
                        }
                        self.audioBuffer.replaceSubrange(0 ..< takenBytes, with: Data())
                        currentEncoderPacketSize += takenBytes
                    }
                } else if bufferOffset < Int(buffer.mDataByteSize) {
                    let takenBytes = min(Int(buffer.mDataByteSize) - bufferOffset, encoderPacketSizeInBytes - currentEncoderPacketSize)
                    if takenBytes != 0 {
                        memcpy(currentEncoderPacket.advanced(by: currentEncoderPacketSize), buffer.mData?.advanced(by: bufferOffset), takenBytes)

                        bufferOffset += takenBytes
                        currentEncoderPacketSize += takenBytes
                    }
                } else {
                    break
                }
            }
            
            if currentEncoderPacketSize < encoderPacketSizeInBytes {
                self.audioBuffer.append(currentEncoderPacket.assumingMemoryBound(to: UInt8.self), count: currentEncoderPacketSize)
                break
            } else {
                self.processWaveformPreview(samples: currentEncoderPacket.assumingMemoryBound(to: Int16.self), count: currentEncoderPacketSize / 2)
                
                let _ = self.oggWriter.writeFrame(UnsafeRawPointer(currentEncoderPacket), byteCount: currentEncoderPacketSize)
                
                let timestamp = CACurrentMediaTime()
                if self.recordingStateUpdateTimestamp == nil || self.recordingStateUpdateTimestamp! < timestamp + 0.1 {
                    self.recordingStateUpdateTimestamp = timestamp
                    self.recordingState.set(.recording(duration: oggWriter.encodedDuration, durationMediaTimestamp: timestamp))
                }
            }
        }
    }
    
    func processWaveformPreview(samples: UnsafePointer<Int16>, count: Int) {
        for i in 0 ..< count {
            var sample = samples.advanced(by: i).pointee
            if sample < 0 {
                if sample == Int16.min {
                    sample = Int16.max
                } else {
                    sample = -sample
                }
            }
            
            self.currentPeak = max(Int64(sample), self.currentPeak)
            self.currentPeakCount += 1
            if self.currentPeakCount == self.peakCompressionFactor {
                var compressedPeak = self.currentPeak
                withUnsafeBytes(of: &compressedPeak, { buffer in
                    self.compressedWaveformSamples.append(buffer.bindMemory(to: UInt8.self))
                })
                self.currentPeak = 0
                self.currentPeakCount = 0
                
                let compressedSampleCount = self.compressedWaveformSamples.count / 2
                if compressedSampleCount == 200 {
                    self.compressedWaveformSamples.withUnsafeMutableBytes { rawCompressedSamples -> Void in
                        let compressedSamples = rawCompressedSamples.baseAddress!.assumingMemoryBound(to: Int16.self)

                        for i in 0 ..< 100 {
                            let maxSample = Int64(max(compressedSamples[i * 2 + 0], compressedSamples[i * 2 + 1]))
                            compressedSamples[i] = Int16(maxSample)
                        }
                    }
                    self.compressedWaveformSamples.count = 100 * 2
                    self.peakCompressionFactor *= 2
                }
            }
            
            if self.micLevelPeak < sample {
                self.micLevelPeak = sample
            }
            self.micLevelPeakCount += 1
            
            if self.micLevelPeakCount >= 1200 {
                let level = Float(self.micLevelPeak) / 4000.0
                /*let timestamp = CFAbsoluteTimeGetCurrent()
                if !self.audioLevelPeakUpdate.isZero {
                    let delta = timestamp - self.audioLevelPeakUpdate
                    print("level = \(level), delta = \(delta)")
                }
                self.audioLevelPeakUpdate = timestamp*/
                self.micLevel.set(level)
                self.micLevelPeak = 0
                self.micLevelPeakCount = 0
            }
        }
    }
    
    func takeData() -> Ketuzak? {
        // writeFrame(nil) finishes the stream for good: the writer drops every later frame. Finish a copy and
        // put the live writer back from its paused state, so a resumed recording keeps appending.
        let liveState = self.oggWriter.pause()
        let liveData = self.oggData.data
        defer {
            let oggData = VoiceOggBuffer(data: liveData)
            let oggWriter = makeVoiceOggWriter(oggData)
            if oggWriter.resume(state: liveState, fileByteCount: liveData.count) {
                self.oggData = oggData
                self.oggWriter = oggWriter
            } else {
                Logger.shared.log(tlkLit("clnlc2gqw7bcdwu6z7e662tqq7gwgm2l"), tlkLit("6ovy26rxltrgfbixpeihouzmf33kqgt4grdg7bubwfig76gt645o43v4sh7xutj4h76nrqgq"))
            }
        }

        if self.oggWriter.writeFrame(nil, byteCount: 0) {
            let scaledSamplesMemory = malloc(100 * 2)!
            let scaledSamples: UnsafeMutablePointer<Int16> = scaledSamplesMemory.assumingMemoryBound(to: Int16.self)
            defer {
                free(scaledSamplesMemory)
            }
            memset(scaledSamples, 0, 100 * 2);
            var waveform: Data?
            
            let count = self.compressedWaveformSamples.count / 2
            self.compressedWaveformSamples.withUnsafeMutableBytes { rawSamples -> Void in
                let samples = rawSamples.baseAddress!.assumingMemoryBound(to: Int16.self)

                for i in 0 ..< count {
                    let sample = samples[i]
                    let index = i * 100 / count
                    if (scaledSamples[index] < sample) {
                        scaledSamples[index] = sample;
                    }
                }
                
                var peak: Int16 = 0
                var sumSamples: Int64 = 0
                for i in 0 ..< 100 {
                    let sample = scaledSamples[i]
                    if peak < sample {
                        peak = sample
                    }
                    sumSamples += Int64(sample)
                }
                var calculatedPeak: UInt16 = 0
                calculatedPeak = UInt16((Double(sumSamples) * 1.8 / 100.0))
                
                if calculatedPeak < 2500 {
                    calculatedPeak = 2500
                }
                
                for i in 0 ..< 100 {
                    let sample: UInt16 = UInt16(Int64(scaledSamples[i]))
                    let minPeak = min(Int64(sample), Int64(calculatedPeak))
                    let resultPeak = minPeak * 31 / Int64(calculatedPeak)
                    scaledSamples[i] = Int16(clamping: min(31, resultPeak))
                }
                
                let resultWaveform = AudioWaveform(samples: Data(bytes: scaledSamplesMemory, count: 100 * 2), peak: 31)
                let bitstream = resultWaveform.makeBitstream()
                waveform = AudioWaveform(bitstream: bitstream, bitsPerSample: 5).makeBitstream()
            }
            
            return Ketuzak(
                compressedData: self.oggData.data,
                resumeData: self.resumeData,
                duration: self.oggWriter.encodedDuration,
                waveform: waveform,
                trimRange: nil
            )
        } else {
            return nil
        }
    }
}

/// The voice message's bytes as the writer appends them (TGDataItem's job, OD-350 group 11).
private final class VoiceOggBuffer {
    var data: Data

    init(data: Data) {
        self.data = data
    }
}

/// The voice writer is AudioToolbox's Opus encoder over mthell-media's Ogg (OD-350 group 11); replaced TGOggOpusWriter,
/// old: submodules/OpusBinding/Sources/opusenc/opusenc.m@591d0d8f40 (telenok-main).
private func makeVoiceOggWriter(_ buffer: VoiceOggBuffer) -> RustOggOpusWriter {
    return RustOggOpusWriter(append: { [weak buffer] bytes in
        buffer?.data.append(bytes)
    })
}

struct Besimal: Equatable {
    let trimRange: Range<Double>?
}

final class Keleno: Nimavofig {
    private let queue = Tafomefe()
    private var contextRef: Unmanaged<Tubekasup>?
    private let micLevelValue = Ketoni<Float>(0.0)
    private let recordingStateValue = Ketoni<Kibagumil>(.paused(duration: 0.0))
    private let previewStateValue = Ketoni<Besimal>(Besimal(trimRange: nil))
    
    let beginWithTone: Bool
    
    var micLevel: Ludadet<Float, Vudakuf> {
        return self.micLevelValue.get()
    }
    
    var recordingState: Ludadet<Kibagumil, Vudakuf> {
        return self.recordingStateValue.get()
    }
    
    init(
        mediaManager: Tafozi,
        resumeData: Fidigabu?,
        pushIdleTimerExtension: @escaping () -> Zinetu,
        beginWithTone: Bool,
        pauseMusicOnRecording: Bool,
        beganWithTone: @escaping (Bool) -> Void
    ) {
        self.beginWithTone = beginWithTone
        self.queue.async {
            let context = Tubekasup(queue: self.queue, mediaManager: mediaManager, resumeData: resumeData, pushIdleTimerExtension: pushIdleTimerExtension, micLevel: self.micLevelValue, recordingState: self.recordingStateValue, previewState: self.previewStateValue, beginWithTone: beginWithTone, pauseMusicOnRecording: pauseMusicOnRecording, beganWithTone: beganWithTone)
            self.contextRef = Unmanaged.passRetained(context)
        }
    }
    
    deinit {
        let contextRef = self.contextRef
        self.queue.async {
            contextRef?.release()
        }
    }
    
    func start() {
        self.queue.async {
            if let context = self.contextRef?.takeUnretainedValue() {
                context.start()
            }
        }
    }
    
    func pause() {
        self.queue.async {
            if let context = self.contextRef?.takeUnretainedValue() {
                context.pause()
            }
        }
    }
    
    func resume() {
        self.queue.async {
            if let context = self.contextRef?.takeUnretainedValue() {
                context.resume()
            }
        }
    }
    
    func stop() {
        self.queue.async {
            if let context = self.contextRef?.takeUnretainedValue() {
                context.stop()
            }
        }
    }
    
    func takenRecordedData() -> Ludadet<Ketuzak?, Vudakuf> {
        let dataState: Ludadet<Ketuzak?, Vudakuf> = Ludadet { subscriber in
            self.queue.async {
                if let context = self.contextRef?.takeUnretainedValue() {
                    subscriber.putNext(context.takeData())
                    subscriber.putCompletion()
                } else {
                    subscriber.putNext(nil)
                    subscriber.putCompletion()
                }
            }
            return EmptyDisposable
        }
        let previewState = self.previewStateValue.get()
        
        return combineLatest(
            dataState,
            previewState
        ) |> map { data, preview -> Ketuzak? in
            if let data {
                return Ketuzak(
                    compressedData: data.compressedData,
                    resumeData: data.resumeData,
                    duration: data.duration,
                    waveform: data.waveform,
                    trimRange: preview.trimRange
                )
            } else {
                return nil
            }
        }
    }
    
    func updateTrimRange(start: Double, end: Double, updatedEnd: Bool, apply: Bool) {
        self.previewStateValue.set(Besimal(trimRange: start ..< end))
        self.queue.async {
            if let context = self.contextRef?.takeUnretainedValue() {
                context.updateTrimRange(start: start, end: end, updatedEnd: updatedEnd, apply: apply)
            }
        }
    }
}

// Telenok (uniq M, OD-360): stock text of this file kept ciphered in the binary; the same String at run time
// (telenok-scripts/uniq/uniq_literals.py, cipher of uniq_names.py).
fileprivate func tlkLit(_ code: StaticString) -> String {
    var bytes: [UInt8] = []
    var acc: UInt32 = 0
    var bits = 0
    code.withUTF8Buffer { buffer in
        bytes.reserveCapacity(buffer.count * 5 / 8)
        for c in buffer {
            acc = (acc << 5) | (c >= 97 ? UInt32(c &- 97) : UInt32(c &- 24))
            bits += 5
            if bits >= 8 {
                bits -= 8
                bytes.append(UInt8(truncatingIfNeeded: acc >> UInt32(bits)))
            }
        }
    }
    var state: UInt64 = 0xBB6C85CC807B9B16 ^ (UInt64(bytes.count) &* 0x9E3779B97F4A7C15)
    var i = 0
    while i < bytes.count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        var k: UInt64 = 0
        while k < 8 && i < bytes.count {
            bytes[i] ^= UInt8(truncatingIfNeeded: z >> (8 &* k))
            k += 1
            i += 1
        }
    }
    return String(decoding: bytes, as: UTF8.self)
}
