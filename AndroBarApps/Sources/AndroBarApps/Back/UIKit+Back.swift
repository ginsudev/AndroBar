//
//  UIKit+Back.swift
//  AndroBarApps
//

import UIKit

extension NSObject {
    /// Calls a private method if it exists. Returns whether it does.
    func androBarPerform(_ name: String, with argument: Any? = nil) -> Bool {
        let selector = Selector(name)
        guard responds(to: selector) else { return false }
        _ = perform(selector, with: argument)
        return true
    }

    func androBarFlag(_ name: String) -> Bool {
        responds(to: Selector(name)) && value(forKey: name) as? Bool == true
    }
}

extension UIView {
    func forEachSubview(_ body: (UIView) -> Void) {
        for view in subviews {
            body(view)
            view.forEachSubview(body)
        }
    }

    func firstSubview(maximumDepth: Int = .max, where matches: (UIView) -> Bool) -> UIView? {
        var level = subviews
        var depth = 1
        while !level.isEmpty, depth <= maximumDepth {
            if let match = level.first(where: matches) { return match }
            level = level.flatMap(\.subviews)
            depth += 1
        }
        return nil
    }

    /// Whether this view is on screen and takes up at least a share of another view.
    func fills(atLeast share: CGFloat, of other: UIView) -> Bool {
        guard window != nil, !isHidden, alpha > 0.01 else { return false }
        let visible = convert(bounds, to: other).intersection(other.bounds)
        guard !visible.isNull else { return false }
        return visible.width * visible.height >= other.bounds.width * other.bounds.height * share
    }
}

extension UIResponder {
    private static weak var foundResponder: UIResponder?

    /// The view being typed in. Sending an action to nobody makes UIKit deliver it there.
    static var androBarFirstResponder: UIResponder? {
        foundResponder = nil
        UIApplication.shared.sendAction(#selector(androBarFindFirstResponder), to: nil, from: nil, for: nil)
        return foundResponder
    }

    @objc private func androBarFindFirstResponder() {
        UIResponder.foundResponder = self
    }
}
