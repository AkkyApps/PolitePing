import XCTest
@testable import PolitePing

final class PolitePingTests: XCTestCase {

    // MARK: - Client / policy

    func testRuleBasedFallbackKeepsComplaint() async throws {
        let client = PolitePingClient(
            configuration: .init(provider: .ruleBasedOnly, originalPolicy: .sendOriginalOnFlaggedOnly)
        )
        let result = try await client.transform(.init(text: "最悪です。全然使えない！！金返せ"))
        XCTAssertTrue(
            result.rewrittenText.contains("困") || result.rewrittenText.contains("使え"),
            "Complaint signal must survive the rewrite (got: \(result.rewrittenText))"
        )
        XCTAssertTrue(result.shouldIncludeOriginal)
    }

    func testNeverSendOriginalPolicy() async throws {
        let client = PolitePingClient(
            configuration: .init(provider: .ruleBasedOnly, originalPolicy: .neverSendOriginal)
        )
        let result = try await client.transform(.init(text: "最悪です。全然使えない！！"))
        let payload = client.outgoingPayload(from: result)
        XCTAssertNil(payload.originalMessage)
    }

    func testAlwaysSendOriginalPolicy() async throws {
        let client = PolitePingClient(
            configuration: .init(provider: .ruleBasedOnly, originalPolicy: .sendOriginalToDeveloper)
        )
        let result = try await client.transform(.init(text: "アプリが起動しません。"))
        let payload = client.outgoingPayload(from: result)
        XCTAssertEqual(payload.originalMessage, "アプリが起動しません。")
    }

    func testEmptyInputThrows() async {
        let client = PolitePingClient(
            configuration: .init(provider: .ruleBasedOnly)
        )
        do {
            _ = try await client.transform(.init(text: "   "))
            XCTFail("Empty input should throw")
        } catch let error as PolitePingError {
            XCTAssertEqual(error, .emptyText)
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }

    func testProviderFailureFallsBackToRules() async throws {
        struct FailingProvider: PolitePingProviding {
            func rewrite(prompt: String, originalText: String) async throws -> String {
                throw PolitePingError.providerUnavailable
            }
        }
        let client = PolitePingClient(
            configuration: .init(
                provider: .custom(FailingProvider()),
                fallbackToRuleBased: true
            )
        )
        let result = try await client.transform(.init(text: "最悪。"))
        XCTAssertTrue(result.flags.contains(.providerFailed))
        XCTAssertTrue(result.flags.contains(.ruleBasedFallback))
    }

    func testProviderFailureWithoutFallbackPropagates() async {
        struct FailingProvider: PolitePingProviding {
            func rewrite(prompt: String, originalText: String) async throws -> String {
                throw PolitePingError.providerUnavailable
            }
        }
        let client = PolitePingClient(
            configuration: .init(
                provider: .custom(FailingProvider()),
                fallbackToRuleBased: false
            )
        )
        do {
            _ = try await client.transform(.init(text: "hello"))
            XCTFail("Expected error to propagate")
        } catch let error as PolitePingError {
            XCTAssertEqual(error, .providerUnavailable)
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }

    // MARK: - Rule-based rewriter

    func testRuleBasedRewriterNormalisesPunctuation() {
        let rewriter = RuleBasedRewriter()
        let output = rewriter.rewrite("バグだらけ！！！！どうにかしてくれ")
        XCTAssertFalse(output.contains("!!"))
        XCTAssertFalse(output.contains("！！"))
        XCTAssertTrue(output.hasSuffix("。"))
    }

    func testRuleBasedRewriterCollapsesSymbolRuns() {
        let rewriter = RuleBasedRewriter()
        let output = rewriter.rewrite("ひどい〜〜〜〜〜")
        XCTAssertFalse(output.contains("〜〜"))
    }

    func testRuleBasedRewriterRemovesSlurs() {
        let rewriter = RuleBasedRewriter()
        let output = rewriter.rewrite("バカ、死ね")
        XCTAssertFalse(output.contains("バカ"))
        XCTAssertFalse(output.contains("死ね"))
    }

    // MARK: - Safety policy

    func testSafetyPolicyFlagsPersonalInfo() {
        let policy = SafetyPolicy()
        let evaluation = policy.evaluate(
            original: "メールはtest@example.comです。",
            rewritten: "メールはtest@example.comです。"
        )
        XCTAssertTrue(evaluation.flags.contains(.possiblePersonalInfo))
    }

    func testSafetyPolicyFlagsMeaningShift() {
        let policy = SafetyPolicy()
        let evaluation = policy.evaluate(
            original: "アプリが起動しません。クラッシュします。",
            rewritten: "ありがとうございました。"
        )
        XCTAssertTrue(evaluation.flags.contains(.meaningShiftRisk))
    }
}
