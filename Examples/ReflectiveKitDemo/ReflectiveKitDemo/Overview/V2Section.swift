//
//  V2Section.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

enum V2Section: String, CaseIterable, Identifiable, Hashable, Sendable {
    case tryIt = "try-it"
    case inAnApp = "in-an-app"
    case shapesAndEdges = "shapes-edges"
    case liquidGlass = "liquid-glass"
    case uikit

    var id: String { rawValue }

    var number: String {
        let index = (Self.allCases.firstIndex(of: self) ?? 0) + 1
        return index < 10 ? "0\(index)" : "\(index)"
    }

    var title: LocalizedStringKey {
        switch self {
        case .tryIt: "Try it"
        case .inAnApp: "In an app"
        case .shapesAndEdges: "Shapes & edges"
        case .liquidGlass: "Liquid Glass"
        case .uikit: "UIKit"
        }
    }

    var line: LocalizedStringKey {
        switch self {
        case .tryIt: "Bring colour close to the glass."
        case .inAnApp: "Chips, a player and a tab bar."
        case .shapesAndEdges: "Any shape. Any edge."
        case .liquidGlass: "The rim inside iOS 26 glass."
        case .uikit: "One call on any view."
        }
    }
}
