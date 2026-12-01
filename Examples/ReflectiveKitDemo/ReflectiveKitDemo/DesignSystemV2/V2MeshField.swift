//
//  V2MeshField.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2MeshField: View {

    var palette: V2MeshPalette = .overview
    var isActive = true
    var isScripted = false
    var frozenTime: Double = 12

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var isFrozen: Bool {
        !isScripted && (DemoLaunch.isCapture || reduceMotion)
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 30, paused: isFrozen || !isActive)) { context in
            V2MeshFrame(palette: palette, geometry: V2MeshGeometry(time: time(at: context.date)))
        }
        .accessibilityHidden(true)
    }

    private func time(at date: Date) -> Double {
        isFrozen ? frozenTime : date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 36_000)
    }
}
