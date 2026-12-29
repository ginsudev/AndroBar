//
//  BarViewController.swift
//  AndroBar
//

import AndroBarC
import UIKit

final class BarViewController: SBFTouchPassThroughViewController {
    private let settings = PreferenceManager.shared.settings
    private lazy var barView = BarView(settings: settings)

    var isBarHidden: Bool {
        get { barView.isHidden }
        set { barView.isHidden = newValue }
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    override func _canShowWhileLocked() -> Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()

        barView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(barView)

        // Only cover the bar itself, so that touches anywhere else pass through to what's underneath.
        NSLayoutConstraint.activate([
            barView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            barView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            barView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            barView.heightAnchor.constraint(
                equalToConstant: settings.appearance.barHeight + UIBezierPath.barCornerHeight
            )
        ])
    }
}
