//
//  ToggleAppSwitcherUseCase.swift
//  AndroBar
//

import AndroBarC

/// Opens or closes the app switcher.
struct ToggleAppSwitcherUseCase {
    func callAsFunction() {
        AXPISystemActionHelper.sharedInstance()?.toggleAppSwitcher()
    }
}
