//
//  PasswordManager.swift
//  AppLocker
//
//  Manages password storage and verification using Keychain
//

import Foundation
import Security
import SwiftUI

class PasswordManager: ObservableObject {
    @Published var isPasswordSet: Bool = false
    @Published var isUnlocked: Bool = false

    private let service = "com.applocker.masterpassword"
    private let account = "masterPassword"

    init() {
        checkPasswordExists()
    }

    func checkPasswordExists() {
        isPasswordSet = getPassword() != nil
    }

    func setPassword(_ password: String) -> Bool {
        // Delete existing password if any
        deletePassword()

        // Save new password
        let passwordData = password.data(using: .utf8)!

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: passwordData,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlocked
        ]

        let status = SecItemAdd(query as CFDictionary, nil)

        if status == errSecSuccess {
            isPasswordSet = true
            isUnlocked = true
            return true
        }

        return false
    }

    func verifyPassword(_ password: String) -> Bool {
        guard let storedPassword = getPassword() else {
            return false
        }

        let isValid = storedPassword == password
        if isValid {
            isUnlocked = true
        }
        return isValid
    }

    func changePassword(oldPassword: String, newPassword: String) -> Bool {
        guard verifyPassword(oldPassword) else {
            return false
        }

        return setPassword(newPassword)
    }

    func lock() {
        isUnlocked = false
    }

    private func getPassword() -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)

        guard status == errSecSuccess,
              let passwordData = result as? Data,
              let password = String(data: passwordData, encoding: .utf8) else {
            return nil
        }

        return password
    }

    private func deletePassword() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]

        SecItemDelete(query as CFDictionary)
    }

    func resetPassword() {
        deletePassword()
        isPasswordSet = false
        isUnlocked = false
    }
}
