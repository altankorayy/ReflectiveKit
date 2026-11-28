//
//  UIKitSectionScenes.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import UIKit

@MainActor
private func column(_ views: [UIView], height: CGFloat, spacing: CGFloat, in container: UIView) {
    let stack = UIStackView(arrangedSubviews: views)
    stack.axis = .vertical
    stack.spacing = spacing
    stack.distribution = .fillEqually
    stack.translatesAutoresizingMaskIntoConstraints = false
    container.addSubview(stack)
    let preferred = views.map { view in
        let constraint = view.heightAnchor.constraint(equalToConstant: height)
        constraint.priority = .defaultHigh
        return constraint
    }
    NSLayoutConstraint.activate(preferred + [
        stack.leadingAnchor.constraint(equalTo: container.leadingAnchor),
        stack.trailingAnchor.constraint(equalTo: container.trailingAnchor),
        stack.centerYAnchor.constraint(equalTo: container.centerYAnchor),
        stack.topAnchor.constraint(greaterThanOrEqualTo: container.topAnchor),
        stack.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor)
    ])
}

// MARK: - Corners

final class UIKitSectionCornersScene: UIView {

    private let tiles = [
        UIKitSectionTile(title: "Radius 12", corners: .radius(12), spokenLabel: "Tile with a corner radius of 12"),
        UIKitSectionTile(title: "Two corners", corners: .diagonal(28), spokenLabel: "Tile with two rounded corners"),
        UIKitSectionTile(title: "Capsule", corners: .capsule, spokenLabel: "Capsule tile")
    ]

    init() {
        super.init(frame: .zero)
        column(tiles, height: 76, spacing: 16, in: self)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setReflecting(_ isReflecting: Bool) {
        for tile in tiles {
            if isReflecting {
                tile.addReflection(V2Reflection.glass)
            } else {
                tile.removeReflection()
            }
        }
    }
}
