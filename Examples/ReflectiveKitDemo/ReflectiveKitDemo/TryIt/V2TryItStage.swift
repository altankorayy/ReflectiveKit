//
//  V2TryItStage.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct V2TryItStage: View {

    let isReflecting: Bool

    @State private var discs = V2TryItChoreography.start
    @State private var motionStart: Date?

    private let isScripted = DemoLaunch.isScripted(.tryIt)
    private let shape = RoundedRectangle(cornerRadius: V2Radius.stage, style: .continuous)

    var body: some View {
        GeometryReader { proxy in
            let diameter = (proxy.size.width * V2TryItLayout.disc).rounded()
            ZStack {
                if isScripted, let motionStart {
                    TimelineView(.animation) { context in
                        V2TryItDiscLayer(
                            discs: .constant(V2TryItChoreography.discs(elapsed: context.date.timeIntervalSince(motionStart))),
                            size: proxy.size,
                            diameter: diameter,
                            isInteractive: false
                        )
                    }
                } else {
                    V2TryItDiscLayer(discs: $discs, size: proxy.size, diameter: diameter)
                }
                V2TryItGlass(
                    isReflecting: isReflecting,
                    size: CGSize(
                        width: (proxy.size.width * V2TryItLayout.panelWidth).rounded(),
                        height: (proxy.size.width * V2TryItLayout.panelHeight).rounded()
                    )
                )
                    .allowsHitTesting(false)
            }
        }
        .background(V2Surface.canvas)
        .clipShape(shape)
        .v2Hairline(shape)
        .onAppear {
            if motionStart == nil { motionStart = .now }
        }
    }
}

private struct V2TryItGlass: View {

    let isReflecting: Bool
    let size: CGSize

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: V2Radius.panel, style: .continuous)
        Color.clear
            .frame(width: size.width, height: size.height)
            .v2BlackGlass(isReflecting ? V2Reflection.glass.edges([.top, .bottom]) : nil, in: shape)
            .accessibilityElement()
            .accessibilityLabel("Black glass panel")
    }
}
