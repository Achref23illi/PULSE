//
//  ProgramsView.swift
//  PULSE
//
//  Browse 4-week training programs. Each program is a hero card with a
//  weekly cadence breakdown.
//

import SwiftUI

struct ProgramsView: View {

    @Environment(\.pulseAccent) private var accent

    private struct Program: Identifiable {
        let id = UUID()
        let title: String
        let subtitle: String
        let weeks: Int
        let sessionsPerWeek: Int
        let image: AppImage
        let badge: BadgePill.Tone
        let badgeLabel: String
    }

    private let programs: [Program] = [
        .init(title: "5/3/1 · Strength", subtitle: "Periodised barbell work · big lifts only.", weeks: 4, sessionsPerWeek: 4, image: .program531, badge: .strength, badgeLabel: "STRENGTH"),
        .init(title: "Hybrid Athlete", subtitle: "Lift + run, dialed by your readiness.", weeks: 8, sessionsPerWeek: 5, image: .programHybrid, badge: .cardio, badgeLabel: "HYBRID"),
        .init(title: "Hypertrophy Block", subtitle: "Upper / lower split, RPE-driven volume.", weeks: 6, sessionsPerWeek: 4, image: .programHypertrophy, badge: .muscle, badgeLabel: "MUSCLE"),
        .init(title: "Recover & Rebuild", subtitle: "Light load, mobility, sleep ladder.", weeks: 2, sessionsPerWeek: 3, image: .programRecovery, badge: .recovery, badgeLabel: "RECOVERY"),
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.l) {
                ForEach(programs) { program in
                    programCard(program: program)
                }
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Programs")
        .navigationBarTitleDisplayMode(.large)
    }

    private func programCard(program: Program) -> some View {
        Button { } label: {
            ZStack(alignment: .bottomLeading) {
                CatalogImage(program.image)
                LinearGradient(
                    colors: [.black.opacity(0), .black.opacity(0.7)],
                    startPoint: .top, endPoint: .bottom
                )

                VStack(alignment: .leading, spacing: PulseSpacing.s) {
                    HStack {
                        BadgePill(label: program.badgeLabel, tone: program.badge)
                        Spacer()
                        HStack(spacing: 4) {
                            Image(systemName: "calendar")
                                .font(.system(size: 9))
                            Text("\(program.weeks)w · \(program.sessionsPerWeek)/wk")
                                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                .tracking(0.4)
                        }
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .glassEffect(.regular, in: .capsule)
                    }
                    Spacer()
                    Text(program.title)
                        .font(.system(size: 24, weight: .semibold))
                        .tracking(-0.4)
                        .foregroundStyle(.white)
                    Text(program.subtitle)
                        .font(PulseFont.bodySmall)
                        .foregroundStyle(.white.opacity(0.8))
                        .lineLimit(2)
                }
                .padding(PulseSpacing.l)
            }
            .frame(height: 220)
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        }
        .buttonStyle(PressableButtonStyle())
    }
}

#Preview {
    NavigationStack { ProgramsView() }
        .preferredColorScheme(.dark)
}
