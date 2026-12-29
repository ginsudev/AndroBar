//
//  UIBezierPath+Bar.swift
//  AndroBar
//

import UIKit

extension UIBezierPath {
    static let barCornerHeight: CGFloat = 15
    private static let barCornerWidth: CGFloat = 12

    /// The bar's outline. The top corners curve up the screen edges, so content above looks rounded off.
    static func bar(in rect: CGRect) -> UIBezierPath {
        let path = UIBezierPath()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addCurve(
            to: CGPoint(x: rect.maxX - barCornerWidth, y: rect.minY + barCornerHeight),
            controlPoint1: CGPoint(x: rect.maxX, y: rect.minY),
            controlPoint2: CGPoint(x: rect.maxX, y: rect.minY + 12.5)
        )
        path.addLine(to: CGPoint(x: rect.minX + barCornerWidth, y: rect.minY + barCornerHeight))
        path.addCurve(
            to: CGPoint(x: rect.minX, y: rect.minY),
            controlPoint1: CGPoint(x: rect.minX, y: rect.minY + 12.5),
            controlPoint2: CGPoint(x: rect.minX, y: rect.minY)
        )
        path.close()
        return path
    }
}
