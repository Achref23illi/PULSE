//
//  PULSEApp.swift
//  PULSE
//
//  App entry point. Owns the User singleton, registers custom fonts (when
//  bundled), and hands the scene over to RootView for routing.
//

import SwiftUI
import SwiftData

@main
struct PULSEApp: App {

    @State private var user = User()
    private let modelContainer: ModelContainer

    init() {
        // Best-effort font registration so Geist is picked up if the .otf files
        // were dropped into Resources/Fonts/. Logs a warning if missing.
        Fonts.registerBundledFontsIfNeeded()
        self.modelContainer = ModelContainerSetup.makeContainer()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(user)
        }
        .modelContainer(modelContainer)
    }
}
