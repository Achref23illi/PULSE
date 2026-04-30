//
//  GoalSelectionView.swift
//  PULSE
//
//  Screen 2 — pick training goal. 3 photo cards stacked vertically, accent
//  outline when selected. Continue button locked at 40% opacity until pick.
//

import SwiftUI

struct GoalSelectionView: View {

    @Environment(OnboardingState.self) private var state
    @State private var pick: TrainingGoal? = nil

    var body: some View {
        ZStack {
            PulseColor.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 0) {
                header
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.top, PulseSpacing.s)
                    .padding(.bottom, PulseSpacing.l)

                cards
                    .padding(.horizontal, PulseSpacing.l)

                Spacer()

                PrimaryButton(title: "Continue") {
                    if let pick {
                        state.draft.goal = pick
                        state.advance(from: .goal)
                    }
                }
                .opacity(pick == nil ? 0.4 : 1)
                .disabled(pick == nil)
                .padding(.horizontal, PulseSpacing.xl2)
                .padding(.bottom, PulseSpacing.xl4)
            }
            .padding(.top, PulseSpacing.xl4)
        }
        .navigationBarBackButtonHidden()
        .toolbar { toolbarBack }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.sm) {
            MicroLabel("Step 1 / 3")
            Text("What are you\ntraining for?")
                .font(PulseFont.title1)
                .tracking(PulseTracking.display(forSize: 30))
                .foregroundStyle(PulseColor.text)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private var cards: some View {
        VStack(spacing: PulseSpacing.sm) {
            ForEach(TrainingGoal.allCases) { goal in
                GoalCard(
                    goal: goal,
                    isActive: pick == goal,
                    onTap: {
                        withAnimation(PulseMotion.standard) { pick = goal }
                    }
                )
            }
        }
    }

    @ToolbarContentBuilder
    private var toolbarBack: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                state.path.removeLast()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundStyle(PulseColor.text2)
            }
        }
    }
}

private struct GoalCard: View {
    let goal: TrainingGoal
    let isActive: Bool
    let onTap: () -> Void

    @Environment(\.pulseAccent) private var accent

    private var image: AppImage {
        switch goal {
        case .strength:  return .onboardStrength
        case .endurance: return .onboardEndurance
        case .recovery:  return .onboardRecovery
        }
    }

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: PulseSpacing.xxs) {
                Spacer(minLength: 0)
                MicroLabel(
                    String(format: "0%d", goal.stepNumber),
                    color: isActive ? accent.color : Color.white.opacity(0.85)
                )
                Text(goal.title)
                    .font(PulseFont.title2)
                    .tracking(PulseTracking.display(forSize: 28))
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.7), radius: 6, y: 1)
                Text(goal.subtitle)
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(.white.opacity(0.9))
                    .shadow(color: .black.opacity(0.7), radius: 4, y: 1)
            }
            .padding(PulseSpacing.xl)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 170)
            .background(
                ZStack {
                    CatalogImage(image)
                    LinearGradient(
                        stops: [
                            .init(color: .black.opacity(0.05), location: 0.0),
                            .init(color: .black.opacity(0.45), location: 0.55),
                            .init(color: .black.opacity(0.9),  location: 1.0),
                        ],
                        startPoint: .top, endPoint: .bottom
                    )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: PulseRadius.card, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: PulseRadius.card, style: .continuous)
                    .strokeBorder(isActive ? accent.color : Color.white.opacity(0.06), lineWidth: isActive ? 2 : 1)
            )
        }
        .buttonStyle(PressableButtonStyle())
        .accessibilityLabel("\(goal.title), \(goal.subtitle)")
        .accessibilityAddTraits(isActive ? [.isButton, .isSelected] : .isButton)
    }
}

#Preview {
    OnboardingFlowView { _ in }
}
