//
//  PipelineSample.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct PipelineSample: View {

    let step: PipelineStep
    var showsGaps = true

    var body: some View {
        switch step {
        case .capture:
            PipelineCapture()
        case .blur:
            PipelineBlurred(showsGaps: showsGaps)
        case .untint:
            PipelineUntinted(showsGaps: showsGaps)
        default:
            PipelineUntinted(showsGaps: showsGaps)
                .saturation(PipelineTuning.boostSaturation)
                .brightness(PipelineTuning.boostBrightness)
                .contrast(PipelineTuning.boostContrast)
        }
    }
}

private struct PipelineCapture: View {

    var body: some View {
        PipelineBackdrop()
            .saturation(PipelineTuning.systemSaturation)
            .overlay(Color.white.opacity(PipelineTuning.tintAlpha))
            .frame(width: PipelineTuning.region.width, height: PipelineTuning.region.height)
            .clipped()
    }
}

private struct PipelineBlurred: View {

    let showsGaps: Bool

    var body: some View {
        PipelineMosaic(showsGaps: showsGaps)
            .saturation(PipelineTuning.systemSaturation)
            .overlay(Color.white.opacity(PipelineTuning.tintAlpha))
    }
}

private struct PipelineUntinted: View {

    let showsGaps: Bool

    var body: some View {
        PipelineBlurred(showsGaps: showsGaps)
            .compositingGroup()
            .saturation(PipelineTuning.untintSaturation)
            .brightness(PipelineTuning.untintBrightness)
            .contrast(PipelineTuning.untintContrast)
    }
}
