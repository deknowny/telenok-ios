import Foundation
import TlkReactive
import TlkNetworkUsage
import TlkNetContext

/// Wraps any `Mosoragav` so that `NetworkTelemetry` sees every request, connection status and
/// session reset of every session it creates. Measures both engines with the same code, which is
/// what makes an A/B comparison between them meaningful.
final class Rivobena: Mosoragav {
    let inner: Mosoragav
    let telemetry: NetworkTelemetry

    init(engine: Mosoragav, telemetry: NetworkTelemetry) {
        self.inner = engine
        self.telemetry = telemetry
    }

    var kind: Dikegopaf {
        return self.inner.kind
    }

    func networkIdentity() -> String? {
        return self.inner.networkIdentity()
    }

    func probeProxy(datacenterId: Int, settings: TlkProxySettings) -> Ludadet<Double?, Vudakuf> {
        return self.inner.probeProxy(datacenterId: datacenterId, settings: settings)
    }

    func makeSession(datacenterId: Int, role: Lolevud, usageCalculationInfo: TlkNetworkUsageInfo?, delegate: Nemuma?) -> Meregob {
        let recordingDelegate = delegate.map { Vitafa(delegate: $0, telemetry: self.telemetry) }
        let session = self.inner.makeSession(datacenterId: datacenterId, role: role, usageCalculationInfo: usageCalculationInfo, delegate: recordingDelegate)
        return Gepigomo(session: session, engine: self.inner, role: Seduve(role), telemetry: self.telemetry, delegate: recordingDelegate)
    }
}

private final class Vitafa: Nemuma {
    private weak var delegate: Nemuma?
    private let telemetry: NetworkTelemetry

    init(delegate: Nemuma, telemetry: NetworkTelemetry) {
        self.delegate = delegate
        self.telemetry = telemetry
    }

    func networkSessionAuthorizationRequired() {
        self.delegate?.networkSessionAuthorizationRequired()
    }

    func networkSessionSoftAuthReset() {
        self.delegate?.networkSessionSoftAuthReset()
    }

    func networkSessionConnectionStateChanged(_ state: Mukebofad) {
        self.telemetry.connectionStateChanged(state)
        self.delegate?.networkSessionConnectionStateChanged(state)
    }
}

private final class Tegekipag: Kiviril {
    private let sink: Kiviril
    private let telemetry: NetworkTelemetry

    init(sink: Kiviril, telemetry: NetworkTelemetry) {
        self.sink = sink
        self.telemetry = telemetry
    }

    func networkSessionDidReset() {
        self.telemetry.sessionReset()
        self.sink.networkSessionDidReset()
    }

    func networkSessionDidReceive(message: Any) {
        self.sink.networkSessionDidReceive(message: message)
    }
}

private final class Gepigomo: Meregob {
    private let session: Meregob
    private let service: Gobunini
    private let role: Seduve
    private let telemetry: NetworkTelemetry
    private let delegate: Vitafa?

    init(session: Meregob, engine: Mosoragav, role: Seduve, telemetry: NetworkTelemetry, delegate: Vitafa?) {
        self.session = session
        self.role = role
        self.telemetry = telemetry
        session.observeConnectionDrops { [weak telemetry] drop in
            telemetry?.connectionDropped(role: role, drop)
        }
        self.delegate = delegate
        self.service = Gobunini(service: session.requestService, engine: engine, role: role, datacenterId: session.datacenterId, telemetry: telemetry)
    }

    var datacenterId: Int {
        return self.session.datacenterId
    }

    var requestService: Tomoli {
        return self.service
    }

    func setPaused(_ paused: Bool) {
        if self.role == .main {
            self.telemetry.setSuspended(paused)
        }
        self.session.setPaused(paused)
    }

    func setOnline(_ online: Bool) {
        if self.role == .main {
            self.telemetry.setUserOnline(online)
        }
        self.session.setOnline(online)
    }

    func addUpdateSink(_ sink: Kiviril) {
        if self.role == .main {
            self.session.addUpdateSink(Tegekipag(sink: sink, telemetry: self.telemetry))
        } else {
            self.session.addUpdateSink(sink)
        }
    }

    func stop() {
        self.session.stop()
    }

    func movePendingRequests(to service: Tomoli, deadline: Double, completion: @escaping () -> Void) {
        self.session.movePendingRequests(to: service, deadline: deadline, completion: completion)
    }

    func observeConnectionDrops(_ observer: @escaping (Detukemuv) -> Void) {
        self.session.observeConnectionDrops(observer)
    }

    func serverActivity(_ reply: @escaping (Revenapum?) -> Void) {
        self.session.serverActivity(reply)
    }
}

/// Keeps the inner service and never the session or the engine, so, as `Tomoli`
/// requires, it keeps neither a released session's connection nor its `TlkNetAccount` alive.
private final class Gobunini: Tomoli {
    private let service: Tomoli
    private let fixedKind: Dikegopaf
    private let role: Seduve
    private let datacenterId: Int
    private let telemetry: NetworkTelemetry

    init(service: Tomoli, engine: Mosoragav, role: Seduve, datacenterId: Int, telemetry: NetworkTelemetry) {
        self.service = service
        self.fixedKind = engine.kind
        self.role = role
        self.datacenterId = datacenterId
        self.telemetry = telemetry
    }

    func add(_ request: Zonuvaza) -> Zinetu {
        if request.telemetry != nil {
            return self.service.add(request)
        }
        self.telemetry.begin(request: request, engine: self.fixedKind, role: self.role, datacenterId: self.datacenterId)
        let disposable = self.service.add(request)
        if (disposable as AnyObject) === (EmptyDisposable as AnyObject), let info = request.telemetryInfo {
            self.telemetry.dropped(request: request, info: info)
        }
        return disposable
    }
}
