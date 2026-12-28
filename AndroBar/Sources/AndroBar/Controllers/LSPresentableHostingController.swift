//
//  LSPresentableHostingController.swift
//  AndroBar
//

import AndroBarC
import SwiftUI

final class LSPresentableHostingController<Content: View>: UIHostingController<Content> {
    override func _canShowWhileLocked() -> Bool { true }
}
