import Foundation

// Plural forms of the app's strings (was NumberPluralizationForm.m, objc-audit stage 2; old:
// submodules/NumberPluralizationForm@telenok-main). The rules were carried over mechanically from the removed C
// switch (CLDR sets 1–24 and the set-4 fix for bs/hr/sh/sr), the same arithmetic on Int32 (C and Swift `%` both
// truncate toward zero). A language without rules here gets `.other`.

/// The form a pluralized key's suffix names: `_0`, `_1`, `_2`, `_3_10`, `_many`, `_any`.
public enum TlkPluralForm: Int32, Sendable {
    case zero = 0
    case one = 1
    case two = 2
    case few = 3
    case many = 4
    case other = 5

    /// The suffix of the key's variant in Localizable.strings and in language packs.
    public var keySuffix: String {
        switch self {
        case .zero:
            return "_0"
        case .one:
            return "_1"
        case .two:
            return "_2"
        case .few:
            return "_3_10"
        case .many:
            return "_many"
        case .other:
            return "_any"
        }
    }
}

/// The rules code of a language: its letters before `_`/`-`, lowercased, packed one UTF-16 unit per byte
/// ("ru" → 0x7275, "pt-br" → 0x7074).
public func tlkPluralRulesCode(_ languageCode: String) -> UInt32 {
    var raw = Substring(languageCode)
    if let underscore = raw.firstIndex(of: "_") {
        raw = raw[..<underscore]
    }
    if let dash = raw.firstIndex(of: "-") {
        raw = raw[..<dash]
    }
    var code: UInt32 = 0
    for unit in raw.lowercased().utf16 {
        code = (code &<< 8) &+ UInt32(unit)
    }
    return code
}

/// The plural form of `n` in the language `lc` (see `tlkPluralRulesCode`).
public func tlkPluralForm(_ lc: UInt32, _ n: Int32) -> TlkPluralForm {
    let m10 = n % 10, m20 = n % 20, m100 = n % 100, m1000000 = n % 1000000
    switch lc {
    case 0x6c74: // lt
        if (m10 == 1) && ((m100 < 11 || m100 > 19)) { // n mod 10 is 1 and n mod 100 not in 11..19
            return .one
        }
        if ((m10 >= 2 && m10 <= 9)) && ((m100 < 11 || m100 > 19)) { // n mod 10 in 2..9 and n mod 100 not in 11..19
            return .few
        }
    case 0x6c76: // lv
        if n == 0 { // n is 0
            return .zero
        }
        if (m10 == 1) && (m100 != 11) { // n mod 10 is 1 and n mod 100 is not 11
            return .one
        }
    case 0x6379: // cy
        if n == 2 { // n is 2
            return .two
        }
        if n == 3 { // n is 3
            return .few
        }
        if n == 0 { // n is 0
            return .zero
        }
        if n == 1 { // n is 1
            return .one
        }
        if n == 6 { // n is 6
            return .many
        }
    case 0x6265, // be
         0x7275, // ru
         0x756b: // uk
        if (m10 == 1) && (m100 != 11) { // n mod 10 is 1 and n mod 100 is not 11
            return .one
        }
        if ((m10 >= 2 && m10 <= 4)) && ((m100 < 12 || m100 > 14)) { // n mod 10 in 2..4 and n mod 100 not in 12..14
            return .few
        }
        if (m10 == 0) || ((m10 >= 5 && m10 <= 9)) || ((m100 >= 11 && m100 <= 14)) { // n mod 10 is 0 or n mod 10 in 5..9 or n mod 100 in 11..14
            return .many
        }
    case 0x6273, // bs
         0x6872, // hr
         0x7368, // sh
         0x7372: // sr
        if (m10 == 1) && (m100 != 11) { // n mod 10 is 1 and n mod 100 is not 11
            return .one
        }
        if ((m10 >= 2 && m10 <= 4)) && ((m100 < 12 || m100 > 14)) { // n mod 10 in 2..4 and n mod 100 not in 12..14
            return .few
        }
        if (m10 == 0) || ((m10 >= 5 && m10 <= 9)) || ((m100 >= 11 && m100 <= 14)) { // n mod 10 is 0 or n mod 10 in 5..9 or n mod 100 in 11..14
            return .other
        }
    case 0x6b7368: // ksh
        if n == 0 { // n is 0
            return .zero
        }
        if n == 1 { // n is 1
            return .one
        }
    case 0x736869: // shi
        if (n >= 2 && n <= 10) { // n in 2..10
            return .few
        }
        if (n >= 0 && n <= 1) { // n within 0..1
            return .one
        }
    case 0x6865: // he
        if n == 2 { // n is 2
            return .two
        }
        if n == 1 { // n is 1
            return .one
        }
        if (n != 0) && (m10 == 0) { // n is not 0 AND n mod 10 is 0
            return .many
        }
    case 0x6373, // cs
         0x736b: // sk
        if n == 1 { // n is 1
            return .one
        }
        if (n >= 2 && n <= 4) { // n in 2..4
            return .few
        }
    case 0x6272: // br
        if (n != 0) && (m1000000 == 0) { // n is not 0 and n mod 1000000 is 0
            return .many
        }
        if (m10 == 1) && ((m100 != 11) && (m100 != 71) && (m100 != 91)) { // n mod 10 is 1 and n mod 100 not in 11,71,91
            return .one
        }
        if (m10 == 2) && ((m100 != 12) && (m100 != 72) && (m100 != 92)) { // n mod 10 is 2 and n mod 100 not in 12,72,92
            return .two
        }
        if ((m10 >= 3 && m10 <= 4) || (m10 == 9)) && ((m100 < 10 || m100 > 19) && (m100 < 70 || m100 > 79) && (m100 < 90 || m100 > 99)) { // n mod 10 in 3..4,9 and n mod 100 not in 10..19,70..79,90..99
            return .few
        }
    case 0x736c: // sl
        if m100 == 2 { // n mod 100 is 2
            return .two
        }
        if m100 == 1 { // n mod 100 is 1
            return .one
        }
        if (m100 >= 3 && m100 <= 4) { // n mod 100 in 3..4
            return .few
        }
    case 0x6c6167: // lag
        if n == 0 { // n is 0
            return .zero
        }
        if ((n >= 0 && n <= 2)) && (n != 0) && (n != 2) { // n within 0..2 and n is not 0 and n is not 2
            return .one
        }
    case 0x706c: // pl
        if n == 1 { // n is 1
            return .one
        }
        if ((m10 >= 2 && m10 <= 4)) && ((m100 < 12 || m100 > 14)) { // n mod 10 in 2..4 and n mod 100 not in 12..14
            return .few
        }
        if ((n != 1) && ((m10 >= 0 && m10 <= 1))) || ((m10 >= 5 && m10 <= 9)) || ((m100 >= 12 && m100 <= 14)) { // n is not 1 and n mod 10 in 0..1 or n mod 10 in 5..9 or n mod 100 in 12..14
            return .many
        }
    case 0x6764: // gd
        if (n == 2) || (n == 12) { // n in 2,12
            return .two
        }
        if (n == 1) || (n == 11) { // n in 1,11
            return .one
        }
        if (n >= 3 && n <= 10) || (n >= 13 && n <= 19) { // n in 3..10,13..19
            return .few
        }
    case 0x6776: // gv
        if ((m10 >= 1 && m10 <= 2)) || (m20 == 0) { // n mod 10 in 1..2 or n mod 20 is 0
            return .one
        }
    case 0x6d6b: // mk
        if (m10 == 1) && (n != 11) { // n mod 10 is 1 and n is not 11
            return .one
        }
    case 0x6d74: // mt
        if n == 1 { // n is 1
            return .one
        }
        if (m100 >= 11 && m100 <= 19) { // n mod 100 in 11..19
            return .many
        }
        if (n == 0) || ((m100 >= 2 && m100 <= 10)) { // n is 0 or n mod 100 in 2..10
            return .few
        }
    case 0x6d6f, // mo
         0x726f: // ro
        if n == 1 { // n is 1
            return .one
        }
        if (n == 0) || ((n != 1) && ((m100 >= 1 && m100 <= 19))) { // n is 0 OR n is not 1 AND n mod 100 in 1..19
            return .few
        }
    case 0x6761: // ga
        if n == 2 { // n is 2
            return .two
        }
        if n == 1 { // n is 1
            return .one
        }
        if (n >= 3 && n <= 6) { // n in 3..6
            return .few
        }
        if (n >= 7 && n <= 10) { // n in 7..10
            return .many
        }
    case 0x6666, // ff
         0x6672, // fr
         0x6b6162: // kab
        if ((n >= 0 && n <= 2)) && (n != 2) { // n within 0..2 and n is not 2
            return .one
        }
    case 0x6975, // iu
         0x6b77, // kw
         0x7365, // se
         0x6e6171, // naq
         0x736d61, // sma
         0x736d69, // smi
         0x736d6a, // smj
         0x736d6e, // smn
         0x736d73: // sms
        if n == 2 { // n is 2
            return .two
        }
        if n == 1 { // n is 1
            return .one
        }
    case 0x616b, // ak
         0x616d, // am
         0x6268, // bh
         0x6869, // hi
         0x6c6e, // ln
         0x6d67, // mg
         0x7469, // ti
         0x746c, // tl
         0x7761, // wa
         0x66696c, // fil
         0x677577, // guw
         0x6e736f: // nso
        if (n >= 0 && n <= 1) { // n in 0..1
            return .one
        }
    case 0x747a6d: // tzm
        if ((n >= 0 && n <= 1)) || ((n >= 11 && n <= 99)) { // n in 0..1 or n in 11..99
            return .one
        }
    case 0x6166, // af
         0x6267, // bg
         0x626e, // bn
         0x6361, // ca
         0x6461, // da
         0x6465, // de
         0x6476, // dv
         0x6565, // ee
         0x656c, // el
         0x656e, // en
         0x656f, // eo
         0x6573, // es
         0x6574, // et
         0x6575, // eu
         0x6669, // fi
         0x666f, // fo
         0x6679, // fy
         0x676c, // gl
         0x6775, // gu
         0x6861, // ha
         0x6973, // is
         0x6974, // it
         0x6b6b, // kk
         0x6b6c, // kl
         0x6b73, // ks
         0x6b75, // ku
         0x6b79, // ky
         0x6c62, // lb
         0x6c67, // lg
         0x6d6c, // ml
         0x6d6e, // mn
         0x6d72, // mr
         0x6e62, // nb
         0x6e64, // nd
         0x6e65, // ne
         0x6e6c, // nl
         0x6e6e, // nn
         0x6e6f, // no
         0x6e72, // nr
         0x6e79, // ny
         0x6f6d, // om
         0x6f72, // or
         0x6f73, // os
         0x7061, // pa
         0x7073, // ps
         0x7074, // pt
         0x726d, // rm
         0x736e, // sn
         0x736f, // so
         0x7371, // sq
         0x7373, // ss
         0x7374, // st
         0x7376, // sv
         0x7377, // sw
         0x7461, // ta
         0x7465, // te
         0x746b, // tk
         0x746e, // tn
         0x7473, // ts
         0x7572, // ur
         0x7665, // ve
         0x766f, // vo
         0x7868, // xh
         0x7a75, // zu
         0x617361, // asa
         0x617374, // ast
         0x62656d, // bem
         0x62657a, // bez
         0x627278, // brx
         0x636767, // cgg
         0x636872, // chr
         0x636b62, // ckb
         0x667572, // fur
         0x677377, // gsw
         0x686177, // haw
         0x6a676f, // jgo
         0x6a6d63, // jmc
         0x6b616a, // kaj
         0x6b6367, // kcg
         0x6b6b6a, // kkj
         0x6b7362, // ksb
         0x6d6173, // mas
         0x6d676f, // mgo
         0x6e6168, // nah
         0x6e6e68, // nnh
         0x6e796e, // nyn
         0x706170, // pap
         0x726f66, // rof
         0x72776b, // rwk
         0x736171, // saq
         0x736568, // seh
         0x737379, // ssy
         0x737972, // syr
         0x74656f, // teo
         0x746967, // tig
         0x76756e, // vun
         0x776165, // wae
         0x786f67: // xog
        if n == 1 { // n is 1
            return .one
        }
    case 0x6172: // ar
        if n == 2 { // n is 2
            return .two
        }
        if n == 1 { // n is 1
            return .one
        }
        if n == 0 { // n is 0
            return .zero
        }
        if (m100 >= 3 && m100 <= 10) { // n mod 100 in 3..10
            return .few
        }
        if (m100 >= 11 && m100 <= 99) { // n mod 100 in 11..99
            return .many
        }
    default:
        break
    }
    return .other
}
