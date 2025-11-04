//
//  Consumindo_APIs_com_SwiftUIApp.swift
//  Consumindo APIs com SwiftUI
//
//  Created by COTEMIG on 04/11/25.
//

import SwiftUI

@main
struct Consumindo_APIs_com_SwiftUIApp: App {
    let persistenceController = PersistenceController.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
