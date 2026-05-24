import Foundation

public struct SafetyPolicy: Sendable {
    public init() {}

    public func evaluate(original: String, rewritten: String) -> (angerScore: Double, confidence: Double, flags: Set<PolitePingFlag>) {
        var flags = Set<PolitePingFlag>()
        let anger = angerScore(for: original)
        if anger >= 0.65 { flags.insert(.highAnger) }
        if containsPersonalInfoLikeText(original) { flags.insert(.possiblePersonalInfo) }

        let overlap = tokenOverlap(original, rewritten)
        let confidence = min(1.0, max(0.0, overlap))
        if confidence < 0.35 { flags.insert(.meaningShiftRisk) }

        return (anger, confidence, flags)
    }

    public func shouldIncludeOriginal(policy: OriginalMessagePolicy, flags: Set<PolitePingFlag>) -> Bool {
        switch policy {
        case .neverSendOriginal:
            return false
        case .sendOriginalToDeveloper:
            return true
        case .sendOriginalOnFlaggedOnly:
            return flags.contains(.highAnger) || flags.contains(.meaningShiftRisk) || flags.contains(.possiblePersonalInfo)
        }
    }

    private func angerScore(for text: String) -> Double {
        let lower = text.lowercased()
        let markers = [
            "最悪", "ふざけ", "詐欺", "金返", "クソ", "ゴミ", "使えない", "馬鹿", "バカ", "死ね", "消えろ",
            "worst", "scam", "refund", "stupid", "idiot", "useless", "hate"
        ]
        let hitCount = markers.filter { lower.contains($0) }.count
        let exclamation = text.filter { $0 == "!" || $0 == "！" }.count
        let questionBurst = text.contains("??") || text.contains("？？")
        let capsRatio = upperCaseRatio(text)

        var score = Double(hitCount) * 0.22 + Double(min(exclamation, 5)) * 0.04 + capsRatio * 0.25
        if questionBurst { score += 0.08 }
        if text.count > 300 && hitCount > 0 { score += 0.08 }
        return min(1.0, score)
    }

    private func containsPersonalInfoLikeText(_ text: String) -> Bool {
        let patterns = [
            #"[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}"#,
            #"\b\d{2,4}-\d{2,4}-\d{3,4}\b"#,
            #"\b\d{3}-\d{4}\b"#
        ]
        return patterns.contains { text.range(of: $0, options: .regularExpression) != nil }
    }

    private func tokenOverlap(_ a: String, _ b: String) -> Double {
        let left = Set(a.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init))
        let right = Set(b.lowercased().split { !$0.isLetter && !$0.isNumber }.map(String.init))
        guard !left.isEmpty else { return 1.0 }
        return Double(left.intersection(right).count) / Double(left.count)
    }

    private func upperCaseRatio(_ text: String) -> Double {
        let letters = text.filter { $0.isLetter }
        guard !letters.isEmpty else { return 0 }
        let upper = letters.filter { String($0).uppercased() == String($0) && String($0).lowercased() != String($0) }
        return Double(upper.count) / Double(letters.count)
    }
}
