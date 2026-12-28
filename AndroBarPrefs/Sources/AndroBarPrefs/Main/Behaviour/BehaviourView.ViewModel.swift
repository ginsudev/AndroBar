//
//  BehaviourView.ViewModel.swift
//  AndroBarPrefs
//

import Foundation

extension BehaviourView {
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

    enum GestureMode: Int, CaseIterable {
        case stock = 1
        case showHide = 2
        case nothing = 3

        var title: String {
            switch self {
            case .stock: return Copy.stock
            case .showHide: return Copy.swipeToHide
            case .nothing: return Copy.nothing
            }
        }
    }
}
