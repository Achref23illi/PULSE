//
//  EquipmentSetupView.swift
//  PULSE
//
//  Multi-select equipment grid. Drives exercise filtering for plans.
//

import SwiftUI

struct EquipmentSetupView: View {

    var onContinue: () -> Void
    @Environment(User.self) private var user
    @Environment(\.pulseAccent) private var accent

    private let options: [(name: String, icon: String)] = [
        ("Barbell", "scalemass.fill"),
        ("Dumbbells", "dumbbell.fill"),
        ("Pull-up bar", "figure.pull.up"),
        ("Cable stack", "rectangle.split.3x1.fill"),
        ("Kettlebells", "circle.grid.cross.fill"),
        ("Sled", "rectangle.fill"),
        ("Bench", "rectangle.compress.vertical"),
        ("Squat rack", "rectangle.portrait.fill"),
        ("Treadmill", "figure.run"),
        ("Bike / Erg", "figure.indoor.cycle"),
        ("Bands", "scribble.variable"),
        ("Rings", "circle.dotted"),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                    header
                    grid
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
            MicroLabel("Step · Equipment")
            Text("What's in\nyour gym?")
                .font(.system(size: 32, weight: .semibold))
                .tracking(-0.6)
                .foregroundStyle(PulseColor.text)
                .lineSpacing(2)
            Text("Tap everything you have access to. The coach won't program around what you don't.")
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text2)
                .lineSpacing(2)
        }
    }

    private var grid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
            ForEach(options, id: \.name) { opt in
                tile(name: opt.name, icon: opt.icon)
            }
        }
    }

    private func tile(name: String, icon: String) -> some View {
        let active = user.equipment.contains(name)
        return Button {
            Haptics.play(.selection)
            if active { user.equipment.remove(name) } else { user.equipment.insert(name) }
        } label: {
            VStack(spacing: PulseSpacing.s) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(active ? accent.ink : PulseColor.text2)
                Text(name)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(active ? accent.ink : PulseColor.text)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, PulseSpacing.l)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(active ? accent.color : PulseColor.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .strokeBorder(active ? accent.color : PulseColor.border, lineWidth: 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var footer: some View {
        VStack(spacing: PulseSpacing.s) {
            HStack {
                Text("\(user.equipment.count) selected")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
                Spacer()
            }
            PrimaryButton(title: "Continue", action: onContinue)
        }
    }
}
