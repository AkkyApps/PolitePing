import Foundation
#if canImport(FoundationNetworking)
import FoundationNetworking
#endif

/// Shared HTTP helpers used by built-in providers.
enum PolitePingHTTP {
    static func validate(response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else { return }
        guard !(200..<300).contains(http.statusCode) else { return }
        let message = String(data: data, encoding: .utf8) ?? "AI request failed."
        throw PolitePingError.requestFailed("HTTP \(http.statusCode): \(message)")
    }
}
