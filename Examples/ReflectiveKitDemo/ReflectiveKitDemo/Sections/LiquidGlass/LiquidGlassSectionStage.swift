//
//  LiquidGlassSectionStage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct LiquidGlassSectionStage: View {

    let isReflecting: Bool

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let disc = (width * 0.48).rounded()
            ZStack {
                Circle()
                    .fill(V2Hue.ultramarine.color)
                    .frame(width: disc, height: disc)
                    .offset(y: -(width * 0.13).rounded())
                    .accessibilityHidden(true)
                LiquidGlassSectionPanel(isReflecting: isReflecting, width: (width * 0.68).rounded())
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .sectionStage()
    }
}

private struct LiquidGlassSectionPanel: View {

    let isReflecting: Bool
    let width: CGFloat

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: V2Radius.panel, style: .continuous)
        Color.clear
            .frame(width: width, height: (width * 0.6).rounded())
            .modifier(LiquidGlassSectionSurface(shape: shape, reflection: isReflecting ? V2Reflection.glass : nil))
            .accessibilityElement()
            .accessibilityLabel(LiquidGlassSectionSupport.hasLiquidGlass ? "Liquid Glass panel" : "Material panel")
            .accessibilityValue(isReflecting ? "Reflective rim on" : "Reflective rim off")
    }
}
