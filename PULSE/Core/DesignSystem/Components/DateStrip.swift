//
//  DateStrip.swift
//  PULSE
//
//  Horizontal week selector. Today is highlighted with a black/accent pill.
//  Visible range is +/- 3 days from the selected date.
//

import SwiftUI

struct DateStrip: View {
    @Binding var selected: Date
    var onSelect: ((Date) -> Void)? = nil

    @Environment(\.pulseAccent) private var accent

    private var window: [Date] {
        (-3...3).compactMap { offset in
            Calendar.current.date(byAdding: .day, value: offset, to: selected)
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            ForEach(window, id: \.self) { date in
                let isSelected = Calendar.current.isDate(date, inSameDayAs: selected)
                let isToday = Calendar.current.isDateInToday(date)
                Button {
                    Haptics.play(.selection)
                    selected = date
                    onSelect?(date)
                } label: {
                    cell(for: date, isSelected: isSelected, isToday: isToday)
                }
                .buttonStyle(.plain)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func cell(for date: Date, isSelected: Bool, isToday: Bool) -> some View {
        let day = Calendar.current.component(.day, from: date)
        let weekday = date.formatted(.dateTime.weekday(.narrow)).uppercased()
        return VStack(spacing: 4) {
            Text(weekday)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .tracking(0.6)
                .foregroundStyle(isSelected ? accent.ink : PulseColor.text3)

            ZStack {
                if isSelected {
                    Capsule(style: .continuous)
                        .fill(isToday ? accent.color : PulseColor.text)
                        .frame(width: 36, height: 28)
                }
                Text("\(day)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(
                        isSelected
                        ? (isToday ? accent.ink : PulseColor.bg)
                        : PulseColor.text
                    )
            }
            .frame(height: 30)
        }
        .padding(.vertical, 6)
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    StatefulPreviewWrapper(Date.now) { date in
        DateStrip(selected: date)
            .padding()
            .background(PulseColor.bg)
            .preferredColorScheme(.dark)
    }
}

/// Helper for previewing views that take a `@Binding`.
struct StatefulPreviewWrapper<Value, Content: View>: View {
    @State private var value: Value
    let content: (Binding<Value>) -> Content

    init(_ initial: Value, @ViewBuilder content: @escaping (Binding<Value>) -> Content) {
        _value = State(initialValue: initial)
        self.content = content
    }

    var body: some View { content($value) }
}
