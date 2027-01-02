//
//  OpenAppLibraryUseCase.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Opens the App Library.
struct OpenAppLibraryUseCase {
    func callAsFunction() {
        guard FrontApplicationResolver.resolve() != nil else { return open() }

        // It would open underneath the app, so go Home and wait for the app to close.
        (UIApplication.shared as? SpringBoard)?._simulateHomeButtonPress(completion: nil)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) { open() }
    }

    private func open() {
        if #available(iOS 16.0, *) {
            AXPISystemActionHelper.sharedInstance()?.toggleAppLibrary()
        } else {
            // The toggle only opens it from the iPad Dock on iOS 15, so it does nothing on iPhone.
            SBIconController.sharedInstance()?.presentLibrary(animated: true, completion: nil)
        }
    }
}
