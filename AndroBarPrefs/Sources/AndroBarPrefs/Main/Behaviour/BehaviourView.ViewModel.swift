//
//  BehaviourView.ViewModel.swift
//  AndroBarPrefs
//

import Foundation

extension BehaviourView {
    /// Raw values match `Settings.BackStyle` in the tweak.
    enum BackStyle: Int, CaseIterable {
        case android = 0
        case hybrid = 1
        case lastApp = 2

        var title: String {
            switch self {
            case .android: return Copy.backAndroid
            case .hybrid: return Copy.backHybrid
            case .lastApp: return Copy.backLastApp
            }
        }

        var description: String {
            switch self {
            case .android: return Copy.backAndroidDesc
            case .hybrid: return Copy.backHybridDesc
            case .lastApp: return Copy.backLastAppDesc
            }
        }
    }

    enum HapticStyle: Int, CaseIterable {
        case none = 1
        case light = 2
        case soft = 3
        case medium = 4
        case heavy = 5
        case rigid = 6

        var title: String {
            switch self {
            case .none: return Copy.none
            case .light: return Copy.light
            case .soft: return Copy.soft
            case .medium: return Copy.medium
            case .heavy: return Copy.heavy
            case .rigid: return Copy.rigid
            }
        }
    }
}
