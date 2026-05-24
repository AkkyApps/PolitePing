import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Calls the Anthropic Messages API (`/v1/messages`).
public struct AnthropicProvider: PolitePingProviding {
    public let apiKey: String
    public let model: String
    public let endpoint: URL
    public let apiVersion: String
    public let session: URLSession
    public let maxTokens: Int

    public init(
        apiKey: String,
        model: String = "claude-haiku-4-5-20251001",
        endpoint: URL = URL(string: "https://api.anthropic.com/v1/messages")!,
        apiVersion: String = "2023-06-01",
        maxTokens: Int = 1024,
        session: URLSession = .shared
    ) {
        self.apiKey = apiKey
        self.model = model
        self.endpoint = endpoint
        self.apiVersion = apiVersion
        self.maxTokens = maxTokens
        self.session = session
    }

    public func rewrite(prompt: String, originalText: String) async throws -> String {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = RequestBody(
            model: model,
            max_tokens: maxTokens,
            system: prompt,
            messages: [.init(role: "user", content: originalText)]
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)
        try PolitePingHTTP.validate(response: response, data: data)

        let decoded = try JSONDecoder().decode(ResponseBody.self, from: data)
        let text = decoded.content
            .compactMap { $0.type == "text" ? $0.text : nil }
            .joined()
            .trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw PolitePingError.invalidResponse }
        return text
    }

    private struct RequestBody: Encodable {
        struct Message: Encodable { let role: String; let content: String }
        let model: String
        let max_tokens: Int
        let system: String
        let messages: [Message]
    }

    private struct ResponseBody: Decodable {
        struct Block: Decodable {
            let type: String
            let text: String?
        }
        let content: [Block]
    }
}
