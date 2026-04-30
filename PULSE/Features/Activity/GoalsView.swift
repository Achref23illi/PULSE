//
//  GoalsView.swift
//  PULSE
//
//  Full list of goals with animated progress rings.
//

import SwiftUI

struct GoalsView: View {
    private var goals: [Goal] { MockData.goals }

    var body: some View {
        ScrollView {
            VStack(spacing: PulseSpacing.s) {
                ForEach(goals) { goal in
                    GoalRow(goal: goal)
                }
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Goals")
        .navigationBarTitleDisplayMode(.large)
    }
}

#Preview {
    NavigationStack { GoalsView() }
        .preferredColorScheme(.dark)
}
