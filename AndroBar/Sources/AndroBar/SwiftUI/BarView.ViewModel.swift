//
//  BarView.ViewModel.swift
//  AndroBar
//

import Combine
import SwiftUI

extension BarView {
    final class ViewModel: ObservableObject {
        /// The brightness of the content behind the bar.
        enum Backdrop {
            case light
            case dark
        }

        @Published private(set) var background: Color
        @Published private(set) var adaptiveTint: Color = .white
        @Published private(set) var iconRotation: Angle = .zero
        @Published var isCollapsed = false

        let items: [Settings.BarItem]
        let barHeight: CGFloat
        let canCollapse: Bool

        private let settings: Settings
        private var lastAppearance: (backdrop: Backdrop, opacity: Double)?
        private var bag: Set<AnyCancellable> = []

        init(settings: Settings = PreferenceManager.shared.settings) {
            self.settings = settings
            items = settings.buttons.positions
            barHeight = settings.appearance.barHeight
            canCollapse = settings.behaviour.gestureMode == .showHide

            switch settings.appearance.colouringStyle {
            case .smart: background = .black
            case .smartTransparent: background = .clear
            case .custom: background = Color(settings.appearance.barColour)
            }

            subscribe()
        }

        /// Matches the bar to what's behind it. Does nothing when the user has chosen custom colours.
        func adapt(to backdrop: Backdrop, opacity: Double) {
            let style = settings.appearance.colouringStyle
            guard style != .custom,
                  lastAppearance?.backdrop != backdrop || lastAppearance?.opacity != opacity
            else { return }
            lastAppearance = (backdrop, opacity)

            withAnimation(.easeInOut(duration: 0.3)) {
                adaptiveTint = backdrop == .light ? .black : .white
                if style == .smart {
                    background = (backdrop == .light ? Color.white : Color.black).opacity(opacity)
                }
            }
        }

        func tint(for item: Settings.BarItem) -> Color {
            guard settings.appearance.colouringStyle == .custom else { return adaptiveTint }
            return Color(settings.buttons.colours[item] ?? .white)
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
