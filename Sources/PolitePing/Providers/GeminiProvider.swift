import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Calls Google's Gemini `generateContent` endpoint.
public struct GeminiProvider: PolitePingProviding {
    public let apiKey: String
    public let model: String
    public let baseURL: URL
    public let session: URLSession

    public init(
        apiKey: String,
        model: String = "gemini-1.5-flash",
        baseURL: URL = URL(string: "https://generativelanguage.googleapis.com/v1beta")!,
        session: URLSession = .shared
    ) {
        self.apiKey = apiKey
        self.model = model
        self.baseURL = baseURL
        self.session = session
    }

    public func rewrite(prompt: String, originalText: String) async throws -> String {
        let url = baseURL
            .appendingPathComponent("models")
            .appendingPathComponent("\(model):generateContent")
        var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        components?.queryItems = [URLQueryItem(name: "key", value: apiKey)]
        guard let finalURL = components?.url else {
            throw PolitePingError.invalidResponse
        }

        var request = URLRequest(url: finalURL)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = RequestBody(
            systemInstruction: .init(parts: [.init(text: prompt)]),
            contents: [.init(role: "user", parts: [.init(text: originalText)])],
            generationConfig: .init(temperature: 0.2)
        )
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await session.data(for: request)
        try PolitePingHTTP.validate(response: response, data: data)

        let decoded = try JSONDecoder().decode(ResponseBody.self, from: data)
        let text = decoded.candidates.first?.content.parts
            .compactMap(\.text)
            .joined()
            .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        guard !text.isEmpty else { throw PolitePingError.invalidResponse }
        return text
    }

    private struct RequestBody: Encodable {
        struct Part: Encodable { let text: String }
        struct Content: Encodable { let role: String?; let parts: [Part]
            init(role: String? = nil, parts: [Part]) { self.role = role; self.parts = parts }
        }
        struct Generation: Encodable { let temperature: Double }
        let systemInstruction: Content
        let contents: [Content]
        let generationConfig: Generation
    }

    private struct ResponseBody: Decodable {
        struct Candidate: Decodable {
            struct Content: Decodable {
                struct Part: Decodable { let text: String? }
                let parts: [Part]
            }
            let content: Content
        }
        let candidates: [Candidate]
    }
}
