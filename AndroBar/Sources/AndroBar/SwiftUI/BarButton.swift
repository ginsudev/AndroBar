//
//  BarButton.swift
//  AndroBar
//

import SwiftUI

struct BarButton: View {
    let viewModel: ViewModel
    let tint: Color
    let rotation: Angle
    let height: CGFloat

    var body: some View {
        Button(action: viewModel.activate) {
            icon
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .contentShape(Rectangle())
        }
        .buttonStyle(PlainStyle())
        .ripple(isEnabled: viewModel.useRipple && viewModel.icon != nil)
        .clipShape(RoundedRectangle(cornerRadius: height / 2))
        .disabled(viewModel.icon == nil)
    }

    @ViewBuilder
    private var icon: some View {
        if let icon = viewModel.icon {
            Image(uiImage: icon.image)
                .renderingMode(icon.isTinted ? .template : .original)
                .resizable()
                .scaledToFit()
                .frame(height: height * 0.5 * icon.scale)
                .foregroundColor(tint)
                .rotationEffect(rotation)
        } else {
            Color.clear
        }
    }
}

/// Removes the default pressed state, as the ripple is the feedback.
private struct PlainStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
