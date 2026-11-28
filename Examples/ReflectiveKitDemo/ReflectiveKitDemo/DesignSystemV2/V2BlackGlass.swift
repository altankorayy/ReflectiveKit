//
//  V2BlackGlass.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

private struct V2BlackGlass<GlassShape: InsettableShape>: ViewModifier {

    let shape: GlassShape
    let reflection: Reflection?
    let isInteractive: Bool

    func body(content: Content) -> some View {
        surfaced(content.reflective(reflection, in: shape))
            .overlay { shape.strokeBorder(V2Surface.hairline, lineWidth: 1) }
    }

    @ViewBuilder
    private func surfaced(_ content: some View) -> some View {
        if #available(iOS 26, *) {
            content.glassEffect(.clear.tint(V2Surface.glassTint).interactive(isInteractive), in: shape)
        } else {
            content
                .background(V2Surface.fallbackTint, in: shape)
                .background(.ultraThinMaterial, in: shape)
        }
    }
}

extension View {

    func v2BlackGlass(in shape: some InsettableShape = Capsule(), isReflecting: Bool, isInteractive: Bool = false) -> some View {
        modifier(V2BlackGlass(shape: shape, reflection: isReflecting ? V2Reflection.glass : nil, isInteractive: isInteractive))
    }

    func v2BlackGlass(_ reflection: Reflection?, in shape: some InsettableShape = Capsule(), isInteractive: Bool = false) -> some View {
        modifier(V2BlackGlass(shape: shape, reflection: reflection, isInteractive: isInteractive))
    }

    func v2Hairline(_ shape: some InsettableShape, color: Color = V2Surface.hairline) -> some View {
        overlay { shape.strokeBorder(color, lineWidth: 1) }
    }
}
