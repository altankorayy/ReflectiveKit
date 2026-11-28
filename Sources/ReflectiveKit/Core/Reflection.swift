//
//  Reflection.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

public struct Reflection: Hashable, Sendable {

    public enum Style: Hashable, Sendable {
        case rim
        case solid(Color)
    }

    public struct Bloom: Hashable, Sendable {

        public var width: CGFloat
        public var blur: CGFloat
        public var opacity: Double

        public init(width: CGFloat, blur: CGFloat, opacity: Double) {
            self.width = width
            self.blur = blur
            self.opacity = opacity
        }
    }

    public struct Sampling: Hashable, Sendable {

        public var isEnabled: Bool
        public var radius: CGFloat
        public var outset: CGFloat
        public var saturation: Double
        public var contrast: Double
        public var brightness: Double?

        public init(
            isEnabled: Bool = true,
            radius: CGFloat = 32,
            outset: CGFloat = 64,
            saturation: Double = 2.5,
            contrast: Double = 1.5,
            brightness: Double? = nil
        ) {
            self.isEnabled = isEnabled
            self.radius = radius
            self.outset = outset
            self.saturation = saturation
            self.contrast = contrast
            self.brightness = brightness
        }

        public var resolvedBrightness: Double {
            if let brightness {
                return brightness
            }
            return contrast > 0 ? 0.5 - 0.5 / contrast : 0
        }
    }

    public struct Lighting: Hashable, Sendable {

        public var peak: Double
        public var range: CGFloat
        public var reach: ClosedRange<CGFloat>
        public var spread: CGFloat
        public var travel: CGFloat
        public var bloom: Bloom

        public init(
            peak: Double = 0.8,
            range: CGFloat = 240,
            reach: ClosedRange<CGFloat> = 56...260,
            spread: CGFloat = 1.3,
            travel: CGFloat = 1,
            bloom: Bloom = .lightGlint
        ) {
            self.peak = peak
            self.range = range
            self.reach = reach
            self.spread = spread
            self.travel = travel
            self.bloom = bloom
        }
    }

    public var edges: Edge.Set
    public var style: Style
    public var lineWidth: CGFloat
    public var bloom: Bloom
    public var sampling: Sampling
    public var lighting: Lighting
    public var edgeReach: Double
    public var intensity: Double
    public var blendMode: BlendMode

    public init(
        edges: Edge.Set = .all,
        style: Style = .rim,
        lineWidth: CGFloat = 1.5,
        bloom: Bloom = .rim,
        sampling: Sampling = .default,
        lighting: Lighting = .default,
        edgeReach: Double = 1,
        intensity: Double = 1,
        blendMode: BlendMode = .plusLighter
    ) {
        self.edges = edges
        self.style = style
        self.lineWidth = lineWidth
        self.bloom = bloom
        self.sampling = sampling
        self.lighting = lighting
        self.edgeReach = edgeReach
        self.intensity = intensity
        self.blendMode = blendMode
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(edges.rawValue)
        hasher.combine(style)
        hasher.combine(lineWidth)
        hasher.combine(bloom)
        hasher.combine(sampling)
        hasher.combine(lighting)
        hasher.combine(edgeReach)
        hasher.combine(intensity)
        hasher.combine(blendMode)
    }

    public var isVisible: Bool {
        !edges.isEmpty && intensity > 0 && edgeReach > 0
    }
}

// MARK: - Presets

extension Reflection {

    public static let rim = Reflection()

    @usableFromInline
    static let defaultSolidBacking = Color(red: 11 / 255, green: 11 / 255, blue: 11 / 255)

    public static func solid(_ backing: Color = defaultSolidBacking) -> Reflection {
        Reflection(style: .solid(backing))
    }
}

extension Reflection.Style {

    public static var solid: Reflection.Style {
        .solid(Reflection.defaultSolidBacking)
    }
}

extension Reflection.Bloom {

    public static let rim = Reflection.Bloom(width: 8, blur: 5, opacity: 0.5)
    public static let lightGlint = Reflection.Bloom(width: 10, blur: 6, opacity: 0.35)
}

extension Reflection.Sampling {

    public static let `default` = Reflection.Sampling()
}

extension Reflection.Lighting {

    public static let `default` = Reflection.Lighting()
}

// MARK: - Builders

extension Reflection {

    public func edges(_ edges: Edge.Set) -> Reflection {
        with { $0.edges = edges }
    }

    public func style(_ style: Style) -> Reflection {
        with { $0.style = style }
    }

    public func lineWidth(_ lineWidth: CGFloat) -> Reflection {
        with { $0.lineWidth = lineWidth }
    }

    public func bloom(width: CGFloat? = nil, blur: CGFloat? = nil, opacity: Double? = nil) -> Reflection {
        with {
            $0.bloom.width = width ?? $0.bloom.width
            $0.bloom.blur = blur ?? $0.bloom.blur
            $0.bloom.opacity = opacity ?? $0.bloom.opacity
        }
    }

    public func saturation(_ saturation: Double) -> Reflection {
        with { $0.sampling.saturation = saturation }
    }

    public func contrast(_ contrast: Double) -> Reflection {
        with { $0.sampling.contrast = contrast }
    }

    public func brightness(_ brightness: Double?) -> Reflection {
        with { $0.sampling.brightness = brightness }
    }

    public func sampleRadius(_ radius: CGFloat) -> Reflection {
        with { $0.sampling.radius = radius }
    }

    public func sampleOutset(_ outset: CGFloat) -> Reflection {
        with { $0.sampling.outset = outset }
    }

    public func sampling(_ isEnabled: Bool) -> Reflection {
        with { $0.sampling.isEnabled = isEnabled }
    }

    public func sampling(_ sampling: Sampling) -> Reflection {
        with { $0.sampling = sampling }
    }

    public func bloom(_ bloom: Bloom) -> Reflection {
        with { $0.bloom = bloom }
    }

    public func lighting(_ lighting: Lighting) -> Reflection {
        with { $0.lighting = lighting }
    }

    public func blendMode(_ blendMode: BlendMode) -> Reflection {
        with { $0.blendMode = blendMode }
    }

    public func intensity(_ intensity: Double) -> Reflection {
        with { $0.intensity = intensity }
    }

    public func edgeReach(_ edgeReach: Double) -> Reflection {
        with { $0.edgeReach = edgeReach }
    }

    private func with(_ change: (inout Reflection) -> Void) -> Reflection {
        var copy = self
        change(&copy)
        return copy
    }
}

// MARK: - Rendering values

extension Reflection {

    var backing: Color {
        switch style {
        case .rim: .clear
        case .solid(let color): color
        }
    }

    var backingOpacity: Double {
        switch style {
        case .rim: 0
        case .solid: 1
        }
    }

    var appliedBloomOpacity: Double {
        switch style {
        case .rim: bloom.opacity
        case .solid: 0
        }
    }
}
