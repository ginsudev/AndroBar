//
//  BarIcon.swift
//  AndroBar
//

import GSCore
import UIKit

struct BarIcon {
    let image: UIImage
    /// Whether the icon takes the button's colour, rather than keeping its own.
    var isTinted = true
    /// Size relative to the space available for the icon.
    var scale: CGFloat = 1
}

extension BarIcon {
    /// Returns nil if the button has nothing to do.
    init?(item: Settings.BarItem, action: Settings.ButtonAction, settings: Settings) {
        guard let icon = Self.make(item: item, action: action, settings: settings) else { return nil }
        self = icon
    }

    private static func make(
        item: Settings.BarItem,
        action: Settings.ButtonAction,
        settings: Settings
    ) -> BarIcon? {
        let placeholder = symbol("questionmark.app.fill", settings: settings)

        if let imageName = item.themeImageName {
            let image = UIImage(contentsOfFile: settings.appearance.themePath + imageName)
            return (image ?? placeholder).map {
                .init(image: $0, isTinted: image == nil || !settings.appearance.useOriginalImage)
            }
        }

        guard action != .none else { return nil }

        if settings.appearance.dotIcons {
            return symbol("circle.fill", settings: settings).map { .init(image: $0, scale: 0.4) }
        }

        if action == .openApplication {
            let image = settings.buttons.apps[item].flatMap { UIImage.icon(bundleIdentifier: $0) }
            return (image ?? placeholder).map { .init(image: $0, isTinted: image == nil) }
        }

        return action.systemImageName
            .flatMap { symbol($0, settings: settings) }
            .map { .init(image: $0) }
    }

    /// Loads a symbol without the space around it, so that it fills its button like a theme's images do.
    private static func symbol(_ name: String, settings: Settings) -> UIImage? {
        let configuration = UIImage.SymbolConfiguration(pointSize: settings.appearance.barHeight)
        guard let symbol = UIImage(systemName: name, withConfiguration: configuration) else { return nil }
        return symbol.cgImage.map { UIImage(cgImage: $0, scale: symbol.scale, orientation: .up) } ?? symbol
    }
}
