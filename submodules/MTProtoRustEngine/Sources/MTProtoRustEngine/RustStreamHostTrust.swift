import Foundation
import Network
import Security
import Godaduta

/// Evaluations run here, not on the streams' queue: a chain check may wait on trustd or revocation.
private let rustStreamTrustQueue = DispatchQueue(label: "me.telenok.MTProtoRust.trust", attributes: .concurrent)

/// The verify block of a host TLS stream: the system's verdict for `serverName`, see
/// `rustStreamTrustAccepts`. A failed check fails the handshake, so the stream reports an error and
/// never opens.
@available(macOS 10.14, iOS 12.0, *)
func rustStreamSetTrustVerification(_ security: sec_protocol_options_t, serverName: String) {
    sec_protocol_options_set_verify_block(security, { _, trust, complete in
        let secTrust = sec_trust_copy_ref(trust).takeRetainedValue()
        complete(rustStreamTrustAccepts(secTrust, serverName: serverName))
    }, rustStreamTrustQueue)
}
