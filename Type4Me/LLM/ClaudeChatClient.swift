import Foundation
import os

actor ClaudeChatClient: LLMClient {

    private let logger = Logger(subsystem: "com.type4me.llm", category: "ClaudeChatClient")

    /// Pre-establish TCP+TLS connection so the first real request skips handshake.
    func warmUp(baseURL: String) async {
        guard let url = URL(string: baseURL) else { return }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = TimingConstants.warmUpTimeoutSeconds
        _ = try? await URLSession.shared.data(for: request)
        logger.info("Claude connection pre-warmed to \(baseURL)")
    }

    /// Process text through Anthropic Messages API (streaming).
    func process(text: String, prompt: String, config: LLMConfig) async throws -> String {
        let trimmedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedText.isEmpty else { return text }
        let finalPrompt = prompt.replacingOccurrences(of: "{text}", with: trimmedText)

        guard let url = URL(string: "\(config.baseURL)/messages") else {
            throw LLMError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(config.apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = TimingConstants.llmTimeoutSeconds

        let body = ClaudeRequest(
            model: config.model,
            max_tokens: 4096,
            system: nil,
            messages: [ClaudeMessage(role: "user", content: finalPrompt)],
            stream: true
        )
        request.httpBody = try JSONEncoder().encode(body)

        logger.info("Claude request: \(text.count) chars, model=\(config.model)")

        let (bytes, response) = try await URLSession.shared.bytes(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw LLMError.requestFailed(0)
        }
        guard http.statusCode == 200 else {
            var errorBody = ""
            for try await line in bytes.lines { errorBody += line }
            let message = Self.extractErrorMessage(from: errorBody) ?? "HTTP \(http.statusCode)"
            logger.error("Claude HTTP \(http.statusCode): \(message)")
            throw LLMError.serverError(statusCode: http.statusCode, message: message)
        }

        // Parse SSE stream (Anthropic format)
        var result = ""
        for try await line in bytes.lines {
            guard line.hasPrefix("data: ") else { continue }
            let payload = String(line.dropFirst(6))
            guard let data = payload.data(using: .utf8),
                  let event = try? JSONDecoder().decode(ClaudeStreamEvent.self, from: data)
            else { continue }

            switch event.type {
            case "content_block_delta":
                if let delta = event.delta, let text = delta.text {
                    result += text
                }
            case "message_stop":
                break
            default:
                continue
            }
        }

        logger.info("Claude result: \(result.count) chars")

        return result.strippingThinkTags()
    }

    /// Try to extract a human-readable error message from a JSON error response body.
    private static func extractErrorMessage(from body: String) -> String? {
        guard let data = body.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else { return nil }

        // Anthropic-style: {"error": {"message": "..."}}
        if let errorObj = json["error"] as? [String: Any],
           let msg = errorObj["message"] as? String, !msg.isEmpty {
            return msg
        }
        // Flat: {"message": "..."}
        if let msg = json["message"] as? String, !msg.isEmpty {
            return msg
        }
        return nil
    }
}

// MARK: - Request Types

private struct ClaudeRequest: Encodable, Sendable {
    let model: String
    let max_tokens: Int
    let system: String?
    let messages: [ClaudeMessage]
    let stream: Bool
}

private struct ClaudeMessage: Encodable, Sendable {
    let role: String
    let content: String
}

// MARK: - Stream Response Types

private struct ClaudeStreamEvent: Decodable, Sendable {
    let type: String
    let delta: ClaudeDelta?
}

private struct ClaudeDelta: Decodable, Sendable {
    let text: String?
}
