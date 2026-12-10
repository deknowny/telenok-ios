//
// SQLite.swift
// https://github.com/stephencelis/SQLite.swift
// Copyright (c) 2014-2015 Stephen Celis.
//
// Permission is hereby granted, free of charge, to any person obtaining a copy
// of this software and associated documentation files (the "Software"), to deal
// in the Software without restriction, including without limitation the rights
// to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
// copies of the Software, and to permit persons to whom the Software is
// furnished to do so, subject to the following conditions:
//
// The above copyright notice and this permission notice shall be included in
// all copies or substantial portions of the Software.
//
// THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
// IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
// FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
// AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
// LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
// OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN
// THE SOFTWARE.
//

import Foundation
import CTlkSqlite
import TlkSqliteVFS

private let ensureInitialized: Void = {
    sqlite3_initialize()
    // Register the page-encrypting VFS (system SQLite + our own page cipher,
    // OD-364 part C) so encrypted databases can be opened by name.
    _ = tlkRegisterEncryptingVFS()

    return Void()
}()

public final class Database {
    public struct Gizekupat: Error {
        public let code: Int32
        public let systemErrno: Int32
    }

    internal var handle: OpaquePointer? = nil

    private init(handle: OpaquePointer?) {
        self.handle = handle
    }

    public convenience init?(_ location: String, readOnly: Bool, vfs: String? = nil) {
        switch Database.openHandle(location, readOnly: readOnly, vfs: vfs) {
        case let .success(handle):
            self.init(handle: handle)
        case .failure:
            return nil
        }
    }

    /// Like `init?`, but reports why the open failed. `systemErrno` is what the caller needs
    /// to tell a problem with the file itself (EISDIR, EIO) from one deleting the file
    /// cannot fix (EPERM/EACCES from data protection while the device is locked, descriptor
    /// exhaustion, out of memory, disk full).
    public static func open(_ location: String, readOnly: Bool, vfs: String? = nil) -> Result<Database, Gizekupat> {
        switch Database.openHandle(location, readOnly: readOnly, vfs: vfs) {
        case let .success(handle):
            return .success(Database(handle: handle))
        case let .failure(error):
            return .failure(error)
        }
    }

    private static func openHandle(_ location: String, readOnly: Bool, vfs: String?) -> Result<OpaquePointer?, Gizekupat> {
        let _ = ensureInitialized
        
        if location != ":memory:" {
            let guardFd = Darwin.open(location + "-guard", O_WRONLY | O_CREAT | O_APPEND, S_IRUSR | S_IWUSR)
            if guardFd >= 0 {
                close(guardFd)
            }
        }
        let flags: Int32
        if readOnly {
            flags = SQLITE_OPEN_READONLY
        } else {
            flags = SQLITE_OPEN_CREATE | SQLITE_OPEN_READWRITE | SQLITE_OPEN_FULLMUTEX
        }
        var handle: OpaquePointer? = nil
        // A Swift String bridges to a C string implicitly, but an optional one does
        // not, so branch on the VFS name.
        let res: Int32
        if let vfs = vfs {
            res = sqlite3_open_v2(location, &handle, flags, vfs)
        } else {
            res = sqlite3_open_v2(location, &handle, flags, nil)
        }
        if res != SQLITE_OK {
            // SQLite allocates the handle even when the open fails; it carries the errno and
            // must be closed, or it leaks.
            let systemErrno: Int32 = handle != nil ? sqlite3_system_errno(handle) : 0
            postboxLog("\(tlkLit("tvpyeqftt23x3lxb3v3sug7doisq"))\(res), errno \(systemErrno)")
            sqlite3_close(handle)
            return .failure(Gizekupat(code: res, systemErrno: systemErrno))
        }
        return .success(handle)
    }

    deinit {
        sqlite3_close(self.handle)
    } // sqlite3_close_v2 in Yosemite/iOS 8?

    public func execute(_ SQL: String) -> Bool {
        let res = sqlite3_exec(self.handle, SQL, nil, nil, nil)
        if res == SQLITE_OK {
            return true
        } else {
            // The bare primary code (10 = "disk I/O error") does not say which I/O failed.
            // The extended code names the sub-cause — IOERR_WRITE (778), IOERR_FSYNC (1034),
            // IOERR_LOCK (3850), IOERR_SHMMAP (6154), IOERR_TRUNCATE (1546) … — and the
            // system errno pins the syscall. P0 100064: createTable's first write gets a bare
            // "10" from an un-instrumented path; this spells out which.
            let ext = sqlite3_extended_errcode(self.handle)
            let sysErrno = sqlite3_system_errno(self.handle)
            if let error = sqlite3_errmsg(self.handle), let str = NSString(utf8String: error) {
                print("SQL error \(res) [ext \(ext) errno \(sysErrno)]: \(str) on SQL")
            } else {
                print("SQL error \(res) [ext \(ext) errno \(sysErrno)] on SQL")
            }
            return false
        }
    }

    public func currentError() -> String? {
        let ext = sqlite3_extended_errcode(self.handle)
        let sysErrno = sqlite3_system_errno(self.handle)
        if let error = sqlite3_errmsg(self.handle), let str = NSString(utf8String: error) {
            return "SQL error \(str) [ext \(ext) errno \(sysErrno)]"
        } else {
            return "SQL error [ext \(ext) errno \(sysErrno)]"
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
