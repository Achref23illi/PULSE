//
//  TodayWidget.swift
//  PULSEWidgets
//
//  Home-screen widget. Small = readiness score + AI signature.
//  Medium = today's session card (exercise list teaser).
//

import WidgetKit
import SwiftUI

struct TodayEntry: TimelineEntry {
    let date: Date
    let recovery: Int
    let workoutTitle: String
    let workoutSubtitle: String
}

struct TodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodayEntry {
        TodayEntry(date: .now, recovery: 62, workoutTitle: "Upper · Push", workoutSubtitle: "52 MIN · 7 LIFTS")
    }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        completion(placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        // In a later phase, read from the app's shared App Group container
        // and refresh hourly. Today: a single static entry.
        let entry = placeholder(in: context)
        completion(Timeline(entries: [entry], policy: .after(.now.addingTimeInterval(60 * 60))))
    }
}

struct TodayWidget: Widget {
    let kind = "TodayWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodayProvider()) { entry in
            TodayWidgetView(entry: entry)
        }
        .configurationDisplayName("PULSE · Today")
        .description("Recovery and today's session at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium])
        .containerBackground(.background, for: .widget)
    }
}

struct TodayWidgetView: View {
    let entry: TodayEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        switch family {
        case .systemSmall: small
        case .systemMedium: medium
        default: small
        }
    }

    private var small: some View {
        ZStack(alignment: .topLeading) {
            Color(hex: "#0A0A0B")
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text("RECOVERY")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(0.7)
                        .foregroundStyle(Color(hex: "#5C5C64"))
                    Spacer()
                    AISignature(state: .idle, size: 18)
                }
                Spacer()
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(entry.recovery)")
                        .font(.system(size: 48, weight: .medium, design: .monospaced))
                        .foregroundStyle(Color(hex: "#D4FF3A"))
                    Text("/100")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(Color(hex: "#5C5C64"))
                }
                Text("HRV 64MS · RHR 52")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundStyle(Color(hex: "#9B9BA3"))
            }
            .padding(14)
        }
    }

    private var medium: some View {
        ZStack(alignment: .topLeading) {
            Color(hex: "#0A0A0B")
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("TODAY'S SESSION")
                        .font(.system(size: 9, weight: .semibold))
                        .tracking(0.7)
                        .foregroundStyle(Color(hex: "#D4FF3A"))
                    Spacer()
                    AISignature(state: .idle, size: 22)
                }
                Spacer()
                Text(entry.workoutTitle)
                    .font(.system(size: 22, weight: .semibold))
                    .tracking(-0.5)
                    .foregroundStyle(.white)
                Text(entry.workoutSubtitle)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(Color(hex: "#9B9BA3"))
                HStack {
                    Spacer()
                    Text("Open →")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color(hex: "#D4FF3A"))
                }
            }
            .padding(16)
        }
    }
}

#Preview(as: .systemSmall) {
    TodayWidget()
} timeline: {
    TodayEntry(date: .now, recovery: 62, workoutTitle: "Upper · Push", workoutSubtitle: "52 MIN · 7 LIFTS")
}

#Preview(as: .systemMedium) {
    TodayWidget()
} timeline: {
    TodayEntry(date: .now, recovery: 62, workoutTitle: "Upper · Push", workoutSubtitle: "52 MIN · 7 LIFTS")
}
