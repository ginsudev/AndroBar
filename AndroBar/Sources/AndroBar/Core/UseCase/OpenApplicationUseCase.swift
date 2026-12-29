//
//  OpenApplicationUseCase.swift
//  AndroBar
//

import GSCore

/// Opens the app that the user picked for a button.
struct OpenApplicationUseCase {
    func callAsFunction(for item: Settings.BarItem) {
        guard let identifier = PreferenceManager.shared.settings.buttons.apps[item] else { return }
        ApplicationService().open(app: .custom(identifier))
    }
}
