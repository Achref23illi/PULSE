//
//  MockData.swift
//  PULSE
//
//  Hard-coded fixtures used by Phase 4–9 until real persistence + AI
//  generation land. Numbers and copy match the design source as closely as
//  possible so we can spot regressions visually.
//

import Foundation

enum MockData {

    static let exercises: [Exercise] = [
        Exercise(name: "Bench press",     primaryMuscle: .chest,       pattern: .push, mood: "bench"),
        Exercise(name: "Front squat",     primaryMuscle: .quads,       pattern: .legs, mood: "iron"),
        Exercise(name: "Romanian DL",     primaryMuscle: .posterior,   pattern: .pull, mood: "plate"),
        Exercise(name: "Pull-up",         primaryMuscle: .back,        pattern: .pull, mood: "iron"),
        Exercise(name: "Overhead press",  primaryMuscle: .shoulders,   pattern: .push, mood: "bench"),
        Exercise(name: "Walking lunge",   primaryMuscle: .quads,       pattern: .legs, mood: "stride"),
        Exercise(name: "Incline DB",      primaryMuscle: .chest,       pattern: .push, mood: "bench"),
        Exercise(name: "Triceps extension", primaryMuscle: .chest,     pattern: .push, mood: "iron"),
        Exercise(name: "Rear delt fly",   primaryMuscle: .shoulders,   pattern: .push, mood: "iron"),
        Exercise(name: "Plank",           primaryMuscle: .core,        pattern: .core, mood: "recover"),
    ]

    static let todaysWorkout: Workout = {
        let bench = exercises[0]
        let ohp = exercises[4]
        let inclineDB = exercises[6]
        let triceps = exercises[7]
        let rear = exercises[8]
        let plank = exercises[9]

        let benchSets = (0..<4).map { _ in
            WorkoutSet(targetWeightKg: 82.5, targetReps: 8, targetRPE: 7, restSeconds: 90)
        }
        let ohpSets = (0..<3).map { _ in
            WorkoutSet(targetWeightKg: 50, targetReps: 8, targetRPE: 7, restSeconds: 75)
        }
        let inclineSets = (0..<3).map { _ in
            WorkoutSet(targetWeightKg: 30, targetReps: 10, targetRPE: 7, restSeconds: 75)
        }
        let tricepsSets = (0..<3).map { _ in
            WorkoutSet(targetWeightKg: 18, targetReps: 12, targetRPE: 8, restSeconds: 60)
        }
        let rearSets = (0..<3).map { _ in
            WorkoutSet(targetWeightKg: 8, targetReps: 15, targetRPE: 8, restSeconds: 60)
        }
        let plankSets = (0..<2).map { _ in
            WorkoutSet(targetWeightKg: 0, targetReps: 60, targetRPE: 7, restSeconds: 45)
        }

        return Workout(
            title: "Upper · Push",
            subtitle: "52 MIN · RPE 6 · 7 LIFTS",
            coachNote: "Light upper body. Your sleep score dropped 18% last night — keeping load conservative and dropping volume by two sets.",
            estimatedMinutes: 52,
            rpeTarget: 6,
            mood: "bench",
            blocks: [
                WorkoutBlock(exercise: bench, sets: benchSets),
                WorkoutBlock(exercise: ohp, sets: ohpSets),
                WorkoutBlock(exercise: inclineDB, sets: inclineSets),
                WorkoutBlock(exercise: triceps, sets: tricepsSets),
                WorkoutBlock(exercise: rear, sets: rearSets),
                WorkoutBlock(exercise: plank, sets: plankSets),
            ]
        )
    }()

    static let recentPRs: [PersonalRecord] = [
        .init(exerciseName: "Back squat", value: "152.5", unit: "kg", date: pastDate(days: 2)),
        .init(exerciseName: "Pull-ups",   value: "12",    unit: "reps", date: pastDate(days: 4)),
        .init(exerciseName: "5K",         value: "21:08", unit: "",   date: pastDate(days: 8)),
    ]

    static let readiness = ReadinessSnapshot(
        recovery: 62,
        recoveryDeltaFromAvg: -18,
        readiness: 78,
        hrvMs: 64,
        restingHRBpm: 52
    )

    static let weeklyVolumeKg: [Int] = [4200, 6100, 0, 5400, 7200, 0, 8100]

    static let weeklyMetrics: [(String, String, String)] = [
        ("SETS", "64", "↑ 8 vs avg"),
        ("TRAIN TIME", "4:18", "hours"),
        ("AVG RPE", "7.2", "↓ 0.4"),
        ("PRS HIT", "2", "this week"),
    ]

    static let editorsNote = """
    A patient week. Volume climbed without RPE following — that's adaptation, not strain. Sleep is the variable holding you back. Two PRs landed inside windows where readiness was above 75. Keep that pattern.
    """

    static let coachConversation: [(role: String, text: String)] = [
        ("ai",   "Morning. You're cleared but capped — let's keep load conservative today."),
        ("user", "Can I deadlift today?"),
        ("ai",   "Skip it. HRV's down 14ms vs your 30-day baseline and your last heavy pull was 48 hours ago. Posterior chain is still fatigued."),
        ("ai",   "Better trade: trap-bar pulls at 70% for triples. Same pattern, half the spinal load. I'll swap it in."),
        ("user", "Do it."),
    ]

    static func pastDate(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .now
    }
}
