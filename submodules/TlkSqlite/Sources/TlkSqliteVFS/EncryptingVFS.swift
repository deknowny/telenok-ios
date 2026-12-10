import Foundation
import Security
import CTlkSqlite

/// Name under which the encrypting VFS is registered with SQLite.
public let tlkEncryptingVFSName = "tlk-enc"

// Extended result codes. SQLite defines these as macro expressions
// (`SQLITE_IOERR | (n<<8)`) that Swift cannot import, so we recreate them.
private let TLK_IOERR_READ = SQLITE_IOERR | (1 << 8)
private let TLK_IOERR_SHORT_READ = SQLITE_IOERR | (2 << 8)
private let TLK_IOERR_WRITE = SQLITE_IOERR | (3 << 8)
// Deleting a file that is already gone (unix `unlink` → ENOENT): primary SQLITE_IOERR,
// errno ENOENT=2. Harmless; must never propagate as a fatal error.
private let TLK_IOERR_DELETE_NOENT = SQLITE_IOERR | (23 << 8)

// Device diagnosis (P0 100061): the IOERR only reproduces on a real iOS device (host and
// the simulator advertise different file capabilities), so every failing return from a
// tlk-enc method logs its method, a detail (byte offset or fcntl op) and the codes. A
// device run then names the exact VFS call that yields IOERR. Never logs page content.
@inline(never)
private func tlkVFSFail(_ method: String, _ detail: Int, _ rc: Int32) -> Int32 {
    NSLog("TLKSQLITE VFS FAIL method=%@ detail=%lld rc=%d errno=%d", method, Int64(detail), rc, Int32(errno))
    return rc
}

/// We force a 512-byte sector size so SQLite sizes the rollback-journal header
/// at 512 bytes (< page size). That keeps journal page-image writes the only
/// page-sized operations on the journal, so we can encrypt them by length.
private let TLK_SECTOR_SIZE: Int32 = 512

// MARK: - Per-file kind and geometry

/// WAL framing (constant regardless of page size).
private let TLK_WAL_HDR = 32
private let TLK_WAL_FRAME_HDR = 24

/// How the bytes of a particular open file are laid out, which tells the VFS
/// which byte ranges are page images to encrypt.
enum TlkFileKind {
    /// Main database or an on-disk temp/transient database: pages at `k*pageSize`.
    case pageAligned
    /// WAL file: a 32-byte header, then frames of (24-byte header + page). SQLite
    /// may write a whole frame (header + page) in one call, so we decode page
    /// images by frame offset and encrypt only the page part; the frame header and
    /// checksums stay clear (SQLite computes/verifies them over the plaintext page).
    case wal
    /// Rollback / sub / temp journal: page images are written as standalone
    /// page-sized ops interleaved with the (<512-byte) header, page numbers and
    /// checksums. We encrypt the page-sized ops and pass the rest through.
    case journal
    /// Super-journal and anything else without page images: pass through.
    case passthrough
}

final class TlkFileState {
    let kind: TlkFileKind
    let cipher: TlkPageCipher?
    init(kind: TlkFileKind, cipher: TlkPageCipher?) {
        self.kind = kind
        self.cipher = cipher
    }
}

// MARK: - Layout of our wrapper sqlite3_file

private let tlkPtrStride = MemoryLayout<UnsafeMutableRawPointer>.stride
// [0]        : sqlite3_file.pMethods  (the base struct SQLite sees)
// [stride]   : retained TlkFileState opaque pointer
// [2*stride] : the real (unix) sqlite3_file, inline
private let tlkCtxOffset = tlkPtrStride
private let tlkRealOffset = 2 * tlkPtrStride

private var tlkBaseVFS: UnsafeMutablePointer<sqlite3_vfs>!
private var tlkVFSPtr: UnsafeMutablePointer<sqlite3_vfs>!
private var tlkIoMethodsPtr: UnsafeMutablePointer<sqlite3_io_methods>!
/// Process-local cipher for on-disk temp databases and temp journals whose key
/// cannot be resolved to a registered main database. Ephemeral data, never shared
/// across processes, so a fresh random key per process is enough — and it keeps
/// any temp page image off disk in the clear.
private var tlkTempCipher: TlkPageCipher!

private func realFile(_ file: UnsafeMutablePointer<sqlite3_file>) -> UnsafeMutablePointer<sqlite3_file> {
    return UnsafeMutableRawPointer(file).advanced(by: tlkRealOffset).assumingMemoryBound(to: sqlite3_file.self)
}

private func fileState(_ file: UnsafeMutablePointer<sqlite3_file>) -> TlkFileState {
    let slot = UnsafeMutableRawPointer(file).advanced(by: tlkCtxOffset)
    let opaque = slot.load(as: UnsafeMutableRawPointer.self)
    return Unmanaged<TlkFileState>.fromOpaque(opaque).takeUnretainedValue()
}

private func storeState(_ file: UnsafeMutablePointer<sqlite3_file>, _ state: TlkFileState) {
    let slot = UnsafeMutableRawPointer(file).advanced(by: tlkCtxOffset)
    slot.storeBytes(of: Unmanaged.passRetained(state).toOpaque(), as: UnsafeMutableRawPointer.self)
}

private func releaseState(_ file: UnsafeMutablePointer<sqlite3_file>) {
    let slot = UnsafeMutableRawPointer(file).advanced(by: tlkCtxOffset)
    let opaque = slot.load(as: UnsafeMutableRawPointer.self)
    Unmanaged<TlkFileState>.fromOpaque(opaque).release()
}

private func tlkRandomBytes(_ count: Int) -> Data {
    var d = Data(count: count)
    let ok = d.withUnsafeMutableBytes { SecRandomCopyBytes(kSecRandomDefault, count, $0.baseAddress!) }
    precondition(ok == errSecSuccess, "SecRandomCopyBytes failed", file: #fileID)
    return d
}

// MARK: - Low-level page block helpers (one encrypted page == pageSize bytes on disk)

private func readOnDiskBlock(
    _ real: UnsafeMutablePointer<sqlite3_file>,
    atOffset offset: Int,
    pageSize: Int,
    into out: inout [UInt8]
) -> Int32 {
    let rc = out.withUnsafeMutableBytes { raw -> Int32 in
        return real.pointee.pMethods!.pointee.xRead!(
            real, raw.baseAddress, Int32(pageSize), sqlite3_int64(offset)
        )
    }
    // SHORT_READ is normal at EOF (a fresh/partial page); any other failure is the real
    // file's read, logged with its offset for the device diagnosis.
    if rc != SQLITE_OK && rc != TLK_IOERR_SHORT_READ {
        return tlkVFSFail("base.xRead", offset, rc)
    }
    return rc
}

private func writeOnDiskBlock(
    _ real: UnsafeMutablePointer<sqlite3_file>,
    atOffset offset: Int,
    pageSize: Int,
    bytes: [UInt8]
) -> Int32 {
    let rc = bytes.withUnsafeBytes { raw -> Int32 in
        return real.pointee.pMethods!.pointee.xWrite!(
            real, raw.baseAddress, Int32(pageSize), sqlite3_int64(offset)
        )
    }
    return rc == SQLITE_OK ? rc : tlkVFSFail("base.xWrite", offset, rc)
}

// MARK: - io methods

private let tlkXClose: @convention(c) (UnsafeMutablePointer<sqlite3_file>?) -> Int32 = { file in
    guard let file = file else { return SQLITE_OK }
    let real = realFile(file)
    let rc = real.pointee.pMethods!.pointee.xClose!(real)
    releaseState(file)
    return rc
}

private let tlkXRead: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, UnsafeMutableRawPointer?, Int32, sqlite3_int64) -> Int32 = { file, buf, iAmt, iOfst in
    guard let file = file, let buf = buf else { return TLK_IOERR_READ }
    let real = realFile(file)
    let state = fileState(file)
    guard let cipher = state.cipher else {
        return real.pointee.pMethods!.pointee.xRead!(real, buf, iAmt, iOfst)
    }

    switch state.kind {
    case .passthrough:
        return real.pointee.pMethods!.pointee.xRead!(real, buf, iAmt, iOfst)

    case .journal:
        // Journal page images are standalone page-sized ops; headers, page
        // numbers and checksums are other sizes and stay clear.
        if Int(iAmt) == cipher.pageSize {
            return tlkReadWholePage(real: real, cipher: cipher, buf: buf, offset: Int(iOfst))
        }
        return real.pointee.pMethods!.pointee.xRead!(real, buf, iAmt, iOfst)

    case .wal:
        return tlkWALRead(real: real, cipher: cipher, buf: buf, iAmt: Int(iAmt), iOfst: Int(iOfst))

    case .pageAligned:
        let pageSize = cipher.pageSize
        let out = buf.assumingMemoryBound(to: UInt8.self)
        var page = [UInt8](repeating: 0, count: pageSize)
        var remaining = Int(iAmt)
        var offset = Int(iOfst)
        var outPos = 0
        var sawShort = false

        while remaining > 0 {
            let pageIndex = offset / pageSize
            let within = offset % pageSize
            let n = min(pageSize - within, remaining)
            let pageOffset = pageIndex * pageSize

            for i in 0..<pageSize { page[i] = 0 }
            let rc = readOnDiskBlock(real, atOffset: pageOffset, pageSize: pageSize, into: &page)

            let plain: [UInt8]
            if rc == TLK_IOERR_SHORT_READ {
                sawShort = true
                plain = [UInt8](repeating: 0, count: pageSize)
            } else if rc == SQLITE_OK {
                do {
                    plain = try cipher.decrypt(page: page, pageIndex: UInt64(pageOffset))
                } catch {
                    return tlkVFSFail("decrypt.pageAligned", pageOffset, TLK_IOERR_READ)
                }
            } else {
                return rc
            }

            for i in 0..<n { out[outPos + i] = plain[within + i] }
            outPos += n
            offset += n
            remaining -= n
        }

        return sawShort ? TLK_IOERR_SHORT_READ : SQLITE_OK
    }
}

/// Reads one full on-disk page at `offset`, decrypts it (AAD = offset) and copies
/// the whole page into `buf`. Used for `lengthTagged` files whose page images are
/// always read as a single page-sized op.
private func tlkReadWholePage(
    real: UnsafeMutablePointer<sqlite3_file>,
    cipher: TlkPageCipher,
    buf: UnsafeMutableRawPointer,
    offset: Int
) -> Int32 {
    let pageSize = cipher.pageSize
    var page = [UInt8](repeating: 0, count: pageSize)
    let rc = readOnDiskBlock(real, atOffset: offset, pageSize: pageSize, into: &page)
    let out = buf.assumingMemoryBound(to: UInt8.self)
    if rc == TLK_IOERR_SHORT_READ {
        for i in 0..<pageSize { out[i] = 0 }
        return TLK_IOERR_SHORT_READ
    } else if rc != SQLITE_OK {
        return rc
    }
    do {
        let plain = try cipher.decrypt(page: page, pageIndex: UInt64(offset))
        for i in 0..<pageSize { out[i] = plain[i] }
        return SQLITE_OK
    } catch {
        return tlkVFSFail("decrypt.wholePage", offset, TLK_IOERR_READ)
    }
}

// MARK: - WAL frame-aware read/write

/// Classifies a WAL byte offset: either clear (header/frame-header) up to some
/// bound, or the page-data region of a frame.
private enum TlkWALRegion {
    case clear(upTo: Int)                 // bytes [offset, upTo) are clear
    case page(dataStart: Int)             // page image occupies [dataStart, dataStart+pageSize)
}

private func tlkWALClassify(offset: Int, pageSize: Int) -> TlkWALRegion {
    if offset < TLK_WAL_HDR {
        return .clear(upTo: TLK_WAL_HDR)
    }
    let frameSize = TLK_WAL_FRAME_HDR + pageSize
    let rel = offset - TLK_WAL_HDR
    let posInFrame = rel % frameSize
    let frameStart = offset - posInFrame
    if posInFrame < TLK_WAL_FRAME_HDR {
        return .clear(upTo: frameStart + TLK_WAL_FRAME_HDR)
    }
    return .page(dataStart: frameStart + TLK_WAL_FRAME_HDR)
}

private func tlkWALRead(
    real: UnsafeMutablePointer<sqlite3_file>,
    cipher: TlkPageCipher,
    buf: UnsafeMutableRawPointer,
    iAmt: Int,
    iOfst: Int
) -> Int32 {
    let pageSize = cipher.pageSize
    let out = buf.assumingMemoryBound(to: UInt8.self)
    let end = iOfst + iAmt
    var pos = iOfst
    var sawShort = false

    while pos < end {
        switch tlkWALClassify(offset: pos, pageSize: pageSize) {
        case let .clear(upTo):
            let segEnd = min(upTo, end)
            let segLen = segEnd - pos
            let rc = real.pointee.pMethods!.pointee.xRead!(real, out + (pos - iOfst), Int32(segLen), sqlite3_int64(pos))
            if rc == TLK_IOERR_SHORT_READ {
                sawShort = true
            } else if rc != SQLITE_OK {
                return tlkVFSFail("base.xRead.walClear", pos, rc)
            }
            pos = segEnd

        case let .page(dataStart):
            let dataEnd = dataStart + pageSize
            let segEnd = min(dataEnd, end)
            var page = [UInt8](repeating: 0, count: pageSize)
            let rc = readOnDiskBlock(real, atOffset: dataStart, pageSize: pageSize, into: &page)
            let plain: [UInt8]
            if rc == TLK_IOERR_SHORT_READ {
                sawShort = true
                plain = [UInt8](repeating: 0, count: pageSize)
            } else if rc == SQLITE_OK {
                do {
                    plain = try cipher.decrypt(page: page, pageIndex: UInt64(dataStart))
                } catch {
                    return tlkVFSFail("decrypt.wal", dataStart, TLK_IOERR_READ)
                }
            } else {
                return rc
            }
            let from = pos - dataStart
            let n = segEnd - pos
            for i in 0..<n { out[(pos - iOfst) + i] = plain[from + i] }
            pos = segEnd
        }
    }
    return sawShort ? TLK_IOERR_SHORT_READ : SQLITE_OK
}

private func tlkWALWrite(
    real: UnsafeMutablePointer<sqlite3_file>,
    cipher: TlkPageCipher,
    buf: UnsafeRawPointer,
    iAmt: Int,
    iOfst: Int
) -> Int32 {
    let pageSize = cipher.pageSize
    let src = buf.assumingMemoryBound(to: UInt8.self)
    let end = iOfst + iAmt
    var pos = iOfst

    while pos < end {
        switch tlkWALClassify(offset: pos, pageSize: pageSize) {
        case let .clear(upTo):
            let segEnd = min(upTo, end)
            let segLen = segEnd - pos
            let rc = real.pointee.pMethods!.pointee.xWrite!(real, src + (pos - iOfst), Int32(segLen), sqlite3_int64(pos))
            if rc != SQLITE_OK { return tlkVFSFail("base.xWrite.walClear", pos, rc) }
            pos = segEnd

        case let .page(dataStart):
            let dataEnd = dataStart + pageSize
            let segEnd = min(dataEnd, end)
            var plain: [UInt8]
            if pos == dataStart && segEnd == dataEnd {
                plain = [UInt8](repeating: 0, count: pageSize)
                for i in 0..<pageSize { plain[i] = src[(pos - iOfst) + i] }
            } else {
                // Partial page write: read-modify-write the underlying page.
                var existing = [UInt8](repeating: 0, count: pageSize)
                let rc = readOnDiskBlock(real, atOffset: dataStart, pageSize: pageSize, into: &existing)
                if rc == TLK_IOERR_SHORT_READ {
                    plain = [UInt8](repeating: 0, count: pageSize)
                } else if rc == SQLITE_OK {
                    do {
                        plain = try cipher.decrypt(page: existing, pageIndex: UInt64(dataStart))
                    } catch {
                        return tlkVFSFail("decrypt.walRMW", dataStart, TLK_IOERR_WRITE)
                    }
                } else {
                    return rc
                }
                let to = pos - dataStart
                let n = segEnd - pos
                for i in 0..<n { plain[to + i] = src[(pos - iOfst) + i] }
            }
            let encrypted: [UInt8]
            do {
                encrypted = try cipher.encrypt(page: plain, pageIndex: UInt64(dataStart))
            } catch {
                return tlkVFSFail("encrypt.wal", dataStart, TLK_IOERR_WRITE)
            }
            let rc = writeOnDiskBlock(real, atOffset: dataStart, pageSize: pageSize, bytes: encrypted)
            if rc != SQLITE_OK { return rc }
            pos = segEnd
        }
    }
    return SQLITE_OK
}

private let tlkXWrite: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, UnsafeRawPointer?, Int32, sqlite3_int64) -> Int32 = { file, buf, iAmt, iOfst in
    guard let file = file, let buf = buf else { return TLK_IOERR_WRITE }
    let real = realFile(file)
    let state = fileState(file)
    guard let cipher = state.cipher else {
        return real.pointee.pMethods!.pointee.xWrite!(real, buf, iAmt, iOfst)
    }

    switch state.kind {
    case .passthrough:
        return real.pointee.pMethods!.pointee.xWrite!(real, buf, iAmt, iOfst)

    case .journal:
        if Int(iAmt) == cipher.pageSize {
            let src = buf.assumingMemoryBound(to: UInt8.self)
            var plain = [UInt8](repeating: 0, count: cipher.pageSize)
            for i in 0..<cipher.pageSize { plain[i] = src[i] }
            let encrypted: [UInt8]
            do {
                encrypted = try cipher.encrypt(page: plain, pageIndex: UInt64(iOfst))
            } catch {
                return tlkVFSFail("encrypt.journal", Int(iOfst), TLK_IOERR_WRITE)
            }
            return writeOnDiskBlock(real, atOffset: Int(iOfst), pageSize: cipher.pageSize, bytes: encrypted)
        }
        return real.pointee.pMethods!.pointee.xWrite!(real, buf, iAmt, iOfst)

    case .wal:
        return tlkWALWrite(real: real, cipher: cipher, buf: buf, iAmt: Int(iAmt), iOfst: Int(iOfst))

    case .pageAligned:
        let pageSize = cipher.pageSize
        let src = buf.assumingMemoryBound(to: UInt8.self)
        var remaining = Int(iAmt)
        var offset = Int(iOfst)
        var inPos = 0

        while remaining > 0 {
            let pageIndex = offset / pageSize
            let within = offset % pageSize
            let n = min(pageSize - within, remaining)
            let pageOffset = pageIndex * pageSize

            var plain: [UInt8]
            if within == 0 && n == pageSize {
                plain = [UInt8](repeating: 0, count: pageSize)
                for i in 0..<pageSize { plain[i] = src[inPos + i] }
            } else {
                var existing = [UInt8](repeating: 0, count: pageSize)
                let rc = readOnDiskBlock(real, atOffset: pageOffset, pageSize: pageSize, into: &existing)
                if rc == TLK_IOERR_SHORT_READ {
                    plain = [UInt8](repeating: 0, count: pageSize)
                } else if rc == SQLITE_OK {
                    do {
                        plain = try cipher.decrypt(page: existing, pageIndex: UInt64(pageOffset))
                    } catch {
                        return tlkVFSFail("decrypt.writeRMW", pageOffset, TLK_IOERR_WRITE)
                    }
                } else {
                    return rc
                }
                for i in 0..<n { plain[within + i] = src[inPos + i] }
            }

            let encrypted: [UInt8]
            do {
                encrypted = try cipher.encrypt(page: plain, pageIndex: UInt64(pageOffset))
            } catch {
                return tlkVFSFail("encrypt.pageAligned", pageOffset, TLK_IOERR_WRITE)
            }
            let rc = writeOnDiskBlock(real, atOffset: pageOffset, pageSize: pageSize, bytes: encrypted)
            if rc != SQLITE_OK { return rc }

            inPos += n
            offset += n
            remaining -= n
        }

        return SQLITE_OK
    }
}

private let tlkXTruncate: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, sqlite3_int64) -> Int32 = { file, size in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xTruncate!(real, size)
    return rc == SQLITE_OK ? rc : tlkVFSFail("xTruncate", Int(size), rc)
}

private let tlkXSync: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, Int32) -> Int32 = { file, flags in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xSync!(real, flags)
    return rc == SQLITE_OK ? rc : tlkVFSFail("xSync", Int(flags), rc)
}

private let tlkXFileSize: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, UnsafeMutablePointer<sqlite3_int64>?) -> Int32 = { file, pSize in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xFileSize!(real, pSize)
    return rc == SQLITE_OK ? rc : tlkVFSFail("xFileSize", 0, rc)
}

private let tlkXLock: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, Int32) -> Int32 = { file, lock in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xLock!(real, lock)
    // SQLITE_BUSY is normal lock contention; anything else (e.g. an App Group IOERR_LOCK) is
    // logged for the device write-path diagnosis (P0 100064). detail = requested lock level.
    if rc != SQLITE_OK && (rc & 0xff) != SQLITE_BUSY {
        return tlkVFSFail("xLock", Int(lock), rc)
    }
    return rc
}

private let tlkXUnlock: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, Int32) -> Int32 = { file, lock in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xUnlock!(real, lock)
    return rc == SQLITE_OK ? rc : tlkVFSFail("xUnlock", Int(lock), rc)
}

private let tlkXCheckReservedLock: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, UnsafeMutablePointer<Int32>?) -> Int32 = { file, pResOut in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xCheckReservedLock!(real, pResOut)
    return rc == SQLITE_OK ? rc : tlkVFSFail(tlkLit("ux2apibjvkj44iy4vddnhxqydycbg"), 0, rc)
}

private let tlkXFileControl: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, Int32, UnsafeMutableRawPointer?) -> Int32 = { file, op, pArg in
    switch op {
    case SQLITE_FCNTL_BEGIN_ATOMIC_WRITE, SQLITE_FCNTL_COMMIT_ATOMIC_WRITE, SQLITE_FCNTL_ROLLBACK_ATOMIC_WRITE:
        // iOS/APFS offers a single atomic batch write; SQLite would then commit a set of
        // pages through the filesystem, outside our per-page xWrite, leaving the on-disk
        // pages unencrypted / unauthenticated and the first write of a fresh keyed file
        // failing with IOERR (device-only; the host/simulator do not offer this). Refuse
        // the atomic-write batch so SQLite falls back to the ordinary journalled page
        // writes our VFS encrypts. (Paired with xDeviceCharacteristics not advertising it.)
        return SQLITE_NOTFOUND
    case SQLITE_FCNTL_LOCK_TIMEOUT:
        // Apple's system VFS answers the blocking-lock timeout op with SQLITE_IOERR_VNODE
        // (errno EAGAIN) on the App Group container, and SQLite treats that as a fatal I/O
        // error — it then cannot commit a transaction or create the schema. On the device
        // this fired hundreds of times right after a fresh keyed open and brought the app
        // down (P0 100063: op 34 → rc 6922 errno 35 → "disk I/O error"). Decline it so
        // SQLite uses its ordinary polling busy-handler instead (our busy_timeout still
        // applies). SQLITE_FCNTL_LOCK_TIMEOUT is an optimisation; not supporting it is safe.
        return SQLITE_NOTFOUND
    case SQLITE_FCNTL_MMAP_SIZE:
        // Force the memory-map size to 0: a memory-mapped read would hand SQLite the raw
        // ciphertext page, bypassing decryption. (xFetch also returns nil for the same
        // reason; this keeps the pager's own mmap bookkeeping at 0.)
        if let pArg = pArg {
            pArg.assumingMemoryBound(to: sqlite3_int64.self).pointee = 0
        }
        return SQLITE_OK
    default:
        // Everything else — journal, WAL, fsync, size hints, chunk size, persist-wal,
        // VFS name, Apple-specific and any unrecognised op — must reach the real file, or
        // we break the journal/WAL/fsync. The base VFS returns SQLITE_NOTFOUND for ops it
        // does not handle, which is the correct answer for us too.
        let real = realFile(file!)
        let rc = real.pointee.pMethods!.pointee.xFileControl!(real, op, pArg)
        if rc != SQLITE_OK && rc != SQLITE_NOTFOUND {
            return tlkVFSFail("xFileControl", Int(op), rc)
        }
        return rc
    }
}

private let tlkXSectorSize: @convention(c) (UnsafeMutablePointer<sqlite3_file>?) -> Int32 = { _ in
    return TLK_SECTOR_SIZE
}

private let tlkXDeviceCharacteristics: @convention(c) (UnsafeMutablePointer<sqlite3_file>?) -> Int32 = { _ in
    // A page-reencrypting VFS cannot honour the device's atomic / batch-atomic / sequential
    // / safe-append guarantees: we read-modify-write partial pages and rewrite whole pages,
    // so a "page write is all-or-nothing" promise is false. On iOS the real APFS file
    // advertises those caps; passing them through made SQLite use atomic-batch writes and
    // memory maps that bypass our page cipher → IOERR on the first write of a fresh keyed
    // database (device-only). Advertise only POWERSAFE_OVERWRITE (writing a page does not
    // disturb bytes outside it — true for us, each page block is independent).
    return SQLITE_IOCAP_POWERSAFE_OVERWRITE
}

// MARK: - Shared-memory (WAL) + mmap shims

private let tlkXShmMap: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, Int32, Int32, Int32, UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 = { file, iPg, pgsz, isWrite, pp in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xShmMap!(real, iPg, pgsz, isWrite, pp)
    // The -shm map happens during the WAL dirty-reopen we are chasing (P0 100061 run 2).
    // SQLITE_READONLY_CANTINIT is a normal "another connection is initialising" reply.
    if rc != SQLITE_OK && rc != SQLITE_READONLY {
        return tlkVFSFail("xShmMap", Int(iPg), rc)
    }
    return rc
}

private let tlkXShmLock: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, Int32, Int32, Int32) -> Int32 = { file, offset, n, flags in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xShmLock!(real, offset, n, flags)
    // SQLITE_BUSY is a normal lock-contention reply, not a failure.
    if rc != SQLITE_OK && (rc & 0xff) != SQLITE_BUSY {
        return tlkVFSFail("xShmLock", Int(flags), rc)
    }
    return rc
}

private let tlkXShmBarrier: @convention(c) (UnsafeMutablePointer<sqlite3_file>?) -> Void = { file in
    let real = realFile(file!)
    real.pointee.pMethods!.pointee.xShmBarrier!(real)
}

private let tlkXShmUnmap: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, Int32) -> Int32 = { file, deleteFlag in
    let real = realFile(file!)
    let rc = real.pointee.pMethods!.pointee.xShmUnmap!(real, deleteFlag)
    return rc == SQLITE_OK ? rc : tlkVFSFail("xShmUnmap", Int(deleteFlag), rc)
}

// Disable memory-mapped I/O so every page read goes through xRead (and our
// decryption). SQLite falls back to xRead when xFetch yields a null pointer.
private let tlkXFetch: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, sqlite3_int64, Int32, UnsafeMutablePointer<UnsafeMutableRawPointer?>?) -> Int32 = { _, _, _, pp in
    pp?.pointee = nil
    return SQLITE_OK
}

private let tlkXUnfetch: @convention(c) (UnsafeMutablePointer<sqlite3_file>?, sqlite3_int64, UnsafeMutableRawPointer?) -> Int32 = { _, _, _ in
    return SQLITE_OK
}

// MARK: - vfs xOpen

private func tlkResolveCipher(flags: Int32, zName: String?) -> (TlkFileKind, TlkPageCipher?) {
    func cipherFor(path: String) -> TlkPageCipher? {
        guard let entry = TlkKeyRegistry.shared.lookup(path: path) else { return nil }
        return TlkPageCipher(key: entry.key, salt: entry.salt, pageSize: entry.pageSize)
    }
    func companionCipher(suffix: String) -> TlkPageCipher? {
        guard let zName = zName, zName.hasSuffix(suffix) else { return nil }
        return cipherFor(path: String(zName.dropLast(suffix.count)))
    }

    if (flags & SQLITE_OPEN_MAIN_DB) != 0 {
        return (.pageAligned, zName.flatMap { cipherFor(path: $0) })
    }
    if (flags & SQLITE_OPEN_WAL) != 0 {
        return (.wal, companionCipher(suffix: "-wal"))
    }
    if (flags & SQLITE_OPEN_MAIN_JOURNAL) != 0 {
        return (.journal, companionCipher(suffix: "-journal"))
    }
    if (flags & (SQLITE_OPEN_TEMP_DB | SQLITE_OPEN_TRANSIENT_DB)) != 0 {
        return (.pageAligned, tlkTempCipher)
    }
    if (flags & (SQLITE_OPEN_TEMP_JOURNAL | SQLITE_OPEN_SUBJOURNAL)) != 0 {
        return (.journal, tlkTempCipher)
    }
    return (.passthrough, nil)
}

/// The last path component of a file/vfs path, for diagnostics (no full path, so no App
/// Group container id or account id leaks into the log beyond the already-logged db name).
private func tlkPathTail(_ zName: UnsafePointer<CChar>?) -> String {
    guard let zName = zName else { return "<temp>" }
    return (String(cString: zName) as NSString).lastPathComponent
}

private let tlkXOpen: @convention(c) (UnsafeMutablePointer<sqlite3_vfs>?, UnsafePointer<CChar>?, UnsafeMutablePointer<sqlite3_file>?, Int32, UnsafeMutablePointer<Int32>?) -> Int32 = { _, zName, file, flags, pOutFlags in
    guard let file = file else { return SQLITE_IOERR }
    let real = realFile(file)
    let rc = tlkBaseVFS.pointee.xOpen!(tlkBaseVFS, zName, real, flags, pOutFlags)
    if rc != SQLITE_OK {
        // The companion open path for the device dirty-reopen diagnosis (P0 100061 run 2):
        // which file (-wal/-shm/-journal) and flags failed, and the errno (ENOENT=2 means a
        // missing file opened without SQLITE_OPEN_CREATE).
        NSLog("TLKSQLITE VFS xOpen FAIL rc=%d errno=%d flags=%d create=%d name=%@",
              rc, Int32(errno), flags, (flags & SQLITE_OPEN_CREATE) != 0 ? 1 : 0, tlkPathTail(zName))
        return rc
    }

    let name = zName.map { String(cString: $0) }
    let (kind, cipher) = tlkResolveCipher(flags: flags, zName: name)

    storeState(file, TlkFileState(kind: kind, cipher: cipher))
    file.pointee.pMethods = UnsafePointer(tlkIoMethodsPtr)
    return SQLITE_OK
}

// VFS-level pass-throughs instrumented for the device dirty-reopen diagnosis: a failing
// xDelete of a missing file yields SQLITE_IOERR_DELETE_NOENT (primary 10, errno ENOENT=2),
// which matches the "sqlite 10 errno 2" on reopen; xAccess/xFullPathname are the other
// path operations that run during sqlite3_open_v2. All delegate to the base VFS unchanged.
private let tlkXDelete: @convention(c) (UnsafeMutablePointer<sqlite3_vfs>?, UnsafePointer<CChar>?, Int32) -> Int32 = { _, zName, syncDir in
    let rc = tlkBaseVFS.pointee.xDelete!(tlkBaseVFS, zName, syncDir)
    if rc != SQLITE_OK {
        NSLog("TLKSQLITE VFS xDelete rc=%d errno=%d syncDir=%d name=%@", rc, Int32(errno), syncDir, tlkPathTail(zName))
        // "Already gone" is success for a delete; never let it propagate as a fatal error.
        if rc == TLK_IOERR_DELETE_NOENT {
            return SQLITE_OK
        }
    }
    return rc
}

private let tlkXAccess: @convention(c) (UnsafeMutablePointer<sqlite3_vfs>?, UnsafePointer<CChar>?, Int32, UnsafeMutablePointer<Int32>?) -> Int32 = { _, zName, flags, pResOut in
    let rc = tlkBaseVFS.pointee.xAccess!(tlkBaseVFS, zName, flags, pResOut)
    if rc != SQLITE_OK {
        NSLog("TLKSQLITE VFS xAccess rc=%d errno=%d flags=%d name=%@", rc, Int32(errno), flags, tlkPathTail(zName))
    }
    return rc
}

private let tlkXFullPathname: @convention(c) (UnsafeMutablePointer<sqlite3_vfs>?, UnsafePointer<CChar>?, Int32, UnsafeMutablePointer<CChar>?) -> Int32 = { _, zName, nOut, zOut in
    let rc = tlkBaseVFS.pointee.xFullPathname!(tlkBaseVFS, zName, nOut, zOut)
    if rc != SQLITE_OK {
        NSLog("TLKSQLITE VFS xFullPathname rc=%d errno=%d name=%@", rc, Int32(errno), tlkPathTail(zName))
    }
    return rc
}

// MARK: - Registration

private var tlkRegisterOnce: Bool = false
private let tlkRegisterLock = NSLock()

/// Registers the encrypting VFS with SQLite. Idempotent and thread-safe.
/// Must be called before opening any encrypted database.
@discardableResult
public func tlkRegisterEncryptingVFS(makeDefault: Bool = false) -> Bool {
    tlkRegisterLock.lock(); defer { tlkRegisterLock.unlock() }
    if tlkRegisterOnce { return true }

    // Defensive: already registered under our name (e.g. a prior attempt that set it
    // up but did not flip the flag)? Then we are done.
    if sqlite3_vfs_find(tlkEncryptingVFSName) != nil {
        tlkRegisterOnce = true
        return true
    }

    guard let base = sqlite3_vfs_find(nil) else { return false }
    tlkBaseVFS = base
    if tlkTempCipher == nil {
        tlkTempCipher = TlkPageCipher(key: tlkRandomBytes(32), salt: tlkRandomBytes(16))
    }

    // Build the io methods + vfs structures once and reuse them on a retry, so a
    // transient first-attempt failure (e.g. early in launch) neither leaks nor blocks
    // a later retry right before a keyed open (P0, 100059).
    if tlkIoMethodsPtr == nil {
        let methods = UnsafeMutablePointer<sqlite3_io_methods>.allocate(capacity: 1)
        methods.initialize(to: sqlite3_io_methods())
        methods.pointee.iVersion = 3
        methods.pointee.xClose = tlkXClose
        methods.pointee.xRead = tlkXRead
        methods.pointee.xWrite = tlkXWrite
        methods.pointee.xTruncate = tlkXTruncate
        methods.pointee.xSync = tlkXSync
        methods.pointee.xFileSize = tlkXFileSize
        methods.pointee.xLock = tlkXLock
        methods.pointee.xUnlock = tlkXUnlock
        methods.pointee.xCheckReservedLock = tlkXCheckReservedLock
        methods.pointee.xFileControl = tlkXFileControl
        methods.pointee.xSectorSize = tlkXSectorSize
        methods.pointee.xDeviceCharacteristics = tlkXDeviceCharacteristics
        methods.pointee.xShmMap = tlkXShmMap
        methods.pointee.xShmLock = tlkXShmLock
        methods.pointee.xShmBarrier = tlkXShmBarrier
        methods.pointee.xShmUnmap = tlkXShmUnmap
        methods.pointee.xFetch = tlkXFetch
        methods.pointee.xUnfetch = tlkXUnfetch
        tlkIoMethodsPtr = methods
    }

    if tlkVFSPtr == nil {
        let vfs = UnsafeMutablePointer<sqlite3_vfs>.allocate(capacity: 1)
        vfs.initialize(to: base.pointee) // inherit all pass-through callbacks
        vfs.pointee.pNext = nil
        vfs.pointee.zName = UnsafePointer(strdup(tlkEncryptingVFSName))
        vfs.pointee.pAppData = nil
        vfs.pointee.szOsFile = Int32(tlkRealOffset) + base.pointee.szOsFile
        vfs.pointee.xOpen = tlkXOpen
        // Instrumented pass-throughs (diagnosis only; same behaviour as the inherited base).
        vfs.pointee.xDelete = tlkXDelete
        vfs.pointee.xAccess = tlkXAccess
        vfs.pointee.xFullPathname = tlkXFullPathname
        tlkVFSPtr = vfs
    }

    let rc = sqlite3_vfs_register(tlkVFSPtr, makeDefault ? 1 : 0)
    // Verify the VFS is actually findable by name before declaring success, so a keyed
    // sqlite3_open_v2 cannot later fail with "no such vfs".
    if rc == SQLITE_OK && sqlite3_vfs_find(tlkEncryptingVFSName) != nil {
        tlkRegisterOnce = true
        return true
    }
    return false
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
