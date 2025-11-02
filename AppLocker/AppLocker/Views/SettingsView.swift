//
//  SettingsView.swift
//  AppLocker
//
//  Settings view for changing password
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var passwordManager: PasswordManager

    @State private var oldPassword = ""
    @State private var newPassword = ""
    @State private var confirmPassword = ""
    @State private var errorMessage = ""
    @State private var successMessage = ""
    @State private var showError = false
    @State private var showSuccess = false

    var body: some View {
        Form {
            Section(header: Text("Change Master Password")) {
                SecureField("Current Password", text: $oldPassword)
                SecureField("New Password", text: $newPassword)
                SecureField("Confirm New Password", text: $confirmPassword)

                if showError {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }

                if showSuccess {
                    Text(successMessage)
                        .foregroundColor(.green)
                        .font(.caption)
                }

                HStack {
                    Button("Change Password") {
                        changePassword()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(oldPassword.isEmpty || newPassword.isEmpty || confirmPassword.isEmpty)

                    Button("Cancel") {
                        resetFields()
                    }
                    .buttonStyle(.bordered)
                }
            }

            Section(header: Text("Danger Zone")) {
                Button("Reset Password") {
                    resetPasswordConfirmation()
                }
                .foregroundColor(.red)
            }
        }
        .formStyle(.grouped)
        .frame(width: 500, height: 300)
    }

    private func changePassword() {
        showError = false
        showSuccess = false

        guard newPassword.count >= 4 else {
            errorMessage = "New password must be at least 4 characters"
            showError = true
            return
        }

        guard newPassword == confirmPassword else {
            errorMessage = "New passwords do not match"
            showError = true
            return
        }

        if passwordManager.changePassword(oldPassword: oldPassword, newPassword: newPassword) {
            successMessage = "Password changed successfully"
            showSuccess = true
            resetFields()
        } else {
            errorMessage = "Current password is incorrect"
            showError = true
        }
    }

    private func resetFields() {
        oldPassword = ""
        newPassword = ""
        confirmPassword = ""
        showError = false
        showSuccess = false
    }

    private func resetPasswordConfirmation() {
        let alert = NSAlert()
        alert.messageText = "Reset Password"
        alert.informativeText = "This will delete your master password. You will need to set a new one. All locked apps will be unlocked."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Reset")
        alert.addButton(withTitle: "Cancel")

        let response = alert.runModal()

        if response == .alertFirstButtonReturn {
            passwordManager.resetPassword()
            resetFields()
        }
    }
}
