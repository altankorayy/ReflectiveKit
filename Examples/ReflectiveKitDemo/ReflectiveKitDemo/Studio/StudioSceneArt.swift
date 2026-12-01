//
//  StudioSceneArt.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioSceneArt: View {

    let scene: StudioScene

    private static let gap: CGFloat = 10
    private static let band: CGFloat = 56

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            let top = h / 2 - StudioComponent.size.height / 2 - Self.gap
            let bottom = h / 2 + StudioComponent.size.height / 2 + Self.gap
            ZStack(alignment: .topLeading) {
                switch scene {
                case .horizon:
                    V2Surface.canvas
                    block(V2Hue.ultramarine.color, x: 0, y: top - Self.band, width: w, height: Self.band)
                    block(V2Hue.vermilion.color, x: 0, y: bottom, width: w, height: Self.band)
                case .sun:
                    V2Surface.canvas
                    let sun = min(h * 0.36, 112)
                    Circle()
                        .fill(V2Hue.saffron.color)
                        .frame(width: sun, height: sun)
                        .position(x: w * 0.64, y: top - sun / 2)
                    block(V2Hue.vermilion.color, x: 0, y: bottom, width: w, height: max(h - bottom, 0))
                case .columns:
                    V2Surface.canvas
                    ForEach(0..<5, id: \.self) { index in
                        let color = index.isMultiple(of: 2) ? V2Hue.jade.color : V2Hue.ultramarine.color
                        let x = w * (0.05 + 0.2 * Double(index))
                        block(color, x: x, y: 0, width: w * 0.1, height: max(top, 0))
                        block(color, x: x, y: bottom, width: w * 0.1, height: max(h - bottom, 0))
                    }
                case .paper:
                    V2Hue.paper.color
                    let radius = w * 0.45
                    Circle()
                        .fill(V2Hue.orchid.color)
                        .frame(width: radius * 2, height: radius * 2)
                        .position(x: w * 0.32, y: top - radius)
                }
            }
            .frame(width: w, height: h)
        }
        .accessibilityElement()
        .accessibilityLabel(scene.description)
    }

    private func block(_ color: Color, x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) -> some View {
        Rectangle()
            .fill(color)
            .frame(width: width, height: height)
            .position(x: x + width / 2, y: y + height / 2)
    }
}
