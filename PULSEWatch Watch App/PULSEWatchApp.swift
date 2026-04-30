//
//  PULSEWatchApp.swift
//  PULSE Watch App (separate target)
//
//  HOW TO WIRE IN XCODE:
//   1. File → New → Target → Watch App. Name it "PULSE Watch App".
//      Tick "Include Notification Scene": no.
//   2. Delete the Xcode-generated ContentView; drag this file + WorkoutWatchView.swift in.
//   3. Drag the design-system leaves you reference (Colors, AISignature,
//      AISignatureState) into the Watch target as well.
//   4. Pair the watch app to the iPhone target in the Watch App's General tab.
//

import SwiftUI

@main
struct PULSEWatchApp: App {
    var body: some Scene {
        WindowGroup {
            WorkoutWatchView()
        }
    }
}
