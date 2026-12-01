//
//  V2Hue.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

enum V2Hue: String, CaseIterable, Sendable {
    case ultramarine
    case vermilion
    case saffron
    case jade
    case orchid
    case paper

    var hex: UInt32 {
        switch self {
        case .ultramarine: 0x2F4BFF
        case .vermilion: 0xFF4A2B
        case .saffron: 0xFFB020
        case .jade: 0x16C79A
        case .orchid: 0xB05CFF
        case .paper: 0xF2EFE9
        }
    }

    var color: Color { Color(hex: hex) }

    func shade(_ level: Double) -> Color {
        Color(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255 * level,
            green: Double((hex >> 8) & 0xFF) / 255 * level,
            blue: Double(hex & 0xFF) / 255 * level
        )
    }

    var name: String {
        switch self {
        case .ultramarine: "Ultramarine"
        case .vermilion: "Vermilion"
        case .saffron: "Saffron"
        case .jade: "Jade"
        case .orchid: "Orchid"
        case .paper: "Paper"
        }
    }
}
