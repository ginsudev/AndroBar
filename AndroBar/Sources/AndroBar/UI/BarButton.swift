//
//  BarButton.swift
//  AndroBar
//

import UIKit

final class BarButton: UIControl {
    var iconTransform: CGAffineTransform {
        get { imageView.transform }
        set { imageView.transform = newValue }
    }

    private let item: Settings.BarItem
    private let action: Settings.ButtonAction
    private let hapticStyle: Settings.HapticStyle
    private let useRipple: Bool
    private let imageView = UIImageView()

    init(item: Settings.BarItem, settings: Settings) {
        self.item = item
        action = settings.buttons.actions[item] ?? .none
        hapticStyle = settings.behaviour.hapticStyle
        useRipple = settings.behaviour.useRipple
        super.init(frame: .zero)

        let height = settings.appearance.barHeight
        layer.cornerRadius = height / 2
        clipsToBounds = true
        isAccessibilityElement = true
        accessibilityTraits = .button

        if let icon = BarIcon(item: item, action: action, settings: settings) {
            addImageView(icon: icon, height: height * 0.5 * icon.scale)
            imageView.tintColor = settings.buttons.colours[item] ?? .white
        } else {
            isEnabled = false
        }

        addTarget(self, action: #selector(activate), for: .touchUpInside)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func beginTracking(_ touch: UITouch, with event: UIEvent?) -> Bool {
        if useRipple {
            showRipple(at: touch.location(in: self))
        }
        return super.beginTracking(touch, with: event)
    }
}

private extension BarButton {
    func addImageView(icon: BarIcon, height: CGFloat) {
        imageView.image = icon.image.withRenderingMode(icon.isTinted ? .alwaysTemplate : .alwaysOriginal)
        imageView.contentMode = .scaleAspectFit
        imageView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(imageView)

        // Match the image's shape, so that a wide icon shrinks to fit its button.
        let size = icon.image.size
        let preferredHeight = imageView.heightAnchor.constraint(equalToConstant: height)
        preferredHeight.priority = .defaultHigh
        imageView.setContentHuggingPriority(.defaultLow, for: .vertical)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        imageView.setContentCompressionResistancePriority(.defaultLow, for: .vertical)

        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: centerYAnchor),
            imageView.widthAnchor.constraint(lessThanOrEqualTo: widthAnchor),
            imageView.widthAnchor.constraint(
                equalTo: imageView.heightAnchor,
                multiplier: size.height > 0 && size.width > 0 ? size.width / size.height : 1
            ),
            preferredHeight
        ])
    }

    @objc func activate() {
        guard action != .none else { return }
        if let style = hapticStyle.feedbackStyle {
            HapticManager.playHaptic(style)
        }
        ActionService().perform(action, for: item)
    }

    /// Draws a circle that expands from where the button was touched, then fades out.
    func showRipple(at point: CGPoint) {
        let diameter = bounds.width * 2
        let ripple = UIView(frame: CGRect(x: 0, y: 0, width: diameter, height: diameter))
        ripple.center = point
        ripple.backgroundColor = .lightGray.withAlphaComponent(0.2)
        ripple.layer.cornerRadius = diameter / 2
        ripple.isUserInteractionEnabled = false
        ripple.transform = CGAffineTransform(scaleX: 0.001, y: 0.001)
        insertSubview(ripple, belowSubview: imageView)

        UIView.animate(withDuration: 0.5, delay: 0, options: [.curveEaseOut, .allowUserInteraction]) {
            ripple.transform = .identity
        } completion: { _ in
            UIView.animate(withDuration: 0.2, delay: 0, options: [.curveLinear, .allowUserInteraction]) {
                ripple.alpha = 0
            } completion: { _ in
                ripple.removeFromSuperview()
            }
        }
    }
}
