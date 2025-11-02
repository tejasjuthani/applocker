//
//  InstalledApp.swift
//  AppLocker
//
//  Model representing an installed macOS application
//

import Foundation
import AppKit

struct InstalledApp: Identifiable, Codable, Hashable {
    let id: String
    let name: String
    let bundleIdentifier: String
    let path: String
    var isLocked: Bool
    let iconData: Data?

    init(name: String, bundleIdentifier: String, path: String, isLocked: Bool = false, iconData: Data? = nil) {
        self.id = bundleIdentifier
        self.name = name
        self.bundleIdentifier = bundleIdentifier
        self.path = path
        self.isLocked = isLocked
        self.iconData = iconData
    }

    // For Codable
    enum CodingKeys: String, CodingKey {
        case id, name, bundleIdentifier, path, isLocked, iconData
    }
}
