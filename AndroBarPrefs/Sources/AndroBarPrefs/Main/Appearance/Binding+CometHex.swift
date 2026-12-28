//
//  Binding+CometHex.swift
//  AndroBarPrefs
//

import SwiftUI

extension Binding where Value == String {
    /// Lets Comet's `HexColorPicker` show a translucent colour it saved earlier.
    ///
    /// The picker saves RRGGBBAA but reads 8 digits as AARRGGBB, so only the value it reads is reordered.
    /// The saved string stays in Comet's own format, which the tweak reads with `UIColor(cometHex:)`.
    var cometHex: Binding<String> {
        .init(
            get: {
                let hex = wrappedValue
                return hex.count == 8 ? String(hex.suffix(2) + hex.prefix(6)) : hex
            },
            set: { wrappedValue = $0 }
        )
    }
}
