import Foundation
import CoreGraphics

/// Telenok's adaptive feed (owner 16.11; the concept is `FeedAdaptiveLayout` of the old Telenok client, branch
/// feedlayout c4d2509): a card's layout follows what leads in the post, and the reader's «visuality» v (0 a reader of
/// text … 1 a looker at pictures) moves the thresholds.
///
/// | post                         | v ≈ 0.2 (текстовик)          | v ≈ 0.85 (визуал)                 |
/// |------------------------------|------------------------------|-----------------------------------|
/// | photo, text 1–2 lines        | full width, ≤ 4:3            | full width, own shape up to 4:5    |
/// | photo, text 3–7 lines        | thumbnail on the right       | full width (v ≥ 0.5)               |
/// | photo, long text             | thumbnail on the right       | short banner, ≤ 16:9 (v ≥ 0.75)    |
/// | album                        | one row of tiles, «+N»       | 2×2 grid, «+N» (v ≥ 0.6)           |
/// | video                        | compact 16:9 beside the text | wide 16:9 (v ≥ 0.5)                |
/// | link                         | card, picture on the right   | card, picture on top (v ≥ 0.7)     |
/// | text only                    | text                         | text                               |
/// Thumbnails grow with v: 72 + 16·v pt.
public enum TelenokFeedPostShape: Equatable {
    case textOnly
    /// One picture and at most two lines of text: the picture is the post.
    case photoLead
    /// One picture and a few lines (news, a product).
    case photoBalanced
    /// One picture under a long text (an author's column).
    case photoTextLead
    case album(count: Int)
    case video(vertical: Bool)
    case link(hasImage: Bool)

    /// Lines of text at the feed column's width, roughly (≈ 40 characters a line at 16 pt).
    public static func lines(_ text: String) -> Int {
        if text.isEmpty {
            return 0
        }
        return text.split(separator: "\n", omittingEmptySubsequences: false).reduce(0) { result, line in
            return result + max(1, Int((Double(line.count) / 40.0).rounded(.up)))
        }
    }

    public enum Media: Equatable {
        case photo
        case album(count: Int)
        case video(aspect: CGFloat)
        case link(hasImage: Bool)
    }

    public static func of(text: String, media: Media?) -> TelenokFeedPostShape {
        switch media {
        case .photo:
            let n = lines(text)
            return n <= 2 ? .photoLead : (n <= 7 ? .photoBalanced : .photoTextLead)
        case let .album(count):
            return .album(count: count)
        case let .video(aspect):
            return .video(vertical: aspect < 0.9)
        case let .link(hasImage):
            return .link(hasImage: hasImage)
        case nil:
            return .textOnly
        }
    }
}

public enum TelenokFeedAdaptiveLayout: Equatable {
    case textOnly
    /// A square on the right of the text.
    case thumbnail(size: CGFloat)
    /// Under the text, the column's width, no taller than `maxTall` × width (cropped to fill).
    case wide(maxTall: CGFloat)
    /// A row of square tiles; the last one dimmed with «+N» when there are more.
    case strip(tile: CGFloat, shown: Int)
    /// Two by two, the fourth dimmed with «+N» when there are more.
    case grid
    /// A 16:9 poster beside the text, a play mark and the duration.
    case videoCompact(width: CGFloat)
    case videoWide(maxTall: CGFloat)
    case linkThumbnail
    case linkWide

    public static func thumbnailSize(_ v: Double) -> CGFloat {
        return (72.0 + 16.0 * CGFloat(min(max(v, 0.0), 1.0))).rounded()
    }

    /// 0 below v = 0.4, 1 above 0.8: how far a picture may grow past 4:3 towards 4:5.
    private static func grow(_ v: Double) -> CGFloat {
        return CGFloat(min(max((v - 0.4) / 0.4, 0.0), 1.0))
    }

    public static func of(_ shape: TelenokFeedPostShape, v: Double) -> TelenokFeedAdaptiveLayout {
        let thumb = thumbnailSize(v)
        switch shape {
        case .textOnly:
            return .textOnly
        case .photoLead:
            return .wide(maxTall: 0.75 + 0.5 * grow(v))
        case .photoBalanced:
            return v >= 0.5 ? .wide(maxTall: 0.75 + 0.5 * grow(v)) : .thumbnail(size: thumb)
        case .photoTextLead:
            return v >= 0.75 ? .wide(maxTall: 0.5625) : .thumbnail(size: thumb)
        case let .album(n):
            return v >= 0.6 && n >= 3 ? .grid : .strip(tile: thumb - 4.0, shown: min(n, 4))
        case let .video(vertical):
            return v >= 0.5 ? .videoWide(maxTall: vertical ? 1.25 : 0.5625) : .videoCompact(width: (thumb * 16.0 / 9.0 * 0.82).rounded())
        case let .link(hasImage):
            if !hasImage {
                return .linkThumbnail
            }
            return v >= 0.7 ? .linkWide : .linkThumbnail
        }
    }

    /// A looker's wide pictures take the whole card; a reader's stay in the text column.
    public static func bleeds(v: Double) -> Bool {
        return v >= 0.5
    }
}

/// Counts as the concept writes them: 640, 3,1K, 44K, 1,2M.
public func telenokFeedCount(_ n: Int) -> String {
    if n < 1000 {
        return "\(n)"
    }
    if n < 1_000_000 {
        let v = Double(n) / 1000.0
        let s = v < 10.0 ? String(format: "%.1f", v) : "\(Int(v))"
        return s.replacingOccurrences(of: ".0", with: "").replacingOccurrences(of: ".", with: ",") + "K"
    }
    return String(format: "%.1f", Double(n) / 1_000_000.0).replacingOccurrences(of: ".0", with: "").replacingOccurrences(of: ".", with: ",") + "M"
}

/// «сейчас», «12 мин», «3 ч», «вчера», «12 нояб.».
public func telenokFeedAgo(date: Int32, now: Int32) -> String {
    let delta = max(0, Int(now) - Int(date))
    if delta < 60 {
        return "сейчас"
    }
    if delta < 3600 {
        return "\(delta / 60) мин"
    }
    if delta < 24 * 3600 {
        return "\(delta / 3600) ч"
    }
    if delta < 48 * 3600 {
        return "вчера"
    }
    let formatter = DateFormatter()
    formatter.locale = Locale(identifier: "ru_RU")
    formatter.dateFormat = "d MMM"
    return formatter.string(from: Date(timeIntervalSince1970: TimeInterval(date)))
}
