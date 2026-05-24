# Contributing to PolitePing

Thanks for considering a contribution. PolitePing is intentionally small — please read this guide before opening a PR.

## Project goals

PolitePing helps indie developers receive **constructive, readable** inquiries from users without silencing genuine complaints. Contributions should support that goal.

We will likely **decline** contributions that:

- Remove, hide, or soften the user's actual complaint or symptoms.
- Add sentiment scoring used to filter or rank users.
- Add tracking, analytics, or telemetry by default.
- Add hosted backends or vendor lock-in.
- Significantly increase the surface area of the public API.

We are happy to consider contributions that:

- Improve rewrite quality, especially for non-English locales.
- Add new `PolitePingProviding` implementations (Anthropic, Gemini, on-device, OpenRouter, etc.).
- Improve the SwiftUI sample's clarity and accessibility.
- Strengthen tests.
- Fix bugs and typos.

## Development

```bash
swift build
swift test
```

The package targets iOS 15+ and macOS 12+. SwiftUI views target iOS 15+ / macOS 12+.

## Style

- No new external dependencies without prior discussion.
- Keep public API surface small. Prefer `internal` until something is clearly needed.
- All new public types should be `Sendable`.
- Match the existing comment style — short doc comments on public symbols, no narration inside method bodies.

## Pull requests

1. Open an issue first for anything non-trivial.
2. Include tests for behaviour changes.
3. Run `swift test` locally before pushing.
4. Keep PRs focused — one topic per PR.

## License

By contributing you agree your work is released under the MIT license (see `LICENSE`).
