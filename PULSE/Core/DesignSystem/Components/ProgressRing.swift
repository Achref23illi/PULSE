//
//  ProgressRing.swift
//  PULSE
//
//  Animated circular progress with optional inner content. Stroke uses the
//  active accent; inner ring is a thin desaturated track. Animates from 0 → target
//  on appearance.
//

import SwiftUI

struct ProgressRing<Content: View>: View {
    let progress: Double          // 0…1 target
    var lineWidth: CGFloat = 10
    @ViewBuilder var content: () -> Content

    @Environment(\.pulseAccent) private var accent
    @State private var animated: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(PulseColor.border.opacity(0.5), lineWidth: lineWidth)
            Circle()
                .trim(from: 0, to: animated)
                .stroke(
                    accent.color,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
            content()
        }
        .onAppear {
            withAnimation(.easeOut(duration: 1.0)) {
                animated = max(0, min(1, progress))
            }
        }
        .onChange(of: progress) { _, new in
            withAnimation(.easeOut(duration: 0.6)) {
                animated = max(0, min(1, new))
            }
        }
    }
}

extension ProgressRing where Content == EmptyView {
    init(progress: Double, lineWidth: CGFloat = 10) {
        self.progress = progress
        self.lineWidth = lineWidth
        self.content = { EmptyView() }
    }
}
