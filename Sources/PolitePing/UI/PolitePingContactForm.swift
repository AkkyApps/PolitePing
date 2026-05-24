#if canImport(SwiftUI)
import SwiftUI

/// A ready-to-drop SwiftUI contact form built on ``PolitePingClient``.
///
/// Behaviour:
/// 1. User types into a `TextEditor`.
/// 2. Tapping the action button runs the rewrite and reveals an Original vs.
///    Polished comparison.
/// 3. A second tap (after the comparison appears) submits the polished payload.
///
/// The view is intentionally minimal so apps can wrap it in their own
/// navigation chrome or restyle it.
@available(iOS 15.0, macOS 12.0, *)
public struct PolitePingContactForm: View {
    @State private var inputText: String = ""
    @State private var latestResult: PolitePingResult?
    @State private var isProcessing = false
    @State private var errorMessage: String?
    @State private var showSubmitConfirmation = false

    private let client: PolitePingClient
    private let title: String
    private let placeholder: String
    private let context: String?
    private let onSubmit: (PolitePingOutgoingPayload) async throws -> Void

    public init(
        title: String = "お問い合わせ",
        placeholder: String = "困っていることを入力してください",
        context: String? = nil,
        client: PolitePingClient,
        onSubmit: @escaping (PolitePingOutgoingPayload) async throws -> Void
    ) {
        self.title = title
        self.placeholder = placeholder
        self.context = context
        self.client = client
        self.onSubmit = onSubmit
    }

    public var body: some View {
        Form {
            inputSection
            if let latestResult {
                comparisonSection(result: latestResult)
            }
            if let errorMessage {
                Section {
                    Text(errorMessage).foregroundStyle(.red)
                }
            }
            actionSection
        }
        .confirmationDialog(
            "この内容で送信しますか？",
            isPresented: $showSubmitConfirmation,
            titleVisibility: .visible
        ) {
            Button("送信", role: .none) { Task { await submit() } }
            Button("キャンセル", role: .cancel) {}
        } message: {
            if latestResult?.shouldIncludeOriginal == true {
                Text("元の入力内容も開発者に送信されます。")
            } else {
                Text("整形後のメッセージのみ送信されます。")
            }
        }
    }

    // MARK: - Sections

    private var inputSection: some View {
        Section(title) {
            ZStack(alignment: .topLeading) {
                if inputText.isEmpty {
                    Text(placeholder)
                        .foregroundStyle(.secondary)
                        .padding(.top, 8)
                        .padding(.leading, 5)
                }
                TextEditor(text: $inputText)
                    .frame(minHeight: 140)
                    .opacity(inputText.isEmpty ? 0.85 : 1)
            }
        }
    }

    private func comparisonSection(result: PolitePingResult) -> some View {
        Section("整形前後の比較") {
            VStack(alignment: .leading, spacing: 6) {
                Label("元の入力", systemImage: "doc.plaintext")
                    .font(.footnote).foregroundStyle(.secondary)
                Text(result.originalText)
                    .font(.callout)
                    .textSelection(.enabled)
            }
            .padding(.vertical, 4)

            VStack(alignment: .leading, spacing: 6) {
                Label("送信される内容", systemImage: "paperplane")
                    .font(.footnote).foregroundStyle(.secondary)
                Text(result.rewrittenText)
                    .textSelection(.enabled)
            }
            .padding(.vertical, 4)

            if result.shouldIncludeOriginal {
                Label("元の入力内容も開発者に送信されます。", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var actionSection: some View {
        Section {
            Button(action: handlePrimaryAction) {
                HStack {
                    if isProcessing { ProgressView() }
                    Text(buttonTitle)
                }
                .frame(maxWidth: .infinity)
            }
            .disabled(isProcessing || inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
    }

    private var buttonTitle: String {
        if isProcessing { return "内容を整理しています…" }
        return latestResult == nil ? "内容を整理する" : "送信する"
    }

    // MARK: - Actions

    private func handlePrimaryAction() {
        if latestResult == nil {
            Task { await prepareRewrite() }
        } else {
            showSubmitConfirmation = true
        }
    }

    private func prepareRewrite() async {
        errorMessage = nil
        isProcessing = true
        defer { isProcessing = false }
        do {
            let result = try await client.transform(.init(text: inputText, context: context))
            latestResult = result
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func submit() async {
        guard let result = latestResult else { return }
        errorMessage = nil
        isProcessing = true
        defer { isProcessing = false }
        do {
            try await onSubmit(client.outgoingPayload(from: result))
            inputText = ""
            latestResult = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
#endif
