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
        V2TryItDisc(id: 0, hue: .vermilion, position: CGPoint(x: 0.24, y: 0.27)),
        V2TryItDisc(id: 1, hue: .ultramarine, position: CGPoint(x: 0.78, y: 0.74))
    ]

    private static let loop: Double = 14
    private static let leadIn: Double = 0.8
    private static let blendIn: Double = 1.8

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
        let phase = 2 * Double.pi * time / loop
        switch id {
        case 0:
            return CGPoint(x: 0.5 - 0.26 * cos(phase), y: 0.27 + 0.07 * sin(2 * phase))
        default:
            return CGPoint(x: 0.5 + 0.28 * cos(phase), y: 0.74 - 0.08 * sin(2 * phase + 0.8))
        }
    }
}
