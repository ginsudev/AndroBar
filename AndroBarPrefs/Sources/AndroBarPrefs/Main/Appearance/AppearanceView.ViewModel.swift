//
//  AppearanceView.ViewModel.swift
//  AndroBarPrefs
//

import Foundation

extension AppearanceView {
    enum ColouringStyle: Int, CaseIterable {
        case smart = 1
        case smartTransparent = 2
        case custom = 3

        var title: String {
            switch self {
            case .smart: return Copy.smart
            case .smartTransparent: return Copy.smartTransparent
            case .custom: return Copy.custom
            }
        }
    }
}
