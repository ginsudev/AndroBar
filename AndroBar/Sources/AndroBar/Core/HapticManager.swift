//
//  HapticManager.swift
//  AndroBar
//

import UIKit

struct HapticManager {
    static func playHaptic(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.prepare()
        generator.impactOccurred()
    }
}
