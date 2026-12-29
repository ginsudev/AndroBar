//
//  BarView.swift
//  AndroBar
//

import UIKit

/// The bar's background and its row of buttons.
final class BarView: UIView {
    private let buttons: [BarButton]
    private let shape = CAShapeLayer()
    private var orientationObserver: NSObjectProtocol?

    init(settings: Settings) {
        buttons = settings.buttons.positions.map { BarButton(item: $0, settings: settings) }
        super.init(frame: .zero)

        backgroundColor = settings.appearance.barColour
        layer.mask = shape
        addButtons(height: settings.appearance.barHeight)

        orientationObserver = NotificationCenter.default.addObserver(
            forName: UIDevice.orientationDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.rotateIcons()
        }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    deinit {
        orientationObserver.map(NotificationCenter.default.removeObserver)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        shape.path = UIBezierPath.bar(in: bounds).cgPath
    }

    /// Lets touches through between the curved corners.
    override func point(inside point: CGPoint, with event: UIEvent?) -> Bool {
        shape.path?.contains(point) ?? false
    }
}

private extension BarView {
    func addButtons(height: CGFloat) {
        let stackView = UIStackView(arrangedSubviews: buttons)
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: leadingAnchor),
            stackView.trailingAnchor.constraint(equalTo: trailingAnchor),
            stackView.bottomAnchor.constraint(equalTo: bottomAnchor),
            stackView.heightAnchor.constraint(equalToConstant: height)
        ])
    }

    /// The window stays in portrait, so only the icons rotate.
    func rotateIcons() {
        let angle: CGFloat
        switch UIDevice.current.orientation {
        case .landscapeLeft: angle = .pi / 2
        case .landscapeRight: angle = -.pi / 2
        case .portraitUpsideDown: angle = .pi
        default: angle = 0
        }

        UIView.animate(withDuration: 0.2) {
            self.buttons.forEach { $0.iconTransform = CGAffineTransform(rotationAngle: angle) }
        }
    }
}
