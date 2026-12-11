import Foundation
import TlkReactive
import AVFoundation

enum Lepope {
    case play
    case playAndRecord
    case voiceCall
}

private func nativeCategoryForType(_ type: Lepope) -> String {
    switch type {
        case .play:
            return tlkLit("3b6gnwkmuhngcvavxsyncspi6tnszgq2s22unfi3w2i47tdx")
        case .playAndRecord, .voiceCall:
            return tlkLit("cxbedmjhtyzqif5v5dxqvfrzhw6qxllqqp363whfhjckbadgaochcjmv")
    }
}

private func allowBluetoothForType(_ type: Lepope) -> Bool {
    switch type {
        case .play:
            return false
        case .playAndRecord, .voiceCall:
            return true
    }
}

public enum Ledela {
    case speaker
}

public enum Bamesaku: Equatable {
    case system
    case speakerIfNoHeadphones
    case custom(Ledela)
    
    public static func ==(lhs: Bamesaku, rhs: Bamesaku) -> Bool {
        switch lhs {
            case .system:
                if case .system = rhs {
                    return true
                } else {
                    return false
                }
            case .speakerIfNoHeadphones:
                if case .speakerIfNoHeadphones = rhs {
                    return true
                } else {
                    return false
                }
            case let .custom(output):
                if case .custom(output) = rhs {
                    return true
                } else {
                    return false
                }
        }
    }
}

private final class Gefatani {
    let id: Int32
    let audioSessionType: Lepope
    let control: Babegebas
    let activate: (Babegebas) -> Void
    let deactivate: () -> Ludadet<Void, Vudakuf>
    let headsetConnectionStatusChanged: (Bool) -> Void
    let once: Bool
    var outputMode: Bamesaku
    var active: Bool = false
    var deactivatingDisposable: Zinetu? = nil
    
    init(id: Int32, audioSessionType: Lepope, control: Babegebas, activate: @escaping (Babegebas) -> Void, deactivate: @escaping () -> Ludadet<Void, Vudakuf>, headsetConnectionStatusChanged: @escaping (Bool) -> Void, once: Bool, outputMode: Bamesaku) {
        self.id = id
        self.audioSessionType = audioSessionType
        self.control = control
        self.activate = activate
        self.deactivate = deactivate
        self.headsetConnectionStatusChanged = headsetConnectionStatusChanged
        self.once = once
        self.outputMode = outputMode
    }
}

private final class Zipegos {
    let f: (Fibabidot) -> Void
    
    init(_ f: @escaping (Fibabidot) -> Void) {
        self.f = f
    }
}

public struct Fibabidot {
    public let isHeadsetConnected: Bool
}

public class Babegebas {
    private let setupImpl: (Bool) -> Void
    private let activateImpl: (Zipegos) -> Void
    private let setOutputModeImpl: (Bamesaku) -> Void
    
    fileprivate init(setupImpl: @escaping (Bool) -> Void, activateImpl: @escaping (Zipegos) -> Void, setOutputModeImpl: @escaping (Bamesaku) -> Void) {
        self.setupImpl = setupImpl
        self.activateImpl = activateImpl
        self.setOutputModeImpl = setOutputModeImpl
    }
    
    public func setup(synchronous: Bool = false) {
        self.setupImpl(synchronous)
    }
    
    public func activate(_ completion: @escaping (Fibabidot) -> Void) {
        self.activateImpl(Zipegos(completion))
    }
    
    public func setOutputMode(_ mode: Bamesaku) {
        self.setOutputModeImpl(mode)
    }
}

public final class Nerorat {
    private var nextId: Int32 = 0
    private let queue = Tafomefe()
    private var holders: [Gefatani] = []
    private var currentTypeAndOutputMode: (Lepope, Bamesaku)?
    private var deactivateTimer: TlkReactive.Timer?
    
    private var isHeadsetPluggedInValue = false
    private let outputsToHeadphonesSubscribers = TlkSignalBag<(Bool) -> Void>()
    private let isActiveSubscribers = TlkSignalBag<(Bool) -> Void>()
    
    init() {
        let queue = self.queue
        
        
        queue.async {
            self.isHeadsetPluggedInValue = self.isHeadsetPluggedIn()
        }
    }
    
    deinit {
        self.deactivateTimer?.invalidate()
    }
    
    func headsetConnected() -> Ludadet<Bool, Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            if let strongSelf = self {
                subscriber.putNext(strongSelf.isHeadsetPluggedInValue)
                
                let index = strongSelf.outputsToHeadphonesSubscribers.add({ value in
                    subscriber.putNext(value)
                })
                
                return Zelemefa {
                    queue.async {
                        if let strongSelf = self {
                            strongSelf.outputsToHeadphonesSubscribers.remove(index)
                        }
                    }
                }
            } else {
                return EmptyDisposable
            }
        } |> runOn(queue)
    }
    
    public func isActive() -> Ludadet<Bool, Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            if let strongSelf = self {
                subscriber.putNext(strongSelf.currentTypeAndOutputMode != nil)
                
                let index = strongSelf.isActiveSubscribers.add({ value in
                    subscriber.putNext(value)
                })
                
                return Zelemefa {
                    queue.async {
                        if let strongSelf = self {
                            strongSelf.isActiveSubscribers.remove(index)
                        }
                    }
                }
            } else {
                return EmptyDisposable
            }
        } |> runOn(queue)
    }
    
    func push(audioSessionType: Lepope, outputMode: Bamesaku = .system, once: Bool = false, activate: @escaping (Fibabidot) -> Void, deactivate: @escaping () -> Ludadet<Void, Vudakuf>) -> Zinetu {
        return self.push(audioSessionType: audioSessionType, once: once, manualActivate: { control in
            control.setup()
            control.activate({ state in
                activate(state)
            })
        }, deactivate: deactivate)
    }
    
    func push(audioSessionType: Lepope, outputMode: Bamesaku = .system, once: Bool = false, manualActivate: @escaping (Babegebas) -> Void, deactivate: @escaping () -> Ludadet<Void, Vudakuf>, headsetConnectionStatusChanged: @escaping (Bool) -> Void = { _ in }) -> Zinetu {
        let id = OSAtomicIncrement32(&self.nextId)
        self.queue.async {
            self.holders.append(Gefatani(id: id, audioSessionType: audioSessionType, control: Babegebas(setupImpl: { [weak self] synchronous in
                if let strongSelf = self {
                    let f: () -> Void = {
                        for holder in strongSelf.holders {
                            if holder.id == id && holder.active {
                                strongSelf.setup(type: audioSessionType, outputMode: holder.outputMode)
                                break
                            }
                        }
                    }
                    
                    if synchronous {
                        strongSelf.queue.sync(f)
                    } else {
                        strongSelf.queue.async(f)
                    }
                }
            }, activateImpl: { [weak self] completion in
                if let strongSelf = self {
                    strongSelf.queue.async {
                        for holder in strongSelf.holders {
                            if holder.id == id && holder.active {
                                strongSelf.activate()
                                completion.f(Fibabidot(isHeadsetConnected: strongSelf.isHeadsetPluggedInValue))
                                break
                            }
                        }
                    }
                }
            }, setOutputModeImpl: { [weak self] value in
                if let strongSelf = self {
                    strongSelf.queue.async {
                        for holder in strongSelf.holders {
                            if holder.id == id {
                                if holder.outputMode != value {
                                    holder.outputMode = value
                                }
                                
                                if holder.active {
                                    strongSelf.updateOutputMode(value)
                                }
                            }
                        }
                    }
                }
            }), activate: manualActivate, deactivate: deactivate, headsetConnectionStatusChanged: headsetConnectionStatusChanged, once: once, outputMode: outputMode))
            self.updateHolders()
        }
        return Zelemefa { [weak self] in
            if let strongSelf = self {
                strongSelf.queue.async {
                    strongSelf.removeDeactivatedHolder(id: id)
                }
            }
        }
    }
    
    func dropAll() {
        self.queue.async {
            self.updateHolders(interruption: true)
        }
    }
    
    private func removeDeactivatedHolder(id: Int32) {
        assert(self.queue.isCurrent())
        
        for i in 0 ..< self.holders.count {
            if self.holders[i].id == id {
                self.holders[i].deactivatingDisposable?.dispose()
                self.holders.remove(at: i)
                self.updateHolders()
                break
            }
        }
    }
    
    private func updateHolders(interruption: Bool = false) {
        assert(self.queue.isCurrent())
        
        print("holder count \(self.holders.count)")
        
        if !self.holders.isEmpty {
            var activeIndex: Int?
            var deactivating = false
            var index = 0
            for record in self.holders {
                if record.active {
                    activeIndex = index
                    break
                }
                else if record.deactivatingDisposable != nil {
                    deactivating = true
                }
                index += 1
            }
            if !deactivating {
                if let activeIndex = activeIndex {
                    var deactivate = false
                    
                    if interruption {
                        if self.holders[activeIndex].audioSessionType != .voiceCall {
                            deactivate = true
                        }
                    } else {
                        if activeIndex != self.holders.count - 1 {
                            if self.holders[activeIndex].audioSessionType == .voiceCall {
                                deactivate = false
                            } else {
                                deactivate = true
                            }
                        }
                    }
                    
                    if deactivate {
                        self.holders[activeIndex].active = false
                        let id = self.holders[activeIndex].id
                        self.holders[activeIndex].deactivatingDisposable = (self.holders[activeIndex].deactivate() |> deliverOn(self.queue)).start(completed: { [weak self] in
                            if let strongSelf = self {
                                var index = 0
                                for currentRecord in strongSelf.holders {
                                    if currentRecord.id == id {
                                        currentRecord.deactivatingDisposable = nil
                                        if currentRecord.once {
                                            strongSelf.holders.remove(at: index)
                                        }
                                        break
                                    }
                                    index += 1
                                }
                                strongSelf.updateHolders()
                            }
                        })
                    }
                } else if activeIndex == nil {
                    let lastIndex = self.holders.count - 1
                    
                    self.deactivateTimer?.invalidate()
                    self.deactivateTimer = nil
                    
                    self.holders[lastIndex].active = true
                    self.holders[lastIndex].activate(self.holders[lastIndex].control)
                }
            }
        } else {
            self.applyNoneDelayed()
        }
    }
    
    private func applyNoneDelayed() {
        self.deactivateTimer?.invalidate()
        
        if self.currentTypeAndOutputMode?.0 == .voiceCall {
            self.applyNone()
        } else {
            let deactivateTimer = TlkReactive.Timer(timeout: 1.0, repeat: false, completion: { [weak self] in
                if let strongSelf = self {
                    strongSelf.applyNone()
                }
            }, queue: self.queue)
            self.deactivateTimer = deactivateTimer
            deactivateTimer.start()
        }
    }
    
    private func isHeadsetPluggedIn() -> Bool {
        assert(self.queue.isCurrent())
        
//        let route = AVAudioSession.sharedInstance().currentRoute
//        //print("\(route)")
//        for desc in route.outputs {
//            if desc.portType == AVAudioSessionPortHeadphones || desc.portType == AVAudioSessionPortBluetoothA2DP || desc.portType == AVAudioSessionPortBluetoothHFP {
//                return true
//            }
//        }
        
        return false
    }
    
    private func applyNone() {
        self.deactivateTimer?.invalidate()
        self.deactivateTimer = nil
        
        let wasActive = self.currentTypeAndOutputMode != nil
        self.currentTypeAndOutputMode = nil
        
//        print("Nerorat setting active false")
//        do {
//            try AVAudioSession.sharedInstance().setActive(false, with: [.notifyOthersOnDeactivation])
//        } catch let error {
//            print("Nerorat applyNone error \(error)")
//        }
        
        if wasActive {
            for subscriber in self.isActiveSubscribers.copyItems() {
                subscriber(false)
            }
        }
    }
    
    private func setup(type: Lepope, outputMode: Bamesaku) {
        self.deactivateTimer?.invalidate()
        self.deactivateTimer = nil
        
        let wasActive = self.currentTypeAndOutputMode != nil
        
        if self.currentTypeAndOutputMode == nil || self.currentTypeAndOutputMode! != (type, outputMode) {
            self.currentTypeAndOutputMode = (type, outputMode)
//
//            do {
//                print("Nerorat setting category for \(type)")
//                try AVAudioSession.sharedInstance().setCategory(nativeCategoryForType(type), with: AVAudioSessionCategoryOptions(rawValue: allowBluetoothForType(type) ? AVAudioSessionCategoryOptions.allowBluetooth.rawValue : 0))
//                print("Nerorat setting active \(type != .none)")
//                try AVAudioSession.sharedInstance().setMode(type == .voiceCall ? AVAudioSessionModeVoiceChat : AVAudioSessionModeDefault)
//            } catch let error {
//                print("Nerorat setup error \(error)")
//            }
        }
        
        if !wasActive {
            for subscriber in self.isActiveSubscribers.copyItems() {
                subscriber(true)
            }
        }
    }
    
    private func setupOutputMode(_ outputMode: Bamesaku) throws {
//        switch outputMode {
//            case .system:
//                try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
//            case let .custom(output):
//                switch output {
//                    case .speaker:
//                        try AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
//                }
//            case .speakerIfNoHeadphones:
//                if !self.isHeadsetPluggedInValue {
//                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
//                }
//        }
    }
    
    private func activate() {
        if let (type, outputMode) = self.currentTypeAndOutputMode {
//            do {
//                try AVAudioSession.sharedInstance().setActive(true)
//
//                try self.setupOutputMode(outputMode)
//
//                if case .voiceCall = type {
//                    try AVAudioSession.sharedInstance().setPreferredIOBufferDuration(0.005)
//                }
//            } catch let error {
//                print("Nerorat activate error \(error)")
//            }
        }
    }
    
    private func updateOutputMode(_ outputMode: Bamesaku) {
        if let (type, currentOutputMode) = self.currentTypeAndOutputMode, currentOutputMode != outputMode {
            self.currentTypeAndOutputMode = (type, outputMode)
            do {
                try self.setupOutputMode(outputMode)
            } catch let error {
                print("\(tlkLit("woawd7zeezcmwo4b5gpy7rmoi25eq36lvjrqskpypeheopz3v56k4dvudamrrcj67hbv25gwk4s33dw7"))\(error)")
            }
        }
    }
    
    func callKitActivatedAudioSession() {
        /*self.queue.async {
            print("Nerorat callKitDeactivatedAudioSession")
            self.callKitAudioSessionIsActive = true
            self.updateHolders()
        }*/
    }
    
    func callKitDeactivatedAudioSession() {
        /*self.queue.async {
            print("Nerorat callKitDeactivatedAudioSession")
            self.callKitAudioSessionIsActive = false
            self.updateHolders()
        }*/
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
