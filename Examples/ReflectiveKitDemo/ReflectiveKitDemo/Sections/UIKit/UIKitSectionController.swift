//
//  UIKitSectionController.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import UIKit

final class UIKitSectionController: UIViewController {

    private var isReflecting: Bool
    private let plate = UIKitSectionPlate(first: .jade, second: .ultramarine)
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
        plate.translatesAutoresizingMaskIntoConstraints = false
        corners.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(plate)
        view.addSubview(corners)
        let plateHeight = plate.heightAnchor.constraint(equalToConstant: 316)
        plateHeight.priority = .defaultHigh
        NSLayoutConstraint.activate([
            plateHeight,
            plate.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            plate.topAnchor.constraint(greaterThanOrEqualTo: view.topAnchor, constant: 20),
            plate.bottomAnchor.constraint(lessThanOrEqualTo: view.bottomAnchor, constant: -20),
            plate.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 28),
            plate.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -28),
            corners.topAnchor.constraint(equalTo: plate.topAnchor, constant: 28),
            corners.bottomAnchor.constraint(equalTo: plate.bottomAnchor, constant: -28),
            corners.leadingAnchor.constraint(equalTo: plate.leadingAnchor, constant: 24),
            corners.trailingAnchor.constraint(equalTo: plate.trailingAnchor, constant: -24)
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
