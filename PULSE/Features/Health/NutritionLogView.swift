//
//  NutritionLogView.swift
//  PULSE
//
//  Macro ring + meal log entries.
//

import SwiftUI

struct NutritionLogView: View {

    @Environment(\.pulseAccent) private var accent

    private struct Meal: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let calories: Int
        let icon: String
        let time: String
    }

    private let meals: [Meal] = [
        .init(title: "Breakfast", detail: "Oats · banana · whey", calories: 540, icon: "sun.max.fill", time: "7:42"),
        .init(title: "Lunch",     detail: "Chicken bowl · rice · greens", calories: 720, icon: "fork.knife", time: "13:08"),
        .init(title: "Snack",     detail: "Greek yogurt · berries", calories: 230, icon: "carrot.fill", time: "16:30"),
    ]

    private var totalCalories: Int { meals.map(\.calories).reduce(0, +) }
    private let goal = 2400
    private let proteinG = 142
    private let carbsG   = 196
    private let fatsG    = 68

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                ringSection
                macroRow
                mealsSection
                addButton
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Nutrition")
        .navigationBarTitleDisplayMode(.large)
    }

    private var ringSection: some View {
        HStack(spacing: PulseSpacing.xl) {
            ProgressRing(progress: Double(totalCalories) / Double(goal), lineWidth: 12) {
                VStack(spacing: -2) {
                    CountUpNumber(target: Double(totalCalories), size: 28, color: PulseColor.text) { String(Int($0)) }
                    Text("of \(goal) kcal")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundStyle(PulseColor.text3)
                }
            }
            .frame(width: 120, height: 120)

            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                MicroLabel("Today")
                Text("\(goal - totalCalories) kcal\nremaining")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(PulseColor.text)
                    .lineSpacing(2)
            }
            Spacer()
        }
        .padding(PulseSpacing.l)
        .background(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var macroRow: some View {
        HStack(spacing: PulseSpacing.s) {
            macroTile(label: "PROTEIN", value: "\(proteinG)g", target: "180g", tint: Color(hex: "#FF4D6E"))
            macroTile(label: "CARBS",   value: "\(carbsG)g",   target: "260g", tint: accent.color)
            macroTile(label: "FATS",    value: "\(fatsG)g",    target: "85g",  tint: Color(hex: "#FFB347"))
        }
    }

    private func macroTile(label: String, value: String, target: String, tint: Color) -> some View {
        VStack(alignment: .leading, spacing: PulseSpacing.xs) {
            Text(label)
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .tracking(0.6)
                .foregroundStyle(PulseColor.text2)
            Text(value)
                .font(.system(size: 22, weight: .medium, design: .monospaced))
                .foregroundStyle(PulseColor.text)
            Text("of \(target)")
                .font(.system(size: 10, design: .monospaced))
                .foregroundStyle(PulseColor.text3)
            Capsule().fill(tint).frame(height: 3)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(PulseSpacing.m)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(PulseColor.card)
        )
    }

    private var mealsSection: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Meals")
            VStack(spacing: 0) {
                ForEach(meals) { m in
                    HStack(spacing: PulseSpacing.l) {
                        ZStack {
                            Circle().fill(accent.color.opacity(0.15))
                            Image(systemName: m.icon)
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(accent.color)
                        }.frame(width: 36, height: 36)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(m.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(PulseColor.text)
                            Text(m.detail).font(PulseFont.bodySmall).foregroundStyle(PulseColor.text2)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text("\(m.calories) kcal").font(.system(size: 13, weight: .semibold, design: .monospaced)).foregroundStyle(PulseColor.text)
                            Text(m.time).font(.system(size: 10, design: .monospaced)).foregroundStyle(PulseColor.text3)
                        }
                    }
                    .padding(PulseSpacing.l)
                    if m.id != meals.last?.id { Divider().background(PulseColor.border) }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 20, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
    }

    private var addButton: some View {
        Button { } label: {
            HStack { Image(systemName: "plus"); Text("Log meal") }.frame(maxWidth: .infinity)
        }
        .buttonStyle(.glass)
        .controlSize(.large)
        .buttonBorderShape(.capsule)
        .foregroundStyle(accent.color)
    }
}
