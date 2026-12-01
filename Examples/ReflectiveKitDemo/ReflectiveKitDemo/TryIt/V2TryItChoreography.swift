//
//  V2TryItChoreography.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import CoreGraphics
import Foundation

enum V2TryItChoreography {

    static let start: [V2TryItDisc] = [
        V2TryItDisc(id: 0, hue: .vermilion, position: path(0, 0)),
        V2TryItDisc(id: 1, hue: .ultramarine, position: path(1, 0))
    ]

    private static let loop: Double = 14
    private static let leadIn: Double = 0.8
    private static let blendIn: Double = 1.8
    private static let gap: Double = 0.022
    private static let lift: Double = 0.018
    private static let sweep: Double = 0.26
    private static let offset: Double = 2

    static func discs(elapsed: Double) -> [V2TryItDisc] {
        let time = max(0, elapsed - leadIn)
        let progress = min(1, time / blendIn)
        let blend = progress * progress * (3 - 2 * progress)
        return start.map { disc in
            var moved = disc
            let target = path(disc.id, time)
            moved.position = CGPoint(
                x: disc.position.x + (target.x - disc.position.x) * blend,
                y: disc.position.y + (target.y - disc.position.y) * blend
            )
            return moved
        }
    }

    private static func path(_ id: Int, _ time: Double) -> CGPoint {
        let phase = 2 * Double.pi * time / loop + offset
        let isAbove = id == 0
        let y = V2TryItLayout.centreY(gap: gap + lift * sin(2 * phase), above: isAbove)
        let x = 0.5 + (isAbove ? -1 : 1) * sweep * cos(phase)
        return CGPoint(x: x, y: y)
    }
}
