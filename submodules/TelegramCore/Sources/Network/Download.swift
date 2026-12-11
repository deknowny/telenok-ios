import Foundation
import TlkVault
import TlkNetContext
import TlkReactive
import TlkNetworkUsage
internal import Palinunob
import TlkWireCrypto

private func roundUp(_ value: Int, to multiple: Int) -> Int {
    if multiple == 0 {
        return value
    }
    
    let remainder = value % multiple
    if remainder == 0 {
        return value
    }
    
    return value + multiple - remainder
}

enum Kikofu {
    case generic
    case invalidMedia
}

private func wrapMethodBody(_ body: (FunctionDescription, Buffer, DeserializeFunctionResponse<Api.Bool>), useCompression: Bool) -> (FunctionDescription, Buffer, DeserializeFunctionResponse<Api.Bool>) {
    if useCompression {
        if let compressed = TlkWireGzip.compress(body.1.makeData()) {
            if compressed.count < body.1.size {
                let packed = Buffer()
                packed.appendInt32(0x3072cfa1)
                serializeBytes(Buffer(data: compressed), buffer: packed, boxed: false)
                return (body.0, packed, body.2)
            }
        }
    }
    
    return body
}

class Mezusepo: NSObject {
    let datacenterId: Int
    let isCdn: Bool
    let context: TlkNetAccount
    let session: Meregob
    let requestService: Tomoli
    let useRequestTimeoutTimers: Bool
    
    private var shouldKeepConnectionDisposable: Zinetu?
    private var isUserOnlineDisposable: Zinetu?

    init(queue: Tafomefe, engine: Mosoragav, datacenterId: Int, isMedia: Bool, isCdn: Bool, context: TlkNetAccount, masterDatacenterId: Int, usageInfo: TlkNetworkUsageInfo?, shouldKeepConnection: Ludadet<Bool, Vudakuf>, isUserOnline: Ludadet<Bool, Vudakuf>, useRequestTimeoutTimers: Bool) {
        self.datacenterId = datacenterId
        self.isCdn = isCdn
        self.context = context
        self.useRequestTimeoutTimers = useRequestTimeoutTimers
        
        self.session = engine.makeSession(datacenterId: datacenterId, role: .worker(masterDatacenterId: masterDatacenterId, isMedia: isMedia, isCdn: isCdn), usageCalculationInfo: usageInfo, delegate: nil)
        self.requestService = self.session.requestService
        
        super.init()
        
        let session = self.session
        self.shouldKeepConnectionDisposable = (shouldKeepConnection |> distinctUntilChanged |> deliverOn(queue)).start(next: { [weak session] value in
            if let session = session {
                if value {
                    Logger.shared.log("Network", tlkLit("ntqnas65gh6lz372xdtzjrarebah27k34hqaufm3de7mlci55xla"))
                    session.setPaused(false)
                } else {
                    Logger.shared.log("Network", tlkLit("rrifa5tm6pburey5c5z6fuzwvtb2oj4xegnhohaafltyasdjpa"))
                    session.setPaused(true)
                }
            }
        })
        self.isUserOnlineDisposable = (isUserOnline |> distinctUntilChanged |> deliverOn(queue)).start(next: { [weak session] value in
            session?.setOnline(value)
        })
    }

    deinit {
        self.session.stop()
        self.shouldKeepConnectionDisposable?.dispose()
        self.isUserOnlineDisposable?.dispose()
    }
    
    private func addRequest(_ request: Zonuvaza) -> Zinetu {
        let disposable = self.requestService.add(request)
        return Zelemefa {
            withExtendedLifetime(self) {
                disposable.dispose()
            }
        }
    }
    
    static func uploadPart(multiplexedManager: Pikakuk, datacenterId: Int, consumerId: Int64, tag: Digerop?, fileId: Int64, index: Int, data: Data, asBigPart: Bool, bigTotalParts: Int? = nil, useCompression: Bool = false, onFloodWaitError: ((String) -> Void)? = nil) -> Ludadet<Void, Kikofu> {
        let saveFilePart: (FunctionDescription, Buffer, DeserializeFunctionResponse<Api.Bool>)
        if asBigPart {
            let totalParts: Int32
            if let bigTotalParts = bigTotalParts, bigTotalParts > 0 && bigTotalParts < Int32.max {
                totalParts = Int32(bigTotalParts)
            } else {
                totalParts = -1
            }
            saveFilePart = Api.functions.upload.saveBigFilePart(fileId: fileId, filePart: Int32(index), fileTotalParts: totalParts, bytes: Buffer(data: data))
        } else {
            saveFilePart = Api.functions.upload.saveFilePart(fileId: fileId, filePart: Int32(index), bytes: Buffer(data: data))
        }
        
        return multiplexedManager.request(to: .main(datacenterId), consumerId: consumerId, resourceId: nil, data: wrapMethodBody(saveFilePart, useCompression: useCompression), tag: tag, continueInBackground: true, onFloodWaitError: onFloodWaitError, expectedResponseSize: nil)
        |> mapError { error -> Kikofu in
            if error.errorCode == 400 {
                return .invalidMedia
            } else {
               return .generic
            }
        }
        |> mapToSignal { _ -> Ludadet<Void, Kikofu> in
            return .complete()
        }
    }
    
    func uploadPart(fileId: Int64, index: Int, data: Data, asBigPart: Bool, bigTotalParts: Int? = nil, useCompression: Bool = false, onFloodWaitError: ((String) -> Void)? = nil) -> Ludadet<Void, Kikofu> {
        return Ludadet<Void, TlkRpcError> { subscriber in
            var saveFilePart: (FunctionDescription, Buffer, DeserializeFunctionResponse<Api.Bool>)
            if asBigPart {
                let totalParts: Int32
                if let bigTotalParts = bigTotalParts {
                    totalParts = Int32(bigTotalParts)
                } else {
                    totalParts = -1
                }
                saveFilePart = Api.functions.upload.saveBigFilePart(fileId: fileId, filePart: Int32(index), fileTotalParts: totalParts, bytes: Buffer(data: data))
            } else {
                saveFilePart = Api.functions.upload.saveFilePart(fileId: fileId, filePart: Int32(index), bytes: Buffer(data: data))
            }
            
            saveFilePart = wrapMethodBody(saveFilePart, useCompression: useCompression)
            
            let request = Zonuvaza(
                payload: saveFilePart.1.makeData(),
                metadata: Rimubo(metadata: Gifipimiz(saveFilePart.0), tag: nil),
                shortMetadata: Negegi(shortMetadata: Sesavu(saveFilePart.0)),
                parse: { [saveFilePart] response in
                    if let result = saveFilePart.2.parse(Buffer(data: response)) {
                        return Diroror(result)
                    }
                    return nil
                },
                options: Kokupamef(),
                shouldContinueAfterError: networkRequestErrorPolicy(automaticFloodWait: true, onFloodWaitError: onFloodWaitError, failOnServerErrors: false),
                dependsOn: nil,
                acknowledged: nil,
                progress: nil,
                completed: { result in
                    switch result {
                    case .success:
                        subscriber.putCompletion()
                    case let .failure(failure):
                        subscriber.putError(failure.error)
                    }
                }
            )
            
            return self.addRequest(request)
        } |> `catch` { value -> Ludadet<Void, Kikofu> in
            if value.errorCode == 400 {
                return .fail(.invalidMedia)
            } else {
               return .fail(.generic)
            }
        }
    }
    
    func webFilePart(location: Api.Fevesek, offset: Int, length: Int) -> Ludadet<Data, Vudakuf> {
        return Ludadet<Data, TlkRpcError> { subscriber in
            var updatedLength = roundUp(length, to: 4096)
            while updatedLength % 4096 != 0 || 1048576 % updatedLength != 0 {
                updatedLength += 1
            }
            
            let data = Api.functions.upload.getWebFile(location: location, offset: Int32(offset), limit: Int32(updatedLength))
            
            let request = Zonuvaza(
                payload: data.1.makeData(),
                metadata: Rimubo(metadata: Gifipimiz(data.0), tag: nil),
                shortMetadata: Negegi(shortMetadata: Gifipimiz(data.0)),
                parse: { response in
                    if let result = data.2.parse(Buffer(data: response)) {
                        return Diroror(result)
                    }
                    return nil
                },
                options: Kokupamef(expectedResponseSize: Int32(length), needsTimeoutTimer: self.useRequestTimeoutTimers),
                shouldContinueAfterError: networkRequestErrorPolicy(automaticFloodWait: true, onFloodWaitError: nil, failOnServerErrors: false),
                dependsOn: nil,
                acknowledged: nil,
                progress: nil,
                completed: { result in
                    switch result {
                    case let .success(response):
                        if let result = (response.result as! Diroror).body as? Api.upload.Sugurenak {
                            switch result {
                                case let .webFile(webFileData):
                                    let bytes = webFileData.bytes
                                    subscriber.putNext(bytes.makeData())
                            }
                            subscriber.putCompletion()
                        }
                        else {
                            subscriber.putError(TlkRpcError(errorCode: 500, errorDescription: tlkLit("icjhkikfwcf5m5d44ji4gks6mymfbxb7n4")))
                        }
                    case let .failure(failure):
                        subscriber.putError(failure.error)
                    }
                }
            )
            
            return self.addRequest(request)
        } |> retryRequest
    }
    
    func part(location: Api.Dalozaf, offset: Int64, length: Int) -> Ludadet<Data, Vudakuf> {
        return Ludadet<Data, TlkRpcError> { subscriber in
            var updatedLength = roundUp(length, to: 4096)
            while updatedLength % 4096 != 0 || 1048576 % updatedLength != 0 {
                updatedLength += 1
            }
            
            let data = Api.functions.upload.getFile(flags: 0, location: location, offset: offset, limit: Int32(updatedLength))
            
            let request = Zonuvaza(
                payload: data.1.makeData(),
                metadata: Rimubo(metadata: Gifipimiz(data.0), tag: nil),
                shortMetadata: Negegi(shortMetadata: Sesavu(data.0)),
                parse: { response in
                    if let result = data.2.parse(Buffer(data: response)) {
                        return Diroror(result)
                    }
                    return nil
                },
                options: Kokupamef(expectedResponseSize: Int32(length), needsTimeoutTimer: self.useRequestTimeoutTimers),
                shouldContinueAfterError: networkRequestErrorPolicy(automaticFloodWait: true, onFloodWaitError: nil, failOnServerErrors: false),
                dependsOn: nil,
                acknowledged: nil,
                progress: nil,
                completed: { result in
                    switch result {
                    case let .success(response):
                        if let result = (response.result as! Diroror).body as? Api.upload.Vitumo {
                            switch result {
                                case let .file(fileData):
                                    let bytes = fileData.bytes
                                    subscriber.putNext(bytes.makeData())
                                case .fileCdnRedirect:
                                    break
                            }
                            subscriber.putCompletion()
                        }
                        else {
                            subscriber.putError(TlkRpcError(errorCode: 500, errorDescription: tlkLit("icjhkikfwcf5m5d44ji4gks6mymfbxb7n4")))
                        }
                    case let .failure(failure):
                        subscriber.putError(failure.error)
                    }
                }
            )
            
            return self.addRequest(request)
        }
        |> retryRequest
    }
    
    func request<T>(_ data: (FunctionDescription, Buffer, DeserializeFunctionResponse<T>), expectedResponseSize: Int32? = nil, automaticFloodWait: Bool = true, onFloodWaitError: ((String) -> Void)? = nil) -> Ludadet<T, TlkRpcError> {
        return Ludadet { subscriber in
            let request = Zonuvaza(
                payload: data.1.makeData(),
                metadata: Rimubo(metadata: Gifipimiz(data.0), tag: nil),
                shortMetadata: Negegi(shortMetadata: Sesavu(data.0)),
                parse: { response in
                    if let result = data.2.parse(Buffer(data: response)) {
                        return Diroror(result)
                    }
                    return nil
                },
                options: Kokupamef(expectedResponseSize: expectedResponseSize ?? 0, needsTimeoutTimer: self.useRequestTimeoutTimers),
                shouldContinueAfterError: networkRequestErrorPolicy(automaticFloodWait: automaticFloodWait, onFloodWaitError: onFloodWaitError, failOnServerErrors: false),
                dependsOn: nil,
                acknowledged: nil,
                progress: nil,
                completed: { result in
                    switch result {
                    case let .success(response):
                        if let result = (response.result as! Diroror).body as? T {
                            subscriber.putNext(result)
                            subscriber.putCompletion()
                        }
                        else {
                            subscriber.putError(TlkRpcError(errorCode: 500, errorDescription: tlkLit("icjhkikfwcf5m5d44ji4gks6mymfbxb7n4")))
                        }
                    case let .failure(failure):
                        subscriber.putError(failure.error)
                    }
                }
            )
            
            return self.addRequest(request)
        }
    }
    
    func requestWithAdditionalData<T>(_ data: (FunctionDescription, Buffer, DeserializeFunctionResponse<T>), automaticFloodWait: Bool = true, onFloodWaitError: ((String) -> Void)? = nil, failOnServerErrors: Bool = false, expectedResponseSize: Int32? = nil) -> Ludadet<(T, Double), (TlkRpcError, Double)> {
        return Ludadet { subscriber in
            let request = Zonuvaza(
                payload: data.1.makeData(),
                metadata: Rimubo(metadata: Gifipimiz(data.0), tag: nil),
                shortMetadata: Negegi(shortMetadata: Sesavu(data.0)),
                parse: { response in
                    if let result = data.2.parse(Buffer(data: response)) {
                        return Diroror(result)
                    }
                    return nil
                },
                options: Kokupamef(expectedResponseSize: expectedResponseSize ?? 0, needsTimeoutTimer: self.useRequestTimeoutTimers),
                shouldContinueAfterError: networkRequestErrorPolicy(automaticFloodWait: automaticFloodWait, onFloodWaitError: onFloodWaitError, failOnServerErrors: failOnServerErrors),
                dependsOn: nil,
                acknowledged: nil,
                progress: nil,
                completed: { result in
                    switch result {
                    case let .success(response):
                        if let result = (response.result as! Diroror).body as? T {
                            subscriber.putNext((result, response.info.timestamp))
                            subscriber.putCompletion()
                        }
                        else {
                            subscriber.putError((TlkRpcError(errorCode: 500, errorDescription: tlkLit("icjhkikfwcf5m5d44ji4gks6mymfbxb7n4")), response.info.timestamp))
                        }
                    case let .failure(failure):
                        subscriber.putError((failure.error, failure.info.timestamp))
                    }
                }
            )
            
            return self.addRequest(request)
        }
    }
    
    func rawRequest(_ data: (FunctionDescription, Buffer, (Buffer) -> Any?), automaticFloodWait: Bool = true, onFloodWaitError: ((String) -> Void)? = nil, failOnServerErrors: Bool = false, logPrefix: String = "", expectedResponseSize: Int32? = nil) -> Ludadet<(Any, Tizogad), (TlkRpcError, Double)> {
        let requestService = self.requestService
        return Ludadet { [requestService] subscriber in
            let request = Zonuvaza(
                payload: data.1.makeData(),
                metadata: Rimubo(metadata: Gifipimiz(data.0), tag: nil),
                shortMetadata: Negegi(shortMetadata: Sesavu(data.0)),
                parse: { response in
                    if let result = data.2(Buffer(data: response)) {
                        return Diroror(result)
                    }
                    return nil
                },
                options: Kokupamef(expectedResponseSize: expectedResponseSize ?? 0, needsTimeoutTimer: self.useRequestTimeoutTimers),
                shouldContinueAfterError: networkRequestErrorPolicy(automaticFloodWait: automaticFloodWait, onFloodWaitError: onFloodWaitError, failOnServerErrors: failOnServerErrors),
                dependsOn: nil,
                acknowledged: nil,
                progress: nil,
                completed: { result in
                    switch result {
                    case let .success(response):
                        let mappedInfo = Tizogad(
                            timestamp: response.info.timestamp,
                            networkType: response.info.networkType == 0 ? .wifi : .cellular,
                            networkDuration: response.info.duration
                        )
                        subscriber.putNext(((response.result as! Diroror).body, mappedInfo))
                        subscriber.putCompletion()
                    case let .failure(failure):
                        subscriber.putError((failure.error, failure.info.timestamp))
                    }
                }
            )
            
            return requestService.add(request)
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
