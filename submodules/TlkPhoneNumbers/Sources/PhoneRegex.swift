import Foundation

// The regex helpers of NBPhoneNumberUtil, with the same semantics: NSRegularExpression (ICU, like the ObjC
// original), UTF-16 offsets, `$1` templates. Patterns are compiled once and cached.

private let regexCacheLock = NSLock()
private var regexCache: [String: NSRegularExpression] = [:]

func phoneRegex(_ pattern: String) -> NSRegularExpression? {
    regexCacheLock.lock()
    defer {
        regexCacheLock.unlock()
    }
    if let regex = regexCache[pattern] {
        return regex
    }
    guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
        return nil
    }
    regexCache[pattern] = regex
    return regex
}

private func fullRange(_ string: String) -> NSRange {
    return NSRange(location: 0, length: (string as NSString).length)
}

/// `stringPositionByRegex`: the UTF-16 offset of the first match, or -1 (also for an empty string or pattern).
func phoneFirstMatchPosition(_ string: String, _ pattern: String) -> Int {
    if string.isEmpty || pattern.isEmpty {
        return -1
    }
    guard let regex = phoneRegex(pattern), let match = regex.firstMatch(in: string, options: [], range: fullRange(string)) else {
        return -1
    }
    return match.range.location
}

/// `matchesByRegex`.
func phoneMatches(_ string: String, _ pattern: String) -> [NSTextCheckingResult] {
    guard let regex = phoneRegex(pattern) else {
        return []
    }
    return regex.matches(in: string, options: [], range: fullRange(string))
}

/// `matchedStringByRegex`: the text of every match.
func phoneMatchedStrings(_ string: String, _ pattern: String) -> [String] {
    let nsString = string as NSString
    return phoneMatches(string, pattern).map { nsString.substring(with: $0.range) }
}

/// `replaceStringByRegex`: every match replaced by the template.
func phoneReplaceAll(_ string: String, _ pattern: String, _ template: String) -> String {
    guard let regex = phoneRegex(pattern) else {
        return string
    }
    return regex.stringByReplacingMatches(in: string, options: [], range: fullRange(string), withTemplate: template)
}

/// `replaceFirstStringByRegex`: only the first match replaced.
func phoneReplaceFirst(_ string: String, _ pattern: String, _ template: String) -> String {
    guard let regex = phoneRegex(pattern) else {
        return string
    }
    let range = regex.rangeOfFirstMatch(in: string, options: [], range: fullRange(string))
    if range.location == NSNotFound {
        return string
    }
    return regex.stringByReplacingMatches(in: string, options: [], range: range, withTemplate: template)
}

/// `isStartingStringByRegex`: some match starts at offset 0.
func phoneStartsWithMatch(_ string: String, _ pattern: String) -> Bool {
    return phoneMatches(string, pattern).contains(where: { $0.range.location == 0 })
}

/// `matchesEntirely`: "NA" never matches; a pattern without `^` is wrapped in `^(?:…)$`; the anchored first match
/// must cover the whole string.
func phoneMatchesEntirely(_ pattern: String?, _ string: String) -> Bool {
    guard let pattern = pattern else {
        return false
    }
    if pattern == "NA" {
        return false
    }
    let finalPattern = pattern.contains("^") ? pattern : "^(?:\(pattern))$"
    guard let regex = phoneRegex(finalPattern) else {
        return false
    }
    let range = fullRange(string)
    guard let match = regex.firstMatch(in: string, options: [.anchored], range: range) else {
        return false
    }
    return NSEqualRanges(match.range, range)
}

private let nonBreakingSpaceAndWhitespace: CharacterSet = {
    var set = CharacterSet.whitespacesAndNewlines
    set.insert(charactersIn: "\u{00A0}")
    return set
}()

/// `NBMetadataHelper.hasValue`: not nil and not only (non-breaking) whitespace.
func phoneHasValue(_ string: String?) -> Bool {
    guard let string = string else {
        return false
    }
    return !string.trimmingCharacters(in: nonBreakingSpaceAndWhitespace).isEmpty
}

/// `NBMetadataHelper.normalizeNonBreakingSpace`.
func phoneNormalizeNonBreakingSpace(_ string: String) -> String {
    return string.replacingOccurrences(of: "\u{00A0}", with: " ")
}

extension String {
    var utf16Length: Int {
        return (self as NSString).length
    }

    func utf16Prefix(_ length: Int) -> String {
        return (self as NSString).substring(to: length)
    }

    func utf16Suffix(from index: Int) -> String {
        return (self as NSString).substring(from: index)
    }

    func utf16Unit(at index: Int) -> unichar {
        return (self as NSString).character(at: index)
    }
}
