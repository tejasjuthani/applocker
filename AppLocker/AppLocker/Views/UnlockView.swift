//
//  UnlockView.swift
//  AppLocker
//
//  View for unlocking the app
//

import SwiftUI

struct UnlockView: View {
    @EnvironmentObject var passwordManager: PasswordManager
    @State private var password = ""
    @State private var errorMessage = ""
    @State private var showError = false
    @State private var isShaking = false

    var body: some View {
        VStack(spacing: 24) {
            Spacer()

            // Lock icon
            Image(systemName: "lock.fill")
                .resizable()
                .frame(width: 80, height: 80)
                .foregroundColor(.blue)

            // Title
            VStack(spacing: 8) {
                Text("AppLocker is Locked")
                    .font(.largeTitle)
                    .fontWeight(.bold)

                Text("Enter your master password to continue")
                    .font(.title3)
                    .foregroundColor(.gray)
            }

            // Password field
            VStack(spacing: 12) {
                SecureField("Master Password", text: $password, onCommit: unlockApp)
                    .textFieldStyle(.roundedBorder)
                    .frame(width: 300)
                    .offset(x: isShaking ? -10 : 0)

                if showError {
                    Text(errorMessage)
                        .foregroundColor(.red)
                        .font(.caption)
                }

                Button(action: unlockApp) {
                    Text("Unlock")
                        .fontWeight(.semibold)
                        .frame(width: 300)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(password.isEmpty)
            }
            .padding()

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(NSColor.windowBackgroundColor))
    }

    private func unlockApp() {
        if passwordManager.verifyPassword(password) {
            showError = false
            password = ""
        } else {
            errorMessage = "Incorrect password"
            showError = true
            password = ""

            // Shake animation
            withAnimation(.easeInOut(duration: 0.1).repeatCount(3)) {
                isShaking.toggle()
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                isShaking = false
            }
        }
    }
}
