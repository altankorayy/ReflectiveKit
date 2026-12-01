//
//  ReflectionShapeTests.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI
import Testing

@testable import ReflectiveKit

@Suite("Reflection shape")
struct ReflectionShapeTests {

    private let chip = CGSize(width: 120, height: 40)

    private func resolve(_ corners: ReflectionCorners, size: CGSize? = nil, direction: LayoutDirection = .leftToRight) -> ReflectionCornerShape {
        ReflectionCornerShape(corners: corners, size: size ?? chip, layoutDirection: direction)
    }

    @Test("A host without rounded corners gets a plain rectangle")
    func square() {
        #expect(resolve(.square) == .rectangle)
        #expect(resolve(ReflectionCorners(radius: -4, style: .continuous)) == .rectangle)
    }

    @Test("A uniform radius below half the short side keeps the radius and the corner curve")
    func rounded() {
        #expect(resolve(ReflectionCorners(radius: 12, style: .continuous)) == .rounded(12, style: .continuous))
        #expect(resolve(ReflectionCorners(radius: 12, style: .circular)) == .rounded(12, style: .circular))
    }

    @Test("A radius of half the short side or more becomes a capsule, like Core Animation clamps it")
    func capsule() {
        #expect(resolve(ReflectionCorners(radius: 20, style: .continuous)) == .capsule(style: .continuous))
        #expect(resolve(ReflectionCorners(radius: 999, style: .circular)) == .capsule(style: .circular))
        #expect(resolve(ReflectionCorners(radius: 19.995, style: .continuous)) == .capsule(style: .continuous))
        #expect(resolve(ReflectionCorners(radius: 30, style: .continuous), size: CGSize(width: 60, height: 60)) == .capsule(style: .continuous))
    }

    @Test("A zero-size host draws a rectangle instead of a degenerate capsule")
    func empty() {
        #expect(resolve(ReflectionCorners(radius: 12, style: .continuous), size: .zero) == .rectangle)
    }

    @Test("Masked corners keep their physical side in left-to-right layouts")
    func unevenLeftToRight() {
        let corners = ReflectionCorners(topLeft: 12, topRight: 12, bottomLeft: 0, bottomRight: 0, style: .continuous)
        let radii = RectangleCornerRadii(topLeading: 12, bottomLeading: 0, bottomTrailing: 0, topTrailing: 12)
        #expect(resolve(corners) == .uneven(radii, style: .continuous))
    }

    @Test("Physical corners map to the mirrored leading and trailing corners in right-to-left layouts")
    func unevenRightToLeft() {
        let corners = ReflectionCorners(topLeft: 4, topRight: 8, bottomLeft: 12, bottomRight: 16, style: .circular)
        let leftToRight = RectangleCornerRadii(topLeading: 4, bottomLeading: 12, bottomTrailing: 16, topTrailing: 8)
        let rightToLeft = RectangleCornerRadii(topLeading: 8, bottomLeading: 16, bottomTrailing: 12, topTrailing: 4)
        #expect(resolve(corners) == .uneven(leftToRight, style: .circular))
        #expect(resolve(corners, direction: .rightToLeft) == .uneven(rightToLeft, style: .circular))
    }

    @Test("Uneven radii are clamped to half the short side")
    func unevenClamped() {
        let corners = ReflectionCorners(topLeft: 50, topRight: 50, bottomLeft: 6, bottomRight: 6, style: .continuous)
        let radii = RectangleCornerRadii(topLeading: 20, bottomLeading: 6, bottomTrailing: 6, topTrailing: 20)
        #expect(resolve(corners) == .uneven(radii, style: .continuous))
    }

    @Test("Layer radii and the iOS 26 corner configuration merge per corner, larger wins")
    func merged() {
        let layer = ReflectionCorners(topLeft: 10, topRight: 0, bottomLeft: 10, bottomRight: 0, style: .continuous)
        let configuration = ReflectionCorners(topLeft: 4, topRight: 14, bottomLeft: 0, bottomRight: 0, style: .circular)
        #expect(layer.merged(with: configuration) == ReflectionCorners(topLeft: 10, topRight: 14, bottomLeft: 10, bottomRight: 0, style: .continuous))
        #expect(ReflectionCorners.square.merged(with: .square) == .square)
    }

    @Test("Explicit shapes ignore the host's corners")
    func explicit() {
        let rect = CGRect(origin: .zero, size: chip)
        let host = ReflectionCornerShape.rounded(6, style: .circular)
        #expect(ReflectionShape.capsule.resolved(automatic: host).path(in: rect) == Capsule().path(in: rect))
        #expect(ReflectionShape.circle.resolved(automatic: host).path(in: rect) == Circle().path(in: rect))
        #expect(ReflectionShape.rect(cornerRadius: 16).resolved(automatic: host).path(in: rect)
            == RoundedRectangle(cornerRadius: 16, style: .continuous).path(in: rect))
        #expect(ReflectionShape.rect(cornerRadius: 16, style: .circular).resolved(automatic: host).path(in: rect)
            == RoundedRectangle(cornerRadius: 16, style: .circular).path(in: rect))
        #expect(ReflectionShape.shape(Ellipse()).resolved(automatic: host).path(in: rect) == Ellipse().path(in: rect))
    }

    @Test("Automatic draws the host's resolved shape")
    func automatic() {
        let rect = CGRect(origin: .zero, size: chip)
        #expect(ReflectionShape.automatic.isAutomatic)
        #expect(!ReflectionShape.capsule.isAutomatic)
        #expect(ReflectionShape.automatic.resolved(automatic: .rounded(6, style: .circular)).path(in: rect)
            == RoundedRectangle(cornerRadius: 6, style: .circular).path(in: rect))
        #expect(ReflectionShape.automatic.resolved(automatic: .rectangle).path(in: rect) == Rectangle().path(in: rect))
    }

    @Test("Built-in shapes compare by value so an unchanged shape skips a render; custom shapes always render")
    func rendersSame() {
        #expect(ReflectionShape.automatic.rendersSame(as: .automatic))
        #expect(ReflectionShape.capsule.rendersSame(as: .capsule))
        #expect(ReflectionShape.circle.rendersSame(as: .circle))
        #expect(ReflectionShape.rect(cornerRadius: 12).rendersSame(as: .rect(cornerRadius: 12)))
        #expect(!ReflectionShape.rect(cornerRadius: 12).rendersSame(as: .rect(cornerRadius: 10)))
        #expect(!ReflectionShape.rect(cornerRadius: 12).rendersSame(as: .rect(cornerRadius: 12, style: .circular)))
        #expect(!ReflectionShape.capsule.rendersSame(as: .automatic))
        let custom = ReflectionShape.shape(Ellipse())
        #expect(!custom.rendersSame(as: custom))
    }

    @Test("The type-erased shape insets like the shape it wraps")
    func erasedInset() {
        let rect = CGRect(origin: .zero, size: chip)
        let erased = AnyReflectionShape(RoundedRectangle(cornerRadius: 12))
        #expect(erased.inset(by: 3).path(in: rect) == RoundedRectangle(cornerRadius: 12).inset(by: 3).path(in: rect))
        #expect(AnyReflectionShape(erased).path(in: rect) == erased.path(in: rect))
    }

    @Test("Uneven corners mirror in right-to-left layouts, inset or not, so the leading and trailing mapping holds")
    func unevenMirrors() {
        let shape = ReflectionCornerShape.uneven(RectangleCornerRadii(topLeading: 12), style: .continuous).shape
        #expect(shape.layoutDirectionBehavior == .mirrors)
        #expect(shape.inset(by: 1).layoutDirectionBehavior == .mirrors)
    }
}
