//
//  SectionGlass.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

private struct SectionGlass<GlassShape: InsettableShape>: ViewModifier {

    let shape: GlassShape
    let reflection: Reflection?
    let hairline: Color
    let isInteractive: Bool

    func body(content: Content) -> some View {
        surfaced(
            content
                .reflective(reflection, in: shape)
                .overlay { shape.strokeBorder(hairline, lineWidth: 1) }
        )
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

    func sectionGlass(
        in shape: some InsettableShape,
        reflection: Reflection?,
        hairline: Color = V2Surface.hairline,
        isInteractive: Bool = false
    ) -> some View {
        modifier(SectionGlass(shape: shape, reflection: reflection, hairline: hairline, isInteractive: isInteractive))
    }

    func sectionStage() -> some View {
        let shape = RoundedRectangle(cornerRadius: V2Radius.stage, style: .continuous)
        return background(V2Surface.canvas)
            .clipShape(shape)
            .v2Hairline(shape)
    }
}
