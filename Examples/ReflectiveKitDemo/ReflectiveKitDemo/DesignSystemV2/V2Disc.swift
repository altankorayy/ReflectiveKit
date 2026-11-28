//
//  V2Disc.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import SwiftUI

struct V2Disc: View {

    let hue: V2Hue
    var diameter: CGFloat = 96
    var isHeld = false

    static let heldScale: CGFloat = 1.04

    var body: some View {
        Circle()
            .fill(hue.color)
            .overlay { Circle().strokeBorder(Color.white.opacity(0.12), lineWidth: 1) }
            .frame(width: diameter, height: diameter)
            .scaleEffect(isHeld ? Self.heldScale : 1)
            .animation(V2Motion.quick, value: isHeld)
    }
}
