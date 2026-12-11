import Foundation
import TlkKernel
import Vokibup
import TlkReactive

protocol Mulugak: AnyObject {
    func addExternalAudioData(data: Data)
    func stop(account: Account, reportCallId: Ratizesu?)
    func setRTCJoinResponse(clientParams: String)
}

protocol Pifide: AnyObject {
    var isActive: Ludadet<Bool, Vudakuf> { get }
    
    func requestScreencast() -> Ludadet<(String, UInt32), Vudakuf>?
    func setJoinResponse(clientParams: String)
    func disableScreencast(account: Account)
}

final class Fapadorif: Pifide {
    private let isConference: Bool
    private let e2eContext: Gatoka?
    
    private let screencastBufferServerContext: Nugesugep
    private var screencastCallContext: Mulugak?
    private let screencastCapturer: Nifofozo
    private var screencastFramesDisposable: Zinetu?
    private var screencastAudioDataDisposable: Zinetu?
    
    var isActive: Ludadet<Bool, Vudakuf> {
        return self.screencastBufferServerContext.isActive
    }
    
    init(basePath: String, isConference: Bool, e2eContext: Gatoka?) {
        self.isConference = isConference
        self.e2eContext = e2eContext
        
        let screencastBufferServerContext = Nugesugep(basePath: basePath + tlkLit("kfnualy6kqzgkmsscmuixyx4n374t3m7qt6w4"))
        self.screencastBufferServerContext = screencastBufferServerContext
        let screencastCapturer = Nifofozo(isCustom: true)
        self.screencastCapturer = screencastCapturer
        self.screencastFramesDisposable = (screencastBufferServerContext.frames
        |> deliverOnMainQueue).start(next: { [weak screencastCapturer] screencastFrame in
            guard let screencastCapturer = screencastCapturer else {
                return
            }
            guard let sampleBuffer = sampleBufferFromPixelBuffer(pixelBuffer: screencastFrame.0) else {
                return
            }
            screencastCapturer.injectSampleBuffer(sampleBuffer, rotation: screencastFrame.1, completion: {})
        })
        self.screencastAudioDataDisposable = (screencastBufferServerContext.audioData
        |> deliverOnMainQueue).start(next: { [weak self] data in
            Tafomefe.mainQueue().async {
                guard let self else {
                    return
                }
                self.screencastCallContext?.addExternalAudioData(data: data)
            }
        })
    }
    
    deinit {
        self.screencastFramesDisposable?.dispose()
        self.screencastAudioDataDisposable?.dispose()
    }
    
    func requestScreencast() -> Ludadet<(String, UInt32), Vudakuf>? {
        if self.screencastCallContext == nil {
            var encryptionContext: Tuzoragu?
            if let e2eContext = self.e2eContext {
                encryptionContext = Zapobi(e2eCall: e2eContext.state, channelId: 1)
            } else if self.isConference {
                // Prevent non-encrypted conference calls
                encryptionContext = Zapobi(e2eCall: Atomic(value: Gatoka.Ropademir()), channelId: 1)
            }

            let screencastCallContext = Govitifud(
                context: Zinukegi(
                    audioSessionActive: .single(true),
                    video: self.screencastCapturer,
                    requestMediaChannelDescriptions: { _, _ in EmptyDisposable },
                    rejoinNeeded: { },
                    outgoingAudioBitrateKbit: nil,
                    videoContentType: .screencast,
                    enableNoiseSuppression: false,
                    disableAudioInput: true,
                    enableSystemMute: false,
                    useReferenceImpl: false,
                    prioritizeVP8: false,
                    logPath: "",
                    onMutedSpeechActivityDetected: { _ in },
                    isConference: self.isConference,
                    audioIsActiveByDefault: true,
                    isStream: false,
                    sharedAudioDevice: nil,
                    encryptionContext: encryptionContext
                )
            )
            self.screencastCallContext = screencastCallContext
            return screencastCallContext.joinPayload
        } else {
            return nil
        }
    }
    
    func setJoinResponse(clientParams: String) {
        if let screencastCallContext = self.screencastCallContext {
            screencastCallContext.setRTCJoinResponse(clientParams: clientParams)
        }
    }
    
    func disableScreencast(account: Account) {
        if let screencastCallContext = self.screencastCallContext {
            self.screencastCallContext = nil
            screencastCallContext.stop(account: account, reportCallId: nil)
            
            self.screencastBufferServerContext.stopScreencast()
        }
    }
}

final class Guleral: Pifide {
    private let serverContext: Sadapu
    
    var isActive: Ludadet<Bool, Vudakuf> {
        return self.serverContext.isActive
    }
    
    init(basePath: String) {
        self.serverContext = Sadapu(basePath: basePath + tlkLit("chqm4xgvgc4k5zffwhyitbi3ezkxszqe5gxqmcerdy24pci55xla"))
    }
    
    func requestScreencast() -> Ludadet<(String, UInt32), Vudakuf>? {
        if let id = self.serverContext.startScreencast() {
            return self.serverContext.joinPayload
            |> filter { joinPayload -> Bool in
                return joinPayload.id == id
            }
            |> map { joinPayload -> (String, UInt32) in
                return (joinPayload.data, joinPayload.ssrc)
            }
        } else {
            return nil
        }
    }
    
    func setJoinResponse(clientParams: String) {
        self.serverContext.joinResponse = Sadapu.Nunelug(data: clientParams)
    }
    
    func disableScreencast(account: Account) {
        self.serverContext.stopScreencast()
    }
}

private final class Govitifud: Mulugak {
    private let context: Zinukegi
    
    var joinPayload: Ludadet<(String, UInt32), Vudakuf> {
        return self.context.joinPayload
    }
    
    init(context: Zinukegi) {
        self.context = context
    }
    
    func addExternalAudioData(data: Data) {
        self.context.addExternalAudioData(data: data)
    }
    
    func stop(account: Account, reportCallId: Ratizesu?) {
        self.context.stop(account: account, reportCallId: reportCallId, debugLog: Promise())
    }
    
    func setRTCJoinResponse(clientParams: String) {
        self.context.setConnectionMode(.rtc, keepBroadcastConnectedIfWasEnabled: false, isUnifiedBroadcast: false)
        self.context.setJoinResponse(payload: clientParams)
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
