//
//  LiquidGlassSectionStage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct LiquidGlassSectionStage: View {

    let isReflecting: Bool

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let disc = (width * 0.44).rounded()
            let panel = CGSize(width: (width * 0.68).rounded(), height: (width * 0.4).rounded())
            let top = ((proxy.size.height - disc - Self.gap - panel.height) / 2).rounded()
            ZStack {
                Circle()
                    .fill(V2Hue.ultramarine.color)
                    .frame(width: disc, height: disc)
                    .position(x: width / 2, y: top + disc / 2)
                    .accessibilityHidden(true)
                LiquidGlassSectionPanel(isReflecting: isReflecting, size: panel)
                    .position(x: width / 2, y: top + disc + Self.gap + panel.height / 2)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .sectionStage()
    }

    private static let gap: CGFloat = 10
}

private struct LiquidGlassSectionPanel: View {

    let isReflecting: Bool
    let size: CGSize

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: V2Radius.panel, style: .continuous)
        Color.clear
            .frame(width: size.width, height: size.height)
            .modifier(LiquidGlassSectionSurface(shape: shape, reflection: isReflecting ? V2Reflection.glass.edges(.top) : nil))
            .accessibilityElement()
            .accessibilityLabel(LiquidGlassSectionSupport.hasLiquidGlass ? "Liquid Glass panel" : "Material panel")
            .accessibilityValue(isReflecting ? "Reflective rim on" : "Reflective rim off")
    }
}
