//
//  ContentView.swift
//  AppLocker
//
//  Main view of the application
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var appManager: AppManager
    @EnvironmentObject var passwordManager: PasswordManager
    @State private var showingPasswordSetup = false
    @State private var showingUnlockPrompt = false

    var body: some View {
        ZStack {
            if !passwordManager.isPasswordSet {
                PasswordSetupView(showingPasswordSetup: $showingPasswordSetup)
            } else if !passwordManager.isUnlocked {
                UnlockView()
            } else {
                MainAppView()
            }
        }
        .frame(minWidth: 800, minHeight: 600)
    }
}

struct MainAppView: View {
    @EnvironmentObject var appManager: AppManager
    @EnvironmentObject var passwordManager: PasswordManager

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HeaderView()

            Divider()

            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.gray)
                TextField("Search apps...", text: $appManager.searchText)
                    .textFieldStyle(.plain)

                if !appManager.searchText.isEmpty {
                    Button(action: { appManager.searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.gray)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))

            Divider()

            // App list
            if appManager.isScanning {
                VStack {
                    Spacer()
                    ProgressView("Scanning for installed apps...")
                        .progressViewStyle(.circular)
                    Spacer()
                }
            } else if appManager.filteredApps.isEmpty {
                VStack {
                    Spacer()
                    Text("No apps found")
                        .font(.title2)
                        .foregroundColor(.gray)
                    Spacer()
                }
            } else {
                ScrollView {
                    LazyVStack(spacing: 1) {
                        ForEach(appManager.filteredApps) { app in
                            AppRowView(app: app)
                        }
                    }
                }
            }
        }
    }
}

struct HeaderView: View {
    @EnvironmentObject var appManager: AppManager
    @EnvironmentObject var passwordManager: PasswordManager

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("AppLocker")
                    .font(.title)
                    .fontWeight(.bold)
                Text("\(appManager.lockedApps.count) apps locked")
                    .font(.subheadline)
                    .foregroundColor(.gray)
            }

            Spacer()

            HStack(spacing: 12) {
                Button(action: { appManager.refreshApps() }) {
                    Label("Refresh", systemImage: "arrow.clockwise")
                }
                .buttonStyle(.bordered)

                Button(action: { passwordManager.lock() }) {
                    Label("Lock AppLocker", systemImage: "lock.fill")
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
    }
}

struct AppRowView: View {
    let app: InstalledApp
    @EnvironmentObject var appManager: AppManager

    var body: some View {
        HStack(spacing: 12) {
            // App icon
            if let iconData = app.iconData, let nsImage = NSImage(data: iconData) {
                Image(nsImage: nsImage)
                    .resizable()
                    .frame(width: 40, height: 40)
            } else {
                Image(systemName: "app.fill")
                    .resizable()
                    .frame(width: 40, height: 40)
                    .foregroundColor(.blue)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(app.name)
                    .font(.headline)
                Text(app.bundleIdentifier)
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            // Lock status
            Toggle(isOn: Binding(
                get: { app.isLocked },
                set: { _ in appManager.toggleLock(for: app) }
            )) {
                HStack {
                    Image(systemName: app.isLocked ? "lock.fill" : "lock.open.fill")
                        .foregroundColor(app.isLocked ? .red : .green)
                    Text(app.isLocked ? "Locked" : "Unlocked")
                        .fontWeight(.medium)
                }
            }
            .toggleStyle(.button)
            .buttonStyle(.bordered)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
        .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .environmentObject(AppManager())
            .environmentObject(PasswordManager())
    }
}
