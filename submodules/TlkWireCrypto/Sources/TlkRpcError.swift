import Foundation

/// An RPC error from the server (`rpc_error`) or from the network layer: the code and the text, as MtProtoKit's
/// `MTRpcError` had them (OD-342, plan 1.1 step 2b). TelegramCore's requests fail with it; since step 1 every
/// network, the app extensions' too, runs mthell, so no `MTRpcError` reaches TelegramCore any more.
///
/// `errorDescription` is `String!` on purpose: the ObjC property came to Swift as `String!`, and the call sites read
/// it both ways (`error.errorDescription ?? ""` and `error.errorDescription.hasPrefix(…)`). It is never nil.
///
/// A class, not a struct, as before: signals pass the same instance along.
public final class TlkRpcError: Error, CustomStringConvertible, Sendable {
    public let errorCode: Int32
    public let errorDescription: String!

    /// `String!` like the ObjC initializer took it; a nil text becomes "".
    public init(errorCode: Int32, errorDescription: String!) {
        self.errorCode = errorCode
        self.errorDescription = errorDescription ?? ""
    }

    public var description: String {
        return "\(self.errorCode): \(self.errorDescription ?? "")"
    }
}
