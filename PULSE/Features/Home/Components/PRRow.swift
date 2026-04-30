//
//  PRRow.swift
//  PULSE
//
//  Single line in the recent-PRs list. Name on the left, value/unit/date
//  on the right with monospaced numerics.
//

import SwiftUI

struct PRRow: View {
    let pr: PersonalRecord

    var body: some View {
        HStack(alignment: .lastTextBaseline) {
            Text(pr.exerciseName)
                .font(PulseFont.bodyLarge)
                .foregroundStyle(PulseColor.text)
            Spacer()
            HStack(alignment: .lastTextBaseline, spacing: PulseSpacing.xs) {
                MonoNumber(pr.value, size: 18, weight: .medium)
                if !pr.unit.isEmpty {
                    MonoNumber(pr.unit, size: 11, color: PulseColor.text3)
                }
                MonoNumber(formattedDate, size: 10, color: PulseColor.text3)
                    .padding(.leading, PulseSpacing.s)
            }
        }
        .padding(.vertical, 14)
    }

    private var formattedDate: String {
        let f = DateFormatter()
        f.dateFormat = "MMM d"
        return f.string(from: pr.date).uppercased()
    }
}

#Preview {
    VStack(spacing: 0) {
        ForEach(MockData.recentPRs) { PRRow(pr: $0) }
    }
    .padding(PulseSpacing.xl2)
    .background(PulseColor.bg)
    .preferredColorScheme(.dark)
}
