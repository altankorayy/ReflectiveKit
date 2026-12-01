//
//  PipelineBackdrop.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct PipelineBackdrop: View {

    var body: some View {
        ZStack(alignment: .topLeading) {
            V2Surface.canvas
            Circle()
                .fill(V2Hue.vermilion.color)
                .frame(width: PipelineTuning.sourceDiameter, height: PipelineTuning.sourceDiameter)
                .position(PipelineTuning.sourceCenter)
        }
        .frame(width: PipelineTuning.canvas.width, height: PipelineTuning.canvas.height)
    }
}
