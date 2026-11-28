//
//  StudioPreset.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

enum StudioPreset: String, CaseIterable, Identifiable, Sendable {
    case rim
    case solid
    case subtle
    case bold

    var id: String { rawValue }

    init?(argument: String) {
        self.init(rawValue: argument.lowercased())
    }

    var title: LocalizedStringKey {
        switch self {
        case .rim: "Rim"
        case .solid: "Solid"
        case .subtle: "Subtle"
        case .bold: "Bold"
        }
    }

    var reflection: Reflection {
        switch self {
        case .rim:
            Reflection.rim
        case .solid:
            Reflection.solid().lineWidth(2)
        case .subtle:
            Reflection.rim
                .lineWidth(1)
                .bloom(opacity: 0.2)
                .intensity(0.7)
        case .bold:
            Reflection.rim
                .lineWidth(2.5)
                .bloom(opacity: 0.3)
                .saturation(3.5)
                .contrast(1.8)
        }
    }
}
