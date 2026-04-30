//
//  StartWorkoutIntent.swift
//  PULSE
//
//  App Intent for Shortcuts and Siri. Lets the user say "Start a PULSE
//  workout" to deep-link into the live workout view.
//
//  This file lives in the main app target — App Intents work without a
//  separate extension target as long as `INFOPLIST_KEY_INTENTS_QUERY_NAMES`
//  isn't required (it isn't for app-launching intents).
//

import AppIntents
import SwiftUI

struct StartWorkoutIntent: AppIntent {

    static var title: LocalizedStringResource = "Start a PULSE workout"
    static var description = IntentDescription(
        "Opens PULSE and starts your scheduled session for today.",
        categoryName: "Workouts"
    )

    /// Open the app on completion — actual workout start is handled by
    /// the deep-link in the URL we surface to the launcher.
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult & OpensIntent {
        // Direct the host app to start today's workout. The router in
        // RootView/TabRootView handles `pulse://workout/today`.
        return .result(opensIntent: OpenURLIntent(URL(string: "pulse://workout/today")!))
    }
}

struct PULSEShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: StartWorkoutIntent(),
            phrases: [
                "Start a \(.applicationName) workout",
                "Begin my \(.applicationName) session",
            ],
            shortTitle: "Start workout",
            systemImageName: "figure.strengthtraining.traditional"
        )
    }
}
