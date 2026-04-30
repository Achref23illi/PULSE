//
//  WorkoutState.swift
//  PULSE
//
//  Drives the live workout. Tracks current block + set, rest timer, and the
//  ActivityKit Live Activity. UI reads `currentSet` / `restRemaining` and the
//  view dispatches `logCurrentSet()` / `skip()` / etc.
//

import Foundation
import ActivityKit

@Observable
@MainActor
final class WorkoutState {

    // MARK: Plan

    var workout: Workout
    var blockIndex: Int = 0
    var setIndex: Int = 0

    // MARK: Rest timer

    var isResting: Bool = false
    /// Seconds remaining in the current rest. 0 when not resting.
    var restRemaining: Int = 0
    private var restTimerTask: Task<Void, Never>?

    // MARK: Live Activity handle

    private var activity: Activity<PulseWorkoutAttributes>?
    private var lastWarnedAtFiveSeconds = false

    init(workout: Workout) {
        self.workout = workout
    }

    // MARK: Derived

    var currentBlock: WorkoutBlock { workout.blocks[blockIndex] }
    var currentSet: WorkoutSet { currentBlock.sets[setIndex] }
    var totalSetsInBlock: Int { currentBlock.sets.count }

    var liftLabel: String { "LIFT \(blockIndex + 1) / \(workout.blocks.count)" }
    var setLabel: String { "SET \(setIndex + 1) / \(totalSetsInBlock)" }

    var isWorkoutComplete: Bool {
        blockIndex >= workout.blocks.count
    }

    // MARK: Lifecycle

    func start() {
        startLiveActivity()
    }

    func end() {
        restTimerTask?.cancel()
        Task { await endLiveActivity() }
    }

    // MARK: Set actions

    func logCurrentSet(reps: Int? = nil, rpe: Double? = nil) {
        var current = currentSet
        current.actualReps = reps ?? current.targetReps
        current.actualRPE = rpe ?? current.targetRPE
        current.actualWeightKg = current.targetWeightKg
        current.loggedAt = .now
        workout.blocks[blockIndex].sets[setIndex] = current

        Haptics.play(.logSet)
        beginRest(seconds: current.restSeconds)
        advance()
    }

    func skipSet() {
        Haptics.play(.selection)
        advance()
    }

    private func advance() {
        if setIndex + 1 < totalSetsInBlock {
            setIndex += 1
        } else if blockIndex + 1 < workout.blocks.count {
            blockIndex += 1
            setIndex = 0
        } else {
            blockIndex = workout.blocks.count
            setIndex = 0
        }
        Task { await updateLiveActivity() }
    }

    // MARK: Rest

    private func beginRest(seconds: Int) {
        restRemaining = seconds
        isResting = true
        lastWarnedAtFiveSeconds = false
        restTimerTask?.cancel()
        restTimerTask = Task { [weak self] in
            await self?.runRest()
        }
    }

    private func runRest() async {
        while !Task.isCancelled, restRemaining > 0 {
            try? await Task.sleep(for: .seconds(1))
            restRemaining = max(0, restRemaining - 1)
            await updateLiveActivity()
            if restRemaining == 5, !lastWarnedAtFiveSeconds {
                lastWarnedAtFiveSeconds = true
                Haptics.play(.timerEnding)
            }
        }
        isResting = false
    }

    func skipRest() {
        restTimerTask?.cancel()
        restRemaining = 0
        isResting = false
        Task { await updateLiveActivity() }
    }

    // MARK: Live Activity

    private func startLiveActivity() {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attrs = PulseWorkoutAttributes(workoutTitle: workout.title)
        let initial = currentContent()
        do {
            activity = try Activity.request(
                attributes: attrs,
                content: .init(state: initial, staleDate: nil)
            )
        } catch {
            // Live Activities are non-critical; swallow + continue.
        }
    }

    private func currentContent() -> PulseWorkoutAttributes.ContentState {
        PulseWorkoutAttributes.ContentState(
            exerciseName: isWorkoutComplete ? "Done" : currentBlock.exercise.name,
            setIndex: setIndex,
            totalSets: totalSetsInBlock,
            isResting: isResting,
            restRemaining: restRemaining,
            targetWeightKg: isWorkoutComplete ? 0 : currentSet.targetWeightKg,
            targetReps: isWorkoutComplete ? 0 : currentSet.targetReps
        )
    }

    private func updateLiveActivity() async {
        guard let activity else { return }
        await activity.update(.init(state: currentContent(), staleDate: nil))
    }

    private func endLiveActivity() async {
        guard let activity else { return }
        await activity.end(nil, dismissalPolicy: .immediate)
    }
}
