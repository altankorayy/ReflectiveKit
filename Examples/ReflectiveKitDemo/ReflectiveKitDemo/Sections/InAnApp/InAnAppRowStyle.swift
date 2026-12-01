//
//  InAnAppRowStyle.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import CoreGraphics

enum InAnAppRowStyle: Sendable {
    case portrait
    case landscape

    var aspectRatio: CGFloat {
        switch self {
        case .portrait: 2 / 3
        case .landscape: 16 / 9
        }
    }
}
