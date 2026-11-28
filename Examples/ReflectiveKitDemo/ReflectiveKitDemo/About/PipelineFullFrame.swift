//
//  PipelineFullFrame.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct PipelineFullFrame: View {

    let step: PipelineStep

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer(minLength: V2Space.xl)
            PipelineFigure(step: step)
                .frame(maxWidth: .infinity)
            Spacer(minLength: V2Space.xl)
            VStack(alignment: .leading, spacing: V2Space.s) {
                Text(verbatim: "How it works · \(step.number) / 07")
                    .v2Text(.index)
                    .foregroundStyle(V2Ink.tertiary)
                Text(step.title)
                    .v2Text(.display)
                    .foregroundStyle(V2Ink.primary)
                Text(step.caption)
                    .v2Text(.body)
                    .foregroundStyle(V2Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, V2Space.margin)
            .padding(.bottom, V2Space.xxl)
            .accessibilityElement(children: .combine)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(V2Surface.canvas.ignoresSafeArea())
    }
}
