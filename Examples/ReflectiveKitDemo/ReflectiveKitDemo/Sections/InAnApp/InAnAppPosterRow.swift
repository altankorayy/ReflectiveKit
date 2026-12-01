//
//  InAnAppPosterRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

struct InAnAppPosterRow: View {

    let row: InAnAppRow
    let height: CGFloat
    let stageWidth: CGFloat
    let scriptedShift: CGFloat?
    @Binding var titleHeight: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: InAnAppMetrics.titleGap) {
            Text(row.title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(V2Ink.secondary)
                .lineLimit(1)
                .padding(.horizontal, InAnAppMetrics.inset)
                .accessibilityAddTraits(.isHeader)
                .onGeometryChange(for: CGFloat.self) { $0.size.height.rounded(.up) } action: { titleHeight = $0 }
            if let scriptedShift {
                InAnAppRowCards(row: row, height: height)
                    .fixedSize()
                    .padding(.horizontal, InAnAppMetrics.inset)
                    .offset(x: -scriptedShift)
                    .frame(width: stageWidth, alignment: .leading)
            } else {
                ScrollView(.horizontal) {
                    InAnAppRowCards(row: row, height: height)
                        .scrollTargetLayout()
                }
                .contentMargins(.horizontal, InAnAppMetrics.inset, for: .scrollContent)
                .scrollTargetBehavior(.viewAligned)
                .scrollIndicators(.hidden)
            }
        }
        .accessibilityElement(children: .contain)
    }
}
