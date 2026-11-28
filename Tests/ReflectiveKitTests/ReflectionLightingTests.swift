//
//  ReflectionLightingTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI
import Testing

@testable import ReflectiveKit

@Suite("Reflection lighting")
struct ReflectionLightingTests {

    private let lighting = Reflection.Lighting.default

    private func cast(_ light: ReflectionLight, on surface: CGRect) -> ReflectionGlint? {
        ReflectionGlintMath.glint(from: light, on: surface, lighting: lighting)
    }

    @Test("A light above a surface glints on the top edge, under the light")
    func placement() throws {
        let surface = CGRect(x: 40, y: 300, width: 320, height: 60)
        let light = ReflectionLight(color: .red, frame: CGRect(x: 60, y: 160, width: 80, height: 80))
        let glint = try #require(cast(light, on: surface))

        #expect(glint.center == UnitPoint(x: 0.1875, y: 0))
        #expect(glint.litEdge == UnitPoint(x: 0.5, y: 0))
        #expect(glint.color == .red)
        #expect(glint.strength > 0)
        #expect(glint.strength < lighting.peak)
        #expect(lighting.reach.contains(glint.reach))
    }

    @Test("A light touching the surface glints at full peak, with no lit edge")
    func touching() throws {
        let surface = CGRect(x: 0, y: 400, width: 300, height: 60)
        let touching = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 380, width: 60, height: 60))
        let glint = try #require(cast(touching, on: surface))

        #expect(glint.strength == 0.8)
        #expect(glint.litEdge == nil)
    }

    @Test("A glint weakens with distance and disappears out of range")
    func falloff() throws {
        let surface = CGRect(x: 0, y: 400, width: 300, height: 60)
        let near = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 330, width: 60, height: 60))
        let far = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 180, width: 60, height: 60))
        let gone = ReflectionLight(color: .red, frame: CGRect(x: 100, y: -400, width: 60, height: 60))

        let nearGlint = try #require(cast(near, on: surface))
        let farGlint = try #require(cast(far, on: surface))

        #expect(nearGlint.strength > farGlint.strength)
        #expect(nearGlint.reach < farGlint.reach)
        #expect(cast(gone, on: surface) == nil)
        #expect(ReflectionGlintMath.glints(from: [near, gone, far], on: surface, lighting: lighting).count == 2)
    }

    @Test("A light 240 pt from the surface casts nothing, one just inside range still glints")
    func rangeBoundary() {
        let surface = CGRect(x: 0, y: 400, width: 300, height: 60)
        let atRange = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 100, width: 60, height: 60))
        let inside = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 101, width: 60, height: 60))

        #expect(cast(atRange, on: surface) == nil)
        #expect(cast(inside, on: surface) != nil)
    }

    @Test("A glint's reach is clamped into 56...260")
    func reachClamp() throws {
        let surface = CGRect(x: 0, y: 400, width: 300, height: 60)
        let small = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 396, width: 4, height: 4))
        let large = ReflectionLight(color: .red, frame: CGRect(x: -100, y: -10, width: 400, height: 400))

        #expect(try #require(cast(small, on: surface)).reach == 56)
        #expect(try #require(cast(large, on: surface)).reach == 260)
    }

    @Test("Only the side of the rim that faces the light is lit")
    func litEdge() throws {
        let surface = CGRect(x: 0, y: 200, width: 300, height: 60)
        let below = ReflectionLight(color: .red, frame: CGRect(x: 120, y: 300, width: 60, height: 60))
        let leading = ReflectionLight(color: .red, frame: CGRect(x: -120, y: 200, width: 60, height: 60))
        let corner = ReflectionLight(color: .red, frame: CGRect(x: -90, y: 110, width: 60, height: 60))

        let belowGlint = try #require(cast(below, on: surface))
        let leadingGlint = try #require(cast(leading, on: surface))
        let cornerEdge = try #require(cast(corner, on: surface)?.litEdge)

        #expect(belowGlint.litEdge == UnitPoint(x: 0.5, y: 1))
        #expect(leadingGlint.litEdge == UnitPoint(x: 0, y: 0.5))
        #expect(cornerEdge.x < 0.5)
        #expect(cornerEdge.y < 0.5)
    }

    @Test("A light beside a panel glints on the edge that faces it")
    func panel() {
        let panel = CGRect(x: 36, y: 353, width: 250, height: 228)
        let below = ReflectionLight(color: .red, frame: CGRect(x: 173, y: 594, width: 56, height: 56))
        let far = ReflectionLight(color: .red, frame: CGRect(x: 173, y: 900, width: 56, height: 56))
        let glint = cast(below, on: panel)

        #expect(glint?.center.y == 1)
        #expect((glint?.strength ?? 0) > 0)
        #expect(glint?.litEdge?.y ?? 0 > 0.5)
        #expect(cast(far, on: panel) == nil)
    }

    @Test("A zero-size surface or an empty light casts nothing")
    func degenerate() {
        let light = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 330, width: 60, height: 60))
        let empty = ReflectionLight(color: .red, frame: .zero)

        #expect(cast(light, on: .zero) == nil)
        #expect(cast(light, on: CGRect(x: 0, y: 0, width: 100, height: 0)) == nil)
        #expect(cast(empty, on: CGRect(x: 0, y: 0, width: 100, height: 40)) == nil)
    }

    @Test("Custom lighting changes peak and range")
    func customLighting() throws {
        let surface = CGRect(x: 0, y: 400, width: 300, height: 60)
        let touching = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 380, width: 60, height: 60))
        let far = ReflectionLight(color: .red, frame: CGRect(x: 100, y: 180, width: 60, height: 60))
        var custom = Reflection.Lighting.default
        custom.peak = 0.5
        custom.range = 100

        let touchingGlint = try #require(ReflectionGlintMath.glint(from: touching, on: surface, lighting: custom))

        #expect(touchingGlint.strength == 0.5)
        #expect(ReflectionGlintMath.glint(from: far, on: surface, lighting: custom) == nil)
        #expect(cast(far, on: surface) != nil)
    }

    @Test("Published light frames are rounded so sub-point jitter cannot loop updates")
    func settled() {
        let frame = CGRect(x: 10.4, y: 20.6, width: 99.5, height: 40.49)

        #expect(ReflectionGlintMath.settled(frame) == CGRect(x: 10, y: 21, width: 100, height: 40))
    }
}
