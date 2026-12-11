import Foundation

// The search form of a string: combining marks stripped ("é" → "e"), then optionally the Latin transliteration in its
// place or appended after a space ("привет" → "privet" / "привет privet"). Was the StringTransliteration ObjC module
// (postboxTransformedString), used by the Postbox search index and the member search (t-telenok-ios-objc-swift-2).
public func tlkSearchTransformedString(_ string: String, replaceWithTransliterated: Bool, appendTransliterated: Bool) -> String {
    let stripped = string.applyingTransform(.stripCombiningMarks, reverse: false) ?? string
    if !replaceWithTransliterated && !appendTransliterated {
        return stripped
    }
    let transliterated = stripped.applyingTransform(.toLatin, reverse: false) ?? stripped
    if replaceWithTransliterated {
        return transliterated
    }
    return stripped + " " + transliterated
}
