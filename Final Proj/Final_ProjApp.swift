//
//  Final_ProjApp.swift
//  Final Proj
//
//  Created by Jason Wong on 12/3/26.
//

import SwiftUI
import FirebaseCore

@main
struct Final_ProjApp: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
