//
//  AboutPipelineRow.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct AboutPipelineRow: View {

    let step: PipelineStep

    @ScaledMetric(relativeTo: .body) private var figureWidth: CGFloat = 150

    private let shape = RoundedRectangle(cornerRadius: V2Radius.thumbnail, style: .continuous)

    var body: some View {
        HStack(alignment: .top, spacing: V2Space.m) {
            PipelineFigure(step: step)
                .frame(width: min(figureWidth, 200))
                .clipShape(shape)
                .v2Hairline(shape)
            VStack(alignment: .leading, spacing: V2Space.xs) {
                Text(step.number)
                    .v2Text(.index)
                    .foregroundStyle(V2Ink.tertiary)
                Text(step.title)
                    .v2Text(.headline)
                    .foregroundStyle(V2Ink.primary)
                Text(step.caption)
                    .v2Text(.footnote)
                    .foregroundStyle(V2Ink.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.vertical, V2Space.m)
        .accessibilityElement(children: .combine)
    }
}
