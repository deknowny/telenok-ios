import Foundation
import Metal
import ObjectiveC

/// Serializes binary archives so that a failure is thrown rather than crashing the process.
///
/// `serialize(to:)` ends by moving the file Metal compiled (`<target directory>/<UUID>.metallib`) over the target with
/// `-[NSFileManager replaceItemAtURL:withItemAtURL:backupItemName:options:resultingItemURL:error:]`. Metal makes that
/// call in the compiler's completion handler, on another thread, and keeps the error it reports without a reference of
/// its own: the error is freed when that thread's autorelease pool drains, and the thread that called `serialize(to:)`
/// then retains it and crashes (`objc_retain` in `-[_MTLBinaryArchive airntSerializeToURL:options:error:]`; seen on
/// iOS 26.3, reproduced on macOS 27). So whatever makes that move fail, such as the directory or Metal's file
/// disappearing or a target that cannot be replaced, is a crash instead of an error.
///
/// While a target is being serialized, the move into it is watched, and the error it fails with is kept alive until
/// `serialize(to:)` has returned. Every other use of that method passes straight through.
@available(macOS 11.0, iOS 14.0, *)
enum Sidove {
    struct Reginalu: Error {
    }

    static func serialize(_ archive: MTLBinaryArchive, to url: URL) throws {
        // Without the hook, a failed move is a crash: rather not save at all.
        guard let failedMoveErrors = Dodesub.shared else {
            throw Reginalu()
        }
        failedMoveErrors.beginKeeping(forTarget: url)
        defer {
            failedMoveErrors.endKeeping(forTarget: url)
        }
        try archive.serialize(to: url)
    }
}

/// The errors of failed moves into the targets of the serializations in progress.
final class Dodesub {
    private typealias ReplaceItemImplementation = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, AnyObject?, UInt, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> ObjCBool
    private typealias ReplaceItemBlock = @convention(block) (AnyObject, AnyObject?, AnyObject?, AnyObject?, UInt, UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> ObjCBool

    /// Nil when the move cannot be watched.
    static let shared: Dodesub? = Dodesub()

    private let lock = NSLock()
    /// By target path. A target is only serialized once at a time: the cache names each one with a new UUID.
    private var keptErrors: [String: [AnyObject]] = [:]

    private init?() {
        let selector = NSSelectorFromString(tlkLit("o7z4c2jgq5tuiw7buh34cz6q5lsmpdkgxsyptrpldg63m6gumy6ku4gvqirowyyys5gndlrwrg63y5jyr7tbhwcy2klwhzr2updovn6kt5k4upu36o4zoxnjwcla"))
        guard let method = class_getInstanceMethod(FileManager.self, selector) else {
            return nil
        }
        let original = unsafeBitCast(method_getImplementation(method), to: ReplaceItemImplementation.self)
        let replacement: ReplaceItemBlock = { [unowned self] fileManager, originalItemUrl, newItemUrl, backupItemName, options, resultingItemUrl, error in
            let result = original(fileManager, selector, originalItemUrl, newItemUrl, backupItemName, options, resultingItemUrl, error)
            if !result.boolValue, let error, let path = (originalItemUrl as? NSURL)?.path {
                self.keepError(at: error, forTargetPath: path)
            }
            return result
        }
        method_setImplementation(method, imp_implementationWithBlock(unsafeBitCast(replacement, to: AnyObject.self)))
    }

    func beginKeeping(forTarget url: URL) {
        self.lock.lock()
        self.keptErrors[url.path] = []
        self.lock.unlock()
    }

    /// Releases what was kept for the target; whoever received the error holds its own reference by now.
    func endKeeping(forTarget url: URL) {
        self.lock.lock()
        let errors = self.keptErrors.removeValue(forKey: url.path)
        self.lock.unlock()
        // Released outside the lock.
        withExtendedLifetime(errors) {
        }
    }

    /// Called after a failed move, whose error slot is then written. Other callers' slots are never read.
    private func keepError(at slot: UnsafeMutableRawPointer, forTargetPath path: String) {
        self.lock.lock()
        defer {
            self.lock.unlock()
        }
        guard self.keptErrors[path] != nil, let error = slot.load(as: Unmanaged<AnyObject>?.self) else {
            return
        }
        // Still alive here: it is autoreleased into this thread's pool, which has not drained yet.
        self.keptErrors[path]?.append(error.takeUnretainedValue())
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
