//
//  InAnAppFeed.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

struct InAnAppFeed: View {

    let filter: InAnAppFilter
    let metrics: InAnAppMetrics
    let scriptedSlide: CGFloat?
    @Binding var titleHeight: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: InAnAppMetrics.sectionGap) {
            InAnAppHero(film: InAnAppCatalog.hero, width: metrics.contentWidth, height: metrics.heroHeight)
                .padding(.horizontal, InAnAppMetrics.inset)
            InAnAppFeedRows(
                rows: InAnAppCatalog.rows(for: filter),
                metrics: metrics,
                scriptedSlide: scriptedSlide,
                titleHeight: $titleHeight
            )
            .id(filter)
            .transition(.opacity)
        }
        .padding(.top, metrics.topInset)
        .padding(.bottom, metrics.bottomInset)
        .frame(width: metrics.stageWidth, alignment: .leading)
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Home feed")
        .accessibilityHint("Colourful posters sit next to the chips and the player, whose rims pick up their colour.")
    }
}
