//
//  BarViewController.swift
//  AndroBar
//

import AndroBarC
import Combine
import UIKit

final class BarViewController: SBFTouchPassThroughViewController {
    private let viewModel = BarManager.shared.viewModel
    private lazy var hostingController = LSPresentableHostingController(rootView: BarView(viewModel: viewModel))
    private var bag: Set<AnyCancellable> = []

    var barFrame: CGRect { hostingController.view.frame }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }

    override func _canShowWhileLocked() -> Bool { true }

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let barView = hostingController.view else { return }
        barView.backgroundColor = .clear
        barView.translatesAutoresizingMaskIntoConstraints = false
        addChild(hostingController)
        view.addSubview(barView)
        hostingController.didMove(toParent: self)

        // Only cover the bar itself, so that touches anywhere else pass through to what's underneath.
        NSLayoutConstraint.activate([
            barView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            barView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            barView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            barView.heightAnchor.constraint(equalToConstant: viewModel.barHeight + BarShape.cornerHeight)
        ])

        viewModel.$isCollapsed
            .sink { [weak barView] in barView?.isHidden = $0 }
            .store(in: &bag)
    }
}
