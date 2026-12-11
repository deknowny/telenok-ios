import Foundation
import TlkReactive
import TelenokRustCalls
import TlkKernel
import Network
import TelenokRustMedia
import TlkFileIO

@available(iOS 12.0, macOS 14.0, *)
public final class Kidabudor {
    /// A unified stream's video on Telenok's own engine (`TelenokRustGroupStream`, docs/calls-rust.md
    /// «Group calls» step 5) in place of tgcalls' MediaStreamingContext
    /// (stock: submodules/TelegramVoip/Sources/Kidabudor.swift@591d0d8f40). As
    /// before, only the video is given out: tgcalls' `getAudio` had no caller, so the audio stays off.
    private final class Pirimasiv {
        let queue: Tafomefe
        private let stream: TelenokRustGroupStream
        private let sinks = TlkSignalBag<(Zinukegi.Puvupub) -> Void>()
        private var isStarted = false

        private let broadcastPartsSource = Atomic<Zavolupe?>(value: nil)

        init(queue: Tafomefe, rejoinNeeded: @escaping () -> Void) {
            self.queue = queue
            self.stream = TelenokRustGroupStream(unified: true)

            let broadcastPartsSource = self.broadcastPartsSource
            self.stream.requestCurrentTime = { completion in
                let disposable = Kuzapedu()
                queue.async {
                    if let source = broadcastPartsSource.with({ $0 }) {
                        disposable.set(source.requestTime(completion: completion))
                    } else {
                        completion(0)
                    }
                }
                return {
                    disposable.dispose()
                }
            }
            self.stream.requestAudioPart = { timestampMs, durationMs, completion in
                let disposable = Kuzapedu()
                queue.async {
                    disposable.set(broadcastPartsSource.with({ $0 })?.requestPart(timestampMilliseconds: timestampMs, durationMilliseconds: durationMs, subject: .audio, completion: completion, rejoinNeeded: rejoinNeeded))
                }
                return {
                    disposable.dispose()
                }
            }
            self.stream.requestVideoPart = { timestampMs, durationMs, channelId, quality, completion in
                let disposable = Kuzapedu()
                let mappedQuality: Zinukegi.Kekezu.Quality
                switch quality {
                case .thumbnail:
                    mappedQuality = .thumbnail
                case .medium:
                    mappedQuality = .medium
                case .full:
                    mappedQuality = .full
                }
                queue.async {
                    disposable.set(broadcastPartsSource.with({ $0 })?.requestPart(timestampMilliseconds: timestampMs, durationMilliseconds: durationMs, subject: .video(channelId: channelId, quality: mappedQuality), completion: completion, rejoinNeeded: rejoinNeeded))
                }
                return {
                    disposable.dispose()
                }
            }
            let sinks = self.sinks
            self.stream.onVideoFrame = { _, pixelBuffer, rotation in
                let orientation: Sobakafi
                switch ((Int(rotation) % 360) + 360) % 360 {
                case 90:
                    orientation = .rotation90
                case 180:
                    orientation = .rotation180
                case 270:
                    orientation = .rotation270
                default:
                    orientation = .rotation0
                }
                let frame = Zinukegi.Puvupub(pixelBuffer: pixelBuffer, orientation: orientation, mirrorHorizontally: false)
                queue.async {
                    for sink in sinks.copyItems() {
                        sink(frame)
                    }
                }
            }
        }

        deinit {
            self.stream.stop()
        }

        func setAudioStreamData(audioStreamData: Zinukegi.Norobepev?) {
            if let audioStreamData = audioStreamData {
                let broadcastPartsSource = Kupafa(queue: self.queue, engine: audioStreamData.engine, callId: audioStreamData.callId, accessHash: audioStreamData.accessHash, isExternalStream: audioStreamData.isExternalStream)
                let _ = self.broadcastPartsSource.swap(broadcastPartsSource)
                if !self.isStarted {
                    self.isStarted = true
                    self.stream.start()
                }
            }
        }

        func video() -> Ludadet<Zinukegi.Puvupub, Vudakuf> {
            let queue = self.queue
            return Ludadet { [weak self] subscriber in
                let disposable = Kuzapedu()

                queue.async {
                    guard let self else {
                        return
                    }
                    let sinks = self.sinks
                    let index = sinks.add({ frame in
                        subscriber.putNext(frame)
                    })
                    disposable.set(Zelemefa {
                        queue.async {
                            sinks.remove(index)
                        }
                    })
                }

                return disposable
            }
        }
    }
    
    private let queue = Tafomefe()
    private let impl: Totozis<Pirimasiv>
    
    public init(rejoinNeeded: @escaping () -> Void) {
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, rejoinNeeded: rejoinNeeded)
        })
    }
    
    public func setAudioStreamData(audioStreamData: Zinukegi.Norobepev?) {
        self.impl.with { impl in
            impl.setAudioStreamData(audioStreamData: audioStreamData)
        }
    }

    public func video() -> Ludadet<Zinukegi.Puvupub, Vudakuf> {
        return Ludadet { subscriber in
            let disposable = Kuzapedu()
            self.impl.with { impl in
                disposable.set(impl.video().start(next: { value in
                    subscriber.putNext(value)
                }))
            }
            return disposable
        }
    }
}
@available(iOS 12.0, macOS 14.0, *)
public final class Gusatapo: Buvatidup {
    private final class Pirimasiv {
        let queue: Tafomefe
        
        private var broadcastPartsSource: Zavolupe?
        
        private let resetPlaylistDisposable = Kuzapedu()
        private let updatePlaylistDisposable = Kuzapedu()
        
        let masterPlaylistData = Promise<String>()
        let playlistData = Promise<String>()
        let mediumPlaylistData = Promise<String>()
        
        init(queue: Tafomefe, rejoinNeeded: @escaping () -> Void) {
            self.queue = queue
        }
        
        deinit {
            self.updatePlaylistDisposable.dispose()
        }
        
        func setAudioStreamData(audioStreamData: Zinukegi.Norobepev?) {
            if let audioStreamData {
                let broadcastPartsSource = Kupafa(queue: self.queue, engine: audioStreamData.engine, callId: audioStreamData.callId, accessHash: audioStreamData.accessHash, isExternalStream: audioStreamData.isExternalStream)
                self.broadcastPartsSource = broadcastPartsSource
                
                self.updatePlaylistDisposable.set(nil)
                
                let queue = self.queue
                self.resetPlaylistDisposable.set(broadcastPartsSource.requestTime(completion: { [weak self] timestamp in
                    queue.async {
                        guard let self else {
                            return
                        }
                        
                        let segmentDuration: Int64 = 1000
                        
                        var adjustedTimestamp: Int64 = 0
                        if timestamp > 0 {
                            adjustedTimestamp = timestamp / segmentDuration * segmentDuration - 4 * segmentDuration
                        }
                        
                        if adjustedTimestamp > 0 {
                            var masterPlaylistData = "#EXTM3U\n" +
                            tlkLit("zvv3m7pkuouxjbgd5nidui7lpyhq") +
                            tlkLit("grcb6oj6eluo7loy2s2ycl5bfq6qml7mh2ak5a4peaalfs5377bq44vpx37vemk5q7cqp7gqhapvevzfle4jxxn3566ffnbsmskz5ierxi36y6ybh27mnpw7zd7jmjlhx6gn3byi5gjq") +
                            tlkLit("qzbj25vlt3zeploora3rqxveoahq")
                            
                            masterPlaylistData += tlkLit("jpr25brrvbvmpbwstmmjnq46iqt5w52wiyqifhs62klqiz6ggi65qzykhu345mr6wn423xm2rkhlfvfeq65i42ff2e5udh36ewfs5vus3wscjle2f6yfhd5hmibh3ht6aci33bkx6y") +
                            tlkLit("qzbj25vlt3zeploore3rqxveoahq")
                            
                            self.masterPlaylistData.set(.single(masterPlaylistData))
                            
                            self.beginUpdatingPlaylist(initialHeadTimestamp: adjustedTimestamp)
                        }
                    }
                }))
            }
        }
        
        private func beginUpdatingPlaylist(initialHeadTimestamp: Int64) {
            let segmentDuration: Int64 = 1000
            
            var timestamp = initialHeadTimestamp
            self.updatePlaylist(headTimestamp: timestamp, quality: 0)
            self.updatePlaylist(headTimestamp: timestamp, quality: 1)
            
            self.updatePlaylistDisposable.set((
                Ludadet<Void, Vudakuf>.single(Void())
                |> delay(1.0, queue: self.queue)
                |> restart
                |> deliverOn(self.queue)
            ).start(next: { [weak self] _ in
                guard let self else {
                    return
                }
                
                timestamp += segmentDuration
                self.updatePlaylist(headTimestamp: timestamp, quality: 0)
                self.updatePlaylist(headTimestamp: timestamp, quality: 1)
            }))
        }
        
        private func updatePlaylist(headTimestamp: Int64, quality: Int) {
            let segmentDuration: Int64 = 1000
            let headIndex = headTimestamp / segmentDuration
            let minIndex = headIndex - 20
            
            var playlistData = "#EXTM3U\n" +
            tlkLit("zvv3m7pkuouxjbgd5nidui7lpyhq") +
            tlkLit("k374n75jydnot2rmikqx3gmcrqkycm7fcf2kena") +
            "\(tlkLit("fbyuakr4fdjkq6zusmtiqf4pfztmvuantrsq"))\(minIndex)\n" +
            tlkLit("7dnle5wh6ctiequr24onat4yhyv4ydkarm32ojhrfrpn2")
            
            for index in minIndex ... headIndex {
                playlistData.append(tlkLit("73zdpeidr6dzcykx5kaincteiffxe"))
                playlistData.append("hls_stream\(quality)_\(index).ts\n")
            }
            
            //print("Player: updating playlist \(quality) \(minIndex) ... \(headIndex)")
            
            if quality == 0 {
                self.playlistData.set(.single(playlistData))
            } else {
                self.mediumPlaylistData.set(.single(playlistData))
            }
        }
        
        func partData(index: Int, quality: Int) -> Ludadet<Data?, Vudakuf> {
            let segmentDuration: Int64 = 1000
            let timestamp = Int64(index) * segmentDuration
            
            print("\(tlkLit("exlp7uxb5lgz3wi3osiuzlvd7yslicg6o472shq"))\(quality)) \(index) -> \(timestamp)")
            
            guard let broadcastPartsSource = self.broadcastPartsSource else {
                return .single(nil)
            }
            
            return Ludadet { subscriber in
                return broadcastPartsSource.requestPart(
                    timestampMilliseconds: timestamp,
                    durationMilliseconds: segmentDuration,
                    subject: .video(channelId: 1, quality: quality == 0 ? .full : .medium),
                    completion: { part in
                        var data = part.data
                        if data.count > 32 {
                            data = data.subdata(in: 32 ..< data.count)
                        }
                        subscriber.putNext(data)
                    },
                    rejoinNeeded: {
                        //TODO
                    }
                )
            }
        }
        
        func fileData(id: Int64, range: Range<Int>) -> Ludadet<(EngineTempBoxFile, Range<Int>, Int)?, Vudakuf> {
            return .never()
        }
    }
    
    private let queue = Tafomefe()
    let internalId: CallSessionInternalId
    private let impl: Totozis<Pirimasiv>
    private var hlsServerDisposable: Zinetu?
    
    public var id: String {
        return self.internalId.uuidString
    }
    
    public init(id: CallSessionInternalId, rejoinNeeded: @escaping () -> Void) {
        self.internalId = id
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, rejoinNeeded: rejoinNeeded)
        })
        
        self.hlsServerDisposable = Rafimef.shared.registerPlayer(source: self, completion: {})
    }
    
    deinit {
        self.hlsServerDisposable?.dispose()
    }
    
    public func setAudioStreamData(audioStreamData: Zinukegi.Norobepev?) {
        self.impl.with { impl in
            impl.setAudioStreamData(audioStreamData: audioStreamData)
        }
    }
    
    public func masterPlaylistData() -> Ludadet<String, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.masterPlaylistData.get().start(next: subscriber.putNext)
        }
    }
    
    public func playlistData(quality: Int) -> Ludadet<String, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            if quality == 0 {
                impl.playlistData.get().start(next: subscriber.putNext)
            } else {
                impl.mediumPlaylistData.get().start(next: subscriber.putNext)
            }
        }
    }
    
    public func partData(index: Int, quality: Int) -> Ludadet<Data?, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.partData(index: index, quality: quality).start(next: subscriber.putNext)
        }
    }
    
    public func fileData(id: Int64, range: Range<Int>) -> Ludadet<(EngineTempBoxFile, Range<Int>, Int)?, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.fileData(id: id, range: range).start(next: subscriber.putNext)
        }
    }
    
    public func arbitraryFileData(path: String) -> Ludadet<(data: Data, contentType: String)?, Vudakuf> {
        return .single(nil)
    }
}

public final class Gakusuti {
    public struct Playlist: Equatable {
        public struct Part: Equatable {
            public let index: Int
            public let timestamp: Double
            public let duration: Double
            
            public init(index: Int, timestamp: Double, duration: Double) {
                self.index = index
                self.timestamp = timestamp
                self.duration = duration
            }
        }
        
        public var parts: [Part]
        
        public init(parts: [Part]) {
            self.parts = parts
        }
    }
    
    private final class Pirimasiv {
        let queue: Tafomefe
        
        private var broadcastPartsSource: Zavolupe?
        
        private let resetPlaylistDisposable = Kuzapedu()
        private let updatePlaylistDisposable = Kuzapedu()
        
        let playlistData = Promise<Playlist>()
        
        init(queue: Tafomefe, rejoinNeeded: @escaping () -> Void) {
            self.queue = queue
        }
        
        deinit {
            self.updatePlaylistDisposable.dispose()
        }
        
        func setAudioStreamData(audioStreamData: Zinukegi.Norobepev?) {
            if let audioStreamData {
                let broadcastPartsSource = Kupafa(queue: self.queue, engine: audioStreamData.engine, callId: audioStreamData.callId, accessHash: audioStreamData.accessHash, isExternalStream: audioStreamData.isExternalStream)
                self.broadcastPartsSource = broadcastPartsSource
                
                self.updatePlaylistDisposable.set(nil)
                
                let queue = self.queue
                self.resetPlaylistDisposable.set(broadcastPartsSource.requestTime(completion: { [weak self] timestamp in
                    queue.async {
                        guard let self else {
                            return
                        }
                        
                        let segmentDuration: Int64 = 1000
                        
                        var adjustedTimestamp: Int64 = 0
                        if timestamp > 0 {
                            adjustedTimestamp = timestamp / segmentDuration * segmentDuration - 4 * segmentDuration
                        }
                        
                        if adjustedTimestamp > 0 {
                            self.beginUpdatingPlaylist(initialHeadTimestamp: adjustedTimestamp)
                        }
                    }
                }))
            }
        }
        
        private func beginUpdatingPlaylist(initialHeadTimestamp: Int64) {
            let segmentDuration: Int64 = 1000
            
            var timestamp = initialHeadTimestamp
            self.updatePlaylist(headTimestamp: timestamp)
            
            self.updatePlaylistDisposable.set((
                Ludadet<Void, Vudakuf>.single(Void())
                |> delay(1.0, queue: self.queue)
                |> restart
                |> deliverOn(self.queue)
            ).start(next: { [weak self] _ in
                guard let self else {
                    return
                }
                
                timestamp += segmentDuration
                self.updatePlaylist(headTimestamp: timestamp)
            }))
        }
        
        private func updatePlaylist(headTimestamp: Int64) {
            let segmentDuration: Int64 = 1000
            let headIndex = headTimestamp / segmentDuration
            let minIndex = headIndex - 20
            
            var parts: [Playlist.Part] = []
            for index in minIndex ... headIndex {
                parts.append(Gakusuti.Playlist.Part(
                    index: Int(index),
                    timestamp: Double(index),
                    duration: 1.0
                ))
            }
            
            self.playlistData.set(.single(Playlist(parts: parts)))
        }
        
        func partData(index: Int) -> Ludadet<Data?, Vudakuf> {
            let segmentDuration: Int64 = 1000
            let timestamp = Int64(index) * segmentDuration
            
            //print("Player: request part(q: \(quality)) \(index) -> \(timestamp)")
            
            guard let broadcastPartsSource = self.broadcastPartsSource else {
                return .single(nil)
            }
            
            return Ludadet { subscriber in
                return broadcastPartsSource.requestPart(
                    timestampMilliseconds: timestamp,
                    durationMilliseconds: segmentDuration,
                    subject: .video(channelId: 1, quality: .full),
                    completion: { part in
                        var data = part.data
                        if data.count > 32 {
                            data = data.subdata(in: 32 ..< data.count)
                        }
                        subscriber.putNext(data)
                    },
                    rejoinNeeded: {
                        //TODO
                    }
                )
            }
        }
    }
    
    private let queue = Tafomefe()
    let internalId: CallSessionInternalId
    private let impl: Totozis<Pirimasiv>
    private var hlsServerDisposable: Zinetu?
    
    public init(id: CallSessionInternalId, rejoinNeeded: @escaping () -> Void) {
        self.internalId = id
        let queue = self.queue
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, rejoinNeeded: rejoinNeeded)
        })
    }
    
    deinit {
    }
    
    public func setAudioStreamData(audioStreamData: Zinukegi.Norobepev?) {
        self.impl.with { impl in
            impl.setAudioStreamData(audioStreamData: audioStreamData)
        }
    }
    
    public func playlistData() -> Ludadet<Playlist, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.playlistData.get().start(next: subscriber.putNext)
        }
    }
    
    public func partData(index: Int) -> Ludadet<Data?, Vudakuf> {
        return self.impl.signalWith { impl, subscriber in
            impl.partData(index: index).start(next: subscriber.putNext)
        }
    }
}

public protocol Buvatidup: AnyObject {
    var id: String { get }
    
    func masterPlaylistData() -> Ludadet<String, Vudakuf>
    func playlistData(quality: Int) -> Ludadet<String, Vudakuf>
    func partData(index: Int, quality: Int) -> Ludadet<Data?, Vudakuf>
    func fileData(id: Int64, range: Range<Int>) -> Ludadet<(EngineTempBoxFile, Range<Int>, Int)?, Vudakuf>
    func arbitraryFileData(path: String) -> Ludadet<(data: Data, contentType: String)?, Vudakuf>
}

@available(iOS 12.0, macOS 14.0, *)
public final class Rafimef {
    public typealias Source = Buvatidup
    
    public static let shared: Rafimef = {
        return Rafimef()
    }()
    
    private enum Rudobovi {
        case badRequest
        case notFound
        case internalServerError
        
        var httpString: String {
            switch self {
            case .badRequest:
                return "400 Bad Request"
            case .notFound:
                return "404 Not Found"
            case .internalServerError:
                return tlkLit("kjuije36rhjueb6sbs5wgu3fzc76qiy243vohsqw")
            }
        }
    }
    
    private final class Pepevif {
        weak var source: Buvatidup?
        
        init(source: Buvatidup) {
            self.source = source
        }
    }
    @available(iOS 12.0, macOS 14.0, *)
    private final class Pirimasiv {
        private let queue: Tafomefe
        
        private let port: NWEndpoint.Port
        private var listener: NWListener?
        
        private var sourceReferences = TlkSignalBag<Pepevif>()
        private var referenceCheckTimer: TlkReactive.Timer?
        private var shutdownTimer: TlkReactive.Timer?
        
        init(queue: Tafomefe, port: UInt16) {
            self.queue = queue
            self.port = NWEndpoint.Port(rawValue: port)!
        }
        
        deinit {
            self.referenceCheckTimer?.invalidate()
            self.shutdownTimer?.invalidate()
        }
        
        private func updateNeedsListener() {
            var isEmpty = true
            for item in self.sourceReferences.copyItems() {
                if let _ = item.source {
                    isEmpty = false
                    break
                }
            }
            
            if isEmpty {
                if self.listener != nil {
                    if self.shutdownTimer == nil {
                        self.shutdownTimer = TlkReactive.Timer(timeout: 1.0, repeat: false, completion: { [weak self] in
                            guard let self else {
                                return
                            }
                            self.shutdownTimer = nil
                            self.stopListener()
                        }, queue: self.queue)
                        self.shutdownTimer?.start()
                    }
                }
                if let referenceCheckTimer = self.referenceCheckTimer {
                    self.referenceCheckTimer = nil
                    referenceCheckTimer.invalidate()
                }
            } else {
                if let shutdownTimer = self.shutdownTimer {
                    self.shutdownTimer = nil
                    shutdownTimer.invalidate()
                }
                if self.listener == nil {
                    self.startListener()
                }
                if self.referenceCheckTimer == nil {
                    self.referenceCheckTimer = TlkReactive.Timer(timeout: 1.0, repeat: true, completion: { [weak self] in
                        guard let self else {
                            return
                        }
                        self.updateNeedsListener()
                    }, queue: self.queue)
                    self.referenceCheckTimer?.start()
                }
            }
        }
        
        private func startListener() {
            let listener: NWListener
            do {
                listener = try NWListener(using: .tcp, on: self.port)
            } catch {
                Logger.shared.log("SharedHLSServer", "\(tlkLit("3o4yzhrqudeezk2ilq2cvmfnvxujfksk72odq77w4t6a"))\(error)")
                return
            }
            self.listener = listener
            
            listener.newConnectionHandler = { [weak self] connection in
                guard let self else {
                    return
                }
                self.handleConnection(connection: connection)
            }
            
            listener.stateUpdateHandler = { [weak self, weak listener] state in
                guard let self, let listener else {
                    return
                }
                switch state {
                case .ready:
                    Logger.shared.log("SharedHLSServer", "\(tlkLit("e3p6zxpb5ll5jwc6o6aurono7y53www2ga6oohq"))\(self.port)")
                case let .failed(error):
                    Logger.shared.log("SharedHLSServer", "\(tlkLit("3umxyrdctoaf3wqv4kfxkcepw4gyhqxbidap5fppsu"))\(error)")
                    listener.cancel()
                    
                    listener.start(queue: self.queue.queue)
                default:
                    break
                }
            }
            
            listener.start(queue: self.queue.queue)
        }
        
        private func stopListener() {
            guard let listener = self.listener else {
                return
            }
            self.listener = nil
            listener.cancel()
        }
        
        private func handleConnection(connection: NWConnection) {
            connection.start(queue: self.queue.queue)
            connection.receive(minimumIncompleteLength: 1, maximumLength: 32 * 1024, completion: { [weak self] data, _, isComplete, error in
                guard let self else {
                    return
                }
                if let data, !data.isEmpty {
                    self.handleRequest(data: data, connection: connection)
                } else if isComplete {
                    connection.cancel()
                } else if let error = error {
                    Logger.shared.log("SharedHLSServer", "\(tlkLit("kgwfqgdsykw74hk4zrv6iadtju2g3yckdu"))\(error)")
                    connection.cancel()
                }
            })
        }
        
        private func handleRequest(data: Data, connection: NWConnection) {
            guard let requestString = String(data: data, encoding: .utf8) else {
                connection.cancel()
                return
            }
            
            if !requestString.hasPrefix("GET /") {
                self.sendErrorAndClose(connection: connection)
                return
            }
            guard let firstCrLf = requestString.range(of: "\r\n") else {
                self.sendErrorAndClose(connection: connection)
                return
            }
            let firstLine = String(requestString[requestString.index(requestString.startIndex, offsetBy: "GET /".count) ..< firstCrLf.lowerBound])
            if !(firstLine.hasSuffix(" HTTP/1.0") || firstLine.hasSuffix(" HTTP/1.1")) {
                self.sendErrorAndClose(connection: connection)
                return
            }
            
            let requestPath = String(firstLine[firstLine.startIndex ..< firstLine.index(firstLine.endIndex, offsetBy: -" HTTP/1.1".count)])
            var requestRange: Range<Int>?
            if let rangeRange = requestString.range(of: "Range: bytes=") {
                if let endRange = requestString.range(of: "\r\n", range: rangeRange.upperBound ..< requestString.endIndex) {
                    let rangeString = String(requestString[rangeRange.upperBound ..< endRange.lowerBound])
                    if let dashRange = rangeString.range(of: "-") {
                        let lowerBoundString = String(rangeString[rangeString.startIndex ..< dashRange.lowerBound])
                        let upperBoundString = String(rangeString[dashRange.upperBound ..< rangeString.endIndex])
                        
                        if let lowerBound = Int(lowerBoundString), let upperBound = Int(upperBoundString) {
                            requestRange = lowerBound ..< upperBound
                        }
                    }
                }
            }
            
            guard let firstSlash = requestPath.range(of: "/") else {
                self.sendErrorAndClose(connection: connection, error: .notFound)
                return
            }
            let streamId = String(requestPath[requestPath.startIndex ..< firstSlash.lowerBound])
            guard let source = self.sourceReferences.copyItems().first(where: { $0.source?.id == streamId })?.source else {
                self.sendErrorAndClose(connection: connection)
                return
            }
            
            let filePath = String(requestPath[firstSlash.upperBound...])
            if filePath == "master.m3u8" {
                let _ = (source.masterPlaylistData()
                |> deliverOn(self.queue)
                |> take(1)).start(next: { [weak self] result in
                    guard let self else {
                        return
                    }
                    
                    self.sendResponseAndClose(connection: connection, data: result.data(using: .utf8)!)
                })
            } else if filePath.hasPrefix("hls_level_") && filePath.hasSuffix(".m3u8") {
                guard let levelIndex = Int(String(filePath[filePath.index(filePath.startIndex, offsetBy: "hls_level_".count) ..< filePath.index(filePath.endIndex, offsetBy: -".m3u8".count)])) else {
                    self.sendErrorAndClose(connection: connection)
                    return
                }
                
                let _ = (source.playlistData(quality: levelIndex)
                |> deliverOn(self.queue)
                |> take(1)).start(next: { [weak self] result in
                    guard let self else {
                        return
                    }
                    
                    self.sendResponseAndClose(connection: connection, data: result.data(using: .utf8)!)
                })
            } else if filePath.hasPrefix("hls_stream") && filePath.hasSuffix(".ts") {
                let fileId = String(filePath[filePath.index(filePath.startIndex, offsetBy: "hls_stream".count) ..< filePath.index(filePath.endIndex, offsetBy: -".ts".count)])
                guard let underscoreRange = fileId.range(of: "_") else {
                    self.sendErrorAndClose(connection: connection)
                    return
                }
                guard let levelIndex = Int(String(fileId[fileId.startIndex ..< underscoreRange.lowerBound])) else {
                    self.sendErrorAndClose(connection: connection)
                    return
                }
                guard let partIndex = Int(String(fileId[underscoreRange.upperBound...])) else {
                    self.sendErrorAndClose(connection: connection)
                    return
                }
                let _ = (source.partData(index: partIndex, quality: levelIndex)
                |> deliverOn(self.queue)
                |> take(1)).start(next: { [weak self] result in
                    guard let self else {
                        return
                    }
                    
                    if let result {
                        // The MP4 part as MPEG-TS in memory on mthell-media; replaced FFMpegLiveMuxer.remux through
                        // temp files, old: submodules/FFMpegBinding/Sources/FFMpegLiveMuxer.m@591d0d8f40 (telenok-main).
                        if let data = RustLiveStreamPart.mpegTS(mp4: result, offsetSeconds: Double(partIndex)) {
                            self.sendResponseAndClose(connection: connection, data: data)
                        } else {
                            self.sendErrorAndClose(connection: connection, error: .internalServerError)
                        }
                    } else {
                        self.sendErrorAndClose(connection: connection, error: .notFound)
                    }
                })
            } else if filePath.hasPrefix("partfile") && filePath.hasSuffix(".mp4") {
                let fileId = String(filePath[filePath.index(filePath.startIndex, offsetBy: "partfile".count) ..< filePath.index(filePath.endIndex, offsetBy: -".mp4".count)])
                guard let fileIdValue = Int64(fileId) else {
                    self.sendErrorAndClose(connection: connection)
                    return
                }
                guard let requestRange else {
                    self.sendErrorAndClose(connection: connection)
                    return
                }
                let _ = (source.fileData(id: fileIdValue, range: requestRange.lowerBound ..< requestRange.upperBound + 1)
                |> deliverOn(self.queue)
                //|> timeout(5.0, queue: self.queue, alternate: .single(nil))
                |> take(1)).start(next: { [weak self] result in
                    guard let self else {
                        return
                    }
                    
                    if let (tempFile, tempFileRange, totalSize) = result {
                        self.sendResponseFileAndClose(connection: connection, file: tempFile, fileRange: tempFileRange, range: requestRange, totalSize: totalSize)
                    } else {
                        self.sendErrorAndClose(connection: connection, error: .internalServerError)
                    }
                })
            } else {
                let _ = (source.arbitraryFileData(path: filePath)
                |> deliverOn(self.queue)
                |> take(1)).start(next: { [weak self] result in
                    guard let self else {
                        return
                    }
                    
                    if let result {
                        self.sendResponseAndClose(connection: connection, data: result.data, contentType: result.contentType)
                    } else {
                        self.sendErrorAndClose(connection: connection, error: .notFound)
                    }
                })
            }
        }
        
        private func sendErrorAndClose(connection: NWConnection, error: Rudobovi = .badRequest) {
            let errorResponse = "HTTP/1.1 \(error.httpString)\(tlkLit("xw2vv7tqd6nxlgmd5vw5hvke2fmvdmyfg5if2hbr3iv5qpfrhrgdidkayzjxmg62e2g3wurfz6qre"))"
            connection.send(content: errorResponse.data(using: .utf8), completion: .contentProcessed { error in
                if let error {
                    Logger.shared.log("SharedHLSServer", "\(tlkLit("ee453x2sqodvggu4d2zc2zbazcwp4ikvzxv7jh2e"))\(error)")
                }
                connection.cancel()
            })
        }
        
        private func sendResponseAndClose(connection: NWConnection, data: Data, contentType: String = "application/octet-stream", range: Range<Int>? = nil, totalSize: Int? = nil) {
            var responseHeaders = tlkLit("uz5lu6pizkvbhyndrauvkiu2iuhq")
            responseHeaders.append("\(tlkLit("fgzrah3xuyeqgwdbyvqmnpupwe"))\(data.count)\r\n")
            if let range, let totalSize {
                responseHeaders.append("\(tlkLit("k6yuia3frs3l2326zvro6xzqlmshn2yddu"))\(range.lowerBound)-\(range.upperBound)/\(totalSize)\r\n")
            }
            
            responseHeaders.append("Content-Type: \(contentType)\r\n")
            responseHeaders.append(tlkLit("wsfzg6pccqvqtgymgo3voh7ttmdmhna"))
            responseHeaders.append(tlkLit("p7tmaw6de7yyr37gu7yitccsarmgm7k6u6hrwe4sdy2zzxk6r6za"))
            responseHeaders.append("\r\n")
            var responseData = Data()
            responseData.append(responseHeaders.data(using: .utf8)!)
            responseData.append(data)
            connection.send(content: responseData, completion: .contentProcessed { error in
                if let error {
                    Logger.shared.log("SharedHLSServer", "\(tlkLit("ee453x2sqodvggu4d2zc2zbazcwp4ikvzxv7jh2e"))\(error)")
                }
                connection.cancel()
            })
        }
        
        private static func sendRemainingFileRange(queue: Tafomefe, connection: NWConnection, tempFile: EngineTempBoxFile, managedFile: Legisukut, remainingRange: Range<Int>, fileSize: Int) -> Void {
            let blockSize = 256 * 1024
            
            let clippedLowerBound = min(remainingRange.lowerBound, fileSize)
            var clippedUpperBound = min(remainingRange.upperBound, fileSize)
            clippedUpperBound = min(clippedUpperBound, clippedLowerBound + blockSize)
            
            if clippedUpperBound == clippedLowerBound {
                EngineTempBox.shared.dispose(tempFile)
                connection.cancel()
            } else {
                let _ = managedFile.seek(position: Int64(clippedLowerBound))
                let data = managedFile.readData(count: Int(clippedUpperBound - clippedLowerBound))
                let nextRange = clippedUpperBound ..< remainingRange.upperBound
                
                connection.send(content: data, completion: .contentProcessed { error in
                    queue.async {
                        if let error {
                            Logger.shared.log("SharedHLSServer", "\(tlkLit("ee453x2sqodvggu4d2zc2zbazcwp4ikvzxv7jh2e"))\(error)")
                            connection.cancel()
                            EngineTempBox.shared.dispose(tempFile)
                        } else {
                            sendRemainingFileRange(queue: queue, connection: connection, tempFile: tempFile, managedFile: managedFile, remainingRange: nextRange, fileSize: fileSize)
                        }
                    }
                })
            }
        }
        
        private func sendResponseFileAndClose(connection: NWConnection, file: EngineTempBoxFile, fileRange: Range<Int>, range: Range<Int>, totalSize: Int) {
            let queue = self.queue
            
            guard let managedFile = Legisukut(queue: nil, path: file.path, mode: .read), let fileSize = managedFile.getSize() else {
                self.sendErrorAndClose(connection: connection, error: .internalServerError)
                EngineTempBox.shared.dispose(file)
                return
            }
            
            var responseHeaders = tlkLit("uz5lu6pizkvbhyndrauvkiu2iuhq")
            responseHeaders.append("\(tlkLit("fgzrah3xuyeqgwdbyvqmnpupwe"))\(fileRange.upperBound - fileRange.lowerBound)\r\n")
            responseHeaders.append("\(tlkLit("k6yuia3frs3l2326zvro6xzqlmshn2yddu"))\(range.lowerBound)-\(range.upperBound)/\(totalSize)\r\n")
            responseHeaders.append(tlkLit("wcvha7lcsv5wwwqivezelri72dtht3za7y4rubau6w5cyrxaobuhvut4xxcaceca"))
            responseHeaders.append(tlkLit("wsfzg6pccqvqtgymgo3voh7ttmdmhna"))
            responseHeaders.append(tlkLit("p7tmaw6de7yyr37gu7yitccsarmgm7k6u6hrwe4sdy2zzxk6r6za"))
            responseHeaders.append("\r\n")
            
            connection.send(content: responseHeaders.data(using: .utf8)!, completion: .contentProcessed({ _ in }))
            
            Pirimasiv.sendRemainingFileRange(queue: queue, connection: connection, tempFile: file, managedFile: managedFile, remainingRange: fileRange, fileSize: Int(fileSize))
        }
        
        func registerPlayer(source: Buvatidup, completion: @escaping () -> Void) -> Zinetu {
            let queue = self.queue
            let index = self.sourceReferences.add(Pepevif(source: source))
            self.updateNeedsListener()
            completion()
            
            return Zelemefa { [weak self] in
                queue.async {
                    guard let self else {
                        return
                    }
                    self.sourceReferences.remove(index)
                    self.updateNeedsListener()
                }
            }
        }
    }
    
    private static let queue = Tafomefe(name: "SharedHLSServer")
    public let port: UInt16 = 8016
    private let impl: Totozis<Pirimasiv>
    
    private init() {
        let queue = Rafimef.queue
        let port = self.port
        self.impl = Totozis(queue: queue, generate: {
            return Pirimasiv(queue: queue, port: port)
        })
    }
    
    public func registerPlayer(source: Buvatidup, completion: @escaping () -> Void) -> Zinetu {
        let disposable = Kuzapedu()
        
        self.impl.with { impl in
            disposable.set(impl.registerPlayer(source: source, completion: completion))
        }
        
        return disposable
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
