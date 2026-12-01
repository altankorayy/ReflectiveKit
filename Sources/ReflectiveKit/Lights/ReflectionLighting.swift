//
//  ReflectionLighting.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

extension View {

    public func reflectionLight(_ color: Color?) -> some View {
        anchorPreference(key: ReflectionLightPreference.self, value: .bounds) { bounds in
            color.map { [ReflectionLightSource(color: $0, bounds: bounds)] } ?? []
        }
    }

    public func reflectionLighting() -> some View {
        modifier(ReflectionLightingScope())
    }
}

struct ReflectionLight: Equatable, Sendable {
    let color: Color
    let frame: CGRect
}

struct ReflectionGlint: Equatable, Sendable {
    let color: Color
    let center: UnitPoint
    let strength: Double
    let reach: CGFloat
    let litEdge: UnitPoint?
}

enum ReflectionGlintMath {

    static let space = "ReflectiveKit.ReflectionLighting"

    static func glints(from lights: [ReflectionLight], on surface: CGRect, lighting: Reflection.Lighting) -> [ReflectionGlint] {
        lights.compactMap { glint(from: $0, on: surface, lighting: lighting) }
    }

    static func glint(from light: ReflectionLight, on surface: CGRect, lighting: Reflection.Lighting) -> ReflectionGlint? {
        guard surface.width > 0, surface.height > 0, !light.frame.isEmpty else { return nil }
        let source = CGPoint(x: light.frame.midX, y: light.frame.midY)
        let nearest = CGPoint(
            x: min(max(source.x, surface.minX), surface.maxX),
            y: min(max(source.y, surface.minY), surface.maxY)
        )
        let radius = min(light.frame.width, light.frame.height) / 2
        let distance = hypot(source.x - nearest.x, source.y - nearest.y)
        let gap = max(0, distance - radius)
        let falloff = 1 - gap / lighting.range
        guard falloff > 0 else { return nil }
        let spread = radius * lighting.spread + gap * lighting.travel
        return ReflectionGlint(
            color: light.color,
            center: UnitPoint(
                x: (nearest.x - surface.minX) / surface.width,
                y: (nearest.y - surface.minY) / surface.height
            ),
            strength: lighting.peak * falloff * falloff,
            reach: min(max(spread, lighting.reach.lowerBound), lighting.reach.upperBound),
            litEdge: litEdge(toward: source, from: nearest, distance: distance, size: surface.size)
        )
    }

    static func litEdge(toward source: CGPoint, from nearest: CGPoint, distance: CGFloat, size: CGSize) -> UnitPoint? {
        guard distance > 0 else { return nil }
        let directionX = (source.x - nearest.x) / distance
        let directionY = (source.y - nearest.y) / distance
        let extent = abs(directionX) * size.width / 2 + abs(directionY) * size.height / 2
        return UnitPoint(
            x: 0.5 + directionX * extent / size.width,
            y: 0.5 + directionY * extent / size.height
        )
    }

    static func settled(_ frame: CGRect) -> CGRect {
        CGRect(
            x: frame.minX.rounded(),
            y: frame.minY.rounded(),
            width: frame.width.rounded(),
            height: frame.height.rounded()
        )
    }
}

// MARK: - Rendering

struct ReflectionGlints<Surface: InsettableShape>: View {

    let shape: Surface
    let reflection: Reflection

    @Environment(\.reflectionLights) private var lights

    var body: some View {
        if !lights.isEmpty {
            GeometryReader { proxy in
                let surface = proxy.frame(in: .named(ReflectionGlintMath.space))
                let glints = ReflectionGlintMath.glints(from: lights, on: surface, lighting: reflection.lighting)
                ZStack {
                    ForEach(glints.indices, id: \.self) { index in
                        ReflectionGlintStroke(shape: shape, glint: glints[index], reflection: reflection)
                    }
                }
            }
            .mask { ReflectionRegion(edges: reflection.edges, reach: reflection.edgeReach) }
            .opacity(reflection.intensity)
            .blendMode(reflection.blendMode)
        }
    }
}

private struct ReflectionGlintStroke<Surface: InsettableShape>: View {

    let shape: Surface
    let glint: ReflectionGlint
    let reflection: Reflection

    var body: some View {
        let bloom = reflection.lighting.bloom
        ZStack {
            shape
                .strokeBorder(gradient, lineWidth: bloom.width)
                .blur(radius: bloom.blur)
                .opacity(bloom.opacity)
                .clipShape(shape)
            shape.strokeBorder(gradient, lineWidth: reflection.lineWidth)
        }
        .mask {
            if let litEdge = glint.litEdge {
                ReflectionRegion.ramp(from: litEdge, reach: reflection.edgeReach)
            } else {
                Rectangle()
            }
        }
    }

    private var gradient: RadialGradient {
        RadialGradient(
            colors: [glint.color.opacity(glint.strength), glint.color.opacity(0)],
            center: glint.center,
            startRadius: 0,
            endRadius: glint.reach
        )
    }
}

// MARK: - Scope

private struct ReflectionLightingScope: ViewModifier {

    @State private var lights: [ReflectionLight] = []

    func body(content: Content) -> some View {
        content
            .environment(\.reflectionLights, lights)
            .coordinateSpace(.named(ReflectionGlintMath.space))
            .backgroundPreferenceValue(ReflectionLightPreference.self) { sources in
                GeometryReader { proxy in
                    let resolved = sources.map {
                        ReflectionLight(color: $0.color, frame: ReflectionGlintMath.settled(proxy[$0.bounds]))
                    }
                    Color.clear.onChange(of: resolved, initial: true) { _, next in
                        lights = next
                    }
                }
            }
    }
}

struct ReflectionLightSource {
    let color: Color
    let bounds: Anchor<CGRect>
}

struct ReflectionLightPreference: PreferenceKey {

    static var defaultValue: [ReflectionLightSource] { [] }

    static func reduce(value: inout [ReflectionLightSource], nextValue: () -> [ReflectionLightSource]) {
        value.append(contentsOf: nextValue())
    }
}

private struct ReflectionLightsKey: EnvironmentKey {
    static let defaultValue: [ReflectionLight] = []
}

extension EnvironmentValues {

    var reflectionLights: [ReflectionLight] {
        get { self[ReflectionLightsKey.self] }
        set { self[ReflectionLightsKey.self] = newValue }
    }
}
