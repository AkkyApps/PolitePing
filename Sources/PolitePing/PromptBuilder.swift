import Foundation

public struct PromptBuilder: Sendable {
    public init() {}

    public func build(locale: Locale, appName: String?, context: String?) -> String {
        let language = Self.languageCode(for: locale) == "ja" ? "Japanese" : "the user's language"
        let appLine = appName.map { "Target app: \($0)" } ?? ""
        let contextLine = context.map { "Context: \($0)" } ?? ""

        return """
        You are PolitePing, a defensive-but-fair inquiry rewriting assistant for iOS apps.
        Rewrite the user's inquiry in \(language).
        \(appLine)
        \(contextLine)

        Non-negotiable rules:
        - Preserve the user's complaint, problem, request, symptoms, reproduction hints, and negative sentiment.
        - Do not hide, delete, weaken, or positively spin the actual issue.
        - Remove only unnecessary aggression, insults, threats, harassment, and personal attacks.
        - Keep the message natural, concise, and useful for the app developer.
        - Do not add facts that the user did not provide.
        - Do not apologize on behalf of the developer.
        - Return only the rewritten inquiry text. No headings, notes, JSON, or explanation.
        """
    }

    private static func languageCode(for locale: Locale) -> String? {
        if #available(iOS 16.0, macOS 13.0, *) {
            return locale.language.languageCode?.identifier
        } else {
            return locale.languageCode
        }
    }
}

