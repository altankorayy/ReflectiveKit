//
//  ReflectionTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI
import Testing

@testable import ReflectiveKit

@Suite("Reflection")
struct ReflectionTests {

    @Test("The rim preset is the default reflection, with the reference look")
    func rimPreset() {
        let rim = Reflection.rim

        #expect(rim == Reflection())
        #expect(rim.edges == .all)
        #expect(rim.style == .rim)
        #expect(rim.lineWidth == 1.5)
        #expect(rim.bloom == Reflection.Bloom(width: 8, blur: 5, opacity: 0.5))
        #expect(rim.edgeReach == 1)
        #expect(rim.intensity == 1)
        #expect(rim.isVisible)
    }

    @Test("Sampling defaults match the reference backdrop sample")
    func samplingDefaults() {
        let sampling = Reflection.Sampling.default

        #expect(sampling.isEnabled)
        #expect(sampling.radius == 32)
        #expect(sampling.outset == 64)
        #expect(sampling.saturation == 2.5)
        #expect(sampling.contrast == 1.5)
        #expect(sampling.brightness == nil)
        #expect(abs(sampling.resolvedBrightness - (0.5 - 0.5 / 1.5)) < 1e-12)
        #expect(Reflection.rim.sampling == sampling)
    }

    @Test("An explicit brightness wins over the lift derived from contrast")
    func explicitBrightness() {
        #expect(Reflection.rim.brightness(0.2).sampling.resolvedBrightness == 0.2)
        #expect(abs(Reflection.rim.contrast(2).sampling.resolvedBrightness - 0.25) < 1e-12)
        #expect(Reflection.rim.brightness(0.2).brightness(nil).sampling.brightness == nil)
    }

    @Test("The sampled light is multiplied, so a black backdrop adds no light")
    func sampledLightKeepsBlack() {
        let sampling = Reflection.Sampling.default
        let gain = sampling.contrast
        let lift = sampling.resolvedBrightness
        let lit: (Double) -> Double = { ($0 + lift - 0.5) * gain + 0.5 }

        #expect(gain > 1)
        #expect(abs(lit(0)) < 1e-9)
        #expect(abs(lit(0.4) - 0.4 * gain) < 1e-9)
    }

    @Test("Lighting defaults match the reference glints")
    func lightingDefaults() {
        let lighting = Reflection.Lighting.default

        #expect(lighting.peak == 0.8)
        #expect(lighting.range == 240)
        #expect(lighting.reach == 56...260)
        #expect(lighting.spread == 1.3)
        #expect(lighting.travel == 1)
        #expect(lighting.bloom == Reflection.Bloom.lightGlint)
        #expect(Reflection.Bloom.lightGlint == Reflection.Bloom(width: 10, blur: 6, opacity: 0.35))
        #expect(Reflection.rim.lighting == lighting)
    }

    @Test("A solid reflection lays an opaque canvas line under the sample and drops the bloom")
    func solidPreset() {
        let solid = Reflection.solid()
        let black = Reflection.solid(.black)

        #expect(solid.style == .solid(Color(red: 11 / 255, green: 11 / 255, blue: 11 / 255)))
        #expect(black.style == .solid(.black))
        #expect(solid.appliedBloomOpacity == 0)
        #expect(solid.backingOpacity == 1)
        #expect(Reflection.rim.appliedBloomOpacity == 0.5)
        #expect(Reflection.rim.backingOpacity == 0)
        #expect(solid.bloom == Reflection.rim.bloom)
        #expect(solid.lineWidth == Reflection.rim.lineWidth)
    }

    @Test("The bare solid style uses the default #0B0B0B backing, the same one Reflection.solid() uses")
    func solidStyleDefault() {
        let style: Reflection.Style = .solid
        let request: Reflection.Style? = .solid

        #expect(style == .solid(Color(red: 11 / 255, green: 11 / 255, blue: 11 / 255)))
        #expect(request == style)
        #expect(Reflection.solid().style == style)
        #expect(Reflection.rim.style(.solid) == Reflection.solid())
        #expect(ReflectionRequest.edges(.bottom, style: .solid).resolved(defaults: .rim) == Reflection.solid().edges(.bottom))
    }

    @Test("A solid style with any other colour still renders as solid, not as the default colour only")
    func solidStyleMatchesAnyColour() {
        let red = Reflection.rim.style(.solid(.red))

        #expect(red.style != .solid)
        #expect(red.backingOpacity == 1)
        #expect(red.appliedBloomOpacity == 0)
        #expect(red.backing == .red)
    }

    @Test("Builders return a changed copy and leave the original untouched")
    func builders() {
        let original = Reflection.rim
        let changed = original
            .edges(.top)
            .style(.solid(.red))
            .lineWidth(2)
            .bloom(width: 12, blur: 4, opacity: 0.25)
            .saturation(3)
            .contrast(2)
            .brightness(0.1)
            .sampleRadius(20)
            .sampleOutset(40)
            .sampling(false)
            .intensity(0.5)
            .edgeReach(0.6)

        #expect(original == .rim)
        #expect(changed.edges == .top)
        #expect(changed.style == .solid(.red))
        #expect(changed.lineWidth == 2)
        #expect(changed.bloom == Reflection.Bloom(width: 12, blur: 4, opacity: 0.25))
        #expect(changed.sampling.saturation == 3)
        #expect(changed.sampling.contrast == 2)
        #expect(changed.sampling.brightness == 0.1)
        #expect(changed.sampling.radius == 20)
        #expect(changed.sampling.outset == 40)
        #expect(!changed.sampling.isEnabled)
        #expect(changed.intensity == 0.5)
        #expect(changed.edgeReach == 0.6)
        #expect(changed != original)
    }

    @Test("Whole-value builders replace lighting, sampling, bloom and blend mode; the Bool sampling builder still toggles")
    func wholeValueBuilders() {
        let lighting = Reflection.Lighting(peak: 0.4, range: 120)
        let sampling = Reflection.Sampling(radius: 12, saturation: 1)
        let bloom = Reflection.Bloom(width: 3, blur: 2, opacity: 0.1)
        let changed = Reflection.rim.lighting(lighting).sampling(sampling).bloom(bloom).blendMode(.screen)

        #expect(changed.lighting == lighting)
        #expect(changed.sampling == sampling)
        #expect(changed.bloom == bloom)
        #expect(changed.blendMode == .screen)
        #expect(!changed.sampling(false).sampling.isEnabled)
        #expect(changed.sampling(false).sampling.radius == 12)
    }

    @Test("Reflections blend with plus-lighter by default, and the blend mode takes part in equality and hashing")
    func blendMode() {
        #expect(Reflection.rim.blendMode == .plusLighter)
        #expect(Reflection.solid().blendMode == .plusLighter)
        let screen = Reflection.rim.blendMode(.screen)
        #expect(screen != .rim)
        #expect(Set([Reflection.rim, screen, Reflection.rim.blendMode(.plusLighter)]).count == 2)
        #expect(screen.hashValue == Reflection(blendMode: .screen).hashValue)
    }

    @Test("A bloom builder changes only the values it is given")
    func partialBloom() {
        let bloom = Reflection.rim.bloom(opacity: 0.2).bloom

        #expect(bloom == Reflection.Bloom(width: 8, blur: 5, opacity: 0.2))
    }

    @Test("A reflection with no edges, no intensity or no reach draws nothing")
    func visibility() {
        #expect(!Reflection.rim.edges([]).isVisible)
        #expect(!Reflection.solid().edges([]).isVisible)
        #expect(!Reflection.rim.intensity(0).isVisible)
        #expect(!Reflection.rim.edgeReach(0).isVisible)
        #expect(Reflection.rim.edges(.bottom).isVisible)
        #expect(Reflection.rim.sampling(false).isVisible)
    }

    @Test("Equal reflections hash equally, and edges take part in equality")
    func hashing() {
        let top = Reflection.rim.edges(.top)
        let bottom = Reflection.rim.edges(.bottom)

        #expect(Set([Reflection.rim, Reflection(), top, bottom]).count == 3)
        #expect(top != bottom)
        #expect(top.hashValue == Reflection.rim.edges(.top).hashValue)
    }

    @Test("Each modifier overload resolves to the reflection it promises")
    func requests() {
        let defaults = Reflection.rim.lineWidth(3)

        #expect(ReflectionRequest.edges(.all, style: nil).resolved(defaults: defaults) == defaults)
        #expect(ReflectionRequest.edges(.bottom, style: nil).resolved(defaults: defaults) == defaults.edges(.bottom))
        #expect(ReflectionRequest.edges(.bottom, style: .solid(.black)).resolved(defaults: defaults)
            == defaults.edges(.bottom).style(.solid(.black)))
        #expect(ReflectionRequest.edges(.top, style: nil).resolved(defaults: .solid(.black))
            == Reflection.solid(.black).edges(.top))
        #expect(ReflectionRequest.edges([], style: .rim).resolved(defaults: defaults) == nil)
        #expect(ReflectionRequest.edges(nil, style: nil).resolved(defaults: .rim.edges(.bottom)) == .rim.edges(.bottom))
        #expect(ReflectionRequest.edges(nil, style: .solid).resolved(defaults: .rim.edges(.bottom))
            == Reflection.solid().edges(.bottom))
        #expect(ReflectionRequest.explicit(.rim.lineWidth(2)).resolved(defaults: defaults) == .rim.lineWidth(2))
        #expect(ReflectionRequest.explicit(nil).resolved(defaults: defaults) == nil)
        #expect(ReflectionRequest.explicit(.rim.edges([])).resolved(defaults: defaults) == nil)
        #expect(ReflectionRequest.enabled(true).resolved(defaults: defaults) == defaults)
        #expect(ReflectionRequest.enabled(false).resolved(defaults: defaults) == nil)
    }
}
