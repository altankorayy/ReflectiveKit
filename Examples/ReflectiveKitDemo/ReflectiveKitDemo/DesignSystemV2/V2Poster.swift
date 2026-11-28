//
//  V2Poster.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2Poster: View {

    let design: V2PosterDesign
    let hue: V2Hue
    var ground: Color = V2Surface.raised

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .topLeading) {
                ground
                V2PosterArtwork(design: design, ink: hue.color, size: proxy.size)
            }
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .topLeading)
            .clipped()
        }
        .accessibilityHidden(true)
    }
}

private struct V2PosterArtwork: View {

    let design: V2PosterDesign
    let ink: Color
    let size: CGSize

    var body: some View {
        let w = size.width
        let h = size.height
        switch design {
        case .sun:
            Circle()
                .fill(ink)
                .frame(width: w * 0.5, height: w * 0.5)
                .position(x: w * 0.5, y: h * 0.36)
            V2PosterRule(width: w * 0.36)
                .position(x: w * 0.3, y: h * 0.86)
        case .bands:
            ForEach([0.26, 0.33, 0.4], id: \.self) { y in
                Rectangle()
                    .fill(ink)
                    .frame(width: w * 0.64, height: max(h * 0.022, 2))
                    .position(x: w * 0.5, y: h * y)
            }
            V2PosterRule(width: w * 0.36)
                .position(x: w * 0.3, y: h * 0.86)
        case .arch:
            UnevenRoundedRectangle(topLeadingRadius: w * 0.25, topTrailingRadius: w * 0.25, style: .circular)
                .fill(ink)
                .frame(width: w * 0.5, height: h * 0.38)
                .position(x: w * 0.5, y: h * 0.62)
            V2PosterRule(width: w * 0.3)
                .position(x: w * 0.27, y: h * 0.12)
        case .quarter:
            Circle()
                .fill(ink)
                .frame(width: w * 1.1, height: w * 1.1)
                .position(x: 0, y: h * 0.78)
            V2PosterRule(width: w * 0.3)
                .position(x: w * 0.27, y: h * 0.12)
        case .column:
            Rectangle()
                .fill(ink)
                .frame(width: w * 0.12, height: h * 0.46)
                .position(x: w * 0.36, y: h * 0.6)
            V2PosterRule(width: w * 0.3)
                .position(x: w * 0.27, y: h * 0.12)
        case .stack:
            ForEach([0.24, 0.38, 0.52], id: \.self) { y in
                Circle()
                    .fill(ink)
                    .frame(width: w * 0.2, height: w * 0.2)
                    .position(x: w * 0.5, y: h * y)
            }
            V2PosterRule(width: w * 0.36)
                .position(x: w * 0.3, y: h * 0.86)
        case .title:
            V2PosterRule(width: w * 0.5)
                .position(x: w * 0.37, y: h * 0.8)
            V2PosterRule(width: w * 0.3)
                .opacity(0.5)
                .position(x: w * 0.27, y: h * 0.86)
        }
    }
}

private struct V2PosterRule: View {

    let width: CGFloat

    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.28))
            .frame(width: width, height: 3)
    }
}
