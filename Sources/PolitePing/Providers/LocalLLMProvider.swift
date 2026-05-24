import Foundation

/// Placeholder for a future on-device / local-LLM provider.
///
/// Conform your local model (Core ML, llama.cpp wrapper, MLX, etc.) to
/// ``PolitePingProviding`` and pass it via ``PolitePingProvider/custom(_:)``.
/// This stub exists so the integration point has a canonical name.
public struct LocalLLMProvider: PolitePingProviding {
    public init() {}

    public func rewrite(prompt: String, originalText: String) async throws -> String {
        throw PolitePingError.providerUnavailable
    }
}
