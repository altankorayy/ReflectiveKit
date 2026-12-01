//
//  PipelineRimMask.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct PipelineRimMask: View {

    let edges: Edge.Set

    var body: some View {
        ZStack {
            Capsule().strokeBorder(lineWidth: PipelineTuning.lineWidth)
            Capsule()
                .strokeBorder(lineWidth: PipelineTuning.bloomWidth)
                .opacity(PipelineTuning.bloomOpacity)
        }
        .mask { PipelineRegionMask(edges: edges) }
    }
}

struct PipelineRegionMask: View {

    let edges: Edge.Set

    private static let sides: [(Edge.Set, UnitPoint)] = [
        (.top, .top), (.bottom, .bottom), (.leading, .leading), (.trailing, .trailing)
    ]

    var body: some View {
        ZStack {
            if edges == .all {
                Rectangle()
            } else {
                ForEach(Self.sides.indices, id: \.self) { index in
                    let side = Self.sides[index]
                    if edges.contains(side.0) {
                        LinearGradient(stops: Self.stops, startPoint: side.1, endPoint: .center)
                    }
                }
            }
        }
    }

    private static var stops: [Gradient.Stop] {
        let steps = PipelineTuning.regionSteps
        let width = 1 / Double(steps.count)
        return steps.enumerated().flatMap { index, level in
            [
                Gradient.Stop(color: .black.opacity(level), location: Double(index) * width),
                Gradient.Stop(color: .black.opacity(level), location: Double(index + 1) * width)
            ]
        }
    }
}
