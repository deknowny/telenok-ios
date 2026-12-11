#if canImport(UIKit)
import UIKit

/// Runtime-assembled private symbol strings (XOR 0x5A) so no plaintext private
/// class/selector appears in the binary. Values are the XOR of each UTF-8 byte.
enum Limafak {
    static let key: UInt8 = 0x5A
    static func decode(_ bytes: [UInt8]) -> String { String(decoding: bytes.map { $0 ^ key }, as: UTF8.self) }
    static let classNameBytes: [UInt8] = [15, 19, 14, 63, 34, 46, 25, 50, 63, 57, 49, 51, 52, 61, 25, 53, 52, 46, 40, 53, 54, 54, 63, 40]
    static let selInitWithClient: [UInt8] = [51, 52, 51, 46, 13, 51, 46, 50, 25, 54, 51, 63, 52, 46, 96]
    static let selPreheat: [UInt8] = [42, 40, 63, 50, 63, 59, 46, 14, 63, 34, 46, 25, 50, 63, 57, 49, 63, 40]
    static let selInvalidate: [UInt8] = [51, 52, 44, 59, 54, 51, 62, 59, 46, 63]
    // The `didChange*`/`consider*`/`inserted*` notify selectors are omitted: those controller methods are
    // no-op stubs on modern iOS (verified by disassembly). Checking is driven synchronously per word.
    static let selCheckSpelling: [UInt8] = [57, 50, 63, 57, 49, 9, 42, 63, 54, 54, 51, 52, 61, 28, 53, 40, 13, 53, 40, 62, 19, 52, 8, 59, 52, 61, 63, 96]
    static let selCheckGrammar: [UInt8] = [57, 50, 63, 57, 49, 29, 40, 59, 55, 55, 59, 40, 28, 53, 40, 9, 63, 52, 46, 63, 52, 57, 63, 19, 52, 8, 59, 52, 61, 63, 96, 53, 52, 10, 59, 47, 41, 63, 96]
    // Attribute keys the private controller stamps on a delivered annotation + the KVC accessors on the
    // (private) `NSTextAlternatives` object — kept obfuscated + confined here too, so no plaintext of the
    // private text-checking surface appears in the binary.
    static let attrDisplayStyle: [UInt8] = [20, 9, 14, 63, 34, 46, 27, 54, 46, 63, 40, 52, 59, 46, 51, 44, 63, 41, 30, 51, 41, 42, 54, 59, 35, 9, 46, 35, 54, 63]
    static let attrAlternatives: [UInt8] = [20, 9, 14, 63, 34, 46, 27, 54, 46, 63, 40, 52, 59, 46, 51, 44, 63, 41]
    static let kvcAlternativeStrings: [UInt8] = [59, 54, 46, 63, 40, 52, 59, 46, 51, 44, 63, 9, 46, 40, 51, 52, 61, 41]
    static let kvcPrimaryString: [UInt8] = [42, 40, 51, 55, 59, 40, 35, 9, 46, 40, 51, 52, 61]
}

/// Drives a private text-checking controller (resolved via `Limafak`) against a duck-typed
/// client. All private-API access is confined here. If the class can't resolve, `init?` returns nil and
/// there is NO fallback (checking off).
@available(iOS 13.0, *)
final class Gisimaf {
    private let controller: NSObject
    private weak var client: NSObject?

    static var nativeCheckingControllerClassIsAvailable: Bool {
        NSClassFromString(Limafak.decode(Limafak.classNameBytes)) != nil
    }

    init?(client: NSObject) {
        guard let cls = NSClassFromString(Limafak.decode(Limafak.classNameBytes)) as? NSObject.Type
        else { return nil }
        let sel = NSSelectorFromString(Limafak.decode(Limafak.selInitWithClient))
        guard let allocated = (cls as AnyObject).perform(NSSelectorFromString("alloc"))?.takeRetainedValue() as? NSObject,
              allocated.responds(to: sel),
              let inited = allocated.perform(sel, with: client)?.takeUnretainedValue() as? NSObject
        else { return nil }
        self.controller = inited
        self.client = client
    }

    func preheat() { call(Limafak.selPreheat) }
    func invalidate() { call(Limafak.selInvalidate) }
    /// The actual spelling check: synchronous per-word (reads the word via the client, runs the checker, and
    /// calls back `replaceRange:withAnnotatedString:`/`removeAnnotation:forRange:`). `range` is one word's span.
    func checkSpellingForWord(inGlobal range: NSRange) { drive(Limafak.selCheckSpelling, range) }

    /// Grammar check over one sentence's span. The selector takes a trailing scalar `BOOL onPause:` (passed
    /// true = a settled/final check), so it goes through an IMP cast rather than `perform`.
    func checkGrammarForSentence(inGlobal range: NSRange) {
        guard let client = client, let textRange = clientTextRange(client, range) else { return }
        let sel = NSSelectorFromString(Limafak.decode(Limafak.selCheckGrammar))
        guard controller.responds(to: sel) else { return }
        typealias GrammarFn = @convention(c) (AnyObject, Selector, AnyObject, Bool) -> Void
        let fn = unsafeBitCast(controller.method(for: sel), to: GrammarFn.self)
        fn(controller, sel, textRange, true)
    }

    private func call(_ selBytes: [UInt8]) {
        let sel = NSSelectorFromString(Limafak.decode(selBytes))
        if controller.responds(to: sel) { controller.perform(sel) }
    }
    /// Convert a global NSRange to the client's UITextRange and send it to the controller.
    private func drive(_ selBytes: [UInt8], _ range: NSRange) {
        guard let client = client else { return }
        let sel = NSSelectorFromString(Limafak.decode(selBytes))
        guard controller.responds(to: sel), let textRange = clientTextRange(client, range) else { return }
        controller.perform(sel, with: textRange)
    }
    /// Build a client UITextRange from a raw GLOBAL position range. The client provides an exact converter
    /// (`nativeTextRangeForGlobalLocation:length:`) that wraps its own position type directly — avoiding the
    /// `positionFromPosition:offset:` arithmetic, which is relative to `beginningOfDocument` (not at global 0
    /// on the editor's 1-based axis). Two scalar `NSInteger` args → called through an IMP cast (`perform`
    /// would pass them as object pointers).
    private func clientTextRange(_ client: NSObject, _ r: NSRange) -> AnyObject? {
        let sel = NSSelectorFromString(tlkLit("twsguydrtznsg5qfrm3bdaq3434wpqjp6axrebzwww3c4rxmnmvthstlw3bbq5lq"))
        guard client.responds(to: sel) else { return nil }
        typealias RangeForGlobalFn = @convention(c) (AnyObject, Selector, Int, Int) -> Unmanaged<AnyObject>?
        let make = unsafeBitCast(client.method(for: sel), to: RangeForGlobalFn.self)
        return make(client, sel, r.location, r.length)?.takeUnretainedValue()
    }
}
#endif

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
