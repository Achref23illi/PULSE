//
//  WarmupBuilderView.swift
//  PULSE
//
//  Pre-workout flow. Walk through warmup blocks, tap to mark done.
//

import SwiftUI

struct WarmupBuilderView: View {

    @Environment(\.pulseAccent) private var accent
    @State private var done: Set<UUID> = []

    private struct Block: Identifiable {
        let id = UUID()
        let title: String
        let detail: String
        let seconds: Int
    }

    private let blocks: [Block] = [
        .init(title: "Cat-cow",          detail: "10 reps · slow", seconds: 60),
        .init(title: "World's greatest", detail: "5 each side", seconds: 90),
        .init(title: "Banded pulls",     detail: "15 reps", seconds: 60),
        .init(title: "Empty bar press",  detail: "10 reps · pause", seconds: 90),
        .init(title: "Light working set",detail: "60% × 5", seconds: 120),
    ]

    private var totalSeconds: Int { blocks.map(\.seconds).reduce(0, +) }
    private var doneCount: Int { done.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: PulseSpacing.xl3) {
                hero
                blockList
                start
            }
            .padding(.horizontal, PulseSpacing.xl2)
            .padding(.top, PulseSpacing.s)
            .padding(.bottom, 120)
        }
        .background(PulseColor.bg)
        .navigationTitle("Warmup")
        .navigationBarTitleDisplayMode(.inline)
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: PulseSpacing.s) {
            HStack {
                MicroLabel("Pre-bench warmup")
                Spacer()
                Text("\(totalSeconds / 60) MIN")
                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                    .foregroundStyle(accent.color)
            }
            HStack(spacing: 4) {
                ForEach(blocks.indices, id: \.self) { i in
                    Capsule()
                        .fill(i < doneCount ? accent.color : PulseColor.border)
                        .frame(height: 4)
                }
            }
        }
    }

    private var blockList: some View {
        VStack(spacing: PulseSpacing.s) {
            ForEach(blocks.indices, id: \.self) { i in
                let b = blocks[i]
                let checked = done.contains(b.id)
                Button {
                    Haptics.play(.selection)
                    if checked { done.remove(b.id) } else { done.insert(b.id) }
                } label: {
                    HStack(spacing: PulseSpacing.l) {
                        ZStack {
                            Circle().strokeBorder(checked ? accent.color : PulseColor.border, lineWidth: 1.5)
                                .frame(width: 28, height: 28)
                            if checked {
                                Circle().fill(accent.color).frame(width: 20, height: 20)
                                Image(systemName: "checkmark")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(accent.ink)
                            }
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(b.title).font(.system(size: 15, weight: .semibold)).foregroundStyle(PulseColor.text)
                            Text(b.detail).font(PulseFont.bodySmall).foregroundStyle(PulseColor.text2)
                        }
                        Spacer()
                        Text("\(b.seconds)s").font(.system(size: 12, design: .monospaced)).foregroundStyle(PulseColor.text3)
                    }
                    .padding(PulseSpacing.l)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(PulseColor.card)
                    )
                }
                .buttonStyle(PressableButtonStyle())
            }
        }
    }

    private var start: some View {
        PrimaryButton(title: "Start session") { }
    }
}
