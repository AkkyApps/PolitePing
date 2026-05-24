import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Calls any OpenAI-compatible `/chat/completions` endpoint.
///
/// Override `endpoint` to target Azure OpenAI, OpenRouter, Groq, or another
/// OpenAI-compatible gateway.
public struct OpenAIProvider: PolitePingProviding {
    public let apiKey: String
    public let model: String
    public let endpoint: URL
    public let session: URLSession

    public init(
        apiKey: String,
        model: String = "gpt-4o-mini",
        endpoint: URL = URL(string: "https://api.openai.com/v1/chat/completions")!,
        session: URLSession = .shared
    ) {
        self.apiKey = apiKey
        self.model = model
        self.endpoint = endpoint
        self.session = session
    }

    public func rewrite(prompt: String, originalText: String) async throws -> String {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = RequestBody(
            model: model,
            messages: [
                .init(role: "system", content: prompt),
                .init(role: "user", content: originalText)
            ],
            temperature: 0.2
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)
        try PolitePingHTTP.validate(response: response, data: data)

        let decoded = try JSONDecoder().decode(ResponseBody.self, from: data)
        guard let text = decoded.choices.first?.message.content
            .trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else {
            throw PolitePingError.invalidResponse
        }
        return text
    }

    private struct RequestBody: Encodable {
        struct Message: Encodable { let role: String; let content: String }
        let model: String
        let messages: [Message]
        let temperature: Double
    }

    private struct ResponseBody: Decodable {
        struct Choice: Decodable {
            struct Message: Decodable { let content: String }
            let message: Message
        }
        let choices: [Choice]
    }
}
