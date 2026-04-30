//
//  LiveWorkoutView.swift
//  PULSE
//
//  Cinematic live workout. Hero photo background with floating glass timer +
//  set logger. Heart rate sparkline, swipe gestures, rest ring.
//

import SwiftUI

struct LiveWorkoutView: View {

    let workout: Workout
    var onClose: () -> Void = {}
    var onOpenForm: () -> Void = {}
    var onComplete: (WorkoutCompletion) -> Void = { _ in }

    @State private var state: WorkoutState
    @State private var elapsed: Int = 0
    @State private var hr: Int = 138
    @Environment(\.pulseAccent) private var accent

    init(workout: Workout,
         onClose: @escaping () -> Void = {},
         onOpenForm: @escaping () -> Void = {},
         onComplete: @escaping (WorkoutCompletion) -> Void = { _ in }) {
        self.workout = workout
        self.onClose = onClose
        self.onOpenForm = onOpenForm
        self.onComplete = onComplete
        _state = State(initialValue: WorkoutState(workout: workout))
    }

    var body: some View {
        ZStack {
            background

            VStack {
                topBar
                    .padding(.horizontal, PulseSpacing.xl2)
                    .padding(.top, PulseSpacing.s)

                Spacer()

                centerStack

                Spacer()

                bottomCard
                    .padding(.horizontal, PulseSpacing.l)
                    .padding(.bottom, PulseSpacing.xl4)
            }
        }
        .gesture(swipeGestures)
        .onAppear { state.start() }
        .onDisappear { state.end() }
        .preferredColorScheme(.dark)
        .task {
            while !Task.isCancelled {
                try? await Task.sleep(for: .seconds(1))
                elapsed += 1
                hr = max(60, min(178, hr + Int.random(in: -3...4)))
            }
        }
    }

    // MARK: Background

    private var background: some View {
        ZStack {
            PhotoPlaceholder(mood: PhotoMood(rawValue: workout.mood) ?? .iron) {
                Color.clear
            }
            .ignoresSafeArea()

            LinearGradient(
                colors: [.black.opacity(0.4), .black.opacity(0.1), .black.opacity(0.85)],
                startPoint: .top, endPoint: .bottom
            )
            .ignoresSafeArea()
        }
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack {
            Button {
                state.end()
                onClose()
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 14, weight: .semibold))
            }
            .buttonStyle(.glass)
            .controlSize(.small)
            .buttonBorderShape(.circle)

            Spacer()

            HStack(spacing: PulseSpacing.s) {
                AISignature(state: .listening, size: 18)
                Text(state.liftLabel)
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .tracking(0.6)
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .glassEffect(.regular, in: .capsule)

            Spacer()

            Button(action: onOpenForm) {
                Image(systemName: "viewfinder")
                    .font(.system(size: 14, weight: .semibold))
            }
            .buttonStyle(.glass)
            .controlSize(.small)
            .buttonBorderShape(.circle)
        }
    }

    // MARK: Center

    private var centerStack: some View {
        VStack(spacing: PulseSpacing.s) {
            Text(state.currentBlock.exercise.name.uppercased())
                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                .tracking(2)
                .foregroundStyle(.white.opacity(0.8))

            Text(formatTime(elapsed))
                .font(.system(size: 86, weight: .medium, design: .monospaced))
                .tracking(-2)
                .foregroundStyle(.white)

            HStack(spacing: PulseSpacing.l) {
                statChip(icon: "flame.fill",
                         value: "\(elapsed * 6)",
                         unit: "kcal",
                         tint: Color(hex: "#FFB347"))
                statChip(icon: "heart.fill",
                         value: "\(hr)",
                         unit: "bpm",
                         tint: Color(hex: "#FF4D6E"))
            }
        }
        .padding(.bottom, PulseSpacing.xl5)
    }

    private func statChip(icon: String, value: String, unit: String, tint: Color) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(tint)
            VStack(alignment: .leading, spacing: -2) {
                Text(value)
                    .font(.system(size: 18, weight: .medium, design: .monospaced))
                    .foregroundStyle(.white)
                Text(unit)
                    .font(.system(size: 9, design: .monospaced))
                    .tracking(0.5)
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .glassEffect(.regular, in: .capsule)
    }

    // MARK: Bottom card

    private var bottomCard: some View {
        VStack(spacing: PulseSpacing.l) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    MicroLabel(state.setLabel, color: accent.color)
                    Text("\(formatWeight(state.currentSet.targetWeightKg)) kg · \(state.currentSet.targetReps) reps")
                        .font(.system(size: 22, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white)
                }
                Spacer()
                if state.isResting {
                    restRing
                }
            }

            if state.isResting {
                HStack {
                    Text("Rest · \(state.restRemaining)s")
                        .font(.system(size: 14, weight: .semibold, design: .monospaced))
                        .foregroundStyle(.white)
                    Spacer()
                    Button("Skip rest") {
                        state.skipRest()
                    }
                    .buttonStyle(.glass)
                    .controlSize(.small)
                    .buttonBorderShape(.capsule)
                    .foregroundStyle(.white)
                }
            } else {
                HStack(spacing: PulseSpacing.s) {
                    Button {
                        state.skipSet()
                    } label: {
                        Image(systemName: "arrow.left")
                            .frame(width: 50, height: 50)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .foregroundStyle(.white)

                    Button {
                        state.logCurrentSet()
                        if state.isWorkoutComplete {
                            onComplete(MockData.lastCompletion)
                        }
                    } label: {
                        Text("Log set")
                            .font(.system(size: 16, weight: .semibold))
                            .frame(maxWidth: .infinity, minHeight: 50)
                    }
                    .buttonStyle(.glassProminent)
                    .buttonBorderShape(.capsule)
                    .tint(accent.color)
                    .foregroundStyle(accent.ink)

                    Button(action: onOpenForm) {
                        Image(systemName: "viewfinder")
                            .frame(width: 50, height: 50)
                    }
                    .buttonStyle(.glass)
                    .buttonBorderShape(.circle)
                    .foregroundStyle(.white)
                }
            }
        }
        .padding(PulseSpacing.l)
        .glassEffect(.regular, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
    }

    private var restRing: some View {
        ZStack {
            Circle()
                .stroke(.white.opacity(0.2), lineWidth: 3)
                .frame(width: 52, height: 52)
            Circle()
                .trim(from: 0, to: max(0.01, Double(state.restRemaining) / Double(state.currentSet.restSeconds)))
                .stroke(accent.color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .frame(width: 52, height: 52)
            Text("\(state.restRemaining)")
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundStyle(.white)
        }
    }

    // MARK: Gestures

    private var swipeGestures: some Gesture {
        DragGesture(minimumDistance: 30, coordinateSpace: .global)
            .onEnded { g in
                let dx = g.translation.width
                let dy = g.translation.height
                let absX = abs(dx), absY = abs(dy)
                if absY > absX, dy < 0 {
                    state.logCurrentSet()
                } else if absX > absY, dx > 0 {
                    onOpenForm()
                } else if absX > absY, dx < 0 {
                    state.skipSet()
                }
            }
    }

    // MARK: Format

    private func formatWeight(_ kg: Double) -> String {
        kg.truncatingRemainder(dividingBy: 1) == 0
            ? String(format: "%.0f", kg)
            : String(format: "%.1f", kg)
    }

    private func formatTime(_ s: Int) -> String {
        String(format: "%02d:%02d", s / 60, s % 60)
    }
}

#Preview {
    LiveWorkoutView(workout: MockData.todaysWorkout)
        .preferredColorScheme(.dark)
}
