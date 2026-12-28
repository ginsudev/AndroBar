//
//  Bundle+AndroBar.swift
//  AndroBarPrefs
//

import Foundation
import GSCore

extension Bundle {
    static var androBar: Bundle {
        Bundle(path: "/Library/PreferenceBundles/AndroBarPrefs.bundle/".rootify)!
    }
}
