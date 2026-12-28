//
//  RippleEffect.swift
//  AndroBar
//

import SwiftUI

extension View {
    @ViewBuilder
    func ripple(isEnabled: Bool) -> some View {
        if isEnabled {
            modifier(RippleEffect())
        } else {
            self
        }
    }
}

/// Draws a circle that expands from where the view was touched, then fades out.
private struct RippleEffect: ViewModifier {
    private struct Ripple: Identifiable {
        let id = UUID()
        let origin: CGPoint
    }

    @State private var ripples: [Ripple] = []
    @GestureState private var isTouching = false

    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { proxy in
                    ForEach(ripples) { ripple in
                        RippleCircle(diameter: proxy.size.width * 2)
                            .position(ripple.origin)
                    }
                }
                .allowsHitTesting(false)
            )
            .simultaneousGesture(
                DragGesture(minimumDistance: 0)
                    .updating($isTouching) { value, isTouching, _ in
                        guard !isTouching else { return }
                        isTouching = true
                        let origin = value.startLocation
                        DispatchQueue.main.async { add(at: origin) }
                    }
            )
    }

    private func add(at origin: CGPoint) {
        let ripple = Ripple(origin: origin)
        ripples.append(ripple)
        DispatchQueue.main.asyncAfter(deadline: .now() + RippleCircle.totalDuration) {
            ripples.removeAll { $0.id == ripple.id }
        }
    }
}

private struct RippleCircle: View {
    private static let expandDuration = 0.5
    private static let fadeDuration = 0.2
    static let totalDuration = expandDuration + fadeDuration

    let diameter: CGFloat

    @State private var isExpanded = false
    @State private var isFaded = false

    var body: some View {
        Circle()
            .fill(Color(.lightGray).opacity(0.2))
            .frame(width: diameter, height: diameter)
            .scaleEffect(isExpanded ? 1 : 0.001)
            .opacity(isFaded ? 0 : 1)
            .onAppear {
                withAnimation(.easeOut(duration: Self.expandDuration)) {
                    isExpanded = true
                }
                withAnimation(.linear(duration: Self.fadeDuration).delay(Self.expandDuration)) {
                    isFaded = true
                }
            }
    }
}
