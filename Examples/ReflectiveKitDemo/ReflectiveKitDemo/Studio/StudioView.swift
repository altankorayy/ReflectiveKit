//
//  StudioView.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI
import UIKit

struct StudioView: View {

    @State private var config = StudioConfig.launch()
    @State private var isAdjusting = DemoLaunch.studioAdjustOpen
    @State private var copies = 0
    @State private var isCopied = false

    private static let stageAspect: CGFloat = 1.4

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                StudioHeader(isCopied: isCopied, copy: copy)
                    .padding(.top, V2Space.m)
                StudioStage(scene: config.scene, reflection: config.reflection)
                    .aspectRatio(Self.stageAspect, contentMode: .fit)
                    .padding(.top, V2Space.l)
                StudioChoices(config: $config)
                    .padding(.top, V2Space.s)
                StudioAdjustPanel(config: $config, isExpanded: $isAdjusting)
                    .padding(.top, V2Space.s)
            }
            .padding(.horizontal, V2Space.margin)
            .padding(.bottom, V2Space.xxl)
            .background {
                ScrollDriver(offset: DemoLaunch.scrollOffset(for: .studio))
            }
        }
        .scrollIndicators(.hidden)
        .background(V2Surface.canvas.ignoresSafeArea())
        .statusBarScrim()
        .confirmFeedback(trigger: copies)
        .task(id: copies) { await settleCopied() }
        .task { await runPresetTour() }
    }

    private func copy() {
        UIPasteboard.general.string = StudioCode.snippet(for: config)
        copies += 1
        isCopied = true
        AccessibilityNotification.Announcement("Swift copied").post()
    }

    private func settleCopied() async {
        guard isCopied else { return }
        try? await Task.sleep(for: .seconds(1.6))
        guard !Task.isCancelled else { return }
        isCopied = false
    }

    private func runPresetTour() async {
        guard DemoLaunch.motion == .studio else { return }
        var step = 0
        try? await Task.sleep(for: .seconds(1.2))
        while !Task.isCancelled {
            step += 1
            let preset = StudioPreset.allCases[step % StudioPreset.allCases.count]
            withAnimation(V2Motion.settle) { config.reflection = preset.reflection }
            try? await Task.sleep(for: .seconds(2.6))
        }
    }
}
