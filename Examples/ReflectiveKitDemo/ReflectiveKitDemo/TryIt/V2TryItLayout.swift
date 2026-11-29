//
//  V2TryItLayout.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import CoreGraphics

enum V2TryItLayout {

    static let aspect: CGFloat = 0.88
    static let panelWidth: CGFloat = 0.74
    static let panelHeight: CGFloat = 0.36
    static let disc: CGFloat = 0.22

    static func centreY(gap: CGFloat, above: Bool) -> CGFloat {
        let reach = (panelHeight / 2 + gap + disc / 2) * aspect
        return above ? 0.5 - reach : 0.5 + reach
    }

    static func place(of point: CGPoint) -> String {
        let radiusX = disc / 2
        let radiusY = disc / 2 * aspect
        let halfHeight = panelHeight / 2 * aspect
        if point.y + radiusY <= 0.5 - halfHeight { return "Above the glass" }
        if point.y - radiusY >= 0.5 + halfHeight { return "Below the glass" }
        if abs(point.x - 0.5) - radiusX >= panelWidth / 2 { return "Beside the glass" }
        return "Behind the glass"
    }
}
