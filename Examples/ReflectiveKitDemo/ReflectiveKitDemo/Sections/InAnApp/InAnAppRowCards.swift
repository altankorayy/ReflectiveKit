//
//  InAnAppRowCards.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

struct InAnAppRowCards: View {

    let row: InAnAppRow
    let height: CGFloat

    var body: some View {
        HStack(spacing: InAnAppMetrics.cardGap) {
            ForEach(row.entries) { entry in
                InAnAppPosterCard(entry: entry, style: row.style, height: height)
            }
        }
    }
}
