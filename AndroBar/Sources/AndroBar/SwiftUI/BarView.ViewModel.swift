//
//  BarView.ViewModel.swift
//  AndroBar
//

import Combine
import SwiftUI

extension BarView {
    final class ViewModel: ObservableObject {
        @Published private(set) var iconRotation: Angle = .zero
        @Published var isCollapsed = false

        let items: [Settings.BarItem]
        let background: Color
        let barHeight: CGFloat
        let canCollapse: Bool

        private let settings: Settings
        private var bag: Set<AnyCancellable> = []

        init(settings: Settings = PreferenceManager.shared.settings) {
            self.settings = settings
            items = settings.buttons.positions
            background = Color(settings.appearance.barColour)
            barHeight = settings.appearance.barHeight
            canCollapse = settings.behaviour.gestureMode == .showHide

            subscribe()
        }

        func tint(for item: Settings.BarItem) -> Color {
            Color(settings.buttons.colours[item] ?? .white)
        }

        func collapse() {
            BarManager.shared.collapse()
        }

        private func subscribe() {
            NotificationCenter.default.publisher(for: UIDevice.orientationDidChangeNotification)
                .receive(on: DispatchQueue.main)
                .map { _ -> Angle in
                    // The window stays in portrait, so only the icons rotate.
                    switch UIDevice.current.orientation {
                    case .landscapeLeft: return .degrees(90)
                    case .landscapeRight: return .degrees(-90)
                    case .portraitUpsideDown: return .degrees(180)
                    default: return .zero
                    }
                }
                .removeDuplicates()
                .sink { [weak self] angle in
                    withAnimation(.easeInOut(duration: 0.2)) {
                        self?.iconRotation = angle
                    }
                }
                .store(in: &bag)
        }
    }
}
