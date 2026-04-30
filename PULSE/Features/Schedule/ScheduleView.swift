//
//  ScheduleView.swift
//  PULSE
//
//  Next 7 days. Today highlighted. Tappable rows reveal a quick description.
//

import SwiftUI

struct ScheduleView: View {

    @State private var selected: Date = .now
    @Environment(\.pulseAccent) private var accent
    private var schedule: [(date: Date, title: String?, subtitle: String?)] { MockData.weekSchedule }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl2) {
                DateStrip(selected: $selected)
                    .padding(.horizontal, PulseSpacing.xl2)

                VStack(spacing: PulseSpacing.m) {
                    ForEach(schedule.indices, id: \.self) { idx in
                        let item = schedule[idx]
                        scheduleRow(date: item.date, title: item.title, subtitle: item.subtitle)
                    }
                }
                .padding(.horizontal, PulseSpacing.xl2)
            }
            .padding(.top, PulseSpacing.m)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Schedule")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func scheduleRow(date: Date, title: String?, subtitle: String?) -> some View {
        let isToday = Calendar.current.isDateInToday(date)
        let day = date.formatted(.dateTime.weekday(.wide))
        let dateLabel = date.formatted(.dateTime.month(.abbreviated).day())

        return HStack(spacing: PulseSpacing.l) {
            VStack(alignment: .leading, spacing: 2) {
                Text(day.uppercased())
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .tracking(0.6)
                    .foregroundStyle(isToday ? accent.color : PulseColor.text3)
                Text(dateLabel)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .foregroundStyle(PulseColor.text)
            }
            .frame(width: 56, alignment: .leading)

            Rectangle()
                .fill(isToday ? accent.color : PulseColor.border)
                .frame(width: 2)
                .frame(maxHeight: .infinity)

            VStack(alignment: .leading, spacing: 4) {
                if let title {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(PulseColor.text)
                    if let subtitle {
                        Text(subtitle)
                            .font(.system(size: 11, design: .monospaced))
                            .foregroundStyle(PulseColor.text2)
                    }
                } else {
                    Text("Rest day")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundStyle(PulseColor.text2)
                    Text("Adaptation > stimulus")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
            }
            Spacer()
            if title != nil {
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(PulseColor.text3)
            }
        }
        .padding(PulseSpacing.l)
        .frame(minHeight: 76)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(PulseColor.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .strokeBorder(isToday ? accent.color.opacity(0.6) : Color.clear, lineWidth: 1)
        )
    }
}

#Preview {
    NavigationStack { ScheduleView() }
        .preferredColorScheme(.dark)
}
