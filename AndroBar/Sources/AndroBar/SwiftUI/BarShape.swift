//
//  BarShape.swift
//  AndroBar
//

import SwiftUI

/// The bar's outline. The top corners curve up the screen edges, so content above looks rounded off.
struct BarShape: Shape {
    static let cornerHeight: CGFloat = 15
    private static let cornerWidth: CGFloat = 12

    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
            path.addCurve(
                to: CGPoint(x: rect.maxX - Self.cornerWidth, y: rect.minY + Self.cornerHeight),
                control1: CGPoint(x: rect.maxX, y: rect.minY),
                control2: CGPoint(x: rect.maxX, y: rect.minY + 12.5)
            )
            path.addLine(to: CGPoint(x: rect.minX + Self.cornerWidth, y: rect.minY + Self.cornerHeight))
            path.addCurve(
                to: CGPoint(x: rect.minX, y: rect.minY),
                control1: CGPoint(x: rect.minX, y: rect.minY + 12.5),
                control2: CGPoint(x: rect.minX, y: rect.minY)
            )
            path.closeSubpath()
        }
    }
}
