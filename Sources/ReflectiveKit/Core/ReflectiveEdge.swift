//
//  ReflectiveEdge.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

public struct ReflectiveEdge<Surface: InsettableShape>: View {

    private let shape: Surface
    private let explicit: Reflection?

    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.reflectionDefaults) private var defaults

    public init(_ shape: Surface) {
        self.shape = shape
        explicit = nil
    }

    public init(_ shape: Surface, reflection: Reflection) {
        self.shape = shape
        explicit = reflection
    }

    public var body: some View {
        let reflection = explicit ?? defaults
        if !reduceTransparency, reflection.isVisible {
            ZStack {
                ReflectionSample(shape: shape, reflection: reflection)
                ReflectionGlints(shape: shape, reflection: reflection)
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
        }
    }
}

private struct ReflectionSample<Surface: InsettableShape>: View {

    let shape: Surface
    let reflection: Reflection

    var body: some View {
        let sampling = reflection.sampling
        ZStack {
            if case .solid(let backing) = reflection.style {
                shape
                    .strokeBorder(backing, lineWidth: reflection.lineWidth)
                    .mask { region }
                    .opacity(reflection.intensity)
            }
            if sampling.isEnabled {
                ReflectionBackdrop(radius: sampling.radius, outset: sampling.outset)
                    .saturation(sampling.saturation)
                    .brightness(sampling.resolvedBrightness)
                    .contrast(sampling.contrast)
                    .mask { lit.mask { region } }
                    .opacity(reflection.intensity)
                    .blendMode(reflection.blendMode)
            }
        }
    }

    private var region: ReflectionRegion {
        ReflectionRegion(edges: reflection.edges, reach: reflection.edgeReach)
    }

    private var lit: some View {
        ZStack {
            shape.strokeBorder(lineWidth: reflection.lineWidth)
            shape
                .strokeBorder(lineWidth: reflection.bloom.width)
                .blur(radius: reflection.bloom.blur)
                .opacity(reflection.appliedBloomOpacity)
                .clipShape(shape)
        }
    }
}
