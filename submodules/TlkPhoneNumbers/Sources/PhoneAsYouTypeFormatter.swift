import Foundation

/// Port of `NBAsYouTypeFormatter` (libPhoneNumber-iOS): formats a number digit by digit while it is typed and
/// remembers what stands before the national number (`+7 `, `8 `, an IDD). Same metadata, same steps, same output.
public final class PhoneAsYouTypeFormatter {
    private static let digitPlaceholder = "\u{2008}"
    private static let separatorBeforeNationalNumber = " "
    private static let minLeadingDigitsLength = 3
    private static let nationalPrefixSeparatorsPattern = "[- ]"
    private static let characterClassPattern = "\\[([^\\[\\]])*\\]"
    private static let standaloneDigitPattern = tlkLit("g24fmvbpsmrqe2kz6bmz5k7ixa")
    private static let eligibleFormatPattern = tlkLit("67fo754c6chsw7q6mead6772oknb4wsa4y2svgviri3smna57pugtrn7h3agszdb5ryfqaog26xaztmbg7b2fwy3si7hvxhomeisbgo2rgaynk27xtowemxyld7ujkwcfpkdatm6fi25wwp3yhegj367boodyjvxav7agviyawx2qssmp73o2s7emoqkhqnw7zbb53m46m4ui27kl2o6gegb534puyxadcue6")

    private let defaultMetadata: PhoneRegionMetadata
    private var currentMetadata: PhoneRegionMetadata

    private var currentOutput = ""
    private var currentFormattingPattern = ""
    private var nationalPrefixExtracted = ""
    private var formattingTemplate = ""
    private var accruedInput = ""
    private var prefixBeforeNationalNumber = ""
    private var accruedInputWithoutFormatting = ""
    private var nationalNumber = ""
    private var ableToFormat = true
    private var inputHasFormatting = false
    private var isCompleteNumber = false
    private var isExpectingCountryCallingCode = false
    private var shouldAddSpaceAfterNationalPrefix = false
    private var lastMatchPosition = 0
    private var possibleFormats: [PhoneNumberFormatRule] = []

    public init(regionCode: String) {
        let metadata = PhoneAsYouTypeFormatter.metadata(forRegion: regionCode)
        self.defaultMetadata = metadata
        self.currentMetadata = metadata
    }

    /// What has been entered before the national number: IDD or `+`, the calling code, a national prefix.
    public var regionPrefix: String {
        return self.prefixBeforeNationalNumber
    }

    /// `getMetadataForRegion_`: the metadata of the main region of the region's calling code.
    private static func metadata(forRegion regionCode: String) -> PhoneRegionMetadata {
        let countryCallingCode = phoneCountryCode(forRegion: regionCode)
        let mainCountry = phoneRegionCode(forCountryCode: countryCallingCode)
        if let metadata = PhoneMetadataStore.shared.metadata(forRegion: mainCountry) {
            return metadata
        }
        return PhoneRegionMetadata(emptyWithInternationalPrefix: "NA")
    }

    public func clear() {
        self.currentOutput = ""
        self.accruedInput = ""
        self.accruedInputWithoutFormatting = ""
        self.formattingTemplate = ""
        self.lastMatchPosition = 0
        self.currentFormattingPattern = ""
        self.prefixBeforeNationalNumber = ""
        self.nationalPrefixExtracted = ""
        self.nationalNumber = ""
        self.ableToFormat = true
        self.inputHasFormatting = false
        self.isCompleteNumber = false
        self.isExpectingCountryCallingCode = false
        self.possibleFormats.removeAll()
        self.shouldAddSpaceAfterNationalPrefix = false
        if self.currentMetadata !== self.defaultMetadata {
            self.currentMetadata = self.defaultMetadata
        }
    }

    /// `inputString:`: clears, then enters the string one UTF-16 unit at a time.
    public func inputString(_ string: String) -> String {
        self.clear()
        var result = ""
        let nsString = string as NSString
        for i in 0 ..< nsString.length {
            result = self.inputDigit(nsString.substring(with: NSRange(location: i, length: 1)))
        }
        return result
    }

    public func inputDigit(_ nextChar: String) -> String {
        if nextChar.isEmpty {
            return self.currentOutput
        }
        self.currentOutput = self.inputDigitInternal(nextChar)
        return self.currentOutput
    }

    private func inputDigitInternal(_ nextCharIn: String) -> String {
        var nextChar = nextCharIn
        self.accruedInput += nextChar

        if !self.isDigitOrLeadingPlusSign(nextChar) {
            self.ableToFormat = false
            self.inputHasFormatting = true
        } else {
            nextChar = self.normalizeAndAccrueDigitsAndPlusSign(nextChar)
        }

        if !self.ableToFormat {
            if self.inputHasFormatting {
                return self.accruedInput
            } else if self.attemptToExtractIdd() {
                if self.attemptToExtractCountryCallingCode() {
                    return self.attemptToChoosePatternWithPrefixExtracted()
                }
            } else if self.ableToExtractLongerNdd() {
                self.prefixBeforeNationalNumber += PhoneAsYouTypeFormatter.separatorBeforeNationalNumber
                return self.attemptToChoosePatternWithPrefixExtracted()
            }
            return self.accruedInput
        }

        let accruedLength = self.accruedInputWithoutFormatting.utf16Length
        if accruedLength < 3 {
            return self.accruedInput
        }
        if accruedLength == 3 {
            if self.attemptToExtractIdd() {
                self.isExpectingCountryCallingCode = true
            } else {
                self.nationalPrefixExtracted = self.removeNationalPrefixFromNationalNumber()
                return self.attemptToChooseFormattingPattern()
            }
        }
        // Length 3 with an IDD falls through here, as in the stock switch.
        if self.isExpectingCountryCallingCode {
            if self.attemptToExtractCountryCallingCode() {
                self.isExpectingCountryCallingCode = false
            }
            return self.prefixBeforeNationalNumber + self.nationalNumber
        }

        if !self.possibleFormats.isEmpty {
            let tempNationalNumber = self.inputDigitHelper(nextChar)
            let formattedNumber = self.attemptToFormatAccruedDigits()
            if !formattedNumber.isEmpty {
                return formattedNumber
            }
            self.narrowDownPossibleFormats(self.nationalNumber)
            if self.maybeCreateNewTemplate() {
                return self.inputAccruedNationalNumber()
            }
            if self.ableToFormat {
                return self.appendNationalNumber(tempNationalNumber)
            } else {
                return self.accruedInput
            }
        } else {
            return self.attemptToChooseFormattingPattern()
        }
    }

    private func attemptToChoosePatternWithPrefixExtracted() -> String {
        self.ableToFormat = true
        self.isExpectingCountryCallingCode = false
        self.possibleFormats.removeAll()
        return self.attemptToChooseFormattingPattern()
    }

    private func ableToExtractLongerNdd() -> Bool {
        if !self.nationalPrefixExtracted.isEmpty {
            self.nationalNumber = self.nationalPrefixExtracted + self.nationalNumber
            let prefix = self.prefixBeforeNationalNumber as NSString
            let lastRange = prefix.range(of: self.nationalPrefixExtracted, options: .backwards)
            if lastRange.location != NSNotFound {
                self.prefixBeforeNationalNumber = prefix.substring(to: lastRange.location)
            }
        }
        return self.nationalPrefixExtracted != self.removeNationalPrefixFromNationalNumber()
    }

    private func isDigitOrLeadingPlusSign(_ nextChar: String) -> Bool {
        let isDigit = !phoneMatches(nextChar, "([\(phoneValidDigits)])").isEmpty
        let isPlus = !phoneMatches(nextChar, "[\(phonePlusChars)]+").isEmpty
        return isDigit || (self.accruedInput.utf16Length == 1 && isPlus)
    }

    private func attemptToFormatAccruedDigits() -> String {
        let nationalNumber = self.nationalNumber
        for numberFormat in self.possibleFormats {
            let pattern = numberFormat.pattern
            if !phoneMatches(nationalNumber, "^(?:\(pattern))$").isEmpty {
                if let rule = numberFormat.nationalPrefixFormattingRule, !rule.isEmpty {
                    self.shouldAddSpaceAfterNationalPrefix = !phoneMatches(rule, PhoneAsYouTypeFormatter.nationalPrefixSeparatorsPattern).isEmpty
                } else {
                    self.shouldAddSpaceAfterNationalPrefix = false
                }
                let formattedNumber = phoneReplaceAll(nationalNumber, pattern, numberFormat.format)
                return self.appendNationalNumber(formattedNumber)
            }
        }
        return ""
    }

    private func appendNationalNumber(_ nationalNumber: String) -> String {
        let prefixLength = self.prefixBeforeNationalNumber.utf16Length
        if self.shouldAddSpaceAfterNationalPrefix && prefixLength > 0 && self.prefixBeforeNationalNumber.utf16Unit(at: prefixLength - 1) != 0x20 {
            return self.prefixBeforeNationalNumber + PhoneAsYouTypeFormatter.separatorBeforeNationalNumber + nationalNumber
        } else {
            return self.prefixBeforeNationalNumber + nationalNumber
        }
    }

    private func attemptToChooseFormattingPattern() -> String {
        let nationalNumber = self.nationalNumber
        if nationalNumber.utf16Length >= PhoneAsYouTypeFormatter.minLeadingDigitsLength {
            self.getAvailableFormats(nationalNumber)
            let formattedNumber = self.attemptToFormatAccruedDigits()
            if !formattedNumber.isEmpty {
                return formattedNumber
            }
            return self.maybeCreateNewTemplate() ? self.inputAccruedNationalNumber() : self.accruedInput
        } else {
            return self.appendNationalNumber(nationalNumber)
        }
    }

    private func inputAccruedNationalNumber() -> String {
        let nationalNumber = self.nationalNumber as NSString
        if nationalNumber.length > 0 {
            var tempNationalNumber = ""
            for i in 0 ..< nationalNumber.length {
                tempNationalNumber = self.inputDigitHelper(nationalNumber.substring(with: NSRange(location: i, length: 1)))
            }
            return self.ableToFormat ? self.appendNationalNumber(tempNationalNumber) : self.accruedInput
        } else {
            return self.prefixBeforeNationalNumber
        }
    }

    private func isNanpaNumberWithNationalPrefix() -> Bool {
        if self.currentMetadata.countryCode != 1 {
            return false
        }
        let nationalNumber = self.nationalNumber as NSString
        if nationalNumber.length < 2 {
            return false
        }
        let first = nationalNumber.character(at: 0)
        let second = nationalNumber.character(at: 1)
        return first == 0x31 && second != 0x30 && second != 0x31
    }

    private func removeNationalPrefixFromNationalNumber() -> String {
        let nationalNumber = self.nationalNumber
        var startOfNationalNumber = 0
        if self.isNanpaNumberWithNationalPrefix() {
            startOfNationalNumber = 1
            self.prefixBeforeNationalNumber += "1" + PhoneAsYouTypeFormatter.separatorBeforeNationalNumber
            self.isCompleteNumber = true
        } else if let nationalPrefixForParsing = self.currentMetadata.nationalPrefixForParsing, !nationalPrefixForParsing.isEmpty {
            if let firstString = phoneMatchedStrings(nationalNumber, "^(?:\(nationalPrefixForParsing))").first, !firstString.isEmpty {
                self.isCompleteNumber = true
                startOfNationalNumber = firstString.utf16Length
                self.prefixBeforeNationalNumber += nationalNumber.utf16Prefix(startOfNationalNumber)
            }
        }
        self.nationalNumber = nationalNumber.utf16Suffix(from: startOfNationalNumber)
        return nationalNumber.utf16Prefix(startOfNationalNumber)
    }

    private func attemptToExtractIdd() -> Bool {
        let accrued = self.accruedInputWithoutFormatting
        // A missing international prefix (non-geographical codes) formats as "(null)" in the stock string.
        let internationalPrefix = "^(?:\\+|\(self.currentMetadata.internationalPrefix ?? "(null)"))"
        if let firstString = phoneMatchedStrings(accrued, internationalPrefix).first, !firstString.isEmpty {
            self.isCompleteNumber = true
            let startOfCountryCallingCode = firstString.utf16Length
            self.nationalNumber = accrued.utf16Suffix(from: startOfCountryCallingCode)
            self.prefixBeforeNationalNumber = accrued.utf16Prefix(startOfCountryCallingCode)
            if accrued.utf16Unit(at: 0) != 0x2B {
                self.prefixBeforeNationalNumber += PhoneAsYouTypeFormatter.separatorBeforeNationalNumber
            }
            return true
        }
        return false
    }

    private func attemptToExtractCountryCallingCode() -> Bool {
        if self.nationalNumber.isEmpty {
            return false
        }
        guard let extracted = phoneExtractCountryCode(self.nationalNumber), extracted.countryCode != 0 else {
            return false
        }
        self.nationalNumber = extracted.rest
        let newRegionCode = phoneRegionCode(forCountryCode: extracted.countryCode)
        if newRegionCode == phoneRegionCodeForNonGeoEntity {
            self.currentMetadata = PhoneMetadataStore.shared.metadata(forRegion: String(extracted.countryCode)) ?? PhoneRegionMetadata(emptyWithInternationalPrefix: "NA")
        } else {
            // The stock code compares the region strings by pointer, so it reloads even the default region.
            self.currentMetadata = PhoneAsYouTypeFormatter.metadata(forRegion: newRegionCode)
        }
        self.prefixBeforeNationalNumber += String(extracted.countryCode) + PhoneAsYouTypeFormatter.separatorBeforeNationalNumber
        return true
    }

    private func normalizeAndAccrueDigitsAndPlusSign(_ nextChar: String) -> String {
        if nextChar == "+" {
            self.accruedInputWithoutFormatting += nextChar
            return nextChar
        }
        guard let normalizedChar = phoneDigitMappings[nextChar] else {
            return ""
        }
        self.accruedInputWithoutFormatting += normalizedChar
        self.nationalNumber += normalizedChar
        return normalizedChar
    }

    private func inputDigitHelper(_ nextChar: String) -> String {
        let template = self.formattingTemplate
        var subedString = ""
        if template.utf16Length > self.lastMatchPosition {
            subedString = template.utf16Suffix(from: self.lastMatchPosition)
        }
        if phoneFirstMatchPosition(subedString, PhoneAsYouTypeFormatter.digitPlaceholder) >= 0 {
            let digitPatternStart = phoneFirstMatchPosition(template, PhoneAsYouTypeFormatter.digitPlaceholder)
            let nsTemplate = template as NSString
            let placeholderRange = nsTemplate.range(of: PhoneAsYouTypeFormatter.digitPlaceholder)
            let tempTemplate = nsTemplate.replacingOccurrences(of: PhoneAsYouTypeFormatter.digitPlaceholder, with: nextChar, options: .literal, range: placeholderRange)
            self.formattingTemplate = tempTemplate
            self.lastMatchPosition = digitPatternStart
            return tempTemplate.utf16Prefix(min(self.lastMatchPosition + 1, tempTemplate.utf16Length))
        } else {
            if self.possibleFormats.count == 1 {
                self.ableToFormat = false
            }
            self.currentFormattingPattern = ""
            return self.accruedInput
        }
    }

    private func maybeCreateNewTemplate() -> Bool {
        for numberFormat in self.possibleFormats {
            let pattern = numberFormat.pattern
            if pattern.isEmpty || self.currentFormattingPattern == pattern {
                return false
            }
            if self.createFormattingTemplate(numberFormat) {
                self.currentFormattingPattern = pattern
                if let rule = numberFormat.nationalPrefixFormattingRule, !rule.isEmpty {
                    self.shouldAddSpaceAfterNationalPrefix = phoneFirstMatchPosition(rule, PhoneAsYouTypeFormatter.nationalPrefixSeparatorsPattern) >= 0
                } else {
                    self.shouldAddSpaceAfterNationalPrefix = false
                }
                self.lastMatchPosition = 0
                return true
            }
        }
        self.ableToFormat = false
        return false
    }

    private func getAvailableFormats(_ leadingDigits: String) {
        let useIntl = self.isCompleteNumber && !self.currentMetadata.intlNumberFormats.isEmpty
        let formatList = useIntl ? self.currentMetadata.intlNumberFormats : self.currentMetadata.numberFormats
        let nationalPrefixIsUsedByCountry = !(self.currentMetadata.nationalPrefix ?? "").isEmpty
        for format in formatList {
            if !nationalPrefixIsUsedByCountry || self.isCompleteNumber || format.nationalPrefixOptionalWhenFormatting || phoneFormattingRuleHasFirstGroupOnly(format.nationalPrefixFormattingRule) {
                if self.isFormatEligible(format.format) {
                    self.possibleFormats.append(format)
                }
            }
        }
        self.narrowDownPossibleFormats(leadingDigits)
    }

    private func isFormatEligible(_ format: String) -> Bool {
        if format.isEmpty {
            return false
        }
        return phoneFirstMatchPosition(format, PhoneAsYouTypeFormatter.eligibleFormatPattern) >= 0
    }

    private func narrowDownPossibleFormats(_ leadingDigits: String) {
        let length = leadingDigits.utf16Length
        // The stock index is unsigned: fewer digits than the minimum wrap around to "the last pattern".
        let indexOfLeadingDigitsPattern = length >= PhoneAsYouTypeFormatter.minLeadingDigitsLength ? length - PhoneAsYouTypeFormatter.minLeadingDigitsLength : Int.max
        var result: [PhoneNumberFormatRule] = []
        for format in self.possibleFormats {
            if format.leadingDigitsPatterns.isEmpty {
                result.append(format)
                continue
            }
            let lastLeadingDigitsPattern = min(indexOfLeadingDigitsPattern, format.leadingDigitsPatterns.count - 1)
            let leadingDigitsPattern = format.leadingDigitsPatterns[lastLeadingDigitsPattern]
            if phoneFirstMatchPosition(leadingDigits, leadingDigitsPattern) == 0 {
                result.append(format)
            }
        }
        self.possibleFormats = result
    }

    private func createFormattingTemplate(_ format: PhoneNumberFormatRule) -> Bool {
        var numberPattern = format.pattern
        if numberPattern.contains("|") {
            return false
        }
        numberPattern = phoneReplaceAll(numberPattern, PhoneAsYouTypeFormatter.characterClassPattern, "\\\\d")
        numberPattern = phoneReplaceAll(numberPattern, PhoneAsYouTypeFormatter.standaloneDigitPattern, "\\\\d")
        self.formattingTemplate = ""
        let tempTemplate = self.getFormattingTemplate(numberPattern, numberFormat: format.format)
        if !tempTemplate.isEmpty {
            self.formattingTemplate = tempTemplate
            return true
        }
        return false
    }

    private func getFormattingTemplate(_ numberPattern: String, numberFormat: String) -> String {
        let longestPhoneNumber = "999999999999999"
        guard let aPhoneNumber = phoneMatchedStrings(longestPhoneNumber, numberPattern).first else {
            return ""
        }
        if aPhoneNumber.utf16Length < self.nationalNumber.utf16Length {
            return ""
        }
        var template = phoneReplaceAll(aPhoneNumber, numberPattern, numberFormat)
        template = phoneReplaceAll(template, "9", PhoneAsYouTypeFormatter.digitPlaceholder)
        return template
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
