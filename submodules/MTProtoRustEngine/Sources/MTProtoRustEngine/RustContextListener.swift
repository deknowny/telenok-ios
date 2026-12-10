import Foundation
import TlkReactive
import TlkNetContext

/// What a session hears from the account's `TlkNetState` and key coordinator, moved to the session's queue
/// (MtProtoKit's `MTContextChangeListener`; OD-342, plan 1.1 step 3).
final class Tabupopus: TlkNetStateListener, TlkNetAuthListener {
    let queue: Tafomefe
    weak var session: Lunezap?

    init(queue: Tafomefe) {
        self.queue = queue
    }

    func netStateAuthInfoUpdated(datacenterId: Int, authInfo: TlkAuthInfo?, selector: TlkAuthKeySelector) {
        self.queue.async { [weak self] in
            self?.session?.contextAuthInfoUpdated(datacenterId: datacenterId, authInfo: authInfo, selector: selector)
        }
    }

    func netStateAuthTokenUpdated(datacenterId: Int, authToken: Int64?) {
        self.queue.async { [weak self] in
            self?.session?.contextAuthTokenUpdated(datacenterId: datacenterId, authToken: authToken)
        }
    }

    func netAuthInfoRequestFailed(datacenterId: Int, selector: TlkAuthKeySelector) {
        self.queue.async { [weak self] in
            self?.session?.contextAuthInfoRequestFailed(datacenterId: datacenterId, selector: selector)
        }
    }

    func netAuthTokenTransferFailed(datacenterId: Int) {
        self.queue.async { [weak self] in
            self?.session?.contextAuthTokenTransferFailed(datacenterId: datacenterId)
        }
    }

    func netPermanentKeyUnknown(datacenterId: Int, authKeyId: Int64) {
    }

    func netStateTransportSchemesUpdated(datacenterId: Int, shouldReset: Bool) {
        self.queue.async { [weak self] in
            self?.session?.contextTransportSchemesUpdated(datacenterId: datacenterId, shouldReset: shouldReset)
        }
    }

    func netStateApiEnvironmentUpdated(_ apiEnvironment: TlkApiEnvironment) {
        self.queue.async { [weak self] in
            self?.session?.contextApiEnvironmentUpdated(apiEnvironment)
        }
    }
}
