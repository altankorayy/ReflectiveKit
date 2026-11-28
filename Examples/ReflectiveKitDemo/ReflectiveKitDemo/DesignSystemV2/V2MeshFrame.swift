//
//  V2MeshFrame.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2MeshFrame: View {

    let palette: V2MeshPalette
    let geometry: V2MeshGeometry

    var body: some View {
        if #available(iOS 18, *) {
            MeshGradient(
                width: 3,
                height: 3,
                points: geometry.points,
                colors: palette.meshColors,
                background: palette.ground,
                smoothsColors: true,
                colorSpace: .perceptual
            )
        } else {
            V2LinearField(palette: palette, sway: geometry.sway)
        }
    }
}

private struct V2LinearField: View {

    let palette: V2MeshPalette
    let sway: UnitPoint

    var body: some View {
        ZStack {
            LinearGradient(
                colors: palette.bandColors,
                startPoint: UnitPoint(x: sway.x - 0.5, y: 0.2),
                endPoint: UnitPoint(x: sway.x + 0.5, y: 0.8)
            )
            LinearGradient(
                colors: [Color.black.opacity(0.36), .clear, Color.black.opacity(0.3)],
                startPoint: UnitPoint(x: 0.5, y: sway.y - 0.5),
                endPoint: UnitPoint(x: 0.5, y: sway.y + 0.5)
            )
        }
    }
}
