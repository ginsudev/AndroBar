//
//  HomeUseCase.swift
//  AndroBar
//

import AndroBarC
import UIKit

/// Does what pressing the Home button does.
struct HomeUseCase {
    func callAsFunction() {
        (UIApplication.shared as? SpringBoard)?._simulateHomeButtonPress(completion: nil)
    }
}
