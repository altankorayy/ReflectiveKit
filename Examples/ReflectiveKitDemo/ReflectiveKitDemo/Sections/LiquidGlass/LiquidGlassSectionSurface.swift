//
//  LiquidGlassSectionSurface.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

enum LiquidGlassSectionSupport {

    static var hasLiquidGlass: Bool {
        if #available(iOS 26, *) { true } else { false }
    }
}

struct LiquidGlassSectionSurface<GlassShape: InsettableShape>: ViewModifier {

    let shape: GlassShape
    let reflection: Reflection?

    func body(content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .reflective(reflection, in: shape)
                .glassEffect(.clear.tint(Color.black.opacity(0.36)).interactive(), in: shape)
        } else {
            content
                .reflective(reflection, in: shape)
                .background(V2Surface.fallbackTint, in: shape)
                .background(.ultraThinMaterial, in: shape)
                .v2Hairline(shape)
        }
    }
}
