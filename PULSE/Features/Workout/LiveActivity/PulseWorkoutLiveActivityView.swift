//
//  PulseWorkoutLiveActivityView.swift
//  PULSE
//
//  Lock screen + Dynamic Island content for the Live Activity. Lives in the
//  Widget Extension target — once the extension is created, drag this file in.
//
//  Until the widget extension target exists, this file compiles as part of
//  the main app (it imports WidgetKit, which is available app-side too).
//

import ActivityKit
import SwiftUI
import WidgetKit

struct PulseWorkoutLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: PulseWorkoutAttributes.self) { context in
            // Lock-screen / banner UI
            LockScreenView(state: context.state, title: context.attributes.workoutTitle)
                .activityBackgroundTint(Color.black)
                .activitySystemActionForegroundColor(.white)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("NOW · \(context.state.exerciseName.uppercased())")
                            .font(.system(size: 9, weight: .semibold))
                            .tracking(0.7)
                            .foregroundStyle(PulseAccent.volt.color)
                        Text("\(formatWeight(context.state.targetWeightKg)) ")
                            .font(.system(size: 26, weight: .medium, design: .monospaced))
                            .foregroundStyle(.white)
                        + Text("kg · \(context.state.targetReps)")
                            .font(.system(size: 14, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.6))
                    }
                }
                DynamicIslandExpandedRegion(.trailing) {
                    AISignature(state: context.state.isResting ? .analyzing : .listening, size: 32)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    HStack {
                        Text("Up next · \(context.state.exerciseName)")
                            .font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.7))
                        Spacer()
                        Text(context.state.isResting ? formatRest(context.state.restRemaining) : "Set \(context.state.setLabel)")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(.white.opacity(0.7))
                    }
                }
            } compactLeading: {
                AISignature(state: .idle, size: 18)
            } compactTrailing: {
                Text(context.state.isResting ? formatRest(context.state.restRemaining) : context.state.setLabel)
                    .font(.system(size: 13, weight: .medium, design: .monospaced))
                    .foregroundStyle(PulseAccent.volt.color)
            } minimal: {
                AISignature(state: .idle, size: 16)
            }
            .keylineTint(PulseAccent.volt.color)
        }
    }
}

private struct LockScreenView: View {
    let state: PulseWorkoutAttributes.ContentState
    let title: String

    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            VStack(alignment: .leading, spacing: 4) {
                Text(title.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .tracking(0.8)
                    .foregroundStyle(PulseAccent.volt.color)
                Text("\(state.exerciseName) · Set \(state.setLabel)")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white)
                Text(state.isResting
                     ? "Rest · \(state.restRemaining)s"
                     : "\(formatWeight(state.targetWeightKg)) kg · \(state.targetReps) reps")
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.7))
                Link(destination: URL(string: "pulse://coach")!) {
                    Text("Talk to coach →")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(PulseAccent.volt.color)
                }
                .padding(.top, 4)
            }
            Spacer()
            AISignature(state: state.isResting ? .analyzing : .listening, size: 44)
        }
        .padding(16)
    }
}

private func formatWeight(_ kg: Double) -> String {
    kg.truncatingRemainder(dividingBy: 1) == 0
        ? String(format: "%.0f", kg)
        : String(format: "%.1f", kg)
}

private func formatRest(_ s: Int) -> String {
    "\(s)s"
}
