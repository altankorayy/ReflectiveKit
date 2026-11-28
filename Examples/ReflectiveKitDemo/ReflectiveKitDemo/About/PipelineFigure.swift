//
//  PipelineFigure.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct PipelineFigure: View {

    let step: PipelineStep

    private static let canvas = PipelineTuning.canvas

    var body: some View {
        GeometryReader { proxy in
            let scale = min(proxy.size.width / Self.canvas.width, proxy.size.height / Self.canvas.height)
            PipelineCanvas(step: step)
                .frame(width: Self.canvas.width, height: Self.canvas.height)
                .scaleEffect(scale)
                .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(Self.canvas.width / Self.canvas.height, contentMode: .fit)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Figure \(step.rawValue): \(step.spokenTitle)"))
    }
}

private struct PipelineCanvas: View {

    let step: PipelineStep

    private let component = PipelineTuning.component
    private let region = PipelineTuning.region
    private let regionShape = RoundedRectangle(cornerRadius: PipelineTuning.regionCorner, style: .continuous)

    var body: some View {
        ZStack {
            switch step {
            case .capture:
                PipelineBackdrop()
                PipelineSample(step: step)
                    .clipShape(regionShape)
                PipelineRegionOutline()
                PipelineComponentOutline(isDashed: false)
                PipelineOutsetMarker()
            case .blur, .untint, .boost:
                V2Surface.canvas
                PipelineSample(step: step)
                    .clipShape(regionShape)
                PipelineRegionOutline()
                PipelineComponentOutline(isDashed: false)
            case .mask, .region:
                V2Surface.canvas
                PipelineComponentOutline(isDashed: true)
                PipelineRim(edges: step == .region ? PipelineTuning.edges : .all)
            case .blend:
                PipelineBackdrop()
                Capsule()
                    .fill(Color.black.opacity(0.84))
                    .frame(width: component.width, height: component.height)
                PipelineRim(edges: PipelineTuning.edges)
                    .blendMode(.plusLighter)
                Capsule()
                    .strokeBorder(V2Surface.hairlineStrong, lineWidth: 1)
                    .frame(width: component.width, height: component.height)
            }
        }
        .frame(width: PipelineTuning.canvas.width, height: PipelineTuning.canvas.height)
        .clipped()
    }
}

private struct PipelineRim: View {

    let edges: Edge.Set

    var body: some View {
        PipelineSample(step: .boost, showsGaps: false)
            .padding(-PipelineTuning.outset)
            .frame(width: PipelineTuning.component.width, height: PipelineTuning.component.height)
            .mask { PipelineRimMask(edges: edges) }
    }
}

private struct PipelineRegionOutline: View {

    var body: some View {
        RoundedRectangle(cornerRadius: PipelineTuning.regionCorner, style: .continuous)
            .strokeBorder(Color.white.opacity(0.64), style: StrokeStyle(lineWidth: 1.2, dash: [5, 5]))
            .frame(width: PipelineTuning.region.width, height: PipelineTuning.region.height)
    }
}

private struct PipelineComponentOutline: View {

    let isDashed: Bool

    var body: some View {
        Capsule()
            .strokeBorder(
                Color.white.opacity(isDashed ? 0.24 : 0.9),
                style: StrokeStyle(lineWidth: isDashed ? 1 : 1.5, dash: isDashed ? [4, 5] : [])
            )
            .frame(width: PipelineTuning.component.width, height: PipelineTuning.component.height)
    }
}

private struct PipelineOutsetMarker: View {

    var body: some View {
        HStack(spacing: 6) {
            Rectangle().frame(width: 1, height: 10)
            Rectangle().frame(width: PipelineTuning.outset - 14, height: 1)
            Rectangle().frame(width: 1, height: 10)
        }
        .foregroundStyle(Color.white.opacity(0.8))
        .overlay(alignment: .top) {
            Text(verbatim: "64 pt")
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundStyle(V2Ink.primary)
                .fixedSize()
                .offset(y: -20)
        }
        .offset(x: -(PipelineTuning.component.width / 2 + PipelineTuning.outset / 2))
    }
}
