//
//  Sparkline.swift
//  PULSE
//
//  Tiny inline chart drawn with `Canvas`. Optional area fill under the line.
//  Used inside MetricTile and other compact summaries.
//

import SwiftUI

struct Sparkline: View {
    let values: [Double]
    var lineWidth: CGFloat = 1.5
    var fillUnder: Bool = true

    @Environment(\.pulseAccent) private var accent

    var body: some View {
        GeometryReader { proxy in
            Canvas { ctx, size in
                guard values.count > 1 else { return }
                let mn = values.min() ?? 0
                let mx = values.max() ?? 1
                let range = max(0.0001, mx - mn)
                let stepX = size.width / CGFloat(values.count - 1)

                func point(at i: Int) -> CGPoint {
                    let x = CGFloat(i) * stepX
                    let normalized = (values[i] - mn) / range
                    let y = size.height * (1 - CGFloat(normalized))
                    return CGPoint(x: x, y: y)
                }

                var line = Path()
                line.move(to: point(at: 0))
                for i in 1..<values.count {
                    line.addLine(to: point(at: i))
                }

                if fillUnder {
                    var fill = line
                    fill.addLine(to: CGPoint(x: size.width, y: size.height))
                    fill.addLine(to: CGPoint(x: 0, y: size.height))
                    fill.closeSubpath()
                    ctx.fill(
                        fill,
                        with: .linearGradient(
                            Gradient(stops: [
                                .init(color: accent.color.opacity(0.35), location: 0),
                                .init(color: accent.color.opacity(0), location: 1),
                            ]),
                            startPoint: CGPoint(x: 0, y: 0),
                            endPoint: CGPoint(x: 0, y: size.height)
                        )
                    )
                }

                ctx.stroke(
                    line,
                    with: .color(accent.color),
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                )

                // Trailing dot
                let last = point(at: values.count - 1)
                ctx.fill(
                    Path(ellipseIn: CGRect(x: last.x - 2.5, y: last.y - 2.5, width: 5, height: 5)),
                    with: .color(accent.color)
                )
            }
        }
    }
}

#Preview {
    Sparkline(values: [62, 64, 78, 92, 142, 158, 144, 132, 118, 96, 88, 72, 78, 82].map(Double.init))
        .frame(height: 60)
        .padding()
        .background(PulseColor.bg)
        .preferredColorScheme(.dark)
}
