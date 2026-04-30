//
//  LibraryView.swift
//  PULSE
//
//  Exercise library. Filter pills row → 2-column grid of looping placeholder
//  videos with name + muscle group beneath.
//

import SwiftUI
import AVKit

struct LibraryView: View {

    @State private var selectedFilter: String = "ALL"
    private let filters = ["ALL", "PUSH", "PULL", "LEGS", "CORE", "CONDITIONING"]
    private let exercises = MockData.exercises

    private var filtered: [Exercise] {
        guard selectedFilter != "ALL" else { return exercises }
        return exercises.filter { $0.pattern.label == selectedFilter }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.l) {
                header
                programsLink
                    .padding(.horizontal, PulseSpacing.xl2)
                filterStrip
                grid
            }
            .padding(.bottom, PulseSpacing.xl5)
        }
        .background(PulseColor.bg)
    }

    private var programsLink: some View {
        HStack(spacing: PulseSpacing.s) {
            shortcut(route: .programs,        icon: "calendar.badge.clock", title: "Programs", sub: "4–8w plans")
            shortcut(route: .workoutBuilder,  icon: "hammer.fill",          title: "Build",    sub: "Custom workout")
            shortcut(route: .warmup,          icon: "wind",                 title: "Warmup",   sub: "Pre-session flow")
        }
    }

    private func shortcut(route: AppRoute, icon: String, title: String, sub: String) -> some View {
        NavigationLink(value: route) {
            VStack(alignment: .leading, spacing: PulseSpacing.s) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(PulseAccent.volt.color)
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(PulseColor.text)
                Text(sub).font(.system(size: 10, design: .monospaced)).foregroundStyle(PulseColor.text2)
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

    private var legacyProgramsLink: some View {
        NavigationLink(value: AppRoute.programs) {
            HStack(spacing: PulseSpacing.l) {
                ZStack {
                    Circle().fill(PulseAccent.volt.color.opacity(0.18))
                    Image(systemName: "calendar.badge.clock")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(PulseAccent.volt.color)
                }
                .frame(width: 40, height: 40)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Programs")
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(PulseColor.text)
                    Text("4–8 week training plans")
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(PulseColor.text2)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(PulseColor.text3)
            }
            .padding(PulseSpacing.l)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
        .buttonStyle(PressableButtonStyle())
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.xxs) {
            Text("Library")
                .font(PulseFont.title2)
                .tracking(PulseTracking.display(forSize: 28))
                .foregroundStyle(PulseColor.text)
            Text("\(exercises.count) EXERCISES")
                .font(.system(size: 12, design: .monospaced))
                .tracking(PulseTracking.monoSmall(forSize: 12))
                .foregroundStyle(PulseColor.text2)
        }
        .padding(.horizontal, PulseSpacing.xl2)
        .padding(.top, PulseSpacing.m)
    }

    private var filterStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: PulseSpacing.xs) {
                ForEach(filters, id: \.self) { f in
                    Pill(title: f, isActive: selectedFilter == f) {
                        Haptics.play(.selection)
                        withAnimation(PulseMotion.standard) {
                            selectedFilter = f
                        }
                    }
                }
            }
            .padding(.horizontal, PulseSpacing.l)
        }
    }

    @ViewBuilder
    private var grid: some View {
        if filtered.isEmpty {
            emptyState
        } else {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: PulseSpacing.l) {
                ForEach(filtered) { exercise in
                    NavigationLink(value: exercise) {
                        ExerciseCellView(exercise: exercise)
                    }
                    .buttonStyle(PressableButtonStyle())
                }
            }
            .padding(.horizontal, PulseSpacing.l)
            .animation(PulseMotion.standard, value: selectedFilter)
        }
    }

    private var emptyState: some View {
        VStack(spacing: PulseSpacing.s) {
            Image(systemName: "tray")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(PulseColor.text3)
            Text("No exercises in \(selectedFilter.capitalized) yet")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(PulseColor.text2)
            Text("More are landing in this category soon.")
                .font(.system(size: 12, design: .monospaced))
                .foregroundStyle(PulseColor.text3)
        }
        .frame(maxWidth: .infinity)
        .padding(PulseSpacing.xl4)
        .padding(.horizontal, PulseSpacing.l)
    }
}

#Preview {
    LibraryView().preferredColorScheme(.dark)
}
