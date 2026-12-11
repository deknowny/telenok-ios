import Foundation
import ObjectiveC
import UIKit

// The app's bundle: the main bundle of the app, or the app around an extension (.appex) or an embedded framework.
// Once per process, as the stock AppBundle.m did (objc-audit 3).
private let resolvedAppBundle: Bundle = {
    let bundle = Bundle.main
    let url = bundle.bundleURL
    let outer: URL?
    switch url.pathExtension {
    case "appex", "framework":
        outer = url.deletingLastPathComponent().deletingLastPathComponent()
    case "Frameworks":
        outer = url.deletingLastPathComponent()
    default:
        outer = nil
    }
    _ = tlkResourceNamesInstalled
    if let outer = outer, let app = Bundle(url: outer) {
        return app
    }
    return bundle
}()

public func getAppBundle() -> Bundle {
    return resolvedAppBundle
}

/// Installs the lookup of renamed bundle resources (below); getAppBundle() does it too. Call it before the first
/// resource is looked up through Bundle.main without getAppBundle().
public func tlkInstallBundleResourceNames() {
    _ = tlkResourceNamesInstalled
}

// Telenok: loose resource files of the app (animations .tgs/.json, .svg, .bin, web scripts, ...) are bundled under
// ciphered names: "anim_copy.json" is "<cipher of anim_copy>.json" (telenok-scripts/uniq/uniq_resources.py, OD-349).
// The code keeps asking for the plain name: every NSBundle path/URL lookup first tries the ciphered name, then the
// name as asked, so a file that is not renamed (sounds, fonts, images, other bundles) loads as before.
// Extensions of the renamed files: uniq_resources.py RENAMED_EXT (the codemod checks this list matches).
private let tlkRenamedResourceExtensions: Set<String> = ["tgs", "json", "svg", "bin", "js", "html", "txt", "tgv", "webp", "resource", "placeholder", "m4v"]

private func tlkRenamedResource(_ name: String?, _ ext: String?) -> (String, String?)? {
    guard let name = name, !name.isEmpty, !name.contains("/") else {
        return nil
    }
    if let ext = ext, !ext.isEmpty {
        guard tlkRenamedResourceExtensions.contains(ext.lowercased()) else {
            return nil
        }
        return (tlkEncodeName(name), ext)
    }
    guard let dot = name.lastIndex(of: "."), dot != name.startIndex else {
        return nil
    }
    let fileExt = String(name[name.index(after: dot)...])
    guard tlkRenamedResourceExtensions.contains(fileExt.lowercased()) else {
        return nil
    }
    return (tlkEncodeName(String(name[..<dot])) + "." + fileExt, nil)
}

extension Bundle {
    @objc(tlk_pathForResource:ofType:)
    fileprivate dynamic func tlk_path(forResource name: String?, ofType ext: String?) -> String? {
        // After the exchange this selector runs NSBundle's own implementation.
        if let (own, ownExt) = tlkRenamedResource(name, ext), let path = self.tlk_path(forResource: own, ofType: ownExt) {
            return path
        }
        return self.tlk_path(forResource: name, ofType: ext)
    }

    @objc(tlk_pathForResource:ofType:inDirectory:)
    fileprivate dynamic func tlk_path(forResource name: String?, ofType ext: String?, inDirectory subpath: String?) -> String? {
        if let (own, ownExt) = tlkRenamedResource(name, ext), let path = self.tlk_path(forResource: own, ofType: ownExt, inDirectory: subpath) {
            return path
        }
        return self.tlk_path(forResource: name, ofType: ext, inDirectory: subpath)
    }

    @objc(tlk_URLForResource:withExtension:)
    fileprivate dynamic func tlk_url(forResource name: String?, withExtension ext: String?) -> URL? {
        if let (own, ownExt) = tlkRenamedResource(name, ext), let url = self.tlk_url(forResource: own, withExtension: ownExt) {
            return url
        }
        return self.tlk_url(forResource: name, withExtension: ext)
    }

    @objc(tlk_URLForResource:withExtension:subdirectory:)
    fileprivate dynamic func tlk_url(forResource name: String?, withExtension ext: String?, subdirectory subpath: String?) -> URL? {
        if let (own, ownExt) = tlkRenamedResource(name, ext), let url = self.tlk_url(forResource: own, withExtension: ownExt, subdirectory: subpath) {
            return url
        }
        return self.tlk_url(forResource: name, withExtension: ext, subdirectory: subpath)
    }
}

private let tlkResourceNamesInstalled: Bool = {
    let pairs = [
        ("pathForResource:ofType:", "tlk_pathForResource:ofType:"),
        ("pathForResource:ofType:inDirectory:", "tlk_pathForResource:ofType:inDirectory:"),
        ("URLForResource:withExtension:", "tlk_URLForResource:withExtension:"),
        ("URLForResource:withExtension:subdirectory:", "tlk_URLForResource:withExtension:subdirectory:"),
    ]
    for (stock, own) in pairs {
        guard let a = class_getInstanceMethod(Bundle.self, NSSelectorFromString(stock)), let b = class_getInstanceMethod(Bundle.self, NSSelectorFromString(own)) else {
            assertionFailure("NSBundle has no \(stock)")
            continue
        }
        method_exchangeImplementations(a, b)
    }
    return true
}()

public extension UIImage {
    /// An image set of the app's asset catalogs, looked up in the app's bundle (also from an extension).
    convenience init?(bundleImageName: String) {
        // Telenok: the image sets of the app's catalogs have ciphered names of what the code asks for ("Chat List/Tabs/IconSettings"
        // is the set "Chat List/Tabs/<cipher of IconSettings>"; telenok-scripts/uniq/uniq_assets.py). A name outside them (an app
        // icon, a loose file) loads as asked. A literal of the code that already spells a set's own name (uniq_assets.py writes
        // them, OD-360) loads as asked at once.
        let bundle = getAppBundle()
        let name = UIImage(named: bundleImageName, in: bundle, compatibleWith: nil) != nil ? bundleImageName : UIImage.tlkBundleImageName(bundleImageName)
        self.init(named: name, in: bundle, compatibleWith: nil)
    }

    private static func tlkBundleImageName(_ name: String) -> String {
        guard let slash = name.range(of: "/", options: .backwards) else {
            return tlkEncodeName(name)
        }
        return String(name[..<slash.upperBound]) + tlkEncodeName(String(name[slash.upperBound...]))
    }
}

// Telenok: bundled names (Localizable keys, image sets) are ciphered with the seed of telenok-scripts/uniq/salt.txt:
// UTF-8 XOR a SplitMix64 keystream, base32 lowercase (telenok-scripts/uniq/uniq_names.py, written by uniq_assets.py).
private let tlkNameSeed: UInt64 = 0xBB6C85CC807B9B16

private func tlkNameKeystream(_ count: Int) -> [UInt8] {
    var state = tlkNameSeed ^ (UInt64(count) &* 0x9E3779B97F4A7C15)
    var out: [UInt8] = []
    out.reserveCapacity(count + 8)
    while out.count < count {
        state = state &+ 0x9E3779B97F4A7C15
        var z = state
        z = (z ^ (z >> 30)) &* 0xBF58476D1CE4E5B9
        z = (z ^ (z >> 27)) &* 0x94D049BB133111EB
        z = z ^ (z >> 31)
        for i in 0 ..< 8 {
            out.append(UInt8(truncatingIfNeeded: z >> UInt64(8 * i)))
        }
    }
    return Array(out.prefix(count))
}

private func tlkEncodeName(_ text: String) -> String {
    let alphabet = Array("abcdefghijklmnopqrstuvwxyz234567".utf8)
    let data = Array(text.utf8)
    let keystream = tlkNameKeystream(data.count)
    var out: [UInt8] = []
    out.reserveCapacity(data.count * 8 / 5 + 1)
    var acc: UInt32 = 0
    var bits = 0
    for i in 0 ..< data.count {
        acc = (acc << 8) | UInt32(data[i] ^ keystream[i])
        bits += 8
        while bits >= 5 {
            bits -= 5
            out.append(alphabet[Int((acc >> UInt32(bits)) & 31)])
        }
    }
    if bits > 0 {
        out.append(alphabet[Int((acc << UInt32(5 - bits)) & 31)])
    }
    return String(decoding: out, as: UTF8.self)
}
