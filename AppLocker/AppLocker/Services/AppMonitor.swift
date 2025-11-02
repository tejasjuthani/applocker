//
//  AppMonitor.swift
//  AppLocker
//
//  Monitors app launches and blocks locked apps
//

import Foundation
import AppKit
import SwiftUI

class AppMonitor: ObservableObject {
    static let shared = AppMonitor()

    private var lockedApps: Set<String> = []
    private var lockedAppNames: [String: String] = [:] // bundleId -> name
    private var workspace: NSWorkspace
    private var observer: NSObjectProtocol?

    private init() {
        workspace = NSWorkspace.shared
        startMonitoring()
    }

    deinit {
        stopMonitoring()
    }

    func startMonitoring() {
        observer = workspace.notificationCenter.addObserver(
            forName: NSWorkspace.didLaunchApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            self?.handleAppLaunch(notification)
        }
    }

    func stopMonitoring() {
        if let observer = observer {
            workspace.notificationCenter.removeObserver(observer)
        }
    }

    private func handleAppLaunch(_ notification: Notification) {
        guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
              let bundleIdentifier = app.bundleIdentifier else {
            return
        }

        if lockedApps.contains(bundleIdentifier) {
            // App is locked, show password prompt
            let appName = lockedAppNames[bundleIdentifier] ?? "this app"
            showPasswordPrompt(for: app, appName: appName)
        }
    }

    private func showPasswordPrompt(for app: NSRunningApplication, appName: String) {
        // Terminate the app first
        app.terminate()

        // Show password prompt
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "App Locked"
            alert.informativeText = "\(appName) is locked. Enter your master password to unlock it."
            alert.alertStyle = .warning
            alert.addButton(withTitle: "Unlock")
            alert.addButton(withTitle: "Cancel")

            // Add password field
            let passwordField = NSSecureTextField(frame: NSRect(x: 0, y: 0, width: 300, height: 24))
            passwordField.placeholderString = "Master Password"
            alert.accessoryView = passwordField

            let response = alert.runModal()

            if response == .alertFirstButtonReturn {
                let password = passwordField.stringValue
                let passwordManager = PasswordManager()

                if passwordManager.verifyPassword(password) {
                    // Password correct, launch the app
                    if let appURL = app.bundleURL {
                        NSWorkspace.shared.openApplication(at: appURL, configuration: NSWorkspace.OpenConfiguration())
                    }
                } else {
                    // Wrong password
                    let errorAlert = NSAlert()
                    errorAlert.messageText = "Incorrect Password"
                    errorAlert.informativeText = "The password you entered is incorrect."
                    errorAlert.alertStyle = .critical
                    errorAlert.runModal()
                }
            }
        }
    }

    func addLockedApp(bundleIdentifier: String, name: String) {
        lockedApps.insert(bundleIdentifier)
        lockedAppNames[bundleIdentifier] = name
    }

    func removeLockedApp(bundleIdentifier: String) {
        lockedApps.remove(bundleIdentifier)
        lockedAppNames.removeValue(forKey: bundleIdentifier)
    }

    func isAppLocked(bundleIdentifier: String) -> Bool {
        return lockedApps.contains(bundleIdentifier)
    }
}
