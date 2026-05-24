import Foundation

public struct PolitePingClient: Sendable {
    public let configuration: PolitePingConfiguration
    private let promptBuilder: PromptBuilder
    private let safetyPolicy: SafetyPolicy
    private let ruleBasedRewriter: RuleBasedRewriter

    public init(
        configuration: PolitePingConfiguration,
        promptBuilder: PromptBuilder = PromptBuilder(),
        safetyPolicy: SafetyPolicy = SafetyPolicy(),
        ruleBasedRewriter: RuleBasedRewriter = RuleBasedRewriter()
    ) {
        self.configuration = configuration
        self.promptBuilder = promptBuilder
        self.safetyPolicy = safetyPolicy
        self.ruleBasedRewriter = ruleBasedRewriter
    }

    public func transform(_ request: PolitePingRequest) async throws -> PolitePingResult {
        let original = request.text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !original.isEmpty else { throw PolitePingError.emptyText }

        let prompt = promptBuilder.build(
            locale: configuration.locale,
            appName: configuration.appName,
            context: request.context
        )

        do {
            let rewritten = try await rewriteWithProvider(prompt: prompt, original: original)
            return makeResult(original: original, rewritten: rewritten, extraFlags: [])
        } catch {
            guard configuration.fallbackToRuleBased else {
                throw error
            }
            let rewritten = ruleBasedRewriter.rewrite(original)
            return makeResult(original: original, rewritten: rewritten, extraFlags: [.providerFailed, .ruleBasedFallback])
        }
    }

    public func outgoingPayload(from result: PolitePingResult) -> PolitePingOutgoingPayload {
        PolitePingOutgoingPayload(result: result)
    }

    private func rewriteWithProvider(prompt: String, original: String) async throws -> String {
        switch configuration.provider {
        case .openAI(let apiKey, let model):
            return try await OpenAIProvider(apiKey: apiKey, model: model)
                .rewrite(prompt: prompt, originalText: original)
        case .anthropic(let apiKey, let model):
            return try await AnthropicProvider(apiKey: apiKey, model: model)
                .rewrite(prompt: prompt, originalText: original)
        case .gemini(let apiKey, let model):
            return try await GeminiProvider(apiKey: apiKey, model: model)
                .rewrite(prompt: prompt, originalText: original)
        case .custom(let provider):
            return try await provider.rewrite(prompt: prompt, originalText: original)
        case .ruleBasedOnly:
            return ruleBasedRewriter.rewrite(original)
        }
    }

    private func makeResult(original: String, rewritten: String, extraFlags: Set<PolitePingFlag>) -> PolitePingResult {
        var evaluation = safetyPolicy.evaluate(original: original, rewritten: rewritten)
        evaluation.flags.formUnion(extraFlags)
        let includeOriginal = safetyPolicy.shouldIncludeOriginal(
            policy: configuration.originalPolicy,
            flags: evaluation.flags
        )
        return PolitePingResult(
            originalText: original,
            rewrittenText: rewritten.trimmingCharacters(in: .whitespacesAndNewlines),
            angerScore: evaluation.angerScore,
            confidence: evaluation.confidence,
            flags: evaluation.flags,
            shouldIncludeOriginal: includeOriginal
        )
    }
}
