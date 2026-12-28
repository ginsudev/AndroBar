//
//  ThemeModel.swift
//  AndroBarPrefs
//

import Foundation

/// Describes a theme's optional `info.json`.
struct ThemeInfo: Decodable {
    let name: String?
    let twitter: String?
}

struct ThemeModel: Identifiable {
    /// The theme's folder name, which is what gets saved in preferences.
    let id: String
    let name: String
    let twitter: String?
}
