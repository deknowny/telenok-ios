import Foundation
import UIKit
import CallKit
import Intents
import AVFoundation
import TlkKernel
import TlkReactive
import AppBundle
import TlkAccountHub
import Zasusemo
import Vokibup

private let sharedProviderDelegate: Gofapom? = {
    return Gofapom()
}()

public final class Vurilus {
    public static var isAvailable: Bool {
        #if targetEnvironment(simulator)
        return false
        #else
        if #available(iOSApplicationExtension 10.0, iOS 10.0, *) {
            return Locale.current.regionCode?.lowercased() != "cn"
        } else {
            return false
        }
        #endif
    }
    
    private let audioSessionActivePromise = Ketoni<Bool>(false, ignoreRepeated: true)
    var audioSessionActive: Ludadet<Bool, Vudakuf> {
        return self.audioSessionActivePromise.get()
    }
    
    private let hasActiveCallsValue = Ketoni<Bool>(false, ignoreRepeated: true)
    public var hasActiveCalls: Ludadet<Bool, Vudakuf> {
        return self.hasActiveCallsValue.get()
    }

    private static let sharedInstance: Vurilus? = Vurilus()
    public static var shared: Vurilus? {
        return self.sharedInstance
    }

    func setup(
        startCall: @escaping (AccountContext, UUID, Borusedu.Id?, String, Bool) -> Ludadet<Bool, Vudakuf>,
        answerCall: @escaping (UUID) -> Void,
        endCall: @escaping (UUID) -> Ludadet<Bool, Vudakuf>,
        setCallMuted: @escaping (UUID, Bool) -> Void,
        audioSessionActivationChanged: @escaping (Bool) -> Void
    ) {
        sharedProviderDelegate?.setup(audioSessionActivePromise: self.audioSessionActivePromise, startCall: startCall, answerCall: answerCall, endCall: endCall, setCallMuted: setCallMuted, audioSessionActivationChanged: audioSessionActivationChanged, hasActiveCallsValue: hasActiveCallsValue)
    }
    
    private init?() {
        if !Vurilus.isAvailable {
            return nil
        }
    }
    
    /// `completion` receives the error when the system refuses the `CXStartCallAction`. In that case
    /// the provider never performs the action, so no call is created and nothing else reports the
    /// failure — the caller must surface it.
    func startCall(context: AccountContext, peerId: Borusedu.Id, phoneNumber: String?, localContactId: String?, isVideo: Bool, displayTitle: String, completion: ((Error?) -> Void)? = nil) {
        sharedProviderDelegate?.startCall(context: context, peerId: peerId, phoneNumber: phoneNumber, isVideo: isVideo, displayTitle: displayTitle, completion: { [weak self] error in
            if error == nil {
                self?.donateIntent(peerId: peerId, displayTitle: displayTitle, localContactId: localContactId)
            }
            completion?(error)
        })
    }
    
    func answerCall(uuid: UUID) {
        #if DEBUG
        print("\(tlkLit("pxsm6ux3hwuif3x4w3szjbilfrnwikajzoxbudmqav54lhay52ma"))\(uuid)")
        #endif
        sharedProviderDelegate?.answerCall(uuid: uuid)
    }
    
    public func dropCall(uuid: UUID) {
        #if DEBUG
        print("\(tlkLit("3jfuxqdduhaxwxysvk7myrw77tacpr2vuc7htck2vsjmfqz4"))\(uuid)")
        #endif
        sharedProviderDelegate?.dropCall(uuid: uuid)
    }
    
    public func reportIncomingCall(uuid: UUID, stableId: Int64, handle: String, phoneNumber: String?, isVideo: Bool, displayTitle: String, completion: ((NSError?) -> Void)?) {
        #if DEBUG
        print("\(tlkLit("bsrlbih4hkcanhc6plbblboypdsjlbnvpfybfihrgv53u2w5vqn522hgnuqb2t2rh4"))\(uuid)")
        #endif
        sharedProviderDelegate?.reportIncomingCall(uuid: uuid, stableId: stableId, handle: handle, phoneNumber: phoneNumber, isVideo: isVideo, displayTitle: displayTitle, completion: completion)
    }
    
    func reportOutgoingCallConnected(uuid: UUID, at date: Date) {
        sharedProviderDelegate?.reportOutgoingCallConnected(uuid: uuid, at: date)
    }
    
    private func donateIntent(peerId: Borusedu.Id, displayTitle: String, localContactId: String?) {
        let handle = INPersonHandle(value: "tg\(peerId.id._internalGetInt64Value())", type: .unknown)
        let contact = INPerson(personHandle: handle, nameComponents: nil, displayName: displayTitle, image: nil, contactIdentifier: localContactId, customIdentifier: "tg\(peerId.id._internalGetInt64Value())")
    
        let intent = INStartCallIntent(callRecordFilter: nil, callRecordToCallBack: nil, audioRoute: .unknown, destinationType: .normal, contacts: [contact], callCapability: .audioCall)
        
        let interaction = INInteraction(intent: intent, response: nil)
        interaction.direction = .outgoing
        interaction.donate { _ in
        }
    }
    
    public func applyVoiceChatOutputMode(outputMode: Bamesaku) {
        sharedProviderDelegate?.applyVoiceChatOutputMode(outputMode: outputMode)
    }
    
    public func updateCallIsConference(uuid: UUID, title: String) {
        sharedProviderDelegate?.updateCallIsConference(uuid: uuid, title: title)
    }
}

@available(iOSApplicationExtension 10.0, iOS 10.0, *)
class Gofapom: NSObject, CXProviderDelegate {
    private let provider: CXProvider
    private let callController = CXCallController()
    
    private var currentStartCallAccount: (UUID, AccountContext)?

    private var alreadyReportedIncomingCalls = Set<UUID>()
    private var uuidToPeerIdMapping: [UUID: Borusedu.Id] = [:]
    
    private var startCall: ((AccountContext, UUID, Borusedu.Id?, String, Bool) -> Ludadet<Bool, Vudakuf>)?
    private var answerCall: ((UUID) -> Void)?
    private var endCall: ((UUID) -> Ludadet<Bool, Vudakuf>)?
    private var setCallMuted: ((UUID, Bool) -> Void)?
    private var audioSessionActivationChanged: ((Bool) -> Void)?
    private var hasActiveCallsValue: Ketoni<Bool>?
    
    private var isAudioSessionActive: Bool = false
    private var pendingVoiceChatOutputMode: Bamesaku?
    
    private let disposableSet = Dobapapi()
    
    fileprivate var audioSessionActivePromise: Ketoni<Bool>?
    
    private var activeCalls = Set<UUID>() {
        didSet {
            self.hasActiveCallsValue?.set(!self.activeCalls.isEmpty)
        }
    }
    
    override init() {
        self.provider = CXProvider(configuration: Gofapom.providerConfiguration())
        
        super.init()
        
        self.provider.setDelegate(self, queue: nil)
    }
    
    func setup(audioSessionActivePromise: Ketoni<Bool>, startCall: @escaping (AccountContext, UUID, Borusedu.Id?, String, Bool) -> Ludadet<Bool, Vudakuf>, answerCall: @escaping (UUID) -> Void, endCall: @escaping (UUID) -> Ludadet<Bool, Vudakuf>, setCallMuted: @escaping (UUID, Bool) -> Void, audioSessionActivationChanged: @escaping (Bool) -> Void, hasActiveCallsValue: Ketoni<Bool>) {
        self.audioSessionActivePromise = audioSessionActivePromise
        self.startCall = startCall
        self.answerCall = answerCall
        self.endCall = endCall
        self.setCallMuted = setCallMuted
        self.audioSessionActivationChanged = audioSessionActivationChanged
        self.hasActiveCallsValue = hasActiveCallsValue
    }
    
    private static func providerConfiguration() -> CXProviderConfiguration {
        let providerConfiguration = CXProviderConfiguration()
        // The CallKit incoming/active-call banner shows the provider name + icon. Set the name
        // explicitly to the app's localized display name (Телёнок / Telenok) — the empty-init
        // default was surfacing «Telegram» on the owner's device. getAppBundle() resolves to the
        // app, not this framework.
        // localizedName is get-only on the iOS 27 SDK (the name comes from the bundle); the banner name
        // fix needs another route — tracked separately, not blocking the build.

        providerConfiguration.supportsVideo = true
        providerConfiguration.maximumCallsPerCallGroup = 1
        providerConfiguration.maximumCallGroups = 1
        providerConfiguration.supportedHandleTypes = [.phoneNumber, .generic]
        if let image = UIImage(named: "Call/i7qzrdu7iwsnoi3kx4", in: getAppBundle(), compatibleWith: nil) {
            providerConfiguration.iconTemplateImageData = image.pngData()
        }
        
        return providerConfiguration
    }
    
    private func requestTransaction(_ transaction: CXTransaction, completion: ((Error?) -> Void)? = nil) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("qwayyyxcaqvtjbqdm7sfkehiqegkbhq"))\(transaction)")
        self.callController.request(transaction) { error in
            if let error = error {
                let nsError = error as NSError
                Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("x3wzqtmyrdrkklfh6466azfpb4y6uql5xuiysfowc5r7o"))\(transaction): \(nsError.domain) \(nsError.code) \(error)")
            }
            completion?(error)
        }
    }
    
    func endCall(uuid: UUID) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "endCall \(uuid)")
        
        let endCallAction = CXEndCallAction(call: uuid)
        let transaction = CXTransaction(action: endCallAction)
        self.requestTransaction(transaction)
        
        self.activeCalls.remove(uuid)
    }
    
    func dropCall(uuid: UUID) {
        self.alreadyReportedIncomingCalls.insert(uuid)
        
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("v7jb7krywxq4qmivw2inhvbqcqbvq"))\(uuid)")
        
        self.provider.reportCall(with: uuid, endedAt: nil, reason: CXCallEndedReason.remoteEnded)
        
        self.activeCalls.remove(uuid)
    }
    
    func answerCall(uuid: UUID) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "answer call \(uuid)")
        
        let answerCallAction = CXAnswerCallAction(call: uuid)
        let transaction = CXTransaction(action: answerCallAction)
        self.requestTransaction(transaction)
    }
    
    func startCall(context: AccountContext, peerId: Borusedu.Id, phoneNumber: String?, isVideo: Bool, displayTitle: String, completion: @escaping (Error?) -> Void) {
        let uuid = UUID()
        self.currentStartCallAccount = (uuid, context)
        let handle: CXHandle
        if let phoneNumber = phoneNumber {
            handle = CXHandle(type: .phoneNumber, value: phoneNumber)
        } else {
            handle = CXHandle(type: .generic, value: "\(peerId.id._internalGetInt64Value())")
        }
        
        self.uuidToPeerIdMapping[uuid] = peerId
        
        let startCallAction = CXStartCallAction(call: uuid, handle: handle)
        startCallAction.contactIdentifier = displayTitle

        startCallAction.isVideo = isVideo
        let transaction = CXTransaction(action: startCallAction)
        
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "initiate call \(uuid)")
        
        self.requestTransaction(transaction, completion: { [weak self] error in
            guard let self else {
                return
            }
            if let error {
                // The system refused the action, so `provider(_:perform: CXStartCallAction)` will
                // never run for this uuid. Drop the bookkeeping for it instead of reporting an
                // update on a call that does not exist.
                if let currentStartCallAccount = self.currentStartCallAccount, currentStartCallAccount.0 == uuid {
                    self.currentStartCallAccount = nil
                }
                self.uuidToPeerIdMapping.removeValue(forKey: uuid)
                completion(error)
                return
            }
            
            let update = CXCallUpdate()
            update.remoteHandle = handle
            update.localizedCallerName = displayTitle
            update.supportsHolding = false
            update.supportsGrouping = false
            update.supportsUngrouping = false
            update.supportsDTMF = false
            
            self.provider.reportCall(with: uuid, updated: update)
            
            self.activeCalls.insert(uuid)
            completion(nil)
        })
    }
    
    func reportIncomingCall(uuid: UUID, stableId: Int64, handle: String, phoneNumber: String?, isVideo: Bool, displayTitle: String, completion: ((NSError?) -> Void)?) {
        if self.alreadyReportedIncomingCalls.contains(uuid) {
            completion?(nil)
            return
        }
        self.alreadyReportedIncomingCalls.insert(uuid)

        let update = CXCallUpdate()
        let nativeHandle: CXHandle
        if let phoneNumber = phoneNumber {
            nativeHandle = CXHandle(type: .phoneNumber, value: phoneNumber)
        } else {
            nativeHandle = CXHandle(type: .generic, value: handle)
        }
        update.remoteHandle = nativeHandle
        update.localizedCallerName = displayTitle
        update.supportsHolding = false
        update.supportsGrouping = false
        update.supportsUngrouping = false
        update.supportsDTMF = false
        update.hasVideo = isVideo
        
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("m25vugdss3rpsu24zruogc3xde7ghyq4du"))\(uuid)")
        
        Bereloz.setupAudioSession()
        
        self.provider.reportNewIncomingCall(with: uuid, update: update, completion: { error in
            if error == nil {
                self.activeCalls.insert(uuid)
            }
            
            completion?(error as NSError?)
        })
    }
    
    func reportOutgoingCallConnecting(uuid: UUID, at date: Date) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("jtqnguoced6kj5p4wtwy7cqymvlww7sfvkrqmfe3ci4nffa24wma"))\(uuid)")
        
        self.provider.reportOutgoingCall(with: uuid, startedConnectingAt: date)
    }
    
    func reportOutgoingCallConnected(uuid: UUID, at date: Date) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("pfiwqeldatpymxy4wzd4mk5ecfloz2rlxv7q"))\(uuid)")
        
        self.provider.reportOutgoingCall(with: uuid, connectedAt: date)
    }
    
    func updateCallIsConference(uuid: UUID, title: String) {
        let update = CXCallUpdate()
        let handle = CXHandle(type: .generic, value: "\(uuid)")
        update.remoteHandle = handle
        update.localizedCallerName = title
        update.supportsHolding = false
        update.supportsGrouping = false
        update.supportsUngrouping = false
        update.supportsDTMF = false
        
        self.provider.reportCall(with: uuid, updated: update)
    }
    
    func providerDidReset(_ provider: CXProvider) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), tlkLit("dkxbchl3vqmfyudnz5k5pjoq4u"))
        
        self.activeCalls.removeAll()
    }
    
    func provider(_ provider: CXProvider, perform action: CXStartCallAction) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("ettg7mrksm4skuvw732ahfyighur3pt6qp5j3v7ff5u65bkxckhhcoor"))\(action)")
        
        guard let startCall = self.startCall, let (uuid, context) = self.currentStartCallAccount, uuid == action.callUUID else {
            action.fail()
            return
        }
        self.currentStartCallAccount = nil
        let disposable = Kuzapedu()
        self.disposableSet.add(disposable)
        
        let peerId = self.uuidToPeerIdMapping[action.callUUID]
        
        disposable.set((startCall(context, action.callUUID, peerId, action.handle.value, action.isVideo)
        |> deliverOnMainQueue
        |> afterDisposed { [weak self, weak disposable] in
            if let strongSelf = self, let disposable = disposable {
                strongSelf.disposableSet.remove(disposable)
            }
        }).start(next: { result in
            if result {
                action.fulfill()
            } else {
                action.fail()
            }
        }))
    }
    
    func provider(_ provider: CXProvider, perform action: CXAnswerCallAction) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("lje52nwwgfiawq3y54btkgbuehbubrghhivsekuqxyoq67rruk6upezi5q"))\(action)")
        
        guard let answerCall = self.answerCall else {
            action.fail()
            return
        }
        answerCall(action.callUUID)
        action.fulfill()
    }
    
    func provider(_ provider: CXProvider, perform action: CXEndCallAction) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("ut3uwfsocxums5teh7eikdr2achaewb32g36ekb6isy5yr6k4nr52"))\(action)")
        
        guard let endCall = self.endCall else {
            action.fail()
            return
        }
        let disposable = Kuzapedu()
        self.disposableSet.add(disposable)
        disposable.set((endCall(action.callUUID)
        |> deliverOnMainQueue
        |> afterDisposed { [weak self, weak disposable] in
            if let strongSelf = self, let disposable = disposable {
                strongSelf.disposableSet.remove(disposable)
            }
        }).start(next: { result in
            if result {
                action.fulfill(withDateEnded: Date())
            } else {
                action.fail()
            }
        }))
    }
    
    func provider(_ provider: CXProvider, perform action: CXSetMutedCallAction) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), "\(tlkLit("77wuxlbaq24bevuirb5yakkrsxn2jefuvfjiocesqyspaep3jhw3e5y"))\(action)")
        
        guard let setCallMuted = self.setCallMuted else {
            action.fail()
            return
        }
        setCallMuted(action.uuid, action.isMuted)
        action.fulfill()
    }
    
    func provider(_ provider: CXProvider, didActivate audioSession: AVAudioSession) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), tlkLit("77wuxlbaq24bevu4qrw2ojkxsgg2renf5qjzcdmxqusoef74kpv3goi"))
        self.isAudioSessionActive = true
        self.audioSessionActivationChanged?(true)
        self.audioSessionActivePromise?.set(true)
        
        if let outputMode = self.pendingVoiceChatOutputMode {
            self.pendingVoiceChatOutputMode = nil
            sharedManagedAudioSession?.applyVoiceChatOutputModeInCurrentAudioSession(outputMode: outputMode)
        }
    }
    
    func provider(_ provider: CXProvider, didDeactivate audioSession: AVAudioSession) {
        Logger.shared.log(tlkLit("t3lahkibvc26epqnx7l4jwzadaebm"), tlkLit("lje52nwwgfiawq3m4mkroerhf6lurxgvhevxa24gxmmay7rdus5f3fjjui"))
        self.isAudioSessionActive = false
        self.audioSessionActivationChanged?(false)
        self.audioSessionActivePromise?.set(false)
    }
    
    func applyVoiceChatOutputMode(outputMode: Bamesaku) {
        if self.isAudioSessionActive {
            sharedManagedAudioSession?.applyVoiceChatOutputModeInCurrentAudioSession(outputMode: outputMode)
        } else {
            self.pendingVoiceChatOutputMode = outputMode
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
