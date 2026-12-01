//
//  ShapesEdgesStage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct ShapesEdgesStage: View {

    let isReflecting: Bool
    let kind: ShapesEdgesKind
    let edges: ShapesEdgesEdges

    private static let gap: CGFloat = 12
    private static let bandHeight: CGFloat = 40

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let middle = proxy.size.height / 2
            let geometry = kind.geometry(in: width)
            let reach = geometry.height / 2 + Self.gap + Self.bandHeight / 2
            ZStack {
                band(.saffron, width: width)
                    .position(x: width / 2, y: middle - reach)
                band(.ultramarine, width: width)
                    .position(x: width / 2, y: middle + reach)
                ShapesEdgesGlass(
                    geometry: geometry,
                    reflection: isReflecting ? V2Reflection.glass.edges(edges.set) : nil
                )
                .frame(width: geometry.width, height: geometry.height)
                .position(x: width / 2, y: middle)
                .accessibilityElement()
                .accessibilityLabel("Black glass \(kind.spokenName)")
                .accessibilityValue(isReflecting ? "Lit on \(edges.spokenName)" : "Reflection off")
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .sectionStage()
    }

    private func band(_ hue: V2Hue, width: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: V2Radius.thumbnail, style: .continuous)
            .fill(hue.color)
            .frame(width: (width * 0.76).rounded(), height: Self.bandHeight)
            .accessibilityHidden(true)
    }
}
