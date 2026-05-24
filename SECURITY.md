# Security Policy

## Supported versions

PolitePing is in early development (0.x). Only the latest tag receives security fixes.

## Reporting a vulnerability

Please **do not** open a public GitHub issue for security-sensitive reports.

Instead, contact the maintainer privately via GitHub Security Advisories on this repository (`Security` tab → `Report a vulnerability`). Include:

- Affected version / commit.
- A minimal reproduction.
- The realistic impact.

We aim to acknowledge reports within 7 days.

## Scope

PolitePing is a client-side Swift package. The most relevant security concerns are:

- **API key handling.** PolitePing never persists API keys. It is the integrating app's responsibility to load keys from a secure source (Keychain, signed remote config, or a backend proxy) and not embed them in the app binary.
- **User data leaving the device.** When an AI provider is configured, the user's inquiry text is sent to that provider. Document this in your app's privacy policy.
- **Original-message disclosure.** The `OriginalMessagePolicy` configuration controls whether the raw user input is forwarded alongside the rewritten message. Choose conservatively.

## Out of scope

- Vulnerabilities in third-party AI provider services (OpenAI, Anthropic, Google, etc.). Report those to the relevant vendor.
- Application-level misconfiguration (e.g. hard-coded API keys in your own app).
