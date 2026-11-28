//
//  PipelineStep.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 26.11.2026.
//

import SwiftUI

enum PipelineStep: Int, CaseIterable, Identifiable, Sendable {
    case capture = 1
    case blur
    case untint
    case boost
    case mask
    case region
    case blend

    var id: Int { rawValue }

    var number: String { String(format: "%02d", rawValue) }

    var title: LocalizedStringKey {
        switch self {
        case .capture: "Capture"
        case .blur: "Blur"
        case .untint: "Un-tint"
        case .boost: "Boost"
        case .mask: "Mask"
        case .region: "Edge region"
        case .blend: "Blend"
        }
    }

    var caption: LocalizedStringKey {
        switch self {
        case .capture: "A standard light blur view sees the backdrop, 64 pt beyond every edge."
        case .blur: "A SwiftUI blur averages neighbouring colour, shown here as flat tiles."
        case .untint: "Colour filters undo the light tint, leaving the plain backdrop."
        case .boost: "Saturation and contrast rise. Black stays black."
        case .mask: "The sample is cut to a thin line inside the shape."
        case .region: "A second mask keeps only the edges you ask for."
        case .blend: "Added on top of the glass, so the rim only ever adds light."
        }
    }

    var spokenTitle: String {
        switch self {
        case .capture: "Capture"
        case .blur: "Blur"
        case .untint: "Un-tint"
        case .boost: "Boost"
        case .mask: "Mask"
        case .region: "Edge region"
        case .blend: "Blend"
        }
    }
}

enum PipelineTuning {
    static let canvas = CGSize(width: 400, height: 260)
    static let component = CGSize(width: 250, height: 72)
    static let outset: CGFloat = 64
    static let regionCorner: CGFloat = 22
    static let tile: CGFloat = 20
    static let tileGap: CGFloat = 2
    static let tileReach: CGFloat = 0.9
    static let tileLevels = 4
    static let tintAlpha = 0.3
    static let systemSaturation = 1.8
    static let untintSaturation = 1 / systemSaturation
    static let untintContrast = 1 / (1 - tintAlpha)
    static let untintBrightness = 0.5 - tintAlpha - 0.5 * (1 - tintAlpha)
    static let boostSaturation = 2.5
    static let boostContrast = 1.5
    static let boostBrightness = 0.5 - 0.5 / boostContrast
    static let lineWidth: CGFloat = 3
    static let bloomWidth: CGFloat = 9
    static let bloomOpacity = 0.32
    static let regionSteps: [Double] = [1, 0.5, 0]
    static let edges: Edge.Set = [.top, .leading]
    static let sourceDiameter: CGFloat = 128
    static let sourceCenter = CGPoint(x: 140, y: 92)

    static var region: CGSize {
        CGSize(width: component.width + outset * 2, height: component.height + outset * 2)
    }
}
