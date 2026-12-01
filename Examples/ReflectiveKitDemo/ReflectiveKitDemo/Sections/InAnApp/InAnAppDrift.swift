//
//  InAnAppDrift.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import CoreGraphics

struct InAnAppDrift: Sendable {

    static let duration: Double = 15.8

    let rise: CGFloat
    let slide: CGFloat

    init(elapsed: Double) {
        let settle = Self.ease(elapsed, from: 11.6, to: 15.6)
        rise = Self.ease(elapsed, from: 5.8, to: 9.8) - settle
        slide = Self.ease(elapsed, from: 1.4, to: 5.4) - settle
    }

    private static func ease(_ time: Double, from start: Double, to end: Double) -> CGFloat {
        let progress = min(max((time - start) / (end - start), 0), 1)
        return CGFloat(progress * progress * (3 - 2 * progress))
    }
}
