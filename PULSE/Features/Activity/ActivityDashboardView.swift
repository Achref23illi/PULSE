//
//  ActivityDashboardView.swift
//  PULSE
//
//  My Activity / health surface. Date strip → 4-up metric tiles →
//  weekly bar chart with today highlighted → goals row.
//

import SwiftUI
import Charts

struct ActivityDashboardView: View {

    @State private var selectedDate: Date = .now
    @State private var range: TimeRange = .week
    @Environment(\.pulseAccent) private var accent
    private var snapshot: ActivitySnapshot { MockData.todayActivity }
    private var goals: [Goal] { MockData.goals }

    private var chartData: [DailyCaloriesEntry] {
        switch range {
        case .month: return MockData.monthlyCalories
        case .year:  return MockData.yearlyCalories
        case .week, .all: return MockData.weeklyCalories
        }
    }

    private var chartTitle: String {
        switch range {
        case .month: return "Calories burned · this month"
        case .year:  return "Calories burned · this year"
        case .week, .all: return "Calories burned · this week"
        }
    }

    private var chartGoalLabel: String {
        switch range {
        case .month: return "13 000 kcal/wk goal"
        case .year:  return "50 000 kcal/mo goal"
        case .week, .all: return "1 900 kcal/day goal"
        }
    }

    private var rangeAggregateValue: (label: String, total: String, average: String) {
        let entries = chartData.filter { $0.calories > 0 }
        let total = entries.reduce(0) { $0 + $1.calories }
        let avg = entries.isEmpty ? 0 : total / entries.count
        switch range {
        case .month: return ("MONTH TOTAL", "\(total) kcal", "\(avg) kcal/wk avg")
        case .year:  return ("YEAR TOTAL",  "\(total) kcal", "\(avg) kcal/mo avg")
        case .week, .all: return ("WEEK TOTAL", "\(total) kcal", "\(avg) kcal/day avg")
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                header
                dateStrip
                metricGrid
                weeklyChart
                healthShortcuts
                goalsSection
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.m)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("My activity")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 14, weight: .semibold))
                }
                .buttonStyle(.glass)
                .controlSize(.small)
                .buttonBorderShape(.circle)
            }
        }
    }

    // MARK: Sections

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                MicroLabel("Today")
                Text(selectedDate.formatted(.dateTime.weekday(.wide).day().month(.abbreviated)))
                    .font(PulseFont.title2)
                    .tracking(PulseTracking.display(forSize: 28))
                    .foregroundStyle(PulseColor.text)
            }
            Spacer()
            SegmentedTimeRange(range: $range)
        }
    }

    private var dateStrip: some View {
        DateStrip(selected: $selectedDate)
    }

    private var metricGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible(), spacing: 12)], spacing: 12) {
            MetricTile(
                icon: "heart.fill",
                label: "Heart rate",
                value: "\(snapshot.heartRateBpm)",
                unit: "bpm",
                series: snapshot.heartRateSeries.map(Double.init),
                tint: Color(hex: "#FF4D6E")
            )
            MetricTile(
                icon: "shoeprints.fill",
                label: "Steps",
                value: snapshot.steps.formatted(),
                unit: nil,
                series: nil,
                tint: accent.color
            )
            MetricTile(
                icon: "flame.fill",
                label: "Calories",
                value: snapshot.calories.formatted(),
                unit: "kcal",
                series: nil,
                tint: Color(hex: "#FFB347")
            )
            MetricTile(
                icon: "drop.fill",
                label: "Water",
                value: String(format: "%.1f", snapshot.waterLiters),
                unit: "L",
                series: nil,
                tint: Color(hex: "#7AF0FF")
            )
        }
    }

    private var weeklyChart: some View {
        let aggregate = rangeAggregateValue
        return VStack(alignment: .leading, spacing: PulseSpacing.l) {
            HStack {
                MicroLabel(chartTitle)
                Spacer()
                Text(chartGoalLabel)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(PulseColor.text3)
            }

            HStack(alignment: .lastTextBaseline, spacing: PulseSpacing.m) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(aggregate.label)
                        .font(.system(size: 9, weight: .semibold, design: .monospaced))
                        .tracking(0.6)
                        .foregroundStyle(PulseColor.text3)
                    Text(aggregate.total)
                        .font(.system(size: 22, weight: .medium, design: .monospaced))
                        .foregroundStyle(PulseColor.text)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                }
                Spacer()
                Text(aggregate.average)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(PulseColor.text2)
            }

            Chart(chartData) { entry in
                BarMark(
                    x: .value("Day", entry.weekday),
                    y: .value("Calories", entry.calories),
                    width: .ratio(0.45)
                )
                .clipShape(RoundedRectangle(cornerRadius: 6))
                .foregroundStyle(entry.isToday ? accent.color : PulseColor.text3.opacity(0.55))
                .annotation(position: .top, alignment: .center, spacing: 4) {
                    if entry.isToday {
                        Text("\(entry.calories) kcal")
                            .font(.system(size: 9, weight: .semibold, design: .monospaced))
                            .foregroundStyle(accent.ink)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .background(accent.color, in: Capsule())
                    }
                }
            }
            .chartXAxis {
                AxisMarks(values: .automatic) { _ in
                    AxisValueLabel()
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
            }
            .chartYAxis(.hidden)
            .frame(height: 200)
            .animation(PulseMotion.standard, value: range)
            .id(range)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var healthShortcuts: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Body & health")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                shortcut(route: .sleep,         icon: "moon.zzz.fill",   tint: Color(hex: "#A29BFF"), title: "Sleep",       sub: "6.4h last night")
                shortcut(route: .heartRate,     icon: "heart.fill",      tint: Color(hex: "#FF4D6E"), title: "Heart rate",  sub: "Resting 52 bpm")
                shortcut(route: .nutrition,     icon: "fork.knife",      tint: Color(hex: "#FFB347"), title: "Nutrition",   sub: "1,490 kcal")
                shortcut(route: .hydration,     icon: "drop.fill",       tint: Color(hex: "#7AF0FF"), title: "Hydration",   sub: "1.8 / 3.0 L")
                shortcut(route: .weight,        icon: "scalemass.fill",  tint: accent.color,           title: "Weight",      sub: "82.5 kg")
                shortcut(route: .progressPhotos,icon: "camera.fill",     tint: Color(hex: "#A8E6A1"), title: "Photos",      sub: "− 4 kg in 3 mo")
            }
        }
    }

    private func shortcut(route: AppRoute, icon: String, tint: Color, title: String, sub: String) -> some View {
        NavigationLink(value: route) {
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                ZStack {
                    Circle().fill(tint.opacity(0.18))
                    Image(systemName: icon).font(.system(size: 14, weight: .semibold)).foregroundStyle(tint)
                }
                .frame(width: 36, height: 36)
                Text(title).font(.system(size: 14, weight: .semibold)).foregroundStyle(PulseColor.text)
                Text(sub).font(.system(size: 11, design: .monospaced)).foregroundStyle(PulseColor.text2)
            }
            .padding(PulseSpacing.l)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var goalsSection: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack {
                MicroLabel("Today's goals")
                Spacer()
                NavigationLink("All") { GoalsView() }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(accent.color)
            }
            VStack(spacing: PulseSpacing.s) {
                ForEach(goals.prefix(3)) { goal in
                    GoalRow(goal: goal)
                }
            }
        }
    }
}

struct GoalRow: View {
    let goal: Goal

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        HStack(spacing: PulseSpacing.l) {
            ProgressRing(progress: goal.progress, lineWidth: 6) {
                Image(systemName: goal.icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(accent.color)
            }
            .frame(width: 48, height: 48)

            VStack(alignment: .leading, spacing: 2) {
                Text(goal.title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(PulseColor.text)
                Text("\(goal.current) / \(goal.target)")
                    .font(.system(size: 12, design: .monospaced))
                    .foregroundStyle(PulseColor.text2)
            }
            Spacer()
            Text("\(Int(goal.progress * 100))%")
                .font(.system(size: 14, weight: .semibold, design: .monospaced))
                .foregroundStyle(goal.progress >= 1 ? accent.color : PulseColor.text)
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }
}

#Preview {
    NavigationStack {
        ActivityDashboardView()
    }
    .preferredColorScheme(.dark)
}
