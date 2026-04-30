//
//  MockData+Activity.swift
//  PULSE
//
//  Mock fixtures for the elevated screens — activity dashboard, schedule,
//  friends, notifications, coach insights, workout completion, achievements.
//

import Foundation

extension MockData {

    // MARK: Activity

    static let todayActivity = ActivitySnapshot(
        date: .now,
        heartRateBpm: 123,
        heartRateSeries: [62, 64, 78, 92, 142, 158, 144, 132, 118, 96, 88, 72, 78, 82],
        steps: 9842,
        calories: 1230,
        caloriesGoal: 2400,
        waterLiters: 1.8,
        waterGoal: 3.0,
        sleepHours: 6.4,
        sleepGoal: 8,
        activeMinutes: 47,
        activeMinutesGoal: 60
    )

    static let weeklyCalories: [DailyCaloriesEntry] = [
        .init(weekday: "Mon", calories: 1880, isToday: false),
        .init(weekday: "Tue", calories: 2120, isToday: false),
        .init(weekday: "Wed", calories: 1640, isToday: false),
        .init(weekday: "Thu", calories: 2280, isToday: false),
        .init(weekday: "Fri", calories: 1980, isToday: true),
        .init(weekday: "Sat", calories: 1240, isToday: false),
        .init(weekday: "Sun", calories: 1560, isToday: false),
    ]

    static let monthlyCalories: [DailyCaloriesEntry] = [
        .init(weekday: "W1", calories: 12_400, isToday: false),
        .init(weekday: "W2", calories: 13_960, isToday: false),
        .init(weekday: "W3", calories: 11_240, isToday: false),
        .init(weekday: "W4", calories: 14_180, isToday: true),
    ]

    static let yearlyCalories: [DailyCaloriesEntry] = [
        .init(weekday: "Jan", calories: 48_200, isToday: false),
        .init(weekday: "Feb", calories: 44_810, isToday: false),
        .init(weekday: "Mar", calories: 52_340, isToday: false),
        .init(weekday: "Apr", calories: 50_120, isToday: true),
        .init(weekday: "May", calories: 0, isToday: false),
        .init(weekday: "Jun", calories: 0, isToday: false),
        .init(weekday: "Jul", calories: 0, isToday: false),
        .init(weekday: "Aug", calories: 0, isToday: false),
        .init(weekday: "Sep", calories: 0, isToday: false),
        .init(weekday: "Oct", calories: 0, isToday: false),
        .init(weekday: "Nov", calories: 0, isToday: false),
        .init(weekday: "Dec", calories: 0, isToday: false),
    ]

    // MARK: Goals

    static let goals: [Goal] = [
        Goal(title: "Calories burned",
             detail: "Daily target",
             cadence: .daily,
             progress: 0.51,
             current: "1,230",
             target: "2,400",
             icon: "flame.fill"),
        Goal(title: "Steps",
             detail: "Daily target",
             cadence: .daily,
             progress: 0.79,
             current: "9,842",
             target: "12,500",
             icon: "shoeprints.fill"),
        Goal(title: "Water",
             detail: "Daily target",
             cadence: .daily,
             progress: 0.6,
             current: "1.8 L",
             target: "3.0 L",
             icon: "drop.fill"),
        Goal(title: "Active minutes",
             detail: "Daily target",
             cadence: .daily,
             progress: 0.78,
             current: "47",
             target: "60",
             icon: "figure.run"),
        Goal(title: "Weekly volume",
             detail: "This week",
             cadence: .weekly,
             progress: 0.84,
             current: "31.0t",
             target: "37.0t",
             icon: "scalemass.fill"),
    ]

    // MARK: Achievements

    static let achievements: [Achievement] = [
        .init(title: "47-day streak",
              detail: "Logged sessions every day",
              date: .now,
              icon: "flame.fill",
              rarity: .legendary),
        .init(title: "First 150kg squat",
              detail: "Back squat · 152.5 kg · Apr 28",
              date: pastDate(days: 2),
              icon: "scalemass.fill",
              rarity: .rare),
        .init(title: "Sub-21 5K",
              detail: "Crossed in 20:54",
              date: pastDate(days: 18),
              icon: "stopwatch.fill",
              rarity: .rare),
        .init(title: "First HRV-aware deload",
              detail: "Trusted the data",
              date: pastDate(days: 30),
              icon: "waveform.path.ecg",
              rarity: .common),
        .init(title: "100 workouts",
              detail: "—",
              date: .now,
              icon: "trophy.fill",
              isUnlocked: false,
              rarity: .legendary),
    ]

    // MARK: Friends

    static let friends: [Friend] = [
        Friend(name: "Henry Parkus", handle: "@henry",
               avatarMood: "iron", weeklyVolumeKg: 38_400, streakDays: 12,
               kmAway: 1.5, badge: "Active Lifter"),
        Friend(name: "Tina Abraham", handle: "@tina",
               avatarMood: "stride", weeklyVolumeKg: 22_100, streakDays: 28,
               kmAway: 1.2, badge: "Marathon Runner"),
        Friend(name: "Marcus Lin", handle: "@marcus",
               avatarMood: "plate", weeklyVolumeKg: 41_900, streakDays: 64,
               kmAway: 4.8, badge: "Powerlifter"),
        Friend(name: "Sara Vahid", handle: "@sara",
               avatarMood: "recover", weeklyVolumeKg: 18_700, streakDays: 9,
               kmAway: nil, badge: "Yogi"),
        Friend(name: "Diego Reyes", handle: "@diego",
               avatarMood: "iron", weeklyVolumeKg: 33_200, streakDays: 41,
               kmAway: nil, badge: nil),
    ]

    // MARK: Notifications

    static let notifications: [PulseNotification] = [
        .init(kind: .coach,
              title: "Tomorrow's session is ready",
              body: "Lower body. RPE 6 ceiling. I dropped one set off front squats given today's HRV.",
              timestamp: minutesAgo(8),
              isRead: false),
        .init(kind: .pr,
              title: "PR · Back squat",
              body: "152.5 kg — first time over 150. Filed under 'rare'.",
              timestamp: minutesAgo(124),
              isRead: false),
        .init(kind: .friend,
              title: "Henry hit 200kg deadlift",
              body: "1.5 km away · 12-day streak.",
              timestamp: hoursAgo(5),
              isRead: true),
        .init(kind: .system,
              title: "Apple Health connected",
              body: "Heart rate, sleep, steps, and active minutes are syncing.",
              timestamp: hoursAgo(28),
              isRead: true),
        .init(kind: .coach,
              title: "Weekly review",
              body: "Volume up 12.4%. Two PRs landed in your top-25% readiness windows.",
              timestamp: hoursAgo(48),
              isRead: true),
    ]

    // MARK: Coach insights feed

    static let coachInsights: [CoachInsight] = [
        .init(tone: .alert,
              headline: "Sleep dipped 18% last night",
              body: "Capping today at RPE 6 and pulling two sets off the back end. You'll miss the volume — that's the trade.",
              date: .now,
              metricLabel: "SLEEP",
              metricValue: "6.4h"),
        .init(tone: .observation,
              headline: "Your bench moves best on Tuesdays",
              body: "Six of your last eight bench PRs landed on a Tuesday. Schedule heavy press work there going forward.",
              date: pastDate(days: 1),
              metricLabel: "PATTERN",
              metricValue: "6 / 8"),
        .init(tone: .recommendation,
              headline: "Drop trap-bar in for deadlift Thursday",
              body: "HRV trending soft. Same posterior pattern, half the spinal load.",
              date: pastDate(days: 2),
              metricLabel: "LOAD",
              metricValue: "−42%"),
        .init(tone: .celebration,
              headline: "Sub-21 5K · landed",
              body: "20:54. Three weeks ahead of the curve we set in March. Adjusting your conditioning paces up 4%.",
              date: pastDate(days: 18),
              metricLabel: "TIME",
              metricValue: "20:54"),
    ]

    // MARK: Schedule (next 7 days)

    static let weekSchedule: [(date: Date, title: String?, subtitle: String?)] = [
        (today,                "Upper · Push",   "52 MIN · RPE 6 · 7 LIFTS"),
        (futureDate(days: 1),  "Lower · Hinge",  "60 MIN · RPE 7 · 6 LIFTS"),
        (futureDate(days: 2),  "Conditioning",   "30 MIN · Z2"),
        (futureDate(days: 3),  "Upper · Pull",   "55 MIN · RPE 7 · 7 LIFTS"),
        (futureDate(days: 4),  nil,              nil),
        (futureDate(days: 5),  "Lower · Squat",  "65 MIN · RPE 8 · 6 LIFTS"),
        (futureDate(days: 6),  "Long run",       "75 MIN · Z2"),
    ]

    // MARK: Workout completion sample

    static let lastCompletion = WorkoutCompletion(
        workoutTitle: "Upper · Push",
        durationSeconds: 51 * 60 + 12,
        totalSets: 19,
        totalReps: 142,
        totalVolumeKg: 6_320,
        avgRPE: 7.1,
        avgHRBpm: 138,
        calories: 412,
        prsHit: ["Bench press"],
        date: .now
    )

    // MARK: Helpers

    static var today: Date { Calendar.current.startOfDay(for: .now) }

    static func futureDate(days: Int) -> Date {
        Calendar.current.date(byAdding: .day, value: days, to: today) ?? .now
    }

    static func minutesAgo(_ m: Int) -> Date {
        Date.now.addingTimeInterval(TimeInterval(-m * 60))
    }

    static func hoursAgo(_ h: Int) -> Date {
        Date.now.addingTimeInterval(TimeInterval(-h * 60 * 60))
    }
}
