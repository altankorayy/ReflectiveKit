//
//  V2HeroCapsule.swift
//  ReflectiveKitDemo
//
//  Created by Altan Koray Benli on 28.11.2026.
//

import ReflectiveKit
import SwiftUI

struct V2HeroCapsule: View {

    let isReflecting: Bool

    var body: some View {
        NavigationLink(value: V2Section.tryIt) {
            HStack(spacing: 10) {
                Text("Try it")
                    .v2Text(.headline)
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(V2Ink.secondary)
                    .accessibilityHidden(true)
            }
            .foregroundStyle(V2Ink.primary)
            .frame(width: 228, height: 64)
            .contentShape(Capsule())
            .v2BlackGlass(isReflecting ? V2Reflection.glass.edges(.top) : nil, isInteractive: true)
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Try it")
        .accessibilityHint("Bring a colour close to the glass yourself.")
    }
}
