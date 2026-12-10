import Foundation

/// Telenok: which size of a photo (or of a video's or document's preview) a push downloads.
///
/// Upstream takes the largest (a 2560 px photo is ~0.5–1 MB). The extension has ~25 s, and in Russia it downloads
/// through a public MTProxy (mthell's route planner), so it takes the smallest size whose longer side is at least
/// `target`, or the largest one when all are smaller: enough for the expanded notification, a fraction of the bytes.
enum NotificationPreviewSize {
    static let target: Int32 = 800

    struct Dimensions: Equatable {
        let width: Int32
        let height: Int32

        var longerSide: Int32 {
            return max(self.width, self.height)
        }
    }

    /// The index of the size to download; nil for none. Ties go to the first.
    static func pick(_ sizes: [Dimensions]) -> Int? {
        var best: Int?
        for (index, size) in sizes.enumerated() {
            guard let current = best else {
                best = index
                continue
            }
            let side = size.longerSide
            let bestSide = sizes[current].longerSide
            if bestSide >= NotificationPreviewSize.target {
                if side >= NotificationPreviewSize.target && side < bestSide {
                    best = index
                }
            } else if side > bestSide {
                best = index
            }
        }
        return best
    }
}
