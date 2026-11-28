//
//  InAnAppShelf.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct InAnAppShelf: View {

    let posters: [InAnAppPoster]
    let rowHeight: CGFloat
    let isScripted: Bool

    @State private var motionStart: Date?

    private static let travel: CGFloat = 520
    private static let loop: Double = 18

    var body: some View {
        Group {
            if isScripted, let motionStart {
                TimelineView(.animation) { context in
                    InAnAppPosterGrid(posters: posters, rowHeight: rowHeight)
                        .offset(x: -Self.offset(elapsed: context.date.timeIntervalSince(motionStart)))
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            } else {
                ScrollView(.horizontal) {
                    InAnAppPosterGrid(posters: posters, rowHeight: rowHeight)
                }
                .scrollIndicators(.hidden)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Poster library")
        .accessibilityHint("Dark posters with small blue shapes that scroll sideways under the chips and the player.")
        .onAppear {
            if motionStart == nil { motionStart = .now }
        }
    }

    private static func offset(elapsed: Double) -> CGFloat {
        let time = max(0, elapsed - 1)
        return travel * CGFloat(1 - cos(2 * Double.pi * time / loop)) / 2
    }
}

private struct InAnAppPosterGrid: View {

    let posters: [InAnAppPoster]
    let rowHeight: CGFloat

    private static let gap: CGFloat = 8

    var body: some View {
        LazyHGrid(
            rows: Array(repeating: GridItem(.fixed(rowHeight), spacing: Self.gap), count: InAnAppCatalog.rows),
            spacing: Self.gap
        ) {
            ForEach(posters) { poster in
                V2Poster(design: poster.design, hue: InAnAppCatalog.hue)
                    .frame(width: (rowHeight * 0.68).rounded(), height: rowHeight)
                    .clipShape(RoundedRectangle(cornerRadius: V2Radius.thumbnail, style: .continuous))
            }
        }
        .padding(Self.gap)
    }
}
