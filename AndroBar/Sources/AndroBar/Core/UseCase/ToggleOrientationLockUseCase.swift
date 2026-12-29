//
//  ToggleOrientationLockUseCase.swift
//  AndroBar
//

import AndroBarC

/// Locks or unlocks the screen's rotation.
struct ToggleOrientationLockUseCase {
    func callAsFunction() {
        guard let manager = SBOrientationLockManager.sharedInstance() else { return }
        manager.isUserLocked() ? manager.unlock() : manager.lock()
    }
}
