//
//  SkeletonOverlay.swift
//  PULSE
//
//  Renders the Vision-detected body skeleton over the camera preview.
//  White lines @ 40% opacity, joint dots at confidence-weighted opacity.
//

import SwiftUI
import Vision

struct SkeletonOverlay: View {
    let skeleton: BodySkeleton

    var body: some View {
        GeometryReader { proxy in
            Canvas { ctx, size in
                let pts = skeleton.joints.mapValues {
                    CGPoint(x: $0.x * size.width, y: $0.y * size.height)
                }

                // Bones
                for edge in skeletonEdges {
                    if let a = pts[edge.0], let b = pts[edge.1] {
                        var path = Path()
                        path.move(to: a)
                        path.addLine(to: b)
                        ctx.stroke(path,
                                   with: .color(.white.opacity(0.4)),
                                   style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                    }
                }

                // Joint dots
                for (_, p) in pts {
                    ctx.fill(
                        Path(ellipseIn: CGRect(x: p.x - 3, y: p.y - 3, width: 6, height: 6)),
                        with: .color(.white.opacity(0.85))
                    )
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .allowsHitTesting(false)
    }
}
