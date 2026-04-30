//
//  InsightsState.swift
//  PULSE
//
//  Drives the Insights tab (renamed from "Progress" to avoid clashing with
//  SwiftUI's `ProgressView`).
//

import Foundation

@Observable
@MainActor
final class InsightsState {

    var weekLabel: String = "WEEK 18 · APR 24 — 30"
    var totalVolumeKg: Int = 31_000
    var deltaPercent: Double = 12.4
    var weeklyVolume: [Int] = MockData.weeklyVolumeKg
    var weeklyMetrics: [(String, String, String)] = MockData.weeklyMetrics
    var editorsNote: String = MockData.editorsNote

    /// Headline shown as `31.0k` rather than `31,000` to match the design.
    var formattedTotalVolume: String {
        let v = Double(totalVolumeKg) / 1000
        return String(format: "%.1fk", v)
    }
}
