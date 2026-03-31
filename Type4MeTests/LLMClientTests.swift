import XCTest
@testable import Type4Me

final class LLMClientTests: XCTestCase {

    // MARK: - Think Tag Stripping

    func testStrippingThinkTags_closedTag() {
        let input = "<think>some reasoning</think>Hello world"
        XCTAssertEqual(input.strippingThinkTags(), "Hello world")
    }

    func testStrippingThinkTags_unclosedTag() {
        let input = "<think>partial reasoning that got truncated"
        XCTAssertEqual(input.strippingThinkTags(), "")
    }

    func testStrippingThinkTags_multipleBlocks() {
        let input = "<think>block1</think>Hello<think>block2</think> world"
        XCTAssertEqual(input.strippingThinkTags(), "Hello world")
    }

    func testStrippingThinkTags_noTags() {
        let input = "Just normal text"
        XCTAssertEqual(input.strippingThinkTags(), "Just normal text")
    }

    func testStrippingThinkTags_multilineContent() {
        let input = "<think>\nline1\nline2\n</think>Result"
        XCTAssertEqual(input.strippingThinkTags(), "Result")
    }

    func testStrippingThinkTags_emptyString() {
        XCTAssertEqual("".strippingThinkTags(), "")
    }

    // MARK: - Prompt Template Interpolation

    func testPromptInterpolation_basic() {
        let prompt = "Please fix: {text}"
        let result = prompt.replacingOccurrences(of: "{text}", with: "hello world")
        XCTAssertEqual(result, "Please fix: hello world")
    }

    func testPromptInterpolation_chineseText() {
        let prompt = "请修正以下文本：{text}"
        let result = prompt.replacingOccurrences(of: "{text}", with: "你好世界")
        XCTAssertEqual(result, "请修正以下文本：你好世界")
    }

    func testPromptInterpolation_noPlaceholder() {
        let prompt = "No placeholder here"
        let result = prompt.replacingOccurrences(of: "{text}", with: "ignored")
        XCTAssertEqual(result, "No placeholder here")
    }

    // MARK: - LLMError Types

    func testLLMError_invalidURL_description() {
        let error = LLMError.invalidURL
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("URL"))
    }

    func testLLMError_requestFailed_description() {
        let error = LLMError.requestFailed(500)
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("500"))
    }

    func testLLMError_serverError_description() {
        let error = LLMError.serverError(statusCode: 401, message: "invalid api key")
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription!.contains("401"))
        XCTAssertTrue(error.errorDescription!.contains("invalid api key"))
    }

    func testLLMError_serverError_preservesMessage() {
        let error = LLMError.serverError(statusCode: 429, message: "rate limit exceeded")
        XCTAssertTrue(error.errorDescription!.contains("rate limit exceeded"))
    }
}
