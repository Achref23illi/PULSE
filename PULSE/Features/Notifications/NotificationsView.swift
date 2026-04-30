//
//  NotificationsView.swift
//  PULSE
//
//  Inbox. Filters at the top, items grouped by recency, swipe-to-mark-read.
//

import SwiftUI

struct NotificationsView: View {

    @Environment(\.pulseAccent) private var accent
    @State private var filter: Filter = .all
    @State private var items: [PulseNotification] = MockData.notifications

    enum Filter: String, CaseIterable, Identifiable {
        case all, coach, prs, friends
        var id: String { rawValue }
        var label: String {
            switch self {
            case .all: return "ALL"
            case .coach: return "COACH"
            case .prs: return "PRS"
            case .friends: return "FRIENDS"
            }
        }
    }

    private var filtered: [PulseNotification] {
        switch filter {
        case .all:     return items
        case .coach:   return items.filter { $0.kind == .coach }
        case .prs:     return items.filter { $0.kind == .pr }
        case .friends: return items.filter { $0.kind == .friend }
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.l) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(Filter.allCases) { f in
                            filterPill(f)
                        }
                    }
                    .padding(.horizontal, PulseSpacing.xl2)
                }

                VStack(spacing: PulseSpacing.s) {
                    ForEach(filtered) { item in
                        NotificationRow(item: item)
                    }
                }
                .padding(.horizontal, PulseSpacing.xl2)
            }
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Inbox")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    items = items.map { var n = $0; n.isRead = true; return n }
                } label: {
                    Image(systemName: "checkmark.circle")
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.glass)
                .controlSize(.small)
                .buttonBorderShape(.circle)
            }
        }
    }

    @ViewBuilder
    private func filterPill(_ f: Filter) -> some View {
        if filter == f {
            Button { } label: {
                Text(f.label)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
            }
            .buttonStyle(.glassProminent)
            .controlSize(.small)
            .buttonBorderShape(.capsule)
            .tint(accent.color)
            .foregroundStyle(accent.ink)
        } else {
            Button {
                Haptics.play(.selection)
                filter = f
            } label: {
                Text(f.label)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(0.5)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
            }
            .buttonStyle(.glass)
            .controlSize(.small)
            .buttonBorderShape(.capsule)
            .foregroundStyle(PulseColor.text2)
        }
    }
}

struct NotificationRow: View {
    let item: PulseNotification

    @Environment(\.pulseAccent) private var accent

    private var iconColor: Color {
        switch item.kind {
        case .coach:  return accent.color
        case .pr:     return Color(hex: "#FFB347")
        case .friend: return Color(hex: "#7AF0FF")
        case .system: return PulseColor.text3
        }
    }

    private var iconName: String {
        switch item.kind {
        case .coach:  return "circle.dotted"
        case .pr:     return "trophy.fill"
        case .friend: return "person.2.fill"
        case .system: return "gear"
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: PulseSpacing.l) {
            ZStack {
                Circle().fill(iconColor.opacity(0.18))
                Image(systemName: iconName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(iconColor)
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(item.title)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(PulseColor.text)
                    Spacer()
                    Text(relative(item.timestamp))
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
                Text(item.body)
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(PulseColor.text2)
                    .lineSpacing(2)
            }

            if !item.isRead {
                Circle()
                    .fill(accent.color)
                    .frame(width: 6, height: 6)
                    .padding(.top, 8)
            }
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private func relative(_ d: Date) -> String {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .abbreviated
        return f.localizedString(for: d, relativeTo: .now)
    }
}

#Preview {
    NavigationStack { NotificationsView() }
        .preferredColorScheme(.dark)
}
