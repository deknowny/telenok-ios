import Foundation
import CTlkSqlite

/// Whether a failed `sqlite3_open_v2` of a *keyed* database on the encrypting VFS
/// means the on-disk file cannot be read with the current key/format — so the
/// owning connection should recreate it empty under the carried login key
/// (OD-350) — as opposed to a transient or environmental failure that must never
/// delete data.
///
/// The encrypting VFS synthesises its I/O errors in software: a page whose AES-GCM
/// tag does not authenticate is reported as `SQLITE_IOERR` with `errno == 0` (no
/// syscall failed). A *real* failure sets `errno`: data protection on a locked
/// device (EPERM/EACCES), a descriptor/memory/disk limit, a hardware read error —
/// and deleting the file fixes none of them, so those must never wipe the account.
/// Lock contention (another connection or the notification-service process holds
/// the file) is not a verdict about the content either. Everything else with
/// `errno == 0` and an I/O / not-a-database / corruption primary code is our page
/// cipher rejecting the bytes at open time: a pre-cutover SQLCipher file, a
/// previous login key's leftover, or a corrupt page-1 header. That is exactly the
/// device crash in builds 100056–100060 — the authorised-account postbox file,
/// left on disk under an incompatible scheme, failed to decrypt its header during
/// `sqlite3_open_v2` (`sqlite 10 errno 0 vfs=tlk-enc`) and the owning connection
/// turned that into a fatal `preconditionFailure` instead of recreating it.
public func tlkOpenFailureIsUnreadableKeyedContent(sqliteCode: Int32, systemErrno: Int32) -> Bool {
    // A real syscall error (locked device, resource limit, hardware) carries errno;
    // never delete for those. Our cipher's synthetic IOERR carries errno 0.
    if systemErrno != 0 {
        return false
    }
    switch sqliteCode & 0xff {
    case SQLITE_BUSY, SQLITE_LOCKED, SQLITE_PROTOCOL:
        // Another connection/process holds the file: wait and retry, do not wipe.
        return false
    case SQLITE_IOERR, SQLITE_NOTADB, SQLITE_CORRUPT:
        // The current key/format cannot read this file's content.
        return true
    default:
        // "no such vfs" (SQLITE_ERROR), CANTOPEN from a path problem, etc. — not a
        // content verdict; leave the file untouched.
        return false
    }
}
