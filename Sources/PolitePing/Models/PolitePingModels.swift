import Foundation

public struct PolitePingConfiguration: Sendable {
    public var provider: PolitePingProvider
    public var originalPolicy: OriginalMessagePolicy
    public var fallbackToRuleBased: Bool
    public var locale: Locale
    public var appName: String?

    public init(
        provider: PolitePingProvider,
        originalPolicy: OriginalMessagePolicy = .sendOriginalOnFlaggedOnly,
        fallbackToRuleBased: Bool = true,
        locale: Locale = .current,
        appName: String? = nil
    ) {
        self.provider = provider
        self.originalPolicy = originalPolicy
        self.fallbackToRuleBased = fallbackToRuleBased
        self.locale = locale
        self.appName = appName
    }
}

public struct PolitePingRequest: Sendable, Equatable {
    public var text: String
    public var context: String?

    public init(text: String, context: String? = nil) {
        self.text = text
        self.context = context
    }
}

public struct PolitePingResult: Sendable, Equatable {
    public var originalText: String
    public var rewrittenText: String
    public var angerScore: Double
    public var confidence: Double
    public var flags: Set<PolitePingFlag>
    public var shouldIncludeOriginal: Bool

    public init(
        originalText: String,
        rewrittenText: String,
        angerScore: Double,
        confidence: Double,
        flags: Set<PolitePingFlag>,
        shouldIncludeOriginal: Bool
    ) {
        self.originalText = originalText
        self.rewrittenText = rewrittenText
        self.angerScore = angerScore
        self.confidence = confidence
        self.flags = flags
        self.shouldIncludeOriginal = shouldIncludeOriginal
    }
}

public enum PolitePingFlag: String, Sendable, Codable, Hashable {
    case highAnger
    case possiblePersonalInfo
    case meaningShiftRisk
    case providerFailed
    case ruleBasedFallback
}

public struct PolitePingOutgoingPayload: Sendable, Encodable, Equatable {
    public var message: String
    public var originalMessage: String?
    public var angerScore: Double
    public var flags: [String]

    public init(result: PolitePingResult) {
        self.message = result.rewrittenText
        self.originalMessage = result.shouldIncludeOriginal ? result.originalText : nil
        self.angerScore = result.angerScore
        self.flags = result.flags.map(\.rawValue).sorted()
    }
}

public enum PolitePingError: Error, LocalizedError, Sendable, Equatable {
    case emptyText
    case invalidResponse
    case providerUnavailable
    case requestFailed(String)

    public var errorDescription: String? {
        switch self {
        case .emptyText: return "問い合わせ本文が空です。"
        case .invalidResponse: return "AIからの応答を読み取れませんでした。"
        case .providerUnavailable: return "AIプロバイダが利用できません。"
        case .requestFailed(let message): return message
        }
    }
}
