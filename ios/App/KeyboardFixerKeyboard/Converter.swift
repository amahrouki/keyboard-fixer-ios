import Foundation

/// تحويل نص اتكتب بلغة كيبورد غلط (عربي 101 ↔ QWERTY)
/// نفس منطق نسخة الويندوز بالظبط.
enum FixDirection {
    case auto
    case enToAr
    case arToEn
}

enum KeyboardConverter {

    // English key -> Arabic char (standard Arabic 101 layout)
    static let enToAr: [Character: String] = [
        "`": "ذ", "q": "ض", "w": "ص", "e": "ث", "r": "ق", "t": "ف", "y": "غ",
        "u": "ع", "i": "ه", "o": "خ", "p": "ح", "[": "ج", "]": "د",
        "a": "ش", "s": "س", "d": "ي", "f": "ب", "g": "ل", "h": "ا", "j": "ت",
        "k": "ن", "l": "م", ";": "ك", "'": "ط",
        "z": "ئ", "x": "ء", "c": "ؤ", "v": "ر", "b": "لا", "n": "ى", "m": "ة",
        ",": "و", ".": "ز", "/": "ظ", "\\": "\\",
        "~": "ّ", "!": "!", "@": "@", "#": "#", "$": "$", "%": "٪", "^": "^",
        "&": "&", "*": "*", "(": ")", ")": "(", "_": "ـ", "+": "+",
        "{": "ج", "}": "د", "|": "|", "?": "؟", ":": ":"
    ]

    // Arabic char -> English key (reverse + explicit specials)
    static let arToEn: [Character: String] = {
        var map: [Character: String] = [:]
        // Deterministic order: iterate sorted keys so reverse choices are stable.
        for key in enToAr.keys.sorted() {
            let value = enToAr[key]!
            if value.count == 1, let ch = value.first, map[ch] == nil {
                map[ch] = String(key)
            }
        }
        map["ج"] = "["; map["د"] = "]"
        map["ِ"] = "T"; map["ٍ"] = "Y"; map["ّ"] = "~"; map["ْ"] = "U"
        map["،"] = "K"; map["؟"] = "?"; map["٪"] = "%"; map["ـ"] = "_"
        map["("] = ")"; map[")"] = "("
        map["أ"] = "H"; map["آ"] = "N"; map["إ"] = "Y"
        map["َ"] = "Q"; map["ً"] = "W"; map["ُ"] = "E"; map["ٌ"] = "R"
        return map
    }()

    static func convertEnToAr(_ text: String) -> String {
        var out = ""
        for ch in text {
            if let mapped = enToAr[ch] {
                out += mapped
            } else if ch.isUppercase, let lower = ch.lowercased().first,
                      let mapped = enToAr[lower] {
                out += mapped
            } else {
                out.append(ch)
            }
        }
        return out
    }

    static func convertArToEn(_ text: String) -> String {
        let chars = Array(text)
        var out = ""
        var i = 0
        while i < chars.count {
            if i + 1 < chars.count {
                let two = String(chars[i]) + String(chars[i + 1])
                // لا is ambiguous: b key, or ل+ا (g+h). Word-initial لا -> b,
                // medial لا -> g+h (e.g. سلام = sghl).
                if two == "لا" && (i == 0 || chars[i - 1].isWhitespace) {
                    out += "b"; i += 2; continue
                }
                if two == "لأ" { out += "G"; i += 2; continue }
                if two == "لآ" { out += "B"; i += 2; continue }
                if two == "لإ" { out += "lh"; i += 2; continue }
            }
            let ch = chars[i]
            if let mapped = arToEn[ch] {
                out += mapped
            } else {
                out.append(ch)
            }
            i += 1
        }
        return out
    }

    /// Returns true when the text looks Arabic (so fix = ar→en).
    static func looksArabic(_ text: String) -> Bool {
        var ar = 0
        var en = 0
        for scalar in text.unicodeScalars {
            if (0x0600...0x06FF).contains(scalar.value) {
                ar += 1
            } else if (65...90).contains(scalar.value) || (97...122).contains(scalar.value) {
                en += 1
            }
        }
        if ar > en { return true }
        if en > ar { return false }
        return en == 0
    }

    static func convert(_ text: String, direction: FixDirection) -> String {
        switch direction {
        case .enToAr:
            return convertEnToAr(text)
        case .arToEn:
            return convertArToEn(text)
        case .auto:
            return looksArabic(text) ? convertArToEn(text) : convertEnToAr(text)
        }
    }
}
