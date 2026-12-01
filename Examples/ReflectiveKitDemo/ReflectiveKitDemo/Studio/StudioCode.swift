//
//  StudioCode.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

enum StudioCode {

    static func snippet(for config: StudioConfig) -> String {
        let reflection = config.reflection
        let builders = builders(for: reflection)
        var lines: [String] = []
        let call: String
        if !config.isSolid && Self.builders(for: reflection.edges(Reflection.rim.edges)).isEmpty {
            call = reflection.edges == .all ? ".reflective()" : ".reflective(\(edges(reflection.edges)))"
        } else {
            lines.append("let reflection = " + (config.isSolid ? "Reflection.solid()" : "Reflection.rim"))
            lines += builders.map { "    " + $0 }
            lines.append("")
            call = ".reflective(reflection)"
        }
        lines.append("PlayerBar()")
        lines.append("    " + call)
        lines.append("    " + surface)
        return lines.joined(separator: "\n")
    }

    private static var surface: String {
        if #available(iOS 26, *) {
            ".glassEffect(.clear, in: Capsule())"
        } else {
            ".background(.ultraThinMaterial, in: Capsule())"
        }
    }

    static func builders(for reflection: Reflection) -> [String] {
        let rim = Reflection.rim
        var builders: [String] = []
        if reflection.edges != rim.edges {
            builders.append(".edges(\(edges(reflection.edges)))")
        }
        if number(reflection.lineWidth) != number(rim.lineWidth) {
            builders.append(".lineWidth(\(number(reflection.lineWidth)))")
        }
        if number(reflection.bloom.opacity) != number(rim.bloom.opacity) {
            builders.append(".bloom(opacity: \(number(reflection.bloom.opacity)))")
        }
        let sampling = reflection.sampling
        if !sampling.isEnabled {
            builders.append(".sampling(false)")
        } else {
            builders += samplingBuilders(for: sampling)
        }
        if number(reflection.edgeReach) != number(rim.edgeReach) {
            builders.append(".edgeReach(\(number(reflection.edgeReach)))")
        }
        if number(reflection.intensity) != number(rim.intensity) {
            builders.append(".intensity(\(number(reflection.intensity)))")
        }
        if reflection.blendMode != rim.blendMode {
            builders.append(".blendMode(.\(StudioBlend(reflection.blendMode).code))")
        }
        return builders
    }

    private static func samplingBuilders(for sampling: Reflection.Sampling) -> [String] {
        let rim = Reflection.rim
        var builders: [String] = []
        if number(sampling.radius) != number(rim.sampling.radius) {
            builders.append(".sampleRadius(\(number(sampling.radius)))")
        }
        if number(sampling.outset) != number(rim.sampling.outset) {
            builders.append(".sampleOutset(\(number(sampling.outset)))")
        }
        if number(sampling.saturation) != number(rim.sampling.saturation) {
            builders.append(".saturation(\(number(sampling.saturation)))")
        }
        if number(sampling.contrast) != number(rim.sampling.contrast) {
            builders.append(".contrast(\(number(sampling.contrast)))")
        }
        if let brightness = sampling.brightness {
            builders.append(".brightness(\(number(brightness)))")
        }
        return builders
    }

    static func edges(_ edges: Edge.Set) -> String {
        if edges == .all { return ".all" }
        if edges.isEmpty { return "[]" }
        if edges == .horizontal { return ".horizontal" }
        if edges == .vertical { return ".vertical" }
        let names: [(Edge.Set, String)] = [(.top, ".top"), (.bottom, ".bottom"), (.leading, ".leading"), (.trailing, ".trailing")]
        let contained = names.filter { edges.contains($0.0) }.map(\.1)
        return contained.count == 1 ? contained[0] : "[" + contained.joined(separator: ", ") + "]"
    }

    static func number(_ value: some BinaryFloatingPoint) -> String {
        let rounded = (Double(value) * 100).rounded() / 100
        if rounded == rounded.rounded() {
            return String(Int(rounded))
        }
        return String(format: "%g", rounded)
    }
}
