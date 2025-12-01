//
//  NutritionApp.swift
//  NutritionApp
//
//  Created on 2024
//

import SwiftUI

@main
struct NutritionApp: App {
    @StateObject private var appState = AppState()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appState)
        }
    }
}

