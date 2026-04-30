//
//  AIClient.swift
//  PULSE
//
//  Streaming Claude Messages API client. Token-by-token output via async
//  sequences. Uses prompt caching on the system prompt so repeat turns hit
//  the cache (per Anthropic best practice).
//

import Foundation

// MARK: - Domain

struct ChatMessage: Identifiable, Hashable {
    enum Role: String, Codable { case user, assistant }
    let id: UUID
    var role: Role
    var text: String
    var isStreaming: Bool

    init(id: UUID = UUID(), role: Role, text: String, isStreaming: Bool = false) {
        self.id = id
        self.role = role
        self.text = text
        self.isStreaming = isStreaming
    }
}

// MARK: - Errors

enum AIClientError: Error, LocalizedError {
    case missingAPIKey
    case http(status: Int, body: String?)
    case decoding(String)
    case stream(String)

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "ANTHROPIC_API_KEY is not set. Add it to Config.xcconfig."
        case .http(let status, let body):
            return "HTTP \(status): \(body ?? "")"
        case .decoding(let m): return "Decoding: \(m)"
        case .stream(let m):   return "Stream: \(m)"
        }
    }
}

// MARK: - Client

/// Streaming client for Anthropic's Messages API.
///
/// Reads the API key from `ANTHROPIC_API_KEY` in `Info.plist` (which Xcode
/// resolves from `Config.xcconfig`). Default model is `claude-sonnet-4-6`;
/// override at init.
@MainActor
final class AIClient {

    private let session: URLSession
    private let model: String
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!
    private let apiVersion = "2023-06-01"

    init(model: String = "claude-sonnet-4-6", session: URLSession = .shared) {
        self.model = model
        self.session = session
    }

    // MARK: - Streaming

    /// Streams a turn's tokens. The caller appends each yielded delta to the
    /// in-flight assistant message. Throws `AIClientError` on transport / API
    /// failures.
    func stream(
        history: [ChatMessage],
        userInput: String,
        maxTokens: Int = 1024
    ) -> AsyncThrowingStream<String, Error> {

        AsyncThrowingStream { continuation in
            Task { [weak self] in
                guard let self else { continuation.finish(); return }
                do {
                    let req = try self.buildRequest(history: history, userInput: userInput, maxTokens: maxTokens)
                    let (bytes, response) = try await self.session.bytes(for: req)
                    if let http = response as? HTTPURLResponse, !(200..<300).contains(http.statusCode) {
                        throw AIClientError.http(status: http.statusCode, body: nil)
                    }
                    for try await line in bytes.lines {
                        // Server-Sent Events: "data: {json}". Skip blank lines + event: lines.
                        guard line.hasPrefix("data: ") else { continue }
                        let payload = String(line.dropFirst("data: ".count))
                        if payload == "[DONE]" { break }
                        if let delta = self.extractTextDelta(from: payload) {
                            continuation.yield(delta)
                        }
                        if self.isMessageStop(payload) { break }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    // MARK: - Request

    private func buildRequest(
        history: [ChatMessage],
        userInput: String,
        maxTokens: Int
    ) throws -> URLRequest {
        guard let key = Self.apiKey, !key.isEmpty else {
            throw AIClientError.missingAPIKey
        }

        // Prompt caching on the system prompt so subsequent turns get the discount.
        // `cache_control: { type: ephemeral }` on the last system block triggers caching.
        let body: [String: Any] = [
            "model": model,
            "max_tokens": maxTokens,
            "stream": true,
            "system": [
                [
                    "type": "text",
                    "text": CoachPrompt.system,
                    "cache_control": ["type": "ephemeral"]
                ]
            ],
            "messages": Self.buildMessages(history: history, userInput: userInput)
        ]

        var req = URLRequest(url: endpoint)
        req.httpMethod = "POST"
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(key, forHTTPHeaderField: "x-api-key")
        req.setValue(apiVersion, forHTTPHeaderField: "anthropic-version")
        // Required header for prompt caching beta.
        req.setValue("prompt-caching-2024-07-31", forHTTPHeaderField: "anthropic-beta")
        req.httpBody = try JSONSerialization.data(withJSONObject: body)
        return req
    }

    private static func buildMessages(history: [ChatMessage], userInput: String) -> [[String: Any]] {
        var msgs: [[String: Any]] = history.map { m in
            [
                "role": m.role.rawValue,
                "content": [["type": "text", "text": m.text]]
            ]
        }
        msgs.append([
            "role": "user",
            "content": [["type": "text", "text": userInput]]
        ])
        return msgs
    }

    // MARK: - SSE parsing

    /// Pulls `delta.text` out of a `content_block_delta` SSE event.
    private func extractTextDelta(from payload: String) -> String? {
        guard let data = payload.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = obj["type"] as? String,
              type == "content_block_delta",
              let delta = obj["delta"] as? [String: Any],
              let dtype = delta["type"] as? String,
              dtype == "text_delta",
              let text = delta["text"] as? String
        else { return nil }
        return text
    }

    private func isMessageStop(_ payload: String) -> Bool {
        guard let data = payload.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let type = obj["type"] as? String
        else { return false }
        return type == "message_stop"
    }

    // MARK: - Key resolution

    /// Reads `ANTHROPIC_API_KEY` from Info.plist. Xcode injects this from
    /// `Config.xcconfig` if the build setting `INFOPLIST_KEY_ANTHROPIC_API_KEY`
    /// (or a custom `User-Defined` setting) is wired up.
    static var apiKey: String? {
        if let key = Bundle.main.object(forInfoDictionaryKey: "ANTHROPIC_API_KEY") as? String {
            // Xcode interpolates `$(VAR)` even at runtime sometimes — strip if unresolved.
            return key.hasPrefix("$(") ? nil : key
        }
        return nil
    }
}
