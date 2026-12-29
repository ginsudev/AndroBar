//
//  OpenSpotlightUseCase.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Opens Spotlight.
struct OpenSpotlightUseCase {
    func callAsFunction() {
        guard FrontApplicationResolver.resolve() != nil else { return open() }

        // It would open underneath the app, so go Home and wait for the app to close.
        (UIApplication.shared as? SpringBoard)?._simulateHomeButtonPress(completion: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { open() }
    }

    private func open() {
        guard let controller = HomeScreenControllerResolver.resolve() else { return }
        controller.handleSpotlightPresentation(fromViewController: controller.iconManager)
    }
}
