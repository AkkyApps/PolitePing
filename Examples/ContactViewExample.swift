import SwiftUI
import PolitePing

/// A minimal example wiring `PolitePingContactForm` into a SwiftUI app.
///
/// In a real app the API key should be loaded from your own backend or
/// Keychain — never hard-coded.
@available(iOS 16.0, macOS 13.0, *)
struct ContactViewExample: View {
    @State private var policy: OriginalMessagePolicy = .sendOriginalOnFlaggedOnly

    private var client: PolitePingClient {
        PolitePingClient(
            configuration: .init(
                provider: .ruleBasedOnly, // Swap for .openAI / .anthropic / .gemini in production.
                originalPolicy: policy,
                fallbackToRuleBased: true,
                appName: "Example App"
            )
        )
    }

    var body: some View {
        NavigationStack {
            PolitePingContactForm(client: client) { payload in
                // Forward to your backend / email endpoint / support tool.
                print("message:", payload.message)
                if let original = payload.originalMessage {
                    print("original:", original)
                }
            }
            .toolbar {
                ToolbarItem(placement: .automatic) {
                    Menu {
                        Picker("Original Message Policy", selection: $policy) {
                            Text("Never send original").tag(OriginalMessagePolicy.neverSendOriginal)
                            Text("Send when flagged").tag(OriginalMessagePolicy.sendOriginalOnFlaggedOnly)
                            Text("Always send original").tag(OriginalMessagePolicy.sendOriginalToDeveloper)
                        }
                    } label: {
                        Label("Policy", systemImage: "shield.lefthalf.filled")
                    }
                }
            }
        }
    }
}
