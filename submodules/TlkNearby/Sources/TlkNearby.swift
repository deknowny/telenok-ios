import Foundation

/// Messages without internet through phones nearby (OD-355): what the switch, the engine wrapper and the UI share.
///
/// One switch for both ways: a person who turns it on sends through phones nearby when there is no network, and their
/// phone relays for others within the engine's limits (garvis `mthell-engine-ffi/src/nearby.rs`).
public enum TlkNearby {
    /// The Bonjour service both phones publish and browse (no "Telegram" in it, OD-355 plan §5).
    public static let bonjourService = "_tlnr._tcp"
    /// The CoreBluetooth service of the relay; its one characteristic carries the advert.
    public static let bluetoothService = "6E1A0F2C-4B7D-4C1E-9F3A-7D2B5E8C4A10"
    public static let bluetoothAdvert = "6E1A0F2C-4B7D-4C1E-9F3A-7D2B5E8C4A11"

    /// Posted on the main queue whenever the switch changes (object: nil).
    public static let changedNotification = Notification.Name("TelenokNearbyChanged")
    /// Posted when the relay's state for the UI changes (neighbours seen, carrying, the allowance used up).
    public static let stateNotification = Notification.Name("TelenokNearbyState")

    private static let stateLock = NSLock()
    private static var throughNeighboursValue = false
    private static var simulatedValue: TlkNearbyStatus?
    private static var statusProviderValue: (() -> TlkNearbyStatus)?

    /// No network of its own and phones nearby carry it: the connection title says "Via nearby phone". Set by the
    /// engine wrapper; for the UI a simulated state (`simulate`) wins over it (the send path reads
    /// `isEngineThroughNeighbours`). Posts `stateNotification` on a change.
    public static var isThroughNeighbours: Bool {
        get {
            stateLock.lock()
            defer {
                stateLock.unlock()
            }
            return simulatedValue?.throughNeighbours ?? throughNeighboursValue
        }
        set {
            stateLock.lock()
            let changed = throughNeighboursValue != newValue
            throughNeighboursValue = newValue
            stateLock.unlock()
            if changed {
                postState()
            }
        }
    }

    /// The engine wrapper's own answer, never the simulated one: the send path marks a message "via nearby phone" only
    /// from this (a simulated state drives the UI, it never marks a real send).
    public static var isEngineThroughNeighbours: Bool {
        stateLock.lock()
        defer {
            stateLock.unlock()
        }
        return throughNeighboursValue
    }

    /// What the "Messages without internet" sheet shows: the simulated state when there is one, else the engine's
    /// (`statusProvider`), else the switch alone.
    public static var status: TlkNearbyStatus {
        stateLock.lock()
        let simulated = simulatedValue
        let provider = statusProviderValue
        let through = throughNeighboursValue
        stateLock.unlock()
        if let simulated {
            return simulated
        }
        if var status = provider?() {
            status.throughNeighbours = through
            return status
        }
        return TlkNearbyStatus(enabled: isEnabled(), throughNeighbours: through)
    }

    /// Set by the engine wrapper: reads the relay's counters (`mt_relay_status`) and the phones it sees. Any thread.
    public static var statusProvider: (() -> TlkNearbyStatus)? {
        get {
            stateLock.lock()
            defer {
                stateLock.unlock()
            }
            return statusProviderValue
        }
        set {
            stateLock.lock()
            statusProviderValue = newValue
            stateLock.unlock()
        }
    }

    /// A state that does not come from the radios: the demo account (no second phone, no network) and the DEBUG
    /// simulator hook set it; nil hands the state back to the engine. The chat list and chat titles and the sheet's
    /// counters follow it; it never marks a send (the demo marks its messages with `markSentThroughPhoneNearby`).
    public static func simulate(_ status: TlkNearbyStatus?) {
        stateLock.lock()
        let changed = simulatedValue != status
        simulatedValue = status
        stateLock.unlock()
        if changed {
            postState()
        }
    }

    public static var isSimulated: Bool {
        stateLock.lock()
        defer {
            stateLock.unlock()
        }
        return simulatedValue != nil
    }

    /// The engine's counters moved (the ledger, the allowance): the sheet reads `status` again.
    public static func statusChanged() {
        postState()
    }

    private static func postState() {
        let post = {
            NotificationCenter.default.post(name: stateNotification, object: nil)
        }
        if Thread.isMainThread {
            post()
        } else {
            DispatchQueue.main.async(execute: post)
        }
    }

    private static let enabledKey = "telenok.nearby.enabled.v1"
    private static let nodeKey = "telenok.nearby.node.v1"
    private static let ledgerKey = "telenok.nearby.ledger.v1"
    private static let noticeShownKey = "telenok.nearby.noticeSeen.v1"

    /// Off until the person turns it on (the chat list notice, then the sheet's button, or Data and Storage).
    public static func isEnabled(_ defaults: UserDefaults = .standard) -> Bool {
        return defaults.bool(forKey: enabledKey)
    }

    public static func setEnabled(_ enabled: Bool, _ defaults: UserDefaults = .standard) {
        if defaults.object(forKey: enabledKey) as? Bool == enabled {
            return
        }
        defaults.set(enabled, forKey: enabledKey)
        let post = {
            NotificationCenter.default.post(name: changedNotification, object: nil)
        }
        if Thread.isMainThread {
            post()
        } else {
            DispatchQueue.main.async(execute: post)
        }
    }

    /// Whether the person ever turned it on: the chat list notice stays away after that, also when it was turned off
    /// in Settings later.
    public static func wasEverEnabled(_ defaults: UserDefaults = .standard) -> Bool {
        return defaults.object(forKey: enabledKey) != nil
    }

    /// This device's node id: random, kept, never 0, not tied to the account.
    public static func nodeId(_ defaults: UserDefaults = .standard) -> UInt64 {
        if let text = defaults.string(forKey: nodeKey), let value = UInt64(text, radix: 16), value != 0 {
            return value
        }
        var value: UInt64 = 0
        while value == 0 {
            value = UInt64.random(in: 1 ... UInt64.max)
        }
        defaults.set(String(value, radix: 16), forKey: nodeKey)
        return value
    }

    public static func ledger(_ defaults: UserDefaults = .standard) -> Data? {
        return defaults.data(forKey: ledgerKey)
    }

    public static func storeLedger(_ data: Data, _ defaults: UserDefaults = .standard) {
        defaults.set(data, forKey: ledgerKey)
    }

    /// The engine's name of a neighbour in `MTStreamTarget.host`: its node id in 16 hex digits.
    public static func peerName(_ node: UInt64) -> String {
        let hex = String(node, radix: 16)
        return String(repeating: "0", count: max(0, 16 - hex.count)) + hex
    }

    public static func node(fromPeerName name: String) -> UInt64? {
        guard name.count == 16, let value = UInt64(name, radix: 16), value != 0 else {
            return nil
        }
        return value
    }
}

/// The mark "via nearby phone" on an outgoing message (OD-355): the pure rules TelegramCore and the chat bubble apply,
/// kept here so they are host-tested.
public enum TlkNearbyMark {
    /// The launch argument of the simulator hook that marks the newest outgoing message of a chat when it opens (the
    /// demo's screenshots; DEBUG builds and the simulator only).
    public static let launchArgument = "--telenok-nearby-mark-outgoing"

    /// Whether a send the server confirms now keeps the mark: an outgoing message, not marked yet, confirmed while the
    /// engine itself says phones nearby carry this phone (`TlkNearby.isEngineThroughNeighbours`).
    public static func appliesToConfirmedSend(incoming: Bool, alreadyMarked: Bool, engineThroughNeighbours: Bool) -> Bool {
        return engineThroughNeighbours && !incoming && !alreadyMarked
    }

    /// Whether a message that arrives now keeps the mark: an incoming one in a conversation (a person's chat or a
    /// group, not a channel's post), not marked yet, arriving while the engine itself says phones nearby carry this
    /// phone. The person sees both ways went through the phone nearby.
    public static func appliesToReceived(incoming: Bool, channelPost: Bool, alreadyMarked: Bool, engineThroughNeighbours: Bool) -> Bool {
        return engineThroughNeighbours && incoming && !channelPost && !alreadyMarked
    }

    /// The mark is local: a server update of the message (an edit, a reaction, a refetch) never carries it, so the
    /// previous copy's mark goes over to the updated attributes unless they have it already.
    public static func keep<Attribute>(previous: [Attribute], updated: inout [Attribute], isMark: (Attribute) -> Bool) {
        if let mark = previous.first(where: isMark), !updated.contains(where: isMark) {
            updated.append(mark)
        }
    }

    /// The bubble's status text: the mark before the time, as "edited" stands there (and Messages says "Sent via
    /// Satellite"); not on a scheduled message.
    public static func statusText(_ dateText: String, mark: String, marked: Bool, scheduled: Bool) -> String {
        if marked && !scheduled {
            return "\(mark) \(dateText)"
        }
        return dateText
    }
}

/// The state the UI shows (OD-355): the switch, whether neighbours carry this phone now, how many phones are around and
/// today's relay counters (`MTRelayStatus`: `given`, `taken`, `allowance`, UTC day).
public struct TlkNearbyStatus: Equatable {
    public var enabled: Bool
    /// No network of its own, phones nearby carry it.
    public var throughNeighbours: Bool
    /// Phones with Telenok the radios see now, with or without a route.
    public var phones: Int
    /// Bytes this phone carried for others today.
    public var relayed: UInt64
    /// Bytes this phone sent through others today.
    public var sent: UInt64
    /// Bytes it may still send through others today.
    public var allowance: UInt64

    public init(enabled: Bool, throughNeighbours: Bool, phones: Int = 0, relayed: UInt64 = 0, sent: UInt64 = 0, allowance: UInt64 = 0) {
        self.enabled = enabled
        self.throughNeighbours = throughNeighbours
        self.phones = phones
        self.relayed = relayed
        self.sent = sent
        self.allowance = allowance
    }

    /// The launch argument of the simulator hook: `--telenok-nearby-simulate phones=2,relayed=1468006,sent=24576,
    /// allowance=5218304[,through=0]`. Values left out stay 0 (`through` stays on); a malformed value gives nil.
    public static let launchArgument = "--telenok-nearby-simulate"

    public init?(launchValue: String) {
        self.init(enabled: true, throughNeighbours: true)
        for pair in launchValue.split(separator: ",") {
            let parts = pair.split(separator: "=", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            guard parts.count == 2, let value = UInt64(parts[1]) else {
                return nil
            }
            switch parts[0] {
            case "phones":
                self.phones = Int(clamping: value)
            case "relayed":
                self.relayed = value
            case "sent":
                self.sent = value
            case "allowance":
                self.allowance = value
            case "through":
                self.throughNeighbours = value != 0
            default:
                return nil
            }
        }
    }

    /// The value after `launchArgument` in `arguments`, parsed; nil without it.
    public static func fromLaunchArguments(_ arguments: [String]) -> TlkNearbyStatus? {
        guard let index = arguments.firstIndex(of: launchArgument), index + 1 < arguments.count else {
            return nil
        }
        return TlkNearbyStatus(launchValue: arguments[index + 1])
    }
}

/// What a phone tells the phones around: its node id and its distance to the internet. The same 12 bytes go into the
/// Bonjour TXT record (`a`, hex) and the Bluetooth characteristic, plus the L2CAP channel there.
public struct TlkNearbyAdvert: Equatable {
    public static let noRoute: UInt8 = 255

    public var node: UInt64
    /// 0: its own network; 1: through a neighbour; 255: none.
    public var distance: UInt8
    /// The Bluetooth L2CAP channel it listens on (0: none).
    public var psm: UInt16

    public init(node: UInt64, distance: UInt8, psm: UInt16 = 0) {
        self.node = node
        self.distance = distance
        self.psm = psm
    }

    public func encoded() -> Data {
        var data = Data()
        data.append(1)
        var node = self.node.littleEndian
        withUnsafeBytes(of: &node) { data.append(contentsOf: $0) }
        data.append(self.distance)
        var psm = self.psm.littleEndian
        withUnsafeBytes(of: &psm) { data.append(contentsOf: $0) }
        return data
    }

    public init?(_ data: Data) {
        let bytes = [UInt8](data)
        guard bytes.count >= 10, bytes[0] == 1 else {
            return nil
        }
        var node: UInt64 = 0
        for index in 0 ..< 8 {
            node |= UInt64(bytes[1 + index]) << (8 * UInt64(index))
        }
        guard node != 0 else {
            return nil
        }
        self.node = node
        self.distance = bytes[9]
        self.psm = bytes.count >= 12 ? UInt16(bytes[10]) | (UInt16(bytes[11]) << 8) : 0
    }

    public var hex: String {
        return self.encoded().map { String(format: "%02x", $0) }.joined()
    }

    public init?(hex: String) {
        var data = Data()
        var index = hex.startIndex
        while index < hex.endIndex {
            let next = hex.index(index, offsetBy: 2, limitedBy: hex.endIndex) ?? hex.endIndex
            guard let byte = UInt8(hex[index ..< next], radix: 16) else {
                return nil
            }
            data.append(byte)
            index = next
        }
        self.init(data)
    }
}

/// The neighbours both radios see, merged by node id; one not heard for `lifetime` is gone.
public struct TlkNearbyPeers {
    public enum Link: Int, Comparable {
        case bluetooth = 0
        /// Wi-Fi peer-to-peer (AWDL) or the same Wi-Fi: much faster.
        case wifi = 1

        public static func < (lhs: Link, rhs: Link) -> Bool {
            return lhs.rawValue < rhs.rawValue
        }
    }

    public struct Peer: Equatable {
        public var node: UInt64
        public var distance: UInt8
        public var links: Set<Int>
        public var seen: Double

        /// For the engine's race: Wi-Fi over Bluetooth.
        public var quality: UInt8 {
            return self.links.contains(Link.wifi.rawValue) ? 200 : 60
        }
    }

    public let me: UInt64
    public let lifetime: Double
    public private(set) var peers: [UInt64: Peer] = [:]

    public init(me: UInt64, lifetime: Double = 30.0) {
        self.me = me
        self.lifetime = lifetime
    }

    /// `true` when what the engine should hear changed.
    @discardableResult
    public mutating func saw(_ advert: TlkNearbyAdvert, over link: Link, at time: Double) -> Bool {
        guard advert.node != self.me else {
            return false
        }
        var peer = self.peers[advert.node] ?? Peer(node: advert.node, distance: advert.distance, links: [], seen: time)
        let before = self.peers[advert.node]
        peer.distance = advert.distance
        peer.links.insert(link.rawValue)
        peer.seen = time
        self.peers[advert.node] = peer
        return before?.distance != peer.distance || before?.links != peer.links
    }

    @discardableResult
    public mutating func lost(_ node: UInt64, over link: Link) -> Bool {
        guard var peer = self.peers[node] else {
            return false
        }
        peer.links.remove(link.rawValue)
        if peer.links.isEmpty {
            self.peers[node] = nil
        } else {
            self.peers[node] = peer
        }
        return true
    }

    @discardableResult
    public mutating func expire(at time: Double) -> Bool {
        let before = self.peers.count
        self.peers = self.peers.filter { time - $0.value.seen <= self.lifetime }
        return before != self.peers.count
    }

    /// The ones that lead somewhere, nearest first.
    public var routes: [Peer] {
        return self.peers.values
            .filter { $0.distance != TlkNearbyAdvert.noRoute }
            .sorted { ($0.distance, 255 - $0.quality, $0.node) < ($1.distance, 255 - $1.quality, $1.node) }
    }
}

/// What the engine is told from the device's path, the switch and the neighbours.
public struct TlkNearbyAvailability: Equatable {
    /// `mt_engine_set_network_available`.
    public var networkAvailable: Bool
    /// `mt_engine_set_nearby(internet:)`.
    public var internet: Bool
    /// The connection title says "Via nearby phone".
    public var throughNeighbours: Bool

    public init(pathSatisfied: Bool, enabled: Bool, routes: Int) {
        let neighbours = enabled && !pathSatisfied && routes > 0
        self.networkAvailable = pathSatisfied || neighbours
        self.internet = pathSatisfied
        self.throughNeighbours = neighbours
    }
}

/// The pure state of the nearby link's radios, so the restart logic can be host-tested without the iOS-only Wi-Fi
/// listener and CoreBluetooth. The engine wrapper (`RustNearbyLink`) drives the real radios; this only says what
/// should happen next. iOS suspends the radios in the background and never revives them, so the engine wrapper must
/// rebuild them on a foreground return or when the listener dies — otherwise the relay phone stays undiscoverable
/// until the app is restarted (OD-355).
public enum NearbyLinkState: Equatable {
    /// The switch is off: the radios are down.
    case stopped
    /// The switch is on and the radios are up.
    case running
    /// The switch is on but iOS suspended the radios in the background; a foreground return must rebuild them.
    case needsRestart

    public enum Action: Equatable {
        case none
        case start
        case restart
        case stop
    }

    /// The switch turned on (or the link started).
    public mutating func onStart() -> Action {
        guard self == .stopped else {
            return .none
        }
        self = .running
        return .start
    }

    /// The app went to the background: while running, the radios are now suspended and will need a rebuild.
    public mutating func onBackground() -> Action {
        guard self == .running else {
            return .none
        }
        self = .needsRestart
        return .none
    }

    /// Back in the foreground: while on, rebuild the radios so the phone is discoverable again.
    public mutating func onForeground() -> Action {
        switch self {
        case .stopped:
            return .none
        case .running, .needsRestart:
            self = .running
            return .restart
        }
    }

    /// The Wi-Fi listener died on its own (iOS failed or cancelled it): rebuild while on.
    public mutating func onListenerFailed() -> Action {
        switch self {
        case .stopped:
            return .none
        case .running, .needsRestart:
            self = .running
            return .restart
        }
    }

    /// The switch turned off: the radios go down.
    public mutating func onStop() -> Action {
        guard self != .stopped else {
            return .none
        }
        self = .stopped
        return .stop
    }
}
