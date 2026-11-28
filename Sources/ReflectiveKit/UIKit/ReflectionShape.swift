//
//  ReflectionShape.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

public struct ReflectionShape: Sendable {

    enum Kind: Sendable {
        case automatic
        case capsule
        case circle
        case rect(cornerRadius: CGFloat, style: RoundedCornerStyle)
        case custom(AnyReflectionShape)
    }

    let kind: Kind

    public static let automatic = ReflectionShape(kind: .automatic)
    public static let capsule = ReflectionShape(kind: .capsule)
    public static let circle = ReflectionShape(kind: .circle)

    public static func rect(cornerRadius: CGFloat = 0, style: RoundedCornerStyle = .continuous) -> ReflectionShape {
        ReflectionShape(kind: .rect(cornerRadius: cornerRadius, style: style))
    }

    public static func shape(_ shape: some InsettableShape) -> ReflectionShape {
        ReflectionShape(kind: .custom(AnyReflectionShape(shape)))
    }

    var isAutomatic: Bool {
        if case .automatic = kind { return true }
        return false
    }

    func rendersSame(as other: ReflectionShape) -> Bool {
        switch (kind, other.kind) {
        case (.automatic, .automatic), (.capsule, .capsule), (.circle, .circle): true
        case let (.rect(radius, style), .rect(otherRadius, otherStyle)): radius == otherRadius && style == otherStyle
        default: false
        }
    }

    func resolved(automatic: ReflectionCornerShape) -> AnyReflectionShape {
        switch kind {
        case .automatic: automatic.shape
        case .capsule: AnyReflectionShape(Capsule())
        case .circle: AnyReflectionShape(Circle())
        case .rect(let radius, let style): ReflectionCornerShape.rounded(radius, style: style).shape
        case .custom(let shape): shape
        }
    }
}

// MARK: - Host corners

struct ReflectionCorners: Hashable, Sendable {

    var topLeft: CGFloat
    var topRight: CGFloat
    var bottomLeft: CGFloat
    var bottomRight: CGFloat
    var style: RoundedCornerStyle

    init(topLeft: CGFloat, topRight: CGFloat, bottomLeft: CGFloat, bottomRight: CGFloat, style: RoundedCornerStyle) {
        self.topLeft = topLeft
        self.topRight = topRight
        self.bottomLeft = bottomLeft
        self.bottomRight = bottomRight
        self.style = style
    }

    init(radius: CGFloat, style: RoundedCornerStyle) {
        self.init(topLeft: radius, topRight: radius, bottomLeft: radius, bottomRight: radius, style: style)
    }

    static let square = ReflectionCorners(radius: 0, style: .circular)

    func merged(with other: ReflectionCorners) -> ReflectionCorners {
        ReflectionCorners(
            topLeft: max(topLeft, other.topLeft),
            topRight: max(topRight, other.topRight),
            bottomLeft: max(bottomLeft, other.bottomLeft),
            bottomRight: max(bottomRight, other.bottomRight),
            style: style
        )
    }
}

// MARK: - Resolution

enum ReflectionCornerShape: Equatable, Sendable {
    case rectangle
    case rounded(CGFloat, style: RoundedCornerStyle)
    case uneven(RectangleCornerRadii, style: RoundedCornerStyle)
    case capsule(style: RoundedCornerStyle)

    static let capsuleTolerance: CGFloat = 0.01

    init(corners: ReflectionCorners, size: CGSize, layoutDirection: LayoutDirection) {
        let limit = max(0, min(size.width, size.height) / 2)
        let clamp = { (radius: CGFloat) in min(max(0, radius), limit) }
        let topLeft = clamp(corners.topLeft)
        let topRight = clamp(corners.topRight)
        let bottomLeft = clamp(corners.bottomLeft)
        let bottomRight = clamp(corners.bottomRight)
        guard topLeft == topRight, topLeft == bottomLeft, topLeft == bottomRight else {
            let isLeftToRight = layoutDirection == .leftToRight
            self = .uneven(
                RectangleCornerRadii(
                    topLeading: isLeftToRight ? topLeft : topRight,
                    bottomLeading: isLeftToRight ? bottomLeft : bottomRight,
                    bottomTrailing: isLeftToRight ? bottomRight : bottomLeft,
                    topTrailing: isLeftToRight ? topRight : topLeft
                ),
                style: corners.style
            )
            return
        }
        if topLeft <= 0 {
            self = .rectangle
        } else if topLeft >= limit - Self.capsuleTolerance {
            self = .capsule(style: corners.style)
        } else {
            self = .rounded(topLeft, style: corners.style)
        }
    }

    var shape: AnyReflectionShape {
        switch self {
        case .rectangle: AnyReflectionShape(Rectangle())
        case .rounded(let radius, let style): AnyReflectionShape(RoundedRectangle(cornerRadius: radius, style: style))
        case .uneven(let radii, let style): AnyReflectionShape(UnevenRoundedRectangle(cornerRadii: radii, style: style))
        case .capsule(let style): AnyReflectionShape(Capsule(style: style))
        }
    }
}

// MARK: - Type erasure

struct AnyReflectionShape: InsettableShape {

    private let base: any InsettableShape

    init(_ base: some InsettableShape) {
        if let erased = base as? AnyReflectionShape {
            self = erased
        } else {
            self.base = base
        }
    }

    nonisolated func path(in rect: CGRect) -> Path {
        base.path(in: rect)
    }

    nonisolated func inset(by amount: CGFloat) -> AnyReflectionShape {
        AnyReflectionShape(base.inset(by: amount))
    }

    nonisolated var layoutDirectionBehavior: LayoutDirectionBehavior {
        base.layoutDirectionBehavior
    }

    nonisolated func sizeThatFits(_ proposal: ProposedViewSize) -> CGSize {
        base.sizeThatFits(proposal)
    }
}
