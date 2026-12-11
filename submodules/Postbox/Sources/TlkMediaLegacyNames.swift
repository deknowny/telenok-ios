import Foundation

/// The media files a box kept before 1.0.100076 under their old names (t-telenok-ios-theme-carry). A media box names each
/// file after its resource id (MediaBox.fileNameForId), and the uniq pass 1e3c19ad3f gave eight kinds of id a new head
/// ("…-cloud-document-2-123" → "tlk-cloud-document-2-123"). Every file stored before kept its old name and was no longer
/// found: in accounts-metadata the file of a cloud theme (the app came up in the light stock theme), a wallpaper's image,
/// and in each account's box media that cannot be fetched again (secret chats, local and edited files).
///
/// Once per box, before it opens, every file under an old name takes the new one: the box's own files, partial files,
/// their .meta and the cached representations. Nothing is deleted; a file whose new name is taken stays as it is.
public enum TlkMediaLegacyNames {
    /// The marker beside the box, `<parent>/tlk-media-names-v1-<box folder>`: the box was carried over.
    public static let markerPrefix = "tlk-media-names-v1-"

    // The old head is assembled so the binary does not carry the word whole (as the keychain service names in uniq L).
    private static let legacyHead = ["tele", "gram-"].joined()
    private static let currentHead = "tlk-"

    /// What follows the head in each kind of id 1e3c19ad3f renamed (SyncCore_CloudFileMediaResource.swift,
    /// SyncCore_SecureFileMediaResource.swift).
    public static let renamedKinds: [String] = [
        "cloud-file-",
        "cloud-photo-size-",
        "cloud-document-size-",
        "peer-photo-size-",
        "stickerpackthumbnail-",
        "cloud-document-",
        "local-file-",
        "secure-file-",
    ]

    /// The current name of a file stored under an old id, or nil when the name is not an old id.
    public static func currentName(forStoredName name: String) -> String? {
        guard name.hasPrefix(legacyHead) else {
            return nil
        }
        let rest = name.dropFirst(legacyHead.count)
        for kind in renamedKinds where rest.hasPrefix(kind) {
            return currentHead + rest
        }
        return nil
    }

    public struct Outcome: Equatable {
        public var renamed: Int
        public var kept: Int

        public init(renamed: Int, kept: Int) {
            self.renamed = renamed
            self.kept = kept
        }
    }

    public static func markerPath(mediaBasePath: String) -> String {
        let box = mediaBasePath as NSString
        return (box.deletingLastPathComponent as NSString).appendingPathComponent(markerPrefix + box.lastPathComponent)
    }

    /// Carries the box at `mediaBasePath` over once; nil when it was carried over before.
    @discardableResult
    public static func carryOver(mediaBasePath: String) -> Outcome? {
        let fileManager = FileManager.default
        let marker = markerPath(mediaBasePath: mediaBasePath)
        if fileManager.fileExists(atPath: marker) {
            return nil
        }
        var outcome = Outcome(renamed: 0, kept: 0)
        for directory in [mediaBasePath, mediaBasePath + "/cache", mediaBasePath + "/short-cache"] {
            guard let names = try? fileManager.contentsOfDirectory(atPath: directory) else {
                continue
            }
            for name in names {
                guard let current = currentName(forStoredName: name) else {
                    continue
                }
                // RENAME_EXCL: never over a file already under the new name.
                if renamex_np(directory + "/" + name, directory + "/" + current, UInt32(RENAME_EXCL)) == 0 {
                    outcome.renamed += 1
                } else {
                    outcome.kept += 1
                }
            }
        }
        if fileManager.fileExists(atPath: (marker as NSString).deletingLastPathComponent) {
            let _ = fileManager.createFile(atPath: marker, contents: Data())
        }
        return outcome
    }
}
