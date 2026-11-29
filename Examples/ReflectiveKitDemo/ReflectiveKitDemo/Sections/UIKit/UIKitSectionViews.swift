//
//  UIKitSectionViews.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI
import UIKit

@MainActor
enum UIKitSectionStyle {

    static let fill = UIColor.black.withAlphaComponent(0.84)
    static let hairline = UIColor.white.withAlphaComponent(0.08)

    static func label(_ text: String, style: UIFont.TextStyle, size: CGFloat, weight: UIFont.Weight, alpha: CGFloat) -> UILabel {
        let label = UILabel()
        label.text = text
        label.font = UIFontMetrics(forTextStyle: style).scaledFont(for: .systemFont(ofSize: size, weight: weight))
        label.adjustsFontForContentSizeCategory = true
        label.textColor = UIColor.white.withAlphaComponent(alpha)
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }

    static func surface(_ view: UIView, radius: CGFloat, fill: UIColor = fill) {
        view.backgroundColor = fill
        view.layer.cornerRadius = radius
        view.layer.cornerCurve = .continuous
        view.layer.borderWidth = 1
        view.layer.borderColor = hairline.cgColor
    }
}

// MARK: - Light

final class UIKitSectionLight: UIView {

    init(hue: V2Hue) {
        super.init(frame: .zero)
        backgroundColor = UIColor(hue.color)
        layer.cornerRadius = V2Radius.thumbnail
        layer.cornerCurve = .continuous
        accessibilityElementsHidden = true
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Tile

final class UIKitSectionTile: UIView {

    enum Corners {
        case radius(CGFloat)
        case diagonal(CGFloat)
        case capsule
    }

    private let corners: Corners

    init(title: String, corners: Corners, spokenLabel: String) {
        self.corners = corners
        super.init(frame: .zero)
        UIKitSectionStyle.surface(self, radius: 0)
        switch corners {
        case .radius(let radius):
            layer.cornerRadius = radius
        case .diagonal(let radius):
            layer.cornerRadius = radius
            layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMaxYCorner]
        case .capsule:
            break
        }
        let label = UIKitSectionStyle.label(title, style: .subheadline, size: 15, weight: .semibold, alpha: 1)
        addSubview(label)
        NSLayoutConstraint.activate([
            label.leadingAnchor.constraint(equalTo: leadingAnchor, constant: 22),
            label.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -22),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
        isAccessibilityElement = true
        accessibilityLabel = spokenLabel
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        if case .capsule = corners, layer.cornerRadius != bounds.height / 2 {
            layer.cornerRadius = bounds.height / 2
        }
    }
}
