//
//  StudioBlend.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

enum StudioBlend: CaseIterable, Identifiable, Sendable {
    case plusLighter
    case screen
    case overlay
    case softLight

    var id: Self { self }

    init(_ mode: BlendMode) {
        self = Self.allCases.first { $0.mode == mode } ?? .plusLighter
    }

    var mode: BlendMode {
        switch self {
        case .plusLighter: .plusLighter
        case .screen: .screen
        case .overlay: .overlay
        case .softLight: .softLight
        }
    }

    var code: String {
        switch self {
        case .plusLighter: "plusLighter"
        case .screen: "screen"
        case .overlay: "overlay"
        case .softLight: "softLight"
        }
    }

    var title: LocalizedStringKey {
        switch self {
        case .plusLighter: "Add"
        case .screen: "Screen"
        case .overlay: "Overlay"
        case .softLight: "Soft"
        }
    }
}
