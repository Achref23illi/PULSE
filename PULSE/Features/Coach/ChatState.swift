//
//  ChatState.swift
//  PULSE
//
//  Holds the conversation, the streaming-in-flight indicator, and orchestrates
//  voice in / voice out around AIClient.
//

import Foundation

@Observable
@MainActor
final class ChatState {

    var messages: [ChatMessage] = []
    var input: String = ""
    var isStreaming: Bool = false
    var error: String? = nil

    private let client: AIClient
    let voice: VoiceCoach

    init(client: AIClient? = nil, voice: VoiceCoach? = nil) {
        // Default deps are constructed inside the MainActor-isolated init body,
        // not as parameter defaults (which evaluate in a nonisolated context).
        self.client = client ?? AIClient()
        self.voice = voice ?? VoiceCoach()
        // Seed with the design's mock conversation so the first launch isn't empty.
        // Phase 6+ replaces this with real persistence.
        for entry in MockData.coachConversation {
            messages.append(.init(
                role: entry.role == "ai" ? .assistant : .user,
                text: entry.text
            ))
        }
    }

    // MARK: Send

    func send() async {
        let text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isStreaming else { return }
        input = ""
        await streamReply(to: text)
    }

    func streamReply(to userText: String) async {
        let userMsg = ChatMessage(role: .user, text: userText)
        messages.append(userMsg)

        var assistant = ChatMessage(role: .assistant, text: "", isStreaming: true)
        messages.append(assistant)
        let assistantId = assistant.id

        isStreaming = true
        error = nil

        let history = messages.dropLast(2).map { $0 } // exclude the brand-new user + assistant placeholder
        do {
            for try await chunk in client.stream(history: Array(history), userInput: userText) {
                if let idx = messages.firstIndex(where: { $0.id == assistantId }) {
                    messages[idx].text += chunk
                }
            }
        } catch {
            self.error = (error as? AIClientError)?.errorDescription ?? error.localizedDescription
        }

        if let idx = messages.firstIndex(where: { $0.id == assistantId }) {
            messages[idx].isStreaming = false
            assistant = messages[idx]
        }
        isStreaming = false
        // Speech is opt-in: triggered explicitly from `endVoiceTurn()`, never
        // automatically after a typed turn.
    }

    // MARK: Voice

    func startVoiceTurn() async {
        let ok = await voice.requestPermissions()
        guard ok else {
            error = "Microphone or speech recognition not authorized."
            return
        }
        do {
            try voice.startListening()
        } catch {
            self.error = error.localizedDescription
        }
    }

    func endVoiceTurn() async {
        let captured = voice.transcript
        voice.stopListening()
        guard !captured.isEmpty else { return }
        await streamReply(to: captured)
        if let last = messages.last, last.role == .assistant, !last.text.isEmpty {
            voice.speak(last.text)
        }
    }
}
