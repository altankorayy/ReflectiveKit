//
//  SystemReflectionPlacement.swift
//  ReflectiveKit
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

nonisolated enum SystemReflectionSurface: Hashable, Sendable {
    case capsule
    case rectangle
}

nonisolated struct SystemReflectionLayer: Hashable, Sendable {

    let isHidden: Bool
    let opacity: Float

    init(isHidden: Bool, opacity: Float) {
        self.isHidden = isHidden
        self.opacity = opacity
    }
}

nonisolated struct SystemReflectionNode: Hashable, Sendable {

    let layer: SystemReflectionLayer
    let children: [SystemReflectionNode]

    init(isHidden: Bool = false, opacity: Float = 1, children: [SystemReflectionNode] = []) {
        layer = SystemReflectionLayer(isHidden: isHidden, opacity: opacity)
        self.children = children
    }
}

nonisolated enum SystemReflectionPlacement {

    static let frameTolerance: CGFloat = 0.01
    static let opacityTolerance: CGFloat = 0.001
    static let flatOverhang: CGFloat = 24
    static let minimumExtent: CGFloat = 1
    static let platterHeights: ClosedRange<CGFloat> = 28...72
    static let sharedGlassInset: CGFloat = 2

    static func matches(_ lhs: CGRect, _ rhs: CGRect) -> Bool {
        abs(lhs.minX - rhs.minX) < frameTolerance && abs(lhs.minY - rhs.minY) < frameTolerance
            && abs(lhs.width - rhs.width) < frameTolerance && abs(lhs.height - rhs.height) < frameTolerance
    }

    static func opacity(of chain: [SystemReflectionLayer]) -> CGFloat {
        var opacity: CGFloat = 1
        for layer in chain {
            guard !layer.isHidden else { return 0 }
            opacity *= CGFloat(max(0, min(1, layer.opacity)))
        }
        return opacity
    }

    static func visibility(of nodes: [SystemReflectionNode]) -> CGFloat {
        guard !nodes.isEmpty else { return 1 }
        return nodes.map { node in
            opacity(of: [node.layer]) * visibility(of: node.children)
        }.max() ?? 1
    }

    static func isPlaceable(_ frame: CGRect, in host: CGRect, requiresLowerHalf: Bool = true) -> Bool {
        guard hasExtent(frame), hasExtent(host),
              frame.minX.isFinite, frame.minY.isFinite,
              frame.intersects(host)
        else { return false }
        return !requiresLowerHalf || frame.midY > host.midY
    }

    static func hasExtent(_ rect: CGRect) -> Bool {
        let size = rect.size
        return size.width.isFinite && size.height.isFinite && size.width >= minimumExtent && size.height >= minimumExtent
    }

    static func isPlatterSized(_ size: CGSize) -> Bool {
        platterHeights.contains(size.height) && size.width >= size.height * 0.8
    }

    static func hasSharedGlass(content: CGRect, in platter: CGRect) -> Bool {
        let leading = content.minX - platter.minX
        let trailing = platter.maxX - content.maxX
        return max(leading, trailing) >= sharedGlassInset
    }

    static func edges(_ requested: Edge.Set, on surface: SystemReflectionSurface) -> Edge.Set {
        guard !requested.isEmpty else { return [] }
        return surface == .rectangle ? .top : requested
    }

    static func frame(_ frame: CGRect, on surface: SystemReflectionSurface) -> CGRect {
        guard surface == .rectangle else { return frame }
        return frame.insetBy(dx: -flatOverhang, dy: 0)
    }

    static func isReparenting(from previous: ObjectIdentifier?, to current: ObjectIdentifier?) -> Bool {
        guard let previous else { return false }
        return previous != current
    }
}
