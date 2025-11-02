//
//  PasswordSetupView.swift
//  AppLocker
//
//  View for setting up the master password
//

import SwiftUI

struct PasswordSetupView: View {
    @EnvironmentObject var passwordManager: PasswordManager
    @Binding var showingPasswordSetup: Bool

    @State private var password = ""
    @State private var confirmPassword = ""
    @State private var errorMessage = ""
    @State private var showError = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Icon
            Image(systemName: "lock.shield.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(.blue)

            // Title
            VStack(spacing: 8) {
                Text("Welcome to AppLocker")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Set up a master password to protect your apps")
                    .font(.title3)
                    .foregroundColor(.gray)
            }

            // Password fields
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Master Password")
                        .font(.headline)
                    SecureField("Enter password", text: $password)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 300)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text("Confirm Password")
                        .font(.headline)
                    SecureField("Re-enter password", text: $confirmPassword)
                        .textFieldStyle(.roundedBorder)
                        .frame(width: 300)
                }

                if showError {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }

                Button(action: setupPassword) {
                    Text("Set Password")
                        .fontWeight(.semibold)
                        .frame(width: 300)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(password.isEmpty || confirmPassword.isEmpty)
            }
            .padding()

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(NSColor.windowBackgroundColor))
    }

    private func setupPassword() {
        // Validate passwords
        guard password.count >= 4 else {
            errorMessage = "Password must be at least 4 characters"
            showError = true
            return
        }

        guard password == confirmPassword else {
            errorMessage = "Passwords do not match"
            showError = true
            return
        }

        // Set password
        if passwordManager.setPassword(password) {
            showError = false
            showingPasswordSetup = false
        } else {
            errorMessage = "Failed to set password. Please try again."
            showError = true
        }
    }
}
