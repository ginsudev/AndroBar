//
//  BarView.swift
//  AndroBar
//

import SwiftUI

struct BarView: View {
    @ObservedObject var viewModel: ViewModel

    var body: some View {
        // The buttons can be taller than the space above the home indicator, and a view that doesn't
        // fit can't extend into the safe area. The flexible background can, so it sets the size.
        viewModel.background
            .overlay(buttons, alignment: .bottom)
            .clipShape(BarShape())
            .contentShape(BarShape())
            .highPriorityGesture(collapseGesture, including: viewModel.canCollapse ? .all : .subviews)
            .ignoresSafeArea()
    }

    private var buttons: some View {
        HStack(spacing: 0) {
            ForEach(viewModel.items) { item in
                BarButton(
                    viewModel: .init(item: item),
                    tint: viewModel.tint(for: item),
                    rotation: viewModel.iconRotation,
                    height: viewModel.barHeight
                )
            }
        }
    }

    private var collapseGesture: some Gesture {
        DragGesture(minimumDistance: 15)
            .onEnded { value in
                guard value.translation.height < 0,
                      abs(value.translation.height) > abs(value.translation.width)
                else { return }
                viewModel.collapse()
            }
    }
}
