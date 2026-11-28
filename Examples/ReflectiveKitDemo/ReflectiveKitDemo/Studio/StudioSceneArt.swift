//
//  StudioSceneArt.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioSceneArt: View {

    let scene: StudioScene

    var body: some View {
        GeometryReader { proxy in
            let w = proxy.size.width
            let h = proxy.size.height
            ZStack(alignment: .topLeading) {
                switch scene {
                case .horizon:
                    V2Surface.canvas
                    Rectangle()
                        .fill(V2Hue.ultramarine.color)
                        .frame(width: w, height: h * 0.2)
                        .position(x: w / 2, y: h * 0.4)
                    Rectangle()
                        .fill(V2Hue.vermilion.color)
                        .frame(width: w, height: h * 0.2)
                        .position(x: w / 2, y: h * 0.6)
                case .sun:
                    V2Surface.canvas
                    Circle()
                        .fill(V2Hue.saffron.color)
                        .frame(width: h * 0.56, height: h * 0.56)
                        .position(x: w * 0.66, y: h * 0.36)
                    Rectangle()
                        .fill(V2Hue.vermilion.color)
                        .frame(width: w, height: h * 0.2)
                        .position(x: w / 2, y: h * 0.9)
                case .columns:
                    V2Surface.canvas
                    ForEach(0..<5, id: \.self) { index in
                        Rectangle()
                            .fill(index.isMultiple(of: 2) ? V2Hue.jade.color : V2Hue.ultramarine.color)
                            .frame(width: w * 0.1, height: h)
                            .position(x: w * (0.1 + 0.2 * Double(index)), y: h / 2)
                    }
                case .paper:
                    V2Hue.paper.color
                    Circle()
                        .fill(V2Hue.orchid.color)
                        .frame(width: w * 0.9, height: w * 0.9)
                        .position(x: w * 0.12, y: h * 0.98)
                }
            }
            .frame(width: w, height: h)
        }
        .accessibilityElement()
        .accessibilityLabel(scene.description)
    }
}
