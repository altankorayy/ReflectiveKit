//
//  V2MeshPalette.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2MeshPalette: Equatable, Sendable {

    let leading: V2Hue
    let middle: V2Hue
    let trailing: V2Hue

    static let overview = V2MeshPalette(leading: .ultramarine, middle: .orchid, trailing: .vermilion)

    var meshColors: [Color] {
        [
            leading.shade(0.42), leading.shade(0.76), middle.shade(0.5),
            leading.shade(0.84), middle.shade(0.62), trailing.shade(0.8),
            middle.shade(0.38), trailing.shade(0.7), trailing.shade(0.42)
        ]
    }

    var ground: Color { middle.shade(0.26) }

    var bandColors: [Color] {
        [leading.shade(0.8), middle.shade(0.62), trailing.shade(0.78)]
    }
}
