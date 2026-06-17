//
//  pma_lab_13_fso_parte2App.swift
//  pma-lab-13-fso-parte2
//
//  Created by Tecsup on 8/06/26.
//

import SwiftUI
import SwiftData

@main
struct pma_lab_13_fso_parte2App: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(sharedModelContainer)
    }
}
