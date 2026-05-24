import Foundation

/// AI providers PolitePing knows how to call.
///
/// `custom` lets you plug any backend or on-device model that conforms to
/// ``PolitePingProviding``. `ruleBasedOnly` skips network calls entirely and
/// uses the bundled rule-based rewriter.
public enum PolitePingProvider: Sendable {
    case openAI(apiKey: String, model: String = "gpt-4o-mini")
    case anthropic(apiKey: String, model: String = "claude-haiku-4-5-20251001")
    case gemini(apiKey: String, model: String = "gemini-1.5-flash")
    case custom(PolitePingProviding)
    case ruleBasedOnly
}

/// Implement this to route PolitePing through your own backend, gateway, or
/// on-device model.
public protocol PolitePingProviding: Sendable {
    /// - Parameters:
    ///   - prompt: The system prompt produced by ``PromptBuilder``.
    ///   - originalText: The raw user input.
    /// - Returns: The rewritten inquiry text only — no JSON, no headings.
    func rewrite(prompt: String, originalText: String) async throws -> String
}
