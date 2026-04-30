//
//  ModelContainer+Setup.swift
//  PULSE
//
//  Builds the SwiftData container the app uses for local persistence. Keeps
//  the schema list in one place so adding a model is a single-line change.
//

import Foundation
import SwiftData

@MainActor
enum ModelContainerSetup {

    /// Models that participate in SwiftData persistence. Domain types like
    /// `Workout` and `User` are currently plain Codable structs/observables;
    /// they migrate to `@Model` here when local-first sync lands.
    static let schema: [any PersistentModel.Type] = [
        // Add SwiftData @Model types here as they're introduced.
    ]

    static func makeContainer() -> ModelContainer {
        let schemaWrapped = Schema(schema)
        let config = ModelConfiguration(schema: schemaWrapped, isStoredInMemoryOnly: schema.isEmpty)
        do {
            return try ModelContainer(for: schemaWrapped, configurations: [config])
        } catch {
            // In-memory fallback — first-launch failures shouldn't crash the app
            // before we can show a friendly recovery screen.
            let fallback = ModelConfiguration(schema: schemaWrapped, isStoredInMemoryOnly: true)
            // swiftlint:disable:next force_try
            return try! ModelContainer(for: schemaWrapped, configurations: [fallback])
        }
    }
}
