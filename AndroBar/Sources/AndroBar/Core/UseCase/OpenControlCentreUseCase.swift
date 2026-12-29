//
//  OpenControlCentreUseCase.swift
//  AndroBar
//

import AndroBarC

/// Opens Control Centre.
struct OpenControlCentreUseCase {
    func callAsFunction() {
        ControlCentreControllerResolver.resolve()?.present(animated: true, completion: nil)
    }
}
