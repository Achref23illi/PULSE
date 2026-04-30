//
//  SearchView.swift
//  PULSE
//
//  Global search across exercises, workouts, friends, insights.
//

import SwiftUI

struct SearchView: View {

    @State private var query: String = ""
    @State private var recents: [String] = ["Bench press", "5K", "Front squat"]
    @Environment(\.pulseAccent) private var accent

    private var exercises: [Exercise] { MockData.exercises }

    private var matches: [Exercise] {
        guard !query.isEmpty else { return [] }
        return exercises.filter { $0.name.localizedCaseInsensitiveContains(query) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                if query.isEmpty {
                    quickFilters
                    recentsSection
                    suggestedSection
                } else {
                    resultsSection
                }
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.l)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $query, placement: .navigationBarDrawer(displayMode: .always),
                    prompt: "Find exercises, workouts, friends…")
    }

    private var quickFilters: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Quick filters")
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    ForEach(["Push", "Pull", "Legs", "Cardio", "Mobility", "Recovery"], id: \.self) { tag in
                        Button { query = tag } label: {
                            Text(tag.uppercased())
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .tracking(0.5)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.glass)
                        .controlSize(.small)
                        .buttonBorderShape(.capsule)
                    }
                }
            }
        }
    }

    private var recentsSection: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            HStack {
                MicroLabel("Recents")
                Spacer()
                Button("Clear") { recents.removeAll() }
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(accent.color)
            }
            VStack(spacing: 0) {
                ForEach(recents, id: \.self) { item in
                    Button { query = item } label: {
                        HStack {
                            Image(systemName: "clock")
                                .font(.system(size: 12))
                                .foregroundStyle(PulseColor.text3)
                            Text(item)
                                .font(PulseFont.body)
                                .foregroundStyle(PulseColor.text)
                            Spacer()
                            Image(systemName: "arrow.up.left")
                                .font(.system(size: 11))
                                .foregroundStyle(PulseColor.text3)
                        }
                        .padding(.horizontal, PulseSpacing.l)
                        .padding(.vertical, 14)
                    }
                    .buttonStyle(.plain)
                    if item != recents.last {
                        Divider().background(PulseColor.border)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
    }

    private var suggestedSection: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Suggested")
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)], spacing: 10) {
                ForEach(exercises.prefix(4)) { ex in
                    NavigationLink(value: ex) {
                        ExerciseCellView(exercise: ex)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.m) {
            MicroLabel("Results · \(matches.count)")
            VStack(spacing: 0) {
                ForEach(matches) { ex in
                    NavigationLink(value: ex) {
                        HStack {
                            PhotoPlaceholder(mood: PhotoMood(rawValue: ex.mood) ?? .iron) {
                                Color.clear
                            }
                            .frame(width: 44, height: 44)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            VStack(alignment: .leading, spacing: 2) {
                                Text(ex.name)
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundStyle(PulseColor.text)
                                MicroLabel(ex.primaryMuscle.label)
                            }
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.system(size: 11, weight: .semibold))
                                .foregroundStyle(PulseColor.text3)
                        }
                        .padding(.horizontal, PulseSpacing.l)
                        .padding(.vertical, 12)
                    }
                    .buttonStyle(.plain)
                    if ex != matches.last {
                        Divider().background(PulseColor.border)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(PulseColor.card)
            )
        }
    }
}

#Preview {
    NavigationStack { SearchView() }
        .preferredColorScheme(.dark)
}
