//
//  PULSEWidgetsBundle.swift
//  PULSEWidgets (Widget Extension target)
//
//  Entry point for the Widget Extension. Lists every widget + Live Activity
//  vended by the extension.
//
//  HOW TO WIRE IN XCODE:
//   1. File → New → Target → Widget Extension. Name it "PULSEWidgets". Tick
//      "Include Live Activity". Add the bundle ID `your.app.bundle.PULSEWidgets`.
//   2. Delete the boilerplate Xcode generated.
//   3. Drag this file + TodayWidget.swift into the new target.
//   4. Drag the Live Activity files (`PulseWorkoutAttributes.swift`,
//      `PulseWorkoutLiveActivityView.swift`) into BOTH targets — the extension
//      needs them, and the main app needs `PulseWorkoutAttributes` to start
//      activities.
//   5. Same for the design tokens you reference (Colors, AISignature, etc).
//      Easiest: create a shared "PULSEKit" framework target later; for now
//      drag the leaf files (Colors.swift, AISignature.swift, AISignatureState.swift)
//      into both targets.
//

import WidgetKit
import SwiftUI

@main
struct PULSEWidgetsBundle: WidgetBundle {
    var body: some Widget {
        TodayWidget()
        PulseWorkoutLiveActivity()
    }
}
