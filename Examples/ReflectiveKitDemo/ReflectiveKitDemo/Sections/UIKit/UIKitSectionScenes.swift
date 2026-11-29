//
//  UIKitSectionScenes.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI
import UIKit

// MARK: - Corners

final class UIKitSectionCornersScene: UIView {

    private static let tileHeight: CGFloat = 76
    private static let tileSpacing: CGFloat = 16
    private static let lightGap: CGFloat = 10
    private static let lightDepth: CGFloat = 44
    private static let sideLightWidth: CGFloat = 48

    private let tiles = [
        UIKitSectionTile(title: "Radius 12", corners: .radius(12), spokenLabel: "Tile with a corner radius of 12"),
        UIKitSectionTile(title: "Two corners", corners: .diagonal(28), spokenLabel: "Tile with two rounded corners"),
        UIKitSectionTile(title: "Capsule", corners: .capsule, spokenLabel: "Capsule tile")
    ]
    private let edges: [Edge.Set] = [.top, .trailing, .bottom]
    private let topLight = UIKitSectionLight(hue: .jade)
    private let sideLight = UIKitSectionLight(hue: .ultramarine)
    private let bottomLight = UIKitSectionLight(hue: .jade)

    init() {
        super.init(frame: .zero)
        for view in [topLight, sideLight, bottomLight] + tiles {
            view.translatesAutoresizingMaskIntoConstraints = false
            addSubview(view)
        }
        NSLayoutConstraint.activate(verticalConstraints() + horizontalConstraints())
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func setReflecting(_ isReflecting: Bool) {
        for (tile, edge) in zip(tiles, edges) {
            if isReflecting {
                tile.addReflection(V2Reflection.glass.edges(edge))
            } else {
                tile.removeReflection()
            }
        }
    }

    private func verticalConstraints() -> [NSLayoutConstraint] {
        let heights = tiles.map { tile in
            let constraint = tile.heightAnchor.constraint(equalToConstant: Self.tileHeight)
            constraint.priority = .defaultHigh
            return constraint
        }
        return heights + [
            tiles[1].heightAnchor.constraint(equalTo: tiles[0].heightAnchor),
            tiles[2].heightAnchor.constraint(equalTo: tiles[0].heightAnchor),
            topLight.heightAnchor.constraint(equalToConstant: Self.lightDepth),
            bottomLight.heightAnchor.constraint(equalToConstant: Self.lightDepth),
            topLight.topAnchor.constraint(greaterThanOrEqualTo: topAnchor),
            tiles[0].topAnchor.constraint(equalTo: topLight.bottomAnchor, constant: Self.lightGap),
            tiles[1].topAnchor.constraint(equalTo: tiles[0].bottomAnchor, constant: Self.tileSpacing),
            tiles[1].centerYAnchor.constraint(equalTo: centerYAnchor),
            tiles[2].topAnchor.constraint(equalTo: tiles[1].bottomAnchor, constant: Self.tileSpacing),
            bottomLight.topAnchor.constraint(equalTo: tiles[2].bottomAnchor, constant: Self.lightGap),
            bottomLight.bottomAnchor.constraint(lessThanOrEqualTo: bottomAnchor),
            sideLight.topAnchor.constraint(equalTo: tiles[1].topAnchor),
            sideLight.bottomAnchor.constraint(equalTo: tiles[1].bottomAnchor)
        ]
    }

    private func horizontalConstraints() -> [NSLayoutConstraint] {
        let fullWidth = [topLight, tiles[0], tiles[2], bottomLight].flatMap { view in
            [
                view.leadingAnchor.constraint(equalTo: leadingAnchor),
                view.trailingAnchor.constraint(equalTo: trailingAnchor)
            ]
        }
        return fullWidth + [
            tiles[1].leadingAnchor.constraint(equalTo: leadingAnchor),
            sideLight.leadingAnchor.constraint(equalTo: tiles[1].trailingAnchor, constant: Self.lightGap),
            sideLight.trailingAnchor.constraint(equalTo: trailingAnchor),
            sideLight.widthAnchor.constraint(equalToConstant: Self.sideLightWidth)
        ]
    }
}
