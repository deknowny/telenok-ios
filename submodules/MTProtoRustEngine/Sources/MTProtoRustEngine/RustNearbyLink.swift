#if os(iOS)
import Foundation
import Network
import CoreBluetooth
import MTHellEngineFFI
import TlkNearby

/// The air between Telenoks nearby (OD-355, garvis docs/telenok/offline-relay.md §3): finds the phones around and
/// carries the engine's streams to them. The engine speaks the relay protocol and MTProxy inside; this only moves bytes.
///
/// - Wi-Fi: a Bonjour service (`TlkNearby.bonjourService`) published and browsed with peer-to-peer (AWDL) on, so two
///   iPhones find each other without a common network; the advert rides in the TXT record. Fast, needs Telenok open.
/// - Bluetooth LE: a peripheral with our service, whose characteristic is the advert (node, distance, L2CAP channel),
///   and a central that scans for it. A stream is an L2CAP channel. Slow, but the only radio iOS keeps for an app in
///   the background (`bluetooth-central`, `bluetooth-peripheral`).
///
/// Outgoing streams (`MTStreamCarrierNearby`, host = the neighbour's node id) go by Wi-Fi when the neighbour is seen
/// there, by Bluetooth otherwise. Every incoming one goes to `mt_relay_accept`. Not in the simulator: Bluetooth and
/// AWDL are device-only; Bonjour over the Mac's network works there.
final class RustNearbyLink: NSObject {
    private let engine: OpaquePointer
    private let queue = DispatchQueue(label: "me.telenok.MTProtoRust.nearby")
    private let node: UInt64
    /// Called on the link's queue with the routes whenever the neighbours change.
    var peersChanged: (([TlkNearbyPeers.Peer]) -> Void)?
    /// Called on the link's queue with how many phones with Telenok it sees (any distance), for the sheet's counter.
    var neighboursSeen: ((Int) -> Void)?
    /// A neighbour's stream the engine took (`mt_relay_accept`): the runtime routes the engine's writes for it here.
    var streamAccepted: ((UInt64) -> Void)?

    private var peers: TlkNearbyPeers
    private var advert: TlkNearbyAdvert
    private var running = false

    // Wi-Fi.
    private var listener: NWListener?
    private var browser: NWBrowser?
    private var endpoints: [UInt64: NWEndpoint] = [:]

    // Bluetooth.
    private var central: CBCentralManager?
    private var peripheralManager: CBPeripheralManager?
    private var advertCharacteristic: CBMutableCharacteristic?
    private var psm: CBL2CAPPSM = 0
    private var discovered: [UUID: CBPeripheral] = [:]
    private var bluetoothNodes: [UUID: TlkNearbyAdvert] = [:]
    private var readAt: [UUID: Double] = [:]
    /// Streams waiting for their Bluetooth channel, by peripheral.
    private var pendingChannels: [UUID: [UInt64]] = [:]

    // Streams by the engine's id.
    private var streams: [UInt64: Link] = [:]
    private var expiryTimer: DispatchSourceTimer?

    private enum Link {
        case wifi(NWConnection)
        case bluetooth(ChannelPipe)
    }

    init(engine: OpaquePointer, node: UInt64) {
        self.engine = engine
        self.node = node
        self.peers = TlkNearbyPeers(me: node)
        self.advert = TlkNearbyAdvert(node: node, distance: TlkNearbyAdvert.noRoute)
        super.init()
    }

    /// Starts both radios. iOS asks for Bluetooth and the local network on the first start: the sheet's button calls it
    /// on screen for that reason (OD-355 plan §5, TN3179).
    func start() {
        self.queue.async { [weak self] in
            guard let self, !self.running else {
                return
            }
            self.running = true
            self.startWifi()
            self.central = CBCentralManager(delegate: self, queue: self.queue, options: [CBCentralManagerOptionShowPowerAlertKey: false])
            self.peripheralManager = CBPeripheralManager(delegate: self, queue: self.queue, options: nil)
            let timer = DispatchSource.makeTimerSource(queue: self.queue)
            timer.schedule(deadline: .now() + 10.0, repeating: 10.0)
            timer.setEventHandler { [weak self] in
                self?.expire()
            }
            timer.resume()
            self.expiryTimer = timer
            rustEngineImportantLog("[MTHell] nearby: on")
        }
    }

    func stop() {
        self.queue.async {
            guard self.running else {
                return
            }
            self.running = false
            self.teardownWifi()
            self.central?.stopScan()
            self.central = nil
            self.peripheralManager?.stopAdvertising()
            if self.psm != 0 {
                self.peripheralManager?.unpublishL2CAPChannel(self.psm)
            }
            self.peripheralManager = nil
            self.expiryTimer?.cancel()
            self.expiryTimer = nil
            for stream in Array(self.streams.keys) {
                self.fail(stream: stream, error: "nearby off")
            }
            self.peers = TlkNearbyPeers(me: self.node)
            self.endpoints = [:]
            self.discovered = [:]
            self.bluetoothNodes = [:]
            self.peersChanged?([])
            self.neighboursSeen?(0)
            rustEngineImportantLog("[MTHell] nearby: off")
        }
    }

    /// Drops the Wi-Fi listener and browser without a restart: the handler is cleared before the cancel, so an
    /// intentional teardown (off or refresh) is not mistaken for an unexpected failure that should rearm.
    private func teardownWifi() {
        self.listener?.stateUpdateHandler = nil
        self.listener?.cancel()
        self.listener = nil
        self.browser?.cancel()
        self.browser = nil
    }

    /// The Wi-Fi listener died on its own (iOS failed/cancelled it): bring it back while the switch is on.
    private func restartWifi() {
        self.queue.async {
            guard self.running else {
                return
            }
            self.teardownWifi()
            self.startWifi()
        }
    }

    /// Back in the foreground after iOS suspended the radios in the background: rebuild the Wi-Fi listener and browser
    /// and re-arm the Bluetooth advertiser, so the phone is discoverable again without an app restart (OD-355).
    func refresh() {
        self.queue.async {
            guard self.running else {
                return
            }
            self.teardownWifi()
            self.startWifi()
            self.publishPeripheral()
            rustEngineImportantLog("[MTHell] nearby: refresh")
        }
    }

    /// (Re)publishes the Bluetooth service, advert characteristic and L2CAP channel and starts advertising.
    private func publishPeripheral() {
        guard let peripheral = self.peripheralManager, peripheral.state == .poweredOn, self.running else {
            return
        }
        let characteristic = CBMutableCharacteristic(type: CBUUID(string: TlkNearby.bluetoothAdvert), properties: [.read, .notify], value: nil, permissions: [.readable])
        let service = CBMutableService(type: CBUUID(string: TlkNearby.bluetoothService), primary: true)
        service.characteristics = [characteristic]
        peripheral.removeAllServices()
        peripheral.add(service)
        self.advertCharacteristic = characteristic
        if self.psm == 0 {
            peripheral.publishL2CAPChannel(withEncryption: false)
        }
        peripheral.startAdvertising([CBAdvertisementDataServiceUUIDsKey: [CBUUID(string: TlkNearby.bluetoothService)]])
    }

    /// This phone's distance to the internet changed (its path, or its neighbours): the adverts follow.
    func setDistance(_ distance: UInt8) {
        self.queue.async {
            guard self.advert.distance != distance else {
                return
            }
            self.advert.distance = distance
            self.publishAdvert()
        }
    }

    // MARK: Streams

    /// The engine's stream to a neighbour (`MTStreamCarrierNearby`).
    func open(stream: UInt64, peer: String) {
        self.queue.async {
            guard self.running, let node = TlkNearby.node(fromPeerName: peer) else {
                self.report(stream: stream, error: "no such neighbour")
                return
            }
            if let endpoint = self.endpoints[node] {
                rustEngineImportantLog("[MTHell] nearby: open stream=\(stream) via wifi \(peer)")
                let connection = NWConnection(to: endpoint, using: RustNearbyLink.parameters())
                self.attach(stream: stream, connection: connection, opened: true)
            } else if let (identifier, peripheral) = self.bluetoothNodes.first(where: { $0.value.node == node }).flatMap({ entry in self.discovered[entry.key].map { (entry.key, $0) } }) {
                rustEngineImportantLog("[MTHell] nearby: open stream=\(stream) via bt \(peer)")
                self.pendingChannels[identifier, default: []].append(stream)
                if peripheral.state == .connected, let psm = self.bluetoothNodes[identifier]?.psm, psm != 0 {
                    peripheral.openL2CAPChannel(CBL2CAPPSM(psm))
                } else {
                    self.central?.connect(peripheral, options: nil)
                }
            } else {
                rustEngineImportantLog("[MTHell] nearby: open FAIL stream=\(stream): no route to \(peer)")
                self.report(stream: stream, error: "the neighbour is gone")
            }
        }
    }

    func write(stream: UInt64, data: Data) {
        self.queue.async { [weak self] in
            guard let self else {
                return
            }
            switch self.streams[stream] {
            case let .wifi(connection):
                let count = data.count
                connection.send(content: data, completion: .contentProcessed { [weak self] error in
                    guard let self else {
                        return
                    }
                    if let error {
                        self.fail(stream: stream, error: "\(error)")
                    } else {
                        mt_stream_sent(self.engine, stream, count)
                    }
                })
            case let .bluetooth(pipe):
                pipe.write(data)
            case .none:
                break
            }
        }
    }

    func close(stream: UInt64) {
        self.queue.async {
            switch self.streams.removeValue(forKey: stream) {
            case let .wifi(connection):
                connection.cancel()
            case let .bluetooth(pipe):
                pipe.close()
            case .none:
                break
            }
        }
    }

    func resume(stream: UInt64) {
        self.queue.async {
            switch self.streams[stream] {
            case let .wifi(connection):
                self.receive(stream: stream, connection: connection)
            case let .bluetooth(pipe):
                pipe.resume()
            case .none:
                break
            }
        }
    }

    private func report(stream: UInt64, error: String?) {
        let text = error ?? ""
        text.withCString { pointer in
            mt_stream_closed(self.engine, stream, MTString(data: pointer, length: strlen(pointer)))
        }
    }

    private func fail(stream: UInt64, error: String) {
        switch self.streams.removeValue(forKey: stream) {
        case let .wifi(connection):
            connection.cancel()
        case let .bluetooth(pipe):
            pipe.close()
        case .none:
            break
        }
        self.report(stream: stream, error: error)
    }

    /// A neighbour opened a stream to this phone: the engine reads its hello and relays it.
    private func accept(from name: String) -> UInt64? {
        let id = name.withCString { pointer in
            mt_relay_accept(self.engine, MTString(data: pointer, length: strlen(pointer)))
        }
        if id == 0 {
            rustEngineImportantLog("[MTHell] nearby: relay REFUSED (\(name))")
            return nil
        }
        rustEngineImportantLog("[MTHell] nearby: relay accepted stream=\(id) (\(name))")
        self.streamAccepted?(id)
        return id
    }

    // MARK: Wi-Fi

    private static func parameters() -> NWParameters {
        let tcp = NWProtocolTCP.Options()
        tcp.noDelay = true
        tcp.connectionTimeout = 10
        let parameters = NWParameters(tls: nil, tcp: tcp)
        parameters.includePeerToPeer = true
        return parameters
    }

    private func startWifi() {
        do {
            let listener = try NWListener(using: RustNearbyLink.parameters())
            listener.service = self.bonjourService()
            listener.newConnectionHandler = { [weak self] connection in
                guard let self else {
                    connection.cancel()
                    return
                }
                guard self.running, let stream = self.accept(from: "wifi") else {
                    connection.cancel()
                    return
                }
                self.attach(stream: stream, connection: connection, opened: false)
            }
            listener.stateUpdateHandler = { [weak self] state in
                switch state {
                case let .failed(error):
                    rustEngineImportantLog("[MTHell] nearby: listener failed: \(error)")
                    self?.restartWifi()
                case .cancelled:
                    rustEngineImportantLog("[MTHell] nearby: listener cancelled")
                    self?.restartWifi()
                case let .waiting(error):
                    rustEngineImportantLog("[MTHell] nearby: listener waiting: \(error)")
                default:
                    break
                }
            }
            listener.start(queue: self.queue)
            self.listener = listener
        } catch {
            rustEngineImportantLog("[MTHell] nearby: no listener: \(error)")
        }
        let parameters = NWParameters()
        parameters.includePeerToPeer = true
        let browser = NWBrowser(for: .bonjourWithTXTRecord(type: TlkNearby.bonjourService, domain: nil), using: parameters)
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            self?.browsed(results)
        }
        browser.start(queue: self.queue)
        self.browser = browser
    }

    private func bonjourService() -> NWListener.Service {
        var txt = NWTXTRecord()
        txt["a"] = self.advert.hex
        return NWListener.Service(type: TlkNearby.bonjourService, txtRecord: txt)
    }

    private func browsed(_ results: Set<NWBrowser.Result>) {
        var seen: [UInt64: NWEndpoint] = [:]
        var changed = false
        let now = ProcessInfo.processInfo.systemUptime
        for result in results {
            guard case let .bonjour(txt) = result.metadata, let hex = txt["a"], let advert = TlkNearbyAdvert(hex: hex), advert.node != self.node else {
                continue
            }
            seen[advert.node] = result.endpoint
            if self.peers.saw(advert, over: .wifi, at: now) {
                changed = true
                rustEngineImportantLog("[MTHell] nearby: wifi peer \(TlkNearby.peerName(advert.node)) d=\(advert.distance)")
            }
        }
        for node in self.endpoints.keys where seen[node] == nil {
            if self.peers.lost(node, over: .wifi) {
                changed = true
                rustEngineImportantLog("[MTHell] nearby: wifi peer \(TlkNearby.peerName(node)) lost")
            }
        }
        self.endpoints = seen
        if changed {
            rustEngineImportantLog("[MTHell] nearby: wifi peers=\(self.peers.routes.count) seen=\(seen.count)")
            self.notifyPeers()
        }
    }

    private func attach(stream: UInt64, connection: NWConnection, opened: Bool) {
        self.streams[stream] = .wifi(connection)
        var reported = !opened
        connection.stateUpdateHandler = { [weak self] state in
            guard let self, case let .wifi(current)? = self.streams[stream], current === connection else {
                return
            }
            switch state {
            case .ready:
                if !reported {
                    reported = true
                    rustEngineImportantLog("[MTHell] nearby: wifi stream=\(stream) ready")
                    mt_stream_opened(self.engine, stream)
                }
                self.receive(stream: stream, connection: connection)
            case let .failed(error):
                rustEngineImportantLog("[MTHell] nearby: wifi stream=\(stream) failed: \(error)")
                self.fail(stream: stream, error: "\(error)")
            case let .waiting(error):
                rustEngineImportantLog("[MTHell] nearby: wifi stream=\(stream) waiting: \(error)")
                self.fail(stream: stream, error: "\(error)")
            case .cancelled:
                self.streams[stream] = nil
                self.report(stream: stream, error: nil)
            default:
                break
            }
        }
        connection.start(queue: self.queue)
    }

    private func receive(stream: UInt64, connection: NWConnection) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 64 * 1024) { [weak self] content, _, isComplete, error in
            guard let self, case let .wifi(current)? = self.streams[stream], current === connection else {
                return
            }
            var more = true
            if let content, !content.isEmpty {
                more = content.withUnsafeBytes { bytes -> Bool in
                    mt_stream_received(self.engine, stream, MTBytes(data: bytes.baseAddress?.assumingMemoryBound(to: UInt8.self), length: bytes.count)) != 0
                }
            }
            if let error {
                self.fail(stream: stream, error: "\(error)")
            } else if isComplete {
                self.streams[stream] = nil
                connection.cancel()
                self.report(stream: stream, error: nil)
            } else if more {
                self.receive(stream: stream, connection: connection)
            }
        }
    }

    // MARK: Adverts

    private func publishAdvert() {
        guard self.running else {
            return
        }
        self.listener?.service = self.bonjourService()
        if let characteristic = self.advertCharacteristic, let manager = self.peripheralManager {
            var advert = self.advert
            advert.psm = UInt16(self.psm)
            manager.updateValue(advert.encoded(), for: characteristic, onSubscribedCentrals: nil)
        }
    }

    private func notifyPeers() {
        self.peersChanged?(self.peers.routes)
        self.neighboursSeen?(self.peers.peers.count)
    }

    private func expire() {
        let now = ProcessInfo.processInfo.systemUptime
        for (identifier, peripheral) in self.discovered where peripheral.state == .disconnected {
            if now - (self.readAt[identifier] ?? 0) > 15.0, self.pendingChannels[identifier] == nil {
                // Re-read the advert now and then: its distance moves.
                self.central?.connect(peripheral, options: nil)
            }
        }
        var gone = false
        // Bluetooth neighbours are kept alive by their reads; Wi-Fi ones by the browser.
        for (node, _) in self.peers.peers where self.endpoints[node] != nil {
            self.peers.saw(TlkNearbyAdvert(node: node, distance: self.peers.peers[node]?.distance ?? TlkNearbyAdvert.noRoute), over: .wifi, at: now)
        }
        if self.peers.expire(at: now) {
            gone = true
        }
        if gone {
            self.notifyPeers()
        }
    }
}

// MARK: Bluetooth central: find neighbours, read their advert, open channels to them.

extension RustNearbyLink: CBCentralManagerDelegate, CBPeripheralDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        rustEngineImportantLog("[MTHell] nearby: bluetooth central state=\(central.state.rawValue)")
        if central.state == .unauthorized {
            rustEngineImportantLog("[MTHell] nearby: bluetooth DENIED")
        }
        guard central.state == .poweredOn, self.running else {
            return
        }
        central.scanForPeripherals(withServices: [CBUUID(string: TlkNearby.bluetoothService)], options: nil)
    }

    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String: Any], rssi RSSI: NSNumber) {
        guard self.discovered[peripheral.identifier] == nil else {
            return
        }
        rustEngineImportantLog("[MTHell] nearby: bt discovered \(peripheral.identifier) rssi=\(RSSI)")
        self.discovered[peripheral.identifier] = peripheral
        peripheral.delegate = self
        central.connect(peripheral, options: nil)
    }

    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        if let advert = self.bluetoothNodes[peripheral.identifier], advert.psm != 0, self.pendingChannels[peripheral.identifier] != nil {
            peripheral.openL2CAPChannel(CBL2CAPPSM(advert.psm))
        } else {
            peripheral.discoverServices([CBUUID(string: TlkNearby.bluetoothService)])
        }
    }

    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        self.failPending(peripheral.identifier, error: "bluetooth connect failed")
    }

    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        self.failPending(peripheral.identifier, error: "bluetooth disconnected")
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let service = peripheral.services?.first(where: { $0.uuid == CBUUID(string: TlkNearby.bluetoothService) }) else {
            self.central?.cancelPeripheralConnection(peripheral)
            return
        }
        peripheral.discoverCharacteristics([CBUUID(string: TlkNearby.bluetoothAdvert)], for: service)
    }

    func peripheral(_ peripheral: CBPeripheral, didDiscoverCharacteristicsFor service: CBService, error: Error?) {
        guard let characteristic = service.characteristics?.first(where: { $0.uuid == CBUUID(string: TlkNearby.bluetoothAdvert) }) else {
            self.central?.cancelPeripheralConnection(peripheral)
            return
        }
        peripheral.readValue(for: characteristic)
    }

    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        let identifier = peripheral.identifier
        self.readAt[identifier] = ProcessInfo.processInfo.systemUptime
        guard let value = characteristic.value, let advert = TlkNearbyAdvert(value), advert.node != self.node else {
            self.central?.cancelPeripheralConnection(peripheral)
            return
        }
        self.bluetoothNodes[identifier] = advert
        rustEngineImportantLog("[MTHell] nearby: bt advert \(TlkNearby.peerName(advert.node)) d=\(advert.distance) psm=\(advert.psm)")
        if self.peers.saw(advert, over: .bluetooth, at: ProcessInfo.processInfo.systemUptime) {
            self.notifyPeers()
        }
        if self.pendingChannels[identifier] != nil, advert.psm != 0 {
            peripheral.openL2CAPChannel(CBL2CAPPSM(advert.psm))
        } else if self.pendingChannels[identifier] == nil {
            // Only the advert was wanted: the radio is not held.
            self.central?.cancelPeripheralConnection(peripheral)
        }
    }

    func peripheral(_ peripheral: CBPeripheral, didOpen channel: CBL2CAPChannel?, error: Error?) {
        let identifier = peripheral.identifier
        guard var waiting = self.pendingChannels[identifier], !waiting.isEmpty else {
            return
        }
        let stream = waiting.removeFirst()
        self.pendingChannels[identifier] = waiting.isEmpty ? nil : waiting
        guard let channel else {
            rustEngineImportantLog("[MTHell] nearby: l2cap FAIL stream=\(stream): \(error.map { "\($0)" } ?? "no channel")")
            self.report(stream: stream, error: "no bluetooth channel: \(error.map { "\($0)" } ?? "")")
            return
        }
        rustEngineImportantLog("[MTHell] nearby: l2cap open stream=\(stream)")
        self.streams[stream] = .bluetooth(ChannelPipe(channel: channel, engine: self.engine, stream: stream, queue: self.queue, closed: { [weak self] error in
            self?.streams[stream] = nil
            self?.report(stream: stream, error: error)
        }))
        mt_stream_opened(self.engine, stream)
        if let next = self.pendingChannels[identifier]?.first, next != stream, let psm = self.bluetoothNodes[identifier]?.psm {
            peripheral.openL2CAPChannel(CBL2CAPPSM(psm))
        }
    }

    private func failPending(_ identifier: UUID, error: String) {
        for stream in self.pendingChannels.removeValue(forKey: identifier) ?? [] {
            self.report(stream: stream, error: error)
        }
    }
}

// MARK: Bluetooth peripheral: be found, hand out the advert, take channels.

extension RustNearbyLink: CBPeripheralManagerDelegate {
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        rustEngineImportantLog("[MTHell] nearby: bluetooth peripheral state=\(peripheral.state.rawValue)")
        if peripheral.state == .unauthorized {
            rustEngineImportantLog("[MTHell] nearby: bluetooth advertise DENIED")
        }
        guard peripheral.state == .poweredOn, self.running else {
            return
        }
        self.publishPeripheral()
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didPublishL2CAPChannel PSM: CBL2CAPPSM, error: Error?) {
        rustEngineImportantLog("[MTHell] nearby: l2cap published psm=\(PSM) err=\(error.map { "\($0)" } ?? "ok")")
        if error == nil {
            self.psm = PSM
            self.publishAdvert()
        }
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didReceiveRead request: CBATTRequest) {
        var advert = self.advert
        advert.psm = UInt16(self.psm)
        let value = advert.encoded()
        guard request.offset <= value.count else {
            peripheral.respond(to: request, withResult: .invalidOffset)
            return
        }
        request.value = value.subdata(in: request.offset ..< value.count)
        peripheral.respond(to: request, withResult: .success)
    }

    func peripheralManager(_ peripheral: CBPeripheralManager, didOpen channel: CBL2CAPChannel?, error: Error?) {
        guard let channel, self.running, let stream = self.accept(from: "bluetooth") else {
            return
        }
        rustEngineImportantLog("[MTHell] nearby: l2cap accepted stream=\(stream)")
        self.streams[stream] = .bluetooth(ChannelPipe(channel: channel, engine: self.engine, stream: stream, queue: self.queue, closed: { [weak self] error in
            self?.streams[stream] = nil
            self?.report(stream: stream, error: error)
        }))
    }
}

/// One L2CAP channel as an engine stream: Foundation streams on a run loop thread of their own, bytes to and from the
/// engine on the link's queue.
private final class ChannelPipe: NSObject, StreamDelegate {
    private static let thread: Thread = {
        let thread = Thread {
            RunLoop.current.add(NSMachPort(), forMode: .default)
            while true {
                RunLoop.current.run(mode: .default, before: .distantFuture)
            }
        }
        thread.name = "me.telenok.MTProtoRust.nearby.l2cap"
        thread.start()
        return thread
    }()

    private let channel: CBL2CAPChannel
    private let engine: OpaquePointer
    private let stream: UInt64
    private let queue: DispatchQueue
    private let closed: (String?) -> Void
    private var outgoing = Data()
    private var paused = false
    private var finished = false

    init(channel: CBL2CAPChannel, engine: OpaquePointer, stream: UInt64, queue: DispatchQueue, closed: @escaping (String?) -> Void) {
        self.channel = channel
        self.engine = engine
        self.stream = stream
        self.queue = queue
        self.closed = closed
        super.init()
        self.perform(#selector(self.schedule), on: ChannelPipe.thread, with: nil, waitUntilDone: false)
    }

    @objc private func schedule() {
        for item in [self.channel.inputStream as Stream?, self.channel.outputStream as Stream?] {
            guard let item else {
                continue
            }
            item.delegate = self
            item.schedule(in: .current, forMode: .default)
            item.open()
        }
    }

    func write(_ data: Data) {
        self.perform(#selector(self.append(_:)), on: ChannelPipe.thread, with: data as NSData, waitUntilDone: false)
    }

    @objc private func append(_ data: NSData) {
        self.outgoing.append(data as Data)
        self.flush()
    }

    func resume() {
        self.perform(#selector(self.unpause), on: ChannelPipe.thread, with: nil, waitUntilDone: false)
    }

    @objc private func unpause() {
        self.paused = false
        self.drain()
    }

    func close() {
        self.perform(#selector(self.shutdown), on: ChannelPipe.thread, with: nil, waitUntilDone: false)
    }

    @objc private func shutdown() {
        self.finished = true
        self.channel.inputStream?.close()
        self.channel.outputStream?.close()
        self.channel.inputStream?.remove(from: .current, forMode: .default)
        self.channel.outputStream?.remove(from: .current, forMode: .default)
    }

    private func flush() {
        guard let output = self.channel.outputStream, !self.outgoing.isEmpty else {
            return
        }
        while !self.outgoing.isEmpty && output.hasSpaceAvailable {
            let written = self.outgoing.withUnsafeBytes { bytes -> Int in
                output.write(bytes.baseAddress!.assumingMemoryBound(to: UInt8.self), maxLength: bytes.count)
            }
            if written <= 0 {
                break
            }
            self.outgoing.removeFirst(written)
            let engine = self.engine
            let stream = self.stream
            self.queue.async {
                mt_stream_sent(engine, stream, written)
            }
        }
    }

    private func drain() {
        guard let input = self.channel.inputStream, !self.paused else {
            return
        }
        var buffer = [UInt8](repeating: 0, count: 16 * 1024)
        while input.hasBytesAvailable && !self.paused {
            let read = input.read(&buffer, maxLength: buffer.count)
            if read <= 0 {
                break
            }
            let more = buffer.withUnsafeBufferPointer { pointer -> Bool in
                mt_stream_received(self.engine, self.stream, MTBytes(data: pointer.baseAddress, length: read)) != 0
            }
            if !more {
                self.paused = true
            }
        }
    }

    func stream(_ aStream: Stream, handle eventCode: Stream.Event) {
        switch eventCode {
        case .hasBytesAvailable:
            self.drain()
        case .hasSpaceAvailable:
            self.flush()
        case .errorOccurred, .endEncountered:
            if !self.finished {
                self.finished = true
                let error = eventCode == .errorOccurred ? (aStream.streamError.map { "\($0)" } ?? "bluetooth channel error") : nil
                self.shutdown()
                let closed = self.closed
                self.queue.async {
                    closed(error)
                }
            }
        default:
            break
        }
    }
}
#endif
