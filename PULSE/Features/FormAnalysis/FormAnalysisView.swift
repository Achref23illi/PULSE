//
//  FormAnalysisView.swift
//  PULSE
//
//  Full-bleed camera + skeleton + scan line + status pill + feedback card.
//

import SwiftUI

struct FormAnalysisView: View {

    @State private var camera = CameraSession()
    @State private var detector = BodyPoseDetector()
    @State private var skeleton: BodySkeleton = .empty
    @Environment(\.pulseAccent) private var accent
    var onClose: () -> Void = {}

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if camera.isRunning {
                CameraPreview(session: camera.session)
                    .ignoresSafeArea()
            } else {
                LinearGradient(
                    colors: [Color(hex: "#1A1A1F"), Color(hex: "#0A0A0B")],
                    startPoint: .top, endPoint: .bottom
                )
                .ignoresSafeArea()
            }

            SkeletonOverlay(skeleton: skeleton)
                .ignoresSafeArea()

            ScanLineOverlay()
                .ignoresSafeArea()

            VStack {
                topRow
                Spacer()
                FeedbackCard.mockBenchPress()
                    .padding(.horizontal, PulseSpacing.l)
                    .padding(.bottom, PulseSpacing.xl5)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .preferredColorScheme(.dark)
        .task {
            try? await camera.start()
            camera.onFrame = { sample in
                Task {
                    skeleton = await detector.detect(in: sample)
                }
            }
        }
        .onDisappear { camera.stop() }
    }

    private var topRow: some View {
        HStack {
            HStack(spacing: PulseSpacing.s) {
                AISignature(state: .analyzing, size: 18)
                MicroLabel("Analyzing", color: accent.color)
            }
            .padding(.horizontal, PulseSpacing.m)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(Color(hex: "#0A0A0B").opacity(0.65))
            )

            Spacer()

            Button(action: onClose) {
                Text("Done")
                    .font(PulseFont.bodySmall)
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, PulseSpacing.m)
            .padding(.vertical, 8)
            .background(
                Capsule().fill(Color(hex: "#0A0A0B").opacity(0.65))
            )
        }
        .padding(.horizontal, PulseSpacing.xl2)
        .padding(.top, PulseSpacing.xl5)
    }
}

#Preview("Form · dark") {
    FormAnalysisView()
}
