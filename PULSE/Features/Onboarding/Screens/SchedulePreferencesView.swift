//
//  SchedulePreferencesView.swift
//  PULSE
//
//  How many days a week + which days. Stepper + day-toggles.
//

import SwiftUI

struct SchedulePreferencesView: View {

    var onContinue: () -> Void
    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent
    @State private var selectedDays: Set<Int> = [1, 2, 4, 5] // Mon Tue Thu Fri

    private let weekdayShort = ["S", "M", "T", "W", "T", "F", "S"]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                    header
                    daysPicker
                    weekdayPicker
                }
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.top, PulseSpacing.xl3)
            }
            footer
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.bottom, PulseSpacing.xl4)
        }
        .background(PulseColor.bg)
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            MicroLabel("Step · Schedule")
            Text("How often\ncan you train?")
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
                .lineSpacing(2)
        }
    }

    private var daysPicker: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack {
                Text("Days per week")
                    .font(PulseFont.bodyLarge)
                    .foregroundStyle(PulseColor.text)
                Spacer()
                Text("\(user.trainingDaysPerWeek)")
                    .font(.system(size: 28, weight: .medium, design: .monospaced))
                    .foregroundStyle(accent.color)
            }
            Slider(value: Binding(
                get: { Double(user.trainingDaysPerWeek) },
                set: { user.trainingDaysPerWeek = Int($0) }
            ), in: 1...7, step: 1)
            .tint(accent.color)

            HStack {
                Text("1")
                Spacer()
                Text("4 recommended").foregroundStyle(accent.color)
                Spacer()
                Text("7")
            }
            .font(.system(size: 10, design: .monospaced))
            .foregroundStyle(PulseColor.text3)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var weekdayPicker: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Preferred days")
            HStack(spacing: 6) {
                ForEach(0..<7, id: \.self) { i in
                    let active = selectedDays.contains(i)
                    Button {
                        Haptics.play(.selection)
                        if active { selectedDays.remove(i) } else { selectedDays.insert(i) }
                    } label: {
                        Text(weekdayShort[i])
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .foregroundStyle(active ? accent.ink : PulseColor.text)
                    }
                    .background(
                        Capsule()
                            .fill(active ? accent.color : PulseColor.card)
                    )
                    .overlay(
                        Capsule()
                            .strokeBorder(active ? Color.clear : PulseColor.border, lineWidth: 1)
                    )
                }
            }
        }
    }

    private var footer: some View {
        PrimaryButton(title: "Continue", action: onContinue)
    }
}
