import Foundation

/// Offline, rule-based rewriter used when no AI provider is available.
///
/// It only performs conservative cleanup: softening insults, normalising
/// punctuation, and trimming visual noise. It never removes the user's
/// complaint or changes the meaning of the inquiry.
public struct RuleBasedRewriter: Sendable {
    public init() {}

    public func rewrite(_ text: String) -> String {
        var output = text.trimmingCharacters(in: .whitespacesAndNewlines)
        output = applyReplacements(output)
        output = normalisePunctuation(output)
        output = trimRepeatedSymbols(output)
        output = collapseWhitespace(output)
        output = ensureSentenceEnding(output)
        return output
    }

    // MARK: - Steps

    private func applyReplacements(_ text: String) -> String {
        var output = text
        for (bad, good) in Self.replacements {
            output = output.replacingOccurrences(of: bad, with: good)
        }
        return output
    }

    private func normalisePunctuation(_ text: String) -> String {
        var output = text
        // Reduce shouting punctuation without erasing it entirely.
        output = output.replacingOccurrences(of: "!!!", with: "。")
        output = output.replacingOccurrences(of: "！！！", with: "。")
        output = output.replacingOccurrences(of: "!!", with: "。")
        output = output.replacingOccurrences(of: "！！", with: "。")
        output = output.replacingOccurrences(of: "???", with: "？")
        output = output.replacingOccurrences(of: "？？？", with: "？")
        output = output.replacingOccurrences(of: "??", with: "？")
        output = output.replacingOccurrences(of: "？？", with: "？")
        return output
    }

    private func trimRepeatedSymbols(_ text: String) -> String {
        // Collapse 3+ runs of the same symbol (e.g. "～～～～", "ーーーー") to one.
        let pattern = #"([！？!?ー～〜・…]){3,}"#
        return text.replacingOccurrences(
            of: pattern,
            with: "$1",
            options: .regularExpression
        )
    }

    private func collapseWhitespace(_ text: String) -> String {
        text.replacingOccurrences(
            of: #"[ \t]{2,}"#,
            with: " ",
            options: .regularExpression
        )
        .replacingOccurrences(
            of: #"\n{3,}"#,
            with: "\n\n",
            options: .regularExpression
        )
    }

    private func ensureSentenceEnding(_ text: String) -> String {
        guard let last = text.last else { return text }
        if "。．.？?！!".contains(last) { return text }
        // For Japanese-looking text default to 。, otherwise period.
        let hasJapanese = text.unicodeScalars.contains { scalar in
            (0x3040...0x309F).contains(scalar.value) || // Hiragana
            (0x30A0...0x30FF).contains(scalar.value) || // Katakana
            (0x4E00...0x9FFF).contains(scalar.value)    // CJK Unified
        }
        return text + (hasJapanese ? "。" : ".")
    }

    // MARK: - Data

    /// Mild softening of common Japanese / English insults and aggressive phrasing.
    /// The intent is to preserve the complaint while removing personal attacks.
    private static let replacements: [(String, String)] = [
        // Japanese — aggressive phrasing toward the product / developer
        ("ふざけんな", "困っています"),
        ("ふざけないで", "困っています"),
        ("ふざけるな", "困っています"),
        ("クソアプリ", "このアプリ"),
        ("ゴミアプリ", "このアプリ"),
        ("クソ", ""),
        ("ゴミ", ""),
        ("詐欺", "期待した動作と異なります"),
        ("金返せ", "返金についても確認したいです"),
        ("返金しろ", "返金について確認したいです"),
        ("最悪", "とても困っています"),
        ("全然使えない", "正常に使えません"),
        ("使えない", "うまく動作しません"),
        ("無能", ""),
        ("バカ", ""),
        ("馬鹿", ""),
        ("アホ", ""),
        ("死ね", ""),
        ("消えろ", ""),
        ("殺す", ""),
        // English — equivalent softening
        ("fuck you", ""),
        ("fucking", ""),
        ("fuck", ""),
        ("shit", ""),
        ("idiot", ""),
        ("moron", ""),
        ("stupid", ""),
        ("hate this app", "having trouble with this app"),
        ("hate you", ""),
        ("scam", "not what I expected"),
        ("useless", "not working as expected")
    ]
}
