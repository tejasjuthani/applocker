//
//  AppLockerApp.swift
//  AppLocker
//
//  Created by AppLocker
//

import SwiftUI

@main
struct AppLockerApp: App {
    @StateObject private var appManager = AppManager()
    @StateObject private var passwordManager = PasswordManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(appManager)
                .environmentObject(passwordManager)
                .frame(minWidth: 800, minHeight: 600)
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)

        Settings {
            SettingsView()
                .environmentObject(passwordManager)
        }
    }
}
