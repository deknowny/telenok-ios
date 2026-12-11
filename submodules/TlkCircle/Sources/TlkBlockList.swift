import Foundation

/// The block list as the «Blocked users» screen shows it: who is loaded so far, in the server's order (newest
/// first), and how many there are in all.
public struct TlkBlockedList: Hashable, Sendable {
    public var users: [TlkCircleUser]
    /// The whole list's size; nil until the first page.
    public var total: Int?

    public init(users: [TlkCircleUser] = [], total: Int? = nil) {
        self.users = users
        self.total = total
    }

    /// More pages to load.
    public var canLoadMore: Bool {
        guard let total = self.total else {
            return true
        }
        return self.users.count < total
    }

    /// Adds a page, skipping users already in the list (the list may move while paging).
    public mutating func append(page: [TlkCircleUser], total: Int) {
        var seen = Set(self.users.map(\.id))
        for user in page where seen.insert(user.id).inserted {
            self.users.append(user)
        }
        self.total = max(total, self.users.count)
    }

    /// The server took a block: the user goes to the top.
    public mutating func blocked(_ user: TlkCircleUser) {
        let had = self.users.contains { $0.id == user.id }
        self.users.removeAll { $0.id == user.id }
        self.users.insert(user, at: 0)
        if !had, let total = self.total {
            self.total = total + 1
        }
    }

    /// The server took an unblock.
    public mutating func unblocked(_ userID: Int64) {
        let before = self.users.count
        self.users.removeAll { $0.id == userID }
        if self.users.count != before, let total = self.total {
            self.total = max(total - 1, self.users.count)
        }
    }
}

/// The block list on the new core: pages of `contacts.getBlocked`, block and unblock. The list changes only after
/// the server agrees, so a failed call leaves it as it was.
public actor TlkBlockList {
    public static let pageSize: Int32 = 50

    private let transport: any TlkCircleTransport
    private var list = TlkBlockedList()

    public init(transport: any TlkCircleTransport) {
        self.transport = transport
    }

    public var current: TlkBlockedList {
        return self.list
    }

    /// Loads the next page (the first one on the first call); returns the list so far.
    @discardableResult
    public func loadMore() async throws -> TlkBlockedList {
        guard self.list.canLoadMore else {
            return self.list
        }
        let offset = Int32(self.list.users.count)
        guard case let .blocked(users, total) = try await self.transport.send(.getBlocked(offset: offset, limit: TlkBlockList.pageSize)) else {
            throw TlkCircleUnexpectedAnswer(tlkLit("ssfzgy7gcqvrhwqfntrxmh7trmekxwq"))
        }
        self.list.append(page: users, total: Int(total))
        if users.isEmpty {
            self.list.total = self.list.users.count
        }
        return self.list
    }

    /// Reloads from the first page.
    @discardableResult
    public func reload() async throws -> TlkBlockedList {
        self.list = TlkBlockedList()
        return try await self.loadMore()
    }

    public func block(_ user: TlkCircleUser) async throws {
        try await self.expectTrue(.block(userID: user.id), "contacts.block")
        self.list.blocked(user)
    }

    public func unblock(_ userID: Int64) async throws {
        try await self.expectTrue(.unblock(userID: userID), tlkLit("bgzrah3tvmev2otryvs55oow7i"))
        self.list.unblocked(userID)
    }

    private func expectTrue(_ call: TlkCircleCall, _ name: String) async throws {
        guard case let .bool(ok) = try await self.transport.send(call), ok else {
            throw TlkCircleUnexpectedAnswer(name)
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
