//
//  ToggleFlashlightUseCase.swift
//  AndroBar
//

import AVFoundation

/// Turns the flashlight on or off.
struct ToggleFlashlightUseCase {
    func callAsFunction() {
        guard let device = AVCaptureDevice.default(for: .video),
              device.isTorchAvailable,
              device.isTorchModeSupported(.on),
              (try? device.lockForConfiguration()) != nil
        else { return }

        device.torchMode = device.isTorchActive ? .off : .on
        device.unlockForConfiguration()
    }
}
