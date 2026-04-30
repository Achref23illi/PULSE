//
//  ChatView.swift
//  PULSE
//
//  Coach chat screen. Header → scrolling messages → composer with the
//  AI signature as the voice button.
//

import SwiftUI

struct ChatView: View {

    @State private var state = ChatState()
    @FocusState private var inputFocused: Bool
    @Environment(\.pulseAccent) private var accent
    var onClose: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            header
            messages
            composer
        }
        .background(PulseColor.bg)
        .preferredColorScheme(.dark)
    }

    // MARK: Header

    private var header: some View {
        HStack {
            Button(action: onClose) {
                Text("← Today")
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(PulseColor.text2)
            }
            Spacer()
            MicroLabel("Coach")
            Spacer()
            Color.clear.frame(width: 40, height: 1)
        }
        .padding(.horizontal, PulseSpacing.xl2)
        .padding(.vertical, PulseSpacing.m)
        .overlay(alignment: .bottom) {
            Rectangle().fill(PulseColor.border).frame(height: 1)
        }
    }

    // MARK: Messages

    private var messages: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 0) {
                    ForEach(state.messages) { msg in
                        MessageBubble(message: msg).id(msg.id)
                    }
                    if state.voice.isListening {
                        listeningRow
                    }
                    if let err = state.error {
                        Text(err)
                            .font(PulseFont.bodySmall)
                            .foregroundStyle(PulseColor.error)
                    }
                }
                .padding(.horizontal, PulseSpacing.xl)
                .padding(.top, PulseSpacing.xl)
            }
            .onChange(of: state.messages.last?.text) { _, _ in
                if let last = state.messages.last {
                    withAnimation(PulseMotion.standard) {
                        proxy.scrollTo(last.id, anchor: .bottom)
                    }
                }
            }
        }
    }

    private var listeningRow: some View {
        HStack(spacing: PulseSpacing.sm) {
            AISignature(state: .listening, size: 20, amplitude: state.voice.amplitude)
            Text(state.voice.transcript.isEmpty ? "Listening…" : state.voice.transcript)
                .font(PulseFont.bodySmall)
                .foregroundStyle(PulseColor.text2)
                .italic()
        }
        .padding(.bottom, PulseSpacing.l)
    }

    // MARK: Composer

    private var composer: some View {
        HStack(spacing: PulseSpacing.m) {
            inputField
            voiceButton
        }
        .padding(.horizontal, PulseSpacing.l)
        .padding(.vertical, PulseSpacing.m)
        .padding(.bottom, PulseSpacing.xl4)
        .overlay(alignment: .top) {
            Rectangle().fill(PulseColor.border).frame(height: 1)
        }
    }

    private var inputField: some View {
        HStack {
            TextField("Ask the coach…", text: Binding(get: { state.input }, set: { state.input = $0 }))
                .focused($inputFocused)
                .font(PulseFont.bodySmall)
                .foregroundStyle(PulseColor.text)
                .submitLabel(.send)
                .onSubmit {
                    Task { await state.send() }
                }
        }
        .padding(.horizontal, PulseSpacing.l)
        .frame(height: 44)
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(PulseColor.border, lineWidth: 1)
        )
        .accessibilityLabel("Message coach")
    }

    private var voiceButton: some View {
        Button {
            Task {
                if state.voice.isListening {
                    await state.endVoiceTurn()
                } else {
                    await state.startVoiceTurn()
                }
            }
        } label: {
            ZStack {
                Circle()
                    .fill(state.voice.isListening ? accent.color : PulseColor.card)
                AISignature(
                    state: state.voice.isListening ? .listening : .idle,
                    size: 32,
                    amplitude: state.voice.isListening ? state.voice.amplitude : nil,
                    color: state.voice.isListening ? accent.ink : accent.color
                )
            }
            .frame(width: 56, height: 56)
        }
        .accessibilityLabel(state.voice.isListening ? "Stop listening" : "Start listening")
    }
}

#Preview("Chat · dark") {
    ChatView()
}
