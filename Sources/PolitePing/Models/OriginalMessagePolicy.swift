import Foundation

/// Controls whether the original user text is included in the outgoing inquiry payload.
public enum OriginalMessagePolicy: Sendable, Equatable {
    /// Send only the rewritten message.
    case neverSendOriginal

    /// Always include both the original and rewritten messages.
    case sendOriginalToDeveloper

    /// Include the original only when PolitePing detects a high-risk rewrite.
    case sendOriginalOnFlaggedOnly
}
