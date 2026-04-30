//
//  MessagesListView.swift
//  PULSE
//

import SwiftUI

struct MessagesListView: View {

    @Environment(\.pulseAccent) private var accent
    @State private var search: String = ""

    private struct Thread: Identifiable {
        let id = UUID()
        let avatar: AppImage
        let name: String
        let preview: String
        let time: String
        let unread: Int
        let isCoach: Bool
    }

    private let threads: [Thread] = [
        .init(avatar: .avatarSelf, name: "PULSE Coach", preview: "I dropped one set off front squats given today's HRV.", time: "8m", unread: 2, isCoach: true),
        .init(avatar: .avatarHenry,  name: "Henry Parkus",   preview: "Want to lift Saturday morning?", time: "1h", unread: 0, isCoach: false),
        .init(avatar: .avatarTina,   name: "Tina Abraham",    preview: "20:54 on the 5K — your turn", time: "yesterday", unread: 0, isCoach: false),
        .init(avatar: .avatarMarcus, name: "Marcus Lin",      preview: "Have you tried banded RDLs?", time: "2d", unread: 0, isCoach: false),
        .init(avatar: .avatarSara,   name: "Sara Vahid",      preview: "Yoga class Sunday?", time: "5d", unread: 0, isCoach: false),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 0) {
                ForEach(threads) { t in
                    NavigationLink {
                        ConversationView(threadName: t.name, isCoach: t.isCoach)
                    } label: {
                        row(t)
                    }
                    .buttonStyle(.plain)
                    if t.id != threads.last?.id {
                        Divider().background(PulseColor.border)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(PulseColor.card)
            )
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Messages")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $search, prompt: "Search messages")
    }

    private func row(_ t: Thread) -> some View {
        HStack(spacing: PulseSpacing.l) {
            ZStack {
                if t.isCoach {
                    Circle().fill(accent.color)
                    AISignature(state: .idle, size: 28, color: accent.ink)
                } else {
                    CatalogImage(t.avatar)
                }
            }
            .frame(width: 48, height: 48)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(t.name).font(.system(size: 15, weight: .semibold)).foregroundStyle(PulseColor.text)
                    Spacer()
                    Text(t.time).font(.system(size: 10, design: .monospaced)).foregroundStyle(PulseColor.text3)
                }
                HStack {
                    Text(t.preview)
                        .font(PulseFont.bodySmall)
                        .foregroundStyle(t.unread > 0 ? PulseColor.text : PulseColor.text2)
                        .lineLimit(1)
                    Spacer()
                    if t.unread > 0 {
                        Text("\(t.unread)")
                            .font(.system(size: 10, weight: .semibold, design: .monospaced))
                            .foregroundStyle(accent.ink)
                            .frame(width: 18, height: 18)
                            .background(accent.color, in: Circle())
                    }
                }
            }
        }
        .padding(.horizontal, PulseSpacing.l).padding(.vertical, 12)
    }
}

struct ConversationView: View {
    let threadName: String
    var isCoach: Bool = false

    @State private var input: String = ""
    @State private var messages: [(role: String, text: String, time: String)] = [
        ("them", "I dropped one set off front squats given today's HRV.", "8:42"),
        ("them", "Same volume on bench. Same RPE cap.", "8:42"),
        ("me",   "Got it.", "8:43"),
    ]

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: PulseSpacing.s) {
                    ForEach(messages.indices, id: \.self) { i in
                        bubble(role: messages[i].role, text: messages[i].text)
                    }
                }
                .padding(PulseSpacing.l)
            }
            composer
        }
        .background(PulseColor.bg)
        .navigationTitle(threadName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func bubble(role: String, text: String) -> some View {
        HStack {
            if role == "me" { Spacer(minLength: 40) }
            Text(text)
                .font(PulseFont.bodyLarge.weight(role == "me" ? .medium : .regular))
                .foregroundStyle(role == "me" ? accent.ink : PulseColor.text)
                .padding(.horizontal, 14).padding(.vertical, 10)
                .background(role == "me" ? accent.color : PulseColor.card,
                            in: RoundedRectangle(cornerRadius: 18, style: .continuous))
            if role != "me" { Spacer(minLength: 40) }
        }
    }

    private var composer: some View {
        HStack(spacing: PulseSpacing.m) {
            TextField("Message", text: $input)
                .padding(.horizontal, PulseSpacing.l)
                .frame(height: 44)
                .background(Capsule().strokeBorder(PulseColor.border, lineWidth: 1))
            Button {
                guard !input.isEmpty else { return }
                messages.append(("me", input, "now"))
                input = ""
            } label: {
                Image(systemName: "arrow.up").frame(width: 44, height: 44)
            }
            .buttonStyle(.glassProminent)
            .buttonBorderShape(.circle)
            .tint(accent.color)
            .foregroundStyle(accent.ink)
        }
        .padding(.horizontal, PulseSpacing.l).padding(.vertical, PulseSpacing.s)
        .padding(.bottom, PulseSpacing.xl4)
        .overlay(alignment: .top) { Rectangle().fill(PulseColor.border).frame(height: 1) }
    }
}
