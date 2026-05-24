# PolitePing

A small Swift Package that helps your iOS / macOS app receive **clearer, more readable inquiries** from users — without removing what they actually wanted to say.

PolitePing rewrites the inbound message into a calmer, more constructive form, and lets you (the developer) decide whether the raw input is forwarded alongside it.

> PolitePing is not a moderation tool, a complaint filter, or a sentiment-suppression layer.
> It is a clarity layer for support inboxes.

## Why this exists

Indie developers and small teams handle their own user inquiries. A single hostile message can derail a whole afternoon, and a confusing message can take three round-trips to act on.

At the same time, **users are often frustrated for legitimate reasons**, and silencing them is the wrong answer.

PolitePing tries to thread that needle: keep the complaint, the symptoms, the request, the negative sentiment — but drop the personal attacks and the visual shouting, so the developer can read the message once and act on it.

## Philosophy

- **Do not hide the complaint.** Symptoms, reproduction hints, and dissatisfaction must survive the rewrite.
- **Do not pretend to be the user.** PolitePing rewrites; it does not invent facts or apologise on the user's behalf.
- **Developer choice over user manipulation.** Whether the original text is forwarded is configured by the developer, not hidden from them.
- **Bring your own AI.** PolitePing has no hosted backend. You use your own OpenAI / Anthropic / Gemini / on-device account.
- **Degrade gracefully.** When AI is unavailable, the package still does something useful via a small rule-based rewriter.

## Features

- SwiftUI contact form drop-in (`PolitePingContactForm`).
- Built-in providers: OpenAI-compatible, Anthropic Messages, Google Gemini.
- Bring-your-own provider via the `PolitePingProviding` protocol (backend proxies, on-device LLMs, etc.).
- Configurable original-message policy: never / always / only when flagged.
- Local rule-based fallback when the network or AI provider fails.
- Lightweight signal flags: high-anger, possible PII, meaning-shift risk, provider failure.
- Sendable types, no third-party dependencies, iOS 15 / macOS 12 minimum.

## Installation

### Swift Package Manager (Xcode)

`File` → `Add Package Dependencies…` and enter the repository URL.

### Swift Package Manager (Package.swift)

```swift
dependencies: [
    .package(url: "https://github.com/AkkyApps/PolitePing.git", from: "0.1.0")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [.product(name: "PolitePing", package: "PolitePing")]
    )
]
```

## Quick start

```swift
import PolitePing

let client = PolitePingClient(
    configuration: .init(
        provider: .openAI(apiKey: loadAPIKey()), // never hard-code
        originalPolicy: .sendOriginalOnFlaggedOnly,
        appName: "My App"
    )
)

let result = try await client.transform(
    .init(text: userInput)
)

let payload = client.outgoingPayload(from: result)
// send `payload` to your backend, email endpoint, or support tool.
```

`payload` is `Encodable` and contains:

```json
{
  "message": "rewritten, easier-to-read inquiry",
  "originalMessage": "raw user input (only when policy allows)",
  "angerScore": 0.62,
  "flags": ["highAnger"]
}
```

## SwiftUI

```swift
import SwiftUI
import PolitePing

struct ContactView: View {
    let client = PolitePingClient(
        configuration: .init(
            provider: .openAI(apiKey: loadAPIKey()),
            originalPolicy: .sendOriginalOnFlaggedOnly,
            appName: "My App"
        )
    )

    var body: some View {
        PolitePingContactForm(client: client) { payload in
            try await send(payload) // your own send function
        }
    }
}
```

The built-in form:

1. Lets the user type freely.
2. On the first tap, shows an **Original vs. Polished** comparison.
3. On confirmation, hands you the outgoing payload via the `onSubmit` closure.

> _(Screenshots: drop them in `Docs/Screenshots/` and reference them here.)_

## Original message policy

```swift
public enum OriginalMessagePolicy {
    case neverSendOriginal
    case sendOriginalToDeveloper
    case sendOriginalOnFlaggedOnly
}
```

| Policy | Behaviour | When to use |
|---|---|---|
| `neverSendOriginal` | Forward only the rewritten message. | Strong privacy posture; you trust the rewrite. |
| `sendOriginalOnFlaggedOnly` | Forward the original only when PolitePing flags high anger, possible PII, or meaning-shift risk. | Recommended default. |
| `sendOriginalToDeveloper` | Always forward both. | Debugging, or when you need maximum signal. |

`sendOriginalOnFlaggedOnly` is the recommended default — it protects the user's voice without dumping every keystroke into your inbox.

## Switching AI provider

```swift
// OpenAI (or any OpenAI-compatible endpoint)
.openAI(apiKey: key, model: "gpt-4o-mini")

// Anthropic
.anthropic(apiKey: key, model: "claude-haiku-4-5-20251001")

// Google Gemini
.gemini(apiKey: key, model: "gemini-1.5-flash")

// No network call — pure local rule-based rewriting
.ruleBasedOnly

// Your own backend / proxy / on-device model
.custom(MyProvider())
```

A custom provider only needs to conform to one method:

```swift
struct MyProvider: PolitePingProviding {
    func rewrite(prompt: String, originalText: String) async throws -> String {
        // call your backend or local model
    }
}
```

## Rule-based fallback

When `fallbackToRuleBased` is enabled (default), a provider failure won't break the contact form. Instead, PolitePing applies a small set of local transformations:

- Softens common insults and aggressive phrasings (Japanese and English).
- Normalises shouting punctuation (`!!!` → `。`).
- Trims long runs of decorative symbols (`～～～～`, `ーーーー`).
- Ensures the sentence ends with a proper full stop.

The rule-based pass intentionally **does not** rephrase the complaint itself — it only cleans up surface aggression. The user's actual issue is preserved verbatim.

## API key safety

PolitePing **does not** store API keys. The key you pass into a provider only lives in memory.

Recommendations for production apps:

- Load keys from **Keychain** or a **signed remote config**, not from `UserDefaults`, not from a plist baked into the bundle.
- Better: route requests through your own **backend proxy** so the key never ships in the client at all. Implement `PolitePingProviding` to call that proxy.
- Treat any AI calls as billable from your own account. Set monthly limits in the provider dashboard.

## Roadmap

Not promises, just current direction:

- On-device / local-LLM provider (Core ML, MLX, llama.cpp wrappers).
- Optional toxicity / PII detection model.
- Lightweight per-rewrite analytics hook (opt-in, no telemetry by default).
- macOS-first sample app.
- UIKit wrapper.

Open an issue if any of these are blocking you.

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md). Short version: keep the API small, keep the philosophy intact, and write tests for behaviour changes.

Security reports → [`SECURITY.md`](SECURITY.md).

## License

[MIT](LICENSE).
