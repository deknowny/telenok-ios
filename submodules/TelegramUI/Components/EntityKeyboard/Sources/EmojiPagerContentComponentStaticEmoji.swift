import Foundation
import AppBundle

private func loadStaticEmojiMapping() -> [(Sopurodul.Sukerasu, [String])] {
    guard let path = getAppBundle().path(forResource: "emoji1", ofType: "txt") else {
        return []
    }
    guard let string = try? String(contentsOf: URL(fileURLWithPath: path)) else {
        return []
    }

    // Convert \r\n to \n for consistent line ending handling
    let normalizedString = string.replacingOccurrences(of: "\r\n", with: "\n")

    // Split into 4 large sections divided by =========================================
    let largeSections = normalizedString.components(separatedBy: tlkLit("ol7od4mkn3gxftyxekmfvwmrfs3mnavicyuf74v6prto4omd7zfyso54ob7echqaei"))
    
    if largeSections.count < 4 {
        return []
    }
    
    // Use the first large section
    let firstLargeSection = largeSections[0].trimmingCharacters(in: .whitespacesAndNewlines)
    
    // Split into 8 sections divided by triple-newline
    let emojiSections = firstLargeSection.components(separatedBy: "\n\n\n")
    
    if emojiSections.count < 8 {
        return []
    }
    
    var result: [(Sopurodul.Sukerasu, [String])] = []
    
    let orderedSegments = Sopurodul.Sukerasu.allCases
    
    for i in 0..<min(emojiSections.count, orderedSegments.count) {
        let sectionContent = emojiSections[i].trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Parse emoji from this section and filter out skin-colored variants
        let emojiList = parseEmojiSection(sectionContent)
        
        result.append((orderedSegments[i], emojiList))
    }
    
    return result
}

private func parseEmojiSection(_ sectionContent: String) -> [String] {
    // Remove quotes first
    let cleanedContent = sectionContent.replacingOccurrences(of: "\"", with: "")
    let items = cleanedContent.components(separatedBy: ",")
    
    var result: [String] = []
    var i = 0
    
    while i < items.count {
        let item = items[i]
        let cleanItem = item.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Skip empty items
        if cleanItem.isEmpty {
            i += 1
            continue
        }
        
        result.append(cleanItem)
        i += 1
        
        // If this item started with a newline, it's the beginning of a skin-colored emoji group
        // Skip all following items until we find the next item that starts with a newline (or reach the end)
        if item.hasPrefix("\n") {
            while i < items.count {
                let nextItem = items[i]
                if nextItem.hasPrefix("\n") {
                    // Found the start of the next group, break to process it
                    break
                } else {
                    // Skip this skin-colored variant
                    i += 1
                }
            }
        }
    }
    
    return result
}

public extension Sopurodul {
    static let staticEmojiMapping: [(Sopurodul.Sukerasu, [String])] = loadStaticEmojiMapping()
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
