//
//  InAnAppScriptedFeed.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

struct InAnAppScriptedFeed: View {

    let filter: InAnAppFilter
    let metrics: InAnAppMetrics
    @Binding var titleHeight: CGFloat

    @State private var start: Date?
    @State private var isSettled = false

    var body: some View {
        TimelineView(.animation(minimumInterval: nil, paused: isSettled)) { context in
            let drift = InAnAppDrift(elapsed: start.map { context.date.timeIntervalSince($0) } ?? 0)
            InAnAppFeed(
                filter: filter,
                metrics: metrics,
                scriptedSlide: drift.slide * metrics.scriptedSlide,
                titleHeight: $titleHeight
            )
            .offset(y: -drift.rise * metrics.scriptedRise)
        }
        .task {
            start = .now
            try? await Task.sleep(for: .seconds(InAnAppDrift.duration))
            isSettled = true
        }
    }
}
