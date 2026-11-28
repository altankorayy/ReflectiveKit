//
//  StudioLineGroup.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioLineGroup: View {

    @Binding var config: StudioConfig

    var body: some View {
        StudioGroup(title: "Line") {
            VStack(spacing: V2Space.m) {
                V2Slider(value: $config.lineWidth, bounds: 0.5...5, step: 0.25, label: "Line width")
                V2Slider(value: $config.reflection.bloom.opacity, bounds: 0...1, step: 0.05, label: "Bloom")
                V2Slider(value: $config.reflection.intensity, bounds: 0...1, step: 0.05, label: "Intensity")
                V2Slider(value: $config.reflection.edgeReach, bounds: 0.1...1.5, step: 0.05, label: "Edge reach")
            }
            V2TextPicker(
                label: "Blend",
                options: StudioBlend.allCases,
                animation: V2Motion.quick,
                isSelected: { $0 == config.blend },
                title: { $0.title },
                select: { config.blend = $0 }
            )
        }
    }
}
