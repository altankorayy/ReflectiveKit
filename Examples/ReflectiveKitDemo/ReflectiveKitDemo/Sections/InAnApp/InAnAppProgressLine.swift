//
//  InAnAppProgressLine.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 29.11.2026.
//

import SwiftUI

struct InAnAppProgressLine: View {

    let progress: Double

    var body: some View {
        Rectangle()
            .fill(Color.white.opacity(0.22))
            .overlay(alignment: .leading) {
                Rectangle()
                    .fill(V2Ink.primary)
                    .scaleEffect(x: min(max(progress, 0), 1), anchor: .leading)
            }
            .frame(height: 3)
            .clipShape(Capsule())
            .accessibilityHidden(true)
    }
}
