//
//  BarButton.ViewModel.swift
//  AndroBar
//

import GSCore
import SwiftUI

extension BarButton {
    struct Icon {
        let image: UIImage
        /// Whether the icon takes the bar's tint, rather than keeping its own colours.
        var isTinted = true
        /// Size relative to the space available for the icon.
        var scale: CGFloat = 1
    }

    struct ViewModel {
        let icon: Icon?
        let useRipple: Bool

        private let item: Settings.BarItem
        private let action: Settings.ButtonAction
        private let hapticStyle: Settings.HapticStyle

        init(item: Settings.BarItem, settings: Settings = PreferenceManager.shared.settings) {
            self.item = item
            action = settings.buttons.actions[item] ?? .none
            hapticStyle = settings.behaviour.hapticStyle
            useRipple = settings.behaviour.useRipple
            icon = IconCache.shared.icon(for: item) {
                Self.makeIcon(item: item, action: settings.buttons.actions[item] ?? .none, settings: settings)
            }
        }

        func activate() {
            guard action != .none else { return }
            if let style = hapticStyle.feedbackStyle {
                HapticManager.playHaptic(style)
            }
            ActionService().perform(action, for: item)
        }
    }
}

// MARK: - Icons

private extension BarButton.ViewModel {
    static func makeIcon(
        item: Settings.BarItem,
        action: Settings.ButtonAction,
        settings: Settings
    ) -> BarButton.Icon? {
        let placeholder = UIImage(systemName: "questionmark.app.fill")

        if let imageName = item.themeImageName {
            let image = UIImage(contentsOfFile: settings.appearance.themePath + imageName)
            return (image ?? placeholder).map {
                .init(image: $0, isTinted: image == nil || !settings.appearance.useOriginalImage)
            }
        }

        guard action != .none else { return nil }

        if settings.appearance.dotIcons {
            return UIImage(systemName: "circle.fill").map { .init(image: $0, scale: 0.4) }
        }

        if action == .openApplication {
            let image = settings.buttons.apps[item].flatMap { UIImage.icon(bundleIdentifier: $0) }
            return (image ?? placeholder).map { .init(image: $0, isTinted: image == nil) }
        }

        return action.systemImageName
            .flatMap { UIImage(systemName: $0) }
            .map { .init(image: $0) }
    }
}

/// Icons only change with preferences, which need a respring, so load each one once.
private final class IconCache {
    static let shared = IconCache()
    private var icons: [Settings.BarItem: BarButton.Icon?] = [:]

    func icon(for item: Settings.BarItem, make: () -> BarButton.Icon?) -> BarButton.Icon? {
        if let cached = icons[item] { return cached }
        let icon = make()
        icons.updateValue(icon, forKey: item)
        return icon
    }
}
