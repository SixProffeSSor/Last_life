//
//  MedicationManagerApp.swift
//  MedicationManager
//
//  Medication Management iOS Application
//

import SwiftUI

@main
struct MedicationManagerApp: App {
    @StateObject private var authManager = AuthenticationManager()
    @StateObject private var medicationManager = MedicationManager()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authManager)
                .environmentObject(medicationManager)
        }
    }
}
