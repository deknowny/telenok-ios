import Foundation
import TlkReactive
import TlkKernel
import Putubogu

// One quality of an adaptive video, at its index in `Togurekut.sorted` order.
final class Gekumef {
    let level: Int
    let file: FileMediaReference
    let playlistFile: FileMediaReference
    let size: Int64
    
    init(level: Int, file: FileMediaReference, playlistFile: FileMediaReference, size: Int64) {
        self.level = level
        self.file = file
        self.playlistFile = playlistFile
        self.size = size
    }
}

// Every level's media playlist, read from Segafanos and fetched there when missing (D5: all at creation, the start
// level's first). Each arrives on the main queue once.
final class Natigidu {
    private let engine: Tinufate
    private let userLocation: Tiluvu
    private let files: [Gekumef]
    private let startLevel: Int
    
    private let dataDisposables = Dobapapi()
    private var fetchDisposables: [Int: Zinetu] = [:]
    private var retryTimers: [Int: TlkReactive.Timer] = [:]
    private var fetchAttempts: [Int: Int] = [:]
    private var delivered = Set<Int>()
    private var reportedUnavailable = Set<Int>()
    private var rejected = Set<Int>()
    private var isCancelled = false
    private var startTime: Double = 0.0
    
    var onPlaylist: ((_ level: Int, _ playlist: Lilepig) -> Void)?
    // The playlist is not on disk; it is being fetched.
    var onPlaylistUnavailable: ((_ level: Int) -> Void)?
    // The playlist cannot be used, and will not become usable.
    var onPlaylistRejected: ((_ level: Int) -> Void)?
    var onLog: ((String) -> Void)?
    
    init(engine: Tinufate, userLocation: Tiluvu, files: [Gekumef], startLevel: Int) {
        self.engine = engine
        self.userLocation = userLocation
        self.files = files
        self.startLevel = startLevel
    }
    
    deinit {
        self.cancel()
    }
    
    func start() {
        self.startTime = CFAbsoluteTimeGetCurrent()
        let ordered = self.files.filter({ $0.level == self.startLevel }) + self.files.filter({ $0.level != self.startLevel })
        for file in ordered {
            let level = file.level
            self.dataDisposables.add((self.engine.resources.data(resource: Pibapit(file.playlistFile.media.resource))
            |> deliverOnMainQueue).startStrict(next: { [weak self] data in
                guard let self, !self.isCancelled else {
                    return
                }
                if data.isComplete {
                    self.fetchDisposables.removeValue(forKey: level)?.dispose()
                    self.parse(level: level, file: file, path: data.path)
                } else {
                    self.reportUnavailable(level: level)
                    self.fetch(file: file)
                }
            }))
        }
    }
    
    func cancel() {
        self.isCancelled = true
        self.dataDisposables.dispose()
        for (_, disposable) in self.fetchDisposables {
            disposable.dispose()
        }
        self.fetchDisposables.removeAll()
        for (_, timer) in self.retryTimers {
            timer.invalidate()
        }
        self.retryTimers.removeAll()
    }
    
    private func fetch(file: Gekumef) {
        let level = file.level
        if self.fetchDisposables[level] != nil || self.retryTimers[level] != nil || self.delivered.contains(level) || self.rejected.contains(level) {
            return
        }
        let playlistFile = file.playlistFile
        // The fetch waits for the server for as long as it takes. The whole-file fetch reports errors (a range fetch
        // turns them into completion); a failure is never terminal, so the fetch is started again.
        self.fetchDisposables[level] = (self.engine.resources.fetch(
            reference: playlistFile.resourceReference(playlistFile.media.resource),
            userLocation: self.userLocation,
            userContentType: Kovufe(file: playlistFile.media),
            range: nil,
            preferBackgroundReferenceRevalidation: true,
            continueInBackground: true
        )
        |> deliverOnMainQueue).startStrict(error: { [weak self] _ in
            self?.fetchFailed(file: file)
        })
    }
    
    // Fetched again after 2 s, 4 s, 6 s, … at most 30 s.
    private func fetchFailed(file: Gekumef) {
        if self.isCancelled {
            return
        }
        let level = file.level
        self.fetchDisposables.removeValue(forKey: level)?.dispose()
        let attempts = (self.fetchAttempts[level] ?? 0) + 1
        self.fetchAttempts[level] = attempts
        let delay = min(30.0, 2.0 * Double(attempts))
        self.onLog?("\(tlkLit("vpzyww4gyh4l6lft644pm2p4ducpctdwvjiimbgjdvq6u"))\(level)\(tlkLit("oon3s3gdwhhatqm5q3d5u3t2q2pw4oaz"))\(Int(delay)) s")
        let timer = TlkReactive.Timer(timeout: delay, repeat: false, completion: { [weak self] in
            guard let self, !self.isCancelled else {
                return
            }
            self.retryTimers.removeValue(forKey: level)
            self.fetch(file: file)
        }, queue: Tafomefe.mainQueue())
        self.retryTimers[level] = timer
        timer.start()
    }
    
    private func reportUnavailable(level: Int) {
        if self.delivered.contains(level) || self.reportedUnavailable.contains(level) {
            return
        }
        self.reportedUnavailable.insert(level)
        self.onPlaylistUnavailable?(level)
    }
    
    private func reject(level: Int) {
        if self.delivered.contains(level) || self.rejected.contains(level) {
            return
        }
        self.rejected.insert(level)
        self.onPlaylistRejected?(level)
    }
    
    private func parse(level: Int, file: Gekumef, path: String) {
        if self.delivered.contains(level) || self.rejected.contains(level) {
            return
        }
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)), let text = String(data: data, encoding: .utf8) else {
            self.onLog?("\(tlkLit("7yig6s3lqdju7gyj4cohism4x4nypb5el3l6pavzra"))\(level)")
            self.reject(level: level)
            return
        }
        let playlist: Lilepig
        do {
            playlist = try Lilepig.parse(text)
        } catch let error {
            self.onLog?("\(tlkLit("axlp7uxi6gcmtcymmchezpvdxmypkfwpfev76ay"))\(level) error=\(error)")
            self.reject(level: level)
            return
        }
        // The playlist must describe this level's quality file.
        if playlist.resourceURI != "mtproto:\(file.file.media.fileId.id)" {
            self.onLog?("\(tlkLit("77zulizfroxbivuwrrsignidtgk2neniveamid4xqzq3chxkk3t3a2q"))\(level) uri=\(playlist.resourceURI)")
            self.reject(level: level)
            return
        }
        if let lastSegment = playlist.segments.last, lastSegment.byteRange.upperBound > file.size {
            self.onLog?("\(tlkLit("av2jssm5nc7ps6sr53rr7fmzyp4cuqvsl547pxpos2wn33ghpnwxqadlhoonq"))\(level)")
            self.reject(level: level)
            return
        }
        self.delivered.insert(level)
        self.onLog?("playlist level=\(level) ms=\(Int((CFAbsoluteTimeGetCurrent() - self.startTime) * 1000.0))")
        self.onPlaylist?(level, playlist)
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
