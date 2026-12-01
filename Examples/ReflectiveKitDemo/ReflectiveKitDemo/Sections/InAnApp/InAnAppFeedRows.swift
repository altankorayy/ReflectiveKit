//
//  InAnAppFeedRows.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

struct InAnAppFeedRows: View {

    let rows: [InAnAppRow]
    let metrics: InAnAppMetrics
    let scriptedSlide: CGFloat?
    @Binding var titleHeight: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: InAnAppMetrics.rowGap) {
            ForEach(rows) { row in
                InAnAppPosterRow(
                    row: row,
                    height: row.style == .portrait ? metrics.posterHeight : metrics.landscapeHeight,
                    stageWidth: metrics.stageWidth,
                    scriptedShift: scriptedShift(for: row),
                    titleHeight: $titleHeight
                )
            }
        }
    }

    private func scriptedShift(for row: InAnAppRow) -> CGFloat? {
        guard let scriptedSlide else { return nil }
        return row.id == rows.first?.id ? scriptedSlide : 0
    }
}
