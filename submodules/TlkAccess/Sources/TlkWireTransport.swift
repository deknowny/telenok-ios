import Foundation

/// A transport that carries raw RPC bodies: the TL of a call out, the body of its `rpc_result` back (gzip already
/// unwrapped), an `rpc_error` as `TlkRPCError`. The mthell session implements it in the app (`TlkAccessLink`);
/// tests implement it with a server in memory that reads the same bytes.
public protocol TlkRawRPC: Sendable {
    /// `dc` nil is the home DC.
    func invoke(_ body: Data, name: String, dc: Int32?) async throws -> Data
    /// The home DC moved (`*_MIGRATE_X`, a QR token on another DC): later calls with `dc` nil go there.
    func moveHome(to dc: Int32) async
    /// The DC calls with `dc` nil go to now.
    func home() async -> Int32
}

/// `TlkAuthTransport` over raw RPC: every call is encoded by `TlkAuthCodec`, every answer decoded by it, so
/// sign-in and sessions run on any `TlkRawRPC` (mthell's session in the app).
public struct TlkWireAuthTransport: TlkAuthTransport {
    public let rpc: any TlkRawRPC
    public let codec: TlkAuthCodec

    public init(rpc: any TlkRawRPC, codec: TlkAuthCodec) {
        self.rpc = rpc
        self.codec = codec
    }

    public func send(_ call: TlkAuthCall, dc: Int32?) async throws -> TlkAuthReply {
        let at: Int32
        if let dc {
            at = dc
        } else {
            at = await self.rpc.home()
        }
        let body = try await self.rpc.invoke(self.codec.encode(call), name: TlkAuthCodec.name(of: call), dc: dc)
        return try self.codec.decode(body, for: call, dc: at)
    }

    public func moveHome(to dc: Int32) async {
        await self.rpc.moveHome(to: dc)
    }
}
