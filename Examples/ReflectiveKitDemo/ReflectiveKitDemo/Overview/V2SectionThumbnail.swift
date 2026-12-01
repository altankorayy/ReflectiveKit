//
//  V2SectionThumbnail.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2SectionThumbnail: View {

    let section: V2Section

    private static let side: CGFloat = 56
    private let line = Color.white.opacity(0.42)
    private let glass = Color(hex: 0x0E0E10).opacity(0.82)

    var body: some View {
        ZStack {
            V2Surface.raised
            drawing
        }
        .frame(width: Self.side, height: Self.side)
        .clipShape(RoundedRectangle(cornerRadius: V2Radius.thumbnail, style: .continuous))
        .v2Hairline(RoundedRectangle(cornerRadius: V2Radius.thumbnail, style: .continuous))
        .accessibilityHidden(true)
    }

    @ViewBuilder
    private var drawing: some View {
        switch section {
        case .tryIt:
            ZStack {
                Circle()
                    .fill(V2Hue.vermilion.color)
                    .frame(width: 14, height: 14)
                    .offset(x: 6, y: -10)
                Capsule()
                    .fill(glass)
                    .frame(width: 34, height: 14)
                    .offset(y: 6)
                Capsule()
                    .strokeBorder(line, lineWidth: 1)
                    .frame(width: 34, height: 14)
                    .offset(y: 6)
            }
        case .inAnApp:
            VStack(spacing: 4) {
                HStack(spacing: 3) {
                    Capsule().strokeBorder(line, lineWidth: 1).frame(width: 12, height: 6)
                    Capsule().strokeBorder(line, lineWidth: 1).frame(width: 12, height: 6)
                    Capsule().strokeBorder(line, lineWidth: 1).frame(width: 8, height: 6)
                }
                RoundedRectangle(cornerRadius: 2)
                    .fill(V2Hue.ultramarine.color)
                    .frame(width: 34, height: 16)
                Capsule().strokeBorder(line, lineWidth: 1).frame(width: 28, height: 7)
            }
        case .shapesAndEdges:
            HStack(spacing: 5) {
                Circle().strokeBorder(line, lineWidth: 1).frame(width: 15, height: 15)
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(line, lineWidth: 1)
                    .frame(width: 17, height: 17)
                    .overlay(alignment: .top) {
                        Capsule()
                            .fill(V2Hue.vermilion.color)
                            .frame(width: 9, height: 1.5)
                    }
            }
        case .liquidGlass:
            ZStack {
                Circle()
                    .fill(V2Hue.ultramarine.color)
                    .frame(width: 16, height: 16)
                    .offset(y: -13)
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .fill(Color.white.opacity(0.1))
                    .frame(width: 28, height: 20)
                    .offset(y: 7)
                RoundedRectangle(cornerRadius: 7, style: .continuous)
                    .strokeBorder(line, lineWidth: 1)
                    .frame(width: 28, height: 20)
                    .offset(y: 7)
            }
        case .uikit:
            Grid(horizontalSpacing: 4, verticalSpacing: 4) {
                GridRow {
                    RoundedRectangle(cornerRadius: 3).strokeBorder(line, lineWidth: 1).frame(width: 12, height: 12)
                    RoundedRectangle(cornerRadius: 3).strokeBorder(line, lineWidth: 1).frame(width: 12, height: 12)
                }
                GridRow {
                    RoundedRectangle(cornerRadius: 3).strokeBorder(line, lineWidth: 1).frame(width: 12, height: 12)
                    RoundedRectangle(cornerRadius: 3).fill(Color.white.opacity(0.42)).frame(width: 12, height: 12)
                }
            }
        }
    }
}
