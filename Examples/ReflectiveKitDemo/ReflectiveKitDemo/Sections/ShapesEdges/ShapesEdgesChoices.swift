//
//  ShapesEdgesChoices.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

enum ShapesEdgesKind: String, V2Choice {
    case capsule
    case circle
    case rounded
    case ticket

    var title: LocalizedStringKey {
        switch self {
        case .capsule: "Capsule"
        case .circle: "Circle"
        case .rounded: "Rounded"
        case .ticket: "Ticket"
        }
    }

    var spokenName: String {
        switch self {
        case .capsule: "capsule"
        case .circle: "circle"
        case .rounded: "rounded rectangle"
        case .ticket: "ticket"
        }
    }

    func geometry(in width: CGFloat) -> ShapesEdgesGeometry {
        switch self {
        case .capsule:
            let height = (width * 0.24).rounded()
            return ShapesEdgesGeometry(width: (width * 0.64).rounded(), height: height, cornerRadius: height / 2, notchRadius: 0)
        case .circle:
            let side = (width * 0.42).rounded()
            return ShapesEdgesGeometry(width: side, height: side, cornerRadius: side / 2, notchRadius: 0)
        case .rounded:
            return ShapesEdgesGeometry(width: (width * 0.6).rounded(), height: (width * 0.4).rounded(), cornerRadius: 30, notchRadius: 0)
        case .ticket:
            return ShapesEdgesGeometry(width: (width * 0.64).rounded(), height: (width * 0.3).rounded(), cornerRadius: 18, notchRadius: 14)
        }
    }

    static var launch: ShapesEdgesKind {
        DemoLaunch.sectionShape.flatMap(ShapesEdgesKind.init(rawValue:)) ?? .capsule
    }
}

enum ShapesEdgesEdges: String, V2Choice {
    case all
    case top
    case bottom
    case sides

    var title: LocalizedStringKey {
        switch self {
        case .all: "All"
        case .top: "Top"
        case .bottom: "Bottom"
        case .sides: "Sides"
        }
    }

    var spokenName: String {
        switch self {
        case .all: "every edge"
        case .top: "the top edge"
        case .bottom: "the bottom edge"
        case .sides: "both sides"
        }
    }

    var set: Edge.Set {
        switch self {
        case .all: .all
        case .top: .top
        case .bottom: .bottom
        case .sides: .horizontal
        }
    }

    static var launch: ShapesEdgesEdges {
        DemoLaunch.sectionEdges.flatMap(ShapesEdgesEdges.init(rawValue:)) ?? .all
    }
}

struct ShapesEdgesGeometry: Equatable, Sendable {
    var width: CGFloat
    var height: CGFloat
    var cornerRadius: CGFloat
    var notchRadius: CGFloat
}
