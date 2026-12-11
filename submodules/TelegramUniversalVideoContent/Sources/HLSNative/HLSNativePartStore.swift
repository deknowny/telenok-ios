import Foundation
import TlkReactive
import TlkKernel
import Danavuru
import Putubogu

// Turns on-disk segments into the player's parts: the bytes (the level's init, then the segment) go to a temp file
// that is probed for its media times, as SourceBuffer.appendBuffer did in the JavaScript player.
//
// The store owns the temp files. A removed part's file is disposed on the main-queue turn after the next parts list
// is built, by which time the player has that list: SwiftSignalKit delivers a main-queue signal synchronously on
// the main queue, so the player switches lists during the emission. (Pegimadud.Fumidepe does not dispose
// its file; livestreams depend on that.)
final class Tepurumem {
    // A range Segafanos lost (a cleared cache) never completes a read; give up on it.
    private static let readTimeout: Double = 10.0
    
    private let engine: Tinufate
    private let files: [Gekumef]
    private let queue = Tafomefe(name: tlkLit("sx5tzczlwwun2njjxpbmf2jadykr2"))
    
    private var parts: [Mekizev: Pegimadud] = [:]
    private var pendingDisposal: [EngineTempBoxFile] = []
    private var makeDisposables: [Mekizev: Zinetu] = [:]
    
    init(engine: Tinufate, files: [Gekumef]) {
        self.engine = engine
        self.files = files
    }
    
    deinit {
        self.removeAll()
    }
    
    // Main queue in, main queue out.
    func makePart(level: Int, request: Zureluso, completion: @escaping (Ritoze) -> Void) {
        guard level >= 0 && level < self.files.count else {
            completion(.failed)
            return
        }
        let qualityFile = self.files[level]
        let resource = Pibapit(qualityFile.file.media.resource)
        let size = qualityFile.size
        let queue = self.queue
        
        let initData: Ludadet<Data?, Vudakuf>
        if let initRange = request.initRange {
            initData = self.engine.resources.rangeData(resource: resource, size: size, range: initRange)
            |> take(1)
            |> map { data, isComplete -> Data? in
                return isComplete ? data : nil
            }
        } else {
            initData = .single(Data())
        }
        let segmentData = self.engine.resources.rangeData(resource: resource, size: size, range: request.dataRange)
        |> take(1)
        |> map { data, isComplete -> Data? in
            return isComplete ? data : nil
        }
        let bytes = combineLatest(initData, segmentData)
        |> take(1)
        |> map { initData, segmentData -> (Data, Data)? in
            guard let initData, let segmentData else {
                return nil
            }
            return (initData, segmentData)
        }
        |> timeout(Tepurumem.readTimeout, queue: queue, alternate: .single(nil))
        
        // Written and probed on the store's queue. A make cancelled meanwhile disposes the file it wrote.
        let part: Ludadet<Pegimadud?, Vudakuf> = Ludadet { subscriber in
            let isCancelled = Atomic<Bool>(value: false)
            let disposable = (bytes |> deliverOn(queue)).start(next: { value in
                guard let (initData, segmentData) = value else {
                    subscriber.putNext(nil)
                    subscriber.putCompletion()
                    return
                }
                let tempFile = EngineTempBox.shared.tempFile(fileName: "data.mp4")
                var combined = Data()
                combined.reserveCapacity(initData.count + segmentData.count)
                combined.append(initData)
                combined.append(segmentData)
                guard let _ = try? combined.write(to: URL(fileURLWithPath: tempFile.path), options: .atomic), let trackTiming = Tepurumem.trackTiming(data: combined, path: tempFile.path), let timing = Rotakos.range(audio: trackTiming.audio, video: trackTiming.video) else {
                    EngineTempBox.shared.dispose(tempFile)
                    subscriber.putNext(nil)
                    subscriber.putCompletion()
                    return
                }
                if isCancelled.with({ $0 }) {
                    EngineTempBox.shared.dispose(tempFile)
                    return
                }
                subscriber.putNext(Pegimadud(
                    startTime: timing.start,
                    endTime: timing.end,
                    content: Pegimadud.Fumidepe(file: tempFile, ignoreAudioEditList: true),
                    codecName: trackTiming.videoCodecName,
                    offsetTime: 0.0
                ))
                subscriber.putCompletion()
            })
            return Zelemefa {
                let _ = isCancelled.swap(true)
                disposable.dispose()
            }
        }
        
        let key = request.key
        self.makeDisposables.removeValue(forKey: key)?.dispose()
        self.makeDisposables[key] = (part |> deliverOnMainQueue).startStrict(next: { [weak self] part in
            guard let self else {
                if let part {
                    EngineTempBox.shared.dispose(part.content.file)
                }
                return
            }
            self.makeDisposables.removeValue(forKey: key)?.dispose()
            if let part {
                if let previous = self.parts[key] {
                    self.pendingDisposal.append(previous.content.file)
                }
                self.parts[key] = part
                completion(.appended(start: part.startTime, end: part.endTime))
            } else {
                completion(.failed)
            }
        })
    }
    
    // Each track's start and duration and the video codec, from the part's boxes (`Ganivom`), else from
    // mthell-media's demuxer over the written file (RustMP4MediaInfo; was ffmpeg's probe, OD-350 group 11).
    private static func trackTiming(data: Data, path: String) -> (audio: (start: Double, duration: Double)?, video: (start: Double, duration: Double)?, videoCodecName: String?)? {
        if let info = Ganivom.parse(data) {
            return (info.audio.map { ($0.start, $0.duration) }, info.video.map { ($0.start, $0.duration) }, info.videoCodecName)
        }
        guard let mediaInfo = RustMP4MediaInfo.extract(path: path) else {
            return nil
        }
        return (mediaInfo.audio.map { ($0.startTime.seconds, $0.duration.seconds) }, mediaInfo.video.map { ($0.startTime.seconds, $0.duration.seconds) }, mediaInfo.video?.codecName)
    }

    // The player's parts for the buffered segments, sorted by start time (the player reads them in array order).
    // Parts the controller no longer holds (a result it ignored after a seek or a quality change) are released.
    func parts(for buffered: [Nadebepep]) -> [Pegimadud] {
        let bufferedKeys = Set(buffered.map(\.key))
        for key in Array(self.parts.keys) where !bufferedKeys.contains(key) && self.makeDisposables[key] == nil {
            if let part = self.parts.removeValue(forKey: key) {
                self.pendingDisposal.append(part.content.file)
            }
        }
        let result = buffered.compactMap({ self.parts[$0.key] }).sorted(by: { $0.startTime < $1.startTime })
        self.scheduleDisposal()
        return result
    }
    
    func remove(keys: [Mekizev]) {
        for key in keys {
            self.makeDisposables.removeValue(forKey: key)?.dispose()
            if let part = self.parts.removeValue(forKey: key) {
                self.pendingDisposal.append(part.content.file)
            }
        }
    }
    
    func removeAll() {
        for (_, disposable) in self.makeDisposables {
            disposable.dispose()
        }
        self.makeDisposables.removeAll()
        for (_, part) in self.parts {
            EngineTempBox.shared.dispose(part.content.file)
        }
        self.parts.removeAll()
        for file in self.pendingDisposal {
            EngineTempBox.shared.dispose(file)
        }
        self.pendingDisposal.removeAll()
    }
    
    private func scheduleDisposal() {
        if self.pendingDisposal.isEmpty {
            return
        }
        let files = self.pendingDisposal
        self.pendingDisposal.removeAll()
        // A real dispatch: Tafomefe.mainQueue().async would run at once on the main queue, before the emission.
        DispatchQueue.main.async {
            for file in files {
                EngineTempBox.shared.dispose(file)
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
