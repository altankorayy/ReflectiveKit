//
//  StudioSamplingGroup.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct StudioSamplingGroup: View {

    @Binding var config: StudioConfig

    private static let whole = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(0))
    private static let tenths = FloatingPointFormatStyle<Double>.number.precision(.fractionLength(1))

    var body: some View {
        let isSampling = config.reflection.sampling.isEnabled
        StudioGroup(title: "Sampling") {
            V2TextPicker(
                label: "Backdrop",
                options: [false, true],
                animation: V2Motion.quick,
                isSelected: { $0 == isSampling },
                title: { $0 ? "On" : "Off" },
                select: { config.reflection.sampling.isEnabled = $0 }
            )
            VStack(alignment: .leading, spacing: V2Space.m) {
                V2Slider(value: $config.sampleRadius, bounds: 8...64, step: 1, label: "Radius", format: Self.whole)
                V2Slider(value: $config.sampleOutset, bounds: 0...128, step: 1, label: "Outset", format: Self.whole)
                V2Slider(value: $config.reflection.sampling.saturation, bounds: 0...5, step: 0.1, label: "Saturation", format: Self.tenths)
                V2Slider(value: $config.reflection.sampling.contrast, bounds: 0.5...3, step: 0.05, label: "Contrast")
                V2TextPicker(
                    label: "Brightness",
                    options: [true, false],
                    animation: V2Motion.quick,
                    isSelected: { $0 == config.isAutomaticBrightness },
                    title: { $0 ? "Auto" : "Manual" },
                    select: { config.isAutomaticBrightness = $0 }
                )
                if !config.isAutomaticBrightness {
                    V2Slider(value: $config.brightness, bounds: -0.5...0.8, step: 0.01, label: "Level")
                        .transition(.opacity)
                }
            }
            .disabled(!isSampling)
            .opacity(isSampling ? 1 : 0.4)
        }
    }
}
