//
//  UIColor+CometHex.swift
//  AndroBar
//

import Comet
import UIKit

extension UIColor {
    /// Creates a colour from a string saved by Comet's `HexColorPicker`.
    ///
    /// Comet saves translucent colours as RRGGBBAA, but its `UIColor(hex:)` reads 8 digits as AARRGGBB.
    convenience init(cometHex hex: String) {
        self.init(hex: hex.count == 8 ? String(hex.suffix(2) + hex.prefix(6)) : hex)
    }
}
