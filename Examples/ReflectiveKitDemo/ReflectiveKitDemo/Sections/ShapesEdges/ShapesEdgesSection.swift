//
//  ShapesEdgesSection.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct ShapesEdgesSection: View {

    @Binding var isReflecting: Bool

    @State private var kind = ShapesEdgesKind.launch
    @State private var edges = ShapesEdgesEdges.launch

    var body: some View {
        V2SectionPage(
            title: "Shapes & edges",
            line: "One glass object. Pick its shape and the edges that catch colour.",
            isReflecting: $isReflecting
        ) {
            ShapesEdgesStage(isReflecting: isReflecting, kind: kind, edges: edges)
        } controls: {
            VStack(spacing: 0) {
                V2TextPicker("Shape", selection: $kind)
                V2TextPicker("Edges", selection: $edges)
            }
            .padding(.top, V2Space.s)
            .overlay(alignment: .top) {
                Rectangle()
                    .fill(V2Surface.hairline)
                    .frame(height: 1)
            }
            .padding(.top, V2Space.s)
        }
        .task { await playScriptedMotion() }
    }

    private func playScriptedMotion() async {
        guard DemoLaunch.isScripted(.shapesAndEdges) else { return }
        let steps: [(ShapesEdgesKind, ShapesEdgesEdges)] = [
            (.capsule, .top), (.circle, .top), (.rounded, .top), (.rounded, .bottom), (.ticket, .bottom), (.capsule, .bottom)
        ]
        var index = 0
        try? await Task.sleep(for: .seconds(1.2))
        while !Task.isCancelled {
            index = (index + 1) % steps.count
            withAnimation(V2Motion.settle) {
                kind = steps[index].0
                edges = steps[index].1
            }
            try? await Task.sleep(for: .seconds(2.4))
        }
    }
}
