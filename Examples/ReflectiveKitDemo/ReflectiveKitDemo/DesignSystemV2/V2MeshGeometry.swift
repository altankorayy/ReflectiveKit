//
//  V2MeshGeometry.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2MeshGeometry: Equatable, Sendable {

    let points: [SIMD2<Float>]
    let sway: UnitPoint

    init(time: Double) {
        func wave(_ period: Double, _ offset: Double) -> Float {
            Float(sin(2 * .pi * time / period + offset))
        }
        points = [
            SIMD2(0, 0),
            SIMD2(0.5 + 0.12 * wave(31, 0.4), 0),
            SIMD2(1, 0),
            SIMD2(0, 0.5 + 0.1 * wave(37, 1.1)),
            SIMD2(0.5 + 0.1 * wave(29, 0), 0.5 + 0.08 * wave(41, 2.3)),
            SIMD2(1, 0.5 + 0.1 * wave(33, 0.8)),
            SIMD2(0, 1),
            SIMD2(0.5 + 0.12 * wave(35, 2.9), 1),
            SIMD2(1, 1)
        ]
        sway = UnitPoint(x: 0.5 + 0.08 * Double(wave(31, 0.4)), y: 0.5 + 0.06 * Double(wave(41, 2.3)))
    }
}
