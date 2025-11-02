//
//  AppManager.swift
//  AppLocker
//
//  Manages installed apps and their locked states
//

import Foundation
import AppKit
import SwiftUI

class AppManager: ObservableObject {
    @Published var installedApps: [InstalledApp] = []
    @Published var isScanning: Bool = false
    @Published var searchText: String = ""

    private let lockedAppsKey = "lockedApps"
    private let appMonitor = AppMonitor.shared

    var filteredApps: [InstalledApp] {
        if searchText.isEmpty {
            return installedApps
        } else {
            return installedApps.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var lockedApps: [InstalledApp] {
        installedApps.filter { $0.isLocked }
    }

    init() {
        loadInstalledApps()
        loadLockedAppsState()
    }

    func loadInstalledApps() {
        isScanning = true

        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            var apps: [InstalledApp] = []
            let fileManager = FileManager.default

            // Common application directories
            let appDirectories = [
                "/Applications",
                "/System/Applications",
                "\(NSHomeDirectory())/Applications"
            ]

            for directory in appDirectories {
                guard let enumerator = fileManager.enumerator(atPath: directory) else { continue }

                for case let file as String in enumerator {
                    if file.hasSuffix(".app") && !file.contains("/") {
                        let fullPath = "\(directory)/\(file)"
                        if let app = self?.createInstalledApp(from: fullPath) {
                            apps.append(app)
                        }
                    }
                }
            }

            // Sort alphabetically
            apps.sort { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }

            DispatchQueue.main.async {
                self?.installedApps = apps
                self?.loadLockedAppsState()
                self?.isScanning = false
            }
        }
    }

    private func createInstalledApp(from path: String) -> InstalledApp? {
        guard let bundle = Bundle(path: path),
              let bundleIdentifier = bundle.bundleIdentifier,
              let appName = bundle.infoDictionary?["CFBundleName"] as? String else {
            return nil
        }

        // Get app icon
        var iconData: Data?
        if let iconFile = bundle.infoDictionary?["CFBundleIconFile"] as? String {
            let iconPath = bundle.bundlePath + "/Contents/Resources/" + iconFile
            if let icon = NSImage(contentsOfFile: iconPath) {
                iconData = icon.tiffRepresentation
            }
        }

        return InstalledApp(
            name: appName,
            bundleIdentifier: bundleIdentifier,
            path: path,
            isLocked: false,
            iconData: iconData
        )
    }

    func toggleLock(for app: InstalledApp) {
        if let index = installedApps.firstIndex(where: { $0.id == app.id }) {
            installedApps[index].isLocked.toggle()
            saveLockedAppsState()

            // Update app monitor
            if installedApps[index].isLocked {
                appMonitor.addLockedApp(bundleIdentifier: app.bundleIdentifier, name: app.name)
            } else {
                appMonitor.removeLockedApp(bundleIdentifier: app.bundleIdentifier)
            }
        }
    }

    func lockApp(_ app: InstalledApp) {
        if let index = installedApps.firstIndex(where: { $0.id == app.id }) {
            installedApps[index].isLocked = true
            saveLockedAppsState()
            appMonitor.addLockedApp(bundleIdentifier: app.bundleIdentifier, name: app.name)
        }
    }

    func unlockApp(_ app: InstalledApp) {
        if let index = installedApps.firstIndex(where: { $0.id == app.id }) {
            installedApps[index].isLocked = false
            saveLockedAppsState()
            appMonitor.removeLockedApp(bundleIdentifier: app.bundleIdentifier)
        }
    }

    private func saveLockedAppsState() {
        let lockedBundleIds = installedApps.filter { $0.isLocked }.map { $0.bundleIdentifier }
        UserDefaults.standard.set(lockedBundleIds, forKey: lockedAppsKey)
    }

    private func loadLockedAppsState() {
        guard let lockedBundleIds = UserDefaults.standard.array(forKey: lockedAppsKey) as? [String] else {
            return
        }

        for bundleId in lockedBundleIds {
            if let index = installedApps.firstIndex(where: { $0.bundleIdentifier == bundleId }) {
                installedApps[index].isLocked = true
                appMonitor.addLockedApp(bundleIdentifier: bundleId, name: installedApps[index].name)
            }
        }
    }

    func refreshApps() {
        loadInstalledApps()
    }
}
