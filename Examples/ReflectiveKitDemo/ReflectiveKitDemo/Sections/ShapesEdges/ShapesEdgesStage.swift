//
//  ShapesEdgesStage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct ShapesEdgesStage: View {

    let isReflecting: Bool
    let kind: ShapesEdgesKind
    let edges: ShapesEdgesEdges

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let geometry = kind.geometry(in: width)
            let plate = RoundedRectangle(cornerRadius: V2Radius.thumbnail * 2, style: .continuous)
            ZStack {
                SectionPlate(first: .saffron, second: .ultramarine)
                    .frame(width: (width * 0.8).rounded(), height: (width * 0.62).rounded())
                    .clipShape(plate)
                ShapesEdgesGlass(
                    geometry: geometry,
                    reflection: isReflecting ? V2Reflection.glass.edges(edges.set) : nil
                )
                .frame(width: geometry.width, height: geometry.height)
                .accessibilityElement()
                .accessibilityLabel("Black glass \(kind.spokenName)")
                .accessibilityValue(isReflecting ? "Lit on \(edges.spokenName)" : "Reflection off")
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .sectionStage()
    }
}
