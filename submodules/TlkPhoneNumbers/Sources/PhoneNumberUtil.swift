import Foundation

// Port of the parts of NBPhoneNumberUtil (libPhoneNumber-iOS) the client uses: parsing a number written with `+`
// and formatting it INTERNATIONAL, the viability check, and the helpers of the as-you-type formatter. The
// metadata and the algorithms are the stock ones, so numbers look exactly as before the port.

let phoneMinLengthForNsn = 2
let phoneMaxLengthForNsn = 16
let phoneMaxLengthCountryCode = 3
let phoneMaxInputStringLength = 250

let phonePlusChars = "+\u{FF0B}"
let phoneValidDigits = tlkLit("n6lonzqlikfy6e3dp4djbvv2gmhsvdma")
let phoneUnknownRegion = "ZZ"
let phoneRegionCodeForNonGeoEntity = "001"

let phoneLeadingPlusCharsPattern = "^[\(phonePlusChars)]+"
private let validStartCharPattern = "[\(phonePlusChars)\(phoneValidDigits)]"
private let secondNumberStartPattern = "[\\\\\\/] *x"
private let unwantedEndCharPattern = "[^\(phoneValidDigits)A-Za-z#]+$"
private let validAlphaPhonePattern = tlkLit("o6cokj455x6sdavay6f4our2soghu6at")
private let firstGroupOnlyPrefixPattern = "^\\(?\\$1\\)?"
private let extnPatternsForParsing = tlkLit("x5yxyopxpid2md46gnypptms7u2krvd5rulxph3rtj2elzogrj7odwrcktifs3ln7bvjpv2a5h3jb5dxc4doij6xqnopkydfibd5yekhrjlxaqsvfoz3epnkorzc6e4ls3j54giewbpg4nxahh6pjadga4sk7cua55o6fcon26eomltfpdg65grdyp23qatgprzurr25c3iwtdadegnprpillg3g3kr2x5awrtt7zn7m6cq4qhgoktru3573inv5zvz6hal7wsqxwu6awkwbmogdkjvqteprxsdvzru2hjosbulnwaa52u7fmokixaa6lw22u2tnmodmzw5k435b7wir")
private let extnPattern = "(?:\(extnPatternsForParsing))$"
private let validPhoneNumberPattern = tlkLit("3mzhxiyih35ubfc4ciozn2vzwbxvkvzhjnuau66a3rlgkljrghfjyuwzyn2bn2q4dte4ig5wdc25rwfsfn7dl6l2fpbcpy37uykv7bl6p6ww7kzgwrx75xp3ashxcskolczchaze7sayzs2pumjocpspib4ugqdcvcnod7lvodybddnlyu22xzgpxnlwp3uy4emfjsvpxlbiibdsno26eugxz36j5qggyxpfrdsrdeqjsoyqeb5a7gmzciab4mkjruuu77szsqv2r7kxznmzegyteac6zvepx7i4qggmlxfat2l2io5yagwhgenwa3iuwdfmhhgtbexdjjv5oahj7ruqwknvzyxnickj55ypz632l7ztxs3p7jjgpvpszbqwqcu6lwwnfvrcay2g4piecrqlchkrbsgu2dkftat6ptdbvmecpilmxtqmepcnuegstghdea22wssfjknc7fqofqqvys3nbdrkk2ogza4pnyu7ee6345suia26zoodwwssmlp5d6i6cibu4l3kt7yuz4p4sn6vvb5zqzzqqpfga6mgvupuavpkduzgz5qjrkf6blyy3ewgxr76lht4ibf3e7b2qb7otclmilznmrlkv3dz4rio46acfy67xvpqtx73y6j6e3o3bvbwa2hnyivrd75xbhvjdqc543g7mdmrvc3dsataugghtusk7jofyy4oysj62riw")

private let rfc3966PhoneContext = ";phone-context="
private let rfc3966Prefix = "tel:"
private let rfc3966IsdnSubaddress = ";isub="
private let defaultExtnPrefix = " ext. "

/// `DIGIT_MAPPINGS`: ASCII, full-width, Arabic-Indic and Eastern-Arabic digits → ASCII.
let phoneDigitMappings: [String: String] = {
    var result: [String: String] = [:]
    let zeros: [UInt32] = [0x30, 0xFF10, 0x660, 0x6F0]
    for zero in zeros {
        for digit in 0 ..< 10 {
            if let scalar = Unicode.Scalar(zero + UInt32(digit)) {
                result[String(Character(scalar))] = String(digit)
            }
        }
    }
    return result
}()

/// `ALL_NORMALIZATION_MAPPINGS`: the digit mappings plus the E.161 keypad letters.
private let allNormalizationMappings: [String: String] = {
    var result = phoneDigitMappings
    let keypad: [(String, String)] = [
        ("ABC", "2"), ("DEF", "3"), ("GHI", "4"), ("JKL", "5"), ("MNO", "6"), ("PQRS", "7"), ("TUV", "8"), ("WXYZ", "9")
    ]
    for (letters, digit) in keypad {
        for letter in letters {
            result[String(letter)] = digit
        }
    }
    return result
}()

/// Iterates a string by UTF-16 code units, as the ObjC `characterAtIndex:` loops do.
private func forEachUnit(_ string: String, _ body: (String) -> Void) {
    let nsString = string as NSString
    for i in 0 ..< nsString.length {
        body(nsString.substring(with: NSRange(location: i, length: 1)))
    }
}

/// `normalizeDigitsOnly`.
func phoneNormalizeDigitsOnly(_ number: String) -> String {
    var result = ""
    forEachUnit(phoneNormalizeNonBreakingSpace(number)) { unit in
        if let mapped = phoneDigitMappings[unit] {
            result += mapped
        }
    }
    return result
}

/// `normalizePhoneNumber`: vanity numbers (3+ letters) through the keypad, otherwise digits only.
func phoneNormalize(_ number: String) -> String {
    let number = phoneNormalizeNonBreakingSpace(number)
    if phoneMatchesEntirely(validAlphaPhonePattern, number) {
        var result = ""
        forEachUnit(number) { unit in
            if let mapped = allNormalizationMappings[unit.uppercased()] {
                result += mapped
            }
        }
        return result
    } else {
        return phoneNormalizeDigitsOnly(number)
    }
}

/// `isViablePhoneNumber`.
func phoneIsViable(_ phoneNumber: String) -> Bool {
    let phoneNumber = phoneNormalizeNonBreakingSpace(phoneNumber)
    if phoneNumber.utf16Length < phoneMinLengthForNsn {
        return false
    }
    return phoneMatchesEntirely(validPhoneNumberPattern, phoneNumber)
}

/// `formattingRuleHasFirstGroupOnly`: no rule, or a rule that starts with `$1` / `($1)`.
func phoneFormattingRuleHasFirstGroupOnly(_ rule: String?) -> Bool {
    guard let rule = rule, !rule.isEmpty else {
        return true
    }
    return phoneFirstMatchPosition(rule, firstGroupOnlyPrefixPattern) >= 0
}

/// `getRegionCodeForCountryCode`: the main region of a calling code, or "ZZ".
func phoneRegionCode(forCountryCode countryCode: Int) -> String {
    return PhoneMetadataStore.shared.regionCodes(forCountryCode: countryCode)?.first ?? phoneUnknownRegion
}

/// `isValidRegionCode`: a non-numeric region we have metadata for.
private func phoneIsValidRegionCode(_ regionCode: String?) -> Bool {
    guard let regionCode = regionCode, phoneHasValue(regionCode) else {
        return false
    }
    if Double(regionCode.trimmingCharacters(in: .whitespaces)) != nil {
        return false
    }
    return PhoneMetadataStore.shared.metadata(forRegion: regionCode) != nil
}

/// `getCountryCodeForRegion`: 0 for an unknown region.
func phoneCountryCode(forRegion regionCode: String?) -> Int {
    guard phoneIsValidRegionCode(regionCode) else {
        return 0
    }
    return PhoneMetadataStore.shared.metadata(forRegion: regionCode)?.countryCode ?? 0
}

/// `getMetadataForRegionOrCallingCode`.
func phoneMetadata(forCountryCode countryCode: Int, regionCode: String) -> PhoneRegionMetadata? {
    if regionCode == phoneRegionCodeForNonGeoEntity {
        return PhoneMetadataStore.shared.metadata(forRegion: String(countryCode))
    } else {
        return PhoneMetadataStore.shared.metadata(forRegion: regionCode)
    }
}

/// `extractCountryCode`: the calling code at the start of `fullNumber` (1–3 digits) and the rest, or nil.
func phoneExtractCountryCode(_ fullNumber: String) -> (countryCode: Int, rest: String)? {
    let fullNumber = phoneNormalizeNonBreakingSpace(fullNumber)
    let length = fullNumber.utf16Length
    if length == 0 || fullNumber.hasPrefix("0") {
        return nil
    }
    var maxCountryCode = phoneMaxLengthCountryCode
    if fullNumber.hasPrefix("+") {
        maxCountryCode += 1
    }
    var i = 1
    while i <= maxCountryCode && i <= length {
        let potentialCountryCode = phoneIntegerValue(fullNumber.utf16Prefix(i))
        if PhoneMetadataStore.shared.regionCodes(forCountryCode: potentialCountryCode) != nil {
            return (potentialCountryCode, fullNumber.utf16Suffix(from: i))
        }
        i += 1
    }
    return nil
}

/// `-[NSString integerValue]` for the short digit strings used here: optional sign, then leading digits.
func phoneIntegerValue(_ string: String) -> Int {
    var result = 0
    var negative = false
    var started = false
    for scalar in string.unicodeScalars {
        if !started && (scalar == "+" || scalar == "-") {
            negative = scalar == "-"
            started = true
            continue
        }
        guard let value = Int(String(scalar)), scalar.isASCII else {
            break
        }
        started = true
        if result > (Int.max - value) / 10 {
            return negative ? Int.min : Int.max
        }
        result = result * 10 + value
    }
    return negative ? -result : result
}

// MARK: - Parsing

struct PhoneNumberParseError: Error {
    let kind: String
}

/// The parsed number: the stock `NBPhoneNumber` fields formatting reads.
struct ParsedPhoneNumber {
    var countryCode: Int
    var nationalNumber: Int64
    var italianLeadingZero: Bool
    var extensionText: String?

    /// `getNationalSignificantNumber`.
    var nationalSignificantNumber: String {
        if self.italianLeadingZero {
            return "0\(self.nationalNumber)"
        }
        return "\(self.nationalNumber)"
    }
}

/// `extractPossibleNumber`: from the first `+`/digit, without trailing junk and a second number.
private func phoneExtractPossibleNumber(_ number: String) -> String {
    let number = phoneNormalizeNonBreakingSpace(number)
    let start = phoneFirstMatchPosition(number, validStartCharPattern)
    if start < 0 {
        return ""
    }
    var possibleNumber = number.utf16Suffix(from: start)
    possibleNumber = phoneReplaceAll(possibleNumber, unwantedEndCharPattern, "")
    let secondNumberStart = phoneFirstMatchPosition(number, secondNumberStartPattern)
    if secondNumberStart > 0 {
        // The stock code cuts the possible number at an offset measured in the original string.
        possibleNumber = possibleNumber.utf16Prefix(min(secondNumberStart - 1, possibleNumber.utf16Length))
    }
    return possibleNumber
}

/// `buildNationalNumberForParsing`: RFC 3966 `tel:` with `phone-context`, otherwise the possible number.
private func phoneBuildNationalNumberForParsing(_ numberToParse: String) -> String {
    var nationalNumber = ""
    let nsNumber = numberToParse as NSString
    let phoneContextRange = nsNumber.range(of: rfc3966PhoneContext)
    if phoneContextRange.location != NSNotFound && phoneContextRange.location > 0 {
        let indexOfPhoneContext = phoneContextRange.location
        let phoneContextStart = indexOfPhoneContext + (rfc3966PhoneContext as NSString).length
        if phoneContextStart < nsNumber.length && nsNumber.character(at: phoneContextStart) == 0x2B {
            let tail = NSRange(location: phoneContextStart, length: nsNumber.length - phoneContextStart)
            let semicolon = nsNumber.range(of: ";", options: .literal, range: tail)
            if semicolon.location != NSNotFound {
                nationalNumber += nsNumber.substring(with: NSRange(location: phoneContextStart, length: semicolon.location - phoneContextStart))
            } else {
                nationalNumber += nsNumber.substring(from: phoneContextStart)
            }
        }
        let prefixRange = nsNumber.range(of: rfc3966Prefix)
        let rfc3966Start = (prefixRange.location == NSNotFound ? -1 : prefixRange.location) + (rfc3966Prefix as NSString).length
        if rfc3966Start >= 0 && rfc3966Start <= indexOfPhoneContext {
            nationalNumber += nsNumber.substring(with: NSRange(location: rfc3966Start, length: indexOfPhoneContext - rfc3966Start))
        }
    } else {
        nationalNumber += phoneExtractPossibleNumber(numberToParse)
    }
    let isdnRange = (nationalNumber as NSString).range(of: rfc3966IsdnSubaddress)
    if isdnRange.location != NSNotFound && isdnRange.location > 0 {
        nationalNumber = nationalNumber.utf16Prefix(isdnRange.location)
    }
    return nationalNumber
}

/// `maybeStripExtension`: the extension at the end of the number, removed from it.
private func phoneMaybeStripExtension(_ number: inout String) -> String {
    let mStart = phoneFirstMatchPosition(number, extnPattern)
    if mStart >= 0 && phoneIsViable(number.utf16Prefix(mStart)) {
        guard let firstMatch = phoneMatches(number, extnPattern).first else {
            return ""
        }
        let nsNumber = number as NSString
        for i in 1 ..< max(1, firstMatch.numberOfRanges) {
            let range = firstMatch.range(at: i)
            if range.location != NSNotFound && range.location < nsNumber.length {
                let matchString = nsNumber.substring(with: range)
                number = nsNumber.substring(to: mStart)
                return matchString
            }
        }
    }
    return ""
}

/// `maybeStripNationalPrefixAndCarrierCode` (the carrier code itself is not needed).
@discardableResult
func phoneMaybeStripNationalPrefix(_ number: inout String, metadata: PhoneRegionMetadata) -> Bool {
    let numberStr = number
    let numberLength = numberStr.utf16Length
    guard numberLength != 0, phoneHasValue(metadata.nationalPrefixForParsing), let possibleNationalPrefix = metadata.nationalPrefixForParsing else {
        return false
    }
    let prefixPattern = "^(?:\(possibleNationalPrefix))"
    guard let firstMatch = phoneMatches(numberStr, prefixPattern).first else {
        return false
    }
    let nsNumber = numberStr as NSString
    let nationalNumberRule = metadata.generalNationalNumberPattern
    let firstMatchString = nsNumber.substring(with: firstMatch.range)
    let numOfGroups = firstMatch.numberOfRanges - 1
    let transformRule = metadata.nationalPrefixTransformRule
    let groupRange = firstMatch.range(at: numOfGroups)
    let firstMatchStringWithGroup: String? = (groupRange.location != NSNotFound && groupRange.location < numberLength) ? nsNumber.substring(with: groupRange) : nil
    let noTransform = transformRule == nil || transformRule!.isEmpty || !phoneHasValue(firstMatchStringWithGroup)
    let transformedNumber: String
    if noTransform {
        transformedNumber = nsNumber.substring(from: (firstMatchString as NSString).length)
    } else {
        transformedNumber = phoneReplaceFirst(numberStr, prefixPattern, transformRule!)
    }
    if phoneHasValue(nationalNumberRule) && phoneMatchesEntirely(nationalNumberRule, numberStr) && !phoneMatchesEntirely(nationalNumberRule, transformedNumber) {
        return false
    }
    number = transformedNumber
    return true
}

private enum PhoneCountryCodeSource {
    case fromNumberWithPlusSign
    case fromNumberWithIdd
    case fromDefaultCountry
}

/// `parsePrefixAsIdd`.
private func phoneParsePrefixAsIdd(_ iddPattern: String, _ number: inout String) -> Bool {
    let numberStr = number
    guard phoneFirstMatchPosition(numberStr, iddPattern) == 0, let matched = phoneMatches(numberStr, iddPattern).first else {
        return false
    }
    let matchEnd = (numberStr as NSString).substring(with: matched.range).utf16Length
    let remainString = numberStr.utf16Suffix(from: matchEnd)
    if let digitMatch = phoneMatches(remainString, "([\(phoneValidDigits)])").first {
        let digitMatched = (remainString as NSString).substring(with: digitMatch.range)
        if !digitMatched.isEmpty && phoneNormalizeDigitsOnly(digitMatched) == "0" {
            return false
        }
    }
    number = remainString
    return true
}

/// `maybeStripInternationalPrefixAndNormalize`.
private func phoneMaybeStripInternationalPrefixAndNormalize(_ number: inout String, possibleIddPrefix: String) -> PhoneCountryCodeSource {
    if number.isEmpty {
        return .fromDefaultCountry
    }
    if phoneStartsWithMatch(number, phoneLeadingPlusCharsPattern) {
        number = phoneNormalize(phoneReplaceAll(number, phoneLeadingPlusCharsPattern, ""))
        return .fromNumberWithPlusSign
    }
    number = phoneNormalize(number)
    return phoneParsePrefixAsIdd(possibleIddPrefix, &number) ? .fromNumberWithIdd : .fromDefaultCountry
}

/// `testNumberLengthAgainstPattern` reduced to the TOO_LONG answer `maybeExtractCountryCode` asks for.
private func phoneIsTooLong(_ possiblePattern: String?, _ number: String) -> Bool {
    if phoneMatchesEntirely(possiblePattern, number) {
        return false
    }
    guard let possiblePattern = possiblePattern else {
        return false
    }
    return phoneFirstMatchPosition(number, possiblePattern) == 0
}

/// `maybeExtractCountryCode`: 0 when the number carries no calling code; throws for a bad one after `+`/IDD.
private func phoneMaybeExtractCountryCode(_ number: String, defaultMetadata: PhoneRegionMetadata?, nationalNumber: inout String) throws -> Int {
    if number.isEmpty {
        return 0
    }
    var fullNumber = number
    var possibleCountryIddPrefix = ""
    if let defaultMetadata = defaultMetadata {
        possibleCountryIddPrefix = defaultMetadata.internationalPrefix ?? "NonMatch"
    }
    let source = phoneMaybeStripInternationalPrefixAndNormalize(&fullNumber, possibleIddPrefix: possibleCountryIddPrefix)
    if source != .fromDefaultCountry {
        if fullNumber.utf16Length <= phoneMinLengthForNsn {
            throw PhoneNumberParseError(kind: tlkLit("uov3esguh4idfib5jdiwanwow4viv6q"))
        }
        if let extracted = phoneExtractCountryCode(fullNumber) {
            nationalNumber += extracted.rest
            return extracted.countryCode
        }
        throw PhoneNumberParseError(kind: tlkLit("c32yssh3tprd73fv6puosxkkw76eqet4"))
    } else if let defaultMetadata = defaultMetadata, let defaultCountryCode = defaultMetadata.countryCode {
        let defaultCountryCodeString = String(defaultCountryCode)
        if fullNumber.hasPrefix(defaultCountryCodeString) {
            var potentialNationalNumber = fullNumber.utf16Suffix(from: defaultCountryCodeString.utf16Length)
            let validNumberPattern = defaultMetadata.generalNationalNumberPattern
            phoneMaybeStripNationalPrefix(&potentialNationalNumber, metadata: defaultMetadata)
            if (!phoneMatchesEntirely(validNumberPattern, fullNumber) && phoneMatchesEntirely(validNumberPattern, potentialNationalNumber)) || phoneIsTooLong(defaultMetadata.generalPossibleNumberPattern, fullNumber) {
                nationalNumber += potentialNationalNumber
                return defaultCountryCode
            }
        }
    }
    return 0
}

/// `parse(numberToParse, defaultRegion)` (`parseHelper` without raw input).
func phoneParse(_ numberToParse: String, defaultRegion: String?) throws -> ParsedPhoneNumber {
    let numberToParse = phoneNormalizeNonBreakingSpace(numberToParse)
    if numberToParse.utf16Length > phoneMaxInputStringLength {
        throw PhoneNumberParseError(kind: "TOO_LONG")
    }
    var nationalNumber = phoneBuildNationalNumberForParsing(numberToParse)
    if !phoneIsViable(nationalNumber) {
        throw PhoneNumberParseError(kind: "NOT_A_NUMBER")
    }
    if !phoneIsValidRegionCode(defaultRegion) && !(!nationalNumber.isEmpty && phoneStartsWithMatch(nationalNumber, phoneLeadingPlusCharsPattern)) {
        throw PhoneNumberParseError(kind: tlkLit("c32yssh3tprd73fv6puosxkkw76eqet4"))
    }
    let extensionText = phoneMaybeStripExtension(&nationalNumber)

    var regionMetadata = PhoneMetadataStore.shared.metadata(forRegion: defaultRegion)
    var normalizedNationalNumber = ""
    var nationalNumberStr = nationalNumber
    var countryCode: Int
    do {
        countryCode = try phoneMaybeExtractCountryCode(nationalNumberStr, defaultMetadata: regionMetadata, nationalNumber: &normalizedNationalNumber)
    } catch let error as PhoneNumberParseError {
        if error.kind == tlkLit("c32yssh3tprd73fv6puosxkkw76eqet4") && phoneFirstMatchPosition(nationalNumberStr, phoneLeadingPlusCharsPattern) >= 0 {
            nationalNumberStr = phoneReplaceAll(nationalNumberStr, phoneLeadingPlusCharsPattern, "")
            countryCode = (try? phoneMaybeExtractCountryCode(nationalNumberStr, defaultMetadata: regionMetadata, nationalNumber: &normalizedNationalNumber)) ?? 0
            if countryCode == 0 {
                throw error
            }
        } else {
            throw error
        }
    }

    if countryCode != 0 {
        let phoneNumberRegion = phoneRegionCode(forCountryCode: countryCode)
        if phoneNumberRegion != defaultRegion {
            regionMetadata = phoneMetadata(forCountryCode: countryCode, regionCode: phoneNumberRegion)
        }
    } else {
        normalizedNationalNumber += phoneNormalize(nationalNumber)
        if defaultRegion != nil {
            countryCode = regionMetadata?.countryCode ?? 0
        }
    }

    if normalizedNationalNumber.utf16Length < phoneMinLengthForNsn {
        throw PhoneNumberParseError(kind: "TOO_SHORT_NSN")
    }
    if let regionMetadata = regionMetadata {
        phoneMaybeStripNationalPrefix(&normalizedNationalNumber, metadata: regionMetadata)
    }
    let length = normalizedNationalNumber.utf16Length
    if length < phoneMinLengthForNsn {
        throw PhoneNumberParseError(kind: "TOO_SHORT_NSN")
    }
    if length > phoneMaxLengthForNsn {
        throw PhoneNumberParseError(kind: "TOO_LONG")
    }
    return ParsedPhoneNumber(
        countryCode: countryCode,
        nationalNumber: Int64(normalizedNationalNumber) ?? 0,
        italianLeadingZero: normalizedNationalNumber.hasPrefix("0"),
        extensionText: extensionText.isEmpty ? nil : extensionText
    )
}

// MARK: - Formatting

/// `chooseFormattingPatternForNumber`: the first format whose last leading-digits pattern matches at the start
/// and whose pattern matches the whole number.
func phoneChooseFormattingPattern(_ availableFormats: [PhoneNumberFormatRule], nationalNumber: String) -> PhoneNumberFormatRule? {
    for format in availableFormats {
        if format.leadingDigitsPatterns.isEmpty || phoneFirstMatchPosition(nationalNumber, format.leadingDigitsPatterns[format.leadingDigitsPatterns.count - 1]) == 0 {
            if phoneMatchesEntirely(format.pattern, nationalNumber) {
                return format
            }
        }
    }
    return nil
}

/// `format(number, INTERNATIONAL)`: `+<code> <national number by the international format><extension>`.
func phoneFormatInternational(_ number: ParsedPhoneNumber) -> String {
    let nationalSignificantNumber = number.nationalSignificantNumber
    guard let regionCodes = PhoneMetadataStore.shared.regionCodes(forCountryCode: number.countryCode) else {
        return nationalSignificantNumber
    }
    let metadata = phoneMetadata(forCountryCode: number.countryCode, regionCode: regionCodes[0])

    var formattedExtension = ""
    if let extensionText = number.extensionText, phoneHasValue(extensionText) {
        if let prefix = metadata?.preferredExtnPrefix, phoneHasValue(prefix) {
            formattedExtension = prefix + extensionText
        } else {
            formattedExtension = defaultExtnPrefix + extensionText
        }
    }

    var formattedNationalNumber = nationalSignificantNumber
    if let metadata = metadata {
        let availableFormats = metadata.intlNumberFormats.isEmpty ? metadata.numberFormats : metadata.intlNumberFormats
        if let format = phoneChooseFormattingPattern(availableFormats, nationalNumber: nationalSignificantNumber) {
            formattedNationalNumber = phoneReplaceAll(nationalSignificantNumber, format.pattern, format.format)
        }
    }
    return "+\(number.countryCode) \(formattedNationalNumber)\(formattedExtension)"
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
