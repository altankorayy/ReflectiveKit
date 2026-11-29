//
//  UIKitSectionController.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import UIKit

final class UIKitSectionController: UIViewController {

    private var isReflecting: Bool
    private let corners = UIKitSectionCornersScene()

    init(isReflecting: Bool) {
        self.isReflecting = isReflecting
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .black
        view.overrideUserInterfaceStyle = .dark
        view.maximumContentSizeCategory = .accessibilityMedium
        corners.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(corners)
        NSLayoutConstraint.activate([
            corners.topAnchor.constraint(equalTo: view.topAnchor, constant: 20),
            corners.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -20),
            corners.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            corners.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
        corners.setReflecting(isReflecting)
    }

    func update(isReflecting newReflecting: Bool) {
        guard newReflecting != isReflecting else { return }
        isReflecting = newReflecting
        guard isViewLoaded else { return }
        corners.setReflecting(isReflecting)
    }
}
