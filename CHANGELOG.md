# Changelog

All notable changes to this project will be documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and this project adheres to [Semantic Versioning](https://semver.org/).

## [Unreleased]

### Added
- Built-in providers for OpenAI-compatible endpoints, Anthropic Messages API, and Google Gemini.
- `LocalLLMProvider` placeholder for future on-device LLM integration.
- SwiftUI form: Original vs. Polished comparison view, "整理しています…" progress label, and submit confirmation dialog.
- Stronger rule-based fallback (punctuation normalisation, symbol-run trimming, expanded soften list).
- Example: `OriginalMessagePolicy` toggle in the SwiftUI sample.
- `CONTRIBUTING.md`, `SECURITY.md`, GitHub issue / PR templates.

### Changed
- `OpenAICompatibleProvider` is now `OpenAIProvider`.

## [0.1.0] - 2026-05-24
- Initial public preview.
