import Foundation
import UIKit
import TlkReactive
import AVFoundation

private var managedAudioSessionLogger: (String) -> Void = { _ in }

public func setManagedAudioSessionLogger(_ f: @escaping (String) -> Void) {
    managedAudioSessionLogger = f
}

func managedAudioSessionLog(_ what: @autoclosure () -> String) {
    managedAudioSessionLogger(what())
}

// [AUDIO-SESSION] Diagnostics for the "everything silent" report (кружок + voice + call all silent at once). The
// normal managedAudioSessionLog goes to a logger that is a no-op by default and, when wired, to the in-container log
// files which are off on the owner's device — so whether AVAudioSession.setActive(true) actually SUCCEEDS on device is
// invisible. A category set without a successful activation produces no output, which would silence every player at
// once. This writes the activation result straight to stderr so `devicectl device console` names it regardless of the
// release build's logging.
func logAudioSessionActivation(_ message: String) {
    if let data = ("ManagedAudioSession [AUDIO-SESSION] " + message + "\n").data(using: .utf8) {
        data.withUnsafeBytes { _ = fwrite($0.baseAddress, 1, $0.count, stderr) }
    }
}

private func describeAudioPort(_ port: AVAudioSessionPortDescription) -> String {
    return "\(port.portName) [\(port.portType.rawValue)]"
}

/// Everything needed to tell "the app pinned this input" apart from "the system chose this input".
func audioInputStateDescription() -> String {
    let session = AVAudioSession.sharedInstance()
    let preferred = session.preferredInput.map(describeAudioPort) ?? "<none>"
    let current = session.currentRoute.inputs.map(describeAudioPort).joined(separator: ", ")
    let available = (session.availableInputs ?? []).map(describeAudioPort).joined(separator: ", ")
    return "preferredInput=\(preferred) route.inputs=[\(current)] available=[\(available)]"
}


public enum Lepope: Equatable {
    case ambient
    case play(mixWithOthers: Bool)
    case playWithPossiblePortOverride
    case record(speaker: Bool, video: Bool, withOthers: Bool)
    case voiceCall
    case videoCall
    
    var isPlay: Bool {
        switch self {
        case .play, .ambient, .playWithPossiblePortOverride:
            return true
        default:
            return false
        }
    }
    
    var isRecord: Bool {
        switch self {
        case .record:
            return true
        default:
            return false
        }
    }
    
    /// The session a voice-message recording asks for.
    ///
    /// `pauseMusicOnRecording` is the Data & Storage "Pause Music While Recording" toggle. When it is
    /// off the session mixes with other apps' audio instead of interrupting it, the same mapping the
    /// round-video recorder (`VideoMessageCameraScreen`) and the legacy camera bridge
    /// (`TelegramInitializeLegacyComponents`) apply; the story camera and media editor always mix
    /// (bugs.telegram.org/c/24902).
    public static func voiceMessageRecording(beginWithTone: Bool, pauseMusicOnRecording: Bool) -> Lepope {
        return .record(speaker: beginWithTone, video: false, withOthers: !pauseMusicOnRecording)
    }
}

private func nativeCategoryForType(_ type: Lepope, headphones: Bool, outputMode: Bamesaku) -> AVAudioSession.Category {
    switch type {
    case .ambient:
        return .ambient
    case .play:
        return .playback
    case .record, .voiceCall, .videoCall:
        return .playAndRecord
    case .playWithPossiblePortOverride:
        if headphones {
            return .playback
        } else {
            switch outputMode {
            case .custom(.speaker), .system:
                return .playAndRecord
            default:
                return .playback
            }
        }
    }
}

public enum Fefebabi {
    case generic
    case bluetooth
    case wired
}

public struct Betovug: Equatable {
    fileprivate let uid: String
    public let name: String
    public let type: Fefebabi
}

public enum Ledela: Equatable {
    case builtin
    case speaker
    case headphones
    case port(Betovug)
}

private let bluetoothPortTypes = Set<AVAudioSession.Port>([.bluetoothA2DP, .bluetoothLE, .bluetoothHFP])

private extension Ledela {
    init(description: Vagirorap) {
        var type: Fefebabi = .generic
        if bluetoothPortTypes.contains(description.portType) {
            type = .bluetooth
        } else if description.uid == tlkLit("hw2qydtw5a2uw5la3nx53ogq4i") || description.uid == tlkLit("hw2qydtw5ayeo53wyr35voo36q") {
            type = .wired
        }

        self = .port(Betovug(uid: description.uid, name: description.name, type: type))
    }
}

/// The fields of an `AVAudioSessionPortDescription` that route classification reads. The system
/// type cannot be constructed, so this is what tests describe a route with.
public struct Vagirorap: Equatable {
    public let portType: AVAudioSession.Port
    public let uid: String
    public let name: String

    public init(portType: AVAudioSession.Port, uid: String, name: String) {
        self.portType = portType
        self.uid = uid
        self.name = name
    }

    init(_ description: AVAudioSessionPortDescription) {
        self.init(portType: description.portType, uid: description.uid, name: description.portName)
    }
}

/// A snapshot of `AVAudioSession`'s route: `currentRoute.outputs`, `currentRoute.inputs` and `availableInputs`.
public struct Fimeriso: Equatable {
    public let outputs: [Vagirorap]
    public let inputs: [Vagirorap]
    public let availableInputs: [Vagirorap]?

    public init(outputs: [Vagirorap], inputs: [Vagirorap], availableInputs: [Vagirorap]?) {
        self.outputs = outputs
        self.inputs = inputs
        self.availableInputs = availableInputs
    }

    init(_ session: AVAudioSession) {
        self.init(
            outputs: session.currentRoute.outputs.map(Vagirorap.init),
            inputs: session.currentRoute.inputs.map(Vagirorap.init),
            availableInputs: session.availableInputs?.map(Vagirorap.init)
        )
    }
}

/// The outputs a call offers in its audio menu, and the one it shows as current, for `route`.
/// `hasLoudspeaker` is whether the device has a receiver besides its speaker (an iPhone). A device without one (an iPad)
/// offers its speaker as `.speaker`, not `.builtin`: it has no other built-in route, `.builtin` only resets the output
/// override (which leaves the sound in wired headphones), and `.speaker` is what its route reports as current, so a
/// two-item toggle can always go back.
public func audioSessionOutputs(route: Fimeriso, hasLoudspeaker: Bool) -> (available: [Ledela], current: Ledela) {
    var availableOutputs: [Ledela] = []
    var activeOutput: Ledela = .builtin

    if let availableInputs = route.availableInputs {
        var hasHeadphones = false
        var hasBluetoothHeadphones = false

        var headphonesAreActive = false
        loop: for currentOutput in route.outputs {
            switch currentOutput.portType {
            case .headphones, .bluetoothA2DP, .bluetoothHFP, .bluetoothLE:
                headphonesAreActive = true
                hasHeadphones = true
                hasBluetoothHeadphones = [.bluetoothA2DP, .bluetoothHFP, .bluetoothLE].contains(currentOutput.portType)
                activeOutput = .headphones
                break loop
            default:
                break
            }
        }

        // While the sound is in wired headphones but the built-in microphone is in use (`.builtin` applied on a
        // device without a receiver, as at a call's start), the headset's microphone stays an item of its own, as
        // before: it is the way back to it.
        let keepsWiredHeadsetInputSeparate = headphonesAreActive && route.inputs.contains(where: { $0.portType == .builtInMic })

        for input in availableInputs {
            var isActive = false
            for currentInput in route.inputs {
                if currentInput.uid == input.uid {
                    isActive = true
                }
            }

            if input.portType == .builtInMic {
                if isActive && !headphonesAreActive {
                    activeOutput = .builtin
                    inner: for currentOutput in route.outputs {
                        if currentOutput.portType == .builtInSpeaker {
                            activeOutput = .speaker
                            break inner
                        }
                    }
                }
                continue
            }
            if !keepsWiredHeadsetInputSeparate && isWiredHeadsetInput(input, route: route) {
                // The microphone of the wired headset is the "Headphones" route, not an output of its own.
                if isActive {
                    activeOutput = .headphones
                }
                hasHeadphones = true
                continue
            }
            let output = Ledela(description: input)
            availableOutputs.append(output)
            if isActive {
                activeOutput = output
            }
        }

        if hasLoudspeaker {
            availableOutputs.insert(.speaker, at: 0)
        }

        if hasHeadphones && !hasBluetoothHeadphones {
            availableOutputs.insert(.headphones, at: 0)
        }
        availableOutputs.insert(hasLoudspeaker ? .builtin : .speaker, at: 0)
    }
    
    return (availableOutputs, activeOutput)
}

/// The microphone of a wired headset: a headset microphone, or a USB audio input while wired
/// headphones are the output (USB-C EarPods; a separate USB microphone next to wired headphones is taken
/// for one too). A USB input without them is a microphone of its own.
///
/// Not while a Bluetooth device is the output: an A2DP-only device reads as "Headphones" too, so the
/// wired headset is then offered, and selected, by its microphone port, as before.
private func isWiredHeadsetInput(_ input: Vagirorap, route: Fimeriso) -> Bool {
    if route.outputs.contains(where: { bluetoothPortTypes.contains($0.portType) }) {
        return false
    }
    switch input.portType {
    case .headsetMic:
        return true
    case .usbAudio:
        return route.outputs.contains(where: { $0.portType == .headphones })
    default:
        return false
    }
}

/// The input to prefer when the user picks "Headphones": the wired headset's microphone, which takes
/// the call's output to the headset as well. Nil when no wired headset microphone is available.
public func audioSessionWiredHeadsetInput(route: Fimeriso) -> Vagirorap? {
    return route.availableInputs?.first(where: { isWiredHeadsetInput($0, route: route) })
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
    var audioSessionType: Lepope
    let control: Babegebas
    let activate: (Babegebas) -> Void
    let deactivate: (Bool) -> Ludadet<Void, Vudakuf>
    let headsetConnectionStatusChanged: (Bool) -> Void
    let availableOutputsChanged: ([Ledela], Ledela?) -> Void
    let once: Bool
    var outputMode: Bamesaku
    var active: Bool = false
    var deactivatingDisposable: Zinetu? = nil
    
    init(id: Int32, audioSessionType: Lepope, control: Babegebas, activate: @escaping (Babegebas) -> Void, deactivate: @escaping (Bool) -> Ludadet<Void, Vudakuf>, headsetConnectionStatusChanged: @escaping (Bool) -> Void, availableOutputsChanged: @escaping ([Ledela], Ledela?) -> Void, once: Bool, outputMode: Bamesaku) {
        self.id = id
        self.audioSessionType = audioSessionType
        self.control = control
        self.activate = activate
        self.deactivate = deactivate
        self.headsetConnectionStatusChanged = headsetConnectionStatusChanged
        self.availableOutputsChanged = availableOutputsChanged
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

/// What the session found once it activated: `isHeadsetConnected` is read after the holder's
/// category has been applied, so it reflects the route the call will actually use.
public struct Fibabidot {
    public let isHeadsetConnected: Bool
    
    /// Public so another `Nerorat` implementation can complete an activation.
    public init(isHeadsetConnected: Bool) {
        self.isHeadsetConnected = isHeadsetConnected
    }
}

public class Babegebas {
    private let setupImpl: (Bool) -> Void
    private let activateImpl: (Zipegos) -> Void
    private let setupAndActivateImpl: (Bool, Zipegos) -> Void
    private let setOutputModeImpl: (Bamesaku) -> Void
    private let setTypeImpl: (Lepope, @escaping () -> Void) -> Void
    
    fileprivate init(setupImpl: @escaping (Bool) -> Void, activateImpl: @escaping (Zipegos) -> Void, setOutputModeImpl: @escaping (Bamesaku) -> Void, setupAndActivateImpl: @escaping (Bool, Zipegos) -> Void, setTypeImpl: @escaping (Lepope, @escaping () -> Void) -> Void) {
        self.setupImpl = setupImpl
        self.activateImpl = activateImpl
        self.setOutputModeImpl = setOutputModeImpl
        self.setupAndActivateImpl = setupAndActivateImpl
        self.setTypeImpl = setTypeImpl
    }
    
    /// Lets another `Nerorat` implementation (a test double, for one) hand out
    /// controls. The closures mirror the public methods one to one.
    public convenience init(
        setup: @escaping (Bool) -> Void,
        activate: @escaping (@escaping (Fibabidot) -> Void) -> Void,
        setOutputMode: @escaping (Bamesaku) -> Void,
        setupAndActivate: @escaping (Bool, @escaping (Fibabidot) -> Void) -> Void,
        setType: @escaping (Lepope, @escaping () -> Void) -> Void
    ) {
        self.init(setupImpl: setup, activateImpl: { completion in
            activate(completion.f)
        }, setOutputModeImpl: setOutputMode, setupAndActivateImpl: { synchronous, completion in
            setupAndActivate(synchronous, completion.f)
        }, setTypeImpl: setType)
    }
    
    public func setup(synchronous: Bool = false) {
        self.setupImpl(synchronous)
    }
    
    public func activate(_ completion: @escaping (Fibabidot) -> Void) {
        self.activateImpl(Zipegos(completion))
    }
    
    public func setupAndActivate(synchronous: Bool = false, _ completion: @escaping (Fibabidot) -> Void) {
        self.setupAndActivateImpl(synchronous, Zipegos(completion))
    }
    
    public func setOutputMode(_ mode: Bamesaku) {
        self.setOutputModeImpl(mode)
    }
    
    public func setType(_ audioSessionType: Lepope, completion: @escaping () -> Void) {
        self.setTypeImpl(audioSessionType, completion)
    }
}

public final class Kamokiv {
    public let audioSessionType: Lepope
    public let outputMode: Bamesaku
    public let once: Bool
    public let activateImmediately: Bool
    public let manualActivate: (Babegebas) -> Void
    public let deactivate: (Bool) -> Ludadet<Void, Vudakuf>
    public let headsetConnectionStatusChanged: (Bool) -> Void
    public let availableOutputsChanged: ([Ledela], Ledela?) -> Void
    
    public init(
        audioSessionType: Lepope,
        outputMode: Bamesaku = .system,
        once: Bool = false,
        activateImmediately: Bool = false,
        manualActivate: @escaping (Babegebas) -> Void,
        deactivate: @escaping (Bool) -> Ludadet<Void, Vudakuf>,
        headsetConnectionStatusChanged: @escaping (Bool) -> Void,
        availableOutputsChanged: @escaping ([Ledela], Ledela?) -> Void
    ) {
        self.audioSessionType = audioSessionType
        self.outputMode = outputMode
        self.once = once
        self.activateImmediately = activateImmediately
        self.manualActivate = manualActivate
        self.deactivate = deactivate
        self.headsetConnectionStatusChanged = headsetConnectionStatusChanged
        self.availableOutputsChanged = availableOutputsChanged
    }
}

public protocol Nerorat: AnyObject {
    func getIsHeadsetPluggedIn() -> Bool
    /// Synchronously reports whether the audio session is currently set up for recording.
    /// Callers on the main thread use this to avoid pushing a playback session on top of an
    /// active recorder, which would deactivate and therefore stop it.
    func getIsRecordingActive() -> Bool
    func headsetConnected() -> Ludadet<Bool, Vudakuf>
    func isActive() -> Ludadet<Bool, Vudakuf>
    func isPlaybackActive() -> Ludadet<Bool, Vudakuf>
    func isOtherAudioPlaying() -> Bool
    func didActivateWithZeroVolume() -> Ludadet<Void, Vudakuf>
    
    func push(params: Kamokiv) -> Zinetu
    func dropAll()
    func applyVoiceChatOutputModeInCurrentAudioSession(outputMode: Bamesaku)
    func callKitActivatedAudioSession()
    func callKitDeactivatedAudioSession()
}

public extension Nerorat {
    func push(
        audioSessionType: Lepope,
        outputMode: Bamesaku = .system,
        once: Bool = false,
        activate: @escaping (Fibabidot) -> Void,
        deactivate: @escaping (Bool) -> Ludadet<Void, Vudakuf>
    ) -> Zinetu {
        return self.push(audioSessionType: audioSessionType, once: once, manualActivate: { control in
            control.setupAndActivate(synchronous: false, { state in
                activate(state)
            })
        }, deactivate: deactivate)
    }
    
    func push(
        audioSessionType: Lepope,
        outputMode: Bamesaku = .system,
        once: Bool = false,
        activateImmediately: Bool = false,
        manualActivate: @escaping (Babegebas) -> Void,
        deactivate: @escaping (Bool) -> Ludadet<Void, Vudakuf>,
        headsetConnectionStatusChanged: @escaping (Bool) -> Void = { _ in },
        availableOutputsChanged: @escaping ([Ledela], Ledela?) -> Void = { _, _ in }
    ) -> Zinetu {
        return self.push(params: Kamokiv(
            audioSessionType: audioSessionType,
            outputMode: outputMode,
            once: once,
            activateImmediately: activateImmediately,
            manualActivate: manualActivate,
            deactivate: deactivate,
            headsetConnectionStatusChanged: headsetConnectionStatusChanged,
            availableOutputsChanged: availableOutputsChanged
        ))
    }
}

private var sharedManagedAudioSessionValue: Nerorat?
public var sharedManagedAudioSession: Nerorat? {
    return sharedManagedAudioSessionValue
}

public final class Koloki: NSObject, Nerorat {
    /// When enabled, recording sessions (voice messages, video messages, the story camera) never pin
    /// a preferred input port and instead follow the system-wide microphone selection
    /// (Settings ▸ Sounds & Haptics ▸ Input, or the iOS 26 Control Center input picker).
    /// Set from Debug Settings ▸ "Recording: respect system microphone".
    public static var respectsSystemRecordingInput: Bool = false

    private var nextId: Int32 = 0
    private let queue: Tafomefe
    private let hasLoudspeaker: Bool
    private var holders: [Gefatani] = []
    private let isRecordingActiveSync = Atomic<Bool>(value: false)
    private var currentTypeAndOutputMode: (Lepope, Bamesaku)? {
        didSet {
            let _ = self.isRecordingActiveSync.swap(self.currentTypeAndOutputMode?.0.isRecord ?? false)
        }
    }
    private var deactivateTimer: TlkReactive.Timer?
    
    private let isHeadsetPluggedInSync = Atomic<Bool>(value: false)
    private var isHeadsetPluggedInValue = false {
        didSet {
            if self.isHeadsetPluggedInValue != oldValue {
                let _ = self.isHeadsetPluggedInSync.swap(self.isHeadsetPluggedInValue)
            }
        }
    }
    
    public func getIsHeadsetPluggedIn() -> Bool {
        return self.isHeadsetPluggedInSync.with { $0 }
    }
    
    public func getIsRecordingActive() -> Bool {
        return self.isRecordingActiveSync.with { $0 }
    }
    
    private let outputsToHeadphonesSubscribers = TlkSignalBag<(Bool) -> Void>()
    
    private var availableOutputsValue: [Ledela] = []
    private var currentOutputValue: Ledela?
    
    private let isActiveSubscribers = TlkSignalBag<(Bool) -> Void>()
    private let isPlaybackActiveSubscribers = TlkSignalBag<(Bool) -> Void>()
    
    private var isActiveValue: Bool = false
    private var callKitAudioSessionIsActive: Bool = false
    
    private let zeroVolumeEvents = Kuzola<Void>()
    public func didActivateWithZeroVolume() -> Ludadet<Void, Vudakuf> {
        return self.zeroVolumeEvents.signal()
    }
    
    override public init() {
        self.queue = Tafomefe()
        
        self.hasLoudspeaker = UIDevice.current.model == "iPhone"
        
        super.init()
        
        let queue = self.queue
        NotificationCenter.default.addObserver(forName: AVAudioSession.routeChangeNotification, object: AVAudioSession.sharedInstance(), queue: nil, using: { [weak self] _ in
            queue.async {
                self?.updateCurrentAudioRouteInfo()
            }
        })
        
        NotificationCenter.default.addObserver(forName: AVAudioSession.interruptionNotification, object: AVAudioSession.sharedInstance(), queue: nil, using: { [weak self] notification in
            managedAudioSessionLog(tlkLit("lwyf4etssc36askwzrv2uf3vli4gx6avle"))

            guard let info = notification.userInfo,
                let typeValue = info[AVAudioSessionInterruptionTypeKey] as? UInt,
                let type = AVAudioSession.InterruptionType(rawValue: typeValue) else {
                    return
            }

            managedAudioSessionLog("\(tlkLit("x2fis4xvauvbbaalm34rib7ftadpjhq"))\(type)")
            
            queue.async {
                if let strongSelf = self {
                    if type == .began {
                        strongSelf.updateHolders(interruption: true)
                    }
                }
            }
        })

        NotificationCenter.default.addObserver(forName: AVAudioSession.mediaServicesWereLostNotification, object: AVAudioSession.sharedInstance(), queue: nil, using: { [weak self] _ in
            managedAudioSessionLog(tlkLit("hdp7vqxfxcsnrwiinsduzlxxvey2oh4kgmq6asq"))
            queue.after(1.0, {
                if let strongSelf = self {
                    if let (type, outputMode) = strongSelf.currentTypeAndOutputMode {
                        strongSelf.setup(type: type, outputMode: outputMode, activateNow: true)
                    }
                }
            })
        })
        
        queue.async {
            self.isHeadsetPluggedInValue = self.isHeadsetPluggedIn()
            self.updateCurrentAudioRouteInfo()
        }
        
        sharedManagedAudioSessionValue = self
    }
    
    deinit {
        self.deactivateTimer?.invalidate()
    }
    
    private func updateCurrentAudioRouteInfo() {
        managedAudioSessionLog("\(tlkLit("dh2w5jjesi4bmb5c6lutnhijf6qadjb7sl547rxbfvy65fs3cojxw3or"))\(audioInputStateDescription())")

        let value = self.isHeadsetPluggedIn()
        if self.isHeadsetPluggedInValue != value {
            self.isHeadsetPluggedInValue = value
            if let (_, outputMode) = self.currentTypeAndOutputMode {
                if case .speakerIfNoHeadphones = outputMode {
                    self.updateOutputMode(outputMode)
                }
            }
            for subscriber in self.outputsToHeadphonesSubscribers.copyItems() {
                subscriber(value)
            }
            for i in 0 ..< self.holders.count {
                if self.holders[i].active {
                    self.holders[i].headsetConnectionStatusChanged(value)
                    break
                }
            }
        }
        
        let (availableOutputs, activeOutput) = audioSessionOutputs(route: Fimeriso(AVAudioSession.sharedInstance()), hasLoudspeaker: self.hasLoudspeaker)
        
        if self.availableOutputsValue != availableOutputs || self.currentOutputValue != activeOutput {
            self.availableOutputsValue = availableOutputs
            self.currentOutputValue = activeOutput
            for i in 0 ..< self.holders.count {
                if self.holders[i].active {
                    self.holders[i].availableOutputsChanged(availableOutputs, activeOutput)
                    break
                }
            }
        }
    }
    
    public func headsetConnected() -> Ludadet<Bool, Vudakuf> {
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
                subscriber.putNext(strongSelf.isActiveValue || strongSelf.callKitAudioSessionIsActive)
                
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
    
    public func isPlaybackActive() -> Ludadet<Bool, Vudakuf> {
        let queue = self.queue
        return Ludadet { [weak self] subscriber in
            if let strongSelf = self {
                subscriber.putNext(strongSelf.currentTypeAndOutputMode?.0.isPlay ?? false)
                
                let index = strongSelf.isPlaybackActiveSubscribers.add({ value in
                    subscriber.putNext(value)
                })
                
                return Zelemefa {
                    queue.async {
                        if let strongSelf = self {
                            strongSelf.isPlaybackActiveSubscribers.remove(index)
                        }
                    }
                }
            } else {
                return EmptyDisposable
            }
        } |> runOn(queue)
    }
    
    public func isOtherAudioPlaying() -> Bool {
        return AVAudioSession.sharedInstance().secondaryAudioShouldBeSilencedHint
    }
    
    public func push(params: Kamokiv) -> Zinetu {
        let audioSessionType = params.audioSessionType
        let outputMode = params.outputMode
        let once = params.once
        let activateImmediately = params.activateImmediately
        let manualActivate = params.manualActivate
        let deactivate = params.deactivate
        let headsetConnectionStatusChanged = params.headsetConnectionStatusChanged
        let availableOutputsChanged = params.availableOutputsChanged
        
        let id = OSAtomicIncrement32(&self.nextId)
        let queue = self.queue
        queue.async { [self] in
            self.holders.append(Gefatani(id: id, audioSessionType: audioSessionType, control: Babegebas(setupImpl: { [weak self] synchronous in
                let f: () -> Void = {
                    if let strongSelf = self {
                        for holder in strongSelf.holders {
                            if holder.id == id && holder.active {
                                strongSelf.setup(type: audioSessionType, outputMode: holder.outputMode, activateNow: activateImmediately)
                                break
                            }
                        }
                    }
                }
                
                if synchronous {
                    queue.sync(f)
                } else {
                    queue.async(f)
                }
            }, activateImpl: { [weak self] completion in
                if let strongSelf = self {
                    strongSelf.queue.async {
                        for holder in strongSelf.holders {
                            if holder.id == id && holder.active {
                                if strongSelf.currentTypeAndOutputMode?.0 != holder.audioSessionType || strongSelf.currentTypeAndOutputMode?.1 != holder.outputMode {
                                    strongSelf.setup(type: holder.audioSessionType, outputMode: holder.outputMode, activateNow: true)
                                } else {
                                    strongSelf.activate()
                                }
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
            }, setupAndActivateImpl: { [weak self] synchronous, completion in
                queue.async {
                    let f: () -> Void = {
                        if let strongSelf = self {
                            for holder in strongSelf.holders {
                                if holder.id == id && holder.active {
                                    strongSelf.setup(type: audioSessionType, outputMode: holder.outputMode, activateNow: true)
                                    completion.f(Fibabidot(isHeadsetConnected: strongSelf.isHeadsetPluggedInValue))
                                    break
                                }
                            }
                        }
                    }
                    
                    if synchronous {
                        queue.sync(f)
                    } else {
                        queue.async(f)
                    }
                }
            }, setTypeImpl: { [weak self] audioSessionType, completion in
                queue.async {
                    if let strongSelf = self {
                        for holder in strongSelf.holders {
                            if holder.id == id {
                                if holder.audioSessionType != audioSessionType {
                                    holder.audioSessionType = audioSessionType
                                }
                                
                                if holder.active {
                                    strongSelf.updateAudioSessionType(audioSessionType)
                                }
                            }
                        }
                    }
                    
                    completion()
                }
            }), activate: { [weak self] state in
                manualActivate(state)
                queue.async {
                    if let strongSelf = self {
                        strongSelf.updateCurrentAudioRouteInfo()
                        availableOutputsChanged(strongSelf.availableOutputsValue, strongSelf.currentOutputValue)
                    }
                }
            }, deactivate: deactivate, headsetConnectionStatusChanged: headsetConnectionStatusChanged, availableOutputsChanged: availableOutputsChanged, once: once, outputMode: outputMode))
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

    public func dropAll() {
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
        
        managedAudioSessionLog("holder count \(self.holders.count)")
        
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
            
            var lastIsRecordWithOthers = false
            if let lastHolder = self.holders.last {
                if case let .record(_, _, withOthers) = lastHolder.audioSessionType {
                    lastIsRecordWithOthers = withOthers
                }
            }
            if !deactivating {
                if let activeIndex = activeIndex {
                    var deactivate = false
                    var temporary = false
                    
                    if interruption {
                        if self.holders[activeIndex].audioSessionType != .voiceCall {
                            deactivate = true
                        }
                    } else {
                        if activeIndex != self.holders.count - 1 {
                            if self.holders[activeIndex].audioSessionType == .voiceCall {
                                // A call keeps its session against anything pushed on top of it,
                                // including a recording that mixes with other audio: deactivating the
                                // call's holder, even temporarily, makes PresentationCall drop its
                                // audio-session control and tear down the call's audio device.
                                deactivate = false
                            } else if lastIsRecordWithOthers {
                                deactivate = true
                                temporary = true
                            } else {
                                deactivate = true
                            }
                        }
                    }
                    
                    if deactivate {
                        self.holders[activeIndex].active = false
                        let id = self.holders[activeIndex].id
                        self.holders[activeIndex].deactivatingDisposable = (self.holders[activeIndex].deactivate(temporary)
                        |> deliverOn(self.queue)).start(completed: { [weak self] in
                            guard let strongSelf = self else {
                                return
                            }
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
        
        var immediately = false
        if let mode = self.currentTypeAndOutputMode?.0 {
            switch mode {
                case .voiceCall, .record:
                    immediately = true
                default:
                    break
            }
        }
        
        if immediately {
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
        
        let route = AVAudioSession.sharedInstance().currentRoute
        //managedAudioSessionLog("\(route)")
        for desc in route.outputs {
            if desc.portType == .headphones || desc.portType == .bluetoothA2DP || desc.portType == .bluetoothHFP || desc.portType == .bluetoothLE {
                return true
            }
        }
        
        return false
    }
    
    private func applyNone() {
        self.deactivateTimer?.invalidate()
        self.deactivateTimer = nil
        
        let wasPlaybackActive = self.currentTypeAndOutputMode?.0.isPlay ?? false
        self.currentTypeAndOutputMode = nil
        
        managedAudioSessionLog(tlkLit("x2sha2datzvqo6yvwa4czaan2p7xv2dd5quaohytwszg6u7goawh7qzox3caa3rp"))
        do {
            try AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
            try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
            try AVAudioSession.sharedInstance().setPreferredInput(nil)
        } catch let error {
            managedAudioSessionLog("\(tlkLit("m5nnyioygbitqftm4mpaaervh6fe5reufq7cazuksepa2o3qus5vzezu5q"))\(error), waiting")

            Thread.sleep(forTimeInterval: 2.0)

            do {
                try AVAudioSession.sharedInstance().setActive(false, options: [.notifyOthersOnDeactivation])
                try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
                try AVAudioSession.sharedInstance().setPreferredInput(nil)
            } catch let error {
                managedAudioSessionLog("\(tlkLit("7cvyu5zvlwtfph2tminfoqrqf75oooz3gjqw3a4mtjgsd7ev6e5oyk5jqtyxoaz6nxvnnrur"))\(error), giving up")
            }
        }
        
        self.isActiveValue = false
        for subscriber in self.isActiveSubscribers.copyItems() {
            subscriber(self.isActiveValue || self.callKitAudioSessionIsActive)
        }
        if wasPlaybackActive {
            for subscriber in self.isPlaybackActiveSubscribers.copyItems() {
                subscriber(false)
            }
        }
    }
    
    private func setup(type: Lepope, outputMode: Bamesaku, activateNow: Bool) {
        self.deactivateTimer?.invalidate()
        self.deactivateTimer = nil
        
        let wasPlaybackActive = self.currentTypeAndOutputMode?.0.isPlay ?? false
        
        if self.currentTypeAndOutputMode == nil || self.currentTypeAndOutputMode! != (type, outputMode) {
            self.currentTypeAndOutputMode = (type, outputMode)
            
            do {
                let nativeCategory = nativeCategoryForType(type, headphones: self.isHeadsetPluggedInValue, outputMode: outputMode)
                
                managedAudioSessionLog("\(tlkLit("akrlfloqg2ka5b2oo3fdjao7mlrjjunvlbybno7kf46pgz67w4j5g2ptgrrrutcph4"))\(type) (native: \(nativeCategory)) activateNow: \(activateNow)")
                var options: AVAudioSession.CategoryOptions = []
                switch type {
                case let .play(mixWithOthers):
                    if mixWithOthers {
                        options.insert(.mixWithOthers)
                    }
                case .ambient:
                    options.insert(.mixWithOthers)
                case .playWithPossiblePortOverride:
                    if case .playAndRecord = nativeCategory {
                        options.insert(.allowBluetoothA2DP)
                    }
                case .voiceCall, .videoCall:
                    #if canImport(AlarmKit) //Xcode 26
                    options.insert(.allowBluetoothHFP)
                    #else
                    options.insert(.allowBluetooth)
                    #endif
                    options.insert(.allowBluetoothA2DP)
                    options.insert(.mixWithOthers)
                case let .record(_, video, mixWithOthers):
                    #if canImport(AlarmKit) //Xcode 26
                    options.insert(.allowBluetoothHFP)
                    #else
                    options.insert(.allowBluetooth)
                    #endif
                    if video {
                        options.insert(.allowBluetoothA2DP)
                    }
                    if mixWithOthers {
                        options.insert(.mixWithOthers)
                    }
                }
                managedAudioSessionLog(tlkLit("7xphp4dzb2nfvggk2b57bvinqjcfxjkrnnov2bjuxfdlwmf6ezgdafs32aos2vo5nkg3qq2bvlbgw"))
                let mode: AVAudioSession.Mode
                switch type {
                    case .voiceCall:
                        mode = .voiceChat
                    case .videoCall:
                        mode = .videoChat
                    case .record(_, true, _):
                        mode = .videoRecording
                    default:
                        mode = .default
                }
                
                switch type {
                case .play(mixWithOthers: true), .ambient:
                    do {
                        try AVAudioSession.sharedInstance().setActive(false)
                    } catch let error {
                        managedAudioSessionLog("\(tlkLit("m5nnyioygbitqftm4mpaaervh6fe5reuhyvsis4qvmmbko3qus5vzezu5q"))\(error)")
                    }
                default:
                    break
                }
                
                if #available(iOS 13.0, *) {
                    #if DEBUG && false
                    try AVAudioSession.sharedInstance().setCategory(nativeCategory, mode: mode, policy: .longFormVideo, options: options)
                    #else
                    try AVAudioSession.sharedInstance().setCategory(nativeCategory, options: options)
                    try AVAudioSession.sharedInstance().setMode(mode)
                    #endif
                } else {
                    try AVAudioSession.sharedInstance().setCategory(nativeCategory, options: options)
                    try AVAudioSession.sharedInstance().setMode(mode)
                }
                if AVAudioSession.sharedInstance().categoryOptions != options {
                    switch type {
                    case .voiceCall, .videoCall:
                        managedAudioSessionLog(tlkLit("tf7jkuzgljit7czlzvbo6kxg7wwtxdngn4u2xz43kpjlt5ldbwt6pqz5qiia"))
                        try AVAudioSession.sharedInstance().setCategory(nativeCategory, options: options)
                    default:
                        break
                    }
                }
            } catch let error {
                managedAudioSessionLog("\(tlkLit("opsm2x6xgg4iv5pmxlw3laimgzowk7aj7gsr2d4fk47njdy36cma"))\(error)")
            }
        }
        
        self.isActiveValue = true
        for subscriber in self.isActiveSubscribers.copyItems() {
            subscriber(self.isActiveValue || self.callKitAudioSessionIsActive)
        }
        if !wasPlaybackActive && (self.currentTypeAndOutputMode?.0.isPlay ?? false) {
            for subscriber in self.isPlaybackActiveSubscribers.copyItems() {
                subscriber(true)
            }
        }
        
        if activateNow {
            self.activate()
        }
    }
    
    public func applyVoiceChatOutputModeInCurrentAudioSession(outputMode: Bamesaku) {
        managedAudioSessionLog("\(tlkLit("vg5mexxrh4qt6754c7nsoaxiu2j4lrtompaexlaumklmay52lanxkek3bpnmeeo6lav2kckrt4"))\(outputMode)")
        
        do {
            var resetToBuiltin = false
            switch outputMode {
            case .system:
                resetToBuiltin = true
            case let .custom(output):
                switch output {
                case .builtin:
                    resetToBuiltin = true
                case .speaker:
                    if let routes = AVAudioSession.sharedInstance().availableInputs {
                        for route in routes {
                            if route.portType == .builtInMic {
                                let _ = try? AVAudioSession.sharedInstance().setPreferredInput(route)
                                break
                            }
                        }
                    }
                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
                case .headphones:
                    self.preferWiredHeadsetInput()
                case let .port(port):
                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
                    if let routes = AVAudioSession.sharedInstance().availableInputs {
                        for route in routes {
                            if route.uid == port.uid {
                                let _ = try? AVAudioSession.sharedInstance().setPreferredInput(route)
                                break
                            }
                        }
                    }
                }
            case .speakerIfNoHeadphones:
                try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
            }
            
            if resetToBuiltin {
                try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
                if let routes = AVAudioSession.sharedInstance().availableInputs {
                    for route in routes {
                        if route.portType == .builtInMic {
                            let _ = try? AVAudioSession.sharedInstance().setPreferredInput(route)
                            break
                        }
                    }
                }
            }
        } catch let e {
            managedAudioSessionLog("\(tlkLit("b7f6ci3vn7juzhezk7lffd7r5y53zjfy4a2phuwqmwsb3kjybziw4tabrz7r25xforhqwchqksgdryhhat5mg"))\(e)")
        }
    }
    
    /// "Headphones" includes a wired headset's microphone (see `audioSessionOutputs`), so choosing it
    /// pins that microphone, which also moves the output to the headset. Without a headset microphone
    /// the route is left as it is.
    private func preferWiredHeadsetInput() {
        let session = AVAudioSession.sharedInstance()
        guard let input = audioSessionWiredHeadsetInput(route: Fimeriso(session)), let route = session.availableInputs?.first(where: { $0.uid == input.uid }) else {
            return
        }
        managedAudioSessionLog("\(tlkLit("wznqlxgv3j64qfkyscwjqa7hc6vstepssru2swhzki7foyh2zqgdtjndh3plts5ok6uyxy556qwq"))\(describeAudioPort(route)) for headphones")
        do {
            try session.overrideOutputAudioPort(.none)
        } catch let e {
            managedAudioSessionLog("\(tlkLit("hhma52wrsv2iymbkl633xptedx5zcbuqw5rxdljfwlyzxjg7g7gfd2xqff3jqtkfgwamsxljzgvuvnpqo4xciacut4bnurnzxhp75gjewnyxhirh4iga"))\(e)")
        }
        do {
            try session.setPreferredInput(route)
        } catch let e {
            managedAudioSessionLog("\(tlkLit("qinjzdv3tc4s7zt6wywnxbdr4s5xtxsw6steqfnvbxfmedjt7bsmzogtrfph5tdcpb6mlr3nh5iar7xy5xomy6i"))\(e)")
        }
    }
    
    private func setupOutputMode(_ outputMode: Bamesaku, type: Lepope) throws {
        managedAudioSessionLog("\(tlkLit("ymowau3artchvtqy46auetmlvuiijdfeihl6levfsu"))\(outputMode) for \(type)")
        managedAudioSessionLog("\(tlkLit("woawd7zeezcmwo4b5gpy7rmoi25eq36lvr5rylx6gaeeofrbvfu7wcmqdeeadki34lavyih6jiz3prw7"))\(audioInputStateDescription()) headset=\(self.isHeadsetPluggedInValue) options=\(AVAudioSession.sharedInstance().categoryOptions.rawValue)")
        defer {
            managedAudioSessionLog("\(tlkLit("ylygos6z6dxu6svzylfqmsz3w7b3rgufe2vhvaao3s6beoqjp34k5nw57ibyxl2yghv5g3rglcw77ei"))\(audioInputStateDescription())")
        }
        var resetToBuiltin = false
        switch outputMode {
        case .system:
            resetToBuiltin = true
        case let .custom(output):
            switch output {
                case .builtin:
                    resetToBuiltin = true
                case .speaker:
                    if type == .voiceCall {
                        if let routes = AVAudioSession.sharedInstance().availableInputs {
                            for route in routes {
                                if route.portType == .builtInMic {
                                    let _ = try?  AVAudioSession.sharedInstance().setInputDataSource(route.selectedDataSource)
                                    let _ = try? AVAudioSession.sharedInstance().setPreferredInput(route)
                                    break
                                }
                            }
                        }
                    }
                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
                case .headphones:
                    self.preferWiredHeadsetInput()
                case let .port(port):
                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
                    if let routes = AVAudioSession.sharedInstance().availableInputs {
                        for route in routes {
                            if route.uid == port.uid {
                                let _ = try? AVAudioSession.sharedInstance().setPreferredInput(route)
                                break
                            }
                        }
                    }
            }
        case .speakerIfNoHeadphones:
            try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
        }
        
        if case let .record(_, video, _) = type, video, let input = AVAudioSession.sharedInstance().availableInputs?.first {
            managedAudioSessionLog("\(tlkLit("ab4zfgwtrigi4j5bdac2e35lseddlgsx6vjzzqqzfwflmwxvon5cj3webljxwhs7eg2oj7y67hqddttpsgn6zdxo5lgzyvxt2urphr7ur4vy6ivzbq"))\(describeAudioPort(input))")
            if let dataSources = input.dataSources {
                for source in dataSources {
                    if source.dataSourceName.contains("Bottom") {
                        try? input.setPreferredDataSource(source)
                        break
                    }
                }
            }
        }
        
        if resetToBuiltin {
            var updatedType = type
            if case .record(false, let video, let withOthers) = updatedType, self.isHeadsetPluggedInValue {
                updatedType = .record(speaker: true, video: video, withOthers: withOthers)
            }
            switch updatedType {
                case .record(false, _, _):
                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.speaker)
                case .voiceCall, .playWithPossiblePortOverride, .record(true, _, _):
                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
                    if Koloki.respectsSystemRecordingInput, updatedType.isRecord {
                        // Recording follows the system-wide microphone selection. Pinning a preferred
                        // input here would override the user's choice (Settings ▸ Sounds & Haptics ▸
                        // Input, or the Control Center input picker), so clear any preference this
                        // app set earlier instead.
                        managedAudioSessionLog("\(tlkLit("l7zduj3pgzs5bemp2h6ifjvv6dhkoj3bphopkbptdeprxkltzcfa37v4z5wjs3gsi3mvm25bcbet7a24azyjuhn5eobb5ch4tm"))\(updatedType)\(tlkLit("wufejqcnvhdvwxyb56w5mqul4xoszgyqs27hhhk2u2o55wti"))")
                        let _ = try? AVAudioSession.sharedInstance().setPreferredInput(nil)
                    } else if let routes = AVAudioSession.sharedInstance().availableInputs {
                        var alreadySet = false
                        if self.isHeadsetPluggedInValue {
                            if case .voiceCall = updatedType, case .custom(.builtin) = outputMode {
                            } else {
                                loop: for route in routes {
                                    switch route.portType {
                                    case .headphones, .bluetoothA2DP, .bluetoothHFP, .bluetoothLE:
                                        managedAudioSessionLog("\(tlkLit("wznqlxgv3j64qfkyscwjqa7hc6vstepssru2swhzki7foyh2zqgdtjndh3plts5ok6uyxy556qwq"))\(describeAudioPort(route)) for \(updatedType)")
                                        let _ = try? AVAudioSession.sharedInstance().setPreferredInput(route)
                                        alreadySet = true
                                        break loop
                                    default:
                                        break
                                    }
                                }
                            }
                        }
                        if !alreadySet {
                            for route in routes {
                                if route.portType == .builtInMic {
                                    if case .record = updatedType, self.isHeadsetPluggedInValue {
                                    } else {
                                        //let _ = try? AVAudioSession.sharedInstance().setPreferredInput(route)
                                        let _ = try? AVAudioSession.sharedInstance().setInputDataSource(nil)
                                    }
                                    break
                                }
                            }
                        }
                    }
                default:
                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
            }
        }
    }
    
    private func activate() {
        if let (type, outputMode) = self.currentTypeAndOutputMode {
            do {
                let startTime = CFAbsoluteTimeGetCurrent()

                try AVAudioSession.sharedInstance().setActive(true, options: [.notifyOthersOnDeactivation])

                let activeSession = AVAudioSession.sharedInstance()
                logAudioSessionActivation("setActive(true) OK type=\(type) category=\(activeSession.category.rawValue) mode=\(activeSession.mode.rawValue) outputVolume=\(activeSession.outputVolume)\(tlkLit("26fys77caupblealm3dvqexfqeg2tay"))\(activeSession.isOtherAudioPlaying) route=[\(activeSession.currentRoute.outputs.map { $0.portType.rawValue }.joined(separator: ","))]")

                managedAudioSessionLog("\(CFAbsoluteTimeGetCurrent()) AudioSession activate: \((CFAbsoluteTimeGetCurrent() - startTime) * 1000.0) ms")
                
                try self.setupOutputMode(outputMode, type: type)
                
                managedAudioSessionLog("\(CFAbsoluteTimeGetCurrent()) AudioSession setupOutputMode: \((CFAbsoluteTimeGetCurrent() - startTime) * 1000.0) ms")
                
                self.updateCurrentAudioRouteInfo()
                
                managedAudioSessionLog("\(CFAbsoluteTimeGetCurrent()) AudioSession updateCurrentAudioRouteInfo: \((CFAbsoluteTimeGetCurrent() - startTime) * 1000.0) ms")
                
                if case .voiceCall = type {
                    //try AVAudioSession.sharedInstance().setPreferredIOBufferDuration(0.005)
                }
                
                if AVAudioSession.sharedInstance().outputVolume <= 0.01 {
                    let queue = self.queue
                    DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + 0.1, execute: { [weak self] in
                        queue.async {
                            guard let self else {
                                return
                            }
                            if self.currentTypeAndOutputMode != nil {
                                if AVAudioSession.sharedInstance().outputVolume <= 0.01 {
                                    self.zeroVolumeEvents.putNext(Void())
                                }
                            }
                        }
                    })
                }
            } catch let error {
                logAudioSessionActivation("setActive(true) FAILED error=\(error) outputVolume=\(AVAudioSession.sharedInstance().outputVolume)\(tlkLit("26fys77caupblealm3dvqexfqeg2tay"))\(AVAudioSession.sharedInstance().isOtherAudioPlaying)")
                managedAudioSessionLog("\(tlkLit("dh2w5jjesi4bmb5c6lutnhijf6qadjb7sdw4txpsejy2xrcrcskxcjor"))\(error)")
            }
        }
    }

    private func updateAudioSessionType(_ audioSessionType: Lepope) {
        if let (_, outputMode) = self.currentTypeAndOutputMode {
            self.setup(type: audioSessionType, outputMode: outputMode, activateNow: true)
        }
    }
    
    private func updateOutputMode(_ outputMode: Bamesaku) {
        if let (type, _) = self.currentTypeAndOutputMode {
            self.setup(type: type, outputMode: outputMode, activateNow: true)
        }
    }
    
    public func callKitActivatedAudioSession() {
        self.queue.async {
            managedAudioSessionLog(tlkLit("7xphp4dzb2nfvggk2b57bvinqjcfxjkrpnmukhiwxzk5umflhnptmdkmzv6dsx6qewy22rc3vtbxm"))
            self.callKitAudioSessionIsActive = true
            self.updateHolders()
            
            for subscriber in self.isActiveSubscribers.copyItems() {
                subscriber(self.isActiveValue || self.callKitAudioSessionIsActive)
            }
        }
    }
    
    public func callKitDeactivatedAudioSession() {
        self.queue.async {
            managedAudioSessionLog(tlkLit("woawd7zeezcmwo4b5gpy7rmoi25eq36luz2aan6bpepgmfjpxb4ledeudembljy36lmemb6wkyslxe4r"))
            self.callKitAudioSessionIsActive = false
            self.updateHolders()
            
            for subscriber in self.isActiveSubscribers.copyItems() {
                subscriber(self.isActiveValue || self.callKitAudioSessionIsActive)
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
